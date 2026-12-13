-- ============================================================================
-- Stage 6 — AI assessment trainer-decision behavioural tests
-- ============================================================================
-- Run after applying all migrations through
-- 20261208000100_stage_6_ai_trainer_decisions.sql on a disposable database.
--
-- The suite creates isolated auth users, a shared pathway, formal/practical
-- assessments, attempts and AI evaluation runs. It ends with ROLLBACK and
-- does not alter existing GeekHub member records.
--
-- Concurrency note:
-- The item-row FOR UPDATE lock and unique (evaluation_item_id, decision_number)
-- constraint are exercised sequentially here. True simultaneous-session
-- contention must additionally be run from two independent database sessions;
-- see the test instructions appended below.
-- ============================================================================

BEGIN;

-- ---------------------------------------------------------------------------
-- 1. Isolated identities and temporary test state
-- ---------------------------------------------------------------------------

INSERT INTO auth.users (id, email, raw_user_meta_data)
VALUES
  ('81000000-0000-4000-8000-000000000001',
   'ai-decision-learner@example.invalid',
   '{"full_name":"AI Decision Test Learner"}'::jsonb),
  ('81000000-0000-4000-8000-000000000002',
   'ai-decision-trainer@example.invalid',
   '{"full_name":"AI Decision Test Trainer"}'::jsonb),
  ('81000000-0000-4000-8000-000000000003',
   'ai-decision-supervisor@example.invalid',
   '{"full_name":"AI Decision Test Supervisor"}'::jsonb);

UPDATE public.profiles
SET status = 'ACTIVE'
WHERE id IN (
  '81000000-0000-4000-8000-000000000001',
  '81000000-0000-4000-8000-000000000002',
  '81000000-0000-4000-8000-000000000003'
);

INSERT INTO public.role_assignments (member_id, role)
VALUES
  ('81000000-0000-4000-8000-000000000001', 'LEARNER'),
  ('81000000-0000-4000-8000-000000000002', 'TRAINER'),
  ('81000000-0000-4000-8000-000000000003', 'SUPERVISOR');

CREATE TEMP TABLE ai_decision_test_ids (
  key text PRIMARY KEY,
  id uuid NOT NULL
);

GRANT SELECT, INSERT, UPDATE ON ai_decision_test_ids
  TO authenticated, service_role;

-- Reusable assertion helpers. They run with the caller's current role.
CREATE FUNCTION pg_temp.expect_ai_decision_error(
  p_item_id uuid,
  p_decision public.assessment_ai_approval_decision,
  p_points numeric,
  p_outcome text,
  p_feedback text,
  p_reason text,
  p_expected_state text,
  p_label text
)
RETURNS void
LANGUAGE plpgsql
AS $function$
BEGIN
  BEGIN
    PERFORM public.submit_assessment_ai_decision(
      p_item_id,
      p_decision,
      p_points,
      p_outcome,
      p_feedback,
      p_reason
    );
    RAISE EXCEPTION 'TEST FAILED: % was accepted', p_label
      USING ERRCODE = 'ZX001';
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLSTATE = 'ZX001' THEN
        RAISE;
      END IF;
      IF SQLSTATE <> p_expected_state THEN
        RAISE EXCEPTION
          'TEST FAILED: % returned SQLSTATE %, expected % (%).',
          p_label, SQLSTATE, p_expected_state, SQLERRM;
      END IF;
      RAISE NOTICE 'PASS: %', p_label;
  END;
END;
$function$;

CREATE FUNCTION pg_temp.expect_statement_error(
  p_statement text,
  p_expected_state text,
  p_label text
)
RETURNS void
LANGUAGE plpgsql
AS $function$
BEGIN
  BEGIN
    EXECUTE p_statement;
    RAISE EXCEPTION 'TEST FAILED: % was accepted', p_label
      USING ERRCODE = 'ZX001';
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLSTATE = 'ZX001' THEN
        RAISE;
      END IF;
      IF SQLSTATE <> p_expected_state THEN
        RAISE EXCEPTION
          'TEST FAILED: % returned SQLSTATE %, expected % (%).',
          p_label, SQLSTATE, p_expected_state, SQLERRM;
      END IF;
      RAISE NOTICE 'PASS: %', p_label;
  END;
