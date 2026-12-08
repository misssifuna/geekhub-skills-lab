-- Queue submitted formal attempts for AI-assisted review without approving or
-- releasing any marks. The registered AI assessor is the only service actor
-- permitted to use this transaction-scoped transition.
alter table assessment_private.attempt_operations
  drop constraint if exists attempt_operations_operation_check;
alter table assessment_private.attempt_operations
  add constraint attempt_operations_operation_check check (
    operation = any (array[
      'CREATE_ATTEMPT','SAVE_RESPONSE','SUBMIT_ATTEMPT','SAVE_PRACTICAL_SUBMISSION',
      'AUTO_MARK','TRAINER_REVIEW','RELEASE_RESULT','REOPEN_FORMAL_ATTEMPT',
      'CORRECT_SUBMISSION','CORRECT_MARK','CORRECT_REVIEW','CORRECT_RESULT',
      'AI_QUEUE_FOR_REVIEW'
    ])
  );

create or replace function assessment_private.has_attempt_operation(
  p_assessment_id uuid, p_attempt_id uuid, p_operation text
)
returns boolean
language sql
security definer
set search_path = ''
as $function$
  select
    p_attempt_id is not null
    and exists (
      select 1
      from assessment_private.attempt_operations operation
      where operation.transaction_id = txid_current()
        and operation.assessment_id = p_assessment_id
        and operation.attempt_id = p_attempt_id
        and operation.operation = p_operation
        and (
          (auth.uid() is not null and operation.actor_id = auth.uid())
          or (
            auth.role() = 'service_role'
            and p_operation = 'AI_QUEUE_FOR_REVIEW'
            and exists (
              select 1 from assessment_private.ai_assessor_accounts assessor
              where assessor.id = operation.actor_id and assessor.is_active = true
            )
          )
        )
    );
$function$;

create or replace function assessment_private.guard_assessment_attempt_write()
returns trigger
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_assessment_type text;
begin
  if tg_op = 'DELETE' then
    raise exception 'Assessment attempts cannot be deleted';
  end if;

  if tg_op = 'INSERT' then
    if new.status <> 'IN_PROGRESS'::public.assessment_attempt_status
       or new.submitted_at is not null
       or new.initial_submitted_at is not null
       or new.completed_at is not null
       or new.reopened_at is not null
       or new.reopened_by is not null
       or new.reopening_reason is not null
       or new.learner_id is distinct from (select auth.uid())
       or not assessment_private.has_attempt_operation(new.assessment_id,new.id,'CREATE_ATTEMPT')
    then raise exception 'Unauthorised assessment attempt creation'; end if;
    return new;
  end if;

  if new.id is distinct from old.id
     or new.assessment_id is distinct from old.assessment_id
     or new.assessment_version_id is distinct from old.assessment_version_id
     or new.learner_id is distinct from old.learner_id
     or new.attempt_number is distinct from old.attempt_number
     or new.started_at is distinct from old.started_at
     or new.created_at is distinct from old.created_at then
    raise exception 'Assessment attempt identity fields are immutable';
  end if;

  if new.status is not distinct from old.status then
    raise exception 'Attempt updates require an authorised state transition';
  end if;

  if new.status = 'SUBMITTED'::public.assessment_attempt_status
     and old.status = 'IN_PROGRESS'::public.assessment_attempt_status then
    if not assessment_private.has_attempt_operation(old.assessment_id,old.id,'SUBMIT_ATTEMPT')
       or new.submitted_at is null
       or (old.initial_submitted_at is null and new.initial_submitted_at is distinct from new.submitted_at)
       or (old.initial_submitted_at is not null and new.initial_submitted_at is distinct from old.initial_submitted_at)
       or new.completed_at is not null
       or new.reopened_at is distinct from old.reopened_at
       or new.reopened_by is distinct from old.reopened_by
       or new.reopening_reason is distinct from old.reopening_reason then
      raise exception 'Unauthorised or invalid attempt submission';
    end if;
  elsif new.status in ('AUTO_GRADED'::public.assessment_attempt_status,'AWAITING_REVIEW'::public.assessment_attempt_status)
        and old.status = 'SUBMITTED'::public.assessment_attempt_status then
    if not (
      assessment_private.has_attempt_operation(old.assessment_id,old.id,'AUTO_MARK')
      or (new.status = 'AWAITING_REVIEW'::public.assessment_attempt_status
          and assessment_private.has_attempt_operation(old.assessment_id,old.id,'AI_QUEUE_FOR_REVIEW'))
    )
       or new.submitted_at is distinct from old.submitted_at
       or new.initial_submitted_at is distinct from old.initial_submitted_at
       or new.completed_at is distinct from old.completed_at
       or new.reopened_at is distinct from old.reopened_at
       or new.reopened_by is distinct from old.reopened_by
       or new.reopening_reason is distinct from old.reopening_reason then
      raise exception 'Unauthorised automatic marking transition';
    end if;
  elsif new.status = 'REVIEWED'::public.assessment_attempt_status
        and old.status = 'AWAITING_REVIEW'::public.assessment_attempt_status then
    if not assessment_private.has_attempt_operation(old.assessment_id,old.id,'TRAINER_REVIEW')
       or new.submitted_at is distinct from old.submitted_at
       or new.initial_submitted_at is distinct from old.initial_submitted_at
       or new.completed_at is null
       or new.reopened_at is distinct from old.reopened_at
       or new.reopened_by is distinct from old.reopened_by
       or new.reopening_reason is distinct from old.reopening_reason then
      raise exception 'Unauthorised trainer review transition';
    end if;
  elsif new.status = 'IN_PROGRESS'::public.assessment_attempt_status
        and old.status = 'SUBMITTED'::public.assessment_attempt_status then
    select assessment.assessment_type::text into v_assessment_type
    from public.assessments assessment where assessment.id = old.assessment_id;
    if v_assessment_type is distinct from 'FORMAL'
       or not assessment_private.has_attempt_operation(old.assessment_id,old.id,'REOPEN_FORMAL_ATTEMPT')
       or new.submitted_at is distinct from old.submitted_at
       or new.initial_submitted_at is distinct from old.initial_submitted_at
       or new.completed_at is not null
       or new.reopened_at is null
       or new.reopened_by is distinct from (select auth.uid())
       or new.reopening_reason is null
       or length(trim(new.reopening_reason)) = 0 then
      raise exception 'Unauthorised formal examination reopening';
    end if;
  else
    raise exception 'Invalid assessment attempt state transition';
  end if;

  new.updated_at := now();
  return new;
