-- Dedicated, non-login AI assessor identity for GeekHub Skills Lab.
-- This is a server-side principal, not a human Auth user and has no credentials.
create table if not exists assessment_private.ai_assessor_accounts (
  id uuid primary key,
  account_key text not null unique,
  display_name text not null,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  constraint ai_assessor_accounts_key_not_blank check (length(trim(account_key)) > 0),
  constraint ai_assessor_accounts_name_not_blank check (length(trim(display_name)) > 0)
);

revoke all on assessment_private.ai_assessor_accounts from public, anon, authenticated, service_role;

insert into assessment_private.ai_assessor_accounts
  (id, account_key, display_name, is_active)
values
  ('a17e55a0-9c62-4f83-8c20-6d5e2f5a0001',
   'geekhub-skills-lab-ai-assessor',
   'GeekHub Skills Lab AI Assessor',
   true)
on conflict (account_key) do update
set display_name = excluded.display_name,
    is_active = true;

alter table public.assessment_ai_evaluations
  add column if not exists initiated_by_ai_assessor_id uuid
  references assessment_private.ai_assessor_accounts(id) on delete restrict;

alter table assessment_private.ai_evaluation_operations
  drop constraint if exists ai_evaluation_operations_actor_id_fkey;

create or replace function assessment_private.validate_ai_evaluation_operation_actor()
returns trigger
language plpgsql
security definer
set search_path = ''
as $function$
begin
  if not exists (
    select 1 from public.profiles profile
    where profile.id = new.actor_id
  ) and not exists (
    select 1 from assessment_private.ai_assessor_accounts assessor
    where assessor.id = new.actor_id
      and assessor.is_active = true
  ) then
    raise exception 'AI evaluation operation actor is not a registered human or active AI assessor';
  end if;
  return new;
end;
$function$;

drop trigger if exists validate_ai_evaluation_operation_actor
  on assessment_private.ai_evaluation_operations;

create trigger validate_ai_evaluation_operation_actor
before insert or update of actor_id
on assessment_private.ai_evaluation_operations
for each row
execute function assessment_private.validate_ai_evaluation_operation_actor();

revoke all on function assessment_private.validate_ai_evaluation_operation_actor()
  from public, anon, authenticated;

create or replace function assessment_private.can_service_role_review_pathway_learner(
  p_actor_id uuid, p_pathway_id uuid, p_learner_id uuid
)
returns boolean
language sql
stable
security definer
set search_path = ''
as $function$
  select
    auth.role() = 'service_role'
    and p_actor_id is not null
    and p_pathway_id is not null
    and p_learner_id is not null
    and public.learning_member_is_active(p_learner_id)
    and exists (
      select 1 from public.pathway_enrolments enrolment
      where enrolment.pathway_id = p_pathway_id
        and enrolment.learner_id = p_learner_id
    )
    and (
      exists (
        select 1 from assessment_private.ai_assessor_accounts assessor
        where assessor.id = p_actor_id and assessor.is_active = true
      )
      or (
        public.learning_member_is_active(p_actor_id)
        and (
          public.learning_has_global_role(p_actor_id, 'ADMIN'::public.app_role)
          or public.learning_has_global_role(p_actor_id, 'TRAINER'::public.app_role)
          or exists (
            select 1
            from public.learning_pathways pathway
            join public.pathway_departments association
              on association.pathway_id = pathway.id
            join public.member_departments learner_membership
              on learner_membership.department_id = association.department_id
             and learner_membership.member_id = p_learner_id
            join public.departments department
              on department.id = association.department_id
            where pathway.id = p_pathway_id
              and pathway.pathway_type in (
                'DEPARTMENTAL'::public.learning_pathway_type,
                'SPECIALITY'::public.learning_pathway_type
              )
              and department.is_active = true
              and public.learning_has_department_role(
                p_actor_id, association.department_id, 'TRAINER'::public.app_role
              )
          )
        )
      )
    );
$function$;

create or replace function public.create_assessment_ai_evaluation(
  p_attempt_id uuid, p_actor_id uuid, p_provider text, p_model text,
  p_prompt_version text, p_metadata jsonb default '{}'::jsonb
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_pathway_id uuid;
  v_learner_id uuid;
  v_attempt_status public.assessment_attempt_status;
  v_assessment_version_id uuid;
  v_operation_id uuid;
  v_evaluation_id uuid;
  v_is_ai_assessor boolean;
begin
  if auth.role() is distinct from 'service_role' then
    raise exception 'Creating AI evaluations requires the trusted service-role context';
  end if;

  if p_actor_id is null
     or p_provider is null or length(trim(p_provider)) = 0
     or p_model is null or length(trim(p_model)) = 0
     or p_prompt_version is null or length(trim(p_prompt_version)) = 0
     or p_metadata is null or jsonb_typeof(p_metadata) <> 'object' then
    raise exception 'An assessor, provider, model, prompt version and object metadata are required';
  end if;

  select exists (
    select 1 from assessment_private.ai_assessor_accounts assessor
    where assessor.id = p_actor_id and assessor.is_active = true
  ) into v_is_ai_assessor;

  select attempt.status, attempt.assessment_version_id,
         attempt.learner_id, assessment.pathway_id
  into v_attempt_status, v_assessment_version_id, v_learner_id, v_pathway_id
  from public.assessment_attempts attempt
  join public.assessments assessment on assessment.id = attempt.assessment_id
  where attempt.id = p_attempt_id
  for update of attempt;

  if not found or v_attempt_status <> 'AWAITING_REVIEW' then
    raise exception 'AI evaluation requires an existing attempt awaiting review';
  end if;

  if not assessment_private.can_service_role_review_pathway_learner(
    p_actor_id, v_pathway_id, v_learner_id
  ) then
    raise exception 'The supplied assessor is not authorised to evaluate this learner on this pathway';
  end if;

  insert into assessment_private.ai_evaluation_operations (
    attempt_id, evaluation_id, actor_id, operation
  ) values (
    p_attempt_id, null, p_actor_id, 'CREATE_EVALUATION'
  ) returning id into v_operation_id;

  insert into public.assessment_ai_evaluations (
    attempt_id, assessment_version_id, provider, model, prompt_version,
    status, initiated_by, initiated_by_ai_assessor_id, metadata
  ) values (
    p_attempt_id, v_assessment_version_id, p_provider, p_model, p_prompt_version,
    'PENDING',
    case when v_is_ai_assessor then null else p_actor_id end,
    case when v_is_ai_assessor then p_actor_id else null end,
    p_metadata
  ) returning id into v_evaluation_id;

  delete from assessment_private.ai_evaluation_operations
  where id = v_operation_id;

  return v_evaluation_id;
end;
$function$;

revoke all on function public.create_assessment_ai_evaluation(uuid, uuid, text, text, text, jsonb)
  from public, anon, authenticated;
grant execute on function public.create_assessment_ai_evaluation(uuid, uuid, text, text, text, jsonb)
  to service_role;

comment on table assessment_private.ai_assessor_accounts is
  'Non-login, server-side assessor identities used for auditable AI assessment operations.';
comment on column public.assessment_ai_evaluations.initiated_by_ai_assessor_id is
  'Registered non-login AI assessor identity; mutually exclusive with initiated_by.';
