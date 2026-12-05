-- ============================================================================
-- GeekHub Skills Lab: Stage 6 — Assessment Foundations
-- ============================================================================
-- Creates assessment definitions, immutable published versions, question
-- content, protected answer keys, practical tasks and marking criteria.
--
-- Does NOT:
--   - Create learner attempts, responses or results.
--   - Create trainer assignments.
--   - Modify Stage 4 competency tables or functions.
--   - Apply this migration to a database.
-- ============================================================================

-- ---------------------------------------------------------------------------
-- 1. Assessment domain types
-- ---------------------------------------------------------------------------

CREATE TYPE public.assessment_kind AS ENUM (
  'FORMAL',
  'PRACTICAL'
);

CREATE TYPE public.assessment_status AS ENUM (
  'DRAFT',
  'ACTIVE',
  'ARCHIVED'
);

CREATE TYPE public.assessment_version_status AS ENUM (
  'DRAFT',
  'PUBLISHED',
  'RETIRED'
);

CREATE TYPE public.assessment_question_type AS ENUM (
  'SINGLE_CHOICE',
  'MULTIPLE_CHOICE',
  'TRUE_FALSE',
  'SHORT_ANSWER'
);

CREATE TYPE public.assessment_marking_method AS ENUM (
  'AUTOMATIC',
  'MANUAL'
);

-- ---------------------------------------------------------------------------
-- 2. Assessment definitions
-- ---------------------------------------------------------------------------

CREATE TABLE public.assessments (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  pathway_id uuid NOT NULL
    REFERENCES public.learning_pathways(id) ON DELETE RESTRICT,
  slug text NOT NULL UNIQUE,
  title text NOT NULL,
  description text,
  assessment_type public.assessment_kind NOT NULL,
  status public.assessment_status NOT NULL DEFAULT 'DRAFT',
  maximum_attempts smallint NOT NULL DEFAULT 5,
  official_attempt_limit smallint NOT NULL DEFAULT 2,
  current_published_version_id uuid,
  created_by uuid REFERENCES public.profiles(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),

  CONSTRAINT assessments_slug_not_blank
    CHECK (length(trim(slug)) > 0),

  CONSTRAINT assessments_slug_format
    CHECK (slug ~ '^[a-z0-9]+([a-z0-9-]*[a-z0-9])?$'),

  CONSTRAINT assessments_title_not_blank
    CHECK (length(trim(title)) > 0),

  CONSTRAINT assessments_maximum_attempts_range
    CHECK (maximum_attempts BETWEEN 1 AND 5),

  CONSTRAINT assessments_official_attempt_limit_range
    CHECK (
      official_attempt_limit >= 1
      AND official_attempt_limit <= maximum_attempts
    ),

  CONSTRAINT assessments_id_pathway_unique
    UNIQUE (id, pathway_id)
);

CREATE INDEX assessments_pathway_status_idx
  ON public.assessments(pathway_id, status);

CREATE INDEX assessments_type_status_idx
  ON public.assessments(assessment_type, status);

-- ---------------------------------------------------------------------------
-- 3. Assessment versions
-- ---------------------------------------------------------------------------

CREATE TABLE public.assessment_versions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  assessment_id uuid NOT NULL
    REFERENCES public.assessments(id) ON DELETE RESTRICT,
  version_number integer NOT NULL,
  status public.assessment_version_status NOT NULL DEFAULT 'DRAFT',
  instructions text,
  duration_minutes integer,
  pass_percentage numeric(5,2),
  maximum_score numeric(8,2) NOT NULL,
  marking_configuration jsonb NOT NULL DEFAULT '{}'::jsonb,
  published_at timestamptz,
  published_by uuid REFERENCES public.profiles(id) ON DELETE RESTRICT,
  created_by uuid REFERENCES public.profiles(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),

  CONSTRAINT assessment_versions_number_positive
    CHECK (version_number > 0),

  CONSTRAINT assessment_versions_duration_positive
    CHECK (duration_minutes IS NULL OR duration_minutes > 0),

  CONSTRAINT assessment_versions_pass_percentage_range
    CHECK (
      pass_percentage IS NULL
      OR (pass_percentage >= 0 AND pass_percentage <= 100)
    ),

  CONSTRAINT assessment_versions_maximum_score_positive
    CHECK (maximum_score > 0),

  CONSTRAINT assessment_versions_marking_configuration_object
    CHECK (jsonb_typeof(marking_configuration) = 'object'),

  CONSTRAINT assessment_versions_publication_metadata
    CHECK (
      (
        status = 'DRAFT'
        AND published_at IS NULL
        AND published_by IS NULL
      )
      OR
      (
        status IN ('PUBLISHED', 'RETIRED')
        AND published_at IS NOT NULL
        AND published_by IS NOT NULL
      )
    ),

  CONSTRAINT assessment_versions_assessment_number_unique
    UNIQUE (assessment_id, version_number),

  CONSTRAINT assessment_versions_id_assessment_unique
    UNIQUE (id, assessment_id)
);

ALTER TABLE public.assessments
  ADD CONSTRAINT assessments_current_published_version_fk
  FOREIGN KEY (current_published_version_id, id)
  REFERENCES public.assessment_versions(id, assessment_id)
  ON DELETE RESTRICT;

CREATE INDEX assessment_versions_assessment_status_idx
  ON public.assessment_versions(assessment_id, status);

-- ---------------------------------------------------------------------------
-- 4. Assessment questions
-- ---------------------------------------------------------------------------

CREATE TABLE public.assessment_questions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  assessment_version_id uuid NOT NULL
    REFERENCES public.assessment_versions(id) ON DELETE RESTRICT,
  position integer NOT NULL,
  question_type public.assessment_question_type NOT NULL,
  marking_method public.assessment_marking_method NOT NULL,
  prompt text NOT NULL,
  points numeric(8,2) NOT NULL DEFAULT 1,
  is_required boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),

  CONSTRAINT assessment_questions_position_positive
    CHECK (position > 0),

  CONSTRAINT assessment_questions_points_nonnegative
    CHECK (points >= 0),

  CONSTRAINT assessment_questions_prompt_not_blank
    CHECK (length(trim(prompt)) > 0),

  CONSTRAINT assessment_questions_marking_compatible
    CHECK (
      (question_type = 'SHORT_ANSWER' AND marking_method = 'MANUAL')
      OR
      (
        question_type IN (
          'SINGLE_CHOICE',
          'MULTIPLE_CHOICE',
          'TRUE_FALSE'
        )
        AND marking_method = 'AUTOMATIC'
      )
    ),

  CONSTRAINT assessment_questions_version_position_unique
    UNIQUE (assessment_version_id, position),

  CONSTRAINT assessment_questions_id_version_unique
    UNIQUE (id, assessment_version_id)
);

CREATE INDEX assessment_questions_version_idx
  ON public.assessment_questions(assessment_version_id);

-- ---------------------------------------------------------------------------
-- 5. Question options
-- ---------------------------------------------------------------------------

CREATE TABLE public.assessment_question_options (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  question_id uuid NOT NULL
    REFERENCES public.assessment_questions(id) ON DELETE RESTRICT,
  option_key text NOT NULL,
  position integer NOT NULL,
  option_text text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),

  CONSTRAINT assessment_question_options_key_not_blank
    CHECK (length(trim(option_key)) > 0),

  CONSTRAINT assessment_question_options_position_positive
    CHECK (position > 0),

  CONSTRAINT assessment_question_options_text_not_blank
    CHECK (length(trim(option_text)) > 0),

  CONSTRAINT assessment_question_options_key_unique
    UNIQUE (question_id, option_key),

  CONSTRAINT assessment_question_options_position_unique
    UNIQUE (question_id, position),

  CONSTRAINT assessment_question_options_id_question_unique
    UNIQUE (id, question_id)
);

