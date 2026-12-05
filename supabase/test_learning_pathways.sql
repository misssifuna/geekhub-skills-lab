-- Stage 4 runtime tests: learning pathway curriculum integrity.
-- Run together with both migrations inside one outer transaction.
-- The caller MUST finish with ROLLBACK.

-- Temporary learner identity. The existing auth trigger creates the profile.
INSERT INTO auth.users (id, email, raw_user_meta_data)
VALUES (
  'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
  'stage4-test-learner@example.invalid',
  '{"full_name":"Stage 4 Test Learner"}'::jsonb
);

UPDATE public.profiles
SET status = 'ACTIVE'
WHERE id = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa';

INSERT INTO public.role_assignments (member_id, role)
VALUES (
  'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
  'LEARNER'::public.app_role
);

-- A helper that succeeds only when the tested statement is rejected
-- by the curriculum-freeze constraint.
CREATE FUNCTION pg_temp.assert_curriculum_change_blocked(
  p_statement text,
  p_description text
)
RETURNS void
LANGUAGE plpgsql
AS $$
BEGIN
  EXECUTE p_statement;

  RAISE EXCEPTION 'TEST FAILED: % was allowed after enrolment',
    p_description
    USING ERRCODE = 'P0001';
EXCEPTION
  WHEN check_violation THEN
    RAISE NOTICE 'PASS: % was blocked after enrolment', p_description;
END;
$$;

-- Create a pathway and its initial curriculum.
INSERT INTO public.learning_pathways (
  id, title, slug, description, pathway_type, created_by
)
VALUES (
  'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb',
  'Stage 4 Freeze Test',
  'stage-4-freeze-test',
  'Temporary rollback-only test pathway',
  'SHARED'::public.learning_pathway_type,
  'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa'
);

INSERT INTO public.learning_modules (id, pathway_id, title, position)
VALUES (
  'cccccccc-cccc-4ccc-8ccc-cccccccccccc',
  'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb',
  'Initial Module',
  1
);

INSERT INTO public.learning_lessons (id, module_id, title, position)
VALUES (
  'dddddddd-dddd-4ddd-8ddd-dddddddddddd',
  'cccccccc-cccc-4ccc-8ccc-cccccccccccc',
  'Initial Lesson',
  1
);

INSERT INTO public.competencies (id, name, slug)
VALUES
  (
    'eeeeeeee-eeee-4eee-8eee-eeeeeeeeeeee',
    'Test Competency One',
    'stage-4-test-competency-one'
  ),
  (
    'ffffffff-ffff-4fff-8fff-ffffffffffff',
    'Test Competency Two',
    'stage-4-test-competency-two'
  );

INSERT INTO public.module_competencies (module_id, competency_id)
VALUES (
  'cccccccc-cccc-4ccc-8ccc-cccccccccccc',
  'eeeeeeee-eeee-4eee-8eee-eeeeeeeeeeee'
);

-- Before enrolment, curriculum edits should be allowed.
UPDATE public.learning_modules
SET title = 'Updated Before Enrolment'
WHERE id = 'cccccccc-cccc-4ccc-8ccc-cccccccccccc';

UPDATE public.learning_lessons
SET title = 'Updated Before Enrolment'
WHERE id = 'dddddddd-dddd-4ddd-8ddd-dddddddddddd';

UPDATE public.module_competencies
SET competency_id = 'ffffffff-ffff-4fff-8fff-ffffffffffff'
WHERE module_id = 'cccccccc-cccc-4ccc-8ccc-cccccccccccc'
  AND competency_id = 'eeeeeeee-eeee-4eee-8eee-eeeeeeeeeeee';

INSERT INTO public.learning_lessons (id, module_id, title, position)
VALUES (
  '12121212-1212-4121-8121-121212121212',
  'cccccccc-cccc-4ccc-8ccc-cccccccccccc',
  'Temporary Lesson',
  2
);

DELETE FROM public.learning_lessons
WHERE id = '12121212-1212-4121-8121-121212121212';

INSERT INTO public.module_competencies (module_id, competency_id)
VALUES (
  'cccccccc-cccc-4ccc-8ccc-cccccccccccc',
  'eeeeeeee-eeee-4eee-8eee-eeeeeeeeeeee'
);

DELETE FROM public.module_competencies
WHERE module_id = 'cccccccc-cccc-4ccc-8ccc-cccccccccccc'
  AND competency_id = 'eeeeeeee-eeee-4eee-8eee-eeeeeeeeeeee';

DO $$ BEGIN
  RAISE NOTICE 'PASS: curriculum edits are allowed before enrolment';
END $$;

-- Publish through the real lifecycle trigger.
UPDATE public.learning_pathways
SET status = 'PUBLISHED'
WHERE id = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb';

-- Enrol the temporary learner.
INSERT INTO public.pathway_enrolments (
  pathway_id, learner_id, enrolment_method
)
VALUES (
  'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb',
  'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
  'SELF'::public.learning_enrolment_method
);

-- All curriculum mutation types must now be blocked.
SELECT pg_temp.assert_curriculum_change_blocked(
  $q$INSERT INTO public.learning_modules (pathway_id, title, position)
     VALUES ('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb', 'New Module', 2)$q$,
  'module insertion'
);

SELECT pg_temp.assert_curriculum_change_blocked(
  $q$UPDATE public.learning_modules SET title = 'Changed'
     WHERE id = 'cccccccc-cccc-4ccc-8ccc-cccccccccccc'$q$,
  'module update'
);

