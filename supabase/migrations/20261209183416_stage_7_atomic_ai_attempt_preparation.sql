-- Stage 7: atomically mark objective questions and queue formal attempts for AI review.
alter table public.assessment_questions add column if not exists allow_partial_credit boolean not null default false;
alter table public.assessment_questions drop constraint if exists assessment_questions_partial_credit_type_check;
alter table public.assessment_questions add constraint assessment_questions_partial_credit_type_check
check (not allow_partial_credit or question_type = 'MULTIPLE_CHOICE'::public.assessment_question_type);

create or replace function assessment_private.has_attempt_operation(
  p_assessment_id uuid, p_attempt_id uuid, p_operation text
)
returns boolean language sql security definer set search_path = ''
as $function$
  select p_attempt_id is not null and exists (
    select 1 from assessment_private.attempt_operations operation
    where operation.transaction_id = txid_current()
      and operation.assessment_id = p_assessment_id
      and operation.attempt_id = p_attempt_id
      and operation.operation = p_operation
      and (
        (auth.uid() is not null and operation.actor_id = auth.uid())
        or (
          auth.role() = 'service_role'
          and p_operation in ('AI_QUEUE_FOR_REVIEW','AUTO_MARK')
          and exists (
            select 1 from assessment_private.ai_assessor_accounts assessor
            where assessor.id = operation.actor_id and assessor.is_active = true
          )
        )
      )
  );
$function$;

