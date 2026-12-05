-- ============================================================================
-- GeekHub Skills Lab: Stage 6 — Assessment Attempts, Marking and Results
-- ============================================================================
-- Extends Migration 1 with learner attempts, responses, practical submissions,
-- marking, trainer reviews, feedback and controlled result release.
--
-- This migration does NOT:
--   - Modify existing Stage 4 competency tables or RPCs.
--   - Create trainer-assignment tables.
--   - Award competencies or badges.
--   - Integrate an external AI provider.
--   - Change application code or UI.
-- ============================================================================

-- ---------------------------------------------------------------------------
-- 1. Assessment attempt and result types
-- ---------------------------------------------------------------------------

CREATE TYPE public.assessment_attempt_status AS ENUM (
  'IN_PROGRESS',
  'SUBMITTED',
  'AUTO_GRADED',
  'AWAITING_REVIEW',
  'REVIEWED'
);

CREATE TYPE public.assessment_review_decision AS ENUM (
  'PASSED',
  'NOT_PASSED',
  'NEEDS_REVISION'
);

CREATE TYPE public.assessment_review_type AS ENUM (
  'FORMAL_RECOMMENDATION',
  'PRACTICAL_DECISION'
);

CREATE TYPE public.assessment_feedback_source AS ENUM (
  'AUTOMATED',
  'TRAINER',
  'SYSTEM'
);

CREATE TYPE public.assessment_feedback_category AS ENUM (
  'STRENGTH',
  'IMPROVEMENT',
  'GENERAL'
);

CREATE TYPE public.assessment_result_release_status AS ENUM (
  'PROVISIONAL',
  'RELEASED'
);

-- ---------------------------------------------------------------------------
-- 2. Assessment attempts
-- ---------------------------------------------------------------------------

CREATE TABLE public.assessment_attempts (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  assessment_id uuid NOT NULL,
  assessment_version_id uuid NOT NULL,
  learner_id uuid NOT NULL
    REFERENCES public.profiles(id) ON DELETE RESTRICT,
  attempt_number smallint NOT NULL,
  status public.assessment_attempt_status NOT NULL DEFAULT 'IN_PROGRESS',
  started_at timestamptz NOT NULL DEFAULT now(),
  submitted_at timestamptz,
  completed_at timestamptz,
  initial_submitted_at timestamptz,
  reopened_at timestamptz,
  reopened_by uuid REFERENCES public.profiles(id) ON DELETE RESTRICT,
  reopening_reason text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),

  CONSTRAINT assessment_attempts_assessment_fk
    FOREIGN KEY (assessment_id)
    REFERENCES public.assessments(id) ON DELETE RESTRICT,

  CONSTRAINT assessment_attempts_version_assessment_fk
    FOREIGN KEY (assessment_version_id, assessment_id)
    REFERENCES public.assessment_versions(id, assessment_id)
    ON DELETE RESTRICT,

  CONSTRAINT assessment_attempts_number_range
    CHECK (attempt_number BETWEEN 1 AND 5),

  CONSTRAINT assessment_attempts_submission_metadata
    CHECK (
      (submitted_at IS NULL AND initial_submitted_at IS NULL)
      OR
      (submitted_at IS NOT NULL AND initial_submitted_at IS NOT NULL)
    ),

  CONSTRAINT assessment_attempts_reopening_metadata
    CHECK (
      (
        reopened_at IS NULL
        AND reopened_by IS NULL
        AND reopening_reason IS NULL
      )
      OR
      (
        reopened_at IS NOT NULL
        AND reopened_by IS NOT NULL
        AND length(trim(reopening_reason)) > 0
      )
    ),

  CONSTRAINT assessment_attempts_assessment_learner_number_unique
    UNIQUE (assessment_id, learner_id, attempt_number),

  CONSTRAINT assessment_attempts_id_version_unique
    UNIQUE (id, assessment_version_id),

  CONSTRAINT assessment_attempts_id_assessment_unique
    UNIQUE (id, assessment_id)
);

CREATE INDEX assessment_attempts_learner_assessment_idx
  ON public.assessment_attempts(learner_id, assessment_id, attempt_number);

CREATE INDEX assessment_attempts_assessment_status_idx
  ON public.assessment_attempts(assessment_id, status);

CREATE INDEX assessment_attempts_version_idx
  ON public.assessment_attempts(assessment_version_id);

-- ---------------------------------------------------------------------------
-- 3. Formal assessment responses
-- ---------------------------------------------------------------------------

CREATE TABLE public.assessment_attempt_responses (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  attempt_id uuid NOT NULL,
  assessment_version_id uuid NOT NULL,
  question_id uuid NOT NULL,
  response_value jsonb NOT NULL,
  saved_at timestamptz NOT NULL DEFAULT now(),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),

  CONSTRAINT assessment_attempt_responses_attempt_version_fk
    FOREIGN KEY (attempt_id, assessment_version_id)
    REFERENCES public.assessment_attempts(id, assessment_version_id)
    ON DELETE RESTRICT,

  CONSTRAINT assessment_attempt_responses_question_version_fk
    FOREIGN KEY (question_id, assessment_version_id)
    REFERENCES public.assessment_questions(id, assessment_version_id)
    ON DELETE RESTRICT,

  CONSTRAINT assessment_attempt_responses_value_not_null
    CHECK (jsonb_typeof(response_value) IN ('string', 'array', 'boolean')),

  CONSTRAINT assessment_attempt_responses_attempt_question_unique
    UNIQUE (attempt_id, question_id),

  CONSTRAINT assessment_attempt_responses_id_attempt_unique
    UNIQUE (id, attempt_id)
);

CREATE INDEX assessment_attempt_responses_attempt_idx
  ON public.assessment_attempt_responses(attempt_id);

-- ---------------------------------------------------------------------------
-- 4. Practical assessment submissions
-- ---------------------------------------------------------------------------

CREATE TABLE public.practical_assessment_submissions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  attempt_id uuid NOT NULL UNIQUE
    REFERENCES public.assessment_attempts(id) ON DELETE RESTRICT,
  submission_description text NOT NULL,
  evidence_reference text,
  submitted_at timestamptz NOT NULL DEFAULT now(),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  updated_by uuid REFERENCES public.profiles(id) ON DELETE RESTRICT,
  update_reason text,

  CONSTRAINT practical_assessment_submissions_description_not_blank
    CHECK (length(trim(submission_description)) > 0),

  CONSTRAINT practical_assessment_submissions_update_metadata
    CHECK (
      (updated_by IS NULL AND update_reason IS NULL)
      OR
      (
        updated_by IS NOT NULL
        AND length(trim(update_reason)) > 0
      )
    )
);

-- ---------------------------------------------------------------------------
-- 5. Question marks
-- ---------------------------------------------------------------------------

CREATE TABLE public.assessment_question_marks (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  attempt_id uuid NOT NULL,
  question_id uuid NOT NULL,
  points_earned numeric(8,2) NOT NULL,
  maximum_points numeric(8,2) NOT NULL,
  marking_method public.assessment_marking_method NOT NULL,
  feedback text,
  marked_by uuid REFERENCES public.profiles(id) ON DELETE RESTRICT,
  marked_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  updated_by uuid REFERENCES public.profiles(id) ON DELETE RESTRICT,
  update_reason text,

  CONSTRAINT assessment_question_marks_attempt_fk
    FOREIGN KEY (attempt_id)
    REFERENCES public.assessment_attempts(id) ON DELETE RESTRICT,

  CONSTRAINT assessment_question_marks_question_fk
    FOREIGN KEY (question_id)
    REFERENCES public.assessment_questions(id) ON DELETE RESTRICT,

  CONSTRAINT assessment_question_marks_points_valid
    CHECK (
      points_earned >= 0
      AND maximum_points > 0
      AND points_earned <= maximum_points
    ),

  CONSTRAINT assessment_question_marks_update_metadata
    CHECK (
      (updated_by IS NULL AND update_reason IS NULL)
      OR
      (
        updated_by IS NOT NULL
        AND length(trim(update_reason)) > 0
      )
    ),

  CONSTRAINT assessment_question_marks_attempt_question_unique
    UNIQUE (attempt_id, question_id)
);

CREATE INDEX assessment_question_marks_attempt_idx
  ON public.assessment_question_marks(attempt_id);

-- ---------------------------------------------------------------------------
-- 6. Practical rubric marks
-- ---------------------------------------------------------------------------

CREATE TABLE public.assessment_rubric_marks (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  attempt_id uuid NOT NULL
    REFERENCES public.assessment_attempts(id) ON DELETE RESTRICT,
  criterion_id uuid NOT NULL
    REFERENCES public.assessment_practical_task_marking_criteria(id)
    ON DELETE RESTRICT,
  awarded_points numeric(8,2),
  qualitative_outcome text,
  assessor_feedback text,
  assessor_id uuid REFERENCES public.profiles(id) ON DELETE RESTRICT,
  marked_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  updated_by uuid REFERENCES public.profiles(id) ON DELETE RESTRICT,
  update_reason text,

  CONSTRAINT assessment_rubric_marks_points_nonnegative
    CHECK (awarded_points IS NULL OR awarded_points >= 0),

  CONSTRAINT assessment_rubric_marks_has_outcome
    CHECK (
      awarded_points IS NOT NULL
      OR (
        qualitative_outcome IS NOT NULL
        AND length(trim(qualitative_outcome)) > 0
      )
    ),

  CONSTRAINT assessment_rubric_marks_update_metadata
    CHECK (
      (updated_by IS NULL AND update_reason IS NULL)
      OR
      (
        updated_by IS NOT NULL
        AND length(trim(update_reason)) > 0
      )
    ),

  CONSTRAINT assessment_rubric_marks_attempt_criterion_unique
    UNIQUE (attempt_id, criterion_id)
);

CREATE INDEX assessment_rubric_marks_attempt_idx
  ON public.assessment_rubric_marks(attempt_id);

-- ---------------------------------------------------------------------------
-- 7. Effective assessment marking aggregates
-- ---------------------------------------------------------------------------

CREATE TABLE public.assessment_marking_results (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  attempt_id uuid NOT NULL UNIQUE
    REFERENCES public.assessment_attempts(id) ON DELETE RESTRICT,
  total_points_earned numeric(10,2) NOT NULL,
  total_maximum_points numeric(10,2) NOT NULL,
  percentage numeric(5,2),
  requires_human_review boolean NOT NULL DEFAULT false,
  graded_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  updated_by uuid REFERENCES public.profiles(id) ON DELETE RESTRICT,
  update_reason text,

  CONSTRAINT assessment_marking_results_points_valid
    CHECK (
      total_points_earned >= 0
      AND total_maximum_points > 0
      AND total_points_earned <= total_maximum_points
    ),

  CONSTRAINT assessment_marking_results_percentage_valid
    CHECK (
      percentage IS NULL
      OR (percentage >= 0 AND percentage <= 100)
    ),

  CONSTRAINT assessment_marking_results_update_metadata
    CHECK (
      (updated_by IS NULL AND update_reason IS NULL)
      OR
      (
        updated_by IS NOT NULL
        AND length(trim(update_reason)) > 0
      )
    )
);

-- ---------------------------------------------------------------------------
-- 8. Trainer reviews
-- ---------------------------------------------------------------------------

CREATE TABLE public.assessment_attempt_reviews (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  attempt_id uuid NOT NULL UNIQUE
    REFERENCES public.assessment_attempts(id) ON DELETE RESTRICT,
  review_type public.assessment_review_type NOT NULL,
  recommendation public.assessment_review_decision,
  practical_decision public.assessment_review_decision,
  feedback text NOT NULL DEFAULT '',
  reviewer_id uuid NOT NULL
    REFERENCES public.profiles(id) ON DELETE RESTRICT,
  reviewed_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  updated_by uuid REFERENCES public.profiles(id) ON DELETE RESTRICT,
  update_reason text,

  CONSTRAINT assessment_attempt_reviews_decision_shape
    CHECK (
      (
        review_type = 'FORMAL_RECOMMENDATION'
        AND recommendation IS NOT NULL
        AND practical_decision IS NULL
      )
      OR
      (
        review_type = 'PRACTICAL_DECISION'
        AND practical_decision IS NOT NULL
        AND recommendation IS NULL
      )
    ),

  CONSTRAINT assessment_attempt_reviews_update_metadata
    CHECK (
      (updated_by IS NULL AND update_reason IS NULL)
      OR
      (
        updated_by IS NOT NULL
        AND length(trim(update_reason)) > 0
      )
    )
);

-- ---------------------------------------------------------------------------
-- 9. Structured assessment feedback
-- ---------------------------------------------------------------------------

CREATE TABLE public.assessment_feedback (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  attempt_id uuid NOT NULL
    REFERENCES public.assessment_attempts(id) ON DELETE RESTRICT,
  source public.assessment_feedback_source NOT NULL,
  author_id uuid REFERENCES public.profiles(id) ON DELETE RESTRICT,
  summary text NOT NULL DEFAULT '',
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  updated_by uuid REFERENCES public.profiles(id) ON DELETE RESTRICT,
  update_reason text,

  CONSTRAINT assessment_feedback_update_metadata
    CHECK (
      (updated_by IS NULL AND update_reason IS NULL)
      OR
      (
        updated_by IS NOT NULL
        AND length(trim(update_reason)) > 0
      )
    ),

  CONSTRAINT assessment_feedback_id_attempt_unique
    UNIQUE (id, attempt_id)
);

CREATE TABLE public.assessment_feedback_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  feedback_id uuid NOT NULL,
  attempt_id uuid NOT NULL,
  category public.assessment_feedback_category NOT NULL,
  message text NOT NULL,
  question_id uuid REFERENCES public.assessment_questions(id)
    ON DELETE RESTRICT,
  created_at timestamptz NOT NULL DEFAULT now(),

  CONSTRAINT assessment_feedback_items_feedback_attempt_fk
    FOREIGN KEY (feedback_id, attempt_id)
    REFERENCES public.assessment_feedback(id, attempt_id)
    ON DELETE RESTRICT,

  CONSTRAINT assessment_feedback_items_message_not_blank
    CHECK (length(trim(message)) > 0)
);

CREATE INDEX assessment_feedback_attempt_idx
  ON public.assessment_feedback(attempt_id);

CREATE INDEX assessment_feedback_items_feedback_idx
  ON public.assessment_feedback_items(feedback_id);

-- ---------------------------------------------------------------------------
-- 10. Effective learner-facing assessment results
-- ---------------------------------------------------------------------------

CREATE TABLE public.assessment_attempt_results (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  attempt_id uuid NOT NULL UNIQUE
    REFERENCES public.assessment_attempts(id) ON DELETE RESTRICT,
  total_points_earned numeric(10,2) NOT NULL,
  total_maximum_points numeric(10,2) NOT NULL,
  score_percentage numeric(5,2),
  outcome public.assessment_review_decision NOT NULL,
  release_status public.assessment_result_release_status
    NOT NULL DEFAULT 'PROVISIONAL',
  released_at timestamptz,
  released_by uuid REFERENCES public.profiles(id) ON DELETE RESTRICT,
  graded_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  updated_by uuid REFERENCES public.profiles(id) ON DELETE RESTRICT,
  update_reason text,

  CONSTRAINT assessment_attempt_results_points_valid
    CHECK (
      total_points_earned >= 0
      AND total_maximum_points > 0
      AND total_points_earned <= total_maximum_points
    ),

  CONSTRAINT assessment_attempt_results_percentage_valid
    CHECK (
      score_percentage IS NULL
      OR (score_percentage >= 0 AND score_percentage <= 100)
    ),

  CONSTRAINT assessment_attempt_results_release_metadata
    CHECK (
      (
        release_status = 'PROVISIONAL'
        AND released_at IS NULL
        AND released_by IS NULL
      )
      OR
      (
        release_status = 'RELEASED'
        AND released_at IS NOT NULL
        AND released_by IS NOT NULL
      )
    ),

  CONSTRAINT assessment_attempt_results_update_metadata
    CHECK (
      (updated_by IS NULL AND update_reason IS NULL)
      OR
      (
        updated_by IS NOT NULL
        AND length(trim(update_reason)) > 0
      )
    )
);

CREATE INDEX assessment_attempt_results_release_idx
  ON public.assessment_attempt_results(release_status, released_at);

-- ============================================================================
-- End of initial table definitions. Controlled operations, integrity guards,
-- RLS policies and grants follow in subsequent sections.
-- ============================================================================

-- ---------------------------------------------------------------------------
-- 11. Cross-version integrity constraints
-- ---------------------------------------------------------------------------
-- Every mark and question-linked feedback item must belong to the exact
-- assessment version used by its attempt.
--
-- Practical rubric marks must reference a criterion belonging to a task
-- in that same assessment version.

ALTER TABLE public.assessment_question_marks
  ADD COLUMN assessment_version_id uuid NOT NULL;

ALTER TABLE public.assessment_question_marks
  ADD CONSTRAINT assessment_question_marks_attempt_version_fk
    FOREIGN KEY (attempt_id, assessment_version_id)
    REFERENCES public.assessment_attempts(id, assessment_version_id)
    ON DELETE RESTRICT,
  ADD CONSTRAINT assessment_question_marks_question_version_fk
    FOREIGN KEY (question_id, assessment_version_id)
    REFERENCES public.assessment_questions(id, assessment_version_id)
    ON DELETE RESTRICT;

ALTER TABLE public.assessment_practical_task_marking_criteria
  ADD CONSTRAINT assessment_practical_criteria_id_task_unique
    UNIQUE (id, practical_task_id);

ALTER TABLE public.assessment_rubric_marks
  ADD COLUMN practical_task_id uuid NOT NULL,
  ADD COLUMN assessment_version_id uuid NOT NULL;

ALTER TABLE public.assessment_rubric_marks
  ADD CONSTRAINT assessment_rubric_marks_attempt_version_fk
    FOREIGN KEY (attempt_id, assessment_version_id)
    REFERENCES public.assessment_attempts(id, assessment_version_id)
    ON DELETE RESTRICT,
  ADD CONSTRAINT assessment_rubric_marks_task_version_fk
    FOREIGN KEY (practical_task_id, assessment_version_id)
    REFERENCES public.assessment_practical_tasks(id, assessment_version_id)
    ON DELETE RESTRICT,
  ADD CONSTRAINT assessment_rubric_marks_criterion_task_fk
    FOREIGN KEY (criterion_id, practical_task_id)
    REFERENCES public.assessment_practical_task_marking_criteria(
      id,
      practical_task_id
    )
    ON DELETE RESTRICT;

ALTER TABLE public.assessment_feedback_items
  ADD COLUMN assessment_version_id uuid NOT NULL;

ALTER TABLE public.assessment_feedback_items
  ADD CONSTRAINT assessment_feedback_items_attempt_version_fk
    FOREIGN KEY (attempt_id, assessment_version_id)
    REFERENCES public.assessment_attempts(id, assessment_version_id)
    ON DELETE RESTRICT,
  ADD CONSTRAINT assessment_feedback_items_question_version_fk
    FOREIGN KEY (question_id, assessment_version_id)
    REFERENCES public.assessment_questions(id, assessment_version_id)
    ON DELETE RESTRICT;


-- ---------------------------------------------------------------------------
-- 12. Official-attempt classification
-- ---------------------------------------------------------------------------
-- The release operation derives this value from the assessment's configured
-- official_attempt_limit. No default is used so the release operation must
-- explicitly classify every result.

ALTER TABLE public.assessment_attempt_results
  ADD COLUMN is_official_attempt boolean NOT NULL;


-- ---------------------------------------------------------------------------
-- 13. Aggregate percentage and human-review consistency
-- ---------------------------------------------------------------------------

ALTER TABLE public.assessment_marking_results
  ADD CONSTRAINT assessment_marking_results_review_percentage_consistency
    CHECK (
      (requires_human_review AND percentage IS NULL)
      OR
      (NOT requires_human_review AND percentage IS NOT NULL)
    );


-- ---------------------------------------------------------------------------
-- 14. Private transaction-scoped authorisation for attempt operations
-- ---------------------------------------------------------------------------
-- This table is separate from Migration 1's publication/archive controls.
-- Only trusted SECURITY DEFINER operations may create or consume these
-- transaction-scoped authorisation records.

CREATE TABLE assessment_private.attempt_operations (
  operation_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  transaction_id bigint NOT NULL,
  assessment_id uuid NOT NULL,
  attempt_id uuid,
  operation text NOT NULL
    CHECK (
      operation IN (
        'CREATE_ATTEMPT',
        'SAVE_RESPONSE',
        'SUBMIT_ATTEMPT',
        'SAVE_PRACTICAL_SUBMISSION',
        'AUTO_MARK',
        'TRAINER_REVIEW',
        'RELEASE_RESULT',
        'REOPEN_FORMAL_ATTEMPT',
        'CORRECT_SUBMISSION',
        'CORRECT_MARK',
        'CORRECT_REVIEW',
        'CORRECT_RESULT'
      )
    ),
  actor_id uuid NOT NULL,
  operation_reason text,
  created_at timestamptz NOT NULL DEFAULT now(),

  CONSTRAINT assessment_attempt_operations_reason_valid
    CHECK (
      operation_reason IS NULL
      OR length(trim(operation_reason)) > 0
    )
);

REVOKE ALL ON TABLE assessment_private.attempt_operations
  FROM PUBLIC, anon, authenticated, service_role;

CREATE INDEX assessment_attempt_operations_transaction_idx
  ON assessment_private.attempt_operations
    (transaction_id, assessment_id, attempt_id, operation);


-- ---------------------------------------------------------------------------
-- 15. Private attempt-operation verification helper
-- ---------------------------------------------------------------------------
-- Trigger functions use this helper to verify that a write was authorised
-- by a trusted operation in the current transaction and by the current actor.

CREATE OR REPLACE FUNCTION assessment_private.has_attempt_operation(
  p_assessment_id uuid,
  p_attempt_id uuid,
  p_operation text
)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $function$
  SELECT
    (SELECT auth.uid()) IS NOT NULL
    AND EXISTS (
      SELECT 1
      FROM assessment_private.attempt_operations AS operation
      WHERE operation.transaction_id = txid_current()
        AND operation.assessment_id = p_assessment_id
        AND operation.operation = p_operation
        AND operation.actor_id = (SELECT auth.uid())
        AND (
          operation.attempt_id IS NULL
          OR operation.attempt_id = p_attempt_id
        )
    );
$function$;

REVOKE ALL ON FUNCTION
  assessment_private.has_attempt_operation(uuid, uuid, text)
  FROM PUBLIC, anon, authenticated, service_role;


-- ---------------------------------------------------------------------------
-- 15a. Correct volatility for transaction-scoped operation verification
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION assessment_private.has_attempt_operation(
  p_assessment_id uuid,
  p_attempt_id uuid,
  p_operation text
)
RETURNS boolean
LANGUAGE sql
VOLATILE
SECURITY DEFINER
SET search_path = ''
AS $function$
  SELECT
    (SELECT auth.uid()) IS NOT NULL
    AND EXISTS (
      SELECT 1
      FROM assessment_private.attempt_operations AS operation
      WHERE operation.transaction_id = txid_current()
        AND operation.assessment_id = p_assessment_id
        AND operation.operation = p_operation
        AND operation.actor_id = (SELECT auth.uid())
        AND (
          operation.attempt_id IS NULL
          OR operation.attempt_id = p_attempt_id
        )
    );
$function$;

REVOKE ALL ON FUNCTION
  assessment_private.has_attempt_operation(uuid, uuid, text)
  FROM PUBLIC, anon, authenticated, service_role;


-- ---------------------------------------------------------------------------
-- 15b. Require exact attempt identity for operation authorisation
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION assessment_private.has_attempt_operation(
  p_assessment_id uuid,
  p_attempt_id uuid,
  p_operation text
)
RETURNS boolean
LANGUAGE sql
VOLATILE
SECURITY DEFINER
SET search_path = ''
AS $function$
  SELECT
    (SELECT auth.uid()) IS NOT NULL
    AND p_attempt_id IS NOT NULL
    AND EXISTS (
      SELECT 1
      FROM assessment_private.attempt_operations AS operation
      WHERE operation.transaction_id = txid_current()
        AND operation.assessment_id = p_assessment_id
        AND operation.attempt_id = p_attempt_id
        AND operation.operation = p_operation
        AND operation.actor_id = (SELECT auth.uid())
    );
$function$;

REVOKE ALL ON FUNCTION
  assessment_private.has_attempt_operation(uuid, uuid, text)
  FROM PUBLIC, anon, authenticated, service_role;


-- ---------------------------------------------------------------------------
-- 16. Assessment attempt lifecycle guard
-- ---------------------------------------------------------------------------
-- Direct writes cannot create, submit, reopen, grade or review attempts.
-- Trusted RPCs must first create a matching private operation record.

CREATE OR REPLACE FUNCTION assessment_private.guard_assessment_attempt_write()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_assessment_type text;
BEGIN
  IF TG_OP = 'DELETE' THEN
    RAISE EXCEPTION 'Assessment attempts cannot be deleted';
  END IF;

  IF TG_OP = 'INSERT' THEN
    IF NEW.status <> 'IN_PROGRESS'::public.assessment_attempt_status
       OR NEW.submitted_at IS NOT NULL
       OR NEW.initial_submitted_at IS NOT NULL
       OR NEW.completed_at IS NOT NULL
       OR NEW.reopened_at IS NOT NULL
       OR NEW.reopened_by IS NOT NULL
       OR NEW.reopening_reason IS NOT NULL
       OR NEW.learner_id IS DISTINCT FROM (SELECT auth.uid())
       OR NOT assessment_private.has_attempt_operation(
         NEW.assessment_id,
         NEW.id,
         'CREATE_ATTEMPT'
       )
    THEN
      RAISE EXCEPTION 'Unauthorised assessment attempt creation';
    END IF;

    RETURN NEW;
  END IF;

  IF NEW.id IS DISTINCT FROM OLD.id
     OR NEW.assessment_id IS DISTINCT FROM OLD.assessment_id
     OR NEW.assessment_version_id IS DISTINCT FROM OLD.assessment_version_id
     OR NEW.learner_id IS DISTINCT FROM OLD.learner_id
     OR NEW.attempt_number IS DISTINCT FROM OLD.attempt_number
     OR NEW.started_at IS DISTINCT FROM OLD.started_at
     OR NEW.created_at IS DISTINCT FROM OLD.created_at
  THEN
    RAISE EXCEPTION 'Assessment attempt identity fields are immutable';
  END IF;

  IF NEW.status IS NOT DISTINCT FROM OLD.status THEN
    IF NEW.submitted_at IS DISTINCT FROM OLD.submitted_at
       OR NEW.initial_submitted_at IS DISTINCT FROM OLD.initial_submitted_at
       OR NEW.completed_at IS DISTINCT FROM OLD.completed_at
       OR NEW.reopened_at IS DISTINCT FROM OLD.reopened_at
       OR NEW.reopened_by IS DISTINCT FROM OLD.reopened_by
       OR NEW.reopening_reason IS DISTINCT FROM OLD.reopening_reason
    THEN
      RAISE EXCEPTION 'Attempt lifecycle fields require a valid state transition';
    END IF;

    RAISE EXCEPTION 'Attempt updates require an authorised state transition';
  END IF;

  IF NEW.status = 'SUBMITTED'::public.assessment_attempt_status
     AND OLD.status = 'IN_PROGRESS'::public.assessment_attempt_status
  THEN
    IF NOT assessment_private.has_attempt_operation(
      OLD.assessment_id, OLD.id, 'SUBMIT_ATTEMPT'
    )
       OR NEW.submitted_at IS NULL
       OR (
         OLD.initial_submitted_at IS NULL
         AND NEW.initial_submitted_at IS DISTINCT FROM NEW.submitted_at
       )
       OR (
         OLD.initial_submitted_at IS NOT NULL
         AND NEW.initial_submitted_at IS DISTINCT FROM OLD.initial_submitted_at
       )
       OR NEW.completed_at IS NOT NULL
       OR NEW.reopened_at IS DISTINCT FROM OLD.reopened_at
       OR NEW.reopened_by IS DISTINCT FROM OLD.reopened_by
       OR NEW.reopening_reason IS DISTINCT FROM OLD.reopening_reason
    THEN
      RAISE EXCEPTION 'Unauthorised or invalid attempt submission';
    END IF;

  ELSIF NEW.status IN (
    'AUTO_GRADED'::public.assessment_attempt_status,
    'AWAITING_REVIEW'::public.assessment_attempt_status
  )
     AND OLD.status = 'SUBMITTED'::public.assessment_attempt_status
  THEN
    IF NOT assessment_private.has_attempt_operation(
      OLD.assessment_id, OLD.id, 'AUTO_MARK'
    )
       OR NEW.submitted_at IS DISTINCT FROM OLD.submitted_at
       OR NEW.initial_submitted_at IS DISTINCT FROM OLD.initial_submitted_at
       OR NEW.completed_at IS DISTINCT FROM OLD.completed_at
       OR NEW.reopened_at IS DISTINCT FROM OLD.reopened_at
       OR NEW.reopened_by IS DISTINCT FROM OLD.reopened_by
       OR NEW.reopening_reason IS DISTINCT FROM OLD.reopening_reason
    THEN
      RAISE EXCEPTION 'Unauthorised automatic marking transition';
    END IF;

  ELSIF NEW.status = 'REVIEWED'::public.assessment_attempt_status
     AND OLD.status = 'AWAITING_REVIEW'::public.assessment_attempt_status
  THEN
    IF NOT assessment_private.has_attempt_operation(
      OLD.assessment_id, OLD.id, 'TRAINER_REVIEW'
    )
       OR NEW.submitted_at IS DISTINCT FROM OLD.submitted_at
       OR NEW.initial_submitted_at IS DISTINCT FROM OLD.initial_submitted_at
       OR NEW.completed_at IS NULL
       OR NEW.reopened_at IS DISTINCT FROM OLD.reopened_at
       OR NEW.reopened_by IS DISTINCT FROM OLD.reopened_by
       OR NEW.reopening_reason IS DISTINCT FROM OLD.reopening_reason
    THEN
      RAISE EXCEPTION 'Unauthorised trainer review transition';
    END IF;

  ELSIF NEW.status = 'IN_PROGRESS'::public.assessment_attempt_status
     AND OLD.status = 'SUBMITTED'::public.assessment_attempt_status
  THEN
    SELECT assessment.assessment_type::text
      INTO v_assessment_type
    FROM public.assessments AS assessment
    WHERE assessment.id = OLD.assessment_id;

    IF v_assessment_type IS DISTINCT FROM 'FORMAL'
       OR NOT assessment_private.has_attempt_operation(
         OLD.assessment_id, OLD.id, 'REOPEN_FORMAL_ATTEMPT'
       )
       OR NEW.submitted_at IS DISTINCT FROM OLD.submitted_at
       OR NEW.initial_submitted_at IS DISTINCT FROM OLD.initial_submitted_at
       OR NEW.completed_at IS NOT NULL
       OR NEW.reopened_at IS NULL
       OR NEW.reopened_by IS DISTINCT FROM (SELECT auth.uid())
       OR NEW.reopening_reason IS NULL
       OR length(trim(NEW.reopening_reason)) = 0
    THEN
      RAISE EXCEPTION 'Unauthorised formal examination reopening';
    END IF;

  ELSE
    RAISE EXCEPTION 'Invalid assessment attempt state transition';
  END IF;

  NEW.updated_at := now();
  RETURN NEW;
END;
$function$;

REVOKE ALL ON FUNCTION
  assessment_private.guard_assessment_attempt_write()
  FROM PUBLIC, anon, authenticated, service_role;

CREATE TRIGGER assessment_attempts_lifecycle_guard
  BEFORE INSERT OR UPDATE OR DELETE
  ON public.assessment_attempts
  FOR EACH ROW
  EXECUTE FUNCTION assessment_private.guard_assessment_attempt_write();


-- ---------------------------------------------------------------------------
-- 17. Assessment response write guard
-- ---------------------------------------------------------------------------
-- Learners may save or change their own answers while an attempt is open.
-- Responses cannot be deleted or moved between attempts, questions or versions.

