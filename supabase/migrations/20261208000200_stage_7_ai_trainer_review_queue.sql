create or replace function public.get_my_pending_assessment_ai_reviews()
returns table (
  evaluation_item_id uuid,
  evaluation_id uuid,
  attempt_id uuid,
  learner_id uuid,
  learner_name text,
  assessment_title text,
  question_position integer,
  question_prompt text,
  learner_response jsonb,
  proposed_points numeric,
  maximum_points numeric,
  feedback text,
  rationale text,
  strengths jsonb,
  improvements jsonb,
  submitted_at timestamptz
)
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_reviewer_id uuid;
begin
  v_reviewer_id := auth.uid();

  if v_reviewer_id is null then
    raise exception 'An authenticated reviewer is required';
  end if;

  return query
  select
    item.id,
    evaluation.id,
    attempt.id,
    attempt.learner_id,
    coalesce(profile.display_name, 'Learner'),
    assessment.title,
    question.position,
    question.prompt,
    response.response_value,
    item.proposed_points,
    item.maximum_points,
    item.feedback,
    item.rationale,
    coalesce(item.metadata -> 'strengths', '[]'::jsonb),
    coalesce(item.metadata -> 'improvements', '[]'::jsonb),
    attempt.submitted_at
  from public.assessment_ai_evaluation_items as item
  join public.assessment_ai_evaluations as evaluation
    on evaluation.id = item.evaluation_id
   and evaluation.attempt_id = item.attempt_id
   and evaluation.assessment_version_id = item.assessment_version_id
  join public.assessment_attempts as attempt
    on attempt.id = item.attempt_id
   and attempt.assessment_version_id = item.assessment_version_id
  join public.assessments as assessment
    on assessment.id = attempt.assessment_id
  join public.assessment_questions as question
    on question.id = item.question_id
   and question.assessment_version_id = item.assessment_version_id
  left join public.assessment_attempt_responses as response
    on response.attempt_id = attempt.id
   and response.assessment_version_id = attempt.assessment_version_id
   and response.question_id = question.id
  left join public.profiles as profile
    on profile.id = attempt.learner_id
  where evaluation.status = 'COMPLETED'::public.assessment_ai_evaluation_status
    and attempt.status = 'AWAITING_REVIEW'::public.assessment_attempt_status
    and assessment.assessment_type = 'FORMAL'::public.assessment_type
    and public.learning_can_review_pathway_learner(
      assessment.pathway_id,
      attempt.learner_id
    )
    and not exists (
      select 1
      from public.assessment_ai_approvals as approval
      where approval.evaluation_item_id = item.id
    )
  order by attempt.submitted_at asc nulls first, assessment.title, question.position;
end;
$function$;

revoke all on function public.get_my_pending_assessment_ai_reviews() from public;
revoke all on function public.get_my_pending_assessment_ai_reviews() from anon;
grant execute on function public.get_my_pending_assessment_ai_reviews() to authenticated;
