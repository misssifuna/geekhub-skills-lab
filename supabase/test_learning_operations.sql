-- GeekHub Skills Lab: learning operations RPC behavioural tests.
--
-- Run after the two Stage 4 learning migrations, inside the same outer
-- transaction. This suite creates isolated fixtures and ends with ROLLBACK.
-- It does not modify existing GeekHub member accounts.
--
-- Coverage:
--   * Self-enrolment and manager-assigned enrolment
--   * Duplicate, ineligible, and unauthorized enrolment attempts
--   * Learner and manager withdrawal; terminal-state restrictions
--   * Lesson start, repeat start, completion, and authorization
--   * Pathway completion requirements
--   * Competency evidence submission and amendment
--   * Evidence review decisions and review-history records
--   * Global and department-scoped trainer authorization

-- ---------------------------------------------------------------------------
-- 1. Isolated temporary identities
-- ---------------------------------------------------------------------------

INSERT INTO auth.users (id, email, raw_user_meta_data)
VALUES
  ('10000000-0000-4000-8000-000000000001',
   'operations-learner-one@example.invalid',
   '{"full_name":"Operations Learner One"}'::jsonb),
  ('10000000-0000-4000-8000-000000000002',
   'operations-learner-two@example.invalid',
   '{"full_name":"Operations Learner Two"}'::jsonb),
  ('10000000-0000-4000-8000-000000000003',
   'operations-global-trainer@example.invalid',
   '{"full_name":"Operations Global Trainer"}'::jsonb),
  ('10000000-0000-4000-8000-000000000004',
   'operations-department-trainer@example.invalid',
   '{"full_name":"Operations Department Trainer"}'::jsonb),
  ('10000000-0000-4000-8000-000000000005',
   'operations-department-learner@example.invalid',
   '{"full_name":"Operations Department Learner"}'::jsonb),
  ('10000000-0000-4000-8000-000000000006',
   'operations-outsider@example.invalid',
   '{"full_name":"Operations Outsider"}'::jsonb),
  ('10000000-0000-4000-8000-000000000007',
   'operations-supervisor@example.invalid',
   '{"full_name":"Operations Supervisor"}'::jsonb);

UPDATE public.profiles
SET status = 'ACTIVE'
WHERE id IN (
  '10000000-0000-4000-8000-000000000001',
  '10000000-0000-4000-8000-000000000002',
  '10000000-0000-4000-8000-000000000003',
  '10000000-0000-4000-8000-000000000004',
  '10000000-0000-4000-8000-000000000005',
  '10000000-0000-4000-8000-000000000006',
  '10000000-0000-4000-8000-000000000007'
);

-- Global roles. The department trainer also has a global role, as required
-- by the department-role assignment guard.
INSERT INTO public.role_assignments (member_id, role)
VALUES
  ('10000000-0000-4000-8000-000000000001', 'LEARNER'),
  ('10000000-0000-4000-8000-000000000002', 'LEARNER'),
  ('10000000-0000-4000-8000-000000000003', 'TRAINER'),
  ('10000000-0000-4000-8000-000000000004', 'LEARNER'),
  ('10000000-0000-4000-8000-000000000005', 'LEARNER'),
  ('10000000-0000-4000-8000-000000000006', 'LEARNER'),
  ('10000000-0000-4000-8000-000000000007', 'SUPERVISOR');

-- ---------------------------------------------------------------------------
-- 2. Temporary department and department-scoped roles
-- ---------------------------------------------------------------------------

INSERT INTO public.departments (id, name, slug, description)
VALUES (
  '20000000-0000-4000-8000-000000000001',
  'Operations Test Department',
  'operations-test-department',
  'Temporary department for learning operations tests'
);

INSERT INTO public.member_departments (member_id, department_id)
VALUES
  ('10000000-0000-4000-8000-000000000004',
   '20000000-0000-4000-8000-000000000001'),
  ('10000000-0000-4000-8000-000000000005',
   '20000000-0000-4000-8000-000000000001');