CREATE INDEX assessment_question_options_question_idx
  ON public.assessment_question_options(question_id);

-- ---------------------------------------------------------------------------
-- 6. Protected answer keys
-- ---------------------------------------------------------------------------

CREATE TABLE public.assessment_answer_keys (
  question_id uuid PRIMARY KEY
    REFERENCES public.assessment_questions(id) ON DELETE RESTRICT,
  expected_answer text,
  explanation text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE public.assessment_answer_key_options (
  question_id uuid NOT NULL
    REFERENCES public.assessment_answer_keys(question_id) ON DELETE RESTRICT,
  option_id uuid NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),

  CONSTRAINT assessment_answer_key_options_pk
    PRIMARY KEY (question_id, option_id),

  CONSTRAINT assessment_answer_key_options_same_question_fk
    FOREIGN KEY (option_id, question_id)
    REFERENCES public.assessment_question_options(id, question_id)
    ON DELETE RESTRICT
);

-- Answer-key authoring is exposed only through a controlled function.
-- The answer-key tables themselves remain inaccessible to authenticated clients.
CREATE OR REPLACE FUNCTION public.save_assessment_answer_key(
  p_question_id uuid,
  p_expected_answer text DEFAULT NULL,
  p_explanation text DEFAULT NULL,
  p_correct_option_ids uuid[] DEFAULT ARRAY[]::uuid[]
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_user_id uuid;
  v_version_status public.assessment_version_status;
  v_assessment_status public.assessment_status;
  v_pathway_id uuid;
  v_question_type public.assessment_question_type;
  v_option_count bigint;
  v_supplied_count bigint;
  v_distinct_count bigint;
  v_matching_count bigint;
BEGIN
  v_user_id := auth.uid();

  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'Authentication is required to author answer keys.';
  END IF;

  SELECT
    version.status,
    assessment.status,
    assessment.pathway_id,
    question.question_type
  INTO
    v_version_status,
    v_assessment_status,
    v_pathway_id,
    v_question_type
  FROM public.assessment_questions AS question
  JOIN public.assessment_versions AS version
    ON version.id = question.assessment_version_id
  JOIN public.assessments AS assessment
    ON assessment.id = version.assessment_id
  WHERE question.id = p_question_id
  FOR UPDATE OF version;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'The requested assessment question does not exist.';
  END IF;

  IF NOT public.learning_can_manage_pathway(v_pathway_id) THEN
    RAISE EXCEPTION 'You are not authorised to author this answer key.';
  END IF;

  IF v_version_status <> 'DRAFT'::public.assessment_version_status
     OR v_assessment_status = 'ARCHIVED'::public.assessment_status THEN
    RAISE EXCEPTION 'Answer keys can only be changed on draft versions of non-archived assessments.';
  END IF;

  v_supplied_count := cardinality(
    COALESCE(p_correct_option_ids, ARRAY[]::uuid[])
  );

  SELECT count(DISTINCT supplied.option_id)
  INTO v_distinct_count
  FROM unnest(
    COALESCE(p_correct_option_ids, ARRAY[]::uuid[])
  ) AS supplied(option_id);

  IF v_supplied_count <> v_distinct_count THEN
    RAISE EXCEPTION 'The correct-option list cannot contain duplicates.';
  END IF;

  SELECT count(*)
  INTO v_matching_count
  FROM unnest(
    COALESCE(p_correct_option_ids, ARRAY[]::uuid[])
  ) AS supplied(option_id)
  JOIN public.assessment_question_options AS option
    ON option.id = supplied.option_id
   AND option.question_id = p_question_id;

  IF v_matching_count <> v_supplied_count THEN
    RAISE EXCEPTION 'Every correct option must belong to the specified question.';
  END IF;

  SELECT count(*)
  INTO v_option_count
  FROM public.assessment_question_options AS option
  WHERE option.question_id = p_question_id;

  IF v_question_type = 'SHORT_ANSWER'::public.assessment_question_type THEN
    IF v_supplied_count <> 0 THEN
      RAISE EXCEPTION 'Short-answer questions cannot use correct-option links.';
    END IF;
  ELSE
    IF v_supplied_count = 0 THEN
      RAISE EXCEPTION 'Objective questions require at least one correct option.';
    END IF;

    IF v_question_type IN (
      'SINGLE_CHOICE'::public.assessment_question_type,
      'TRUE_FALSE'::public.assessment_question_type
    ) AND v_supplied_count <> 1 THEN
      RAISE EXCEPTION 'This question type requires exactly one correct option.';
    END IF;

    IF v_question_type = 'TRUE_FALSE'::public.assessment_question_type
       AND v_option_count <> 2 THEN
      RAISE EXCEPTION 'A true/false question must have exactly two options.';
    END IF;
  END IF;

  INSERT INTO public.assessment_answer_keys (
    question_id,
    expected_answer,
    explanation
  )
  VALUES (
    p_question_id,
    p_expected_answer,
    p_explanation
  )
  ON CONFLICT (question_id)
  DO UPDATE SET
    expected_answer = EXCLUDED.expected_answer,
    explanation = EXCLUDED.explanation,
    updated_at = pg_catalog.now();

  DELETE FROM public.assessment_answer_key_options
  WHERE question_id = p_question_id;

  INSERT INTO public.assessment_answer_key_options (
    question_id,
    option_id
  )
  SELECT p_question_id, supplied.option_id
  FROM unnest(
    COALESCE(p_correct_option_ids, ARRAY[]::uuid[])
  ) AS supplied(option_id);
END;
$function$;

REVOKE ALL ON FUNCTION
  public.save_assessment_answer_key(uuid, text, text, uuid[])
  FROM PUBLIC, anon, authenticated, service_role;

GRANT EXECUTE ON FUNCTION
  public.save_assessment_answer_key(uuid, text, text, uuid[])
  TO authenticated;

-- ---------------------------------------------------------------------------
-- 7. Practical assessment tasks
-- ---------------------------------------------------------------------------

CREATE TABLE public.assessment_practical_tasks (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  assessment_version_id uuid NOT NULL
    REFERENCES public.assessment_versions(id) ON DELETE RESTRICT,
  position integer NOT NULL,
  title text NOT NULL,
  instructions text NOT NULL,
  submission_guidance text,
  maximum_points numeric(8,2),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),

  CONSTRAINT assessment_practical_tasks_position_positive
    CHECK (position > 0),

  CONSTRAINT assessment_practical_tasks_title_not_blank
    CHECK (length(trim(title)) > 0),

  CONSTRAINT assessment_practical_tasks_instructions_not_blank
    CHECK (length(trim(instructions)) > 0),

  CONSTRAINT assessment_practical_tasks_maximum_points_nonnegative
    CHECK (maximum_points IS NULL OR maximum_points >= 0),

  CONSTRAINT assessment_practical_tasks_version_position_unique
    UNIQUE (assessment_version_id, position),

  CONSTRAINT assessment_practical_tasks_id_version_unique
    UNIQUE (id, assessment_version_id)
);

CREATE INDEX assessment_practical_tasks_version_idx
  ON public.assessment_practical_tasks(assessment_version_id);

-- ---------------------------------------------------------------------------
-- 8. Marking criteria
-- ---------------------------------------------------------------------------