END;
$function$;

-- ---------------------------------------------------------------------------
-- 2. Pathway and learner enrolment
-- ---------------------------------------------------------------------------

INSERT INTO public.learning_pathways (
  id, title, slug, description, pathway_type, status, created_by, published_at
)
VALUES (
  '82000000-0000-4000-8000-000000000001',
  'AI Decision Test Pathway',
  'ai-decision-test-pathway',
  'Temporary pathway used only by the AI trainer-decision test suite.',
  'SHARED',
  'DRAFT',
  '81000000-0000-4000-8000-000000000002',
  NULL
);

UPDATE public.learning_pathways
SET status = 'PUBLISHED',
    published_at = now()
WHERE id = '82000000-0000-4000-8000-000000000001';

SET LOCAL ROLE authenticated;
SELECT set_config(
  'request.jwt.claim.sub',
  '81000000-0000-4000-8000-000000000001',
  true
);
SELECT set_config('request.jwt.claim.role', 'authenticated', true);

INSERT INTO ai_decision_test_ids (key, id)
VALUES (
  'learner_enrolment',
  public.learning_self_enrol('82000000-0000-4000-8000-000000000001')
);

RESET ROLE;

-- ---------------------------------------------------------------------------
-- 3. Formal and practical assessment definitions
-- ---------------------------------------------------------------------------

INSERT INTO public.assessments (
  id, pathway_id, slug, title, assessment_type, status,
  maximum_attempts, official_attempt_limit, created_by
)
VALUES
  (
    '83000000-0000-4000-8000-000000000001',
    '82000000-0000-4000-8000-000000000001',
    'ai-decision-formal-test',
    'AI Decision Formal Test',
    'FORMAL',
    'DRAFT',
    2,
    2,
    '81000000-0000-4000-8000-000000000002'
  ),
  (
    '83000000-0000-4000-8000-000000000002',
    '82000000-0000-4000-8000-000000000001',
    'ai-decision-practical-test',
    'AI Decision Practical Test',
    'PRACTICAL',
    'DRAFT',
    2,
    2,
    '81000000-0000-4000-8000-000000000002'
  );

INSERT INTO public.assessment_versions (
  id, assessment_id, version_number, status, maximum_score,
  pass_percentage, marking_configuration, created_by
)
VALUES
  (
    '84000000-0000-4000-8000-000000000001',
    '83000000-0000-4000-8000-000000000001',
    1, 'DRAFT', 10, 50, '{}'::jsonb,
    '81000000-0000-4000-8000-000000000002'
  ),
  (
    '84000000-0000-4000-8000-000000000002',
    '83000000-0000-4000-8000-000000000002',
    1, 'DRAFT', 10, NULL, '{}'::jsonb,
    '81000000-0000-4000-8000-000000000002'
  );

INSERT INTO public.assessment_questions (
  id, assessment_version_id, position, question_type,
  marking_method, prompt, points, is_required
)
VALUES (
  '85000000-0000-4000-8000-000000000001',
  '84000000-0000-4000-8000-000000000001',
  1,
  'SHORT_ANSWER',
  'MANUAL',
  'Explain the core concept and support your answer with evidence.',
  10,
  true
);

INSERT INTO public.assessment_question_marking_criteria (
  question_id, position, description, maximum_points
)
VALUES (
  '85000000-0000-4000-8000-000000000001',
  1,
  'Accurate explanation supported by relevant evidence.',
  10
);

INSERT INTO public.assessment_practical_tasks (
  id, assessment_version_id, position, title, instructions, maximum_points
)
VALUES (
  '86000000-0000-4000-8000-000000000001',
  '84000000-0000-4000-8000-000000000002',
  1,
  'Practical evidence task',
  'Submit a short practical demonstration with supporting evidence.',
  10
);

INSERT INTO public.assessment_practical_task_marking_criteria (
  id, practical_task_id, position, description, maximum_points
)
VALUES (
  '87000000-0000-4000-8000-000000000001',
  '86000000-0000-4000-8000-000000000001',
  1,
  'Demonstrates the required practical skill with adequate evidence.',
  10
);