INSERT INTO public.role_assignments (member_id, role, department_id)
VALUES
  ('10000000-0000-4000-8000-000000000004',
   'TRAINER',
   '20000000-0000-4000-8000-000000000001'),
  ('10000000-0000-4000-8000-000000000005',
   'LEARNER',
   '20000000-0000-4000-8000-000000000001');

-- ---------------------------------------------------------------------------
-- 3. Temporary pathways, modules, lessons, and competencies
-- ---------------------------------------------------------------------------

INSERT INTO public.learning_pathways
  (id, title, slug, description, pathway_type, status, created_by, published_at)
VALUES
  (
    '30000000-0000-4000-8000-000000000001',
    'Operations Shared Test Pathway',
    'operations-shared-test-pathway',
    'Temporary shared pathway for operations tests',
    'SHARED',
    'DRAFT',
    '10000000-0000-4000-8000-000000000003',
    NULL
  ),
  (
    '30000000-0000-4000-8000-000000000002',
    'Operations Department Test Pathway',
    'operations-department-test-pathway',
    'Temporary departmental pathway for operations tests',
    'DEPARTMENTAL',
    'DRAFT',
    '10000000-0000-4000-8000-000000000003',
    NULL
  ),
  (
    '30000000-0000-4000-8000-000000000003',
    'Operations Speciality Test Pathway',
    'operations-speciality-test-pathway',
    'Temporary speciality pathway for enrolment rejection tests',
    'SPECIALITY',
    'DRAFT',
    '10000000-0000-4000-8000-000000000003',
    NULL
  );

INSERT INTO public.pathway_departments (pathway_id, department_id, added_by)
VALUES (
  '30000000-0000-4000-8000-000000000002',
  '20000000-0000-4000-8000-000000000001',
  '10000000-0000-4000-8000-000000000003'
);

-- Publish through the lifecycle trigger after creating the department link.
UPDATE public.learning_pathways
SET status = 'PUBLISHED'
WHERE id IN (
  '30000000-0000-4000-8000-000000000001',
  '30000000-0000-4000-8000-000000000002',
  '30000000-0000-4000-8000-000000000003'
);

INSERT INTO public.learning_modules (id, pathway_id, title, summary, position)
VALUES
  (
    '40000000-0000-4000-8000-000000000001',
    '30000000-0000-4000-8000-000000000001',
    'Shared Test Module',
    'Module for shared pathway tests',
    1
  ),
  (
    '40000000-0000-4000-8000-000000000002',
    '30000000-0000-4000-8000-000000000002',
    'Department Test Module',
    'Module for departmental pathway tests',
    1
  );

INSERT INTO public.learning_lessons
  (id, module_id, title, summary, content_markdown, position, is_required)
VALUES
  (
    '50000000-0000-4000-8000-000000000001',
    '40000000-0000-4000-8000-000000000001',
    'Operations Lesson One',
    'First required test lesson',
    'Temporary test lesson content',
    1,
    true
  ),
  (
    '50000000-0000-4000-8000-000000000002',
    '40000000-0000-4000-8000-000000000001',
    'Operations Lesson Two',
    'Second required test lesson',
    'Temporary test lesson content',
    2,
    true
  ),
  (
    '50000000-0000-4000-8000-000000000003',
    '40000000-0000-4000-8000-000000000002',
    'Department Operations Lesson',
    'Departmental test lesson',
    'Temporary departmental lesson content',
    1,
    true
  );

INSERT INTO public.competencies
  (id, name, slug, description, evidence_guidance, created_by)
VALUES
  (
    '60000000-0000-4000-8000-000000000001',
    'Operations Test Competency',
    'operations-test-competency',
    'Temporary competency for operations tests',
    'Submit a description or reference demonstrating the competency',
    '10000000-0000-4000-8000-000000000003'
  ),
  (
    '60000000-0000-4000-8000-000000000002',
    'Department Test Competency',
    'department-test-competency',
    'Temporary departmental competency',
    'Submit a description or reference demonstrating the competency',
    '10000000-0000-4000-8000-000000000003'
  );

INSERT INTO public.module_competencies (module_id, competency_id)
VALUES
  (
    '40000000-0000-4000-8000-000000000001',
    '60000000-0000-4000-8000-000000000001'
  ),
  (
    '40000000-0000-4000-8000-000000000002',
    '60000000-0000-4000-8000-000000000002'
  );