CREATE TABLE public.assessment_question_marking_criteria (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  question_id uuid NOT NULL
    REFERENCES public.assessment_questions(id) ON DELETE RESTRICT,
  position integer NOT NULL,
  description text NOT NULL,
  maximum_points numeric(8,2) NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),

  CONSTRAINT assessment_question_criteria_position_positive
    CHECK (position > 0),

  CONSTRAINT assessment_question_criteria_description_not_blank
    CHECK (length(trim(description)) > 0),

  CONSTRAINT assessment_question_criteria_points_nonnegative
    CHECK (maximum_points >= 0),

  CONSTRAINT assessment_question_criteria_position_unique
    UNIQUE (question_id, position)
);

CREATE INDEX assessment_question_criteria_question_idx
  ON public.assessment_question_marking_criteria(question_id);

CREATE TABLE public.assessment_practical_task_marking_criteria (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  practical_task_id uuid NOT NULL
    REFERENCES public.assessment_practical_tasks(id) ON DELETE RESTRICT,
  position integer NOT NULL,
  description text NOT NULL,
  maximum_points numeric(8,2) NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),

  CONSTRAINT assessment_practical_criteria_position_positive
    CHECK (position > 0),

  CONSTRAINT assessment_practical_criteria_description_not_blank
    CHECK (length(trim(description)) > 0),

  CONSTRAINT assessment_practical_criteria_points_nonnegative
    CHECK (maximum_points >= 0),

  CONSTRAINT assessment_practical_criteria_position_unique
    UNIQUE (practical_task_id, position)
);

CREATE INDEX assessment_practical_criteria_task_idx
  ON public.assessment_practical_task_marking_criteria(practical_task_id);

-- ---------------------------------------------------------------------------
-- 9. Version publication and immutability
-- ---------------------------------------------------------------------------


-- Private transaction-scoped authorisation for controlled operations.
-- Application roles cannot access this schema or create authorisation records.
CREATE SCHEMA assessment_private;

REVOKE ALL ON SCHEMA assessment_private
  FROM PUBLIC, anon, authenticated, service_role;

CREATE TABLE assessment_private.controlled_operations (
  operation_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  transaction_id bigint NOT NULL,
  assessment_id uuid NOT NULL,
  operation text NOT NULL
    CHECK (operation IN ('PUBLISH', 'ARCHIVE')),
  target_version_id uuid,
  previous_version_id uuid,
  created_by uuid NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),

  CONSTRAINT assessment_controlled_operations_shape
    CHECK (
      (operation = 'PUBLISH' AND target_version_id IS NOT NULL)
      OR
      (
        operation = 'ARCHIVE'
        AND target_version_id IS NULL
        AND previous_version_id IS NULL
      )
    )
);

REVOKE ALL ON TABLE assessment_private.controlled_operations
  FROM PUBLIC, anon, authenticated, service_role;

CREATE INDEX assessment_controlled_operations_transaction_idx
  ON assessment_private.controlled_operations
    (transaction_id, assessment_id, operation);




-- Validate all assessment content and scoring rules before publication.
-- This function does not publish or change assessment state.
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

        IF v_question.question_type = 'TRUE_FALSE'::public.assessment_question_type
           AND v_option_count <> 2 THEN
          RAISE EXCEPTION
            'True/false question % must have exactly two options.',
            v_question.id;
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

CREATE OR REPLACE FUNCTION public.guard_assessment_current_version_pointer()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
BEGIN
  IF NEW.current_published_version_id
     IS DISTINCT FROM OLD.current_published_version_id THEN

    IF NEW.current_published_version_id IS NULL
       OR NOT EXISTS (
         SELECT 1
         FROM assessment_private.controlled_operations AS operation
         WHERE operation.transaction_id = txid_current()
           AND operation.assessment_id = NEW.id
           AND operation.operation = 'PUBLISH'
           AND operation.target_version_id =
               NEW.current_published_version_id
       ) THEN
      RAISE EXCEPTION
        'The current published version can only be changed through controlled publication.';
    END IF;

    IF NOT EXISTS (
      SELECT 1
      FROM public.assessment_versions AS version
      WHERE version.id = NEW.current_published_version_id
        AND version.assessment_id = NEW.id
        AND version.status = 'PUBLISHED'::public.assessment_version_status
    ) THEN
      RAISE EXCEPTION
        'The current version must be published and belong to this assessment.';
    END IF;
  END IF;

  RETURN NEW;
END;
$function$;

CREATE TRIGGER assessments_current_version_pointer_guard
  BEFORE UPDATE OF current_published_version_id
  ON public.assessments
  FOR EACH ROW
  EXECUTE FUNCTION public.guard_assessment_current_version_pointer();


CREATE OR REPLACE FUNCTION public.guard_assessment_lifecycle()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
BEGIN
  IF TG_OP = 'INSERT' THEN
    IF NEW.status <> 'DRAFT'::public.assessment_status
       OR NEW.current_published_version_id IS NOT NULL THEN
      RAISE EXCEPTION
        'New assessments must start as drafts without a published version.';
    END IF;
    RETURN NEW;
  END IF;

  IF NEW.status IS NOT DISTINCT FROM OLD.status THEN
    RETURN NEW;
  END IF;

  IF OLD.status = 'DRAFT'::public.assessment_status
     AND NEW.status = 'ACTIVE'::public.assessment_status
     AND NEW.current_published_version_id IS NOT NULL
     AND EXISTS (
       SELECT 1
       FROM assessment_private.controlled_operations AS operation
       WHERE operation.transaction_id = txid_current()
         AND operation.assessment_id = NEW.id
         AND operation.operation = 'PUBLISH'
         AND operation.target_version_id =
             NEW.current_published_version_id
     ) THEN
    RETURN NEW;
  END IF;

  IF OLD.status IN (
       'DRAFT'::public.assessment_status,
       'ACTIVE'::public.assessment_status
     )
     AND NEW.status = 'ARCHIVED'::public.assessment_status
     AND EXISTS (
       SELECT 1
       FROM assessment_private.controlled_operations AS operation
       WHERE operation.transaction_id = txid_current()
         AND operation.assessment_id = NEW.id
         AND operation.operation = 'ARCHIVE'
     ) THEN
    RETURN NEW;
  END IF;

  RAISE EXCEPTION
    'Assessment lifecycle changes require an authorised controlled operation.';
END;
$function$;

CREATE TRIGGER assessments_lifecycle_insert_guard
  BEFORE INSERT ON public.assessments
  FOR EACH ROW
  EXECUTE FUNCTION public.guard_assessment_lifecycle();

CREATE TRIGGER assessments_lifecycle_update_guard
  BEFORE UPDATE OF status ON public.assessments
  FOR EACH ROW
  EXECUTE FUNCTION public.guard_assessment_lifecycle();

-- Assessment identity and type cannot change after a version is published.
CREATE OR REPLACE FUNCTION public.guard_assessment_identity_after_publication()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
BEGIN
  IF (
    NEW.slug IS DISTINCT FROM OLD.slug
    OR NEW.assessment_type IS DISTINCT FROM OLD.assessment_type
    OR NEW.pathway_id IS DISTINCT FROM OLD.pathway_id
  ) AND EXISTS (
    SELECT 1
    FROM public.assessment_versions AS version
    WHERE version.assessment_id = OLD.id
      AND version.status IN (
        'PUBLISHED'::public.assessment_version_status,
        'RETIRED'::public.assessment_version_status
      )
  ) THEN
    RAISE EXCEPTION
      'Assessment slug, type, and pathway cannot change after publication.';
  END IF;

  RETURN NEW;
END;
$function$;

REVOKE ALL ON FUNCTION
  public.guard_assessment_identity_after_publication()
  FROM PUBLIC, anon, authenticated, service_role;

CREATE TRIGGER assessments_identity_after_publication_guard
  BEFORE UPDATE OF slug, assessment_type, pathway_id
  ON public.assessments
  FOR EACH ROW
  EXECUTE FUNCTION public.guard_assessment_identity_after_publication();


