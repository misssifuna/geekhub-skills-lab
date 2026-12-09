
-- Stage 7 trainer finalisation and rejected-proposal replacement scores.
-- Reconciles the live migration history and keeps this workflow reproducible from a clean database.

alter table public.assessment_ai_approvals
  add column if not exists replacement_points numeric(8,2);

alter table public.assessment_ai_approvals
  drop constraint if exists assessment_ai_approvals_replacement_points_valid;
alter table public.assessment_ai_approvals
  add constraint assessment_ai_approvals_replacement_points_valid
  check (replacement_points is null or (
    decision = 'REJECTED'::public.assessment_ai_approval_decision and replacement_points >= 0
  ));

create or replace function public.submit_assessment_ai_decision_with_replacement(
  p_evaluation_item_id uuid,
  p_decision public.assessment_ai_approval_decision,
  p_accepted_points numeric default null,
  p_replacement_points numeric default null,
  p_trainer_feedback text default '',
  p_reason text default null
)
returns uuid language plpgsql security definer set search_path = ''
as $function$
declare
  v_reviewer_id uuid := (select auth.uid());
  v_item record;
  v_decision_number integer;
  v_approval_id uuid;
begin
  if v_reviewer_id is null then raise exception 'An authenticated reviewer is required'; end if;
  if p_evaluation_item_id is null or p_decision is null then raise exception 'An evaluation item and trainer decision are required'; end if;
  select item.id,item.evaluation_id,item.attempt_id,item.assessment_version_id,
         item.proposed_points,item.maximum_points,evaluation.status as evaluation_status,
         attempt.status as attempt_status,attempt.learner_id,assessment.pathway_id
  into v_item
  from public.assessment_ai_evaluation_items item
  join public.assessment_ai_evaluations evaluation on evaluation.id=item.evaluation_id and evaluation.attempt_id=item.attempt_id
  join public.assessment_attempts attempt on attempt.id=item.attempt_id and attempt.assessment_version_id=item.assessment_version_id
  join public.assessments assessment on assessment.id=attempt.assessment_id
  where item.id=p_evaluation_item_id
  for update of item,evaluation,attempt;
  if not found then raise exception 'AI evaluation item was not found'; end if;
  if v_item.evaluation_status <> 'COMPLETED'::public.assessment_ai_evaluation_status
     or v_item.attempt_status <> 'AWAITING_REVIEW'::public.assessment_attempt_status then
    raise exception 'Only completed AI evaluations for attempts awaiting review can be decided';
  end if;
  if not public.learning_can_review_pathway_learner(v_item.pathway_id,v_item.learner_id) then
    raise exception 'Reviewer is not authorised for this learner and pathway';
  end if;
  select coalesce(max(approval.decision_number),0)+1 into v_decision_number
  from public.assessment_ai_approvals approval where approval.evaluation_item_id=v_item.id;
  if v_decision_number>1 and (p_reason is null or length(trim(p_reason))=0) then
    raise exception 'A correction reason is required when superseding an earlier decision';
  end if;
  if p_reason is not null and length(trim(p_reason))=0 then raise exception 'Decision reason cannot be blank'; end if;
  if p_decision='APPROVED'::public.assessment_ai_approval_decision then
    if p_accepted_points is not null or p_replacement_points is not null then raise exception 'Approved decisions accept the AI proposal without overrides'; end if;
  elsif p_decision='ADJUSTED'::public.assessment_ai_approval_decision then
    if p_accepted_points is null or p_accepted_points<0 or p_accepted_points>v_item.maximum_points or p_replacement_points is not null then
      raise exception 'Adjusted decisions require a valid accepted score within the question maximum';
    end if;
    if p_reason is null or length(trim(p_reason))=0 then raise exception 'Adjusted decisions require a reason'; end if;
  elsif p_decision='REJECTED'::public.assessment_ai_approval_decision then
    if p_accepted_points is not null or p_replacement_points is null or p_replacement_points<0 or p_replacement_points>v_item.maximum_points then
      raise exception 'Rejected decisions require a replacement score within the question maximum';
    end if;
    if p_reason is null or length(trim(p_reason))=0 then raise exception 'Rejected decisions require a reason'; end if;
  else raise exception 'Unsupported AI trainer decision';
  end if;
  insert into public.assessment_ai_approvals (
    evaluation_item_id,evaluation_id,attempt_id,assessment_version_id,decision_number,decision,
    accepted_points,replacement_points,accepted_qualitative_outcome,trainer_feedback,reviewer_id,reason
  ) values (
    v_item.id,v_item.evaluation_id,v_item.attempt_id,v_item.assessment_version_id,v_decision_number,p_decision,
    case when p_decision='APPROVED'::public.assessment_ai_approval_decision then v_item.proposed_points else p_accepted_points end,
    p_replacement_points,null,coalesce(p_trainer_feedback,''),v_reviewer_id,p_reason
  ) returning id into v_approval_id;
  return v_approval_id;