-- Publish both assessment versions through the normal controlled RPC.
SET LOCAL ROLE authenticated;
SELECT set_config(
  'request.jwt.claim.sub',
  '81000000-0000-4000-8000-000000000002',
  true
);
SELECT set_config('request.jwt.claim.role', 'authenticated', true);

SELECT public.publish_assessment_version(
  '84000000-0000-4000-8000-000000000001'
);
SELECT public.publish_assessment_version(
  '84000000-0000-4000-8000-000000000002'
);

RESET ROLE;

-- ---------------------------------------------------------------------------
-- 4. Create formal and practical attempts and move them to AWAITING_REVIEW
-- ---------------------------------------------------------------------------

SET LOCAL ROLE authenticated;
SELECT set_config(
  'request.jwt.claim.sub',
  '81000000-0000-4000-8000-000000000001',
  true
);
SELECT set_config('request.jwt.claim.role', 'authenticated', true);

INSERT INTO ai_decision_test_ids (key, id)
VALUES (
  'formal_attempt',
  public.start_assessment_attempt('83000000-0000-4000-8000-000000000001')
);

SELECT public.save_assessment_attempt_response(
  (SELECT id FROM ai_decision_test_ids WHERE key = 'formal_attempt'),
  '85000000-0000-4000-8000-000000000001',
  to_jsonb('A structured explanation with supporting evidence.'::text)
);

SELECT public.submit_assessment_attempt(
  (SELECT id FROM ai_decision_test_ids WHERE key = 'formal_attempt')
);

INSERT INTO ai_decision_test_ids (key, id)
VALUES (
  'practical_attempt',
  public.start_assessment_attempt('83000000-0000-4000-8000-000000000002')
);

-- The practical submission draft is authorised by a transaction-scoped
-- SAVE_PRACTICAL_SUBMISSION operation for the learner.
INSERT INTO assessment_private.attempt_operations (
  transaction_id, assessment_id, attempt_id, operation, actor_id,
  operation_reason
)
SELECT
  txid_current(),
  '83000000-0000-4000-8000-000000000002',
  id,
  'SAVE_PRACTICAL_SUBMISSION',
  '81000000-0000-4000-8000-000000000001',
  'Create a temporary practical submission fixture.'
FROM ai_decision_test_ids
WHERE key = 'practical_attempt';

INSERT INTO public.practical_assessment_submissions (
  attempt_id, submission_description, evidence_reference
)
SELECT
  id,
  'Temporary practical submission fixture.',
  'https://example.invalid/ai-decision-test-evidence'
FROM ai_decision_test_ids
WHERE key = 'practical_attempt';

SELECT public.submit_assessment_attempt(
  (SELECT id FROM ai_decision_test_ids WHERE key = 'practical_attempt')
);

RESET ROLE;

-- The test harness uses the protected AUTO_MARK operation to put both
-- submitted attempts into the state required by trainer review and AI marking.
INSERT INTO assessment_private.attempt_operations (
  transaction_id, assessment_id, attempt_id, operation, actor_id,
  operation_reason
)
SELECT
  txid_current(),
  '83000000-0000-4000-8000-000000000001',
  id,
  'AUTO_MARK',
  '81000000-0000-4000-8000-000000000002',
  'Set up an isolated awaiting-review test fixture.'
FROM ai_decision_test_ids
WHERE key = 'formal_attempt';

INSERT INTO assessment_private.attempt_operations (
  transaction_id, assessment_id, attempt_id, operation, actor_id,
  operation_reason
)
SELECT
  txid_current(),
  '83000000-0000-4000-8000-000000000002',
  id,
  'AUTO_MARK',
  '81000000-0000-4000-8000-000000000002',
  'Set up an isolated awaiting-review test fixture.'
FROM ai_decision_test_ids
WHERE key = 'practical_attempt';

SELECT set_config(
  'request.jwt.claim.sub',
  '81000000-0000-4000-8000-000000000002',
  true
);
SELECT set_config('request.jwt.claim.role', 'authenticated', true);