SELECT pg_temp.assert_curriculum_change_blocked(
  $q$DELETE FROM public.learning_modules
     WHERE id = 'cccccccc-cccc-4ccc-8ccc-cccccccccccc'$q$,
  'module deletion'
);

SELECT pg_temp.assert_curriculum_change_blocked(
  $q$INSERT INTO public.learning_lessons (module_id, title, position)
     VALUES ('cccccccc-cccc-4ccc-8ccc-cccccccccccc', 'New Lesson', 2)$q$,
  'lesson insertion'
);

SELECT pg_temp.assert_curriculum_change_blocked(
  $q$UPDATE public.learning_lessons SET title = 'Changed'
     WHERE id = 'dddddddd-dddd-4ddd-8ddd-dddddddddddd'$q$,
  'lesson update'
);

SELECT pg_temp.assert_curriculum_change_blocked(
  $q$DELETE FROM public.learning_lessons
     WHERE id = 'dddddddd-dddd-4ddd-8ddd-dddddddddddd'$q$,
  'lesson deletion'
);

SELECT pg_temp.assert_curriculum_change_blocked(
  $q$INSERT INTO public.module_competencies (module_id, competency_id)
     VALUES (
       'cccccccc-cccc-4ccc-8ccc-cccccccccccc',
       'eeeeeeee-eeee-4eee-8eee-eeeeeeeeeeee'
     )$q$,
  'competency mapping insertion'
);

SELECT pg_temp.assert_curriculum_change_blocked(
  $q$UPDATE public.module_competencies
     SET competency_id = 'eeeeeeee-eeee-4eee-8eee-eeeeeeeeeeee'
     WHERE module_id = 'cccccccc-cccc-4ccc-8ccc-cccccccccccc'
       AND competency_id = 'ffffffff-ffff-4fff-8fff-ffffffffffff'$q$,
  'competency mapping update'
);

SELECT pg_temp.assert_curriculum_change_blocked(
  $q$DELETE FROM public.module_competencies
     WHERE module_id = 'cccccccc-cccc-4ccc-8ccc-cccccccccccc'
       AND competency_id = 'ffffffff-ffff-4fff-8fff-ffffffffffff'$q$,
  'competency mapping deletion'
);

-- The freeze must remain after completion.
UPDATE public.pathway_enrolments
SET status = 'COMPLETED'
WHERE pathway_id = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb'
  AND learner_id = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa';

SELECT pg_temp.assert_curriculum_change_blocked(
  $q$UPDATE public.learning_modules SET title = 'Changed After Completion'
     WHERE id = 'cccccccc-cccc-4ccc-8ccc-cccccccccccc'$q$,
  'module update after completion'
);

-- Re-enrolment is allowed after the prior enrolment is completed.
INSERT INTO public.pathway_enrolments (
  pathway_id, learner_id, enrolment_method
)
VALUES (
  'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb',
  'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
  'SELF'::public.learning_enrolment_method
);

-- The freeze must also remain after withdrawal.
UPDATE public.pathway_enrolments
SET status = 'WITHDRAWN'
WHERE pathway_id = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb'
  AND learner_id = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa'
  AND status = 'ACTIVE';

SELECT pg_temp.assert_curriculum_change_blocked(
  $q$UPDATE public.learning_lessons SET title = 'Changed After Withdrawal'
     WHERE id = 'dddddddd-dddd-4ddd-8ddd-dddddddddddd'$q$,
  'lesson update after withdrawal'
);

-- Separate pathway with no enrolment: deleting its module should
-- cascade to its lesson and competency mapping without being blocked.
INSERT INTO public.learning_pathways (
  id, title, slug, pathway_type, created_by
)
VALUES (
  'abababab-abab-4bab-8bab-abababababab',
  'Stage 4 Cascade Test',
  'stage-4-cascade-test',
  'SHARED'::public.learning_pathway_type,
  'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa'
);

INSERT INTO public.learning_modules (id, pathway_id, title, position)
VALUES (
  'acacacac-acac-4cac-8cac-acacacacacac',
  'abababab-abab-4bab-8bab-abababababab',
  'Cascade Module',
  1
);

INSERT INTO public.learning_lessons (id, module_id, title, position)
VALUES (
  'adadadad-adad-4dad-8dad-adadadadadad',
  'acacacac-acac-4cac-8cac-acacacacacac',
  'Cascade Lesson',
  1
);

INSERT INTO public.module_competencies (module_id, competency_id)
VALUES (
  'acacacac-acac-4cac-8cac-acacacacacac',
  'eeeeeeee-eeee-4eee-8eee-eeeeeeeeeeee'
);

DELETE FROM public.learning_modules
WHERE id = 'acacacac-acac-4cac-8cac-acacacacacac';

DO $$
BEGIN
  IF EXISTS (
    SELECT 1 FROM public.learning_lessons
    WHERE id = 'adadadad-adad-4dad-8dad-adadadadadad'
  ) OR EXISTS (
    SELECT 1 FROM public.module_competencies
    WHERE module_id = 'acacacac-acac-4cac-8cac-acacacacacac'
  ) THEN
    RAISE EXCEPTION 'TEST FAILED: module cascade did not remove child records';
  END IF;

  RAISE NOTICE 'PASS: deleting an unfrozen module cascades to lessons and mappings';
END;
$$;

DO $$ BEGIN
  RAISE NOTICE 'All Stage 4 curriculum-freeze tests passed.';
END $$;