CREATE OR REPLACE FUNCTION assessment_private.guard_assessment_response_write()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_assessment_id uuid;
  v_learner_id uuid;
  v_attempt_status public.assessment_attempt_status;
BEGIN
  IF TG_OP = 'DELETE' THEN
    RAISE EXCEPTION 'Assessment responses cannot be deleted';
  END IF;

  IF TG_OP = 'UPDATE' THEN
    IF NEW.id IS DISTINCT FROM OLD.id
       OR NEW.attempt_id IS DISTINCT FROM OLD.attempt_id
       OR NEW.assessment_version_id IS DISTINCT FROM OLD.assessment_version_id
       OR NEW.question_id IS DISTINCT FROM OLD.question_id
       OR NEW.created_at IS DISTINCT FROM OLD.created_at
    THEN
      RAISE EXCEPTION 'Assessment response identity fields are immutable';
    END IF;
  END IF;

  SELECT
    attempt.assessment_id,
    attempt.learner_id,
    attempt.status
  INTO
    v_assessment_id,
    v_learner_id,
    v_attempt_status
  FROM public.assessment_attempts AS attempt
  WHERE attempt.id = NEW.attempt_id
    AND attempt.assessment_version_id = NEW.assessment_version_id;

  IF NOT FOUND
     OR v_learner_id IS DISTINCT FROM (SELECT auth.uid())
     OR v_attempt_status <> 'IN_PROGRESS'::public.assessment_attempt_status
     OR NOT assessment_private.has_attempt_operation(
       v_assessment_id,
       NEW.attempt_id,
       'SAVE_RESPONSE'
     )
  THEN
    RAISE EXCEPTION 'Unauthorised assessment response write';
  END IF;

  NEW.saved_at := now();
  NEW.updated_at := now();

  RETURN NEW;
END;
$function$;

REVOKE ALL ON FUNCTION
  assessment_private.guard_assessment_response_write()
  FROM PUBLIC, anon, authenticated, service_role;

CREATE TRIGGER assessment_attempt_responses_write_guard
  BEFORE INSERT OR UPDATE OR DELETE
  ON public.assessment_attempt_responses
  FOR EACH ROW
  EXECUTE FUNCTION assessment_private.guard_assessment_response_write();


-- ---------------------------------------------------------------------------
-- 18. Practical submission write guard
-- ---------------------------------------------------------------------------
-- One effective submission is retained per practical attempt.
-- Learner resubmissions update that record while the attempt is open.
-- Authorised trainer corrections are attributable and require a reason.

CREATE OR REPLACE FUNCTION assessment_private.guard_practical_submission_write()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_assessment_id uuid;
  v_pathway_id uuid;
  v_learner_id uuid;
  v_assessment_type text;
  v_attempt_status public.assessment_attempt_status;
  v_is_learner_write boolean := false;
  v_is_trainer_correction boolean := false;
BEGIN
  IF TG_OP = 'DELETE' THEN
    RAISE EXCEPTION 'Practical submissions cannot be deleted';
  END IF;

  IF TG_OP = 'UPDATE' THEN
    IF NEW.id IS DISTINCT FROM OLD.id
       OR NEW.attempt_id IS DISTINCT FROM OLD.attempt_id
       OR NEW.created_at IS DISTINCT FROM OLD.created_at
    THEN
      RAISE EXCEPTION 'Practical submission identity fields are immutable';
    END IF;
  END IF;

  SELECT
    attempt.assessment_id,
    assessment.pathway_id,
    attempt.learner_id,
    assessment.assessment_type::text,
    attempt.status
  INTO
    v_assessment_id,
    v_pathway_id,
    v_learner_id,
    v_assessment_type,
    v_attempt_status
  FROM public.assessment_attempts AS attempt
  JOIN public.assessments AS assessment
    ON assessment.id = attempt.assessment_id
  WHERE attempt.id = NEW.attempt_id;

  IF NOT FOUND
     OR v_assessment_type IS DISTINCT FROM 'PRACTICAL'
  THEN
    RAISE EXCEPTION 'Submission does not belong to a practical assessment';
  END IF;

  v_is_learner_write :=
    v_learner_id = (SELECT auth.uid())
    AND v_attempt_status = 'IN_PROGRESS'::public.assessment_attempt_status
    AND assessment_private.has_attempt_operation(
      v_assessment_id,
      NEW.attempt_id,
      'SAVE_PRACTICAL_SUBMISSION'
    );

  v_is_trainer_correction :=
    TG_OP = 'UPDATE'
    AND assessment_private.has_attempt_operation(
      v_assessment_id,
      NEW.attempt_id,
      'CORRECT_SUBMISSION'
    )
    AND public.learning_can_review_pathway_learner(
      v_pathway_id,
      v_learner_id
    )
    AND NEW.updated_by = (SELECT auth.uid())
    AND NEW.update_reason IS NOT NULL
    AND length(trim(NEW.update_reason)) > 0;

  IF NOT v_is_learner_write AND NOT v_is_trainer_correction THEN
    RAISE EXCEPTION 'Unauthorised practical submission write';
  END IF;

  IF v_is_trainer_correction THEN
    NEW.updated_at := now();
  ELSE
    NEW.updated_by := NULL;
    NEW.update_reason := NULL;
    NEW.updated_at := now();
  END IF;

  RETURN NEW;
END;
$function$;

REVOKE ALL ON FUNCTION
  assessment_private.guard_practical_submission_write()
  FROM PUBLIC, anon, authenticated, service_role;

CREATE TRIGGER practical_assessment_submissions_write_guard
  BEFORE INSERT OR UPDATE OR DELETE
  ON public.practical_assessment_submissions
  FOR EACH ROW
  EXECUTE FUNCTION assessment_private.guard_practical_submission_write();


-- ---------------------------------------------------------------------------
-- 19. Question mark write guard
-- ---------------------------------------------------------------------------
-- Marks are tied to the exact question version used by the attempt.
-- Automatic and manual marking paths remain distinct.
-- Corrections require an authorised operation and a reason.

CREATE OR REPLACE FUNCTION assessment_private.guard_question_mark_write()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_assessment_id uuid;
  v_pathway_id uuid;
  v_learner_id uuid;
  v_attempt_status public.assessment_attempt_status;
  v_question_points numeric(8,2);
  v_question_method public.assessment_marking_method;
  v_is_automatic boolean := false;
  v_is_trainer_mark boolean := false;
  v_is_correction boolean := false;
BEGIN
  IF TG_OP = 'DELETE' THEN
    RAISE EXCEPTION 'Question marks cannot be deleted';
  END IF;

  IF TG_OP = 'UPDATE' THEN
    IF NEW.id IS DISTINCT FROM OLD.id
       OR NEW.attempt_id IS DISTINCT FROM OLD.attempt_id
       OR NEW.assessment_version_id IS DISTINCT FROM OLD.assessment_version_id
       OR NEW.question_id IS DISTINCT FROM OLD.question_id
       OR NEW.created_at IS DISTINCT FROM OLD.created_at
    THEN
      RAISE EXCEPTION 'Question mark identity fields are immutable';
    END IF;
  END IF;

  SELECT
    attempt.assessment_id,
    assessment.pathway_id,
    attempt.learner_id,
    attempt.status
  INTO
    v_assessment_id,
    v_pathway_id,
    v_learner_id,
    v_attempt_status
  FROM public.assessment_attempts AS attempt
  JOIN public.assessments AS assessment
    ON assessment.id = attempt.assessment_id
  WHERE attempt.id = NEW.attempt_id
    AND attempt.assessment_version_id = NEW.assessment_version_id;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Question mark attempt/version mismatch';
  END IF;

  SELECT question.points, question.marking_method
  INTO v_question_points, v_question_method
  FROM public.assessment_questions AS question
  WHERE question.id = NEW.question_id
    AND question.assessment_version_id = NEW.assessment_version_id;

  IF NOT FOUND
     OR NEW.maximum_points IS DISTINCT FROM v_question_points
     OR NEW.marking_method IS DISTINCT FROM v_question_method
  THEN
    RAISE EXCEPTION 'Question mark does not match published question configuration';
  END IF;

  v_is_automatic :=
    v_question_method = 'AUTOMATIC'::public.assessment_marking_method
    AND v_attempt_status IN (
      'SUBMITTED'::public.assessment_attempt_status,
      'AUTO_GRADED'::public.assessment_attempt_status
    )
    AND assessment_private.has_attempt_operation(
      v_assessment_id,
      NEW.attempt_id,
      'AUTO_MARK'
    )
    AND NEW.marked_by IS NULL;

  v_is_trainer_mark :=
    v_question_method = 'MANUAL'::public.assessment_marking_method
    AND v_attempt_status IN (
      'SUBMITTED'::public.assessment_attempt_status,
      'AWAITING_REVIEW'::public.assessment_attempt_status
    )
    AND assessment_private.has_attempt_operation(
      v_assessment_id,
      NEW.attempt_id,
      'TRAINER_REVIEW'
    )
    AND public.learning_can_review_pathway_learner(
      v_pathway_id,
      v_learner_id
    )
    AND NEW.marked_by = (SELECT auth.uid());

  v_is_correction :=
    TG_OP = 'UPDATE'
    AND assessment_private.has_attempt_operation(
      v_assessment_id,
      NEW.attempt_id,
      'CORRECT_MARK'
    )
    AND public.learning_can_review_pathway_learner(
      v_pathway_id,
      v_learner_id
    )
    AND NEW.updated_by = (SELECT auth.uid())
    AND NEW.update_reason IS NOT NULL
    AND length(trim(NEW.update_reason)) > 0;

  IF NOT v_is_automatic
     AND NOT v_is_trainer_mark
     AND NOT v_is_correction
  THEN
    RAISE EXCEPTION 'Unauthorised question mark write';
  END IF;

  IF v_is_correction THEN
    NEW.updated_at := now();
  ELSE
    NEW.updated_by := NULL;
    NEW.update_reason := NULL;
    NEW.updated_at := now();
  END IF;

  RETURN NEW;
END;
$function$;

REVOKE ALL ON FUNCTION
  assessment_private.guard_question_mark_write()
  FROM PUBLIC, anon, authenticated, service_role;

CREATE TRIGGER assessment_question_marks_write_guard
  BEFORE INSERT OR UPDATE OR DELETE
  ON public.assessment_question_marks
  FOR EACH ROW
  EXECUTE FUNCTION assessment_private.guard_question_mark_write();


-- ---------------------------------------------------------------------------
-- 20. Practical rubric mark write guard
-- ---------------------------------------------------------------------------
-- Rubric marks must belong to the exact practical task and version.
-- Initial marks are made by an authorised trainer during review.
-- Existing marks can only be changed through an authorised correction.

CREATE OR REPLACE FUNCTION assessment_private.guard_rubric_mark_write()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_assessment_id uuid;
  v_pathway_id uuid;
  v_learner_id uuid;
  v_attempt_status public.assessment_attempt_status;
  v_assessment_type text;
  v_criterion_maximum numeric(8,2);
  v_is_initial_mark boolean := false;
  v_is_correction boolean := false;
BEGIN
  IF TG_OP = 'DELETE' THEN
    RAISE EXCEPTION 'Practical rubric marks cannot be deleted';
  END IF;

  IF TG_OP = 'UPDATE' THEN
    IF NEW.id IS DISTINCT FROM OLD.id
       OR NEW.attempt_id IS DISTINCT FROM OLD.attempt_id
       OR NEW.assessment_version_id IS DISTINCT FROM OLD.assessment_version_id
       OR NEW.practical_task_id IS DISTINCT FROM OLD.practical_task_id
       OR NEW.criterion_id IS DISTINCT FROM OLD.criterion_id
       OR NEW.created_at IS DISTINCT FROM OLD.created_at
    THEN
      RAISE EXCEPTION 'Rubric mark identity fields are immutable';
    END IF;
  END IF;

  SELECT
    attempt.assessment_id,
    assessment.pathway_id,
    attempt.learner_id,
    attempt.status,
    assessment.assessment_type::text
  INTO
    v_assessment_id,
    v_pathway_id,
    v_learner_id,
    v_attempt_status,
    v_assessment_type
  FROM public.assessment_attempts AS attempt
  JOIN public.assessments AS assessment
    ON assessment.id = attempt.assessment_id
  WHERE attempt.id = NEW.attempt_id
    AND attempt.assessment_version_id = NEW.assessment_version_id;

  IF NOT FOUND
     OR v_assessment_type IS DISTINCT FROM 'PRACTICAL'
  THEN
    RAISE EXCEPTION 'Rubric mark must belong to a practical assessment attempt';
  END IF;

  SELECT criterion.maximum_points
  INTO v_criterion_maximum
  FROM public.assessment_practical_task_marking_criteria AS criterion
  WHERE criterion.id = NEW.criterion_id
    AND criterion.practical_task_id = NEW.practical_task_id;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Rubric criterion does not belong to the supplied task';
  END IF;

  IF NEW.awarded_points IS NOT NULL
     AND NEW.awarded_points > v_criterion_maximum
  THEN
    RAISE EXCEPTION 'Rubric mark exceeds the criterion maximum points';
  END IF;

  v_is_initial_mark :=
    TG_OP = 'INSERT'
    AND v_attempt_status = 'AWAITING_REVIEW'::public.assessment_attempt_status
    AND assessment_private.has_attempt_operation(
      v_assessment_id,
      NEW.attempt_id,
      'TRAINER_REVIEW'
    )
    AND public.learning_can_review_pathway_learner(
      v_pathway_id,
      v_learner_id
    )
    AND NEW.assessor_id = (SELECT auth.uid());

  v_is_correction :=
    TG_OP = 'UPDATE'
    AND assessment_private.has_attempt_operation(
      v_assessment_id,
      NEW.attempt_id,
      'CORRECT_MARK'
    )
    AND public.learning_can_review_pathway_learner(
      v_pathway_id,
      v_learner_id
    )
    AND NEW.updated_by = (SELECT auth.uid())
    AND NEW.update_reason IS NOT NULL
    AND length(trim(NEW.update_reason)) > 0;

  IF NOT v_is_initial_mark AND NOT v_is_correction THEN
    RAISE EXCEPTION 'Unauthorised practical rubric mark write';
  END IF;

  IF v_is_initial_mark THEN
    NEW.updated_by := NULL;
    NEW.update_reason := NULL;
  END IF;

  NEW.updated_at := now();

  RETURN NEW;
END;
$function$;

REVOKE ALL ON FUNCTION
  assessment_private.guard_rubric_mark_write()
  FROM PUBLIC, anon, authenticated, service_role;

CREATE TRIGGER assessment_rubric_marks_write_guard
  BEFORE INSERT OR UPDATE OR DELETE
  ON public.assessment_rubric_marks
  FOR EACH ROW
  EXECUTE FUNCTION assessment_private.guard_rubric_mark_write();


-- ---------------------------------------------------------------------------
-- 21. Aggregate marking result write guard
-- ---------------------------------------------------------------------------
-- Aggregate values must reconcile with the exact version's questions
-- and their effective marks. Practical rubric marks are not included.

CREATE OR REPLACE FUNCTION assessment_private.guard_marking_result_write()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_assessment_id uuid;
  v_attempt_status public.assessment_attempt_status;
  v_question_count integer;
  v_objective_count integer;
  v_missing_objective_count integer;
  v_missing_manual_count integer;
  v_total_earned numeric(10,2);
  v_total_maximum numeric(10,2);
  v_expected_percentage numeric(5,2);
  v_operation_allowed boolean := false;
  v_is_correction boolean := false;
BEGIN
  IF TG_OP = 'DELETE' THEN
    RAISE EXCEPTION 'Marking aggregates cannot be deleted';
  END IF;

  IF TG_OP = 'UPDATE' THEN
    IF NEW.id IS DISTINCT FROM OLD.id
       OR NEW.attempt_id IS DISTINCT FROM OLD.attempt_id
    THEN
      RAISE EXCEPTION 'Marking aggregate identity fields are immutable';
    END IF;
  END IF;

  SELECT attempt.assessment_id, attempt.status
  INTO v_assessment_id, v_attempt_status
  FROM public.assessment_attempts AS attempt
  WHERE attempt.id = NEW.attempt_id;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Marking aggregate attempt does not exist';
  END IF;

  SELECT
    count(*)::integer,
    count(*) FILTER (
      WHERE question.marking_method = 'AUTOMATIC'::public.assessment_marking_method
    )::integer,
    count(*) FILTER (
      WHERE question.marking_method = 'AUTOMATIC'::public.assessment_marking_method
        AND mark.id IS NULL
    )::integer,
    count(*) FILTER (
      WHERE question.marking_method = 'MANUAL'::public.assessment_marking_method
        AND mark.id IS NULL
    )::integer,
    COALESCE(sum(mark.points_earned), 0)::numeric(10,2),
    COALESCE(sum(question.points), 0)::numeric(10,2)
  INTO
    v_question_count,
    v_objective_count,
    v_missing_objective_count,
    v_missing_manual_count,
    v_total_earned,
    v_total_maximum
  FROM public.assessment_questions AS question
  JOIN public.assessment_attempts AS attempt
    ON attempt.id = NEW.attempt_id
   AND attempt.assessment_version_id = question.assessment_version_id
  LEFT JOIN public.assessment_question_marks AS mark
    ON mark.attempt_id = attempt.id
   AND mark.question_id = question.id;

  IF v_question_count = 0 OR v_total_maximum <= 0 THEN
    RAISE EXCEPTION 'Cannot aggregate an assessment without positively scored questions';
  END IF;

  IF v_missing_objective_count > 0 THEN
    RAISE EXCEPTION 'Every objective question must have an automatic mark';
  END IF;

  IF NEW.total_points_earned IS DISTINCT FROM v_total_earned
     OR NEW.total_maximum_points IS DISTINCT FROM v_total_maximum
     OR NEW.requires_human_review IS DISTINCT FROM (v_missing_manual_count > 0)
  THEN
    RAISE EXCEPTION 'Marking aggregate does not match effective question marks';
  END IF;

  IF v_missing_manual_count > 0 THEN
    IF NEW.percentage IS NOT NULL THEN
      RAISE EXCEPTION 'Percentage must remain unavailable while manual marking is outstanding';
    END IF;
  ELSE
    v_expected_percentage :=
      round((v_total_earned / v_total_maximum) * 100, 2)::numeric(5,2);

    IF NEW.percentage IS DISTINCT FROM v_expected_percentage THEN
      RAISE EXCEPTION 'Marking aggregate percentage is incorrect';
    END IF;
  END IF;

  v_is_correction :=
    TG_OP = 'UPDATE'
    AND assessment_private.has_attempt_operation(
      v_assessment_id,
      NEW.attempt_id,
      'CORRECT_MARK'
    )
    AND NEW.updated_by = (SELECT auth.uid())
    AND NEW.update_reason IS NOT NULL
    AND length(trim(NEW.update_reason)) > 0;

  v_operation_allowed :=
    (
      TG_OP = 'INSERT'
      AND v_attempt_status = 'SUBMITTED'::public.assessment_attempt_status
      AND assessment_private.has_attempt_operation(
        v_assessment_id,
        NEW.attempt_id,
        'AUTO_MARK'
      )
    )
    OR
    (
      TG_OP = 'UPDATE'
      AND v_attempt_status = 'AWAITING_REVIEW'::public.assessment_attempt_status
      AND assessment_private.has_attempt_operation(
        v_assessment_id,
        NEW.attempt_id,
        'TRAINER_REVIEW'
      )
    )
    OR v_is_correction;

  IF NOT v_operation_allowed THEN
    RAISE EXCEPTION 'Unauthorised marking aggregate write';
  END IF;

  IF v_is_correction THEN
    NEW.updated_at := now();
  ELSE
    NEW.updated_by := NULL;
    NEW.update_reason := NULL;
    NEW.updated_at := now();
  END IF;

  RETURN NEW;
END;
$function$;

REVOKE ALL ON FUNCTION
  assessment_private.guard_marking_result_write()
  FROM PUBLIC, anon, authenticated, service_role;

CREATE TRIGGER assessment_marking_results_write_guard
  BEFORE INSERT OR UPDATE OR DELETE
  ON public.assessment_marking_results
  FOR EACH ROW
  EXECUTE FUNCTION assessment_private.guard_marking_result_write();


-- ---------------------------------------------------------------------------
-- 22. Trainer review write guard
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION assessment_private.guard_attempt_review_write()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_assessment_id uuid;
  v_pathway_id uuid;
  v_learner_id uuid;
  v_assessment_type public.assessment_kind;
  v_attempt_status public.assessment_attempt_status;
  v_is_correction boolean := false;
  v_operation_allowed boolean := false;
BEGIN
  IF TG_OP = 'DELETE' THEN
    RAISE EXCEPTION 'Trainer reviews cannot be deleted';
  END IF;

  IF TG_OP = 'UPDATE' THEN
    IF NEW.id IS DISTINCT FROM OLD.id
       OR NEW.attempt_id IS DISTINCT FROM OLD.attempt_id
       OR NEW.review_type IS DISTINCT FROM OLD.review_type
       OR NEW.reviewer_id IS DISTINCT FROM OLD.reviewer_id
       OR NEW.reviewed_at IS DISTINCT FROM OLD.reviewed_at
    THEN
      RAISE EXCEPTION 'Trainer review identity and original assessor fields are immutable';
    END IF;
  END IF;

  SELECT
    assessment.id,
    assessment.pathway_id,
    attempt.learner_id,
    assessment.assessment_type,
    attempt.status
  INTO
    v_assessment_id,
    v_pathway_id,
    v_learner_id,
    v_assessment_type,
    v_attempt_status
  FROM public.assessment_attempts AS attempt
  JOIN public.assessments AS assessment
    ON assessment.id = attempt.assessment_id
  WHERE attempt.id = NEW.attempt_id;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Trainer review attempt does not exist';
  END IF;

  IF (
    v_assessment_type = 'FORMAL'::public.assessment_kind
    AND NEW.review_type <> 'FORMAL_RECOMMENDATION'::public.assessment_review_type
  ) OR (
    v_assessment_type = 'PRACTICAL'::public.assessment_kind
    AND NEW.review_type <> 'PRACTICAL_DECISION'::public.assessment_review_type
  ) THEN
    RAISE EXCEPTION 'Review type does not match assessment type';
  END IF;

  IF NEW.reviewer_id IS DISTINCT FROM (SELECT auth.uid())
     OR NOT public.learning_can_review_pathway_learner(
       v_pathway_id,
       v_learner_id
     )
  THEN
    RAISE EXCEPTION 'Reviewer is not authorised for this learner and pathway';
  END IF;

  v_is_correction :=
    TG_OP = 'UPDATE'
    AND assessment_private.has_attempt_operation(
      v_assessment_id,
      NEW.attempt_id,
      'CORRECT_REVIEW'
    )
    AND NEW.updated_by = (SELECT auth.uid())
    AND NEW.update_reason IS NOT NULL
    AND length(trim(NEW.update_reason)) > 0;

  v_operation_allowed :=
    (
      TG_OP = 'INSERT'
      AND v_attempt_status = 'AWAITING_REVIEW'::public.assessment_attempt_status
      AND assessment_private.has_attempt_operation(
        v_assessment_id,
        NEW.attempt_id,
        'TRAINER_REVIEW'
      )
    )
    OR v_is_correction;

  IF NOT v_operation_allowed THEN
    RAISE EXCEPTION 'Unauthorised trainer review write or invalid attempt state';
  END IF;

  IF v_is_correction THEN
    NEW.updated_at := now();
  ELSE
    NEW.updated_by := NULL;
    NEW.update_reason := NULL;
    NEW.updated_at := now();
  END IF;

  RETURN NEW;
END;
$function$;

REVOKE ALL ON FUNCTION
  assessment_private.guard_attempt_review_write()
  FROM PUBLIC, anon, authenticated, service_role;

CREATE TRIGGER assessment_attempt_reviews_write_guard
  BEFORE INSERT OR UPDATE OR DELETE
  ON public.assessment_attempt_reviews
  FOR EACH ROW
  EXECUTE FUNCTION assessment_private.guard_attempt_review_write();


-- ---------------------------------------------------------------------------
-- 23. Atomic review/result correction pairing
-- ---------------------------------------------------------------------------
-- When a trainer review is corrected after result release, both the review
-- and its learner-facing result must be corrected in the same transaction
-- by the same authenticated actor.

CREATE TABLE assessment_private.review_result_correction_pairs (
  transaction_id bigint NOT NULL,
  attempt_id uuid NOT NULL,
  actor_id uuid NOT NULL,
  review_corrected boolean NOT NULL DEFAULT false,
  result_corrected boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now(),

  PRIMARY KEY (transaction_id, attempt_id, actor_id)
);

REVOKE ALL ON TABLE
  assessment_private.review_result_correction_pairs
  FROM PUBLIC, anon, authenticated, service_role;