end;
$function$;

create or replace function public.get_my_assessment_ai_reviews_ready_to_finalise()
returns table(attempt_id uuid,evaluation_id uuid,learner_id uuid,learner_name text,assessment_title text,question_count integer,submitted_at timestamptz)
language sql stable security definer set search_path = ''
as $function$
  select attempt.id,evaluation.id,attempt.learner_id,
         coalesce(nullif(trim(profile.display_name),''),'Learner'),
         assessment.title,count(item.id)::integer,attempt.submitted_at
  from public.assessment_attempts attempt
  join public.assessments assessment on assessment.id=attempt.assessment_id
  join public.assessment_ai_evaluations evaluation on evaluation.attempt_id=attempt.id
    and evaluation.assessment_version_id=attempt.assessment_version_id
    and evaluation.status='COMPLETED'::public.assessment_ai_evaluation_status
  join public.assessment_ai_evaluation_items item on item.evaluation_id=evaluation.id
  left join public.profiles profile on profile.id=attempt.learner_id
  where attempt.status='AWAITING_REVIEW'::public.assessment_attempt_status
    and assessment.assessment_type='FORMAL'::public.assessment_kind
    and public.learning_can_review_pathway_learner(assessment.pathway_id,attempt.learner_id)
    and not exists (
      select 1 from public.assessment_ai_evaluation_items pending
      where pending.evaluation_id=evaluation.id
      and not exists(select 1 from public.assessment_ai_approvals approval where approval.evaluation_item_id=pending.id)
    )
  group by attempt.id,evaluation.id,profile.display_name,assessment.title
  order by attempt.submitted_at asc;
$function$;

create or replace function public.finalise_assessment_ai_review(p_attempt_id uuid)
returns jsonb language plpgsql security definer set search_path = ''
as $function$
declare
  v_actor_id uuid := (select auth.uid());
  v_attempt record;
  v_evaluation_id uuid;
  v_manual_count integer;
  v_item_count integer;
  v_approval_count integer;
  v_points numeric(10,2);
  v_maximum numeric(10,2);
  v_percentage numeric(5,2);
  v_recommendation public.assessment_review_decision;
  v_feedback text;
  v_operation_id uuid;