CREATE OR REPLACE FUNCTION public.guard_assessment_version_mutation()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_assessment_status public.assessment_status;
BEGIN
  -- New versions may only be created under non-archived assessments.
  -- FOR SHARE coordinates version creation with publication and archival.
  IF TG_OP = 'INSERT' THEN
    SELECT assessment.status
    INTO v_assessment_status
    FROM public.assessments AS assessment
    WHERE assessment.id = NEW.assessment_id
    FOR SHARE;

    IF NOT FOUND
       OR v_assessment_status = 'ARCHIVED'::public.assessment_status THEN
      RAISE EXCEPTION
        'A version cannot be created under a missing or archived assessment.';
    END IF;

    IF NEW.status <> 'DRAFT'::public.assessment_version_status THEN
      RAISE EXCEPTION 'New assessment versions must start as drafts.';
    END IF;

    RETURN NEW;
  END IF;

  SELECT assessment.status
  INTO v_assessment_status
  FROM public.assessments AS assessment
  WHERE assessment.id = OLD.assessment_id;

  IF NOT FOUND
     OR v_assessment_status = 'ARCHIVED'::public.assessment_status THEN
    RAISE EXCEPTION
      'Versions under archived or missing assessments cannot be changed or deleted.';
  END IF;

  IF TG_OP = 'DELETE' THEN
    IF OLD.status <> 'DRAFT'::public.assessment_version_status THEN
      RAISE EXCEPTION
        'Published or retired assessment versions cannot be deleted.';
    END IF;
    RETURN OLD;
  END IF;

  IF NEW.assessment_id IS DISTINCT FROM OLD.assessment_id THEN
    RAISE EXCEPTION 'An assessment version cannot be moved to another assessment.';
  END IF;

  IF OLD.status = 'DRAFT'::public.assessment_version_status
     AND NEW.status = 'DRAFT'::public.assessment_version_status THEN
    RETURN NEW;
  END IF;

  IF OLD.status = 'DRAFT'::public.assessment_version_status
     AND NEW.status = 'PUBLISHED'::public.assessment_version_status
     AND EXISTS (
       SELECT 1
       FROM assessment_private.controlled_operations AS operation
       WHERE operation.transaction_id = pg_catalog.txid_current()
         AND operation.assessment_id = OLD.assessment_id
         AND operation.operation = 'PUBLISH'
         AND operation.target_version_id = OLD.id
     ) THEN
    RETURN NEW;
  END IF;

  IF OLD.status = 'PUBLISHED'::public.assessment_version_status
     AND NEW.status = 'RETIRED'::public.assessment_version_status
     AND EXISTS (
       SELECT 1
       FROM assessment_private.controlled_operations AS operation
       WHERE operation.transaction_id = pg_catalog.txid_current()
         AND operation.assessment_id = OLD.assessment_id
         AND operation.operation = 'PUBLISH'
         AND operation.previous_version_id = OLD.id
     )
     AND (to_jsonb(NEW) - 'status' - 'updated_at')
         = (to_jsonb(OLD) - 'status' - 'updated_at') THEN
    RETURN NEW;
  END IF;

  RAISE EXCEPTION
    'Published assessment content is immutable; lifecycle changes require controlled publication.';
END;
$function$;

CREATE TRIGGER assessment_versions_immutable
  BEFORE INSERT OR UPDATE OR DELETE ON public.assessment_versions
  FOR EACH ROW
  EXECUTE FUNCTION public.guard_assessment_version_mutation();

-- Resolve the owning version for each assessment-content table and prevent
-- changes whenever the owning version is no longer a draft.
CREATE OR REPLACE FUNCTION public.guard_assessment_content_mutation()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_row jsonb;
  v_version_id uuid;
  v_question_id uuid;
  v_task_id uuid;
  v_status public.assessment_version_status;
  v_assessment_status public.assessment_status;
BEGIN
  IF TG_OP IN ('UPDATE', 'DELETE') THEN
    v_row := to_jsonb(OLD);
  ELSE
    v_row := to_jsonb(NEW);
  END IF;

  IF v_row ? 'assessment_version_id' THEN
    v_version_id := (v_row ->> 'assessment_version_id')::uuid;

  ELSIF v_row ? 'question_id' THEN
    v_question_id := (v_row ->> 'question_id')::uuid;

    SELECT question.assessment_version_id
    INTO v_version_id
    FROM public.assessment_questions AS question
    WHERE question.id = v_question_id;

  ELSIF v_row ? 'practical_task_id' THEN
    v_task_id := (v_row ->> 'practical_task_id')::uuid;

    SELECT task.assessment_version_id
    INTO v_version_id
    FROM public.assessment_practical_tasks AS task
    WHERE task.id = v_task_id;
  END IF;

  -- Lock the owning version so publication and archival cannot complete
  -- while a content mutation is still in progress.
  SELECT
    version.status,
    assessment.status
  INTO
    v_status,
    v_assessment_status
  FROM public.assessment_versions AS version
  JOIN public.assessments AS assessment
    ON assessment.id = version.assessment_id
  WHERE version.id = v_version_id
  FOR UPDATE OF version;

  IF NOT FOUND
     OR v_status <> 'DRAFT'::public.assessment_version_status THEN
    RAISE EXCEPTION
      'Assessment content can only be changed while its version is a draft.';
  END IF;

  IF v_assessment_status = 'ARCHIVED'::public.assessment_status THEN
    RAISE EXCEPTION
      'Assessment content under an archived assessment cannot be changed.';
  END IF;

  IF TG_OP = 'UPDATE' THEN
    -- Prevent moving content between versions or parent records.
    IF TG_TABLE_NAME = 'assessment_questions'
       AND OLD.assessment_version_id <> NEW.assessment_version_id THEN
      RAISE EXCEPTION 'A question cannot be moved to another version.';
    ELSIF TG_TABLE_NAME = 'assessment_practical_tasks'
       AND OLD.assessment_version_id <> NEW.assessment_version_id THEN
      RAISE EXCEPTION 'A practical task cannot be moved to another version.';
    ELSIF TG_TABLE_NAME = 'assessment_question_options'
       AND OLD.question_id <> NEW.question_id THEN
      RAISE EXCEPTION 'An option cannot be moved to another question.';
    ELSIF TG_TABLE_NAME IN (
      'assessment_answer_keys',
      'assessment_answer_key_options',
      'assessment_question_marking_criteria'
    ) AND OLD.question_id <> NEW.question_id THEN
      RAISE EXCEPTION 'Question content cannot be moved to another question.';
    ELSIF TG_TABLE_NAME = 'assessment_practical_task_marking_criteria'
       AND OLD.practical_task_id <> NEW.practical_task_id THEN
      RAISE EXCEPTION 'Marking criteria cannot be moved to another task.';
    END IF;
  END IF;

  IF TG_OP = 'DELETE' THEN
    RETURN OLD;
  END IF;

  RETURN NEW;
END;
$function$;

CREATE TRIGGER assessment_questions_draft_only
  BEFORE INSERT OR UPDATE OR DELETE ON public.assessment_questions
  FOR EACH ROW EXECUTE FUNCTION public.guard_assessment_content_mutation();

CREATE TRIGGER assessment_question_options_draft_only
  BEFORE INSERT OR UPDATE OR DELETE ON public.assessment_question_options
  FOR EACH ROW EXECUTE FUNCTION public.guard_assessment_content_mutation();

CREATE TRIGGER assessment_answer_keys_draft_only
  BEFORE INSERT OR UPDATE OR DELETE ON public.assessment_answer_keys
  FOR EACH ROW EXECUTE FUNCTION public.guard_assessment_content_mutation();