CREATE OR REPLACE FUNCTION assessment_private.record_review_result_correction(
  p_attempt_id uuid,
  p_side text
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_actor_id uuid := (SELECT auth.uid());
BEGIN
  IF v_actor_id IS NULL OR p_attempt_id IS NULL THEN
    RAISE EXCEPTION 'Authenticated actor and attempt are required';
  END IF;

  IF p_side NOT IN ('REVIEW', 'RESULT') THEN
    RAISE EXCEPTION 'Invalid correction side';
  END IF;

  INSERT INTO assessment_private.review_result_correction_pairs (
    transaction_id,
    attempt_id,
    actor_id,
    review_corrected,
    result_corrected
  )
  VALUES (
    txid_current(),
    p_attempt_id,
    v_actor_id,
    p_side = 'REVIEW',
    p_side = 'RESULT'
  )
  ON CONFLICT (transaction_id, attempt_id, actor_id)
  DO UPDATE SET
    review_corrected =
      assessment_private.review_result_correction_pairs.review_corrected
      OR EXCLUDED.review_corrected,
    result_corrected =
      assessment_private.review_result_correction_pairs.result_corrected
      OR EXCLUDED.result_corrected;
END;
$function$;

REVOKE ALL ON FUNCTION
  assessment_private.record_review_result_correction(uuid, text)
  FROM PUBLIC, anon, authenticated, service_role;


CREATE OR REPLACE FUNCTION assessment_private.enforce_review_result_correction_pair()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_review_corrected boolean;
  v_result_corrected boolean;
BEGIN
  SELECT
    pair.review_corrected,
    pair.result_corrected
  INTO
    v_review_corrected,
    v_result_corrected
  FROM assessment_private.review_result_correction_pairs AS pair
  WHERE pair.transaction_id = NEW.transaction_id
    AND pair.attempt_id = NEW.attempt_id
    AND pair.actor_id = NEW.actor_id;

  -- Another deferred event may already have validated and consumed the row.
  IF NOT FOUND THEN
    RETURN NULL;
  END IF;

  IF NOT v_review_corrected OR NOT v_result_corrected THEN
    RAISE EXCEPTION
      'A released result and its corrected trainer review must be updated together';
  END IF;

  DELETE FROM assessment_private.review_result_correction_pairs AS pair
  WHERE pair.transaction_id = NEW.transaction_id
    AND pair.attempt_id = NEW.attempt_id
    AND pair.actor_id = NEW.actor_id;

  RETURN NULL;
END;
$function$;

REVOKE ALL ON FUNCTION
  assessment_private.enforce_review_result_correction_pair()
  FROM PUBLIC, anon, authenticated, service_role;


CREATE CONSTRAINT TRIGGER review_result_correction_pair_complete
  AFTER INSERT OR UPDATE
  ON assessment_private.review_result_correction_pairs
  DEFERRABLE INITIALLY DEFERRED
  FOR EACH ROW
  EXECUTE FUNCTION
    assessment_private.enforce_review_result_correction_pair();


-- ---------------------------------------------------------------------------
-- 24. Wire released review corrections to result corrections
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION assessment_private.has_review_result_correction_pair(
  p_attempt_id uuid
)
RETURNS boolean
LANGUAGE sql
VOLATILE
SECURITY DEFINER
SET search_path = ''
AS $function$
  SELECT
    (SELECT auth.uid()) IS NOT NULL
    AND EXISTS (
      SELECT 1
      FROM assessment_private.review_result_correction_pairs AS pair
      WHERE pair.transaction_id = txid_current()
        AND pair.attempt_id = p_attempt_id
        AND pair.actor_id = (SELECT auth.uid())
    );
$function$;

REVOKE ALL ON FUNCTION
  assessment_private.has_review_result_correction_pair(uuid)
  FROM PUBLIC, anon, authenticated, service_role;


CREATE OR REPLACE FUNCTION assessment_private.track_released_review_correction()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_release_status public.assessment_result_release_status;
BEGIN
  IF NEW.updated_by IS DISTINCT FROM (SELECT auth.uid())
     OR NOT assessment_private.has_attempt_operation(
       (SELECT attempt.assessment_id
        FROM public.assessment_attempts AS attempt
        WHERE attempt.id = NEW.attempt_id),
       NEW.attempt_id,
       'CORRECT_REVIEW'
     )
  THEN
    RETURN NEW;
  END IF;

  SELECT result.release_status
  INTO v_release_status
  FROM public.assessment_attempt_results AS result
  WHERE result.attempt_id = NEW.attempt_id;

  IF v_release_status = 'RELEASED'::public.assessment_result_release_status THEN
    PERFORM assessment_private.record_review_result_correction(
      NEW.attempt_id,
      'REVIEW'
    );
  END IF;

  RETURN NEW;
END;
$function$;

REVOKE ALL ON FUNCTION
  assessment_private.track_released_review_correction()
  FROM PUBLIC, anon, authenticated, service_role;


CREATE TRIGGER assessment_review_released_correction_pair
  AFTER UPDATE ON public.assessment_attempt_reviews
  FOR EACH ROW
  EXECUTE FUNCTION assessment_private.track_released_review_correction();


CREATE OR REPLACE FUNCTION assessment_private.track_paired_result_correction()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_assessment_id uuid;
BEGIN
  IF NOT assessment_private.has_review_result_correction_pair(NEW.attempt_id) THEN
    RETURN NEW;
  END IF;

  SELECT attempt.assessment_id
  INTO v_assessment_id
  FROM public.assessment_attempts AS attempt
  WHERE attempt.id = NEW.attempt_id;

  IF assessment_private.has_attempt_operation(
    v_assessment_id,
    NEW.attempt_id,
    'CORRECT_RESULT'
  )
  AND NEW.updated_by = (SELECT auth.uid())
  THEN
    PERFORM assessment_private.record_review_result_correction(
      NEW.attempt_id,
      'RESULT'
    );
  END IF;

  RETURN NEW;
END;
$function$;

REVOKE ALL ON FUNCTION
  assessment_private.track_paired_result_correction()
  FROM PUBLIC, anon, authenticated, service_role;


CREATE TRIGGER assessment_result_review_correction_pair
  AFTER UPDATE ON public.assessment_attempt_results
  FOR EACH ROW
  EXECUTE FUNCTION assessment_private.track_paired_result_correction();


-- ---------------------------------------------------------------------------
-- 25. Refined trainer review correction authority
-- ---------------------------------------------------------------------------
-- The original reviewer may correct their own review.
-- A global ADMIN may correct another review.
-- The original reviewer identity remains immutable.

CREATE OR REPLACE FUNCTION assessment_private.guard_attempt_review_write()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_assessment_id uuid;
  v_pathway_id uuid;
  v_learner_id uuid;
  v_assessment_type public.assessment_kind;
  v_attempt_status public.assessment_attempt_status;
  v_is_correction boolean := false;
  v_is_original_reviewer boolean := false;
  v_is_global_admin boolean := false;
  v_operation_allowed boolean := false;
BEGIN
  IF TG_OP = 'DELETE' THEN
    RAISE EXCEPTION 'Trainer reviews cannot be deleted';
  END IF;

  IF TG_OP = 'UPDATE' THEN
    IF NEW.id IS DISTINCT FROM OLD.id
       OR NEW.attempt_id IS DISTINCT FROM OLD.attempt_id
       OR NEW.review_type IS DISTINCT FROM OLD.review_type
       OR NEW.reviewer_id IS DISTINCT FROM OLD.reviewer_id
       OR NEW.reviewed_at IS DISTINCT FROM OLD.reviewed_at
    THEN
      RAISE EXCEPTION 'Trainer review identity and original assessor fields are immutable';
    END IF;
  END IF;

  SELECT
    assessment.id,
    assessment.pathway_id,
    attempt.learner_id,
    assessment.assessment_type,
    attempt.status
  INTO
    v_assessment_id,
    v_pathway_id,
    v_learner_id,
    v_assessment_type,
    v_attempt_status
  FROM public.assessment_attempts AS attempt
  JOIN public.assessments AS assessment
    ON assessment.id = attempt.assessment_id
  WHERE attempt.id = NEW.attempt_id;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Trainer review attempt does not exist';
  END IF;

  IF (
    v_assessment_type = 'FORMAL'::public.assessment_kind
    AND NEW.review_type <> 'FORMAL_RECOMMENDATION'::public.assessment_review_type
  ) OR (
    v_assessment_type = 'PRACTICAL'::public.assessment_kind
    AND NEW.review_type <> 'PRACTICAL_DECISION'::public.assessment_review_type
  ) THEN
    RAISE EXCEPTION 'Review type does not match assessment type';
  END IF;

  v_is_original_reviewer :=
    NEW.reviewer_id = (SELECT auth.uid());

  v_is_global_admin :=
    public.learning_has_global_role(
      (SELECT auth.uid()),
      'ADMIN'::public.app_role
    );

  IF NOT public.learning_can_review_pathway_learner(
       v_pathway_id,
       v_learner_id
     )
  THEN
    RAISE EXCEPTION 'Actor is not authorised for this learner and pathway';
  END IF;

  v_is_correction :=
    TG_OP = 'UPDATE'
    AND assessment_private.has_attempt_operation(
      v_assessment_id,
      NEW.attempt_id,
      'CORRECT_REVIEW'
    )
    AND NEW.updated_by = (SELECT auth.uid())
    AND NEW.update_reason IS NOT NULL
    AND length(trim(NEW.update_reason)) > 0
    AND (v_is_original_reviewer OR v_is_global_admin);

  v_operation_allowed :=
    (
      TG_OP = 'INSERT'
      AND v_attempt_status = 'AWAITING_REVIEW'::public.assessment_attempt_status
      AND v_is_original_reviewer
      AND assessment_private.has_attempt_operation(
        v_assessment_id,
        NEW.attempt_id,
        'TRAINER_REVIEW'
      )
    )
    OR v_is_correction;

  IF NOT v_operation_allowed THEN
    RAISE EXCEPTION 'Unauthorised trainer review write or invalid attempt state';
  END IF;

  IF v_is_correction THEN
    NEW.updated_at := now();
  ELSE
    NEW.updated_by := NULL;
    NEW.update_reason := NULL;
    NEW.updated_at := now();
  END IF;

  RETURN NEW;
END;
$function$;

REVOKE ALL ON FUNCTION
  assessment_private.guard_attempt_review_write()
  FROM PUBLIC, anon, authenticated, service_role;


-- ---------------------------------------------------------------------------
-- 26. Learner-facing result write guard
-- ---------------------------------------------------------------------------
-- Results are created only as released records after marking is complete.
-- Scores are reconciled against the effective marking aggregate.
-- Formal outcomes follow the exact attempted version's threshold.
-- Practical outcomes follow the trainer's final practical decision.
-- Corrections preserve original release metadata and require an audit reason.

CREATE OR REPLACE FUNCTION assessment_private.guard_attempt_result_write()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_assessment_id uuid;
  v_pathway_id uuid;
  v_learner_id uuid;
  v_attempt_number smallint;
  v_official_attempt_limit smallint;
  v_attempt_status public.assessment_attempt_status;
  v_assessment_type public.assessment_kind;
  v_pass_percentage numeric(5,2);
  v_marking_percentage numeric(5,2);
  v_marking_total numeric(10,2);
  v_marking_maximum numeric(10,2);
  v_requires_human_review boolean;
  v_expected_outcome public.assessment_review_decision;
  v_practical_decision public.assessment_review_decision;
  v_original_reviewer uuid;
  v_is_original_reviewer boolean := false;
  v_is_global_admin boolean := false;
  v_has_correction_pair boolean := false;
  v_is_correction boolean := false;
BEGIN
  IF TG_OP = 'DELETE' THEN
    RAISE EXCEPTION 'Learner-facing assessment results cannot be deleted';
  END IF;

  IF TG_OP = 'UPDATE' THEN
    IF NEW.id IS DISTINCT FROM OLD.id
       OR NEW.attempt_id IS DISTINCT FROM OLD.attempt_id
       OR NEW.is_official_attempt IS DISTINCT FROM OLD.is_official_attempt
       OR NEW.release_status IS DISTINCT FROM OLD.release_status
       OR NEW.released_at IS DISTINCT FROM OLD.released_at
       OR NEW.released_by IS DISTINCT FROM OLD.released_by
       OR NEW.graded_at IS DISTINCT FROM OLD.graded_at
    THEN
      RAISE EXCEPTION 'Result identity and original release metadata are immutable';
    END IF;
  END IF;

  SELECT
    attempt.assessment_id,
    assessment.pathway_id,
    attempt.learner_id,
    attempt.attempt_number,
    assessment.official_attempt_limit,
    attempt.status,
    assessment.assessment_type,
    version.pass_percentage
  INTO
    v_assessment_id,
    v_pathway_id,
    v_learner_id,
    v_attempt_number,
    v_official_attempt_limit,
    v_attempt_status,
    v_assessment_type,
    v_pass_percentage
  FROM public.assessment_attempts AS attempt
  JOIN public.assessments AS assessment
    ON assessment.id = attempt.assessment_id
  JOIN public.assessment_versions AS version
    ON version.id = attempt.assessment_version_id
   AND version.assessment_id = attempt.assessment_id
  WHERE attempt.id = NEW.attempt_id;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Result attempt does not exist';
  END IF;

  IF v_attempt_status NOT IN (
    'AUTO_GRADED'::public.assessment_attempt_status,
    'REVIEWED'::public.assessment_attempt_status
  ) THEN
    RAISE EXCEPTION 'Attempt is not in a releasable state';
  END IF;

  SELECT
    marking.percentage,
    marking.total_points_earned,
    marking.total_maximum_points,
    marking.requires_human_review
  INTO
    v_marking_percentage,
    v_marking_total,
    v_marking_maximum,
    v_requires_human_review
  FROM public.assessment_marking_results AS marking
  WHERE marking.attempt_id = NEW.attempt_id;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'A completed marking aggregate is required before result release';
  END IF;

  IF v_requires_human_review OR v_marking_percentage IS NULL THEN
    RAISE EXCEPTION 'Result cannot be released while manual marking is outstanding';
  END IF;

  IF NEW.total_points_earned IS DISTINCT FROM v_marking_total
     OR NEW.total_maximum_points IS DISTINCT FROM v_marking_maximum
     OR NEW.score_percentage IS DISTINCT FROM v_marking_percentage
  THEN
    RAISE EXCEPTION 'Learner-facing result does not match the effective marking aggregate';
  END IF;

  IF NEW.is_official_attempt IS DISTINCT FROM (
    v_attempt_number <= v_official_attempt_limit
  ) THEN
    RAISE EXCEPTION 'Official-attempt classification does not match assessment policy';
  END IF;

  IF v_assessment_type = 'FORMAL'::public.assessment_kind THEN
    IF v_pass_percentage IS NULL THEN
      RAISE EXCEPTION 'Formal assessment version requires a published pass threshold';
    END IF;

    v_expected_outcome :=
      CASE
        WHEN v_marking_percentage >= v_pass_percentage
          THEN 'PASSED'::public.assessment_review_decision
        ELSE 'NOT_PASSED'::public.assessment_review_decision
      END;

    IF v_attempt_status = 'REVIEWED'::public.assessment_attempt_status
       AND NOT EXISTS (
         SELECT 1
         FROM public.assessment_attempt_reviews AS review
         WHERE review.attempt_id = NEW.attempt_id
           AND review.review_type =
             'FORMAL_RECOMMENDATION'::public.assessment_review_type
       )
    THEN
      RAISE EXCEPTION 'Reviewed formal attempt requires its trainer review';
    END IF;

  ELSIF v_assessment_type = 'PRACTICAL'::public.assessment_kind THEN
    IF v_attempt_status <> 'REVIEWED'::public.assessment_attempt_status THEN
      RAISE EXCEPTION 'Practical result requires a completed trainer review';
    END IF;

    SELECT
      review.practical_decision,
      review.reviewer_id
    INTO
      v_practical_decision,
      v_original_reviewer
    FROM public.assessment_attempt_reviews AS review
    WHERE review.attempt_id = NEW.attempt_id
      AND review.review_type =
        'PRACTICAL_DECISION'::public.assessment_review_type;

    IF NOT FOUND OR v_practical_decision IS NULL THEN
      RAISE EXCEPTION 'Practical result requires the trainer final decision';
    END IF;

    v_expected_outcome := v_practical_decision;

  ELSE
    RAISE EXCEPTION 'Unsupported assessment type';
  END IF;

  IF NEW.outcome IS DISTINCT FROM v_expected_outcome THEN
    RAISE EXCEPTION 'Learner-facing outcome does not match assessment decision policy';
  END IF;

  IF TG_OP = 'INSERT' THEN
    IF NEW.release_status <> 'RELEASED'::public.assessment_result_release_status
       OR NEW.released_at IS NULL
       OR NEW.released_by IS DISTINCT FROM (SELECT auth.uid())
       OR NEW.updated_by IS NOT NULL
       OR NEW.update_reason IS NOT NULL
       OR NOT assessment_private.has_attempt_operation(
         v_assessment_id,
         NEW.attempt_id,
         'RELEASE_RESULT'
       )
       OR NOT public.learning_can_review_pathway_learner(
         v_pathway_id,
         v_learner_id
       )
    THEN
      RAISE EXCEPTION 'Unauthorised or invalid assessment result release';
    END IF;

    NEW.updated_at := now();
    RETURN NEW;
  END IF;

  v_has_correction_pair :=
    assessment_private.has_review_result_correction_pair(NEW.attempt_id);

  IF v_assessment_type = 'PRACTICAL'::public.assessment_kind THEN
    SELECT review.reviewer_id
    INTO v_original_reviewer
    FROM public.assessment_attempt_reviews AS review
    WHERE review.attempt_id = NEW.attempt_id
      AND review.review_type =
        'PRACTICAL_DECISION'::public.assessment_review_type;
  ELSE
    SELECT review.reviewer_id
    INTO v_original_reviewer
    FROM public.assessment_attempt_reviews AS review
    WHERE review.attempt_id = NEW.attempt_id
      AND review.review_type =
        'FORMAL_RECOMMENDATION'::public.assessment_review_type;
  END IF;

  v_is_original_reviewer :=
    v_original_reviewer IS NOT NULL
    AND v_original_reviewer = (SELECT auth.uid());

  v_is_global_admin :=
    public.learning_has_global_role(
      (SELECT auth.uid()),
      'ADMIN'::public.app_role
    );

  v_is_correction :=
    assessment_private.has_attempt_operation(
      v_assessment_id,
      NEW.attempt_id,
      'CORRECT_RESULT'
    )
    AND NEW.updated_by = (SELECT auth.uid())
    AND NEW.update_reason IS NOT NULL
    AND length(trim(NEW.update_reason)) > 0
    AND NEW.release_status = 'RELEASED'::public.assessment_result_release_status
    AND (
      (v_has_correction_pair AND (v_is_original_reviewer OR v_is_global_admin))
      OR
      (NOT v_has_correction_pair AND v_is_global_admin)
    )
    AND public.learning_can_review_pathway_learner(
      v_pathway_id,
      v_learner_id
    );

  IF NOT v_is_correction THEN
    RAISE EXCEPTION 'Unauthorised assessment result correction';
  END IF;

  NEW.updated_at := now();
  RETURN NEW;
END;
$function$;

REVOKE ALL ON FUNCTION
  assessment_private.guard_attempt_result_write()
  FROM PUBLIC, anon, authenticated, service_role;

CREATE TRIGGER assessment_attempt_results_write_guard
  BEFORE INSERT OR UPDATE OR DELETE
  ON public.assessment_attempt_results
  FOR EACH ROW
  EXECUTE FUNCTION assessment_private.guard_attempt_result_write();


-- ---------------------------------------------------------------------------

-- ---------------------------------------------------------------------------
-- 27. Controlled learner assessment-attempt creation
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.start_assessment_attempt(
  p_assessment_id uuid
)
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_user_id uuid;
  v_pathway_id uuid;
  v_assessment_status public.assessment_status;
  v_current_version_id uuid;
  v_maximum_attempts smallint;
  v_version_status public.assessment_version_status;
  v_enrolment_id uuid;
  v_attempt_count bigint;
  v_last_attempt_id uuid;
  v_last_attempt_number smallint;
  v_next_attempt_number smallint;
  v_attempt_id uuid;
  v_operation_id uuid;
BEGIN
  v_user_id := auth.uid();

  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'Authentication is required to start an assessment.';
  END IF;

  IF NOT public.learning_member_is_active(v_user_id)
     OR NOT public.learning_is_eligible_learner(v_user_id) THEN
    RAISE EXCEPTION 'An active eligible learner account is required.';
  END IF;

  -- Lock the assessment before reading its current version or attempts.
  SELECT
    assessment.pathway_id,
    assessment.status,
    assessment.current_published_version_id,
    assessment.maximum_attempts
  INTO
    v_pathway_id,
    v_assessment_status,
    v_current_version_id,
    v_maximum_attempts
  FROM public.assessments AS assessment
  WHERE assessment.id = p_assessment_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'The requested assessment does not exist.';
  END IF;

  IF v_assessment_status <> 'ACTIVE'::public.assessment_status THEN
    RAISE EXCEPTION 'Only active assessments can be attempted.';
  END IF;

  IF v_current_version_id IS NULL THEN
    RAISE EXCEPTION 'The assessment has no current published version.';
  END IF;

  -- Lock and verify the exact published version selected by the assessment.
  SELECT version.status
  INTO v_version_status
  FROM public.assessment_versions AS version
  WHERE version.id = v_current_version_id
    AND version.assessment_id = p_assessment_id
  FOR SHARE;

  IF NOT FOUND
     OR v_version_status <> 'PUBLISHED'::public.assessment_version_status THEN
    RAISE EXCEPTION 'The current assessment version is not published.';
  END IF;

  -- Lock the learner's active enrolment for the duration of this operation.
  SELECT enrolment.id
  INTO v_enrolment_id
  FROM public.pathway_enrolments AS enrolment
  WHERE enrolment.pathway_id = v_pathway_id
    AND enrolment.learner_id = v_user_id
    AND enrolment.status = 'ACTIVE'::public.learning_enrolment_status
  FOR SHARE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'An active enrolment in this assessment pathway is required.';
  END IF;

  -- Attempts are counted across all versions of this assessment.
  SELECT count(*)
  INTO v_attempt_count
  FROM public.assessment_attempts AS attempt
  WHERE attempt.assessment_id = p_assessment_id
    AND attempt.learner_id = v_user_id;

  IF v_attempt_count >= v_maximum_attempts THEN
    RAISE EXCEPTION 'The maximum number of assessment attempts has been reached.';
  END IF;

  -- A new attempt is available only after the previous result is released.
  IF v_attempt_count > 0 THEN
    SELECT attempt.id, attempt.attempt_number
    INTO v_last_attempt_id, v_last_attempt_number
    FROM public.assessment_attempts AS attempt
    WHERE attempt.assessment_id = p_assessment_id
      AND attempt.learner_id = v_user_id
    ORDER BY attempt.attempt_number DESC
    LIMIT 1;

    IF NOT FOUND THEN
      RAISE EXCEPTION 'The learner attempt history could not be verified.';
    END IF;

    IF v_last_attempt_number::bigint <> v_attempt_count THEN
      RAISE EXCEPTION 'The learner attempt history is inconsistent; a new attempt cannot be started.';
    END IF;

    IF NOT EXISTS (
      SELECT 1
      FROM public.assessment_attempt_results AS result
      WHERE result.attempt_id = v_last_attempt_id
        AND result.release_status =
          'RELEASED'::public.assessment_result_release_status
    ) THEN
      RAISE EXCEPTION 'The previous attempt result must be released before starting another attempt.';
    END IF;
  ELSE
    v_last_attempt_number := 0;
  END IF;

  v_next_attempt_number := v_last_attempt_number + 1;
  v_attempt_id := pg_catalog.gen_random_uuid();

  -- Authorise only this attempt insert in this transaction.
  INSERT INTO assessment_private.attempt_operations (
    transaction_id,
    assessment_id,
    attempt_id,
    operation,
    actor_id,
    operation_reason
  )
  VALUES (
    pg_catalog.txid_current(),
    p_assessment_id,
    v_attempt_id,
    'CREATE_ATTEMPT',
    v_user_id,
    'Learner started a new assessment attempt.'
  )
  RETURNING operation_id INTO v_operation_id;

  INSERT INTO public.assessment_attempts (
    id,
    assessment_id,
    assessment_version_id,
    learner_id,
    attempt_number,
    status
  )
  VALUES (
    v_attempt_id,
    p_assessment_id,
    v_current_version_id,
    v_user_id,
    v_next_attempt_number,
    'IN_PROGRESS'::public.assessment_attempt_status
  );

  DELETE FROM assessment_private.attempt_operations
  WHERE operation_id = v_operation_id;

  RETURN v_attempt_id;
END;
$function$;

REVOKE ALL ON FUNCTION public.start_assessment_attempt(uuid)
  FROM PUBLIC, anon, authenticated, service_role;

GRANT EXECUTE ON FUNCTION public.start_assessment_attempt(uuid)
  TO authenticated;


-- ---------------------------------------------------------------------------
-- 28. Secure formal assessment response saving
-- ---------------------------------------------------------------------------
-- Learners cannot directly query or mutate response rows. Controlled RPCs
-- provide the permitted access while the table trigger enforces write rules.

ALTER TABLE public.assessment_attempt_responses
  ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON TABLE public.assessment_attempt_responses
  FROM PUBLIC, anon, authenticated, service_role;

CREATE OR REPLACE FUNCTION public.save_assessment_attempt_response(
  p_attempt_id uuid,
  p_question_id uuid,
  p_response_value jsonb
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_user_id uuid;
  v_assessment_id uuid;
  v_assessment_type public.assessment_kind;
  v_attempt_status public.assessment_attempt_status;
  v_assessment_version_id uuid;
  v_question_type public.assessment_question_type;
BEGIN
  v_user_id := auth.uid();

  IF v_user_id IS NULL
     OR NOT public.learning_member_is_active(v_user_id)
     OR NOT public.learning_is_eligible_learner(v_user_id) THEN
    RAISE EXCEPTION 'An active eligible learner must be authenticated'
      USING ERRCODE = '42501';
  END IF;

  IF p_attempt_id IS NULL OR p_question_id IS NULL
     OR p_response_value IS NULL THEN
    RAISE EXCEPTION 'Attempt, question, and response are required'
      USING ERRCODE = '22023';
  END IF;

  -- Lock the attempt so response saving cannot race with submission.
  SELECT
    attempt.assessment_id,
    attempt.assessment_version_id,
    attempt.status,
    assessment.assessment_type
  INTO
    v_assessment_id,
    v_assessment_version_id,
    v_attempt_status,
    v_assessment_type
  FROM public.assessment_attempts AS attempt
  JOIN public.assessments AS assessment
    ON assessment.id = attempt.assessment_id
  WHERE attempt.id = p_attempt_id
    AND attempt.learner_id = v_user_id
  FOR UPDATE OF attempt;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Assessment attempt was not found'
      USING ERRCODE = 'P0002';
  END IF;

  IF v_assessment_type <> 'FORMAL'::public.assessment_kind THEN
    RAISE EXCEPTION 'Responses can only be saved for formal examinations'
      USING ERRCODE = '22023';
  END IF;

  IF v_attempt_status <> 'IN_PROGRESS'::public.assessment_attempt_status THEN
    RAISE EXCEPTION 'Responses can only be saved while an attempt is in progress'
      USING ERRCODE = '55000';
  END IF;

  SELECT question.question_type
  INTO v_question_type
  FROM public.assessment_questions AS question
  WHERE question.id = p_question_id
    AND question.assessment_version_id = v_assessment_version_id;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Question does not belong to this assessment attempt'
      USING ERRCODE = '22023';
  END IF;

  -- Validate the JSON value against the exact question type.
  CASE v_question_type
    WHEN 'SINGLE_CHOICE' THEN
      IF CASE
        WHEN jsonb_typeof(p_response_value) <> 'string' THEN true
        WHEN p_response_value #>> '{}' = '' THEN false
        WHEN (p_response_value #>> '{}') !~*
          '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
          THEN true
        ELSE NOT EXISTS (
          SELECT 1
          FROM public.assessment_question_options AS option
          WHERE option.id = (p_response_value #>> '{}')::uuid
            AND option.question_id = p_question_id
        )
      END THEN
        RAISE EXCEPTION 'Single-choice response must identify an option belonging to this question'
          USING ERRCODE = '22023';
      END IF;

    WHEN 'MULTIPLE_CHOICE' THEN
      IF jsonb_typeof(p_response_value) <> 'array' THEN
        RAISE EXCEPTION 'Multiple-choice response must be a JSON array'
          USING ERRCODE = '22023';
      END IF;

      IF EXISTS (
        SELECT 1
        FROM jsonb_array_elements(p_response_value) AS item(value)
        WHERE CASE
          WHEN jsonb_typeof(item.value) <> 'string' THEN true
          WHEN (item.value #>> '{}') !~*
            '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
            THEN true
          ELSE NOT EXISTS (
            SELECT 1
            FROM public.assessment_question_options AS option
            WHERE option.id = (item.value #>> '{}')::uuid
              AND option.question_id = p_question_id
          )
        END
      ) THEN
        RAISE EXCEPTION 'Every multiple-choice selection must identify an option belonging to this question'
          USING ERRCODE = '22023';
      END IF;

      IF (
        SELECT count(*)
        FROM jsonb_array_elements(p_response_value)
      ) <> (
        SELECT count(DISTINCT item.value #>> '{}')
        FROM jsonb_array_elements(p_response_value) AS item(value)
      ) THEN
        RAISE EXCEPTION 'Multiple-choice response cannot contain duplicate options'
          USING ERRCODE = '22023';
      END IF;

    WHEN 'TRUE_FALSE' THEN
      IF jsonb_typeof(p_response_value) <> 'boolean' THEN
        RAISE EXCEPTION 'True/false response must be a JSON boolean'
          USING ERRCODE = '22023';
      END IF;

    WHEN 'SHORT_ANSWER' THEN
      IF jsonb_typeof(p_response_value) <> 'string' THEN
        RAISE EXCEPTION 'Short-answer response must be a text string'
          USING ERRCODE = '22023';
      END IF;

    ELSE
      RAISE EXCEPTION 'Unsupported assessment question type'
        USING ERRCODE = '22023';
  END CASE;

  -- Authorise exactly this response write for the current transaction.
  INSERT INTO assessment_private.attempt_operations (
    transaction_id,
    assessment_id,
    attempt_id,
    operation,
    actor_id
  )
  VALUES (
    txid_current(),
    v_assessment_id,
    p_attempt_id,
    'SAVE_RESPONSE',
    v_user_id
  );

  INSERT INTO public.assessment_attempt_responses (
    attempt_id,
    assessment_version_id,
    question_id,
    response_value
  )
  VALUES (
    p_attempt_id,
    v_assessment_version_id,
    p_question_id,
    p_response_value
  )
  ON CONFLICT (attempt_id, question_id)
  DO UPDATE SET
    response_value = EXCLUDED.response_value;

  DELETE FROM assessment_private.attempt_operations
  WHERE transaction_id = txid_current()
    AND assessment_id = v_assessment_id
    AND attempt_id = p_attempt_id
    AND operation = 'SAVE_RESPONSE'
    AND actor_id = v_user_id;
END;
$function$;

REVOKE ALL ON FUNCTION public.save_assessment_attempt_response(
  uuid, uuid, jsonb
) FROM PUBLIC, anon, authenticated, service_role;

GRANT EXECUTE ON FUNCTION public.save_assessment_attempt_response(
  uuid, uuid, jsonb
) TO authenticated;


-- ---------------------------------------------------------------------------
-- 29. Learner-only retrieval of saved formal assessment responses
-- ---------------------------------------------------------------------------
-- Learners may retrieve their own saved responses only while the attempt
-- remains in progress. Answer keys and other learners' responses are excluded.

CREATE OR REPLACE FUNCTION public.get_assessment_attempt_responses(
  p_attempt_id uuid
)
RETURNS TABLE (
  question_id uuid,
  response_value jsonb,
  saved_at timestamptz,
  updated_at timestamptz
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_user_id uuid;
  v_assessment_version_id uuid;
  v_assessment_type public.assessment_kind;
  v_attempt_status public.assessment_attempt_status;
BEGIN
  v_user_id := auth.uid();

  IF v_user_id IS NULL
     OR NOT public.learning_member_is_active(v_user_id)
     OR NOT public.learning_is_eligible_learner(v_user_id) THEN
    RAISE EXCEPTION 'An active eligible learner must be authenticated'
      USING ERRCODE = '42501';
  END IF;

  IF p_attempt_id IS NULL THEN
    RAISE EXCEPTION 'Assessment attempt is required'
      USING ERRCODE = '22023';
  END IF;

  -- Share-lock the attempt so retrieval cannot race with submission.
  SELECT
    attempt.assessment_version_id,
    attempt.status,
    assessment.assessment_type
  INTO
    v_assessment_version_id,
    v_attempt_status,
    v_assessment_type
  FROM public.assessment_attempts AS attempt
  JOIN public.assessments AS assessment
    ON assessment.id = attempt.assessment_id
  WHERE attempt.id = p_attempt_id
    AND attempt.learner_id = v_user_id
  FOR SHARE OF attempt;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Assessment attempt was not found'
      USING ERRCODE = 'P0002';
  END IF;

  IF v_assessment_type <> 'FORMAL'::public.assessment_kind
     OR v_attempt_status <> 'IN_PROGRESS'::public.assessment_attempt_status
  THEN
    RAISE EXCEPTION 'Saved responses are available only for your in-progress formal examination'
      USING ERRCODE = '55000';
  END IF;

  RETURN QUERY
  SELECT
    response.question_id,
    response.response_value,
    response.saved_at,
    response.updated_at
  FROM public.assessment_attempt_responses AS response
  WHERE response.attempt_id = p_attempt_id
    AND response.assessment_version_id = v_assessment_version_id
  ORDER BY response.saved_at, response.question_id;
END;
$function$;

REVOKE ALL ON FUNCTION public.get_assessment_attempt_responses(uuid)
  FROM PUBLIC, anon, authenticated, service_role;

GRANT EXECUTE ON FUNCTION public.get_assessment_attempt_responses(uuid)
  TO authenticated;


-- ---------------------------------------------------------------------------
-- 30. Align practical submission validation with the domain contract
-- ---------------------------------------------------------------------------

ALTER TABLE public.practical_assessment_submissions
  DROP CONSTRAINT practical_assessment_submissions_description_not_blank;

ALTER TABLE public.practical_assessment_submissions
  ADD CONSTRAINT practical_assessment_submissions_description_or_evidence
  CHECK (
    length(trim(submission_description)) > 0
    OR length(trim(coalesce(evidence_reference, ''))) > 0
  );


-- ---------------------------------------------------------------------------
-- 31. Atomic learner assessment-attempt submission
-- ---------------------------------------------------------------------------
-- Handles both formal and practical attempts. Validates every saved response,
-- required-question completion and practical submission evidence before
-- authorising the IN_PROGRESS -> SUBMITTED transition.

CREATE OR REPLACE FUNCTION public.submit_assessment_attempt(
  p_attempt_id uuid
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_user_id uuid;
  v_assessment_id uuid;
  v_assessment_version_id uuid;
  v_learner_id uuid;
  v_attempt_status public.assessment_attempt_status;
  v_assessment_type public.assessment_kind;
  v_pathway_id uuid;
  v_response record;
  v_option_count bigint;
  v_distinct_option_count bigint;
  v_all_options_valid boolean;
  v_submitted_at timestamptz;
  v_operation_id uuid;
BEGIN
  v_user_id := auth.uid();

  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'Authentication is required to submit an assessment.';
  END IF;

  IF NOT public.learning_member_is_active(v_user_id)
     OR NOT public.learning_is_eligible_learner(v_user_id) THEN
    RAISE EXCEPTION 'An active eligible learner account is required.';
  END IF;

  -- Serialise submission against response saving and other attempt changes.
  SELECT
    attempt.assessment_id,
    attempt.assessment_version_id,
    attempt.learner_id,
    attempt.status
  INTO
    v_assessment_id,
    v_assessment_version_id,
    v_learner_id,
    v_attempt_status
  FROM public.assessment_attempts AS attempt
  WHERE attempt.id = p_attempt_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'The assessment attempt could not be found.';
  END IF;

  IF v_learner_id <> v_user_id THEN
    RAISE EXCEPTION 'Only the learner who owns this attempt can submit it.';
  END IF;

  IF v_attempt_status <> 'IN_PROGRESS'::public.assessment_attempt_status THEN
    RAISE EXCEPTION 'Only an in-progress assessment attempt can be submitted.';
  END IF;

  SELECT assessment.assessment_type, assessment.pathway_id
  INTO v_assessment_type, v_pathway_id
  FROM public.assessments AS assessment
  WHERE assessment.id = v_assessment_id;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'The assessment associated with this attempt could not be found.';
  END IF;

  -- Confirm the learner remains actively enrolled in the assessment pathway.
  PERFORM 1
  FROM public.pathway_enrolments AS enrolment
  WHERE enrolment.pathway_id = v_pathway_id
    AND enrolment.learner_id = v_user_id
    AND enrolment.status = 'ACTIVE'::public.learning_enrolment_status
  FOR SHARE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'An active enrolment in this assessment pathway is required.';
  END IF;

  -- Validate every saved response against its exact versioned question.
  FOR v_response IN
    SELECT
      question.id AS question_id,
      question.question_type,
      response.response_value
    FROM public.assessment_attempt_responses AS response
    JOIN public.assessment_questions AS question
      ON question.id = response.question_id
     AND question.assessment_version_id = response.assessment_version_id
    WHERE response.attempt_id = p_attempt_id
      AND response.assessment_version_id = v_assessment_version_id
  LOOP
    CASE v_response.question_type
      WHEN 'SINGLE_CHOICE'::public.assessment_question_type THEN
        IF jsonb_typeof(v_response.response_value) <> 'string'
           OR length(trim(v_response.response_value #>> '{}')) = 0
           OR NOT EXISTS (
             SELECT 1
             FROM public.assessment_question_options AS option
             WHERE option.question_id = v_response.question_id
               AND option.id::text = v_response.response_value #>> '{}'
           ) THEN
          RAISE EXCEPTION 'Question % has an invalid single-choice response.',
            v_response.question_id;
        END IF;

      WHEN 'MULTIPLE_CHOICE'::public.assessment_question_type THEN
        IF jsonb_typeof(v_response.response_value) <> 'array'
           OR jsonb_array_length(v_response.response_value) = 0 THEN
          RAISE EXCEPTION 'Question % requires a valid multiple-choice response.',
            v_response.question_id;
        END IF;

        SELECT
          count(*),
          count(DISTINCT item.value #>> '{}'),
          coalesce(
            bool_and(
              jsonb_typeof(item.value) = 'string'
              AND length(trim(item.value #>> '{}')) > 0
              AND EXISTS (
                SELECT 1
                FROM public.assessment_question_options AS option
                WHERE option.question_id = v_response.question_id
                  AND option.id::text = item.value #>> '{}'
              )
            ),
            false
          )
        INTO
          v_option_count,
          v_distinct_option_count,
          v_all_options_valid
        FROM jsonb_array_elements(v_response.response_value) AS item(value);

        IF v_option_count <> v_distinct_option_count
           OR NOT v_all_options_valid THEN
          RAISE EXCEPTION 'Question % has invalid or duplicate multiple-choice options.',
            v_response.question_id;
        END IF;

      WHEN 'TRUE_FALSE'::public.assessment_question_type THEN
        IF jsonb_typeof(v_response.response_value) <> 'boolean' THEN
          RAISE EXCEPTION 'Question % requires a true or false response.',
            v_response.question_id;
        END IF;

      WHEN 'SHORT_ANSWER'::public.assessment_question_type THEN
        IF jsonb_typeof(v_response.response_value) <> 'string'
           OR length(trim(v_response.response_value #>> '{}')) = 0 THEN
          RAISE EXCEPTION 'Question % requires a written response.',
            v_response.question_id;
        END IF;
    END CASE;
  END LOOP;

  -- Every required question must have a saved response.
  IF EXISTS (
    SELECT 1
    FROM public.assessment_questions AS question
    WHERE question.assessment_version_id = v_assessment_version_id
      AND question.is_required
      AND NOT EXISTS (
        SELECT 1
        FROM public.assessment_attempt_responses AS response
        WHERE response.attempt_id = p_attempt_id
          AND response.assessment_version_id = v_assessment_version_id
          AND response.question_id = question.id
      )
  ) THEN
    RAISE EXCEPTION 'One or more required questions still need responses.';
  END IF;

  -- Practical attempts also require a valid practical submission.
  IF v_assessment_type = 'PRACTICAL'::public.assessment_kind THEN
    IF NOT EXISTS (
      SELECT 1
      FROM public.practical_assessment_submissions AS submission
      WHERE submission.attempt_id = p_attempt_id
        AND (
          length(trim(submission.submission_description)) > 0
          OR length(trim(coalesce(submission.evidence_reference, ''))) > 0
        )
        AND submission.submitted_at IS NOT NULL
    ) THEN
      RAISE EXCEPTION 'A valid practical assessment submission is required.';
    END IF;
  END IF;

  v_submitted_at := pg_catalog.now();

  -- Authorise only this attempt transition in this transaction.
  INSERT INTO assessment_private.attempt_operations (
    transaction_id,
    assessment_id,
    attempt_id,
    operation,
    actor_id,
    operation_reason
  )
  VALUES (
    pg_catalog.txid_current(),
    v_assessment_id,
    p_attempt_id,
    'SUBMIT_ATTEMPT',
    v_user_id,
    'Learner submitted an assessment attempt.'
  )
  RETURNING operation_id INTO v_operation_id;

  UPDATE public.assessment_attempts
  SET
    status = 'SUBMITTED'::public.assessment_attempt_status,
    submitted_at = v_submitted_at
  WHERE id = p_attempt_id
    AND learner_id = v_user_id
    AND status = 'IN_PROGRESS'::public.assessment_attempt_status;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'The attempt changed before submission could be completed.';
  END IF;

  -- The lifecycle trigger preserves the initial submission timestamp.
  DELETE FROM assessment_private.attempt_operations
  WHERE operation_id = v_operation_id;
END;
$function$;

REVOKE ALL ON FUNCTION public.submit_assessment_attempt(uuid)
  FROM PUBLIC, anon, authenticated, service_role;

GRANT EXECUTE ON FUNCTION public.submit_assessment_attempt(uuid)
  TO authenticated;


-- ---------------------------------------------------------------------------
-- 32. Harden multiple-choice response validation during submission
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.submit_assessment_attempt(
  p_attempt_id uuid
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_user_id uuid;
  v_assessment_id uuid;
  v_assessment_version_id uuid;
  v_learner_id uuid;
  v_attempt_status public.assessment_attempt_status;
  v_assessment_type public.assessment_kind;
  v_pathway_id uuid;
  v_response record;
  v_option_count bigint;
  v_distinct_option_count bigint;
  v_all_options_valid boolean;
  v_submitted_at timestamptz;
  v_operation_id uuid;
BEGIN
  v_user_id := auth.uid();

  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'Authentication is required to submit an assessment.';
  END IF;

  IF NOT public.learning_member_is_active(v_user_id)
     OR NOT public.learning_is_eligible_learner(v_user_id) THEN
    RAISE EXCEPTION 'An active eligible learner account is required.';
  END IF;

  SELECT
    attempt.assessment_id,
    attempt.assessment_version_id,
    attempt.learner_id,
    attempt.status
  INTO
    v_assessment_id,
    v_assessment_version_id,
    v_learner_id,
    v_attempt_status
  FROM public.assessment_attempts AS attempt
  WHERE attempt.id = p_attempt_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'The assessment attempt could not be found.';
  END IF;

  IF v_learner_id <> v_user_id THEN
    RAISE EXCEPTION 'Only the learner who owns this attempt can submit it.';
  END IF;

  IF v_attempt_status <> 'IN_PROGRESS'::public.assessment_attempt_status THEN
    RAISE EXCEPTION 'Only an in-progress assessment attempt can be submitted.';
  END IF;

  SELECT assessment.assessment_type, assessment.pathway_id
  INTO v_assessment_type, v_pathway_id
  FROM public.assessments AS assessment
  WHERE assessment.id = v_assessment_id;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'The assessment associated with this attempt could not be found.';
  END IF;

  PERFORM 1
  FROM public.pathway_enrolments AS enrolment
  WHERE enrolment.pathway_id = v_pathway_id
    AND enrolment.learner_id = v_user_id
    AND enrolment.status = 'ACTIVE'::public.learning_enrolment_status
  FOR SHARE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'An active enrolment in this assessment pathway is required.';
  END IF;

  FOR v_response IN
    SELECT
      question.id AS question_id,
      question.question_type,
      response.response_value
    FROM public.assessment_attempt_responses AS response
    JOIN public.assessment_questions AS question
      ON question.id = response.question_id
     AND question.assessment_version_id = response.assessment_version_id
    WHERE response.attempt_id = p_attempt_id
      AND response.assessment_version_id = v_assessment_version_id
  LOOP
    CASE v_response.question_type
      WHEN 'SINGLE_CHOICE'::public.assessment_question_type THEN
        IF jsonb_typeof(v_response.response_value) <> 'string'
           OR length(trim(v_response.response_value #>> '{}')) = 0
           OR NOT EXISTS (
             SELECT 1
             FROM public.assessment_question_options AS option
             WHERE option.question_id = v_response.question_id
               AND option.id::text = v_response.response_value #>> '{}'
           ) THEN
          RAISE EXCEPTION 'Question % has an invalid single-choice response.',
            v_response.question_id;
        END IF;

      WHEN 'MULTIPLE_CHOICE'::public.assessment_question_type THEN
        IF jsonb_typeof(v_response.response_value) <> 'array' THEN
          RAISE EXCEPTION 'Question % requires an array of selected options.',
            v_response.question_id;
        END IF;

        IF jsonb_array_length(v_response.response_value) = 0 THEN
          RAISE EXCEPTION 'Question % requires a valid multiple-choice response.',
            v_response.question_id;
        END IF;

        SELECT
          count(*),
          count(DISTINCT item.value #>> '{}'),
          coalesce(
            bool_and(
              jsonb_typeof(item.value) = 'string'
              AND length(trim(item.value #>> '{}')) > 0
              AND EXISTS (
                SELECT 1
                FROM public.assessment_question_options AS option
                WHERE option.question_id = v_response.question_id
                  AND option.id::text = item.value #>> '{}'
              )
            ),
            false
          )
        INTO
          v_option_count,
          v_distinct_option_count,
          v_all_options_valid
        FROM jsonb_array_elements(v_response.response_value) AS item(value);

        IF v_option_count <> v_distinct_option_count
           OR NOT v_all_options_valid THEN
          RAISE EXCEPTION 'Question % has invalid or duplicate multiple-choice options.',
            v_response.question_id;
        END IF;

      WHEN 'TRUE_FALSE'::public.assessment_question_type THEN
        IF jsonb_typeof(v_response.response_value) <> 'boolean' THEN
          RAISE EXCEPTION 'Question % requires a true or false response.',
            v_response.question_id;
        END IF;

      WHEN 'SHORT_ANSWER'::public.assessment_question_type THEN
        IF jsonb_typeof(v_response.response_value) <> 'string'
           OR length(trim(v_response.response_value #>> '{}')) = 0 THEN
          RAISE EXCEPTION 'Question % requires a written response.',
            v_response.question_id;
        END IF;
    END CASE;
  END LOOP;

  IF EXISTS (
    SELECT 1
    FROM public.assessment_questions AS question
    WHERE question.assessment_version_id = v_assessment_version_id
      AND question.is_required
      AND NOT EXISTS (
        SELECT 1
        FROM public.assessment_attempt_responses AS response
        WHERE response.attempt_id = p_attempt_id
          AND response.assessment_version_id = v_assessment_version_id
          AND response.question_id = question.id
      )
  ) THEN
    RAISE EXCEPTION 'One or more required questions still need responses.';
  END IF;

  IF v_assessment_type = 'PRACTICAL'::public.assessment_kind THEN
    IF NOT EXISTS (
      SELECT 1
      FROM public.practical_assessment_submissions AS submission
      WHERE submission.attempt_id = p_attempt_id
        AND (
          length(trim(submission.submission_description)) > 0
          OR length(trim(coalesce(submission.evidence_reference, ''))) > 0
        )
        AND submission.submitted_at IS NOT NULL
    ) THEN
      RAISE EXCEPTION 'A valid practical assessment submission is required.';
    END IF;
  END IF;

  v_submitted_at := pg_catalog.now();

  INSERT INTO assessment_private.attempt_operations (
    transaction_id,
    assessment_id,
    attempt_id,
    operation,
    actor_id,
    operation_reason
  )
  VALUES (
    pg_catalog.txid_current(),
    v_assessment_id,
    p_attempt_id,
    'SUBMIT_ATTEMPT',
    v_user_id,
    'Learner submitted an assessment attempt.'
  )
  RETURNING operation_id INTO v_operation_id;

  UPDATE public.assessment_attempts
  SET
    status = 'SUBMITTED'::public.assessment_attempt_status,
    submitted_at = v_submitted_at
  WHERE id = p_attempt_id
    AND learner_id = v_user_id
    AND status = 'IN_PROGRESS'::public.assessment_attempt_status;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'The attempt changed before submission could be completed.';
  END IF;

  DELETE FROM assessment_private.attempt_operations
  WHERE operation_id = v_operation_id;
END;
$function$;

REVOKE ALL ON FUNCTION public.submit_assessment_attempt(uuid)
  FROM PUBLIC, anon, authenticated, service_role;

GRANT EXECUTE ON FUNCTION public.submit_assessment_attempt(uuid)
  TO authenticated;


-- ---------------------------------------------------------------------------
-- 33. Support practical assessment drafts before formal submission
-- ---------------------------------------------------------------------------

ALTER TABLE public.practical_assessment_submissions
  ALTER COLUMN submitted_at DROP DEFAULT,
  ALTER COLUMN submitted_at DROP NOT NULL;


-- ---------------------------------------------------------------------------
-- 34. Enforce practical draft and formal-submission boundaries
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION assessment_private.guard_practical_submission_write()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_assessment_id uuid;
  v_pathway_id uuid;
  v_learner_id uuid;
  v_assessment_type text;
  v_attempt_status public.assessment_attempt_status;
  v_is_learner_write boolean := false;
  v_is_trainer_correction boolean := false;
BEGIN
  IF TG_OP = 'DELETE' THEN
    RAISE EXCEPTION 'Practical submissions cannot be deleted';
  END IF;

  IF TG_OP = 'UPDATE' THEN
    IF NEW.id IS DISTINCT FROM OLD.id
       OR NEW.attempt_id IS DISTINCT FROM OLD.attempt_id
       OR NEW.created_at IS DISTINCT FROM OLD.created_at
    THEN
      RAISE EXCEPTION 'Practical submission identity fields are immutable';
    END IF;
  END IF;

  SELECT
    attempt.assessment_id,
    assessment.pathway_id,
    attempt.learner_id,
    assessment.assessment_type::text,
    attempt.status
  INTO
    v_assessment_id,
    v_pathway_id,
    v_learner_id,
    v_assessment_type,
    v_attempt_status
  FROM public.assessment_attempts AS attempt
  JOIN public.assessments AS assessment
    ON assessment.id = attempt.assessment_id
  WHERE attempt.id = NEW.attempt_id;

  IF NOT FOUND
     OR v_assessment_type IS DISTINCT FROM 'PRACTICAL'
  THEN
    RAISE EXCEPTION 'Submission does not belong to a practical assessment';
  END IF;

  v_is_learner_write :=
    v_learner_id = (SELECT auth.uid())
    AND v_attempt_status = 'IN_PROGRESS'::public.assessment_attempt_status
    AND NEW.submitted_at IS NULL
    AND (
      TG_OP = 'INSERT'
      OR OLD.submitted_at IS NULL
    )
    AND assessment_private.has_attempt_operation(
      v_assessment_id,
      NEW.attempt_id,
      'SAVE_PRACTICAL_SUBMISSION'
    );

  v_is_trainer_correction :=
    TG_OP = 'UPDATE'
    AND assessment_private.has_attempt_operation(
      v_assessment_id,
      NEW.attempt_id,
      'CORRECT_SUBMISSION'
    )
    AND public.learning_can_review_pathway_learner(
      v_pathway_id,
      v_learner_id
    )
    AND NEW.updated_by = (SELECT auth.uid())
    AND NEW.update_reason IS NOT NULL
    AND length(trim(NEW.update_reason)) > 0
    AND NEW.submitted_at IS NOT DISTINCT FROM OLD.submitted_at;

  IF NOT v_is_learner_write AND NOT v_is_trainer_correction THEN
    RAISE EXCEPTION 'Unauthorised practical submission write';
  END IF;

  IF v_is_trainer_correction THEN
    NEW.updated_at := now();
  ELSE
    NEW.updated_by := NULL;
    NEW.update_reason := NULL;
    NEW.updated_at := now();
  END IF;

  RETURN NEW;
END;
$function$;

REVOKE ALL ON FUNCTION
  assessment_private.guard_practical_submission_write()
  FROM PUBLIC, anon, authenticated, service_role;


-- ---------------------------------------------------------------------------
-- 35. Authorise practical draft saves and formal submission
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION assessment_private.guard_practical_submission_write()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_assessment_id uuid;
  v_pathway_id uuid;
  v_learner_id uuid;
  v_assessment_type text;
  v_attempt_status public.assessment_attempt_status;
  v_is_learner_draft_write boolean := false;
  v_is_learner_formal_submission boolean := false;
  v_is_trainer_correction boolean := false;
BEGIN
  IF TG_OP = 'DELETE' THEN
    RAISE EXCEPTION 'Practical submissions cannot be deleted';
  END IF;

  IF TG_OP = 'UPDATE' THEN
    IF NEW.id IS DISTINCT FROM OLD.id
       OR NEW.attempt_id IS DISTINCT FROM OLD.attempt_id
       OR NEW.created_at IS DISTINCT FROM OLD.created_at
    THEN
      RAISE EXCEPTION 'Practical submission identity fields are immutable';
    END IF;
  END IF;

  SELECT
    attempt.assessment_id,
    assessment.pathway_id,
    attempt.learner_id,
    assessment.assessment_type::text,
    attempt.status
  INTO
    v_assessment_id,
    v_pathway_id,
    v_learner_id,
    v_assessment_type,
    v_attempt_status
  FROM public.assessment_attempts AS attempt
  JOIN public.assessments AS assessment
    ON assessment.id = attempt.assessment_id
  WHERE attempt.id = NEW.attempt_id;

  IF NOT FOUND
     OR v_assessment_type IS DISTINCT FROM 'PRACTICAL'
  THEN
    RAISE EXCEPTION 'Submission does not belong to a practical assessment';
  END IF;

  -- Learners may create or update drafts only while the attempt is open.
  IF v_learner_id = (SELECT auth.uid())
     AND v_attempt_status = 'IN_PROGRESS'::public.assessment_attempt_status
     AND NEW.submitted_at IS NULL
     AND assessment_private.has_attempt_operation(
       v_assessment_id,
       NEW.attempt_id,
       'SAVE_PRACTICAL_SUBMISSION'
     )
  THEN
    IF TG_OP = 'INSERT' THEN
      v_is_learner_draft_write := true;
    ELSIF OLD.submitted_at IS NULL THEN
      v_is_learner_draft_write := true;
    END IF;
  END IF;

  -- Formal submission changes the draft timestamp exactly once.
  -- The caller must also transition the attempt in this same transaction.
  v_is_learner_formal_submission :=
    TG_OP = 'UPDATE'
    AND v_learner_id = (SELECT auth.uid())
    AND v_attempt_status = 'IN_PROGRESS'::public.assessment_attempt_status
    AND OLD.submitted_at IS NULL
    AND NEW.submitted_at IS NOT NULL
    AND assessment_private.has_attempt_operation(
      v_assessment_id,
      NEW.attempt_id,
      'SUBMIT_ATTEMPT'
    );

  -- Trainer corrections preserve whether and when the learner submitted.
  v_is_trainer_correction :=
    TG_OP = 'UPDATE'
    AND assessment_private.has_attempt_operation(
      v_assessment_id,
      NEW.attempt_id,
      'CORRECT_SUBMISSION'
    )
    AND public.learning_can_review_pathway_learner(
      v_pathway_id,
      v_learner_id
    )
    AND NEW.updated_by = (SELECT auth.uid())
    AND NEW.update_reason IS NOT NULL
    AND length(trim(NEW.update_reason)) > 0
    AND NEW.submitted_at IS NOT DISTINCT FROM OLD.submitted_at;

  IF NOT v_is_learner_draft_write
     AND NOT v_is_learner_formal_submission
     AND NOT v_is_trainer_correction
  THEN
    RAISE EXCEPTION 'Unauthorised practical submission write';
  END IF;

  IF v_is_trainer_correction THEN
    NEW.updated_at := pg_catalog.now();
  ELSE
    NEW.updated_by := NULL;
    NEW.update_reason := NULL;
    NEW.updated_at := pg_catalog.now();
  END IF;

  RETURN NEW;
END;
$function$;

REVOKE ALL ON FUNCTION
  assessment_private.guard_practical_submission_write()
  FROM PUBLIC, anon, authenticated, service_role;


-- ---------------------------------------------------------------------------
-- 36. Submit practical drafts and formal attempts atomically
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.submit_assessment_attempt(
  p_attempt_id uuid
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_user_id uuid;
  v_assessment_id uuid;
  v_assessment_version_id uuid;
  v_learner_id uuid;
  v_attempt_status public.assessment_attempt_status;
  v_assessment_type public.assessment_kind;
  v_pathway_id uuid;
  v_response record;
  v_option_count bigint;
  v_distinct_option_count bigint;
  v_all_options_valid boolean;
  v_submitted_at timestamptz;
  v_operation_id uuid;
BEGIN
  v_user_id := auth.uid();

  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'Authentication is required to submit an assessment.';
  END IF;

  IF NOT public.learning_member_is_active(v_user_id)
     OR NOT public.learning_is_eligible_learner(v_user_id) THEN
    RAISE EXCEPTION 'An active eligible learner account is required.';
  END IF;

  SELECT
    attempt.assessment_id,
    attempt.assessment_version_id,
    attempt.learner_id,
    attempt.status
  INTO
    v_assessment_id,
    v_assessment_version_id,
    v_learner_id,
    v_attempt_status
  FROM public.assessment_attempts AS attempt
  WHERE attempt.id = p_attempt_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'The assessment attempt could not be found.';
  END IF;

  IF v_learner_id <> v_user_id THEN
    RAISE EXCEPTION 'Only the learner who owns this attempt can submit it.';
  END IF;

  IF v_attempt_status <> 'IN_PROGRESS'::public.assessment_attempt_status THEN
    RAISE EXCEPTION 'Only an in-progress assessment attempt can be submitted.';
  END IF;

  SELECT assessment.assessment_type, assessment.pathway_id
  INTO v_assessment_type, v_pathway_id
  FROM public.assessments AS assessment
  WHERE assessment.id = v_assessment_id;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'The assessment associated with this attempt could not be found.';
  END IF;

  PERFORM 1
  FROM public.pathway_enrolments AS enrolment
  WHERE enrolment.pathway_id = v_pathway_id
    AND enrolment.learner_id = v_user_id
    AND enrolment.status = 'ACTIVE'::public.learning_enrolment_status
  FOR SHARE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'An active enrolment in this assessment pathway is required.';
  END IF;

  FOR v_response IN
    SELECT
      question.id AS question_id,
      question.question_type,
      response.response_value
    FROM public.assessment_attempt_responses AS response
    JOIN public.assessment_questions AS question
      ON question.id = response.question_id
     AND question.assessment_version_id = response.assessment_version_id
    WHERE response.attempt_id = p_attempt_id
      AND response.assessment_version_id = v_assessment_version_id
  LOOP
    CASE v_response.question_type
      WHEN 'SINGLE_CHOICE'::public.assessment_question_type THEN
        IF jsonb_typeof(v_response.response_value) <> 'string'
           OR length(trim(v_response.response_value #>> '{}')) = 0
           OR NOT EXISTS (
             SELECT 1
             FROM public.assessment_question_options AS option
             WHERE option.question_id = v_response.question_id
               AND option.id::text = v_response.response_value #>> '{}'
           ) THEN
          RAISE EXCEPTION 'Question % has an invalid single-choice response.',
            v_response.question_id;
        END IF;

      WHEN 'MULTIPLE_CHOICE'::public.assessment_question_type THEN
        IF jsonb_typeof(v_response.response_value) <> 'array' THEN
          RAISE EXCEPTION 'Question % requires an array of selected options.',
            v_response.question_id;
        END IF;

        IF jsonb_array_length(v_response.response_value) = 0 THEN
          RAISE EXCEPTION 'Question % requires a valid multiple-choice response.',
            v_response.question_id;
        END IF;

        SELECT
          count(*),
          count(DISTINCT item.value #>> '{}'),
          coalesce(
            bool_and(
              jsonb_typeof(item.value) = 'string'
              AND length(trim(item.value #>> '{}')) > 0
              AND EXISTS (
                SELECT 1
                FROM public.assessment_question_options AS option
                WHERE option.question_id = v_response.question_id
                  AND option.id::text = item.value #>> '{}'
              )
            ),
            false
          )
        INTO
          v_option_count,
          v_distinct_option_count,
          v_all_options_valid
        FROM jsonb_array_elements(v_response.response_value) AS item(value);

        IF v_option_count <> v_distinct_option_count
           OR NOT v_all_options_valid THEN
          RAISE EXCEPTION 'Question % has invalid or duplicate multiple-choice options.',
            v_response.question_id;
        END IF;

      WHEN 'TRUE_FALSE'::public.assessment_question_type THEN
        IF jsonb_typeof(v_response.response_value) <> 'boolean' THEN
          RAISE EXCEPTION 'Question % requires a true or false response.',
            v_response.question_id;
        END IF;

      WHEN 'SHORT_ANSWER'::public.assessment_question_type THEN
        IF jsonb_typeof(v_response.response_value) <> 'string'
           OR length(trim(v_response.response_value #>> '{}')) = 0 THEN
          RAISE EXCEPTION 'Question % requires a written response.',
            v_response.question_id;
        END IF;
    END CASE;
  END LOOP;

  IF EXISTS (
    SELECT 1
    FROM public.assessment_questions AS question
    WHERE question.assessment_version_id = v_assessment_version_id
      AND question.is_required
      AND NOT EXISTS (
        SELECT 1
        FROM public.assessment_attempt_responses AS response
        WHERE response.attempt_id = p_attempt_id
          AND response.assessment_version_id = v_assessment_version_id
          AND response.question_id = question.id
      )
  ) THEN
    RAISE EXCEPTION 'One or more required questions still need responses.';
  END IF;

  -- A practical attempt must have a valid, saved, unsubmitted draft.
  IF v_assessment_type = 'PRACTICAL'::public.assessment_kind THEN
    PERFORM 1
    FROM public.practical_assessment_submissions AS submission
    WHERE submission.attempt_id = p_attempt_id
      AND (
        length(trim(submission.submission_description)) > 0
        OR length(trim(coalesce(submission.evidence_reference, ''))) > 0
      )
      AND submission.submitted_at IS NULL
    FOR UPDATE;

    IF NOT FOUND THEN
      RAISE EXCEPTION 'A valid, unsubmitted practical assessment draft is required.';
    END IF;
  END IF;

  v_submitted_at := pg_catalog.now();

  INSERT INTO assessment_private.attempt_operations (
    transaction_id,
    assessment_id,
    attempt_id,
    operation,
    actor_id,
    operation_reason
  )
  VALUES (
    pg_catalog.txid_current(),
    v_assessment_id,
    p_attempt_id,
    'SUBMIT_ATTEMPT',
    v_user_id,
    'Learner submitted an assessment attempt.'
  )
  RETURNING operation_id INTO v_operation_id;

  -- First formally submit the practical draft while the attempt remains open.
  -- The practical submission trigger validates this transition.
  IF v_assessment_type = 'PRACTICAL'::public.assessment_kind THEN
    UPDATE public.practical_assessment_submissions
    SET submitted_at = v_submitted_at
    WHERE attempt_id = p_attempt_id
      AND submitted_at IS NULL;

    IF NOT FOUND THEN
      RAISE EXCEPTION 'The practical draft changed before submission could be completed.';
    END IF;
  END IF;

  -- Then transition the attempt. The lifecycle guard validates the same
  -- transaction-scoped SUBMIT_ATTEMPT authorisation.
  UPDATE public.assessment_attempts
  SET
    status = 'SUBMITTED'::public.assessment_attempt_status,
    submitted_at = v_submitted_at
  WHERE id = p_attempt_id
    AND learner_id = v_user_id
    AND status = 'IN_PROGRESS'::public.assessment_attempt_status;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'The attempt changed before submission could be completed.';
  END IF;

  DELETE FROM assessment_private.attempt_operations
  WHERE operation_id = v_operation_id;
END;
$function$;

REVOKE ALL ON FUNCTION public.submit_assessment_attempt(uuid)
  FROM PUBLIC, anon, authenticated, service_role;

GRANT EXECUTE ON FUNCTION public.submit_assessment_attempt(uuid)
  TO authenticated;


-- ---------------------------------------------------------------------------
-- 37. Attempt and result table access lockdown
-- ---------------------------------------------------------------------------
-- Application roles must use explicitly authorised functions for attempt,
-- marking, review, feedback and result operations. RLS remains enabled as
-- defence in depth; no broad direct-table policies are created here.

ALTER TABLE public.assessment_attempts
  ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.assessment_attempt_responses
  ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.practical_assessment_submissions
  ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.assessment_question_marks
  ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.assessment_rubric_marks
  ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.assessment_marking_results
  ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.assessment_attempt_reviews
  ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.assessment_feedback
  ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.assessment_feedback_items
  ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.assessment_attempt_results
  ENABLE ROW LEVEL SECURITY;

REVOKE ALL PRIVILEGES ON TABLE
  public.assessment_attempts,
  public.assessment_attempt_responses,
  public.practical_assessment_submissions,
  public.assessment_question_marks,
  public.assessment_rubric_marks,
  public.assessment_marking_results,
  public.assessment_attempt_reviews,
  public.assessment_feedback,
  public.assessment_feedback_items,
  public.assessment_attempt_results
FROM PUBLIC, anon, authenticated, service_role;

-- ===========================================================================
-- End of Section 37
-- ===========================================================================


-- ---------------------------------------------------------------------------
-- 38. Learner access to own released assessment results
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.get_my_released_assessment_results()
RETURNS TABLE (
  attempt_id uuid,
  assessment_id uuid,
  assessment_version_id uuid,
  attempt_number smallint,
  is_official_attempt boolean,
  total_points_earned numeric,
  total_maximum_points numeric,
  score_percentage numeric,
  outcome public.assessment_review_decision,
  graded_at timestamptz,
  released_at timestamptz
)
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $function$
  SELECT
    attempt.id,
    attempt.assessment_id,
    attempt.assessment_version_id,
    attempt.attempt_number,
    result.is_official_attempt,
    result.total_points_earned,
    result.total_maximum_points,
    result.score_percentage,
    result.outcome,
    result.graded_at,
    result.released_at
  FROM public.assessment_attempts AS attempt
  JOIN public.assessment_attempt_results AS result
    ON result.attempt_id = attempt.id
  WHERE attempt.learner_id = auth.uid()
    AND public.learning_member_is_active(auth.uid())
    AND public.learning_is_eligible_learner(auth.uid())
    AND result.release_status =
      'RELEASED'::public.assessment_result_release_status
  ORDER BY result.released_at DESC, attempt.attempt_number DESC;
$function$;

REVOKE ALL ON FUNCTION
  public.get_my_released_assessment_results()
  FROM PUBLIC, anon, authenticated, service_role;

GRANT EXECUTE ON FUNCTION
  public.get_my_released_assessment_results()
  TO authenticated;

-- ===========================================================================
-- End of Section 38
-- ===========================================================================


-- ---------------------------------------------------------------------------
-- 39. Authorised trainer and reviewer assessment attempt list
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.get_assessment_attempts_for_review(
  p_assessment_id uuid
)
RETURNS TABLE (
  attempt_id uuid,
  assessment_id uuid,
  assessment_version_id uuid,
  learner_id uuid,
  attempt_number smallint,
  attempt_status public.assessment_attempt_status,
  started_at timestamptz,
  submitted_at timestamptz,
  completed_at timestamptz,
  is_official_attempt boolean
)
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_actor_id uuid := auth.uid();
  v_pathway_id uuid;
BEGIN
  IF v_actor_id IS NULL
     OR NOT public.learning_member_is_active(v_actor_id)
  THEN
    RAISE EXCEPTION 'An active authenticated reviewer is required.';
  END IF;

  SELECT assessment.pathway_id
  INTO v_pathway_id
  FROM public.assessments AS assessment
  WHERE assessment.id = p_assessment_id;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Assessment not found.';
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM public.learning_pathways AS pathway
    WHERE pathway.id = v_pathway_id
      AND (
        public.learning_has_global_role(
          v_actor_id,
          'ADMIN'::public.app_role
        )
        OR public.learning_has_global_role(
          v_actor_id,
          'TRAINER'::public.app_role
        )
        OR (
          pathway.pathway_type IN (
            'DEPARTMENTAL'::public.learning_pathway_type,
            'SPECIALITY'::public.learning_pathway_type
          )
          AND EXISTS (
            SELECT 1
            FROM public.pathway_departments AS association
            WHERE association.pathway_id = pathway.id
              AND public.learning_has_department_role(
                v_actor_id,
                association.department_id,
                'TRAINER'::public.app_role
              )
          )
        )
      )
  ) THEN
    RAISE EXCEPTION 'You are not authorised to review this assessment pathway.';
  END IF;

  IF EXISTS (
    SELECT 1
    FROM public.assessment_attempts AS attempt
    WHERE attempt.assessment_id = p_assessment_id
  )
  AND NOT EXISTS (
    SELECT 1
    FROM public.assessment_attempts AS attempt
    WHERE attempt.assessment_id = p_assessment_id
      AND public.learning_can_review_pathway_learner(
        v_pathway_id,
        attempt.learner_id
      )
  ) THEN
    RAISE EXCEPTION 'You are not authorised to review this assessment pathway.';
  END IF;

  RETURN QUERY
  SELECT
    attempt.id,
    attempt.assessment_id,
    attempt.assessment_version_id,
    attempt.learner_id,
    attempt.attempt_number,
    attempt.status,
    attempt.started_at,
    attempt.submitted_at,
    attempt.completed_at,
    attempt.attempt_number <= assessment.official_attempt_limit
  FROM public.assessment_attempts AS attempt
  JOIN public.assessments AS assessment
    ON assessment.id = attempt.assessment_id
  WHERE attempt.assessment_id = p_assessment_id
    AND public.learning_can_review_pathway_learner(
      v_pathway_id,
      attempt.learner_id
    )
  ORDER BY attempt.started_at DESC;
END;
$function$;

REVOKE ALL ON FUNCTION
  public.get_assessment_attempts_for_review(uuid)
  FROM PUBLIC, anon, authenticated, service_role;

GRANT EXECUTE ON FUNCTION
  public.get_assessment_attempts_for_review(uuid)
  TO authenticated;

-- ===========================================================================
-- End of Section 39
-- ===========================================================================



-- ---------------------------------------------------------------------------
-- 40A. Retrieve formal examination responses for authorised review
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.get_formal_attempt_responses_for_review(
  p_attempt_id uuid
)
RETURNS TABLE (
  question_id uuid,
  question_position integer,
  question_type public.assessment_question_type,
  question_prompt text,
  maximum_points numeric,
  is_required boolean,
  response_value jsonb,
  options jsonb
)
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_user_id uuid;
  v_assessment_id uuid;
  v_pathway_id uuid;
  v_learner_id uuid;
  v_assessment_type public.assessment_kind;
  v_attempt_status public.assessment_attempt_status;
BEGIN
  v_user_id := auth.uid();

  IF v_user_id IS NULL
     OR NOT public.learning_member_is_active(v_user_id)
  THEN
    RAISE EXCEPTION 'An active authenticated reviewer is required.';
  END IF;

  SELECT
    attempt.assessment_id,
    assessment.pathway_id,
    attempt.learner_id,
    assessment.assessment_type,
    attempt.status
  INTO
    v_assessment_id,
    v_pathway_id,
    v_learner_id,
    v_assessment_type,
    v_attempt_status
  FROM public.assessment_attempts AS attempt
  JOIN public.assessments AS assessment
    ON assessment.id = attempt.assessment_id
  WHERE attempt.id = p_attempt_id;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Assessment attempt was not found.';
  END IF;

  IF v_assessment_type <> 'FORMAL'::public.assessment_kind THEN
    RAISE EXCEPTION 'This retrieval function is for formal examinations only.';
  END IF;

  IF v_attempt_status = 'IN_PROGRESS'::public.assessment_attempt_status THEN
    RAISE EXCEPTION 'Responses are unavailable before formal submission.';
  END IF;

  IF NOT public.learning_can_review_pathway_learner(
    v_pathway_id,
    v_learner_id
  ) THEN
    RAISE EXCEPTION 'You are not authorised to review this learner.';
  END IF;

  RETURN QUERY
  SELECT
    question.id,
    question.position,
    question.question_type,
    question.prompt,
    question.points,
    question.is_required,
    response.response_value,
    COALESCE(
      (
        SELECT pg_catalog.jsonb_agg(
          pg_catalog.jsonb_build_object(
            'option_id', option_row.id,
            'option_key', option_row.option_key,
            'option_text', option_row.option_text,
            'position', option_row.position
          )
          ORDER BY option_row.position
        )
        FROM public.assessment_question_options AS option_row
        WHERE option_row.question_id = question.id
      ),
      '[]'::jsonb
    )
  FROM public.assessment_questions AS question
  LEFT JOIN public.assessment_attempt_responses AS response
    ON response.question_id = question.id
   AND response.attempt_id = p_attempt_id
   AND response.assessment_version_id = question.assessment_version_id
  WHERE question.assessment_version_id = (
    SELECT attempt.assessment_version_id
    FROM public.assessment_attempts AS attempt
    WHERE attempt.id = p_attempt_id
  )
  ORDER BY question.position;
END;
$function$;

REVOKE ALL ON FUNCTION
  public.get_formal_attempt_responses_for_review(uuid)
  FROM PUBLIC, anon, authenticated, service_role;

GRANT EXECUTE ON FUNCTION
  public.get_formal_attempt_responses_for_review(uuid)
  TO authenticated;


-- ---------------------------------------------------------------------------
-- 40B. Retrieve submitted practical work for authorised review
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.get_practical_attempt_submission_for_review(
  p_attempt_id uuid
)
RETURNS TABLE (
  attempt_id uuid,
  assessment_id uuid,
  assessment_version_id uuid,
  learner_id uuid,
  attempt_number smallint,
  submission_description text,
  evidence_reference text,
  submitted_at timestamptz
)
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_assessment_id uuid;
  v_assessment_version_id uuid;
  v_pathway_id uuid;
  v_learner_id uuid;
  v_attempt_number smallint;
  v_assessment_type public.assessment_kind;
  v_attempt_status public.assessment_attempt_status;
  v_submission_at timestamptz;
BEGIN
  IF auth.uid() IS NULL
     OR NOT public.learning_member_is_active(auth.uid())
  THEN
    RAISE EXCEPTION 'An active authenticated reviewer is required.';
  END IF;

  SELECT
    attempt.assessment_id,
    attempt.assessment_version_id,
    assessment.pathway_id,
    attempt.learner_id,
    attempt.attempt_number,
    assessment.assessment_type,
    attempt.status
  INTO
    v_assessment_id,
    v_assessment_version_id,
    v_pathway_id,
    v_learner_id,
    v_attempt_number,
    v_assessment_type,
    v_attempt_status
  FROM public.assessment_attempts AS attempt
  JOIN public.assessments AS assessment
    ON assessment.id = attempt.assessment_id
  WHERE attempt.id = p_attempt_id;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Assessment attempt was not found.';
  END IF;

  IF v_assessment_type <> 'PRACTICAL'::public.assessment_kind THEN
    RAISE EXCEPTION 'This retrieval function is for practical assessments only.';
  END IF;

  IF v_attempt_status = 'IN_PROGRESS'::public.assessment_attempt_status THEN
    RAISE EXCEPTION 'Practical work is unavailable before formal submission.';
  END IF;

  IF NOT public.learning_can_review_pathway_learner(
    v_pathway_id,
    v_learner_id
  ) THEN
    RAISE EXCEPTION 'You are not authorised to review this learner.';
  END IF;

  SELECT submission.submitted_at
  INTO v_submission_at
  FROM public.practical_assessment_submissions AS submission
  WHERE submission.attempt_id = p_attempt_id;

  IF NOT FOUND OR v_submission_at IS NULL THEN
    RAISE EXCEPTION 'No formally submitted practical work is available.';
  END IF;

  RETURN QUERY
  SELECT
    attempt.id,
    attempt.assessment_id,
    attempt.assessment_version_id,
    attempt.learner_id,
    attempt.attempt_number,
    submission.submission_description,
    submission.evidence_reference,
    submission.submitted_at
  FROM public.assessment_attempts AS attempt
  JOIN public.practical_assessment_submissions AS submission
    ON submission.attempt_id = attempt.id
  WHERE attempt.id = p_attempt_id
    AND submission.submitted_at IS NOT NULL;
END;
$function$;

REVOKE ALL ON FUNCTION
  public.get_practical_attempt_submission_for_review(uuid)
  FROM PUBLIC, anon, authenticated, service_role;

GRANT EXECUTE ON FUNCTION
  public.get_practical_attempt_submission_for_review(uuid)
  TO authenticated;


-- ---------------------------------------------------------------------------
-- 40C. Tighten formal response retrieval to submitted attempt states
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.get_formal_attempt_responses_for_review(
  p_attempt_id uuid
)
RETURNS TABLE (
  question_id uuid,
  question_position integer,
  question_type public.assessment_question_type,
  question_prompt text,
  maximum_points numeric,
  is_required boolean,
  response_value jsonb,
  options jsonb
)
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_user_id uuid;
  v_assessment_version_id uuid;
  v_pathway_id uuid;
  v_learner_id uuid;
  v_assessment_type public.assessment_kind;
  v_attempt_status public.assessment_attempt_status;
BEGIN
  v_user_id := auth.uid();

  IF v_user_id IS NULL
     OR NOT public.learning_member_is_active(v_user_id)
  THEN
    RAISE EXCEPTION 'An active authenticated reviewer is required.';
  END IF;

  SELECT
    attempt.assessment_version_id,
    assessment.pathway_id,
    attempt.learner_id,
    assessment.assessment_type,
    attempt.status
  INTO
    v_assessment_version_id,
    v_pathway_id,
    v_learner_id,
    v_assessment_type,
    v_attempt_status
  FROM public.assessment_attempts AS attempt
  JOIN public.assessments AS assessment
    ON assessment.id = attempt.assessment_id
  WHERE attempt.id = p_attempt_id;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Assessment attempt was not found.';
  END IF;

  IF v_assessment_type <> 'FORMAL'::public.assessment_kind THEN
    RAISE EXCEPTION 'This retrieval function is for formal examinations only.';
  END IF;

  IF v_attempt_status NOT IN (
    'SUBMITTED'::public.assessment_attempt_status,
    'AUTO_GRADED'::public.assessment_attempt_status,
    'AWAITING_REVIEW'::public.assessment_attempt_status,
    'REVIEWED'::public.assessment_attempt_status
  ) THEN
    RAISE EXCEPTION 'Responses are available only after formal submission.';
  END IF;

  IF NOT public.learning_can_review_pathway_learner(
    v_pathway_id,
    v_learner_id
  ) THEN
    RAISE EXCEPTION 'You are not authorised to review this learner.';
  END IF;

  RETURN QUERY
  SELECT
    question.id,
    question.position,
    question.question_type,
    question.prompt,
    question.points,
    question.is_required,
    response.response_value,
    COALESCE(
      (
        SELECT pg_catalog.jsonb_agg(
          pg_catalog.jsonb_build_object(
            'option_id', option_row.id,
            'option_key', option_row.option_key,
            'option_text', option_row.option_text,
            'position', option_row.position
          )
          ORDER BY option_row.position
        )
        FROM public.assessment_question_options AS option_row
        WHERE option_row.question_id = question.id
      ),
      '[]'::jsonb
    )
  FROM public.assessment_questions AS question
  LEFT JOIN public.assessment_attempt_responses AS response
    ON response.question_id = question.id
   AND response.attempt_id = p_attempt_id
   AND response.assessment_version_id = question.assessment_version_id
  WHERE question.assessment_version_id = v_assessment_version_id
  ORDER BY question.position;
END;
$function$;

REVOKE ALL ON FUNCTION
  public.get_formal_attempt_responses_for_review(uuid)
  FROM PUBLIC, anon, authenticated, service_role;

GRANT EXECUTE ON FUNCTION
  public.get_formal_attempt_responses_for_review(uuid)
  TO authenticated;


-- ---------------------------------------------------------------------------
-- 40D. Tighten practical submission retrieval to submitted attempt states
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.get_practical_attempt_submission_for_review(
  p_attempt_id uuid
)
RETURNS TABLE (
  attempt_id uuid,
  assessment_id uuid,
  assessment_version_id uuid,
  learner_id uuid,
  attempt_number smallint,
  submission_description text,
  evidence_reference text,
  submitted_at timestamptz
)
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_assessment_id uuid;
  v_assessment_version_id uuid;
  v_pathway_id uuid;
  v_learner_id uuid;
  v_attempt_number smallint;
  v_assessment_type public.assessment_kind;
  v_attempt_status public.assessment_attempt_status;
BEGIN
  IF auth.uid() IS NULL
     OR NOT public.learning_member_is_active(auth.uid())
  THEN
    RAISE EXCEPTION 'An active authenticated reviewer is required.';
  END IF;

  SELECT
    attempt.assessment_id,
    attempt.assessment_version_id,
    assessment.pathway_id,
    attempt.learner_id,
    attempt.attempt_number,
    assessment.assessment_type,
    attempt.status
  INTO
    v_assessment_id,
    v_assessment_version_id,
    v_pathway_id,
    v_learner_id,
    v_attempt_number,
    v_assessment_type,
    v_attempt_status
  FROM public.assessment_attempts AS attempt
  JOIN public.assessments AS assessment
    ON assessment.id = attempt.assessment_id
  WHERE attempt.id = p_attempt_id;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Assessment attempt was not found.';
  END IF;

  IF v_assessment_type <> 'PRACTICAL'::public.assessment_kind THEN
    RAISE EXCEPTION 'This retrieval function is for practical assessments only.';
  END IF;

  IF v_attempt_status NOT IN (
    'SUBMITTED'::public.assessment_attempt_status,
    'AUTO_GRADED'::public.assessment_attempt_status,
    'AWAITING_REVIEW'::public.assessment_attempt_status,
    'REVIEWED'::public.assessment_attempt_status
  ) THEN
    RAISE EXCEPTION 'Practical work is available only after formal submission.';
  END IF;

  IF NOT public.learning_can_review_pathway_learner(
    v_pathway_id,
    v_learner_id
  ) THEN
    RAISE EXCEPTION 'You are not authorised to review this learner.';
  END IF;

  RETURN QUERY
  SELECT
    attempt.id,
    attempt.assessment_id,
    attempt.assessment_version_id,
    attempt.learner_id,
    attempt.attempt_number,
    submission.submission_description,
    submission.evidence_reference,
    submission.submitted_at
  FROM public.assessment_attempts AS attempt
  JOIN public.practical_assessment_submissions AS submission
    ON submission.attempt_id = attempt.id
  WHERE attempt.id = p_attempt_id
    AND attempt.assessment_id = v_assessment_id
    AND attempt.assessment_version_id = v_assessment_version_id
    AND attempt.learner_id = v_learner_id
    AND attempt.attempt_number = v_attempt_number
    AND submission.submitted_at IS NOT NULL;
END;
$function$;

REVOKE ALL ON FUNCTION
  public.get_practical_attempt_submission_for_review(uuid)
  FROM PUBLIC, anon, authenticated, service_role;

GRANT EXECUTE ON FUNCTION
  public.get_practical_attempt_submission_for_review(uuid)
  TO authenticated;


-- ---------------------------------------------------------------------------
-- 41. Tighten ordinary question marking to initial inserts only
-- ---------------------------------------------------------------------------
-- Existing effective marks may only be changed through CORRECT_MARK.
-- Ordinary automatic and trainer marking operations may create initial marks,
-- but cannot overwrite an existing mark.

CREATE OR REPLACE FUNCTION assessment_private.guard_question_mark_write()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_assessment_id uuid;
  v_pathway_id uuid;
  v_learner_id uuid;
  v_attempt_status public.assessment_attempt_status;
  v_question_points numeric(8,2);
  v_question_method public.assessment_marking_method;
  v_is_automatic boolean := false;
  v_is_trainer_mark boolean := false;
  v_is_correction boolean := false;
BEGIN
  IF TG_OP = 'DELETE' THEN
    RAISE EXCEPTION 'Question marks cannot be deleted';
  END IF;

  IF TG_OP = 'UPDATE' THEN
    IF NEW.id IS DISTINCT FROM OLD.id
       OR NEW.attempt_id IS DISTINCT FROM OLD.attempt_id
       OR NEW.assessment_version_id IS DISTINCT FROM OLD.assessment_version_id
       OR NEW.question_id IS DISTINCT FROM OLD.question_id
       OR NEW.created_at IS DISTINCT FROM OLD.created_at
    THEN
      RAISE EXCEPTION 'Question mark identity fields are immutable';
    END IF;
  END IF;

  SELECT
    attempt.assessment_id,
    assessment.pathway_id,
    attempt.learner_id,
    attempt.status
  INTO
    v_assessment_id,
    v_pathway_id,
    v_learner_id,
    v_attempt_status
  FROM public.assessment_attempts AS attempt
  JOIN public.assessments AS assessment
    ON assessment.id = attempt.assessment_id
  WHERE attempt.id = NEW.attempt_id
    AND attempt.assessment_version_id = NEW.assessment_version_id;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Question mark attempt/version mismatch';
  END IF;

  SELECT question.points, question.marking_method
  INTO v_question_points, v_question_method
  FROM public.assessment_questions AS question
  WHERE question.id = NEW.question_id
    AND question.assessment_version_id = NEW.assessment_version_id;

  IF NOT FOUND
     OR NEW.maximum_points IS DISTINCT FROM v_question_points
     OR NEW.marking_method IS DISTINCT FROM v_question_method
  THEN
    RAISE EXCEPTION 'Question mark does not match published question configuration';
  END IF;

  v_is_automatic :=
    TG_OP = 'INSERT'
    AND v_question_method = 'AUTOMATIC'::public.assessment_marking_method
    AND v_attempt_status IN (
      'SUBMITTED'::public.assessment_attempt_status,
      'AUTO_GRADED'::public.assessment_attempt_status
    )
    AND assessment_private.has_attempt_operation(
      v_assessment_id,
      NEW.attempt_id,
      'AUTO_MARK'
    )
    AND NEW.marked_by IS NULL;

  v_is_trainer_mark :=
    TG_OP = 'INSERT'
    AND v_question_method = 'MANUAL'::public.assessment_marking_method
    AND v_attempt_status IN (
      'SUBMITTED'::public.assessment_attempt_status,
      'AWAITING_REVIEW'::public.assessment_attempt_status
    )
    AND assessment_private.has_attempt_operation(
      v_assessment_id,
      NEW.attempt_id,
      'TRAINER_REVIEW'
    )
    AND public.learning_can_review_pathway_learner(
      v_pathway_id,
      v_learner_id
    )
    AND NEW.marked_by = (SELECT auth.uid());

  v_is_correction :=
    TG_OP = 'UPDATE'
    AND assessment_private.has_attempt_operation(
      v_assessment_id,
      NEW.attempt_id,
      'CORRECT_MARK'
    )
    AND public.learning_can_review_pathway_learner(
      v_pathway_id,
      v_learner_id
    )
    AND NEW.updated_by = (SELECT auth.uid())
    AND NEW.update_reason IS NOT NULL
    AND length(trim(NEW.update_reason)) > 0;

  IF NOT v_is_automatic
     AND NOT v_is_trainer_mark
     AND NOT v_is_correction
  THEN
    RAISE EXCEPTION 'Unauthorised question mark write';
  END IF;

  IF v_is_correction THEN
    NEW.updated_at := now();
  ELSE
    NEW.updated_by := NULL;
    NEW.update_reason := NULL;
    NEW.updated_at := now();
  END IF;

  RETURN NEW;
END;
$function$;

REVOKE ALL ON FUNCTION
  assessment_private.guard_question_mark_write()
  FROM PUBLIC, anon, authenticated, service_role;

-- ---------------------------------------------------------------------------
-- 42. Permit zero-point questions while preserving valid mark boundaries
-- ---------------------------------------------------------------------------

ALTER TABLE public.assessment_question_marks
  DROP CONSTRAINT assessment_question_marks_points_valid;

ALTER TABLE public.assessment_question_marks
  ADD CONSTRAINT assessment_question_marks_points_valid
  CHECK (
    points_earned >= 0
    AND maximum_points >= 0
    AND points_earned <= maximum_points
  );


-- ---------------------------------------------------------------------------
-- 43. True/false option semantics
-- ---------------------------------------------------------------------------

ALTER TABLE public.assessment_question_options
  ADD COLUMN boolean_value boolean;


-- ---------------------------------------------------------------------------
-- 44. Enforce true/false option semantics during publication
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.validate_assessment_version_for_publication(
  p_version_id uuid
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_assessment_type public.assessment_kind;
  v_version_status public.assessment_version_status;
  v_pass_percentage numeric(5,2);
  v_maximum_score numeric(8,2);
  v_question_count bigint;
  v_task_count bigint;
  v_total_points numeric;
  v_question record;
  v_task record;
  v_option_count bigint;
  v_correct_option_count bigint;
  v_true_option_count bigint;
  v_false_option_count bigint;
  v_non_boolean_option_count bigint;
  v_criteria_count bigint;
  v_criteria_points numeric;
BEGIN
  SELECT
    assessment.assessment_type,
    version.status,
    version.pass_percentage,
    version.maximum_score
  INTO
    v_assessment_type,
    v_version_status,
    v_pass_percentage,
    v_maximum_score
  FROM public.assessment_versions AS version
  JOIN public.assessments AS assessment
    ON assessment.id = version.assessment_id
  WHERE version.id = p_version_id
  FOR UPDATE OF version;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Assessment version % does not exist.', p_version_id;
  END IF;

  IF v_version_status <> 'DRAFT'::public.assessment_version_status THEN
    RAISE EXCEPTION 'Only draft assessment versions can be published.';
  END IF;

  SELECT count(*), COALESCE(sum(question.points), 0)
  INTO v_question_count, v_total_points
  FROM public.assessment_questions AS question
  WHERE question.assessment_version_id = p_version_id;

  SELECT count(*)
  INTO v_task_count
  FROM public.assessment_practical_tasks AS task
  WHERE task.assessment_version_id = p_version_id;

  IF v_assessment_type = 'FORMAL'::public.assessment_kind THEN
    IF v_question_count = 0 THEN
      RAISE EXCEPTION 'A formal assessment must contain at least one question.';
    END IF;

    IF v_task_count <> 0 THEN
      RAISE EXCEPTION 'A formal assessment cannot contain practical tasks.';
    END IF;

    IF v_pass_percentage IS NULL THEN
      RAISE EXCEPTION 'A formal assessment must define a pass percentage.';
    END IF;

    IF v_total_points IS DISTINCT FROM v_maximum_score THEN
      RAISE EXCEPTION
        'Formal question points (%) must equal the version maximum score (%).',
        v_total_points, v_maximum_score;
    END IF;

    FOR v_question IN
      SELECT question.id, question.question_type, question.points
      FROM public.assessment_questions AS question
      WHERE question.assessment_version_id = p_version_id
    LOOP
      SELECT count(*)
      INTO v_option_count
      FROM public.assessment_question_options AS option
      WHERE option.question_id = v_question.id;

      SELECT count(*)
      INTO v_correct_option_count
      FROM public.assessment_answer_key_options AS answer_option
      WHERE answer_option.question_id = v_question.id;

      SELECT count(*)
      INTO v_non_boolean_option_count
      FROM public.assessment_question_options AS option
      WHERE option.question_id = v_question.id
        AND option.boolean_value IS NOT NULL;

      IF v_question.question_type <>
         'TRUE_FALSE'::public.assessment_question_type
         AND v_non_boolean_option_count <> 0 THEN
        RAISE EXCEPTION
          'Only true/false question options may define boolean values (question %).',
          v_question.id;
      END IF;

      IF v_question.question_type IN (
        'SINGLE_CHOICE'::public.assessment_question_type,
        'MULTIPLE_CHOICE'::public.assessment_question_type,
        'TRUE_FALSE'::public.assessment_question_type
      ) THEN
        IF v_option_count < 2 THEN
          RAISE EXCEPTION
            'Objective question % must have at least two options.',
            v_question.id;
        END IF;

        IF NOT EXISTS (
          SELECT 1
          FROM public.assessment_answer_keys AS answer_key
          WHERE answer_key.question_id = v_question.id
        ) THEN
          RAISE EXCEPTION
            'Objective question % must have a protected answer key.',
            v_question.id;
        END IF;

        IF v_correct_option_count = 0 THEN
          RAISE EXCEPTION
            'Objective question % must identify at least one correct option.',
            v_question.id;
        END IF;

        IF v_question.question_type IN (
          'SINGLE_CHOICE'::public.assessment_question_type,
          'TRUE_FALSE'::public.assessment_question_type
        ) AND v_correct_option_count <> 1 THEN
          RAISE EXCEPTION
            'Question % must have exactly one correct option.',
            v_question.id;
        END IF;

        IF v_question.question_type = 'TRUE_FALSE'::public.assessment_question_type THEN
          IF v_option_count <> 2 THEN
            RAISE EXCEPTION
              'True/false question % must have exactly two options.',
              v_question.id;
          END IF;

          SELECT
            count(*) FILTER (WHERE option.boolean_value IS TRUE),
            count(*) FILTER (WHERE option.boolean_value IS FALSE)
          INTO
            v_true_option_count,
            v_false_option_count
          FROM public.assessment_question_options AS option
          WHERE option.question_id = v_question.id;

          IF v_true_option_count <> 1 OR v_false_option_count <> 1 THEN
            RAISE EXCEPTION
              'True/false question % must have exactly one true option and one false option.',
              v_question.id;
          END IF;
        END IF;

        IF EXISTS (
          SELECT 1
          FROM public.assessment_question_marking_criteria AS criterion
          WHERE criterion.question_id = v_question.id
        ) THEN
          RAISE EXCEPTION
            'Objective question % cannot have manual marking criteria.',
            v_question.id;
        END IF;

      ELSIF v_question.question_type =
            'SHORT_ANSWER'::public.assessment_question_type THEN

        SELECT count(*), COALESCE(sum(criterion.maximum_points), 0)
        INTO v_criteria_count, v_criteria_points
        FROM public.assessment_question_marking_criteria AS criterion
        WHERE criterion.question_id = v_question.id;

        IF v_criteria_count = 0 THEN
          RAISE EXCEPTION
            'Short-answer question % must have marking criteria.',
            v_question.id;
        END IF;

        IF v_criteria_points IS DISTINCT FROM v_question.points THEN
          RAISE EXCEPTION
            'Short-answer criteria points (%) must equal question % points (%).',
            v_criteria_points, v_question.id, v_question.points;
        END IF;
      END IF;
    END LOOP;

  ELSIF v_assessment_type = 'PRACTICAL'::public.assessment_kind THEN
    IF v_task_count = 0 THEN
      RAISE EXCEPTION 'A practical assessment must contain at least one task.';
    END IF;

    IF v_question_count <> 0 THEN
      RAISE EXCEPTION 'A practical assessment cannot contain formal questions.';
    END IF;

    IF v_pass_percentage IS NOT NULL THEN
      RAISE EXCEPTION
        'Practical assessment outcomes are determined by trainer decisions, not a pass percentage.';
    END IF;

    SELECT COALESCE(sum(task.maximum_points), 0)
    INTO v_total_points
    FROM public.assessment_practical_tasks AS task
    WHERE task.assessment_version_id = p_version_id;

    IF EXISTS (
      SELECT 1
      FROM public.assessment_practical_tasks AS task
      WHERE task.assessment_version_id = p_version_id
        AND (
          task.maximum_points IS NULL
          OR task.maximum_points <= 0
        )
    ) THEN
      RAISE EXCEPTION
        'Every practical task must have a positive maximum-points value.';
    END IF;

    IF v_total_points IS DISTINCT FROM v_maximum_score THEN
      RAISE EXCEPTION
        'Practical task points (%) must equal the version maximum score (%).',
        v_total_points, v_maximum_score;
    END IF;

    FOR v_task IN
      SELECT task.id, task.maximum_points
      FROM public.assessment_practical_tasks AS task
      WHERE task.assessment_version_id = p_version_id
    LOOP
      SELECT count(*), COALESCE(sum(criterion.maximum_points), 0)
      INTO v_criteria_count, v_criteria_points
      FROM public.assessment_practical_task_marking_criteria AS criterion
      WHERE criterion.practical_task_id = v_task.id;

      IF v_criteria_count = 0 THEN
        RAISE EXCEPTION
          'Practical task % must have marking criteria.',
          v_task.id;
      END IF;

      IF v_criteria_points IS DISTINCT FROM v_task.maximum_points THEN
        RAISE EXCEPTION
          'Practical task % criteria points (%) must equal its maximum points (%).',
          v_task.id, v_criteria_points, v_task.maximum_points;
      END IF;
    END LOOP;
  END IF;
END;
$function$;

REVOKE ALL ON FUNCTION
  public.validate_assessment_version_for_publication(uuid)
  FROM PUBLIC, anon, authenticated, service_role;


-- ============================================================================
-- 45. AI evaluation runs
-- ============================================================================
-- Stores provider-independent AI evaluation runs.
-- No learner evidence is sent to an external provider by this migration.
-- Every run is bound to the exact assessment version used by its attempt.

CREATE TYPE public.assessment_ai_evaluation_status AS ENUM (
  'PENDING',
  'RUNNING',
  'COMPLETED',
  'FAILED',
  'CANCELLED'
);

CREATE TABLE public.assessment_ai_evaluations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  attempt_id uuid NOT NULL,
  assessment_version_id uuid NOT NULL,
  provider text NOT NULL,
  model text NOT NULL,
  prompt_version text NOT NULL,
  status public.assessment_ai_evaluation_status
    NOT NULL DEFAULT 'PENDING',
  initiated_by uuid REFERENCES public.profiles(id) ON DELETE RESTRICT,
  started_at timestamptz,
  completed_at timestamptz,
  failure_code text,
  metadata jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),

  CONSTRAINT assessment_ai_evaluations_attempt_version_fk
    FOREIGN KEY (attempt_id, assessment_version_id)
    REFERENCES public.assessment_attempts(id, assessment_version_id)
    ON DELETE RESTRICT,

  CONSTRAINT assessment_ai_evaluations_metadata_object
    CHECK (jsonb_typeof(metadata) = 'object'),

  CONSTRAINT assessment_ai_evaluations_provider_not_blank
    CHECK (length(trim(provider)) > 0),

  CONSTRAINT assessment_ai_evaluations_model_not_blank
    CHECK (length(trim(model)) > 0),

  CONSTRAINT assessment_ai_evaluations_prompt_version_not_blank
    CHECK (length(trim(prompt_version)) > 0),

  CONSTRAINT assessment_ai_evaluations_failure_code_not_blank
    CHECK (failure_code IS NULL OR length(trim(failure_code)) > 0),

  CONSTRAINT assessment_ai_evaluations_timestamps_valid
    CHECK (
      completed_at IS NULL
      OR (
        started_at IS NOT NULL
        AND completed_at >= started_at
      )
    ),

  CONSTRAINT assessment_ai_evaluations_status_timestamps
    CHECK (
      (
        status = 'PENDING'
        AND started_at IS NULL
        AND completed_at IS NULL
      )
      OR
      (
        status = 'RUNNING'
        AND started_at IS NOT NULL
        AND completed_at IS NULL
      )
      OR
      (
        status IN ('COMPLETED', 'FAILED')
        AND started_at IS NOT NULL
        AND completed_at IS NOT NULL
      )
      OR status = 'CANCELLED'
    ),

  CONSTRAINT assessment_ai_evaluations_id_attempt_version_unique
    UNIQUE (id, attempt_id, assessment_version_id)
);

CREATE INDEX assessment_ai_evaluations_attempt_idx
  ON public.assessment_ai_evaluations(attempt_id, created_at DESC);

CREATE INDEX assessment_ai_evaluations_status_idx
  ON public.assessment_ai_evaluations(status, created_at);


-- ---------------------------------------------------------------------------
-- 45A. AI evaluation cancellation timestamp integrity
-- ---------------------------------------------------------------------------

ALTER TABLE public.assessment_ai_evaluations
  ADD COLUMN cancelled_at timestamptz;

ALTER TABLE public.assessment_ai_evaluations
  DROP CONSTRAINT assessment_ai_evaluations_status_timestamps;

ALTER TABLE public.assessment_ai_evaluations
  ADD CONSTRAINT assessment_ai_evaluations_status_timestamps
  CHECK (
    (
      status = 'PENDING'
      AND started_at IS NULL
      AND completed_at IS NULL
      AND cancelled_at IS NULL
    )
    OR
    (
      status = 'RUNNING'
      AND started_at IS NOT NULL
      AND completed_at IS NULL
      AND cancelled_at IS NULL
    )
    OR
    (
      status IN ('COMPLETED', 'FAILED')
      AND started_at IS NOT NULL
      AND completed_at IS NOT NULL
      AND cancelled_at IS NULL
    )
    OR
    (
      status = 'CANCELLED'
      AND completed_at IS NULL
      AND cancelled_at IS NOT NULL
      AND (
        started_at IS NULL
        OR cancelled_at >= started_at
      )
    )
  );


-- ============================================================================
-- 46. AI evaluation items
-- ============================================================================
-- Stores provisional AI suggestions against exact-version assessment targets.
-- These suggestions are not effective marks or learner-facing feedback.

CREATE TABLE public.assessment_ai_evaluation_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  evaluation_id uuid NOT NULL,
  attempt_id uuid NOT NULL,
  assessment_version_id uuid NOT NULL,
  question_id uuid,
  practical_task_id uuid,
  criterion_id uuid,
  proposed_points numeric(8,2),
  maximum_points numeric(8,2) NOT NULL,
  proposed_qualitative_outcome text,
  feedback text NOT NULL DEFAULT '',
  rationale text NOT NULL DEFAULT '',
  metadata jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),

  CONSTRAINT assessment_ai_evaluation_items_evaluation_fk
    FOREIGN KEY (evaluation_id, attempt_id, assessment_version_id)
    REFERENCES public.assessment_ai_evaluations(
      id,
      attempt_id,
      assessment_version_id
    )
    ON DELETE RESTRICT,

  CONSTRAINT assessment_ai_evaluation_items_question_version_fk
    FOREIGN KEY (question_id, assessment_version_id)
    REFERENCES public.assessment_questions(id, assessment_version_id)
    ON DELETE RESTRICT,

  CONSTRAINT assessment_ai_evaluation_items_task_version_fk
    FOREIGN KEY (practical_task_id, assessment_version_id)
    REFERENCES public.assessment_practical_tasks(id, assessment_version_id)
    ON DELETE RESTRICT,

  CONSTRAINT assessment_ai_evaluation_items_criterion_task_fk
    FOREIGN KEY (criterion_id, practical_task_id)
    REFERENCES public.assessment_practical_task_marking_criteria(
      id,
      practical_task_id
    )
    ON DELETE RESTRICT,

  CONSTRAINT assessment_ai_evaluation_items_target_type
    CHECK (
      (
        question_id IS NOT NULL
        AND practical_task_id IS NULL
        AND criterion_id IS NULL
      )
      OR
      (
        question_id IS NULL
        AND practical_task_id IS NOT NULL
        AND criterion_id IS NOT NULL
      )
    ),

  CONSTRAINT assessment_ai_evaluation_items_points_valid
    CHECK (
      maximum_points >= 0
      AND (
        proposed_points IS NULL
        OR (
          proposed_points >= 0
          AND proposed_points <= maximum_points
        )
      )
    ),

  CONSTRAINT assessment_ai_evaluation_items_suggestion_present
    CHECK (
      proposed_points IS NOT NULL
      OR (
        proposed_qualitative_outcome IS NOT NULL
        AND length(trim(proposed_qualitative_outcome)) > 0
      )
    ),

  CONSTRAINT assessment_ai_evaluation_items_qualitative_not_blank
    CHECK (
      proposed_qualitative_outcome IS NULL
      OR length(trim(proposed_qualitative_outcome)) > 0
    ),

  CONSTRAINT assessment_ai_evaluation_items_metadata_object
    CHECK (jsonb_typeof(metadata) = 'object'),

  CONSTRAINT assessment_ai_evaluation_items_id_evaluation_unique
    UNIQUE (id, evaluation_id)
);

CREATE UNIQUE INDEX assessment_ai_evaluation_items_question_unique
  ON public.assessment_ai_evaluation_items(evaluation_id, question_id)
  WHERE question_id IS NOT NULL;

CREATE UNIQUE INDEX assessment_ai_evaluation_items_criterion_unique
  ON public.assessment_ai_evaluation_items(evaluation_id, criterion_id)
  WHERE criterion_id IS NOT NULL;

CREATE INDEX assessment_ai_evaluation_items_attempt_idx
  ON public.assessment_ai_evaluation_items(attempt_id, created_at);


-- ---------------------------------------------------------------------------
-- 46A. AI evaluation item integrity and immutability guard
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION assessment_private.guard_ai_evaluation_item_write()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_attempt_status public.assessment_attempt_status;
  v_assessment_type public.assessment_kind;
  v_evaluation_status public.assessment_ai_evaluation_status;
  v_question_type public.assessment_question_type;
  v_question_marking_method public.assessment_marking_method;
  v_question_points numeric(8,2);
  v_criterion_points numeric(8,2);
BEGIN
  IF TG_OP <> 'INSERT' THEN
    RAISE EXCEPTION
      'AI evaluation suggestions cannot be updated or deleted';
  END IF;

  SELECT
    a.status,
    definition.assessment_type,
    evaluation.status
  INTO
    v_attempt_status,
    v_assessment_type,
    v_evaluation_status
  FROM public.assessment_attempts AS a
  JOIN public.assessments AS definition
    ON definition.id = a.assessment_id
  JOIN public.assessment_ai_evaluations AS evaluation
    ON evaluation.id = NEW.evaluation_id
   AND evaluation.attempt_id = a.id
   AND evaluation.assessment_version_id = a.assessment_version_id
  WHERE a.id = NEW.attempt_id
    AND a.assessment_version_id = NEW.assessment_version_id;

  IF NOT FOUND THEN
    RAISE EXCEPTION
      'AI evaluation item does not match its attempt and evaluation';
  END IF;

  IF v_attempt_status <> 'AWAITING_REVIEW' THEN
    RAISE EXCEPTION
      'AI evaluation items require an attempt awaiting review';
  END IF;

  IF v_evaluation_status <> 'RUNNING' THEN
    RAISE EXCEPTION
      'AI evaluation items can only be added to a running evaluation';
  END IF;

  IF NEW.question_id IS NOT NULL THEN
    IF v_assessment_type <> 'FORMAL' THEN
      RAISE EXCEPTION
        'Question-based AI evaluation items require a formal assessment';
    END IF;

    SELECT
      question.question_type,
      question.marking_method,
      question.points
    INTO
      v_question_type,
      v_question_marking_method,
      v_question_points
    FROM public.assessment_questions AS question
    WHERE question.id = NEW.question_id
      AND question.assessment_version_id = NEW.assessment_version_id;

    IF NOT FOUND
       OR v_question_type <> 'SHORT_ANSWER'
       OR v_question_marking_method <> 'MANUAL' THEN
      RAISE EXCEPTION
        'AI evaluation is restricted to manually marked short-answer questions';
    END IF;

    IF NEW.maximum_points <> v_question_points
       OR NEW.proposed_points IS NULL THEN
      RAISE EXCEPTION
        'Formal short-answer suggestions require the question maximum and numeric proposed points';
    END IF;

  ELSIF NEW.criterion_id IS NOT NULL THEN
    IF v_assessment_type <> 'PRACTICAL' THEN
      RAISE EXCEPTION
        'Rubric-based AI evaluation items require a practical assessment';
    END IF;

    SELECT criterion.maximum_points
    INTO v_criterion_points
    FROM public.assessment_practical_task_marking_criteria AS criterion
    WHERE criterion.id = NEW.criterion_id
      AND criterion.practical_task_id = NEW.practical_task_id;

    IF NOT FOUND OR NEW.maximum_points <> v_criterion_points THEN
      RAISE EXCEPTION
        'AI evaluation maximum must match the practical rubric criterion';
    END IF;
  ELSE
    RAISE EXCEPTION
      'AI evaluation item must identify a question or practical criterion';
  END IF;

  RETURN NEW;
END;
$function$;

REVOKE ALL ON FUNCTION
  assessment_private.guard_ai_evaluation_item_write()
  FROM PUBLIC, anon, authenticated, service_role;

CREATE TRIGGER assessment_ai_evaluation_items_write_guard
  BEFORE INSERT OR UPDATE OR DELETE
  ON public.assessment_ai_evaluation_items
  FOR EACH ROW
  EXECUTE FUNCTION assessment_private.guard_ai_evaluation_item_write();


-- ============================================================================
-- 47. AI evaluation trainer decisions
-- ============================================================================
-- Preserves each trainer decision independently from the original AI output.
-- These decisions do not directly create effective marks or learner feedback.

CREATE TYPE public.assessment_ai_approval_decision AS ENUM (
  'APPROVED',
  'ADJUSTED',
  'REJECTED'
);

CREATE TABLE public.assessment_ai_approvals (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  evaluation_item_id uuid NOT NULL,
  evaluation_id uuid NOT NULL,
  attempt_id uuid NOT NULL,
  assessment_version_id uuid NOT NULL,
  decision_number integer NOT NULL,
  decision public.assessment_ai_approval_decision NOT NULL,
  accepted_points numeric(8,2),
  accepted_qualitative_outcome text,
  trainer_feedback text NOT NULL DEFAULT '',
  reviewer_id uuid NOT NULL
    REFERENCES public.profiles(id) ON DELETE RESTRICT,
  reason text,
  decided_at timestamptz NOT NULL DEFAULT now(),

  CONSTRAINT assessment_ai_approvals_item_evaluation_fk
    FOREIGN KEY (evaluation_item_id, evaluation_id)
    REFERENCES public.assessment_ai_evaluation_items(id, evaluation_id)
    ON DELETE RESTRICT,

  CONSTRAINT assessment_ai_approvals_evaluation_attempt_version_fk
    FOREIGN KEY (evaluation_id, attempt_id, assessment_version_id)
    REFERENCES public.assessment_ai_evaluations(
      id,
      attempt_id,
      assessment_version_id
    )
    ON DELETE RESTRICT,

  CONSTRAINT assessment_ai_approvals_decision_number_positive
    CHECK (decision_number > 0),

  CONSTRAINT assessment_ai_approvals_accepted_points_nonnegative
    CHECK (accepted_points IS NULL OR accepted_points >= 0),

  CONSTRAINT assessment_ai_approvals_qualitative_not_blank
    CHECK (
      accepted_qualitative_outcome IS NULL
      OR length(trim(accepted_qualitative_outcome)) > 0
    ),

  CONSTRAINT assessment_ai_approvals_decision_values
    CHECK (
      (
        decision = 'REJECTED'
        AND accepted_points IS NULL
        AND accepted_qualitative_outcome IS NULL
        AND reason IS NOT NULL
        AND length(trim(reason)) > 0
      )
      OR
      (
        decision = 'APPROVED'
        AND reason IS NULL
      )
      OR
      (
        decision = 'ADJUSTED'
        AND (
          accepted_points IS NOT NULL
          OR accepted_qualitative_outcome IS NOT NULL
        )
        AND reason IS NOT NULL
        AND length(trim(reason)) > 0
      )
    ),

  CONSTRAINT assessment_ai_approvals_reason_not_blank
    CHECK (reason IS NULL OR length(trim(reason)) > 0),

  CONSTRAINT assessment_ai_approvals_item_sequence_unique
    UNIQUE (evaluation_item_id, decision_number)
);

CREATE INDEX assessment_ai_approvals_attempt_idx
  ON public.assessment_ai_approvals(attempt_id, decided_at);

CREATE INDEX assessment_ai_approvals_reviewer_idx
  ON public.assessment_ai_approvals(reviewer_id, decided_at DESC);


-- ---------------------------------------------------------------------------
-- 47A. AI trainer decision integrity and immutability guard
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION assessment_private.guard_ai_approval_write()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_item public.assessment_ai_evaluation_items%ROWTYPE;
  v_evaluation_status public.assessment_ai_evaluation_status;
  v_attempt_status public.assessment_attempt_status;
  v_pathway_id uuid;
  v_expected_decision_number integer;
BEGIN
  IF TG_OP <> 'INSERT' THEN
    RAISE EXCEPTION
      'AI trainer decision history cannot be updated or deleted';
  END IF;

  IF auth.uid() IS NULL OR NEW.reviewer_id <> auth.uid() THEN
    RAISE EXCEPTION
      'AI evaluation decisions must be made by the authenticated reviewer';
  END IF;

  SELECT item.*
  INTO v_item
  FROM public.assessment_ai_evaluation_items AS item
  WHERE item.id = NEW.evaluation_item_id
    AND item.evaluation_id = NEW.evaluation_id
    AND item.attempt_id = NEW.attempt_id
    AND item.assessment_version_id = NEW.assessment_version_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION
      'AI approval does not match its evaluation item';
  END IF;

  SELECT
    evaluation.status,
    attempt.status,
    assessment.pathway_id
  INTO
    v_evaluation_status,
    v_attempt_status,
    v_pathway_id
  FROM public.assessment_ai_evaluations AS evaluation
  JOIN public.assessment_attempts AS attempt
    ON attempt.id = evaluation.attempt_id
   AND attempt.assessment_version_id = evaluation.assessment_version_id
  JOIN public.assessments AS assessment
    ON assessment.id = attempt.assessment_id
  WHERE evaluation.id = NEW.evaluation_id
    AND evaluation.attempt_id = NEW.attempt_id
    AND evaluation.assessment_version_id = NEW.assessment_version_id;

  IF NOT FOUND
     OR v_evaluation_status <> 'COMPLETED'
     OR v_attempt_status <> 'AWAITING_REVIEW' THEN
    RAISE EXCEPTION
      'Only completed AI evaluations for attempts awaiting review can be decided';
  END IF;

  IF NOT public.learning_can_review_pathway_learner(
    v_pathway_id,
    (
      SELECT attempt.learner_id
      FROM public.assessment_attempts AS attempt
      WHERE attempt.id = NEW.attempt_id
    )
  ) THEN
    RAISE EXCEPTION
      'Reviewer is not authorised to review this learner on this pathway';
  END IF;

  SELECT COALESCE(MAX(approval.decision_number), 0) + 1
  INTO v_expected_decision_number
  FROM public.assessment_ai_approvals AS approval
  WHERE approval.evaluation_item_id = NEW.evaluation_item_id;

  IF NEW.decision_number <> v_expected_decision_number THEN
    RAISE EXCEPTION
      'AI decision number must be the next sequential number: %',
      v_expected_decision_number;
  END IF;

  IF NEW.accepted_points IS NOT NULL
     AND NEW.accepted_points > v_item.maximum_points THEN
    RAISE EXCEPTION
      'Accepted points cannot exceed the evaluation item maximum';
  END IF;

  IF v_item.question_id IS NOT NULL
     AND NEW.decision <> 'REJECTED'
     AND NEW.accepted_points IS NULL THEN
    RAISE EXCEPTION
      'Formal short-answer decisions require accepted numeric points';
  END IF;

  IF NEW.decision = 'APPROVED'
     AND (
       NEW.accepted_points IS DISTINCT FROM v_item.proposed_points
       OR NEW.accepted_qualitative_outcome
          IS DISTINCT FROM v_item.proposed_qualitative_outcome
     ) THEN
    RAISE EXCEPTION
      'An approved decision must preserve the AI-proposed values';
  END IF;

  RETURN NEW;
END;
$function$;

REVOKE ALL ON FUNCTION
  assessment_private.guard_ai_approval_write()
  FROM PUBLIC, anon, authenticated, service_role;

CREATE TRIGGER assessment_ai_approvals_write_guard
  BEFORE INSERT OR UPDATE OR DELETE
  ON public.assessment_ai_approvals
  FOR EACH ROW
  EXECUTE FUNCTION assessment_private.guard_ai_approval_write();


-- ---------------------------------------------------------------------------
-- 48. Private AI evaluation operation authorisation
-- ---------------------------------------------------------------------------

CREATE TABLE assessment_private.ai_evaluation_operations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  transaction_id bigint NOT NULL DEFAULT txid_current(),
  attempt_id uuid NOT NULL,
  evaluation_id uuid,
  actor_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
  operation text NOT NULL,
  operation_reason text,
  created_at timestamptz NOT NULL DEFAULT now(),

  CONSTRAINT ai_evaluation_operations_type
    CHECK (
      operation IN (
        'CREATE_EVALUATION',
        'START_EVALUATION',
        'COMPLETE_EVALUATION',
        'FAIL_EVALUATION',
        'CANCEL_EVALUATION'
      )
    ),

  CONSTRAINT ai_evaluation_operations_reason_not_blank
    CHECK (
      operation_reason IS NULL
      OR length(trim(operation_reason)) > 0
    )
);

CREATE INDEX ai_evaluation_operations_lookup_idx
  ON assessment_private.ai_evaluation_operations(
    transaction_id,
    attempt_id,
    evaluation_id,
    operation,
    actor_id
  );

REVOKE ALL ON TABLE assessment_private.ai_evaluation_operations
  FROM PUBLIC, anon, authenticated, service_role;


-- ---------------------------------------------------------------------------
-- 49. Private AI evaluation operation authorisation helper
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION assessment_private.has_ai_evaluation_operation(
  p_attempt_id uuid,
  p_evaluation_id uuid,
  p_operation text
)
RETURNS boolean
LANGUAGE sql
VOLATILE
SECURITY DEFINER
SET search_path = ''
AS $function$
  SELECT
    auth.uid() IS NOT NULL
    AND EXISTS (
      SELECT 1
      FROM assessment_private.ai_evaluation_operations AS operation
      WHERE operation.transaction_id = txid_current()
        AND operation.attempt_id = p_attempt_id
        AND operation.evaluation_id IS NOT DISTINCT FROM p_evaluation_id
        AND operation.operation = p_operation
        AND operation.actor_id = auth.uid()
    );
$function$;

REVOKE ALL ON FUNCTION
  assessment_private.has_ai_evaluation_operation(uuid, uuid, text)
  FROM PUBLIC, anon, authenticated, service_role;


-- ---------------------------------------------------------------------------
-- 50. AI evaluation lifecycle and completion guard
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION assessment_private.guard_ai_evaluation_write()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_attempt_status public.assessment_attempt_status;
  v_assessment_kind public.assessment_kind;
  v_pathway_id uuid;
  v_learner_id uuid;
  v_expected_item_count bigint;
  v_actual_item_count bigint;
  v_required_operation text;
BEGIN
  IF TG_OP = 'DELETE' THEN
    RAISE EXCEPTION
      'AI evaluation runs cannot be deleted';
  END IF;

  SELECT
    attempt.status,
    assessment.assessment_type,
    assessment.pathway_id,
    attempt.learner_id
  INTO
    v_attempt_status,
    v_assessment_kind,
    v_pathway_id,
    v_learner_id
  FROM public.assessment_attempts AS attempt
  JOIN public.assessments AS assessment
    ON assessment.id = attempt.assessment_id
  WHERE attempt.id = NEW.attempt_id
    AND attempt.assessment_version_id = NEW.assessment_version_id;

  IF NOT FOUND OR v_attempt_status <> 'AWAITING_REVIEW' THEN
    RAISE EXCEPTION
      'AI evaluation requires an attempt awaiting review';
  END IF;

  IF auth.uid() IS NULL
     OR NOT public.learning_can_review_pathway_learner(
       v_pathway_id,
       v_learner_id
     ) THEN
    RAISE EXCEPTION
      'Actor is not authorised to evaluate this learner on this pathway';
  END IF;

  IF TG_OP = 'INSERT' THEN
    IF NEW.status <> 'PENDING'
       OR NEW.initiated_by IS DISTINCT FROM auth.uid()
       OR NEW.started_at IS NOT NULL
       OR NEW.completed_at IS NOT NULL
       OR NEW.cancelled_at IS NOT NULL
       OR NEW.failure_code IS NOT NULL THEN
      RAISE EXCEPTION
        'New AI evaluations must begin in PENDING state';
    END IF;

    IF NOT assessment_private.has_ai_evaluation_operation(
      NEW.attempt_id,
      NULL,
      'CREATE_EVALUATION'
    ) THEN
      RAISE EXCEPTION
        'AI evaluation creation is not authorised';
    END IF;

    RETURN NEW;
  END IF;

  IF NEW.id IS DISTINCT FROM OLD.id
     OR NEW.attempt_id IS DISTINCT FROM OLD.attempt_id
     OR NEW.assessment_version_id IS DISTINCT FROM OLD.assessment_version_id
     OR NEW.provider IS DISTINCT FROM OLD.provider
     OR NEW.model IS DISTINCT FROM OLD.model
     OR NEW.prompt_version IS DISTINCT FROM OLD.prompt_version
     OR NEW.initiated_by IS DISTINCT FROM OLD.initiated_by
     OR NEW.metadata IS DISTINCT FROM OLD.metadata
     OR NEW.created_at IS DISTINCT FROM OLD.created_at THEN
    RAISE EXCEPTION
      'AI evaluation identity and creation metadata are immutable';
  END IF;

  IF NEW.status = OLD.status THEN
    RAISE EXCEPTION
      'AI evaluation updates must make a valid lifecycle transition';
  END IF;

  IF OLD.status = 'PENDING' AND NEW.status = 'RUNNING' THEN
    v_required_operation := 'START_EVALUATION';

    IF NEW.started_at IS NULL
       OR NEW.completed_at IS NOT NULL
       OR NEW.cancelled_at IS NOT NULL
       OR NEW.failure_code IS NOT NULL THEN
      RAISE EXCEPTION
        'Starting an evaluation requires a start timestamp only';
    END IF;

  ELSIF OLD.status = 'RUNNING' AND NEW.status = 'COMPLETED' THEN
    v_required_operation := 'COMPLETE_EVALUATION';

    IF NEW.started_at IS DISTINCT FROM OLD.started_at
       OR NEW.completed_at IS NULL
       OR NEW.completed_at < OLD.started_at
       OR NEW.cancelled_at IS NOT NULL
       OR NEW.failure_code IS NOT NULL THEN
      RAISE EXCEPTION
        'Completed evaluations require valid completion timestamps';
    END IF;

    IF v_assessment_kind = 'FORMAL' THEN
      SELECT COUNT(*)
      INTO v_expected_item_count
      FROM public.assessment_questions AS question
      WHERE question.assessment_version_id = NEW.assessment_version_id
        AND question.question_type = 'SHORT_ANSWER'
        AND question.marking_method = 'MANUAL';
    ELSE
      SELECT COUNT(*)
      INTO v_expected_item_count
      FROM public.assessment_practical_task_marking_criteria AS criterion
      JOIN public.assessment_practical_tasks AS task
        ON task.id = criterion.practical_task_id
      WHERE task.assessment_version_id = NEW.assessment_version_id;
    END IF;

    SELECT COUNT(*)
    INTO v_actual_item_count
    FROM public.assessment_ai_evaluation_items AS item
    WHERE item.evaluation_id = NEW.id;

    IF v_expected_item_count = 0
       OR v_actual_item_count <> v_expected_item_count THEN
      RAISE EXCEPTION
        'AI evaluation cannot complete until every required item has been evaluated';
    END IF;

  ELSIF OLD.status = 'RUNNING' AND NEW.status = 'FAILED' THEN
    v_required_operation := 'FAIL_EVALUATION';

    IF NEW.started_at IS DISTINCT FROM OLD.started_at
       OR NEW.completed_at IS NULL
       OR NEW.completed_at < OLD.started_at
       OR NEW.cancelled_at IS NOT NULL
       OR NEW.failure_code IS NULL
       OR length(trim(NEW.failure_code)) = 0 THEN
      RAISE EXCEPTION
        'Failed evaluations require a completion timestamp and failure code';
    END IF;

  ELSIF OLD.status IN ('PENDING', 'RUNNING')
        AND NEW.status = 'CANCELLED' THEN
    v_required_operation := 'CANCEL_EVALUATION';

    IF NEW.started_at IS DISTINCT FROM OLD.started_at
       OR NEW.completed_at IS NOT NULL
       OR NEW.cancelled_at IS NULL
       OR (
         NEW.started_at IS NOT NULL
         AND NEW.cancelled_at < NEW.started_at
       )
       OR NEW.failure_code IS NOT NULL THEN
      RAISE EXCEPTION
        'Cancelled evaluations require a valid cancellation timestamp';
    END IF;

  ELSE
    RAISE EXCEPTION
      'Invalid AI evaluation lifecycle transition: % to %',
      OLD.status,
      NEW.status;
  END IF;

  IF NOT assessment_private.has_ai_evaluation_operation(
    NEW.attempt_id,
    NEW.id,
    v_required_operation
  ) THEN
    RAISE EXCEPTION
      'AI evaluation lifecycle operation is not authorised';
  END IF;

  RETURN NEW;
END;
$function$;

REVOKE ALL ON FUNCTION
  assessment_private.guard_ai_evaluation_write()
  FROM PUBLIC, anon, authenticated, service_role;

CREATE TRIGGER assessment_ai_evaluations_write_guard
  BEFORE INSERT OR UPDATE OR DELETE
  ON public.assessment_ai_evaluations
  FOR EACH ROW
  EXECUTE FUNCTION assessment_private.guard_ai_evaluation_write();


-- ---------------------------------------------------------------------------
-- 51. Authorise controlled AI evaluation item insertion
-- ---------------------------------------------------------------------------

ALTER TABLE assessment_private.ai_evaluation_operations
  DROP CONSTRAINT ai_evaluation_operations_type;

ALTER TABLE assessment_private.ai_evaluation_operations
  ADD CONSTRAINT ai_evaluation_operations_type
  CHECK (
    operation IN (
      'CREATE_EVALUATION',
      'START_EVALUATION',
      'ADD_EVALUATION_ITEM',
      'COMPLETE_EVALUATION',
      'FAIL_EVALUATION',
      'CANCEL_EVALUATION'
    )
  );


-- ---------------------------------------------------------------------------
-- 52. Require controlled authorisation for AI evaluation item insertion
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION assessment_private.guard_ai_evaluation_item_write()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_attempt_status public.assessment_attempt_status;
  v_assessment_type public.assessment_kind;
  v_evaluation_status public.assessment_ai_evaluation_status;
  v_question_type public.assessment_question_type;
  v_question_marking_method public.assessment_marking_method;
  v_question_points numeric(8,2);
  v_criterion_points numeric(8,2);
  v_pathway_id uuid;
  v_learner_id uuid;
BEGIN
  IF TG_OP <> 'INSERT' THEN
    RAISE EXCEPTION
      'AI evaluation suggestions cannot be updated or deleted';
  END IF;

  IF auth.uid() IS NULL THEN
    RAISE EXCEPTION
      'Authentication is required to add AI evaluation items';
  END IF;

  SELECT
    attempt.status,
    definition.assessment_type,
    evaluation.status,
    definition.pathway_id,
    attempt.learner_id
  INTO
    v_attempt_status,
    v_assessment_type,
    v_evaluation_status,
    v_pathway_id,
    v_learner_id
  FROM public.assessment_attempts AS attempt
  JOIN public.assessments AS definition
    ON definition.id = attempt.assessment_id
  JOIN public.assessment_ai_evaluations AS evaluation
    ON evaluation.id = NEW.evaluation_id
   AND evaluation.attempt_id = attempt.id
   AND evaluation.assessment_version_id = attempt.assessment_version_id
  WHERE attempt.id = NEW.attempt_id
    AND attempt.assessment_version_id = NEW.assessment_version_id;

  IF NOT FOUND THEN
    RAISE EXCEPTION
      'AI evaluation item does not match its attempt and evaluation';
  END IF;

  IF v_attempt_status <> 'AWAITING_REVIEW'
     OR v_evaluation_status <> 'RUNNING' THEN
    RAISE EXCEPTION
      'AI evaluation items require a running evaluation for an attempt awaiting review';
  END IF;

  IF NOT public.learning_can_review_pathway_learner(
    v_pathway_id,
    v_learner_id
  ) THEN
    RAISE EXCEPTION
      'Actor is not authorised to review this learner on this pathway';
  END IF;

  IF NOT assessment_private.has_ai_evaluation_operation(
    NEW.attempt_id,
    NEW.evaluation_id,
    'ADD_EVALUATION_ITEM'
  ) THEN
    RAISE EXCEPTION
      'AI evaluation item insertion is not authorised';
  END IF;

  IF NEW.question_id IS NOT NULL THEN
    IF v_assessment_type <> 'FORMAL' THEN
      RAISE EXCEPTION
        'Question-based AI evaluation items require a formal assessment';
    END IF;

    SELECT
      question.question_type,
      question.marking_method,
      question.points
    INTO
      v_question_type,
      v_question_marking_method,
      v_question_points
    FROM public.assessment_questions AS question
    WHERE question.id = NEW.question_id
      AND question.assessment_version_id = NEW.assessment_version_id;

    IF NOT FOUND
       OR v_question_type <> 'SHORT_ANSWER'
       OR v_question_marking_method <> 'MANUAL' THEN
      RAISE EXCEPTION
        'AI evaluation is restricted to manually marked short-answer questions';
    END IF;

    IF NEW.maximum_points <> v_question_points
       OR NEW.proposed_points IS NULL THEN
      RAISE EXCEPTION
        'Formal short-answer suggestions require the question maximum and numeric proposed points';
    END IF;

  ELSIF NEW.criterion_id IS NOT NULL THEN
    IF v_assessment_type <> 'PRACTICAL' THEN
      RAISE EXCEPTION
        'Rubric-based AI evaluation items require a practical assessment';
    END IF;

    SELECT criterion.maximum_points
    INTO v_criterion_points
    FROM public.assessment_practical_task_marking_criteria AS criterion
    WHERE criterion.id = NEW.criterion_id
      AND criterion.practical_task_id = NEW.practical_task_id;

    IF NOT FOUND OR NEW.maximum_points <> v_criterion_points THEN
      RAISE EXCEPTION
        'AI evaluation maximum must match the practical rubric criterion';
    END IF;

  ELSE
    RAISE EXCEPTION
      'AI evaluation item must identify a question or practical criterion';
  END IF;

  RETURN NEW;
END;
$function$;

REVOKE ALL ON FUNCTION
  assessment_private.guard_ai_evaluation_item_write()
  FROM PUBLIC, anon, authenticated, service_role;


-- ---------------------------------------------------------------------------
-- 53. Allow correction reasons on subsequent approved AI decisions
-- ---------------------------------------------------------------------------

ALTER TABLE public.assessment_ai_approvals
  DROP CONSTRAINT assessment_ai_approvals_decision_values;

ALTER TABLE public.assessment_ai_approvals
  ADD CONSTRAINT assessment_ai_approvals_decision_values
  CHECK (
    (
      decision = 'REJECTED'
      AND accepted_points IS NULL
      AND accepted_qualitative_outcome IS NULL
      AND reason IS NOT NULL
      AND length(trim(reason)) > 0
    )
    OR
    (
      decision = 'APPROVED'
      AND (
        reason IS NULL
        OR length(trim(reason)) > 0
      )
    )
    OR
    (
      decision = 'ADJUSTED'
      AND (
        accepted_points IS NOT NULL
        OR accepted_qualitative_outcome IS NOT NULL
      )
      AND reason IS NOT NULL
      AND length(trim(reason)) > 0
    )
  );

-- ---------------------------------------------------------------------------
-- 54. Require reasons when superseding earlier AI trainer decisions
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION assessment_private.guard_ai_approval_write()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_item public.assessment_ai_evaluation_items%ROWTYPE;
  v_evaluation_status public.assessment_ai_evaluation_status;
  v_attempt_status public.assessment_attempt_status;
  v_pathway_id uuid;
  v_expected_decision_number integer;
BEGIN
  IF TG_OP <> 'INSERT' THEN
    RAISE EXCEPTION
      'AI trainer decision history cannot be updated or deleted';
  END IF;

  IF auth.uid() IS NULL OR NEW.reviewer_id <> auth.uid() THEN
    RAISE EXCEPTION
      'AI evaluation decisions must be made by the authenticated reviewer';
  END IF;

  SELECT item.*
  INTO v_item
  FROM public.assessment_ai_evaluation_items AS item
  WHERE item.id = NEW.evaluation_item_id
    AND item.evaluation_id = NEW.evaluation_id
    AND item.attempt_id = NEW.attempt_id
    AND item.assessment_version_id = NEW.assessment_version_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION
      'AI approval does not match its evaluation item';
  END IF;

  SELECT
    evaluation.status,
    attempt.status,
    assessment.pathway_id
  INTO
    v_evaluation_status,
    v_attempt_status,
    v_pathway_id
  FROM public.assessment_ai_evaluations AS evaluation
  JOIN public.assessment_attempts AS attempt
    ON attempt.id = evaluation.attempt_id
   AND attempt.assessment_version_id = evaluation.assessment_version_id
  JOIN public.assessments AS assessment
    ON assessment.id = attempt.assessment_id
  WHERE evaluation.id = NEW.evaluation_id
    AND evaluation.attempt_id = NEW.attempt_id
    AND evaluation.assessment_version_id = NEW.assessment_version_id;

  IF NOT FOUND
     OR v_evaluation_status <> 'COMPLETED'
     OR v_attempt_status <> 'AWAITING_REVIEW' THEN
    RAISE EXCEPTION
      'Only completed AI evaluations for attempts awaiting review can be decided';
  END IF;

  IF NOT public.learning_can_review_pathway_learner(
    v_pathway_id,
    (
      SELECT attempt.learner_id
      FROM public.assessment_attempts AS attempt
      WHERE attempt.id = NEW.attempt_id
    )
  ) THEN
    RAISE EXCEPTION
      'Reviewer is not authorised to review this learner on this pathway';
  END IF;

  SELECT COALESCE(MAX(approval.decision_number), 0) + 1
  INTO v_expected_decision_number
  FROM public.assessment_ai_approvals AS approval
  WHERE approval.evaluation_item_id = NEW.evaluation_item_id;

  IF NEW.decision_number <> v_expected_decision_number THEN
    RAISE EXCEPTION
      'AI decision number must be the next sequential number: %',
      v_expected_decision_number;
  END IF;

  IF v_expected_decision_number > 1
     AND (
       NEW.reason IS NULL
       OR length(trim(NEW.reason)) = 0
     ) THEN
    RAISE EXCEPTION
      'A correction reason is required when superseding an earlier AI decision';
  END IF;

  IF NEW.accepted_points IS NOT NULL
     AND NEW.accepted_points > v_item.maximum_points THEN
    RAISE EXCEPTION
      'Accepted points cannot exceed the evaluation item maximum';
  END IF;

  IF v_item.question_id IS NOT NULL
     AND NEW.decision <> 'REJECTED'
     AND NEW.accepted_points IS NULL THEN
    RAISE EXCEPTION
      'Formal short-answer decisions require accepted numeric points';
  END IF;

  IF NEW.decision = 'APPROVED'
     AND (
       NEW.accepted_points IS DISTINCT FROM v_item.proposed_points
       OR NEW.accepted_qualitative_outcome
          IS DISTINCT FROM v_item.proposed_qualitative_outcome
     ) THEN
    RAISE EXCEPTION
      'An approved decision must preserve the AI-proposed values';
  END IF;

  RETURN NEW;
END;
$function$;

REVOKE ALL ON FUNCTION
  assessment_private.guard_ai_approval_write()
  FROM PUBLIC, anon, authenticated, service_role;

-- ---------------------------------------------------------------------------
-- 55. Serialize AI evaluation item insertion against evaluation completion
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION assessment_private.guard_ai_evaluation_item_write()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_attempt_status public.assessment_attempt_status;
  v_assessment_type public.assessment_kind;
  v_evaluation_status public.assessment_ai_evaluation_status;
  v_question_type public.assessment_question_type;
  v_question_marking_method public.assessment_marking_method;
  v_question_points numeric(8,2);
  v_criterion_points numeric(8,2);
  v_pathway_id uuid;
  v_learner_id uuid;
BEGIN
  IF TG_OP <> 'INSERT' THEN
    RAISE EXCEPTION
      'AI evaluation suggestions cannot be updated or deleted';
  END IF;

  IF auth.uid() IS NULL THEN
    RAISE EXCEPTION
      'Authentication is required to add AI evaluation items';
  END IF;

  SELECT
    attempt.status,
    definition.assessment_type,
    evaluation.status,
    definition.pathway_id,
    attempt.learner_id
  INTO
    v_attempt_status,
    v_assessment_type,
    v_evaluation_status,
    v_pathway_id,
    v_learner_id
  FROM public.assessment_attempts AS attempt
  JOIN public.assessments AS definition
    ON definition.id = attempt.assessment_id
  JOIN public.assessment_ai_evaluations AS evaluation
    ON evaluation.id = NEW.evaluation_id
   AND evaluation.attempt_id = attempt.id
   AND evaluation.assessment_version_id = attempt.assessment_version_id
  WHERE attempt.id = NEW.attempt_id
    AND attempt.assessment_version_id = NEW.assessment_version_id
  FOR UPDATE OF evaluation;

  IF NOT FOUND THEN
    RAISE EXCEPTION
      'AI evaluation item does not match its attempt and evaluation';
  END IF;

  IF v_attempt_status <> 'AWAITING_REVIEW'
     OR v_evaluation_status <> 'RUNNING' THEN
    RAISE EXCEPTION
      'AI evaluation items require a running evaluation for an attempt awaiting review';
  END IF;

  IF NOT public.learning_can_review_pathway_learner(
    v_pathway_id,
    v_learner_id
  ) THEN
    RAISE EXCEPTION
      'Actor is not authorised to review this learner on this pathway';
  END IF;

  IF NOT assessment_private.has_ai_evaluation_operation(
    NEW.attempt_id,
    NEW.evaluation_id,
    'ADD_EVALUATION_ITEM'
  ) THEN
    RAISE EXCEPTION
      'AI evaluation item insertion is not authorised';
  END IF;

  IF NEW.question_id IS NOT NULL THEN
    IF v_assessment_type <> 'FORMAL' THEN
      RAISE EXCEPTION
        'Question-based AI evaluation items require a formal assessment';
    END IF;

    SELECT
      question.question_type,
      question.marking_method,
      question.points
    INTO
      v_question_type,
      v_question_marking_method,
      v_question_points
    FROM public.assessment_questions AS question
    WHERE question.id = NEW.question_id
      AND question.assessment_version_id = NEW.assessment_version_id;

    IF NOT FOUND
       OR v_question_type <> 'SHORT_ANSWER'
       OR v_question_marking_method <> 'MANUAL' THEN
      RAISE EXCEPTION
        'AI evaluation is restricted to manually marked short-answer questions';
    END IF;

    IF NEW.maximum_points <> v_question_points
       OR NEW.proposed_points IS NULL THEN
      RAISE EXCEPTION
        'Formal short-answer suggestions require the question maximum and numeric proposed points';
    END IF;

  ELSIF NEW.criterion_id IS NOT NULL THEN
    IF v_assessment_type <> 'PRACTICAL' THEN
      RAISE EXCEPTION
        'Rubric-based AI evaluation items require a practical assessment';
    END IF;

    SELECT criterion.maximum_points
    INTO v_criterion_points
    FROM public.assessment_practical_task_marking_criteria AS criterion
    WHERE criterion.id = NEW.criterion_id
      AND criterion.practical_task_id = NEW.practical_task_id;

    IF NOT FOUND OR NEW.maximum_points <> v_criterion_points THEN
      RAISE EXCEPTION
        'AI evaluation maximum must match the practical rubric criterion';
    END IF;

  ELSE
    RAISE EXCEPTION
      'AI evaluation item must identify a question or practical criterion';
  END IF;

  RETURN NEW;
END;
$function$;

REVOKE ALL ON FUNCTION
  assessment_private.guard_ai_evaluation_item_write()
  FROM PUBLIC, anon, authenticated, service_role;

-- ---------------------------------------------------------------------------
-- 56. Prevent AI evaluation runs with no eligible evaluation targets
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION assessment_private.guard_ai_evaluation_write()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_attempt_status public.assessment_attempt_status;
  v_assessment_kind public.assessment_kind;
  v_pathway_id uuid;
  v_learner_id uuid;
  v_expected_item_count bigint;
  v_actual_item_count bigint;
  v_required_operation text;
BEGIN
  IF TG_OP = 'DELETE' THEN
    RAISE EXCEPTION
      'AI evaluation runs cannot be deleted';
  END IF;

  SELECT
    attempt.status,
    assessment.assessment_type,
    assessment.pathway_id,
    attempt.learner_id
  INTO
    v_attempt_status,
    v_assessment_kind,
    v_pathway_id,
    v_learner_id
  FROM public.assessment_attempts AS attempt
  JOIN public.assessments AS assessment
    ON assessment.id = attempt.assessment_id
  WHERE attempt.id = NEW.attempt_id
    AND attempt.assessment_version_id = NEW.assessment_version_id;

  IF NOT FOUND OR v_attempt_status <> 'AWAITING_REVIEW' THEN
    RAISE EXCEPTION
      'AI evaluation requires an attempt awaiting review';
  END IF;

  IF auth.uid() IS NULL
     OR NOT public.learning_can_review_pathway_learner(
       v_pathway_id,
       v_learner_id
     ) THEN
    RAISE EXCEPTION
      'Actor is not authorised to evaluate this learner on this pathway';
  END IF;

  IF TG_OP = 'INSERT' THEN
    IF NEW.status <> 'PENDING'
       OR NEW.initiated_by IS DISTINCT FROM auth.uid()
       OR NEW.started_at IS NOT NULL
       OR NEW.completed_at IS NOT NULL
       OR NEW.cancelled_at IS NOT NULL
       OR NEW.failure_code IS NOT NULL THEN
      RAISE EXCEPTION
        'New AI evaluations must begin in PENDING state';
    END IF;

    IF v_assessment_kind = 'FORMAL' THEN
      SELECT COUNT(*)
      INTO v_expected_item_count
      FROM public.assessment_questions AS question
      WHERE question.assessment_version_id = NEW.assessment_version_id
        AND question.question_type = 'SHORT_ANSWER'
        AND question.marking_method = 'MANUAL';
    ELSE
      SELECT COUNT(*)
      INTO v_expected_item_count
      FROM public.assessment_practical_task_marking_criteria AS criterion
      JOIN public.assessment_practical_tasks AS task
        ON task.id = criterion.practical_task_id
      WHERE task.assessment_version_id = NEW.assessment_version_id;
    END IF;

    IF v_expected_item_count = 0 THEN
      RAISE EXCEPTION
        'No AI evaluation run is required because this assessment version has no AI-eligible targets';
    END IF;

    IF NOT assessment_private.has_ai_evaluation_operation(
      NEW.attempt_id,
      NULL,
      'CREATE_EVALUATION'
    ) THEN
      RAISE EXCEPTION
        'AI evaluation creation is not authorised';
    END IF;

    RETURN NEW;
  END IF;

  IF NEW.id IS DISTINCT FROM OLD.id
     OR NEW.attempt_id IS DISTINCT FROM OLD.attempt_id
     OR NEW.assessment_version_id IS DISTINCT FROM OLD.assessment_version_id
     OR NEW.provider IS DISTINCT FROM OLD.provider
     OR NEW.model IS DISTINCT FROM OLD.model
     OR NEW.prompt_version IS DISTINCT FROM OLD.prompt_version
     OR NEW.initiated_by IS DISTINCT FROM OLD.initiated_by
     OR NEW.metadata IS DISTINCT FROM OLD.metadata
     OR NEW.created_at IS DISTINCT FROM OLD.created_at THEN
    RAISE EXCEPTION
      'AI evaluation identity and creation metadata are immutable';
  END IF;

  IF NEW.status = OLD.status THEN
    RAISE EXCEPTION
      'AI evaluation updates must make a valid lifecycle transition';
  END IF;

  IF OLD.status = 'PENDING' AND NEW.status = 'RUNNING' THEN
    v_required_operation := 'START_EVALUATION';

    IF NEW.started_at IS NULL
       OR NEW.completed_at IS NOT NULL
       OR NEW.cancelled_at IS NOT NULL
       OR NEW.failure_code IS NOT NULL THEN
      RAISE EXCEPTION
        'Starting an evaluation requires a start timestamp only';
    END IF;

  ELSIF OLD.status = 'RUNNING' AND NEW.status = 'COMPLETED' THEN
    v_required_operation := 'COMPLETE_EVALUATION';

    IF NEW.started_at IS DISTINCT FROM OLD.started_at
       OR NEW.completed_at IS NULL
       OR NEW.completed_at < OLD.started_at
       OR NEW.cancelled_at IS NOT NULL
       OR NEW.failure_code IS NOT NULL THEN
      RAISE EXCEPTION
        'Completed evaluations require valid completion timestamps';
    END IF;

    IF v_assessment_kind = 'FORMAL' THEN
      SELECT COUNT(*)
      INTO v_expected_item_count
      FROM public.assessment_questions AS question
      WHERE question.assessment_version_id = NEW.assessment_version_id
        AND question.question_type = 'SHORT_ANSWER'
        AND question.marking_method = 'MANUAL';
    ELSE
      SELECT COUNT(*)
      INTO v_expected_item_count
      FROM public.assessment_practical_task_marking_criteria AS criterion
      JOIN public.assessment_practical_tasks AS task
        ON task.id = criterion.practical_task_id
      WHERE task.assessment_version_id = NEW.assessment_version_id;
    END IF;

    SELECT COUNT(*)
    INTO v_actual_item_count
    FROM public.assessment_ai_evaluation_items AS item
    WHERE item.evaluation_id = NEW.id;

    IF v_expected_item_count = 0
       OR v_actual_item_count <> v_expected_item_count THEN
      RAISE EXCEPTION
        'AI evaluation cannot complete until every required item has been evaluated';
    END IF;

  ELSIF OLD.status = 'RUNNING' AND NEW.status = 'FAILED' THEN
    v_required_operation := 'FAIL_EVALUATION';

    IF NEW.started_at IS DISTINCT FROM OLD.started_at
       OR NEW.completed_at IS NULL
       OR NEW.completed_at < OLD.started_at
       OR NEW.cancelled_at IS NOT NULL
       OR NEW.failure_code IS NULL
       OR length(trim(NEW.failure_code)) = 0 THEN
      RAISE EXCEPTION
        'Failed evaluations require a completion timestamp and failure code';
    END IF;

  ELSIF OLD.status IN ('PENDING', 'RUNNING')
        AND NEW.status = 'CANCELLED' THEN
    v_required_operation := 'CANCEL_EVALUATION';

    IF NEW.started_at IS DISTINCT FROM OLD.started_at
       OR NEW.completed_at IS NOT NULL
       OR NEW.cancelled_at IS NULL
       OR (
         NEW.started_at IS NOT NULL
         AND NEW.cancelled_at < NEW.started_at
       )
       OR NEW.failure_code IS NOT NULL THEN
      RAISE EXCEPTION
        'Cancelled evaluations require a valid cancellation timestamp';
    END IF;

  ELSE
    RAISE EXCEPTION
      'Invalid AI evaluation lifecycle transition: % to %',
      OLD.status,
      NEW.status;
  END IF;

  IF NOT assessment_private.has_ai_evaluation_operation(
    NEW.attempt_id,
    NEW.id,
    v_required_operation
  ) THEN
    RAISE EXCEPTION
      'AI evaluation lifecycle operation is not authorised';
  END IF;

  RETURN NEW;
END;
$function$;

REVOKE ALL ON FUNCTION
  assessment_private.guard_ai_evaluation_write()
  FROM PUBLIC, anon, authenticated, service_role;

-- ---------------------------------------------------------------------------
-- 57. AI evaluation table access lockdown
-- ---------------------------------------------------------------------------
-- AI evaluations, proposed evaluation items and trainer decisions must use
-- explicitly authorised operations. No broad direct-table policies exist.

ALTER TABLE public.assessment_ai_evaluations
  ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.assessment_ai_evaluation_items
  ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.assessment_ai_approvals
  ENABLE ROW LEVEL SECURITY;

REVOKE ALL PRIVILEGES ON TABLE
  public.assessment_ai_evaluations,
  public.assessment_ai_evaluation_items,
  public.assessment_ai_approvals
FROM PUBLIC, anon, authenticated, service_role;

-- ===========================================================================
-- End of Section 57
-- ===========================================================================

-- ============================================================================
-- 58. Trusted service-role AI evaluation authorisation helpers
-- ============================================================================
-- AI execution is performed by a trusted backend using the service-role JWT.
-- The trainer remains the accountable actor and is independently checked
-- against membership, enrolment and pathway-role records.

CREATE OR REPLACE FUNCTION assessment_private.can_service_role_review_pathway_learner(
  p_actor_id uuid,
  p_pathway_id uuid,
  p_learner_id uuid
)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $function$
  SELECT
    auth.role() = 'service_role'
    AND p_actor_id IS NOT NULL
    AND p_pathway_id IS NOT NULL
    AND p_learner_id IS NOT NULL
    AND public.learning_member_is_active(p_actor_id)
    AND public.learning_member_is_active(p_learner_id)
    AND EXISTS (
      SELECT 1
      FROM public.pathway_enrolments AS enrolment
      WHERE enrolment.pathway_id = p_pathway_id
        AND enrolment.learner_id = p_learner_id
    )
    AND (
      public.learning_has_global_role(
        p_actor_id,
        'ADMIN'::public.app_role
      )
      OR public.learning_has_global_role(
        p_actor_id,
        'TRAINER'::public.app_role
      )
      OR EXISTS (
        SELECT 1
        FROM public.learning_pathways AS pathway
        JOIN public.pathway_departments AS association
          ON association.pathway_id = pathway.id
        JOIN public.member_departments AS learner_membership
          ON learner_membership.department_id = association.department_id
         AND learner_membership.member_id = p_learner_id
        JOIN public.departments AS department
          ON department.id = association.department_id
        WHERE pathway.id = p_pathway_id
          AND pathway.pathway_type IN (
            'DEPARTMENTAL'::public.learning_pathway_type,
            'SPECIALITY'::public.learning_pathway_type
          )
          AND department.is_active = true
          AND public.learning_has_department_role(
            p_actor_id,
            association.department_id,
            'TRAINER'::public.app_role
          )
      )
    );
$function$;

REVOKE ALL ON FUNCTION
  assessment_private.can_service_role_review_pathway_learner(uuid, uuid, uuid)
  FROM PUBLIC, anon, authenticated, service_role;


CREATE OR REPLACE FUNCTION assessment_private.get_ai_evaluation_operation_actor(
  p_attempt_id uuid,
  p_evaluation_id uuid,
  p_operation text
)
RETURNS uuid
LANGUAGE plpgsql
VOLATILE
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_actor_id uuid;
  v_operation_count bigint;
BEGIN
  IF auth.role() IS DISTINCT FROM 'service_role' THEN
    RAISE EXCEPTION
      'AI evaluation operations require the trusted service-role context';
  END IF;

  SELECT
    count(*),
    (array_agg(operation.actor_id))[1]
  INTO
    v_operation_count,
    v_actor_id
  FROM assessment_private.ai_evaluation_operations AS operation
  WHERE operation.transaction_id = txid_current()
    AND operation.attempt_id = p_attempt_id
    AND operation.evaluation_id IS NOT DISTINCT FROM p_evaluation_id
    AND operation.operation = p_operation;

  IF v_operation_count <> 1 OR v_actor_id IS NULL THEN
    RAISE EXCEPTION
      'Exactly one matching AI evaluation operation actor is required';
  END IF;

  RETURN v_actor_id;
END;
$function$;

REVOKE ALL ON FUNCTION
  assessment_private.get_ai_evaluation_operation_actor(uuid, uuid, text)
  FROM PUBLIC, anon, authenticated, service_role;


-- ============================================================================
-- 59. Service-role AI operation authorisation
-- ============================================================================

CREATE OR REPLACE FUNCTION assessment_private.has_ai_evaluation_operation(
  p_attempt_id uuid,
  p_evaluation_id uuid,
  p_operation text
)
RETURNS boolean
LANGUAGE plpgsql
VOLATILE
SECURITY DEFINER
SET search_path = ''
AS $function$
BEGIN
  IF auth.role() IS DISTINCT FROM 'service_role' THEN
    RETURN false;
  END IF;

  RETURN assessment_private.get_ai_evaluation_operation_actor(
    p_attempt_id,
    p_evaluation_id,
    p_operation
  ) IS NOT NULL;
END;
$function$;

REVOKE ALL ON FUNCTION
  assessment_private.has_ai_evaluation_operation(uuid, uuid, text)
  FROM PUBLIC, anon, authenticated, service_role;


-- ============================================================================
-- 60. Service-role AI evaluation lifecycle guard
-- ============================================================================
-- Preserves lifecycle and completeness rules while validating the accountable
-- trainer through the transaction-scoped service-role operation record.

CREATE OR REPLACE FUNCTION assessment_private.guard_ai_evaluation_write()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_attempt_status public.assessment_attempt_status;
  v_assessment_kind public.assessment_kind;
  v_pathway_id uuid;
  v_learner_id uuid;
  v_actor_id uuid;
  v_expected_item_count bigint;
  v_actual_item_count bigint;
  v_required_operation text;
BEGIN
  IF TG_OP = 'DELETE' THEN
    RAISE EXCEPTION
      'AI evaluation runs cannot be deleted';
  END IF;

  IF auth.role() IS DISTINCT FROM 'service_role' THEN
    RAISE EXCEPTION
      'AI evaluation lifecycle operations require the trusted service-role context';
  END IF;

  SELECT
    attempt.status,
    assessment.assessment_type,
    assessment.pathway_id,
    attempt.learner_id
  INTO
    v_attempt_status,
    v_assessment_kind,
    v_pathway_id,
    v_learner_id
  FROM public.assessment_attempts AS attempt
  JOIN public.assessments AS assessment
    ON assessment.id = attempt.assessment_id
  WHERE attempt.id = NEW.attempt_id
    AND attempt.assessment_version_id = NEW.assessment_version_id;

  IF NOT FOUND OR v_attempt_status <> 'AWAITING_REVIEW' THEN
    RAISE EXCEPTION
      'AI evaluation requires an attempt awaiting review';
  END IF;

  IF TG_OP = 'INSERT' THEN
    v_required_operation := 'CREATE_EVALUATION';

    IF NEW.status <> 'PENDING'
       OR NEW.started_at IS NOT NULL
       OR NEW.completed_at IS NOT NULL
       OR NEW.cancelled_at IS NOT NULL
       OR NEW.failure_code IS NOT NULL THEN
      RAISE EXCEPTION
        'New AI evaluations must begin in PENDING state';
    END IF;

    v_actor_id :=
      assessment_private.get_ai_evaluation_operation_actor(
        NEW.attempt_id,
        NULL,
        v_required_operation
      );

    IF NEW.initiated_by IS DISTINCT FROM v_actor_id THEN
      RAISE EXCEPTION
        'AI evaluation initiator must match the authorised operation actor';
    END IF;

    IF v_assessment_kind = 'FORMAL' THEN
      SELECT COUNT(*)
      INTO v_expected_item_count
      FROM public.assessment_questions AS question
      WHERE question.assessment_version_id = NEW.assessment_version_id
        AND question.question_type = 'SHORT_ANSWER'
        AND question.marking_method = 'MANUAL';
    ELSE
      SELECT COUNT(*)
      INTO v_expected_item_count
      FROM public.assessment_practical_task_marking_criteria AS criterion
      JOIN public.assessment_practical_tasks AS task
        ON task.id = criterion.practical_task_id
      WHERE task.assessment_version_id = NEW.assessment_version_id;
    END IF;

    IF v_expected_item_count = 0 THEN
      RAISE EXCEPTION
        'No AI evaluation run is required because this assessment version has no AI-eligible targets';
    END IF;

  ELSE
    IF NEW.id IS DISTINCT FROM OLD.id
       OR NEW.attempt_id IS DISTINCT FROM OLD.attempt_id
       OR NEW.assessment_version_id IS DISTINCT FROM OLD.assessment_version_id
       OR NEW.provider IS DISTINCT FROM OLD.provider
       OR NEW.model IS DISTINCT FROM OLD.model
       OR NEW.prompt_version IS DISTINCT FROM OLD.prompt_version
       OR NEW.initiated_by IS DISTINCT FROM OLD.initiated_by
       OR NEW.metadata IS DISTINCT FROM OLD.metadata
       OR NEW.created_at IS DISTINCT FROM OLD.created_at THEN
      RAISE EXCEPTION
        'AI evaluation identity and creation metadata are immutable';
    END IF;

    IF NEW.status = OLD.status THEN
      RAISE EXCEPTION
        'AI evaluation updates must make a valid lifecycle transition';
    END IF;

    IF OLD.status = 'PENDING' AND NEW.status = 'RUNNING' THEN
      v_required_operation := 'START_EVALUATION';

      IF NEW.started_at IS NULL
         OR NEW.completed_at IS NOT NULL
         OR NEW.cancelled_at IS NOT NULL
         OR NEW.failure_code IS NOT NULL THEN
        RAISE EXCEPTION
          'Starting an evaluation requires a start timestamp only';
      END IF;

    ELSIF OLD.status = 'RUNNING' AND NEW.status = 'COMPLETED' THEN
      v_required_operation := 'COMPLETE_EVALUATION';

      IF NEW.started_at IS DISTINCT FROM OLD.started_at
         OR NEW.completed_at IS NULL
         OR NEW.completed_at < OLD.started_at
         OR NEW.cancelled_at IS NOT NULL
         OR NEW.failure_code IS NOT NULL THEN
        RAISE EXCEPTION
          'Completed evaluations require valid completion timestamps';
      END IF;

      IF v_assessment_kind = 'FORMAL' THEN
        SELECT COUNT(*)
        INTO v_expected_item_count
        FROM public.assessment_questions AS question
        WHERE question.assessment_version_id = NEW.assessment_version_id
          AND question.question_type = 'SHORT_ANSWER'
          AND question.marking_method = 'MANUAL';
      ELSE
        SELECT COUNT(*)
        INTO v_expected_item_count
        FROM public.assessment_practical_task_marking_criteria AS criterion
        JOIN public.assessment_practical_tasks AS task
          ON task.id = criterion.practical_task_id
        WHERE task.assessment_version_id = NEW.assessment_version_id;
      END IF;

      SELECT COUNT(*)
      INTO v_actual_item_count
      FROM public.assessment_ai_evaluation_items AS item
      WHERE item.evaluation_id = NEW.id;

      IF v_expected_item_count = 0
         OR v_actual_item_count <> v_expected_item_count THEN
        RAISE EXCEPTION
          'AI evaluation cannot complete until every required item has been evaluated';
      END IF;

    ELSIF OLD.status = 'RUNNING' AND NEW.status = 'FAILED' THEN
      v_required_operation := 'FAIL_EVALUATION';

      IF NEW.started_at IS DISTINCT FROM OLD.started_at
         OR NEW.completed_at IS NULL
         OR NEW.completed_at < OLD.started_at
         OR NEW.cancelled_at IS NOT NULL
         OR NEW.failure_code IS NULL
         OR length(trim(NEW.failure_code)) = 0 THEN
        RAISE EXCEPTION
          'Failed evaluations require a completion timestamp and failure code';
      END IF;

    ELSIF OLD.status IN ('PENDING', 'RUNNING')
          AND NEW.status = 'CANCELLED' THEN
      v_required_operation := 'CANCEL_EVALUATION';

      IF NEW.started_at IS DISTINCT FROM OLD.started_at
         OR NEW.completed_at IS NOT NULL
         OR NEW.cancelled_at IS NULL
         OR (
           NEW.started_at IS NOT NULL
           AND NEW.cancelled_at < NEW.started_at
         )
         OR NEW.failure_code IS NOT NULL THEN
        RAISE EXCEPTION
          'Cancelled evaluations require a valid cancellation timestamp';
      END IF;

    ELSE
      RAISE EXCEPTION
        'Invalid AI evaluation lifecycle transition: % to %',
        OLD.status,
        NEW.status;
    END IF;

    v_actor_id :=
      assessment_private.get_ai_evaluation_operation_actor(
        NEW.attempt_id,
        NEW.id,
        v_required_operation
      );
  END IF;

  IF NOT assessment_private.can_service_role_review_pathway_learner(
    v_actor_id,
    v_pathway_id,
    v_learner_id
  ) THEN
    RAISE EXCEPTION
      'Operation actor is not authorised to evaluate this learner on this pathway';
  END IF;

  IF NOT assessment_private.has_ai_evaluation_operation(
    NEW.attempt_id,
    CASE WHEN TG_OP = 'INSERT' THEN NULL ELSE NEW.id END,
    v_required_operation
  ) THEN
    RAISE EXCEPTION
      'AI evaluation lifecycle operation is not authorised';
  END IF;

  RETURN NEW;
END;
$function$;

REVOKE ALL ON FUNCTION
  assessment_private.guard_ai_evaluation_write()
  FROM PUBLIC, anon, authenticated, service_role;


-- ============================================================================
-- 60. Service-role AI evaluation item authorisation
-- ============================================================================

CREATE OR REPLACE FUNCTION assessment_private.guard_ai_evaluation_item_write()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_attempt_status public.assessment_attempt_status;
  v_assessment_type public.assessment_kind;
  v_evaluation_status public.assessment_ai_evaluation_status;
  v_question_type public.assessment_question_type;
  v_question_marking_method public.assessment_marking_method;
  v_question_points numeric(8,2);
  v_criterion_points numeric(8,2);
  v_pathway_id uuid;
  v_learner_id uuid;
  v_actor_id uuid;
BEGIN
  IF TG_OP <> 'INSERT' THEN
    RAISE EXCEPTION
      'AI evaluation suggestions cannot be updated or deleted';
  END IF;

  IF auth.role() IS DISTINCT FROM 'service_role' THEN
    RAISE EXCEPTION
      'AI evaluation item insertion requires the trusted service-role context';
  END IF;

  SELECT
    attempt.status,
    definition.assessment_type,
    evaluation.status,
    definition.pathway_id,
    attempt.learner_id
  INTO
    v_attempt_status,
    v_assessment_type,
    v_evaluation_status,
    v_pathway_id,
    v_learner_id
  FROM public.assessment_attempts AS attempt
  JOIN public.assessments AS definition
    ON definition.id = attempt.assessment_id
  JOIN public.assessment_ai_evaluations AS evaluation
    ON evaluation.id = NEW.evaluation_id
   AND evaluation.attempt_id = attempt.id
   AND evaluation.assessment_version_id = attempt.assessment_version_id
  WHERE attempt.id = NEW.attempt_id
    AND attempt.assessment_version_id = NEW.assessment_version_id
  FOR UPDATE OF evaluation;

  IF NOT FOUND THEN
    RAISE EXCEPTION
      'AI evaluation item does not match its attempt and evaluation';
  END IF;

  IF v_attempt_status <> 'AWAITING_REVIEW'
     OR v_evaluation_status <> 'RUNNING' THEN
    RAISE EXCEPTION
      'AI evaluation items require a running evaluation for an attempt awaiting review';
  END IF;

  v_actor_id :=
    assessment_private.get_ai_evaluation_operation_actor(
      NEW.attempt_id,
      NEW.evaluation_id,
      'ADD_EVALUATION_ITEM'
    );

  IF NOT assessment_private.can_service_role_review_pathway_learner(
    v_actor_id,
    v_pathway_id,
    v_learner_id
  ) THEN
    RAISE EXCEPTION
      'Operation actor is not authorised to evaluate this learner on this pathway';
  END IF;

  IF NOT assessment_private.has_ai_evaluation_operation(
    NEW.attempt_id,
    NEW.evaluation_id,
    'ADD_EVALUATION_ITEM'
  ) THEN
    RAISE EXCEPTION
      'AI evaluation item insertion is not authorised';
  END IF;

  IF NEW.question_id IS NOT NULL THEN
    IF v_assessment_type <> 'FORMAL' THEN
      RAISE EXCEPTION
        'Question-based AI evaluation items require a formal assessment';
    END IF;

    SELECT
      question.question_type,
      question.marking_method,
      question.points
    INTO
      v_question_type,
      v_question_marking_method,
      v_question_points
    FROM public.assessment_questions AS question
    WHERE question.id = NEW.question_id
      AND question.assessment_version_id = NEW.assessment_version_id;

    IF NOT FOUND
       OR v_question_type <> 'SHORT_ANSWER'
       OR v_question_marking_method <> 'MANUAL' THEN
      RAISE EXCEPTION
        'AI evaluation is restricted to manually marked short-answer questions';
    END IF;

    IF NEW.maximum_points <> v_question_points
       OR NEW.proposed_points IS NULL THEN
      RAISE EXCEPTION
        'Formal short-answer suggestions require the question maximum and numeric proposed points';
    END IF;

  ELSIF NEW.criterion_id IS NOT NULL THEN
    IF v_assessment_type <> 'PRACTICAL' THEN
      RAISE EXCEPTION
        'Rubric-based AI evaluation items require a practical assessment';
    END IF;

    SELECT criterion.maximum_points
    INTO v_criterion_points
    FROM public.assessment_practical_task_marking_criteria AS criterion
    JOIN public.assessment_practical_tasks AS task
      ON task.id = criterion.practical_task_id
    WHERE criterion.id = NEW.criterion_id
      AND criterion.practical_task_id = NEW.practical_task_id
      AND task.assessment_version_id = NEW.assessment_version_id;

    IF NOT FOUND
       OR NEW.maximum_points <> v_criterion_points THEN
      RAISE EXCEPTION
        'Practical AI evaluation maximum must match the exact rubric criterion';
    END IF;

  ELSE
    RAISE EXCEPTION
      'AI evaluation item must target a formal question or practical rubric criterion';
  END IF;

  RETURN NEW;
END;
$function$;

REVOKE ALL ON FUNCTION
  assessment_private.guard_ai_evaluation_item_write()
  FROM PUBLIC, anon, authenticated, service_role;


-- ============================================================================
-- 61. Trusted backend RPC: create an AI evaluation
-- ============================================================================

CREATE OR REPLACE FUNCTION public.create_assessment_ai_evaluation(
  p_attempt_id uuid,
  p_actor_id uuid,
  p_provider text,
  p_model text,
  p_prompt_version text,
  p_metadata jsonb DEFAULT '{}'::jsonb
)
RETURNS uuid
LANGUAGE plpgsql
VOLATILE
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_pathway_id uuid;
  v_learner_id uuid;
  v_attempt_status public.assessment_attempt_status;
  v_assessment_version_id uuid;
  v_operation_id uuid;
  v_evaluation_id uuid;
BEGIN
  IF auth.role() IS DISTINCT FROM 'service_role' THEN
    RAISE EXCEPTION
      'Creating AI evaluations requires the trusted service-role context';
  END IF;

  IF p_actor_id IS NULL
     OR p_provider IS NULL
     OR length(trim(p_provider)) = 0
     OR p_model IS NULL
     OR length(trim(p_model)) = 0
     OR p_prompt_version IS NULL
     OR length(trim(p_prompt_version)) = 0
     OR p_metadata IS NULL
     OR jsonb_typeof(p_metadata) <> 'object' THEN
    RAISE EXCEPTION
      'A trainer, provider, model, prompt version and object metadata are required';
  END IF;

  SELECT
    attempt.status,
    attempt.assessment_version_id,
    attempt.learner_id,
    assessment.pathway_id
  INTO
    v_attempt_status,
    v_assessment_version_id,
    v_learner_id,
    v_pathway_id
  FROM public.assessment_attempts AS attempt
  JOIN public.assessments AS assessment
    ON assessment.id = attempt.assessment_id
  WHERE attempt.id = p_attempt_id
  FOR UPDATE OF attempt;

  IF NOT FOUND OR v_attempt_status <> 'AWAITING_REVIEW' THEN
    RAISE EXCEPTION
      'AI evaluation requires an existing attempt awaiting review';
  END IF;

  IF NOT assessment_private.can_service_role_review_pathway_learner(
    p_actor_id,
    v_pathway_id,
    v_learner_id
  ) THEN
    RAISE EXCEPTION
      'The supplied trainer is not authorised to evaluate this learner on this pathway';
  END IF;

  INSERT INTO assessment_private.ai_evaluation_operations (
    attempt_id,
    evaluation_id,
    actor_id,
    operation
  )
  VALUES (
    p_attempt_id,
    NULL,
    p_actor_id,
    'CREATE_EVALUATION'
  )
  RETURNING id INTO v_operation_id;

  INSERT INTO public.assessment_ai_evaluations (
    attempt_id,
    assessment_version_id,
    provider,
    model,
    prompt_version,
    status,
    initiated_by,
    metadata
  )
  VALUES (
    p_attempt_id,
    v_assessment_version_id,
    p_provider,
    p_model,
    p_prompt_version,
    'PENDING',
    p_actor_id,
    p_metadata
  )
  RETURNING id INTO v_evaluation_id;

  DELETE FROM assessment_private.ai_evaluation_operations
  WHERE id = v_operation_id;

  RETURN v_evaluation_id;
END;
$function$;

REVOKE ALL ON FUNCTION
  public.create_assessment_ai_evaluation(
    uuid, uuid, text, text, text, jsonb
  )
  FROM PUBLIC, anon, authenticated, service_role;

GRANT EXECUTE ON FUNCTION
  public.create_assessment_ai_evaluation(
    uuid, uuid, text, text, text, jsonb
  )
  TO service_role;


-- ============================================================================
-- 62. Trusted backend RPC: start an AI evaluation
-- ============================================================================

CREATE OR REPLACE FUNCTION public.start_assessment_ai_evaluation(
  p_evaluation_id uuid,
  p_actor_id uuid
)
RETURNS void
LANGUAGE plpgsql
VOLATILE
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_attempt_id uuid;
  v_locked_attempt_id uuid;
  v_attempt_status public.assessment_attempt_status;
  v_evaluation_status public.assessment_ai_evaluation_status;
  v_learner_id uuid;
  v_pathway_id uuid;
  v_operation_id uuid;
BEGIN
  IF auth.role() IS DISTINCT FROM 'service_role' THEN
    RAISE EXCEPTION
      'Starting AI evaluations requires the trusted service-role context';
  END IF;

  IF p_actor_id IS NULL OR p_evaluation_id IS NULL THEN
    RAISE EXCEPTION
      'An evaluation and verified trainer are required';
  END IF;

  SELECT evaluation.attempt_id
  INTO v_attempt_id
  FROM public.assessment_ai_evaluations AS evaluation
  WHERE evaluation.id = p_evaluation_id;

  IF NOT FOUND THEN
    RAISE EXCEPTION
      'AI evaluation does not exist';
  END IF;

  SELECT
    attempt.status,
    attempt.learner_id,
    assessment.pathway_id
  INTO
    v_attempt_status,
    v_learner_id,
    v_pathway_id
  FROM public.assessment_attempts AS attempt
  JOIN public.assessments AS assessment
    ON assessment.id = attempt.assessment_id
  WHERE attempt.id = v_attempt_id
  FOR UPDATE OF attempt;

  IF NOT FOUND OR v_attempt_status <> 'AWAITING_REVIEW' THEN
    RAISE EXCEPTION
      'AI evaluation requires an attempt awaiting review';
  END IF;

  SELECT
    evaluation.attempt_id,
    evaluation.status
  INTO
    v_locked_attempt_id,
    v_evaluation_status
  FROM public.assessment_ai_evaluations AS evaluation
  WHERE evaluation.id = p_evaluation_id
  FOR UPDATE;

  IF NOT FOUND
     OR v_locked_attempt_id IS DISTINCT FROM v_attempt_id
     OR v_evaluation_status <> 'PENDING' THEN
    RAISE EXCEPTION
      'Only a pending AI evaluation can be started';
  END IF;

  IF NOT assessment_private.can_service_role_review_pathway_learner(
    p_actor_id,
    v_pathway_id,
    v_learner_id
  ) THEN
    RAISE EXCEPTION
      'The supplied trainer is not authorised to evaluate this learner on this pathway';
  END IF;

  INSERT INTO assessment_private.ai_evaluation_operations (
    attempt_id,
    evaluation_id,
    actor_id,
    operation
  )
  VALUES (
    v_attempt_id,
    p_evaluation_id,
    p_actor_id,
    'START_EVALUATION'
  )
  RETURNING id INTO v_operation_id;

  UPDATE public.assessment_ai_evaluations
  SET
    status = 'RUNNING',
    started_at = now()
  WHERE id = p_evaluation_id;

  DELETE FROM assessment_private.ai_evaluation_operations
  WHERE id = v_operation_id;
END;
$function$;

REVOKE ALL ON FUNCTION
  public.start_assessment_ai_evaluation(uuid, uuid)
  FROM PUBLIC, anon, authenticated, service_role;

GRANT EXECUTE ON FUNCTION
  public.start_assessment_ai_evaluation(uuid, uuid)
  TO service_role;


-- ============================================================================
-- 63. Trusted backend RPC: add an AI evaluation item
-- ============================================================================

CREATE OR REPLACE FUNCTION public.add_assessment_ai_evaluation_item(
  p_evaluation_id uuid,
  p_actor_id uuid,
  p_question_id uuid,
  p_practical_task_id uuid,
  p_criterion_id uuid,
  p_proposed_points numeric,
  p_maximum_points numeric,
  p_proposed_qualitative_outcome text,
  p_feedback text DEFAULT '',
  p_rationale text DEFAULT '',
  p_metadata jsonb DEFAULT '{}'::jsonb
)
RETURNS uuid
LANGUAGE plpgsql
VOLATILE
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_attempt_id uuid;
  v_assessment_version_id uuid;
  v_locked_attempt_id uuid;
  v_attempt_status public.assessment_attempt_status;
  v_evaluation_status public.assessment_ai_evaluation_status;
  v_learner_id uuid;
  v_pathway_id uuid;
  v_operation_id uuid;
  v_item_id uuid;
BEGIN
  IF auth.role() IS DISTINCT FROM 'service_role' THEN
    RAISE EXCEPTION
      'Adding AI evaluation items requires the trusted service-role context';
  END IF;

  IF p_actor_id IS NULL
     OR p_evaluation_id IS NULL
     OR p_metadata IS NULL
     OR jsonb_typeof(p_metadata) <> 'object' THEN
    RAISE EXCEPTION
      'An evaluation, verified trainer and object metadata are required';
  END IF;

  SELECT
    evaluation.attempt_id,
    evaluation.assessment_version_id
  INTO
    v_attempt_id,
    v_assessment_version_id
  FROM public.assessment_ai_evaluations AS evaluation
  WHERE evaluation.id = p_evaluation_id;

  IF NOT FOUND THEN
    RAISE EXCEPTION
      'AI evaluation does not exist';
  END IF;

  SELECT
    attempt.status,
    attempt.learner_id,
    assessment.pathway_id
  INTO
    v_attempt_status,
    v_learner_id,
    v_pathway_id
  FROM public.assessment_attempts AS attempt
  JOIN public.assessments AS assessment
    ON assessment.id = attempt.assessment_id
  WHERE attempt.id = v_attempt_id
  FOR UPDATE OF attempt;

  IF NOT FOUND OR v_attempt_status <> 'AWAITING_REVIEW' THEN
    RAISE EXCEPTION
      'AI evaluation items require an attempt awaiting review';
  END IF;

  SELECT
    evaluation.attempt_id,
    evaluation.status
  INTO
    v_locked_attempt_id,
    v_evaluation_status
  FROM public.assessment_ai_evaluations AS evaluation
  WHERE evaluation.id = p_evaluation_id
    AND evaluation.assessment_version_id = v_assessment_version_id
  FOR UPDATE;

  IF NOT FOUND
     OR v_locked_attempt_id IS DISTINCT FROM v_attempt_id
     OR v_evaluation_status <> 'RUNNING' THEN
    RAISE EXCEPTION
      'AI evaluation items can only be added to a running evaluation';
  END IF;

  IF NOT assessment_private.can_service_role_review_pathway_learner(
    p_actor_id,
    v_pathway_id,
    v_learner_id
  ) THEN
    RAISE EXCEPTION
      'The supplied trainer is not authorised to evaluate this learner on this pathway';
  END IF;

  INSERT INTO assessment_private.ai_evaluation_operations (
    attempt_id,
    evaluation_id,
    actor_id,
    operation
  )
  VALUES (
    v_attempt_id,
    p_evaluation_id,
    p_actor_id,
    'ADD_EVALUATION_ITEM'
  )
  RETURNING id INTO v_operation_id;

  INSERT INTO public.assessment_ai_evaluation_items (
    evaluation_id,
    attempt_id,
    assessment_version_id,
    question_id,
    practical_task_id,
    criterion_id,
    proposed_points,
    maximum_points,
    proposed_qualitative_outcome,
    feedback,
    rationale,
    metadata
  )
  VALUES (
    p_evaluation_id,
    v_attempt_id,
    v_assessment_version_id,
    p_question_id,
    p_practical_task_id,
    p_criterion_id,
    p_proposed_points,
    p_maximum_points,
    p_proposed_qualitative_outcome,
    p_feedback,
    p_rationale,
    p_metadata
  )
  RETURNING id INTO v_item_id;

  DELETE FROM assessment_private.ai_evaluation_operations
  WHERE id = v_operation_id;

  RETURN v_item_id;
END;
$function$;

REVOKE ALL ON FUNCTION
  public.add_assessment_ai_evaluation_item(
    uuid, uuid, uuid, uuid, uuid, numeric, numeric,
    text, text, text, jsonb
  )
  FROM PUBLIC, anon, authenticated, service_role;

GRANT EXECUTE ON FUNCTION
  public.add_assessment_ai_evaluation_item(
    uuid, uuid, uuid, uuid, uuid, numeric, numeric,
    text, text, text, jsonb
  )
  TO service_role;


-- ============================================================================
-- 64. Trusted backend RPC: complete an AI evaluation
-- ============================================================================

CREATE OR REPLACE FUNCTION public.complete_assessment_ai_evaluation(
  p_evaluation_id uuid,
  p_actor_id uuid
)
RETURNS void
LANGUAGE plpgsql
VOLATILE
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_attempt_id uuid;
  v_assessment_version_id uuid;
  v_locked_attempt_id uuid;
  v_attempt_status public.assessment_attempt_status;
  v_evaluation_status public.assessment_ai_evaluation_status;
  v_assessment_type public.assessment_kind;
  v_learner_id uuid;
  v_pathway_id uuid;
  v_expected_items bigint;
  v_actual_items bigint;
  v_operation_id uuid;
BEGIN
  IF auth.role() IS DISTINCT FROM 'service_role' THEN
    RAISE EXCEPTION
      'Completing AI evaluations requires the trusted service-role context';
  END IF;

  IF p_actor_id IS NULL OR p_evaluation_id IS NULL THEN
    RAISE EXCEPTION
      'An evaluation and verified trainer are required';
  END IF;

  SELECT
    evaluation.attempt_id,
    evaluation.assessment_version_id
  INTO
    v_attempt_id,
    v_assessment_version_id
  FROM public.assessment_ai_evaluations AS evaluation
  WHERE evaluation.id = p_evaluation_id;

  IF NOT FOUND THEN
    RAISE EXCEPTION
      'AI evaluation does not exist';
  END IF;

  SELECT
    attempt.status,
    attempt.learner_id,
    assessment.pathway_id,
    assessment.assessment_type
  INTO
    v_attempt_status,
    v_learner_id,
    v_pathway_id,
    v_assessment_type
  FROM public.assessment_attempts AS attempt
  JOIN public.assessments AS assessment
    ON assessment.id = attempt.assessment_id
  WHERE attempt.id = v_attempt_id
  FOR UPDATE OF attempt;

  IF NOT FOUND OR v_attempt_status <> 'AWAITING_REVIEW' THEN
    RAISE EXCEPTION
      'AI evaluation completion requires an attempt awaiting review';
  END IF;

  SELECT
    evaluation.attempt_id,
    evaluation.status
  INTO
    v_locked_attempt_id,
    v_evaluation_status
  FROM public.assessment_ai_evaluations AS evaluation
  WHERE evaluation.id = p_evaluation_id
    AND evaluation.assessment_version_id = v_assessment_version_id
  FOR UPDATE;

  IF NOT FOUND
     OR v_locked_attempt_id IS DISTINCT FROM v_attempt_id
     OR v_evaluation_status <> 'RUNNING' THEN
    RAISE EXCEPTION
      'Only a running AI evaluation can be completed';
  END IF;

  IF NOT assessment_private.can_service_role_review_pathway_learner(
    p_actor_id,
    v_pathway_id,
    v_learner_id
  ) THEN
    RAISE EXCEPTION
      'The supplied trainer is not authorised to evaluate this learner on this pathway';
  END IF;

  IF v_assessment_type = 'FORMAL' THEN
    SELECT count(*)
    INTO v_expected_items
    FROM public.assessment_questions AS question
    WHERE question.assessment_version_id = v_assessment_version_id
      AND question.question_type = 'SHORT_ANSWER'
      AND question.marking_method = 'MANUAL';

  ELSIF v_assessment_type = 'PRACTICAL' THEN
    SELECT count(*)
    INTO v_expected_items
    FROM public.assessment_practical_tasks AS task
    JOIN public.assessment_practical_task_marking_criteria AS criterion
      ON criterion.practical_task_id = task.id
    WHERE task.assessment_version_id = v_assessment_version_id;

  ELSE
    RAISE EXCEPTION
      'Unsupported assessment type for AI evaluation';
  END IF;

  SELECT count(*)
  INTO v_actual_items
  FROM public.assessment_ai_evaluation_items AS item
  WHERE item.evaluation_id = p_evaluation_id
    AND item.attempt_id = v_attempt_id
    AND item.assessment_version_id = v_assessment_version_id;

  IF v_expected_items = 0 OR v_actual_items <> v_expected_items THEN
    RAISE EXCEPTION
      'AI evaluation is incomplete: expected % items, found %',
      v_expected_items,
      v_actual_items;
  END IF;

  INSERT INTO assessment_private.ai_evaluation_operations (
    attempt_id,
    evaluation_id,
    actor_id,
    operation
  )
  VALUES (
    v_attempt_id,
    p_evaluation_id,
    p_actor_id,
    'COMPLETE_EVALUATION'
  )
  RETURNING id INTO v_operation_id;

  UPDATE public.assessment_ai_evaluations
  SET
    status = 'COMPLETED',
    completed_at = now(),
    failure_code = NULL
  WHERE id = p_evaluation_id;

  DELETE FROM assessment_private.ai_evaluation_operations
  WHERE id = v_operation_id;
END;
$function$;

REVOKE ALL ON FUNCTION
  public.complete_assessment_ai_evaluation(uuid, uuid)
  FROM PUBLIC, anon, authenticated, service_role;

GRANT EXECUTE ON FUNCTION
  public.complete_assessment_ai_evaluation(uuid, uuid)
  TO service_role;


-- ============================================================================
-- 65. Trusted backend RPC: fail an AI evaluation
-- ============================================================================

CREATE OR REPLACE FUNCTION public.fail_assessment_ai_evaluation(
  p_evaluation_id uuid,
  p_actor_id uuid,
  p_failure_code text
)
RETURNS void
LANGUAGE plpgsql
VOLATILE
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_attempt_id uuid;
  v_locked_attempt_id uuid;
  v_attempt_status public.assessment_attempt_status;
  v_evaluation_status public.assessment_ai_evaluation_status;
  v_learner_id uuid;
  v_pathway_id uuid;
  v_operation_id uuid;
BEGIN
  IF auth.role() IS DISTINCT FROM 'service_role' THEN
    RAISE EXCEPTION
      'Failing AI evaluations requires the trusted service-role context';
  END IF;

  IF p_actor_id IS NULL
     OR p_evaluation_id IS NULL
     OR p_failure_code IS NULL
     OR length(trim(p_failure_code)) = 0 THEN
    RAISE EXCEPTION
      'An evaluation, verified trainer and nonblank failure code are required';
  END IF;

  SELECT evaluation.attempt_id
  INTO v_attempt_id
  FROM public.assessment_ai_evaluations AS evaluation
  WHERE evaluation.id = p_evaluation_id;

  IF NOT FOUND THEN
    RAISE EXCEPTION
      'AI evaluation does not exist';
  END IF;

  SELECT
    attempt.status,
    attempt.learner_id,
    assessment.pathway_id
  INTO
    v_attempt_status,
    v_learner_id,
    v_pathway_id
  FROM public.assessment_attempts AS attempt
  JOIN public.assessments AS assessment
    ON assessment.id = attempt.assessment_id
  WHERE attempt.id = v_attempt_id
  FOR UPDATE OF attempt;

  IF NOT FOUND OR v_attempt_status <> 'AWAITING_REVIEW' THEN
    RAISE EXCEPTION
      'AI evaluation failure requires an attempt awaiting review';
  END IF;

  SELECT
    evaluation.attempt_id,
    evaluation.status
  INTO
    v_locked_attempt_id,
    v_evaluation_status
  FROM public.assessment_ai_evaluations AS evaluation
  WHERE evaluation.id = p_evaluation_id
  FOR UPDATE;

  IF NOT FOUND
     OR v_locked_attempt_id IS DISTINCT FROM v_attempt_id
     OR v_evaluation_status <> 'RUNNING' THEN
    RAISE EXCEPTION
      'Only a running AI evaluation can be marked failed';
  END IF;

  IF NOT assessment_private.can_service_role_review_pathway_learner(
    p_actor_id,
    v_pathway_id,
    v_learner_id
  ) THEN
    RAISE EXCEPTION
      'The supplied trainer is not authorised to evaluate this learner on this pathway';
  END IF;

  INSERT INTO assessment_private.ai_evaluation_operations (
    attempt_id,
    evaluation_id,
    actor_id,
    operation
  )
  VALUES (
    v_attempt_id,
    p_evaluation_id,
    p_actor_id,
    'FAIL_EVALUATION'
  )
  RETURNING id INTO v_operation_id;

  UPDATE public.assessment_ai_evaluations
  SET
    status = 'FAILED',
    completed_at = now(),
    failure_code = trim(p_failure_code)
  WHERE id = p_evaluation_id;

  DELETE FROM assessment_private.ai_evaluation_operations
  WHERE id = v_operation_id;
END;
$function$;

REVOKE ALL ON FUNCTION
  public.fail_assessment_ai_evaluation(uuid, uuid, text)
  FROM PUBLIC, anon, authenticated, service_role;

GRANT EXECUTE ON FUNCTION
  public.fail_assessment_ai_evaluation(uuid, uuid, text)
  TO service_role;


-- ============================================================================
-- 66. Trusted backend RPC: cancel an AI evaluation
-- ============================================================================

CREATE OR REPLACE FUNCTION public.cancel_assessment_ai_evaluation(
  p_evaluation_id uuid,
  p_actor_id uuid,
  p_reason text DEFAULT NULL
)
RETURNS void
LANGUAGE plpgsql
VOLATILE
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_attempt_id uuid;
  v_locked_attempt_id uuid;
  v_attempt_status public.assessment_attempt_status;
  v_evaluation_status public.assessment_ai_evaluation_status;
  v_learner_id uuid;
  v_pathway_id uuid;
  v_operation_id uuid;
BEGIN
  IF auth.role() IS DISTINCT FROM 'service_role' THEN
    RAISE EXCEPTION
      'Cancelling AI evaluations requires the trusted service-role context';
  END IF;

  IF p_actor_id IS NULL OR p_evaluation_id IS NULL THEN
    RAISE EXCEPTION
      'An evaluation and verified trainer are required';
  END IF;

  IF p_reason IS NOT NULL AND length(trim(p_reason)) = 0 THEN
    RAISE EXCEPTION
      'A cancellation reason must not be blank';
  END IF;

  SELECT evaluation.attempt_id
  INTO v_attempt_id
  FROM public.assessment_ai_evaluations AS evaluation
  WHERE evaluation.id = p_evaluation_id;

  IF NOT FOUND THEN
    RAISE EXCEPTION
      'AI evaluation does not exist';
  END IF;

  SELECT
    attempt.status,
    attempt.learner_id,
    assessment.pathway_id
  INTO
    v_attempt_status,
    v_learner_id,
    v_pathway_id
  FROM public.assessment_attempts AS attempt
  JOIN public.assessments AS assessment
    ON assessment.id = attempt.assessment_id
  WHERE attempt.id = v_attempt_id
  FOR UPDATE OF attempt;

  IF NOT FOUND OR v_attempt_status <> 'AWAITING_REVIEW' THEN
    RAISE EXCEPTION
      'AI evaluation cancellation requires an attempt awaiting review';
  END IF;

  SELECT
    evaluation.attempt_id,
    evaluation.status
  INTO
    v_locked_attempt_id,
    v_evaluation_status
  FROM public.assessment_ai_evaluations AS evaluation
  WHERE evaluation.id = p_evaluation_id
  FOR UPDATE;

  IF NOT FOUND
     OR v_locked_attempt_id IS DISTINCT FROM v_attempt_id
     OR v_evaluation_status NOT IN ('PENDING', 'RUNNING') THEN
    RAISE EXCEPTION
      'Only pending or running AI evaluations can be cancelled';
  END IF;

  IF NOT assessment_private.can_service_role_review_pathway_learner(
    p_actor_id,
    v_pathway_id,
    v_learner_id
  ) THEN
    RAISE EXCEPTION
      'The supplied trainer is not authorised to evaluate this learner on this pathway';
  END IF;

  INSERT INTO assessment_private.ai_evaluation_operations (
    attempt_id,
    evaluation_id,
    actor_id,
    operation,
    operation_reason
  )
  VALUES (
    v_attempt_id,
    p_evaluation_id,
    p_actor_id,
    'CANCEL_EVALUATION',
    NULLIF(trim(p_reason), '')
  )
  RETURNING id INTO v_operation_id;

  UPDATE public.assessment_ai_evaluations
  SET
    status = 'CANCELLED',
    cancelled_at = now()
  WHERE id = p_evaluation_id;

  DELETE FROM assessment_private.ai_evaluation_operations
  WHERE id = v_operation_id;
END;
$function$;

REVOKE ALL ON FUNCTION
  public.cancel_assessment_ai_evaluation(uuid, uuid, text)
  FROM PUBLIC, anon, authenticated, service_role;

GRANT EXECUTE ON FUNCTION
  public.cancel_assessment_ai_evaluation(uuid, uuid, text)
  TO service_role;


-- ============================================================================
-- 67. Durable AI evaluation cancellation reason
-- ============================================================================
-- Retains an optional cancellation reason after the transaction-scoped
-- operation record has been removed.

ALTER TABLE public.assessment_ai_evaluations
  ADD COLUMN cancellation_reason text;

ALTER TABLE public.assessment_ai_evaluations
  ADD CONSTRAINT assessment_ai_evaluations_cancellation_reason_valid
  CHECK (
    (
      cancellation_reason IS NULL
      OR length(trim(cancellation_reason)) > 0
    )
    AND
    (
      status = 'CANCELLED'
      OR cancellation_reason IS NULL
    )
  );


-- ============================================================================
-- 68. Protect cancellation reason integrity
-- ============================================================================

CREATE OR REPLACE FUNCTION assessment_private.guard_ai_cancellation_reason()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
BEGIN
  IF TG_OP = 'INSERT' THEN
    IF NEW.cancellation_reason IS NOT NULL
       OR NEW.cancelled_at IS NOT NULL THEN
      RAISE EXCEPTION
        'Cancellation metadata can only be recorded during cancellation';
    END IF;

    RETURN NEW;
  END IF;

  IF OLD.status = 'CANCELLED' THEN
    IF NEW.cancelled_at IS DISTINCT FROM OLD.cancelled_at
       OR NEW.cancellation_reason IS DISTINCT FROM OLD.cancellation_reason THEN
      RAISE EXCEPTION
        'Cancellation metadata is immutable once an evaluation is cancelled';
    END IF;
  ELSIF NEW.status = 'CANCELLED' THEN
    IF OLD.status NOT IN ('PENDING', 'RUNNING')
       OR NEW.cancelled_at IS NULL THEN
      RAISE EXCEPTION
        'Cancellation metadata requires a valid cancellation transition';
    END IF;

    IF NEW.cancellation_reason IS NOT NULL
       AND length(trim(NEW.cancellation_reason)) = 0 THEN
      RAISE EXCEPTION
        'A cancellation reason must not be blank';
    END IF;
  ELSE
    IF NEW.cancelled_at IS DISTINCT FROM OLD.cancelled_at
       OR NEW.cancellation_reason IS DISTINCT FROM OLD.cancellation_reason THEN
      RAISE EXCEPTION
        'Cancellation metadata can only change during cancellation';
    END IF;
  END IF;

  RETURN NEW;
END;
$function$;

REVOKE ALL ON FUNCTION
  assessment_private.guard_ai_cancellation_reason()
  FROM PUBLIC, anon, authenticated, service_role;

CREATE TRIGGER assessment_ai_evaluations_cancellation_reason_guard
BEFORE INSERT OR UPDATE ON public.assessment_ai_evaluations
FOR EACH ROW
EXECUTE FUNCTION assessment_private.guard_ai_cancellation_reason();


-- ============================================================================
-- 69. Persist cancellation reason through the trusted backend RPC
-- ============================================================================

CREATE OR REPLACE FUNCTION public.cancel_assessment_ai_evaluation(
  p_evaluation_id uuid,
  p_actor_id uuid,
  p_reason text DEFAULT NULL
)
RETURNS void
LANGUAGE plpgsql
VOLATILE
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_attempt_id uuid;
  v_locked_attempt_id uuid;
  v_attempt_status public.assessment_attempt_status;
  v_evaluation_status public.assessment_ai_evaluation_status;
  v_learner_id uuid;
  v_pathway_id uuid;
  v_operation_id uuid;
BEGIN
  IF auth.role() IS DISTINCT FROM 'service_role' THEN
    RAISE EXCEPTION
      'Cancelling AI evaluations requires the trusted service-role context';
  END IF;

  IF p_actor_id IS NULL OR p_evaluation_id IS NULL THEN
    RAISE EXCEPTION
      'An evaluation and verified trainer are required';
  END IF;

  IF p_reason IS NOT NULL AND length(trim(p_reason)) = 0 THEN
    RAISE EXCEPTION
      'A cancellation reason must not be blank';
  END IF;

  SELECT evaluation.attempt_id
  INTO v_attempt_id
  FROM public.assessment_ai_evaluations AS evaluation
  WHERE evaluation.id = p_evaluation_id;

  IF NOT FOUND THEN
    RAISE EXCEPTION
      'AI evaluation does not exist';
  END IF;

  SELECT
    attempt.status,
    attempt.learner_id,
    assessment.pathway_id
  INTO
    v_attempt_status,
    v_learner_id,
    v_pathway_id
  FROM public.assessment_attempts AS attempt
  JOIN public.assessments AS assessment
    ON assessment.id = attempt.assessment_id
  WHERE attempt.id = v_attempt_id
  FOR UPDATE OF attempt;

  IF NOT FOUND OR v_attempt_status <> 'AWAITING_REVIEW' THEN
    RAISE EXCEPTION
      'AI evaluation cancellation requires an attempt awaiting review';
  END IF;

  SELECT
    evaluation.attempt_id,
    evaluation.status
  INTO
    v_locked_attempt_id,
    v_evaluation_status
  FROM public.assessment_ai_evaluations AS evaluation
  WHERE evaluation.id = p_evaluation_id
  FOR UPDATE;

  IF NOT FOUND
     OR v_locked_attempt_id IS DISTINCT FROM v_attempt_id
     OR v_evaluation_status NOT IN ('PENDING', 'RUNNING') THEN
    RAISE EXCEPTION
      'Only pending or running AI evaluations can be cancelled';
  END IF;

  IF NOT assessment_private.can_service_role_review_pathway_learner(
    p_actor_id,
    v_pathway_id,
    v_learner_id
  ) THEN
    RAISE EXCEPTION
      'The supplied trainer is not authorised to evaluate this learner on this pathway';
  END IF;

  INSERT INTO assessment_private.ai_evaluation_operations (
    attempt_id,
    evaluation_id,
    actor_id,
    operation,
    operation_reason
  )
  VALUES (
    v_attempt_id,
    p_evaluation_id,
    p_actor_id,
    'CANCEL_EVALUATION',
    NULLIF(trim(p_reason), '')
  )
  RETURNING id INTO v_operation_id;

  UPDATE public.assessment_ai_evaluations
  SET
    status = 'CANCELLED',
    cancelled_at = now(),
    cancellation_reason = NULLIF(trim(p_reason), '')
  WHERE id = p_evaluation_id;

  DELETE FROM assessment_private.ai_evaluation_operations
  WHERE id = v_operation_id;
END;
$function$;

REVOKE ALL ON FUNCTION
  public.cancel_assessment_ai_evaluation(uuid, uuid, text)
  FROM PUBLIC, anon, authenticated, service_role;

GRANT EXECUTE ON FUNCTION
  public.cancel_assessment_ai_evaluation(uuid, uuid, text)
  TO service_role;