CREATE OR REPLACE FUNCTION public.prepare_assessment_attempt_for_ai_review(p_attempt_id uuid, p_actor_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_assessment_id uuid;
  v_assessment_version_id uuid;
  v_learner_id uuid;
  v_pathway_id uuid;
  v_assessment_type public.assessment_kind;
  v_attempt_status public.assessment_attempt_status;
  v_question record;
  v_response jsonb;
  v_correct_ids uuid[];
  v_selected_ids uuid[];
  v_option_id uuid;
  v_correct_count integer;
  v_incorrect_count integer;
  v_points numeric(10,2);
  v_maximum numeric(10,2);
  v_total_earned numeric(10,2) := 0;
  v_total_maximum numeric(10,2) := 0;
  v_missing_manual integer := 0;
  v_objective_count integer := 0;
  v_operation_id uuid;
begin
  if auth.role() is distinct from 'service_role' then
    raise exception 'AI preparation requires the trusted service-role context';
  end if;
  if p_attempt_id is null or p_actor_id is null or not exists (
    select 1 from assessment_private.ai_assessor_accounts
    where id = p_actor_id and is_active = true
  ) then
    raise exception 'An active registered AI assessor and attempt are required';
  end if;

  select attempt.assessment_id, attempt.assessment_version_id,
         attempt.learner_id, assessment.pathway_id,
         assessment.assessment_type, attempt.status
  into v_assessment_id, v_assessment_version_id, v_learner_id,
       v_pathway_id, v_assessment_type, v_attempt_status
  from public.assessment_attempts attempt
  join public.assessments assessment on assessment.id = attempt.assessment_id
  where attempt.id = p_attempt_id
  for update of attempt;

  if not found or v_attempt_status <> 'SUBMITTED' then
    raise exception 'Only a submitted attempt can be prepared for AI review';
  end if;
  if v_assessment_type <> 'FORMAL' then
    raise exception 'AI preparation is restricted to formal assessments';
  end if;
  if not public.learning_member_is_active(v_learner_id)
     or not exists (
       select 1 from public.pathway_enrolments enrolment
       where enrolment.pathway_id = v_pathway_id
         and enrolment.learner_id = v_learner_id
         and enrolment.status = 'ACTIVE'::public.learning_enrolment_status
     ) then
    raise exception 'The learner must be active and enrolled in this assessment pathway';
  end if;

  if exists (
    select 1 from public.assessment_questions question
    where question.assessment_version_id = v_assessment_version_id
      and question.marking_method = 'MANUAL'::public.assessment_marking_method
      and question.question_type <> 'SHORT_ANSWER'::public.assessment_question_type
  ) then
    raise exception 'This formal assessment contains a manual question type not supported by the current AI review workflow';
  end if;

  if not exists (
    select 1 from public.assessment_questions question
    where question.assessment_version_id = v_assessment_version_id
      and question.question_type = 'SHORT_ANSWER'::public.assessment_question_type
      and question.marking_method = 'MANUAL'::public.assessment_marking_method
  ) then
    raise exception 'This attempt has no manually marked short-answer questions for AI review';
  end if;

  if exists (
    select 1 from public.assessment_question_marks mark
    join public.assessment_questions question on question.id = mark.question_id
    where mark.attempt_id = p_attempt_id
      and question.assessment_version_id = v_assessment_version_id
  ) then
    raise exception 'Question marks already exist for this attempt; refusing to overwrite them';
  end if;

  insert into assessment_private.attempt_operations (
    transaction_id, assessment_id, attempt_id, operation, actor_id, operation_reason
  ) values (
    txid_current(), v_assessment_id, p_attempt_id, 'AUTO_MARK', p_actor_id,
    'AI assessor prepared objective marks before AI-assisted trainer review.'
  );

  for v_question in
    select question.id, question.question_type, question.marking_method,
           question.points, question.is_required, question.allow_partial_credit
    from public.assessment_questions question
    where question.assessment_version_id = v_assessment_version_id
    order by question.position
  loop
    v_maximum := v_question.points;
    v_points := 0;

    if v_maximum is null or v_maximum <= 0 then
      raise exception 'Question % has an invalid maximum score', v_question.id;
    end if;

    if v_question.marking_method = 'MANUAL'::public.assessment_marking_method then
      if v_question.question_type <> 'SHORT_ANSWER'::public.assessment_question_type then
        raise exception 'Unsupported manual question type for question %', v_question.id;
      end if;
      if v_question.is_required and not exists (
        select 1 from public.assessment_attempt_responses response
        where response.attempt_id = p_attempt_id
          and response.assessment_version_id = v_assessment_version_id
          and response.question_id = v_question.id
      ) then
        raise exception 'Required short-answer question % has no response', v_question.id;
      end if;
      v_missing_manual := v_missing_manual + 1;
      continue;
    end if;

    if v_question.marking_method <> 'AUTOMATIC'::public.assessment_marking_method then
      raise exception 'Unsupported marking method for question %', v_question.id;
    end if;

    select response.response_value into v_response
    from public.assessment_attempt_responses response
    where response.attempt_id = p_attempt_id
      and response.assessment_version_id = v_assessment_version_id
      and response.question_id = v_question.id;

    if not found then
      if v_question.is_required then
        raise exception 'Required objective question % has no response', v_question.id;
      end if;
      v_points := 0;
    else
      select coalesce(array_agg(answer.option_id order by answer.option_id), '{}'::uuid[])
      into v_correct_ids
      from public.assessment_answer_key_options answer
      where answer.question_id = v_question.id;

      if coalesce(array_length(v_correct_ids,1),0) = 0 then
        raise exception 'The protected answer key for question % is missing', v_question.id;
      end if;

      v_selected_ids := '{}'::uuid[];
      if v_question.question_type = 'TRUE_FALSE'::public.assessment_question_type then
        if jsonb_typeof(v_response) <> 'boolean' then
          raise exception 'True/false response for question % is invalid', v_question.id;
        end if;
        select option_row.id into v_option_id
        from public.assessment_question_options option_row
        where option_row.question_id = v_question.id
          and option_row.boolean_value = (v_response #>> '{}')::boolean;
        if v_option_id is null then
          raise exception 'True/false options for question % are incomplete', v_question.id;
        end if;
        v_selected_ids := array[v_option_id];
      elsif v_question.question_type = 'SINGLE_CHOICE'::public.assessment_question_type then
        if jsonb_typeof(v_response) <> 'string' then
          raise exception 'Single-choice response for question % is invalid', v_question.id;
        end if;
        v_selected_ids := array[(v_response #>> '{}')::uuid];
      elsif v_question.question_type = 'MULTIPLE_CHOICE'::public.assessment_question_type then
        if jsonb_typeof(v_response) <> 'array' then
          raise exception 'Multiple-choice response for question % is invalid', v_question.id;
        end if;
        select coalesce(array_agg(value::uuid order by value::uuid), '{}'::uuid[])
        into v_selected_ids
        from jsonb_array_elements_text(v_response) as values(value);
        if cardinality(v_selected_ids) <> (select count(distinct value) from jsonb_array_elements_text(v_response) values(value)) then
          raise exception 'Multiple-choice response for question % contains duplicates', v_question.id;
        end if;
      else
        raise exception 'Unsupported automatic question type for question %', v_question.id;
      end if;

      if exists (
        select 1 from unnest(v_selected_ids) selected(id)
        where not exists (
          select 1 from public.assessment_question_options option_row
          where option_row.id = selected.id and option_row.question_id = v_question.id
        )
      ) then
        raise exception 'Response for question % contains an unknown option', v_question.id;
      end if;

      if cardinality(v_selected_ids) = cardinality(v_correct_ids)
         and v_selected_ids @> v_correct_ids and v_correct_ids @> v_selected_ids then
        v_points := v_maximum;
      elsif v_question.question_type = 'MULTIPLE_CHOICE'::public.assessment_question_type
            and v_question.allow_partial_credit then
        select count(*) filter (where selected.id = any(v_correct_ids)),
               count(*) filter (where not (selected.id = any(v_correct_ids)))
        into v_correct_count, v_incorrect_count
        from unnest(v_selected_ids) selected(id);
        v_points := round(v_maximum * greatest(0,
          (v_correct_count - v_incorrect_count)::numeric / cardinality(v_correct_ids)), 2);
      end if;
    end if;

    insert into public.assessment_question_marks (
      attempt_id, assessment_version_id, question_id, points_earned,
      maximum_points, marking_method, feedback, marked_by
    ) values (
      p_attempt_id, v_assessment_version_id, v_question.id, v_points,
      v_maximum, 'AUTOMATIC'::public.assessment_marking_method,
      case when v_response is null then 'No response was submitted.'
           when v_points = v_maximum then 'Correct response.'
           when v_points > 0 then 'Partially correct response.'
           else 'Incorrect response.' end,
      null
    );

    v_total_earned := v_total_earned + v_points;
    v_objective_count := v_objective_count + 1;
  end loop;

  select coalesce(sum(question.points),0)::numeric(10,2)
  into v_total_maximum
  from public.assessment_questions question
  where question.assessment_version_id = v_assessment_version_id;

  if v_objective_count = 0 or v_total_maximum <= 0 then
    raise exception 'No objective questions were available for automatic marking';
  end if;

  insert into public.assessment_marking_results (
    attempt_id, total_points_earned, total_maximum_points,
    percentage, requires_human_review
  ) values (
    p_attempt_id, v_total_earned, v_total_maximum, null, true
  );

  insert into assessment_private.attempt_operations (
    transaction_id, assessment_id, attempt_id, operation, actor_id, operation_reason
  ) values (
    txid_current(), v_assessment_id, p_attempt_id, 'AI_QUEUE_FOR_REVIEW', p_actor_id,
    'Objective marking completed; formal attempt queued for AI-assisted short-answer review.'
  ) returning operation_id into v_operation_id;

  update public.assessment_attempts
  set status = 'AWAITING_REVIEW'
  where id = p_attempt_id and status = 'SUBMITTED';

  if not found then
    raise exception 'Attempt state changed while preparing AI review';
  end if;

  delete from assessment_private.attempt_operations
  where transaction_id = txid_current()
    and attempt_id = p_attempt_id
    and operation in ('AUTO_MARK','AI_QUEUE_FOR_REVIEW');

  return jsonb_build_object(
    'attemptId', p_attempt_id,
    'status', 'AWAITING_REVIEW',
    'objectiveQuestionsMarked', v_objective_count,
    'manualQuestionsPending', v_missing_manual,
    'totalMaximumPoints', v_total_maximum,
    'provisionalPoints', v_total_earned,
    'resultReleased', false
  );
end;
$function$


revoke all on function public.prepare_assessment_attempt_for_ai_review(uuid,uuid) from public, anon, authenticated;
grant execute on function public.prepare_assessment_attempt_for_ai_review(uuid,uuid) to service_role;

comment on function public.prepare_assessment_attempt_for_ai_review(uuid,uuid) is
'Atomically marks objective questions and queues a submitted formal attempt for AI-assisted trainer review. Does not release learner results.';