CREATE TRIGGER assessment_answer_key_options_draft_only
  BEFORE INSERT OR UPDATE OR DELETE ON public.assessment_answer_key_options
  FOR EACH ROW EXECUTE FUNCTION public.guard_assessment_content_mutation();

CREATE TRIGGER assessment_practical_tasks_draft_only
  BEFORE INSERT OR UPDATE OR DELETE ON public.assessment_practical_tasks
  FOR EACH ROW EXECUTE FUNCTION public.guard_assessment_content_mutation();

CREATE TRIGGER assessment_question_criteria_draft_only
  BEFORE INSERT OR UPDATE OR DELETE
  ON public.assessment_question_marking_criteria
  FOR EACH ROW EXECUTE FUNCTION public.guard_assessment_content_mutation();

CREATE TRIGGER assessment_practical_criteria_draft_only
  BEFORE INSERT OR UPDATE OR DELETE
  ON public.assessment_practical_task_marking_criteria
  FOR EACH ROW EXECUTE FUNCTION public.guard_assessment_content_mutation();

REVOKE ALL ON FUNCTION public.guard_assessment_current_version_pointer()
  FROM PUBLIC, anon, authenticated, service_role;

REVOKE ALL ON FUNCTION public.guard_assessment_lifecycle()
  FROM PUBLIC, anon, authenticated, service_role;

REVOKE ALL ON FUNCTION public.guard_assessment_version_mutation()
  FROM PUBLIC, anon, authenticated, service_role;

REVOKE ALL ON FUNCTION public.guard_assessment_content_mutation()
  FROM PUBLIC, anon, authenticated, service_role;

-- ---------------------------------------------------------------------------

-- ---------------------------------------------------------------------------
-- 9A. Controlled assessment publication and archival operations
-- ---------------------------------------------------------------------------

-- Publish a validated draft version atomically. The previous published
-- version, when present, is retired in the same transaction.
CREATE OR REPLACE FUNCTION public.publish_assessment_version(
  p_version_id uuid
)
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_user_id uuid;
  v_assessment_id uuid;
  v_pathway_id uuid;
  v_assessment_status public.assessment_status;
  v_current_version_id uuid;
  v_version_status public.assessment_version_status;
  v_operation_id uuid;
BEGIN
  v_user_id := auth.uid();

  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'Authentication is required to publish an assessment.';
  END IF;

  -- Resolve the parent first; then acquire locks in assessment/version order.
  SELECT version.assessment_id
  INTO v_assessment_id
  FROM public.assessment_versions AS version
  WHERE version.id = p_version_id;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Assessment version % does not exist.', p_version_id;
  END IF;

  SELECT
    assessment.pathway_id,
    assessment.status,
    assessment.current_published_version_id
  INTO
    v_pathway_id,
    v_assessment_status,
    v_current_version_id
  FROM public.assessments AS assessment
  WHERE assessment.id = v_assessment_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'The parent assessment does not exist.';
  END IF;

  IF NOT public.learning_can_manage_pathway(v_pathway_id) THEN
    RAISE EXCEPTION 'You are not authorised to publish assessments in this pathway.';
  END IF;

  SELECT version.status
  INTO v_version_status
  FROM public.assessment_versions AS version
  WHERE version.id = p_version_id
    AND version.assessment_id = v_assessment_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'The requested version does not belong to this assessment.';
  END IF;

  IF v_assessment_status = 'ARCHIVED'::public.assessment_status THEN
    RAISE EXCEPTION 'An archived assessment cannot be published.';
  END IF;

  IF v_version_status <> 'DRAFT'::public.assessment_version_status THEN
    RAISE EXCEPTION 'Only draft assessment versions can be published.';
  END IF;

  IF v_assessment_status = 'DRAFT'::public.assessment_status
     AND v_current_version_id IS NOT NULL THEN
    RAISE EXCEPTION 'A draft assessment cannot already have a published version.';
  END IF;

  IF v_assessment_status = 'ACTIVE'::public.assessment_status
     AND v_current_version_id IS NULL THEN
    RAISE EXCEPTION 'An active assessment must have a current published version.';
  END IF;

  IF EXISTS (
    SELECT 1
    FROM public.assessment_versions AS version
    WHERE version.assessment_id = v_assessment_id
      AND version.status = 'PUBLISHED'::public.assessment_version_status
      AND version.id IS DISTINCT FROM v_current_version_id
  ) THEN
    RAISE EXCEPTION
      'The assessment has an unexpected published version outside its current-version pointer.';
  END IF;

  IF v_current_version_id IS NOT NULL
     AND NOT EXISTS (
       SELECT 1
       FROM public.assessment_versions AS version
       WHERE version.id = v_current_version_id
         AND version.assessment_id = v_assessment_id
         AND version.status = 'PUBLISHED'::public.assessment_version_status
     ) THEN
    RAISE EXCEPTION
      'The current-version pointer does not reference a published version.';
  END IF;

  -- The validator also locks the target version and checks all content,
  -- answer keys, rubrics and scoring totals.
  PERFORM public.validate_assessment_version_for_publication(p_version_id);

  INSERT INTO assessment_private.controlled_operations (
    transaction_id,
    assessment_id,
    operation,
    target_version_id,
    previous_version_id,
    created_by
  )
  VALUES (
    pg_catalog.txid_current(),
    v_assessment_id,
    'PUBLISH',
    p_version_id,
    v_current_version_id,
    v_user_id
  )
  RETURNING operation_id INTO v_operation_id;

  IF v_current_version_id IS NOT NULL THEN
    UPDATE public.assessment_versions
    SET
      status = 'RETIRED'::public.assessment_version_status,
      updated_at = pg_catalog.now()
    WHERE id = v_current_version_id;
  END IF;

  UPDATE public.assessment_versions
  SET
    status = 'PUBLISHED'::public.assessment_version_status,
    published_at = pg_catalog.now(),
    published_by = v_user_id,
    updated_at = pg_catalog.now()
  WHERE id = p_version_id;

  UPDATE public.assessments
  SET
    current_published_version_id = p_version_id,
    status = 'ACTIVE'::public.assessment_status,
    updated_at = pg_catalog.now()
  WHERE id = v_assessment_id;

  DELETE FROM assessment_private.controlled_operations
  WHERE operation_id = v_operation_id;

  RETURN p_version_id;
END;
$function$;

REVOKE ALL ON FUNCTION public.publish_assessment_version(uuid)
  FROM PUBLIC, anon, authenticated, service_role;

GRANT EXECUTE ON FUNCTION public.publish_assessment_version(uuid)
  TO authenticated;