-- ---------------------------------------------------------------------------
-- 4. RPC behavioural tests under the authenticated database role
-- ---------------------------------------------------------------------------

SET LOCAL ROLE authenticated;

DO $operations_tests$
DECLARE
  v_enrolment_one uuid;
  v_enrolment_two uuid;
  v_department_enrolment uuid;
  v_lesson_progress uuid;
  v_evidence_one uuid;
  v_evidence_two uuid;
  v_department_evidence uuid;
  v_result uuid;
  v_history_count integer;
BEGIN
  -- A. Learner self-enrolment.
  PERFORM set_config(
    'request.jwt.claim.sub',
    '10000000-0000-4000-8000-000000000001',
    true
  );

  v_enrolment_one := public.learning_self_enrol(
    '30000000-0000-4000-8000-000000000001'
  );

  IF v_enrolment_one IS NULL THEN
    RAISE EXCEPTION 'TEST FAILED: self-enrolment returned NULL';
  END IF;

  RAISE NOTICE 'PASS: eligible learner can self-enrol';

  -- Duplicate active enrolment must be rejected.
  BEGIN
    PERFORM public.learning_self_enrol(
      '30000000-0000-4000-8000-000000000001'
    );
    RAISE EXCEPTION 'TEST FAILED: duplicate self-enrolment was accepted'
      USING ERRCODE = 'ZX001';
  EXCEPTION WHEN SQLSTATE '23505' THEN
    IF SQLSTATE = 'ZX001' THEN RAISE; END IF;
    RAISE NOTICE 'PASS: duplicate active self-enrolment rejected';
  END;

  -- Speciality pathways cannot be self-enrolled.
  BEGIN
    PERFORM public.learning_self_enrol(
      '30000000-0000-4000-8000-000000000003'
    );
    RAISE EXCEPTION 'TEST FAILED: speciality self-enrolment was accepted'
      USING ERRCODE = 'ZX001';
  EXCEPTION WHEN SQLSTATE '42501' THEN
    IF SQLSTATE = 'ZX001' THEN RAISE; END IF;
    RAISE NOTICE 'PASS: speciality self-enrolment rejected';
  END;

  -- A supervisor is not an eligible learner.
  PERFORM set_config(
    'request.jwt.claim.sub',
    '10000000-0000-4000-8000-000000000007',
    true
  );

  BEGIN
    PERFORM public.learning_self_enrol(
      '30000000-0000-4000-8000-000000000001'
    );
    RAISE EXCEPTION 'TEST FAILED: ineligible supervisor enrolled'
      USING ERRCODE = 'ZX001';
  EXCEPTION WHEN SQLSTATE '42501' THEN
    IF SQLSTATE = 'ZX001' THEN RAISE; END IF;
    RAISE NOTICE 'PASS: ineligible user cannot self-enrol';
  END;

  -- B. Global trainer assignment and authorization.
  PERFORM set_config(
    'request.jwt.claim.sub',
    '10000000-0000-4000-8000-000000000003',
    true
  );

  v_enrolment_two := public.learning_assign_learner(
    '30000000-0000-4000-8000-000000000001',
    '10000000-0000-4000-8000-000000000002'
  );

  IF v_enrolment_two IS NULL THEN
    RAISE EXCEPTION 'TEST FAILED: manager assignment returned NULL';
  END IF;

  RAISE NOTICE 'PASS: global trainer can assign an eligible learner';

  -- C. Lesson progress: start, repeat start, and complete.
  PERFORM set_config(
    'request.jwt.claim.sub',
    '10000000-0000-4000-8000-000000000001',
    true
  );

  v_lesson_progress := public.learning_start_lesson(
    '50000000-0000-4000-8000-000000000001'
  );

  IF v_lesson_progress IS NULL THEN
    RAISE EXCEPTION 'TEST FAILED: lesson start returned NULL';
  END IF;

  IF public.learning_start_lesson(
    '50000000-0000-4000-8000-000000000001'
  ) IS NULL THEN
    RAISE EXCEPTION 'TEST FAILED: repeated lesson start returned NULL';
  END IF;

  PERFORM public.learning_complete_lesson(
    '50000000-0000-4000-8000-000000000001'
  );

  RAISE NOTICE 'PASS: learner can start, revisit, and complete a lesson';

  -- Completion without starting must be rejected.
  BEGIN
    PERFORM public.learning_complete_lesson(
      '50000000-0000-4000-8000-000000000002'
    );
    RAISE EXCEPTION 'TEST FAILED: unstarted lesson was completed'
      USING ERRCODE = 'ZX001';
  EXCEPTION WHEN SQLSTATE '23514' THEN
    IF SQLSTATE = 'ZX001' THEN RAISE; END IF;
    RAISE NOTICE 'PASS: lesson cannot be completed before it is started';
  END;

  -- Another learner cannot complete a lesson without their own progress.
  PERFORM set_config(
    'request.jwt.claim.sub',
    '10000000-0000-4000-8000-000000000002',
    true
  );

  BEGIN
    PERFORM public.learning_complete_lesson(
      '50000000-0000-4000-8000-000000000001'
    );
    RAISE EXCEPTION 'TEST FAILED: another learner modified lesson progress'
      USING ERRCODE = 'ZX001';
  EXCEPTION WHEN SQLSTATE '23514' THEN
    IF SQLSTATE = 'ZX001' THEN RAISE; END IF;
    RAISE NOTICE 'PASS: learner cannot complete a lesson without their own progress';
  END;

  -- D. Pathway completion must reject incomplete required lessons.
  PERFORM set_config(
    'request.jwt.claim.sub',
    '10000000-0000-4000-8000-000000000001',
    true
  );

  BEGIN
    PERFORM public.learning_complete_pathway_enrolment(v_enrolment_one);
    RAISE EXCEPTION 'TEST FAILED: incomplete pathway was completed'
      USING ERRCODE = 'ZX001';
  EXCEPTION WHEN SQLSTATE '23514' THEN
    IF SQLSTATE = 'ZX001' THEN RAISE; END IF;
    RAISE NOTICE 'PASS: pathway completion rejects incomplete required lessons';
  END;

  PERFORM public.learning_start_lesson(
    '50000000-0000-4000-8000-000000000002'
  );
  PERFORM public.learning_complete_lesson(
    '50000000-0000-4000-8000-000000000002'
  );
  PERFORM public.learning_complete_pathway_enrolment(v_enrolment_one);

  RAISE NOTICE 'PASS: pathway completes after all required lessons are completed';

  -- A completed enrolment is terminal and cannot be withdrawn.
  PERFORM set_config(
    'request.jwt.claim.sub',
    '10000000-0000-4000-8000-000000000003',
    true
  );

  BEGIN
    PERFORM public.learning_withdraw_enrolment(v_enrolment_one);
    RAISE EXCEPTION 'TEST FAILED: completed enrolment was withdrawn'
      USING ERRCODE = 'ZX001';
  EXCEPTION WHEN SQLSTATE '23514' THEN
    IF SQLSTATE = 'ZX001' THEN RAISE; END IF;
    RAISE NOTICE 'PASS: completed enrolment cannot be withdrawn';
  END;

  -- E. Withdrawal: unauthorized actor, learner, and manager.
  PERFORM set_config(
    'request.jwt.claim.sub',
    '10000000-0000-4000-8000-000000000001',
    true
  );

  BEGIN
    PERFORM public.learning_withdraw_enrolment(v_enrolment_two);
    RAISE EXCEPTION 'TEST FAILED: learner withdrew another learner'
      USING ERRCODE = 'ZX001';
  EXCEPTION WHEN SQLSTATE '42501' THEN
    IF SQLSTATE = 'ZX001' THEN RAISE; END IF;
    RAISE NOTICE 'PASS: learner cannot withdraw another learner';
  END;

  PERFORM set_config(
    'request.jwt.claim.sub',
    '10000000-0000-4000-8000-000000000002',
    true
  );

  PERFORM public.learning_withdraw_enrolment(v_enrolment_two);
  RAISE NOTICE 'PASS: learner can withdraw own active enrolment';

  -- A second withdrawal must be rejected.
  BEGIN
    PERFORM public.learning_withdraw_enrolment(v_enrolment_two);
    RAISE EXCEPTION 'TEST FAILED: repeated withdrawal was accepted'
      USING ERRCODE = 'ZX001';
  EXCEPTION WHEN SQLSTATE '23514' THEN
    IF SQLSTATE = 'ZX001' THEN RAISE; END IF;
    RAISE NOTICE 'PASS: terminal withdrawn enrolment cannot be withdrawn again';
  END;

  -- Manager-assigned enrolment can be withdrawn by its authorized manager.
  PERFORM set_config(
    'request.jwt.claim.sub',
    '10000000-0000-4000-8000-000000000003',
    true
  );

  v_result := public.learning_assign_learner(
    '30000000-0000-4000-8000-000000000001',
    '10000000-0000-4000-8000-000000000002'
  );

  PERFORM public.learning_withdraw_enrolment(v_result);
  RAISE NOTICE 'PASS: authorized global trainer can withdraw an active enrolment';

  -- F. Evidence submission and amendment.
  PERFORM set_config(
    'request.jwt.claim.sub',
    '10000000-0000-4000-8000-000000000001',
    true
  );

  v_evidence_one := public.learning_submit_competency_evidence(
    '60000000-0000-4000-8000-000000000001',
    'I completed the practical competency exercise.',
    'https://example.invalid/evidence/operations-one',
    NULL
  );

  IF v_evidence_one IS NULL THEN
    RAISE EXCEPTION 'TEST FAILED: evidence submission returned NULL';
  END IF;

  RAISE NOTICE 'PASS: learner can submit competency evidence';

  -- Empty evidence must be rejected.
  BEGIN
    PERFORM public.learning_submit_competency_evidence(
      '60000000-0000-4000-8000-000000000001',
      '   ',
      NULL,
      NULL
    );
    RAISE EXCEPTION 'TEST FAILED: empty evidence was accepted'
      USING ERRCODE = 'ZX001';
  EXCEPTION WHEN SQLSTATE '23514' THEN
    IF SQLSTATE = 'ZX001' THEN RAISE; END IF;
    RAISE NOTICE 'PASS: empty evidence submission rejected';
  END;

  PERFORM public.learning_amend_competency_evidence(
    v_evidence_one,
    'Updated description with clearer practical details.',
    'https://example.invalid/evidence/operations-one-updated'
  );

  RAISE NOTICE 'PASS: owner can amend pending evidence';

  -- Another learner cannot amend the evidence.
  PERFORM set_config(
    'request.jwt.claim.sub',
    '10000000-0000-4000-8000-000000000002',
    true
  );

  BEGIN
    PERFORM public.learning_amend_competency_evidence(
      v_evidence_one,
      'Unauthorized amendment attempt',
      NULL
    );
    RAISE EXCEPTION 'TEST FAILED: another learner amended evidence'
      USING ERRCODE = 'ZX001';
  EXCEPTION WHEN SQLSTATE 'P0002' THEN
    IF SQLSTATE = 'ZX001' THEN RAISE; END IF;
    RAISE NOTICE 'PASS: learner cannot amend another learner evidence';
  END;

  -- G. Evidence review decisions and history.
  PERFORM set_config(
    'request.jwt.claim.sub',
    '10000000-0000-4000-8000-000000000003',
    true
  );

  PERFORM public.learning_review_competency_evidence(
    v_evidence_one,
    'ACHIEVED',
    'Evidence demonstrates the required competency.'
  );

  RAISE NOTICE 'PASS: authorized global trainer can mark evidence ACHIEVED';

  -- A second evidence item exercises NOT_YET_DEMONSTRATED.
  PERFORM set_config(
    'request.jwt.claim.sub',
    '10000000-0000-4000-8000-000000000001',
    true
  );

  v_evidence_two := public.learning_submit_competency_evidence(
    '60000000-0000-4000-8000-000000000001',
    'Initial evidence requiring further demonstration.',
    NULL,
    NULL
  );

  PERFORM set_config(
    'request.jwt.claim.sub',
    '10000000-0000-4000-8000-000000000003',
    true
  );

  PERFORM public.learning_review_competency_evidence(
    v_evidence_two,
    'NOT_YET_DEMONSTRATED',
    'More practical evidence is required.'
  );

  RAISE NOTICE 'PASS: authorized trainer can mark evidence NOT_YET_DEMONSTRATED';

  -- An achieved competency can be revoked with a reason.
  PERFORM public.learning_review_competency_evidence(
    v_evidence_one,
    'REVOKED',
    'The original achievement requires revocation after reassessment.'
  );

  RAISE NOTICE 'PASS: achieved competency can be revoked with a reason';

  -- Reviewed evidence is no longer pending and cannot be amended.
  PERFORM set_config(
    'request.jwt.claim.sub',
    '10000000-0000-4000-8000-000000000001',
    true
  );

  BEGIN
    PERFORM public.learning_amend_competency_evidence(
      v_evidence_one,
      'Attempt to amend evidence after review.',
      NULL
    );
    RAISE EXCEPTION 'TEST FAILED: reviewed evidence was amended'
      USING ERRCODE = 'ZX001';
  EXCEPTION WHEN SQLSTATE '23514' THEN
    RAISE NOTICE 'PASS: reviewed evidence cannot be amended';
  END;

  -- Restore the global trainer identity for the remaining review test.
  PERFORM set_config(
    'request.jwt.claim.sub',
    '10000000-0000-4000-8000-000000000003',
    true
  );

  -- NULL decisions must be rejected.
  BEGIN
    PERFORM public.learning_review_competency_evidence(
      v_evidence_two,
      NULL,
      'Invalid NULL decision test'
    );
    RAISE EXCEPTION 'TEST FAILED: NULL review decision was accepted'
      USING ERRCODE = 'ZX001';
  EXCEPTION WHEN SQLSTATE '23514' THEN
    IF SQLSTATE = 'ZX001' THEN RAISE; END IF;
    RAISE NOTICE 'PASS: NULL review decision rejected';
  END;

  -- H. Department trainer authorization.
  PERFORM set_config(
    'request.jwt.claim.sub',
    '10000000-0000-4000-8000-000000000004',
    true
  );

  v_department_enrolment := public.learning_assign_learner(
    '30000000-0000-4000-8000-000000000002',
    '10000000-0000-4000-8000-000000000005'
  );

  IF v_department_enrolment IS NULL THEN
    RAISE EXCEPTION 'TEST FAILED: department trainer assignment returned NULL';
  END IF;

  RAISE NOTICE 'PASS: department trainer can assign an eligible learner in the associated department';

  -- Department trainer cannot assign an outsider without the required
  -- active department membership and department LEARNER role.
  BEGIN
    PERFORM public.learning_assign_learner(
      '30000000-0000-4000-8000-000000000002',
      '10000000-0000-4000-8000-000000000006'
    );
    RAISE EXCEPTION 'TEST FAILED: department trainer assigned an outsider'
      USING ERRCODE = 'ZX001';
  EXCEPTION WHEN SQLSTATE '42501' THEN
    IF SQLSTATE = 'ZX001' THEN RAISE; END IF;
    RAISE NOTICE 'PASS: department trainer cannot assign an unauthorized outsider';
  END;

  -- Department learner submits evidence linked to the department module.
  PERFORM set_config(
    'request.jwt.claim.sub',
    '10000000-0000-4000-8000-000000000005',
    true
  );

  v_department_evidence := public.learning_submit_competency_evidence(
    '60000000-0000-4000-8000-000000000002',
    'Department learner competency evidence.',
    'https://example.invalid/evidence/department',
    '40000000-0000-4000-8000-000000000002'
  );

  -- The associated department trainer can review that learner's evidence.
  PERFORM set_config(
    'request.jwt.claim.sub',
    '10000000-0000-4000-8000-000000000004',
    true
  );

  PERFORM public.learning_review_competency_evidence(
    v_department_evidence,
    'ACHIEVED',
    'Department trainer verified the submitted evidence.'
  );

  RAISE NOTICE 'PASS: department trainer can review evidence for an eligible learner in the same department';

  -- Department trainer cannot review unlinked evidence: that requires a
  -- global ADMIN or TRAINER.
  PERFORM set_config(
    'request.jwt.claim.sub',
    '10000000-0000-4000-8000-000000000005',
    true
  );

  v_result := public.learning_submit_competency_evidence(
    '60000000-0000-4000-8000-000000000001',
    'Unlinked evidence for reviewer authorization test.',
    'https://example.invalid/evidence/unlinked',
    NULL
  );

  PERFORM set_config(
    'request.jwt.claim.sub',
    '10000000-0000-4000-8000-000000000004',
    true
  );

  BEGIN
    PERFORM public.learning_review_competency_evidence(
      v_result,
      'ACHIEVED',
      'This review should be unauthorized.'
    );
    RAISE EXCEPTION 'TEST FAILED: department trainer reviewed unlinked evidence'
      USING ERRCODE = 'ZX001';
  EXCEPTION WHEN SQLSTATE '42501' THEN
    IF SQLSTATE = 'ZX001' THEN RAISE; END IF;
    RAISE NOTICE 'PASS: department trainer cannot review unlinked evidence';
  END;

  -- I. Unauthorized learner cannot assign another learner.
  PERFORM set_config(
    'request.jwt.claim.sub',
    '10000000-0000-4000-8000-000000000001',
    true
  );

  BEGIN
    PERFORM public.learning_assign_learner(
      '30000000-0000-4000-8000-000000000001',
      '10000000-0000-4000-8000-000000000006'
    );
    RAISE EXCEPTION 'TEST FAILED: learner assigned another learner'
      USING ERRCODE = 'ZX001';
  EXCEPTION WHEN SQLSTATE '42501' THEN
    IF SQLSTATE = 'ZX001' THEN RAISE; END IF;
    RAISE NOTICE 'PASS: learner cannot assign another learner';
  END;

  RAISE NOTICE 'All learning operations RPC behavioural checks completed.';