begin
  if v_actor_id is null or p_attempt_id is null then raise exception 'An authenticated trainer and attempt are required'; end if;
  select attempt.id,attempt.assessment_id,attempt.assessment_version_id,attempt.learner_id,attempt.status,
         assessment.pathway_id,assessment.assessment_type,version.pass_percentage
  into v_attempt
  from public.assessment_attempts attempt
  join public.assessments assessment on assessment.id=attempt.assessment_id
  join public.assessment_versions version on version.id=attempt.assessment_version_id and version.assessment_id=attempt.assessment_id
  where attempt.id=p_attempt_id for update of attempt;
  if not found then raise exception 'Assessment attempt was not found'; end if;
  if v_attempt.status <> 'AWAITING_REVIEW'::public.assessment_attempt_status then raise exception 'Attempt must be awaiting trainer review before finalisation'; end if;
  if v_attempt.assessment_type <> 'FORMAL'::public.assessment_kind then raise exception 'AI finalisation is restricted to formal assessments'; end if;
  if not public.learning_can_review_pathway_learner(v_attempt.pathway_id,v_attempt.learner_id) then raise exception 'Trainer is not authorised for this learner and pathway'; end if;
  if v_attempt.pass_percentage is null then raise exception 'Published assessment version has no pass threshold'; end if;
  if exists(select 1 from public.assessment_attempt_results result where result.attempt_id=p_attempt_id) then raise exception 'A learner result already exists for this attempt'; end if;
  if exists(select 1 from public.assessment_attempt_reviews review where review.attempt_id=p_attempt_id) then raise exception 'A trainer review already exists for this attempt'; end if;

  select evaluation.id into v_evaluation_id
  from public.assessment_ai_evaluations evaluation
  where evaluation.attempt_id=p_attempt_id
    and evaluation.assessment_version_id=v_attempt.assessment_version_id
    and evaluation.status='COMPLETED'::public.assessment_ai_evaluation_status
  order by evaluation.created_at desc limit 1 for update;
  if v_evaluation_id is null then raise exception 'A completed AI evaluation is required'; end if;

  select count(*)::integer into v_manual_count
  from public.assessment_questions question
  where question.assessment_version_id=v_attempt.assessment_version_id
    and question.marking_method='MANUAL'::public.assessment_marking_method
    and question.question_type='SHORT_ANSWER'::public.assessment_question_type;

  select count(distinct item.question_id)::integer into v_item_count
  from public.assessment_ai_evaluation_items item
  where item.evaluation_id=v_evaluation_id and item.attempt_id=p_attempt_id
    and item.assessment_version_id=v_attempt.assessment_version_id and item.question_id is not null;
  if v_manual_count=0 or v_item_count<>v_manual_count then raise exception 'The completed AI evaluation does not cover every manual short-answer question'; end if;
  if exists (
    select 1 from public.assessment_questions question
    where question.assessment_version_id=v_attempt.assessment_version_id
      and question.marking_method='MANUAL'::public.assessment_marking_method
      and question.question_type='SHORT_ANSWER'::public.assessment_question_type
      and not exists (
        select 1 from public.assessment_ai_evaluation_items item
        where item.evaluation_id=v_evaluation_id and item.question_id=question.id
      )
  ) then raise exception 'A manual short-answer question is missing from the AI evaluation'; end if;
  if exists (
    select 1 from public.assessment_ai_evaluation_items item
    join public.assessment_questions question on question.id=item.question_id and question.assessment_version_id=item.assessment_version_id
    where item.evaluation_id=v_evaluation_id
      and (question.marking_method<>'MANUAL'::public.assessment_marking_method
        or question.question_type<>'SHORT_ANSWER'::public.assessment_question_type
        or item.maximum_points<>question.points)
  ) then raise exception 'AI evaluation items do not match the published manual question configuration'; end if;

  select count(*)::integer into v_approval_count
  from public.assessment_ai_evaluation_items item
  where item.evaluation_id=v_evaluation_id
    and not exists(select 1 from public.assessment_ai_approvals approval where approval.evaluation_item_id=item.id);
  if v_approval_count>0 then raise exception 'Every AI proposal must have a trainer decision before finalisation'; end if;
  if exists (
    select 1 from public.assessment_ai_evaluation_items item
    join lateral (
      select approval.* from public.assessment_ai_approvals approval
      where approval.evaluation_item_id=item.id order by approval.decision_number desc limit 1
    ) latest on true
    where item.evaluation_id=v_evaluation_id
      and ((latest.decision='REJECTED'::public.assessment_ai_approval_decision
            and (latest.replacement_points is null or latest.replacement_points>item.maximum_points))
        or (latest.decision in ('APPROVED'::public.assessment_ai_approval_decision,'ADJUSTED'::public.assessment_ai_approval_decision)
            and (latest.accepted_points is null or latest.accepted_points>item.maximum_points)))
  ) then raise exception 'One or more trainer decisions do not contain a valid final score'; end if;

  insert into assessment_private.attempt_operations(transaction_id,assessment_id,attempt_id,operation,actor_id,operation_reason)
  values(txid_current(),v_attempt.assessment_id,p_attempt_id,'TRAINER_REVIEW',v_actor_id,
    'Trainer finalised all AI-assisted manual marks after reviewing every proposal.')
  returning operation_id into v_operation_id;

  insert into public.assessment_question_marks(
    attempt_id,assessment_version_id,question_id,points_earned,maximum_points,marking_method,feedback,marked_by
  )
  select p_attempt_id,item.assessment_version_id,item.question_id,
    case when latest.decision='REJECTED'::public.assessment_ai_approval_decision then latest.replacement_points else latest.accepted_points end,
    question.points,'MANUAL'::public.assessment_marking_method,
    concat_ws(E'\\n\\n',nullif(latest.trainer_feedback,''),
      case when latest.decision='REJECTED'::public.assessment_ai_approval_decision then concat('AI proposal rejected. Trainer reason: ',latest.reason)
        when latest.decision='ADJUSTED'::public.assessment_ai_approval_decision then concat('AI proposal adjusted. Trainer reason: ',latest.reason)
        else 'AI proposal approved by trainer.' end),
    v_actor_id
  from public.assessment_ai_evaluation_items item
  join public.assessment_questions question on question.id=item.question_id and question.assessment_version_id=item.assessment_version_id
  join lateral (
    select approval.* from public.assessment_ai_approvals approval
    where approval.evaluation_item_id=item.id order by approval.decision_number desc limit 1
  ) latest on true
  where item.evaluation_id=v_evaluation_id;

  select sum(mark.points_earned)::numeric(10,2),sum(mark.maximum_points)::numeric(10,2),
    round((sum(mark.points_earned)/nullif(sum(mark.maximum_points),0))*100,2)::numeric(5,2)
  into v_points,v_maximum,v_percentage
  from public.assessment_question_marks mark where mark.attempt_id=p_attempt_id;
  if v_points is null or v_maximum is null or v_maximum<=0 then raise exception 'Could not calculate the completed assessment mark'; end if;

  update public.assessment_marking_results
  set total_points_earned=v_points,total_maximum_points=v_maximum,percentage=v_percentage,requires_human_review=false
  where attempt_id=p_attempt_id;
  if not found then raise exception 'The provisional automatic marking aggregate is missing'; end if;

  v_recommendation:=case when v_percentage>=v_attempt.pass_percentage then 'PASSED'::public.assessment_review_decision else 'NOT_PASSED'::public.assessment_review_decision end;
  select string_agg(concat('Question ',question.position,': ',coalesce(latest.trainer_feedback,latest.reason,'Trainer reviewed.')),E'\\n' order by question.position)
  into v_feedback
  from public.assessment_ai_evaluation_items item
  join public.assessment_questions question on question.id=item.question_id
  join lateral (
    select approval.* from public.assessment_ai_approvals approval
    where approval.evaluation_item_id=item.id order by approval.decision_number desc limit 1
  ) latest on true
  where item.evaluation_id=v_evaluation_id;

  insert into public.assessment_attempt_reviews(attempt_id,review_type,recommendation,feedback,reviewer_id)
  values(p_attempt_id,'FORMAL_RECOMMENDATION'::public.assessment_review_type,v_recommendation,coalesce(v_feedback,''),v_actor_id);

  update public.assessment_attempts
  set status='REVIEWED'::public.assessment_attempt_status,completed_at=now()
  where id=p_attempt_id and status='AWAITING_REVIEW'::public.assessment_attempt_status;
  if not found then raise exception 'Attempt state changed before trainer finalisation completed'; end if;

  delete from assessment_private.attempt_operations where operation_id=v_operation_id;
  return jsonb_build_object('attemptId',p_attempt_id,'status','REVIEWED','totalPoints',v_points,
    'maximumPoints',v_maximum,'percentage',v_percentage,'recommendation',v_recommendation,'resultReleased',false);
end;
$function$;

revoke all on function public.submit_assessment_ai_decision_with_replacement(uuid,public.assessment_ai_approval_decision,numeric,numeric,text,text) from public,anon;
grant execute on function public.submit_assessment_ai_decision_with_replacement(uuid,public.assessment_ai_approval_decision,numeric,numeric,text,text) to authenticated;
revoke all on function public.get_my_assessment_ai_reviews_ready_to_finalise() from public,anon;
grant execute on function public.get_my_assessment_ai_reviews_ready_to_finalise() to authenticated;
revoke all on function public.finalise_assessment_ai_review(uuid) from public,anon;
grant execute on function public.finalise_assessment_ai_review(uuid) to authenticated;