-- Archive an assessment without deleting its versions or clearing its
-- current published-version pointer.
CREATE OR REPLACE FUNCTION public.archive_assessment(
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
  v_operation_id uuid;
BEGIN
  v_user_id := auth.uid();

  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'Authentication is required to archive an assessment.';
  END IF;

  SELECT
    assessment.pathway_id,
    assessment.status
  INTO
    v_pathway_id,
    v_assessment_status
  FROM public.assessments AS assessment
  WHERE assessment.id = p_assessment_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Assessment % does not exist.', p_assessment_id;
  END IF;

  IF NOT public.learning_can_manage_pathway(v_pathway_id) THEN
    RAISE EXCEPTION 'You are not authorised to archive assessments in this pathway.';
  END IF;

  IF v_assessment_status = 'ARCHIVED'::public.assessment_status THEN
    RAISE EXCEPTION 'This assessment is already archived.';
  END IF;

  INSERT INTO assessment_private.controlled_operations (
    transaction_id,
    assessment_id,
    operation,
    target_version_id,
    previous_version_id,
    created_by
  )
  VALUES (
    pg_catalog.txid_current(),
    p_assessment_id,
    'ARCHIVE',
    NULL,
    NULL,
    v_user_id
  )
  RETURNING operation_id INTO v_operation_id;

  UPDATE public.assessments
  SET
    status = 'ARCHIVED'::public.assessment_status,
    updated_at = pg_catalog.now()
  WHERE id = p_assessment_id;

  -- Wait for in-flight version/content edits before the archive commits.
  PERFORM version.id
  FROM public.assessment_versions AS version
  WHERE version.assessment_id = p_assessment_id
  ORDER BY version.id
  FOR UPDATE;

  DELETE FROM assessment_private.controlled_operations
  WHERE operation_id = v_operation_id;

  RETURN p_assessment_id;
END;
$function$;

REVOKE ALL ON FUNCTION public.archive_assessment(uuid)
  FROM PUBLIC, anon, authenticated, service_role;

GRANT EXECUTE ON FUNCTION public.archive_assessment(uuid)
  TO authenticated;

-- 10. Row-level security
-- ---------------------------------------------------------------------------

ALTER TABLE public.assessments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.assessment_versions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.assessment_questions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.assessment_question_options ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.assessment_answer_keys ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.assessment_answer_key_options ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.assessment_practical_tasks ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.assessment_question_marking_criteria ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.assessment_practical_task_marking_criteria ENABLE ROW LEVEL SECURITY;

REVOKE ALL PRIVILEGES ON TABLE
  public.assessments,
  public.assessment_versions,
  public.assessment_questions,
  public.assessment_question_options,
  public.assessment_answer_keys,
  public.assessment_answer_key_options,
  public.assessment_practical_tasks,
  public.assessment_question_marking_criteria,
  public.assessment_practical_task_marking_criteria
FROM PUBLIC, anon, authenticated, service_role;

-- Assessment definitions: pathway visibility and management govern access.
GRANT SELECT, INSERT, UPDATE
  ON public.assessments TO authenticated;

CREATE POLICY assessments_select
  ON public.assessments
  FOR SELECT TO authenticated
  USING (public.learning_can_view_pathway(pathway_id));

CREATE POLICY assessments_insert
  ON public.assessments
  FOR INSERT TO authenticated
  WITH CHECK (
    created_by = (SELECT auth.uid())
    AND public.learning_can_manage_pathway(pathway_id)
  );

CREATE POLICY assessments_update
  ON public.assessments
  FOR UPDATE TO authenticated
  USING (public.learning_can_manage_pathway(pathway_id))
  WITH CHECK (public.learning_can_manage_pathway(pathway_id));

-- Versions inherit access from their parent assessment.
GRANT SELECT, INSERT, UPDATE
  ON public.assessment_versions TO authenticated;

CREATE POLICY assessment_versions_select
  ON public.assessment_versions
  FOR SELECT TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.assessments AS assessment
      WHERE assessment.id = assessment_id
        AND public.learning_can_view_pathway(assessment.pathway_id)
    )
  );

CREATE POLICY assessment_versions_insert
  ON public.assessment_versions
  FOR INSERT TO authenticated
  WITH CHECK (
    created_by = (SELECT auth.uid())
    AND EXISTS (
      SELECT 1
      FROM public.assessments AS assessment
      WHERE assessment.id = assessment_id
        AND public.learning_can_manage_pathway(assessment.pathway_id)
    )
  );

CREATE POLICY assessment_versions_update
  ON public.assessment_versions
  FOR UPDATE TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.assessments AS assessment
      WHERE assessment.id = assessment_id
        AND public.learning_can_manage_pathway(assessment.pathway_id)
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1
      FROM public.assessments AS assessment
      WHERE assessment.id = assessment_id
        AND public.learning_can_manage_pathway(assessment.pathway_id)
    )
  );

-- Question content is visible and editable only within the parent pathway scope.
GRANT SELECT, INSERT, UPDATE, DELETE
  ON public.assessment_questions,
     public.assessment_question_options,
     public.assessment_practical_tasks,
     public.assessment_question_marking_criteria,
     public.assessment_practical_task_marking_criteria
  TO authenticated;

CREATE POLICY assessment_questions_select
  ON public.assessment_questions
  FOR SELECT TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.assessment_versions AS version
      JOIN public.assessments AS assessment
        ON assessment.id = version.assessment_id
      WHERE version.id = assessment_version_id
        AND public.learning_can_view_pathway(assessment.pathway_id)
    )
  );

CREATE POLICY assessment_questions_insert
  ON public.assessment_questions
  FOR INSERT TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1
      FROM public.assessment_versions AS version
      JOIN public.assessments AS assessment
        ON assessment.id = version.assessment_id
      WHERE version.id = assessment_version_id
        AND public.learning_can_manage_pathway(assessment.pathway_id)
    )
  );

CREATE POLICY assessment_questions_update
  ON public.assessment_questions
  FOR UPDATE TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.assessment_versions AS version
      JOIN public.assessments AS assessment
        ON assessment.id = version.assessment_id
      WHERE version.id = assessment_version_id
        AND public.learning_can_manage_pathway(assessment.pathway_id)
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1
      FROM public.assessment_versions AS version
      JOIN public.assessments AS assessment
        ON assessment.id = version.assessment_id
      WHERE version.id = assessment_version_id
        AND public.learning_can_manage_pathway(assessment.pathway_id)
    )
  );

CREATE POLICY assessment_questions_delete
  ON public.assessment_questions
  FOR DELETE TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.assessment_versions AS version
      JOIN public.assessments AS assessment
        ON assessment.id = version.assessment_id
      WHERE version.id = assessment_version_id
        AND public.learning_can_manage_pathway(assessment.pathway_id)
    )
  );

-- Options and marking criteria inherit access through their parent question/task.
CREATE POLICY assessment_question_options_select
  ON public.assessment_question_options
  FOR SELECT TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.assessment_questions AS question
      JOIN public.assessment_versions AS version
        ON version.id = question.assessment_version_id
      JOIN public.assessments AS assessment
        ON assessment.id = version.assessment_id
      WHERE question.id = question_id
        AND public.learning_can_view_pathway(assessment.pathway_id)
    )
  );

CREATE POLICY assessment_question_options_insert
  ON public.assessment_question_options
  FOR INSERT TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1
      FROM public.assessment_questions AS question
      JOIN public.assessment_versions AS version
        ON version.id = question.assessment_version_id
      JOIN public.assessments AS assessment
        ON assessment.id = version.assessment_id
      WHERE question.id = question_id
        AND public.learning_can_manage_pathway(assessment.pathway_id)
    )
  );

CREATE POLICY assessment_question_options_update
  ON public.assessment_question_options
  FOR UPDATE TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.assessment_questions AS question
      JOIN public.assessment_versions AS version
        ON version.id = question.assessment_version_id
      JOIN public.assessments AS assessment
        ON assessment.id = version.assessment_id
      WHERE question.id = question_id
        AND public.learning_can_manage_pathway(assessment.pathway_id)
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1
      FROM public.assessment_questions AS question
      JOIN public.assessment_versions AS version
        ON version.id = question.assessment_version_id
      JOIN public.assessments AS assessment
        ON assessment.id = version.assessment_id
      WHERE question.id = question_id
        AND public.learning_can_manage_pathway(assessment.pathway_id)
    )
  );

CREATE POLICY assessment_question_options_delete
  ON public.assessment_question_options
  FOR DELETE TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.assessment_questions AS question
      JOIN public.assessment_versions AS version
        ON version.id = question.assessment_version_id
      JOIN public.assessments AS assessment
        ON assessment.id = version.assessment_id
      WHERE question.id = question_id
        AND public.learning_can_manage_pathway(assessment.pathway_id)
    )
  );