UPDATE public.assessment_attempts
SET status = 'AWAITING_REVIEW'
WHERE id IN (
  (SELECT id FROM ai_decision_test_ids WHERE key = 'formal_attempt'),
  (SELECT id FROM ai_decision_test_ids WHERE key = 'practical_attempt')
)
AND status = 'SUBMITTED';

DO $fixture_assertions$
BEGIN
  IF (
    SELECT count(*)
    FROM public.assessment_attempts
    WHERE id IN (
      (SELECT id FROM ai_decision_test_ids WHERE key = 'formal_attempt'),
      (SELECT id FROM ai_decision_test_ids WHERE key = 'practical_attempt')
    )
      AND status = 'AWAITING_REVIEW'
  ) <> 2 THEN
    RAISE EXCEPTION 'TEST FIXTURE FAILED: attempts did not enter AWAITING_REVIEW';
  END IF;
  RAISE NOTICE 'PASS: formal and practical test attempts are awaiting review';
END;
$fixture_assertions$;

-- ---------------------------------------------------------------------------
-- 5. Create AI evaluation runs and provisional suggestions as service_role
-- ---------------------------------------------------------------------------

SET LOCAL ROLE service_role;
SELECT set_config('request.jwt.claim.role', 'service_role', true);
SELECT set_config(
  'request.jwt.claim.sub',
  '81000000-0000-4000-8000-000000000002',
  true
);

INSERT INTO ai_decision_test_ids (key, id)
SELECT
  'formal_evaluation',
  public.create_assessment_ai_evaluation(
    (SELECT id FROM ai_decision_test_ids WHERE key = 'formal_attempt'),
    '81000000-0000-4000-8000-000000000002',
    'test-provider',
    'test-model',
    'test-prompt-v1',
    '{"fixture":true}'::jsonb
  );

SELECT public.start_assessment_ai_evaluation(
  (SELECT id FROM ai_decision_test_ids WHERE key = 'formal_evaluation'),
  '81000000-0000-4000-8000-000000000002'
);

INSERT INTO ai_decision_test_ids (key, id)
SELECT
  'formal_item',
  public.add_assessment_ai_evaluation_item(
    (SELECT id FROM ai_decision_test_ids WHERE key = 'formal_evaluation'),
    '81000000-0000-4000-8000-000000000002',
    '85000000-0000-4000-8000-000000000001',
    NULL,
    NULL,
    8,
    10,
    NULL,
    'The response is accurate and relevant.',
    'The answer covers the principal concept and provides evidence.',
    '{"fixture":true}'::jsonb
  );

SELECT public.complete_assessment_ai_evaluation(
  (SELECT id FROM ai_decision_test_ids WHERE key = 'formal_evaluation'),
  '81000000-0000-4000-8000-000000000002'
);

INSERT INTO ai_decision_test_ids (key, id)
SELECT
  'practical_evaluation',
  public.create_assessment_ai_evaluation(
    (SELECT id FROM ai_decision_test_ids WHERE key = 'practical_attempt'),
    '81000000-0000-4000-8000-000000000002',
    'test-provider',
    'test-model',
    'test-prompt-v1',
    '{"fixture":true}'::jsonb
  );

SELECT public.start_assessment_ai_evaluation(
  (SELECT id FROM ai_decision_test_ids WHERE key = 'practical_evaluation'),
  '81000000-0000-4000-8000-000000000002'
);

INSERT INTO ai_decision_test_ids (key, id)
SELECT
  'practical_item',
  public.add_assessment_ai_evaluation_item(
    (SELECT id FROM ai_decision_test_ids WHERE key = 'practical_evaluation'),
    '81000000-0000-4000-8000-000000000002',
    NULL,
    '86000000-0000-4000-8000-000000000001',
    '87000000-0000-4000-8000-000000000001',
    7,
    10,
    'Meets standard',
    'The submission demonstrates the required skill.',
    'The evidence supports the proposed outcome.',
    '{"fixture":true}'::jsonb
  );

SELECT public.complete_assessment_ai_evaluation(
  (SELECT id FROM ai_decision_test_ids WHERE key = 'practical_evaluation'),
  '81000000-0000-4000-8000-000000000002'
);

