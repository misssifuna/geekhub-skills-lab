-- Allow a learner to retrieve their own assessment attempt history.
-- This read-only RPC never exposes another learner's attempts or answer keys.

create or replace function public.get_my_assessment_attempts(p_assessment_id uuid)
returns table (
  attempt_id uuid,
  assessment_id uuid,
  assessment_version_id uuid,
  learner_id uuid,
  assessment_type public.assessment_kind,
  attempt_number integer,
  attempt_status public.assessment_attempt_status,
  started_at timestamptz,
  submitted_at timestamptz,
  completed_at timestamptz
)
language sql
stable
security definer
set search_path = ''
as $function$
  select
    attempt.id,
    attempt.assessment_id,
    attempt.assessment_version_id,
    attempt.learner_id,
    assessment.assessment_type,
    attempt.attempt_number,
    attempt.status,
    attempt.started_at,
    attempt.submitted_at,
    attempt.completed_at
  from public.assessment_attempts attempt
  join public.assessments assessment
    on assessment.id = attempt.assessment_id
  where auth.uid() is not null
    and attempt.learner_id = auth.uid()
    and attempt.assessment_id = p_assessment_id
  order by attempt.attempt_number desc, attempt.started_at desc;
$function$;

revoke all on function public.get_my_assessment_attempts(uuid) from public, anon;
grant execute on function public.get_my_assessment_attempts(uuid) to authenticated;

comment on function public.get_my_assessment_attempts(uuid) is
'Returns assessment attempt history only for the authenticated learner who owns the attempts. Does not expose responses, answer keys, marking data or other learners.';