CREATE POLICY assessment_practical_tasks_select
  ON public.assessment_practical_tasks
  FOR SELECT TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.assessments AS assessment
      WHERE assessment.id = (
        SELECT version.assessment_id
        FROM public.assessment_versions AS version
        WHERE version.id = assessment_version_id
      )
      AND public.learning_can_view_pathway(assessment.pathway_id)
    )
  );

CREATE POLICY assessment_practical_tasks_insert
  ON public.assessment_practical_tasks
  FOR INSERT TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1
      FROM public.assessments AS assessment
      WHERE assessment.id = (
        SELECT version.assessment_id
        FROM public.assessment_versions AS version
        WHERE version.id = assessment_version_id
      )
      AND public.learning_can_manage_pathway(assessment.pathway_id)
    )
  );

CREATE POLICY assessment_practical_tasks_update
  ON public.assessment_practical_tasks
  FOR UPDATE TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.assessments AS assessment
      WHERE assessment.id = (
        SELECT version.assessment_id
        FROM public.assessment_versions AS version
        WHERE version.id = assessment_version_id
      )
      AND public.learning_can_manage_pathway(assessment.pathway_id)
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1
      FROM public.assessments AS assessment
      WHERE assessment.id = (
        SELECT version.assessment_id
        FROM public.assessment_versions AS version
        WHERE version.id = assessment_version_id
      )
      AND public.learning_can_manage_pathway(assessment.pathway_id)
    )
  );

CREATE POLICY assessment_practical_tasks_delete
  ON public.assessment_practical_tasks
  FOR DELETE TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.assessments AS assessment
      WHERE assessment.id = (
        SELECT version.assessment_id
        FROM public.assessment_versions AS version
        WHERE version.id = assessment_version_id
      )
      AND public.learning_can_manage_pathway(assessment.pathway_id)
    )
  );

CREATE POLICY assessment_question_criteria_select
  ON public.assessment_question_marking_criteria
  FOR SELECT TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.assessment_questions AS question
      JOIN public.assessment_versions AS version
        ON version.id = question.assessment_version_id
      JOIN public.assessments AS assessment
        ON assessment.id = version.assessment_id
      WHERE question.id = question_id
        AND public.learning_can_view_pathway(assessment.pathway_id)
    )
  );

CREATE POLICY assessment_question_criteria_insert
  ON public.assessment_question_marking_criteria
  FOR INSERT TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1
      FROM public.assessment_questions AS question
      JOIN public.assessment_versions AS version
        ON version.id = question.assessment_version_id
      JOIN public.assessments AS assessment
        ON assessment.id = version.assessment_id
      WHERE question.id = question_id
        AND public.learning_can_manage_pathway(assessment.pathway_id)
    )
  );

CREATE POLICY assessment_question_criteria_update
  ON public.assessment_question_marking_criteria
  FOR UPDATE TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.assessment_questions AS question
      JOIN public.assessment_versions AS version
        ON version.id = question.assessment_version_id
      JOIN public.assessments AS assessment
        ON assessment.id = version.assessment_id
      WHERE question.id = question_id
        AND public.learning_can_manage_pathway(assessment.pathway_id)
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1
      FROM public.assessment_questions AS question
      JOIN public.assessment_versions AS version
        ON version.id = question.assessment_version_id
      JOIN public.assessments AS assessment
        ON assessment.id = version.assessment_id
      WHERE question.id = question_id
        AND public.learning_can_manage_pathway(assessment.pathway_id)
    )
  );

CREATE POLICY assessment_question_criteria_delete
  ON public.assessment_question_marking_criteria
  FOR DELETE TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.assessment_questions AS question
      JOIN public.assessment_versions AS version
        ON version.id = question.assessment_version_id
      JOIN public.assessments AS assessment
        ON assessment.id = version.assessment_id
      WHERE question.id = question_id
        AND public.learning_can_manage_pathway(assessment.pathway_id)
    )
  );

CREATE POLICY assessment_practical_criteria_select
  ON public.assessment_practical_task_marking_criteria
  FOR SELECT TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.assessment_practical_tasks AS task
      JOIN public.assessments AS assessment
        ON assessment.id = (
          SELECT version.assessment_id
          FROM public.assessment_versions AS version
          WHERE version.id = task.assessment_version_id
        )
      WHERE task.id = practical_task_id
        AND public.learning_can_view_pathway(assessment.pathway_id)
    )
  );

CREATE POLICY assessment_practical_criteria_insert
  ON public.assessment_practical_task_marking_criteria
  FOR INSERT TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1
      FROM public.assessment_practical_tasks AS task
      JOIN public.assessments AS assessment
        ON assessment.id = (
          SELECT version.assessment_id
          FROM public.assessment_versions AS version
          WHERE version.id = task.assessment_version_id
        )
      WHERE task.id = practical_task_id
        AND public.learning_can_manage_pathway(assessment.pathway_id)
    )
  );

CREATE POLICY assessment_practical_criteria_update
  ON public.assessment_practical_task_marking_criteria
  FOR UPDATE TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.assessment_practical_tasks AS task
      JOIN public.assessments AS assessment
        ON assessment.id = (
          SELECT version.assessment_id
          FROM public.assessment_versions AS version
          WHERE version.id = task.assessment_version_id
        )
      WHERE task.id = practical_task_id
        AND public.learning_can_manage_pathway(assessment.pathway_id)
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1
      FROM public.assessment_practical_tasks AS task
      JOIN public.assessments AS assessment
        ON assessment.id = (
          SELECT version.assessment_id
          FROM public.assessment_versions AS version
          WHERE version.id = task.assessment_version_id
        )
      WHERE task.id = practical_task_id
        AND public.learning_can_manage_pathway(assessment.pathway_id)
    )
  );

CREATE POLICY assessment_practical_criteria_delete
  ON public.assessment_practical_task_marking_criteria
  FOR DELETE TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.assessment_practical_tasks AS task
      JOIN public.assessments AS assessment
        ON assessment.id = (
          SELECT version.assessment_id
          FROM public.assessment_versions AS version
          WHERE version.id = task.assessment_version_id
        )
      WHERE task.id = practical_task_id
        AND public.learning_can_manage_pathway(assessment.pathway_id)
    )
  );

-- ---------------------------------------------------------------------------
-- 10. Corrected visibility and publication access policies
-- ---------------------------------------------------------------------------
-- PostgreSQL combines permissive policies with OR. Replace the original
-- SELECT policies rather than adding broader or competing policies.

DROP POLICY assessments_select ON public.assessments;
CREATE POLICY assessments_select
  ON public.assessments
  FOR SELECT TO authenticated
  USING (
    public.learning_can_view_pathway(pathway_id)
    AND (
      status <> 'DRAFT'::public.assessment_status
      OR public.learning_can_manage_pathway(pathway_id)
    )
  );

DROP POLICY assessment_versions_select ON public.assessment_versions;
CREATE POLICY assessment_versions_select
  ON public.assessment_versions
  FOR SELECT TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.assessments AS assessment
      WHERE assessment.id = assessment_versions.assessment_id
        AND public.learning_can_view_pathway(assessment.pathway_id)
        AND (
          assessment_versions.status <> 'DRAFT'::public.assessment_version_status
          OR public.learning_can_manage_pathway(assessment.pathway_id)
        )
    )
  );