-- A second formal evaluation remains RUNNING for lifecycle-state rejection.
INSERT INTO ai_decision_test_ids (key, id)
SELECT
  'running_evaluation',
  public.create_assessment_ai_evaluation(
    (SELECT id FROM ai_decision_test_ids WHERE key = 'formal_attempt'),
    '81000000-0000-4000-8000-000000000002',
    'test-provider',
    'test-model',
    'test-prompt-v1',
    '{"fixture":true,"purpose":"running-state-test"}'::jsonb
  );

SELECT public.start_assessment_ai_evaluation(
  (SELECT id FROM ai_decision_test_ids WHERE key = 'running_evaluation'),
  '81000000-0000-4000-8000-000000000002'
);

INSERT INTO ai_decision_test_ids (key, id)
SELECT
  'running_item',
  public.add_assessment_ai_evaluation_item(
    (SELECT id FROM ai_decision_test_ids WHERE key = 'running_evaluation'),
    '81000000-0000-4000-8000-000000000002',
    '85000000-0000-4000-8000-000000000001',
    NULL,
    NULL,
    6,
    10,
    NULL,
    'Running evaluation fixture.',
    'This item must not yet be decided.',
    '{"fixture":true}'::jsonb
  );

RESET ROLE;

-- ---------------------------------------------------------------------------
-- 6. Authenticated trainer decision behaviour
-- ---------------------------------------------------------------------------

SET LOCAL ROLE authenticated;
SELECT set_config(
  'request.jwt.claim.sub',
  '81000000-0000-4000-8000-000000000002',
  true
);
SELECT set_config('request.jwt.claim.role', 'authenticated', true);

-- Formal short-answer: reject invalid approvals, adjustments and rejections.
SELECT pg_temp.expect_ai_decision_error(
  (SELECT id FROM ai_decision_test_ids WHERE key = 'formal_item'),
  'APPROVED', 9, NULL, 'Feedback', NULL, '22023',
  'approval cannot alter AI-proposed marks'
);

SELECT pg_temp.expect_ai_decision_error(
  (SELECT id FROM ai_decision_test_ids WHERE key = 'formal_item'),
  'ADJUSTED', 7, NULL, 'Feedback', NULL, '22023',
  'adjustment requires a reason'
);

SELECT pg_temp.expect_ai_decision_error(
  (SELECT id FROM ai_decision_test_ids WHERE key = 'formal_item'),
  'ADJUSTED', 8, NULL, 'Feedback', 'No actual change', '22023',
  'adjustment must change at least one proposed value'
);

SELECT pg_temp.expect_ai_decision_error(
  (SELECT id FROM ai_decision_test_ids WHERE key = 'formal_item'),
  'ADJUSTED', 11, NULL, 'Feedback', 'Mark exceeds maximum', '22023',
  'adjusted mark cannot exceed the maximum'
);

SELECT pg_temp.expect_ai_decision_error(
  (SELECT id FROM ai_decision_test_ids WHERE key = 'formal_item'),
  'REJECTED', NULL, NULL, 'Feedback', NULL, '22023',
  'rejection requires a reason'
);

SELECT pg_temp.expect_ai_decision_error(
  (SELECT id FROM ai_decision_test_ids WHERE key = 'formal_item'),
  'REJECTED', 1, NULL, 'Feedback', 'Invalid rejection payload', '22023',
  'rejection cannot contain accepted values'
);

SELECT pg_temp.expect_ai_decision_error(
  (SELECT id FROM ai_decision_test_ids WHERE key = 'formal_item'),
  'ADJUSTED', NULL, 'Competent', 'Feedback', 'Missing numeric score', '22023',
  'formal short-answer decision requires numeric accepted points'
);

-- A valid approval must preserve the AI proposal exactly.
INSERT INTO ai_decision_test_ids (key, id)
VALUES (
  'formal_approval_one',
  public.submit_assessment_ai_decision(
    (SELECT id FROM ai_decision_test_ids WHERE key = 'formal_item'),
    'APPROVED',
    8,
    NULL,
    'The AI suggestion is supported by the evidence.',
    NULL
  )
);