end;
$function$;

create or replace function public.queue_assessment_attempt_for_ai_review(
  p_attempt_id uuid, p_actor_id uuid
)
returns void
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_assessment_id uuid;
  v_learner_id uuid;
  v_pathway_id uuid;
  v_assessment_type public.assessment_kind;
  v_status public.assessment_attempt_status;
  v_operation_id uuid;
begin
  if auth.role() is distinct from 'service_role' then
    raise exception 'AI queueing requires the trusted service-role context';
  end if;
  if not exists (
    select 1 from assessment_private.ai_assessor_accounts
    where id = p_actor_id and is_active = true
  ) then
    raise exception 'An active registered AI assessor is required';
  end if;

  select attempt.assessment_id, attempt.learner_id, assessment.pathway_id,
         assessment.assessment_type, attempt.status
  into v_assessment_id, v_learner_id, v_pathway_id, v_assessment_type, v_status
  from public.assessment_attempts attempt
  join public.assessments assessment on assessment.id = attempt.assessment_id
  where attempt.id = p_attempt_id
  for update of attempt;

  if not found or v_status <> 'SUBMITTED' then
    raise exception 'Only a submitted attempt can be queued for AI review';
  end if;
  if v_assessment_type <> 'FORMAL' then
    raise exception 'AI queueing is restricted to formal assessments; practical work remains human-reviewed';
  end if;
  if not public.learning_member_is_active(v_learner_id)
     or not exists (
       select 1 from public.pathway_enrolments enrolment
       where enrolment.pathway_id = v_pathway_id
         and enrolment.learner_id = v_learner_id
         and enrolment.status = 'ACTIVE'::public.learning_enrolment_status
     ) then
    raise exception 'The learner must be active and enrolled in the assessment pathway';
  end if;

  insert into assessment_private.attempt_operations (
    transaction_id, assessment_id, attempt_id, operation, actor_id, operation_reason
  ) values (
    txid_current(), v_assessment_id, p_attempt_id, 'AI_QUEUE_FOR_REVIEW',
    p_actor_id, 'Registered AI assessor queued a formal attempt for proposed marking.'
  ) returning operation_id into v_operation_id;

  update public.assessment_attempts set status = 'AWAITING_REVIEW'
  where id = p_attempt_id and status = 'SUBMITTED';
  if not found then
    raise exception 'The assessment attempt changed before AI review could be queued';
  end if;

  delete from assessment_private.attempt_operations where operation_id = v_operation_id;
end;
$function$;

revoke all on function public.queue_assessment_attempt_for_ai_review(uuid,uuid)
  from public, anon, authenticated;
grant execute on function public.queue_assessment_attempt_for_ai_review(uuid,uuid)
  to service_role;

comment on function public.queue_assessment_attempt_for_ai_review(uuid,uuid) is
  'Moves only submitted formal attempts to awaiting review under the dedicated AI assessor identity; never releases results.';