DROP POLICY assessment_versions_update ON public.assessment_versions;
CREATE POLICY assessment_versions_update
  ON public.assessment_versions
  FOR UPDATE TO authenticated
  USING (
    status = 'DRAFT'::public.assessment_version_status
    AND EXISTS (
      SELECT 1
      FROM public.assessments AS assessment
      WHERE assessment.id = assessment_versions.assessment_id
        AND public.learning_can_manage_pathway(assessment.pathway_id)
    )
  )
  WITH CHECK (
    status = 'DRAFT'::public.assessment_version_status
    AND EXISTS (
      SELECT 1
      FROM public.assessments AS assessment
      WHERE assessment.id = assessment_versions.assessment_id
        AND public.learning_can_manage_pathway(assessment.pathway_id)
    )
  );

DROP POLICY assessment_questions_select ON public.assessment_questions;
CREATE POLICY assessment_questions_select
  ON public.assessment_questions
  FOR SELECT TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.assessment_versions AS version
      JOIN public.assessments AS assessment
        ON assessment.id = version.assessment_id
      WHERE version.id = assessment_questions.assessment_version_id
        AND public.learning_can_view_pathway(assessment.pathway_id)
        AND (
          version.status <> 'DRAFT'::public.assessment_version_status
          OR public.learning_can_manage_pathway(assessment.pathway_id)
        )
    )
  );

DROP POLICY assessment_question_options_select
  ON public.assessment_question_options;
CREATE POLICY assessment_question_options_select
  ON public.assessment_question_options
  FOR SELECT TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.assessment_questions AS question
      JOIN public.assessment_versions AS version
        ON version.id = question.assessment_version_id
      JOIN public.assessments AS assessment
        ON assessment.id = version.assessment_id
      WHERE question.id = assessment_question_options.question_id
        AND public.learning_can_view_pathway(assessment.pathway_id)
        AND (
          version.status <> 'DRAFT'::public.assessment_version_status
          OR public.learning_can_manage_pathway(assessment.pathway_id)
        )
    )
  );

DROP POLICY assessment_practical_tasks_select
  ON public.assessment_practical_tasks;
CREATE POLICY assessment_practical_tasks_select
  ON public.assessment_practical_tasks
  FOR SELECT TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.assessment_versions AS version
      JOIN public.assessments AS assessment
        ON assessment.id = version.assessment_id
      WHERE version.id = assessment_practical_tasks.assessment_version_id
        AND public.learning_can_view_pathway(assessment.pathway_id)
        AND (
          version.status <> 'DRAFT'::public.assessment_version_status
          OR public.learning_can_manage_pathway(assessment.pathway_id)
        )
    )
  );

DROP POLICY assessment_question_criteria_select
  ON public.assessment_question_marking_criteria;
CREATE POLICY assessment_question_criteria_select
  ON public.assessment_question_marking_criteria
  FOR SELECT TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.assessment_questions AS question
      JOIN public.assessment_versions AS version
        ON version.id = question.assessment_version_id
      JOIN public.assessments AS assessment
        ON assessment.id = version.assessment_id
      WHERE question.id =
            assessment_question_marking_criteria.question_id
        AND public.learning_can_view_pathway(assessment.pathway_id)
        AND (
          version.status <> 'DRAFT'::public.assessment_version_status
          OR public.learning_can_manage_pathway(assessment.pathway_id)
        )
    )
  );

DROP POLICY assessment_practical_criteria_select
  ON public.assessment_practical_task_marking_criteria;
CREATE POLICY assessment_practical_criteria_select
  ON public.assessment_practical_task_marking_criteria
  FOR SELECT TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.assessment_practical_tasks AS task
      JOIN public.assessment_versions AS version
        ON version.id = task.assessment_version_id
      JOIN public.assessments AS assessment
        ON assessment.id = version.assessment_id
      WHERE task.id =
            assessment_practical_task_marking_criteria.practical_task_id
        AND public.learning_can_view_pathway(assessment.pathway_id)
        AND (
          version.status <> 'DRAFT'::public.assessment_version_status
          OR public.learning_can_manage_pathway(assessment.pathway_id)
        )
    )
  );

-- Answer-key tables intentionally have no authenticated policies or grants.
-- RLS is enabled, so authenticated client queries cannot read or alter them.

-- ---------------------------------------------------------------------------
-- Final learner visibility rules
-- ---------------------------------------------------------------------------
-- Managers can inspect all versions in their pathways. Other pathway viewers
-- can access only the current published version of an active assessment.
-- Historical-attempt access will be added with the attempts schema.

CREATE OR REPLACE FUNCTION public.assessment_version_is_visible(
  p_version_id uuid
)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $function$
  SELECT EXISTS (
    SELECT 1
    FROM public.assessment_versions AS version
    JOIN public.assessments AS assessment
      ON assessment.id = version.assessment_id
    WHERE version.id = p_version_id
      AND (
        public.learning_can_manage_pathway(assessment.pathway_id)
        OR (
          version.status = 'PUBLISHED'::public.assessment_version_status
          AND assessment.status = 'ACTIVE'::public.assessment_status
          AND assessment.current_published_version_id = version.id
          AND public.learning_can_view_pathway(assessment.pathway_id)
        )
      )
  );
$function$;

REVOKE ALL ON FUNCTION
  public.assessment_version_is_visible(uuid)
  FROM PUBLIC, anon, authenticated, service_role;

GRANT EXECUTE ON FUNCTION
  public.assessment_version_is_visible(uuid)
  TO authenticated;

DROP POLICY assessments_select ON public.assessments;
CREATE POLICY assessments_select
  ON public.assessments
  FOR SELECT TO authenticated
  USING (
    public.learning_can_manage_pathway(pathway_id)
    OR (
      status = 'ACTIVE'::public.assessment_status
      AND current_published_version_id IS NOT NULL
      AND public.learning_can_view_pathway(pathway_id)
    )
  );

DROP POLICY assessment_versions_select ON public.assessment_versions;
CREATE POLICY assessment_versions_select
  ON public.assessment_versions
  FOR SELECT TO authenticated
  USING (
    public.assessment_version_is_visible(id)
  );

DROP POLICY assessment_questions_select ON public.assessment_questions;
CREATE POLICY assessment_questions_select
  ON public.assessment_questions
  FOR SELECT TO authenticated
  USING (
    public.assessment_version_is_visible(assessment_version_id)
  );

DROP POLICY assessment_question_options_select
  ON public.assessment_question_options;
CREATE POLICY assessment_question_options_select
  ON public.assessment_question_options
  FOR SELECT TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.assessment_questions AS question
      WHERE question.id = assessment_question_options.question_id
        AND public.assessment_version_is_visible(
          question.assessment_version_id
        )
    )
  );

DROP POLICY assessment_practical_tasks_select
  ON public.assessment_practical_tasks;
CREATE POLICY assessment_practical_tasks_select
  ON public.assessment_practical_tasks
  FOR SELECT TO authenticated
  USING (
    public.assessment_version_is_visible(assessment_version_id)
  );

DROP POLICY assessment_question_criteria_select
  ON public.assessment_question_marking_criteria;
CREATE POLICY assessment_question_criteria_select
  ON public.assessment_question_marking_criteria
  FOR SELECT TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.assessment_questions AS question
      WHERE question.id =
            assessment_question_marking_criteria.question_id
        AND public.assessment_version_is_visible(
          question.assessment_version_id
        )
    )
  );

DROP POLICY assessment_practical_criteria_select
  ON public.assessment_practical_task_marking_criteria;
CREATE POLICY assessment_practical_criteria_select
  ON public.assessment_practical_task_marking_criteria
  FOR SELECT TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.assessment_practical_tasks AS task
      WHERE task.id =
            assessment_practical_task_marking_criteria.practical_task_id
        AND public.assessment_version_is_visible(
          task.assessment_version_id
        )
    )
  );

-- ============================================================================
-- End of Stage 6 Migration 1
-- ============================================================================