-- A subsequent decision may approve again only with an explanatory reason.
INSERT INTO ai_decision_test_ids (key, id)
VALUES (
  'formal_approval_two',
  public.submit_assessment_ai_decision(
    (SELECT id FROM ai_decision_test_ids WHERE key = 'formal_item'),
    'APPROVED',
    8,
    NULL,
    'The earlier decision is reaffirmed after a second review.',
    'Reaffirmed after checking the source evidence.'
  )
);

-- A reasoned adjustment is recorded as a new decision, not an overwrite.
INSERT INTO ai_decision_test_ids (key, id)
VALUES (
  'formal_adjustment',
  public.submit_assessment_ai_decision(
    (SELECT id FROM ai_decision_test_ids WHERE key = 'formal_item'),
    'ADJUSTED',
    6,
    NULL,
    'The answer omitted one material element.',
    'The rubric requires an additional element that was not demonstrated.'
  )
);

-- Practical rubric criteria accept both points and qualitative outcomes.
INSERT INTO ai_decision_test_ids (key, id)
VALUES (
  'practical_approval',
  public.submit_assessment_ai_decision(
    (SELECT id FROM ai_decision_test_ids WHERE key = 'practical_item'),
    'APPROVED',
    7,
    'Meets standard',
    'The practical evidence supports the AI proposal.',
    NULL
  )
);

INSERT INTO ai_decision_test_ids (key, id)
VALUES (
  'practical_adjustment',
  public.submit_assessment_ai_decision(
    (SELECT id FROM ai_decision_test_ids WHERE key = 'practical_item'),
    'ADJUSTED',
    6,
    'Developing',
    'The evidence is partial.',
    'The submission demonstrates the skill but misses one required element.'
  )
);

-- A RUNNING evaluation cannot be decided.
SELECT pg_temp.expect_ai_decision_error(
  (SELECT id FROM ai_decision_test_ids WHERE key = 'running_item'),
  'APPROVED', 6, NULL, 'Feedback', NULL, '55000',
  'running AI evaluation cannot be decided'
);

DO $decision_assertions$
DECLARE
  v_count integer;
  v_reviewer uuid;
  v_decision_numbers integer[];
BEGIN
  SELECT count(*), min(reviewer_id)
  INTO v_count, v_reviewer
  FROM public.assessment_ai_approvals
  WHERE evaluation_item_id = (
    SELECT id FROM ai_decision_test_ids WHERE key = 'formal_item'
  );

  IF v_count <> 3 THEN
    RAISE EXCEPTION
      'TEST FAILED: formal decision history has % rows, expected 3',
      v_count;
  END IF;

  IF v_reviewer <> '81000000-0000-4000-8000-000000000002'::uuid THEN
    RAISE EXCEPTION 'TEST FAILED: reviewer identity was not derived from auth.uid()';
  END IF;

  SELECT array_agg(decision_number ORDER BY decision_number)
  INTO v_decision_numbers
  FROM public.assessment_ai_approvals
  WHERE evaluation_item_id = (
    SELECT id FROM ai_decision_test_ids WHERE key = 'formal_item'
  );

  IF v_decision_numbers <> ARRAY[1,2,3] THEN
    RAISE EXCEPTION 'TEST FAILED: formal decision sequence is %', v_decision_numbers;
  END IF;

  IF (
    SELECT count(*)
    FROM public.assessment_ai_approvals
    WHERE evaluation_item_id = (
      SELECT id FROM ai_decision_test_ids WHERE key = 'practical_item'
    )
  ) <> 2 THEN
    RAISE EXCEPTION 'TEST FAILED: practical decision history is incomplete';
  END IF;

  RAISE NOTICE 'PASS: formal and practical decisions are stored as sequential history';
  RAISE NOTICE 'PASS: reviewer identity is the authenticated trainer, not caller input';
END;
$decision_assertions$;

-- Learners and non-trainer users cannot decide another member's AI suggestions.
SELECT set_config(
  'request.jwt.claim.sub',
  '81000000-0000-4000-8000-000000000001',
  true
);

SELECT pg_temp.expect_ai_decision_error(
  (SELECT id FROM ai_decision_test_ids WHERE key = 'practical_item'),
  'APPROVED', 7, 'Meets standard', 'Learner attempt', NULL, '42501',
  'learner cannot approve an AI assessment suggestion'
);

