
create or replace function public.get_my_formal_assessment_results_ready_to_release()
returns table (
  attempt_id uuid,
  learner_id uuid,
  learner_name text,
  assessment_title text,
  total_points_earned numeric,
  total_maximum_points numeric,
  score_percentage numeric,
  outcome public.assessment_review_decision,
  submitted_at timestamptz,
  completed_at timestamptz
)
language sql stable security definer set search_path = ''
as $function$
  select attempt.id,attempt.learner_id,
    coalesce(nullif(trim(profile.display_name),''),'Learner'),
    assessment.title,marking.total_points_earned,marking.total_maximum_points,
    marking.percentage,
    case when marking.percentage>=version.pass_percentage then 'PASSED'::public.assessment_review_decision
      else 'NOT_PASSED'::public.assessment_review_decision end,
    attempt.submitted_at,attempt.completed_at
  from public.assessment_attempts attempt
  join public.assessments assessment on assessment.id=attempt.assessment_id
  join public.assessment_versions version on version.id=attempt.assessment_version_id and version.assessment_id=attempt.assessment_id
  join public.assessment_marking_results marking on marking.attempt_id=attempt.id
  left join public.profiles profile on profile.id=attempt.learner_id
  where assessment.assessment_type='FORMAL'::public.assessment_kind
    and attempt.status in ('AUTO_GRADED'::public.assessment_attempt_status,'REVIEWED'::public.assessment_attempt_status)
    and marking.requires_human_review=false and marking.percentage is not null
    and not exists(select 1 from public.assessment_attempt_results result where result.attempt_id=attempt.id)
    and (attempt.status='AUTO_GRADED'::public.assessment_attempt_status or exists(
      select 1 from public.assessment_attempt_reviews review where review.attempt_id=attempt.id
      and review.review_type='FORMAL_RECOMMENDATION'::public.assessment_review_type))
    and public.learning_can_review_pathway_learner(assessment.pathway_id,attempt.learner_id)
  order by attempt.submitted_at asc;
$function$;

create or replace function public.release_formal_assessment_result(p_attempt_id uuid)
returns jsonb language plpgsql security definer set search_path = ''
as $function$
declare
  v_actor_id uuid := (select auth.uid());
  v_attempt record;
  v_marking record;
  v_outcome public.assessment_review_decision;
  v_operation_id uuid;
  v_result_id uuid;
begin
  if v_actor_id is null then raise exception 'An authenticated trainer is required'; end if;
  if p_attempt_id is null then raise exception 'An assessment attempt is required'; end if;
  select attempt.id,attempt.assessment_id,attempt.assessment_version_id,attempt.learner_id,
    attempt.attempt_number,attempt.status,assessment.pathway_id,assessment.assessment_type,
    assessment.official_attempt_limit,version.pass_percentage
  into v_attempt
  from public.assessment_attempts attempt
  join public.assessments assessment on assessment.id=attempt.assessment_id
  join public.assessment_versions version on version.id=attempt.assessment_version_id and version.assessment_id=attempt.assessment_id
  where attempt.id=p_attempt_id for update of attempt;
  if not found then raise exception 'Assessment attempt was not found'; end if;
  if v_attempt.assessment_type<>'FORMAL'::public.assessment_kind then raise exception 'This release operation is restricted to formal assessments'; end if;
  if v_attempt.status not in ('AUTO_GRADED'::public.assessment_attempt_status,'REVIEWED'::public.assessment_attempt_status) then raise exception 'Attempt is not ready for result release'; end if;
  if not public.learning_can_review_pathway_learner(v_attempt.pathway_id,v_attempt.learner_id) then raise exception 'Trainer is not authorised to release results for this learner and pathway'; end if;
  if exists(select 1 from public.assessment_attempt_results result where result.attempt_id=p_attempt_id) then raise exception 'A result already exists for this attempt'; end if;
  if v_attempt.pass_percentage is null then raise exception 'Published formal assessment has no pass threshold'; end if;
  if v_attempt.status='REVIEWED'::public.assessment_attempt_status and not exists(
    select 1 from public.assessment_attempt_reviews review where review.attempt_id=p_attempt_id
    and review.review_type='FORMAL_RECOMMENDATION'::public.assessment_review_type) then
    raise exception 'A trainer recommendation is required before releasing this reviewed attempt';
  end if;
  select marking.total_points_earned,marking.total_maximum_points,marking.percentage,marking.requires_human_review
  into v_marking from public.assessment_marking_results marking where marking.attempt_id=p_attempt_id;
  if not found or v_marking.requires_human_review or v_marking.percentage is null or v_marking.total_maximum_points<=0 then
    raise exception 'All question marks must be complete before result release';
  end if;
  v_outcome:=case when v_marking.percentage>=v_attempt.pass_percentage then 'PASSED'::public.assessment_review_decision
    else 'NOT_PASSED'::public.assessment_review_decision end;
  insert into assessment_private.attempt_operations(transaction_id,assessment_id,attempt_id,operation,actor_id,operation_reason)
  values(txid_current(),v_attempt.assessment_id,p_attempt_id,'RELEASE_RESULT',v_actor_id,
    'Trainer authorised release of a completed formal assessment result.')
  returning operation_id into v_operation_id;
  insert into public.assessment_attempt_results(
    attempt_id,total_points_earned,total_maximum_points,score_percentage,outcome,
    release_status,released_at,released_by,is_official_attempt
  ) values(
    p_attempt_id,v_marking.total_points_earned,v_marking.total_maximum_points,v_marking.percentage,
    v_outcome,'RELEASED'::public.assessment_result_release_status,now(),v_actor_id,
    (v_attempt.attempt_number<=v_attempt.official_attempt_limit)
  ) returning id into v_result_id;
  delete from assessment_private.attempt_operations where operation_id=v_operation_id;
  return jsonb_build_object('resultId',v_result_id,'attemptId',p_attempt_id,'releaseStatus','RELEASED',
    'totalPoints',v_marking.total_points_earned,'maximumPoints',v_marking.total_maximum_points,
    'percentage',v_marking.percentage,'outcome',v_outcome,'releasedAt',now());
end;
$function$;

revoke all on function public.get_my_formal_assessment_results_ready_to_release() from public,anon;
grant execute on function public.get_my_formal_assessment_results_ready_to_release() to authenticated;
revoke all on function public.release_formal_assessment_result(uuid) from public,anon;
grant execute on function public.release_formal_assessment_result(uuid) to authenticated;
comment on function public.release_formal_assessment_result(uuid) is
'Trainer-authorised release of a completed formal assessment result. Requires complete effective marking and, for reviewed attempts, a formal trainer recommendation. Practical assessments remain on their separate human-review workflow.';