END;
$operations_tests$;

-- ---------------------------------------------------------------------------
-- 5. Owner-context review-history assertions
-- ---------------------------------------------------------------------------

RESET ROLE;

DO $history_assertions$
DECLARE
  v_achieved_count integer;
  v_not_yet_count integer;
  v_revoked_count integer;
  v_department_count integer;
BEGIN
  SELECT count(*) INTO v_achieved_count
  FROM public.competency_review_history
  WHERE achievement_id IN (
    SELECT id
    FROM public.competency_achievements
    WHERE learner_id = '10000000-0000-4000-8000-000000000001'
  )
    AND new_status = 'ACHIEVED';

  SELECT count(*) INTO v_not_yet_count
  FROM public.competency_review_history
  WHERE new_status = 'NOT_YET_DEMONSTRATED'
    AND learner_id = '10000000-0000-4000-8000-000000000001';

  SELECT count(*) INTO v_revoked_count
  FROM public.competency_review_history
  WHERE new_status = 'REVOKED'
    AND learner_id = '10000000-0000-4000-8000-000000000001';

  SELECT count(*) INTO v_department_count
  FROM public.competency_review_history
  WHERE learner_id = '10000000-0000-4000-8000-000000000005'
    AND new_status = 'ACHIEVED';

  IF v_achieved_count < 1 THEN
    RAISE EXCEPTION 'TEST FAILED: ACHIEVED review history was not recorded';
  END IF;

  IF v_not_yet_count < 1 THEN
    RAISE EXCEPTION 'TEST FAILED: NOT_YET_DEMONSTRATED review history was not recorded';
  END IF;

  IF v_revoked_count < 1 THEN
    RAISE EXCEPTION 'TEST FAILED: REVOKED review history was not recorded';
  END IF;

  IF v_department_count < 1 THEN
    RAISE EXCEPTION 'TEST FAILED: department review history was not recorded';
  END IF;

  RAISE NOTICE 'PASS: review history records ACHIEVED, NOT_YET_DEMONSTRATED, and REVOKED transitions';
  RAISE NOTICE 'PASS: department-scoped review is recorded in review history';
END;
$history_assertions$;

-- This file is intentionally rollback-only. The caller must have started
-- the outer transaction before applying the temporary migration definitions.
ROLLBACK;