SELECT set_config(
  'request.jwt.claim.sub',
  '81000000-0000-4000-8000-000000000003',
  true
);

SELECT pg_temp.expect_ai_decision_error(
  (SELECT id FROM ai_decision_test_ids WHERE key = 'practical_item'),
  'APPROVED', 7, 'Meets standard', 'Supervisor attempt', NULL, '42501',
  'non-trainer supervisor cannot decide an AI assessment suggestion'
);

-- Unauthenticated requests are rejected before item lookup.
SELECT set_config('request.jwt.claim.sub', '', true);
SELECT pg_temp.expect_ai_decision_error(
  NULL,
  'APPROVED', NULL, NULL, '', NULL, '42501',
  'unauthenticated caller is rejected'
);

RESET ROLE;

-- ---------------------------------------------------------------------------
-- 7. Append-only history and direct-access restrictions
-- ---------------------------------------------------------------------------

SELECT set_config(
  'request.jwt.claim.sub',
  '81000000-0000-4000-8000-000000000002',
  true
);
SELECT set_config('request.jwt.claim.role', 'authenticated', true);

SELECT pg_temp.expect_statement_error(
  format(
    'UPDATE public.assessment_ai_approvals SET trainer_feedback = %L WHERE id = %L::uuid',
    'attempted overwrite',
    (SELECT id::text FROM ai_decision_test_ids WHERE key = 'formal_approval_one')
  ),
  'P0001',
  'AI decision history cannot be updated'
);

SELECT pg_temp.expect_statement_error(
  format(
    'DELETE FROM public.assessment_ai_approvals WHERE id = %L::uuid',
    (SELECT id::text FROM ai_decision_test_ids WHERE key = 'formal_approval_one')
  ),
  'P0001',
  'AI decision history cannot be deleted'
);

DO $privilege_assertions$
DECLARE
  v_function regprocedure;
  v_definition text;
  v_config text[];
BEGIN
  v_function := pg_catalog.to_regprocedure(
    'public.submit_assessment_ai_decision(uuid,public.assessment_ai_approval_decision,numeric,text,text,text)'
  );

  IF v_function IS NULL THEN
    RAISE EXCEPTION 'TEST FAILED: trainer decision RPC is missing';
  END IF;

  SELECT pg_catalog.pg_get_functiondef(v_function)
  INTO v_definition;

  IF position('SECURITY DEFINER' IN upper(v_definition)) = 0 THEN
    RAISE EXCEPTION 'TEST FAILED: RPC must be SECURITY DEFINER';
  END IF;

  SELECT proconfig INTO v_config
  FROM pg_catalog.pg_proc
  WHERE oid = v_function;

  IF NOT ('search_path=""' = ANY(COALESCE(v_config, ARRAY[]::text[]))) THEN
    RAISE EXCEPTION 'TEST FAILED: RPC must pin an empty search_path';
  END IF;

  IF NOT pg_catalog.has_function_privilege('authenticated', v_function, 'EXECUTE')
     OR pg_catalog.has_function_privilege('anon', v_function, 'EXECUTE')
     OR pg_catalog.has_function_privilege('service_role', v_function, 'EXECUTE') THEN
    RAISE EXCEPTION 'TEST FAILED: RPC execution grants are not least-privilege';
  END IF;

  IF pg_catalog.has_table_privilege(
       'authenticated', 'public.assessment_ai_approvals', 'INSERT'
     )
     OR pg_catalog.has_table_privilege(
       'authenticated', 'public.assessment_ai_approvals', 'UPDATE'
     )
     OR pg_catalog.has_table_privilege(
       'authenticated', 'public.assessment_ai_approvals', 'DELETE'
     ) THEN
    RAISE EXCEPTION 'TEST FAILED: authenticated users have direct decision-table write access';
  END IF;

  IF EXISTS (
    SELECT 1
    FROM pg_catalog.pg_proc AS p
    CROSS JOIN LATERAL pg_catalog.aclexplode(
      COALESCE(p.proacl, pg_catalog.acldefault('f', p.proowner))
    ) AS privilege
    WHERE p.oid = v_function
      AND privilege.grantee = 0
      AND privilege.privilege_type = 'EXECUTE'
  ) THEN
    RAISE EXCEPTION 'TEST FAILED: PUBLIC has execute privilege on the trainer decision RPC';
  END IF;

  IF EXISTS (
    SELECT 1
    FROM unnest(COALESCE(
      (SELECT proargnames FROM pg_catalog.pg_proc WHERE oid = v_function),
      ARRAY[]::text[]
    )) AS argument_name
    WHERE argument_name = 'reviewer_id'
  ) THEN
    RAISE EXCEPTION 'TEST FAILED: reviewer identity must not be a caller-supplied argument';
  END IF;

  RAISE NOTICE 'PASS: RPC security-definer and empty-search-path contract';
  RAISE NOTICE 'PASS: least-privilege execute grants and no direct decision-table writes';
  RAISE NOTICE 'PASS: reviewer identity is not a caller-supplied parameter';
END;
$privilege_assertions$;

RESET ROLE;

-- ---------------------------------------------------------------------------
-- 8. Evaluation lifecycle and attempt-state rejection
-- ---------------------------------------------------------------------------

-- Complete the second formal evaluation, then move the attempt through the
-- protected trainer-review transition. A completed AI run is still not
-- decidable after the attempt leaves AWAITING_REVIEW.
SET LOCAL ROLE service_role;
SELECT set_config('request.jwt.claim.role', 'service_role', true);
SELECT set_config(
  'request.jwt.claim.sub',
  '81000000-0000-4000-8000-000000000002',
  true
);

SELECT public.complete_assessment_ai_evaluation(
  (SELECT id FROM ai_decision_test_ids WHERE key = 'running_evaluation'),
  '81000000-0000-4000-8000-000000000002'
);

RESET ROLE;

INSERT INTO assessment_private.attempt_operations (
  transaction_id, assessment_id, attempt_id, operation, actor_id,
  operation_reason
)
SELECT
  txid_current(),
  '83000000-0000-4000-8000-000000000001',
  id,
  'TRAINER_REVIEW',
  '81000000-0000-4000-8000-000000000002',
  'Move isolated test attempt beyond the awaiting-review state.'
FROM ai_decision_test_ids
WHERE key = 'formal_attempt';

SELECT set_config(
  'request.jwt.claim.sub',
  '81000000-0000-4000-8000-000000000002',
  true
);
SELECT set_config('request.jwt.claim.role', 'authenticated', true);

UPDATE public.assessment_attempts
SET status = 'REVIEWED',
    completed_at = now()
WHERE id = (SELECT id FROM ai_decision_test_ids WHERE key = 'formal_attempt')
  AND status = 'AWAITING_REVIEW';

SET LOCAL ROLE authenticated;

SELECT pg_temp.expect_ai_decision_error(
  (SELECT id FROM ai_decision_test_ids WHERE key = 'running_item'),
  'APPROVED', 6, NULL, 'Feedback', NULL, '55000',
  'attempt outside AWAITING_REVIEW cannot receive an AI decision'
);

DO $final_assertions$
BEGIN
  IF (
    SELECT status
    FROM public.assessment_attempts
    WHERE id = (SELECT id FROM ai_decision_test_ids WHERE key = 'formal_attempt')
  ) <> 'REVIEWED' THEN
    RAISE EXCEPTION 'TEST FIXTURE FAILED: formal attempt did not leave AWAITING_REVIEW';
  END IF;

  RAISE NOTICE 'PASS: completed AI evaluation cannot be decided after attempt review closes';
END;
$final_assertions$;

RESET ROLE;
ROLLBACK;

-- ============================================================================
-- Separate-session concurrency check (run only on a disposable database)
-- ============================================================================
-- 1. Prepare one completed evaluation item with no decision history.
-- 2. In session A, begin a transaction and call submit_assessment_ai_decision
--    for that item; leave the transaction open after the RPC returns.
-- 3. In session B, call submit_assessment_ai_decision for the same item.
--    Session B must wait on the item row lock.
-- 4. Commit session A. Session B must then complete with the next decision
--    number, not a duplicate. Verify the history has decision_number 1 and 2.
-- 5. Roll back/reset the disposable database after the check.
