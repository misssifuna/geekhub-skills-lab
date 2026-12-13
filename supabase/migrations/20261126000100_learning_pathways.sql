-- ============================================================================
-- GeekHub Skills Lab: Stage 4 — Learning Pathways and Competencies
-- ============================================================================
-- Creates the learning-content, enrolment, progress and competency schema.
-- Does not modify existing identity, role or department management.
-- Does not award competencies automatically from lesson completion.
-- ============================================================================

-- ---------------------------------------------------------------------------
-- 1. Learning domain types
-- ---------------------------------------------------------------------------

CREATE TYPE public.learning_pathway_type AS ENUM (
  'SHARED',
  'DEPARTMENTAL',
  'SPECIALITY'
);

CREATE TYPE public.learning_pathway_status AS ENUM (
  'DRAFT',
  'PUBLISHED',
  'ARCHIVED'
);

CREATE TYPE public.learning_enrolment_status AS ENUM (
  'ACTIVE',
  'COMPLETED',
  'WITHDRAWN'
);

CREATE TYPE public.learning_enrolment_method AS ENUM (
  'SELF',
  'ASSIGNED'
);

CREATE TYPE public.lesson_progress_status AS ENUM (
  'IN_PROGRESS',
  'COMPLETED'
);

CREATE TYPE public.competency_review_status AS ENUM (
  'PENDING',
  'ACHIEVED',
  'NOT_YET_DEMONSTRATED',
  'REVOKED'
);

-- ---------------------------------------------------------------------------
-- 2. Learning pathways
-- ---------------------------------------------------------------------------

CREATE TABLE public.learning_pathways (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  title text NOT NULL,
  slug text NOT NULL UNIQUE,
  description text,
  pathway_type public.learning_pathway_type NOT NULL,
  status public.learning_pathway_status NOT NULL DEFAULT 'DRAFT',
  created_by uuid REFERENCES public.profiles(id) ON DELETE SET NULL,
  published_at timestamptz,
  archived_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),

  CONSTRAINT learning_pathways_title_not_blank
    CHECK (length(trim(title)) > 0),

  CONSTRAINT learning_pathways_slug_not_blank
    CHECK (length(trim(slug)) > 0),

  CONSTRAINT learning_pathways_lifecycle_dates
    CHECK (
      (status <> 'PUBLISHED' OR published_at IS NOT NULL)
      AND
      (status <> 'ARCHIVED' OR archived_at IS NOT NULL)
    )
);

CREATE INDEX learning_pathways_status_type_idx
  ON public.learning_pathways(status, pathway_type);

-- ---------------------------------------------------------------------------
-- 3. Pathway-to-department associations
-- ---------------------------------------------------------------------------

CREATE TABLE public.pathway_departments (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  pathway_id uuid NOT NULL
    REFERENCES public.learning_pathways(id) ON DELETE CASCADE,
  department_id uuid NOT NULL
    REFERENCES public.departments(id) ON DELETE RESTRICT,
  added_by uuid REFERENCES public.profiles(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now(),

  CONSTRAINT pathway_departments_unique
    UNIQUE (pathway_id, department_id)
);

CREATE INDEX pathway_departments_department_idx
  ON public.pathway_departments(department_id);

-- ---------------------------------------------------------------------------
-- 4. Learning modules
-- ---------------------------------------------------------------------------

CREATE TABLE public.learning_modules (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  pathway_id uuid NOT NULL
    REFERENCES public.learning_pathways(id) ON DELETE CASCADE,
  title text NOT NULL,
  summary text,
  position integer NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),

  CONSTRAINT learning_modules_title_not_blank
    CHECK (length(trim(title)) > 0),

  CONSTRAINT learning_modules_position_positive
    CHECK (position > 0),

  CONSTRAINT learning_modules_pathway_position_unique
    UNIQUE (pathway_id, position)
);

-- ---------------------------------------------------------------------------
-- 5. Individual learning lessons
-- ---------------------------------------------------------------------------

CREATE TABLE public.learning_lessons (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  module_id uuid NOT NULL
    REFERENCES public.learning_modules(id) ON DELETE CASCADE,
  title text NOT NULL,
  summary text,
  content_markdown text,
  learning_objectives text[] NOT NULL DEFAULT '{}',
  duration_minutes integer,
  position integer NOT NULL,
  is_required boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),

  CONSTRAINT learning_lessons_title_not_blank
    CHECK (length(trim(title)) > 0),

  CONSTRAINT learning_lessons_position_positive
    CHECK (position > 0),

  CONSTRAINT learning_lessons_duration_positive
    CHECK (duration_minutes IS NULL OR duration_minutes > 0),

  CONSTRAINT learning_lessons_module_position_unique
    UNIQUE (module_id, position)
);

-- ---------------------------------------------------------------------------
-- 6. Competency catalogue
-- ---------------------------------------------------------------------------

CREATE TABLE public.competencies (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  slug text NOT NULL UNIQUE,
  description text,
  evidence_guidance text,
  created_by uuid REFERENCES public.profiles(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),

  CONSTRAINT competencies_name_not_blank
    CHECK (length(trim(name)) > 0),

  CONSTRAINT competencies_slug_not_blank
    CHECK (length(trim(slug)) > 0)
);

-- ---------------------------------------------------------------------------
-- 7. Module-to-competency mapping
-- ---------------------------------------------------------------------------

CREATE TABLE public.module_competencies (
  module_id uuid NOT NULL
    REFERENCES public.learning_modules(id) ON DELETE CASCADE,
  competency_id uuid NOT NULL
    REFERENCES public.competencies(id) ON DELETE RESTRICT,
  created_at timestamptz NOT NULL DEFAULT now(),

  PRIMARY KEY (module_id, competency_id)
);

CREATE INDEX module_competencies_competency_idx
  ON public.module_competencies(competency_id);

-- ---------------------------------------------------------------------------
-- 8. Learner pathway enrolments
-- ---------------------------------------------------------------------------

CREATE TABLE public.pathway_enrolments (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  pathway_id uuid NOT NULL
    REFERENCES public.learning_pathways(id) ON DELETE RESTRICT,
  learner_id uuid NOT NULL
    REFERENCES public.profiles(id) ON DELETE RESTRICT,
  enrolment_method public.learning_enrolment_method NOT NULL,
  status public.learning_enrolment_status NOT NULL DEFAULT 'ACTIVE',
  assigned_by uuid REFERENCES public.profiles(id) ON DELETE RESTRICT,
  enrolled_at timestamptz NOT NULL DEFAULT now(),
  completed_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),

  CONSTRAINT pathway_enrolments_assignment_source
    CHECK (
      (enrolment_method = 'SELF' AND assigned_by IS NULL)
      OR
      (enrolment_method = 'ASSIGNED' AND assigned_by IS NOT NULL)
    ),

  CONSTRAINT pathway_enrolments_completion_date
    CHECK (
      (status = 'COMPLETED' AND completed_at IS NOT NULL)
      OR
      (status <> 'COMPLETED' AND completed_at IS NULL)
    )
);

-- Allow historical enrolments while preventing duplicate active enrolments.
CREATE UNIQUE INDEX pathway_enrolments_one_active_per_learner
  ON public.pathway_enrolments(pathway_id, learner_id)
  WHERE status = 'ACTIVE';

CREATE INDEX pathway_enrolments_learner_idx
  ON public.pathway_enrolments(learner_id);

CREATE INDEX pathway_enrolments_pathway_status_idx
  ON public.pathway_enrolments(pathway_id, status);

-- ---------------------------------------------------------------------------
-- 9. Learner lesson progress
-- ---------------------------------------------------------------------------

CREATE TABLE public.learner_lesson_progress (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  learner_id uuid NOT NULL
    REFERENCES public.profiles(id) ON DELETE RESTRICT,
  lesson_id uuid NOT NULL
    REFERENCES public.learning_lessons(id) ON DELETE RESTRICT,
  status public.lesson_progress_status NOT NULL DEFAULT 'IN_PROGRESS',
  started_at timestamptz NOT NULL DEFAULT now(),
  completed_at timestamptz,
  last_accessed_at timestamptz NOT NULL DEFAULT now(),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),

  CONSTRAINT learner_lesson_progress_unique
    UNIQUE (learner_id, lesson_id),

  CONSTRAINT learner_lesson_progress_completion_date
    CHECK (
      (status = 'COMPLETED' AND completed_at IS NOT NULL)
      OR
      (status = 'IN_PROGRESS' AND completed_at IS NULL)
    )
);

CREATE INDEX learner_lesson_progress_lesson_idx
  ON public.learner_lesson_progress(lesson_id);

CREATE INDEX learner_lesson_progress_learner_status_idx
  ON public.learner_lesson_progress(learner_id, status);

-- ---------------------------------------------------------------------------
-- 10. Competency achievement and review records
-- ---------------------------------------------------------------------------

CREATE TABLE public.competency_achievements (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  learner_id uuid NOT NULL
    REFERENCES public.profiles(id) ON DELETE RESTRICT,
  competency_id uuid NOT NULL
    REFERENCES public.competencies(id) ON DELETE RESTRICT,
  module_id uuid
    REFERENCES public.learning_modules(id) ON DELETE RESTRICT,
  review_status public.competency_review_status NOT NULL DEFAULT 'PENDING',
  evidence_description text,
  evidence_reference text,
  reviewed_by uuid REFERENCES public.profiles(id) ON DELETE RESTRICT,
  reviewer_notes text,
  reviewed_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),

  CONSTRAINT competency_achievements_review_metadata
    CHECK (
      (
        review_status = 'PENDING'
        AND reviewed_by IS NULL
        AND reviewed_at IS NULL
      )
      OR
      (
        review_status <> 'PENDING'
        AND reviewed_by IS NOT NULL
        AND reviewed_at IS NOT NULL
      )
    )
);

CREATE INDEX competency_achievements_learner_idx
  ON public.competency_achievements(learner_id);

CREATE INDEX competency_achievements_competency_status_idx
  ON public.competency_achievements(competency_id, review_status);

CREATE INDEX competency_achievements_reviewer_idx
  ON public.competency_achievements(reviewed_by);

-- ============================================================================
-- End of initial Stage 4 schema section.
-- RLS, authorization, lifecycle enforcement and triggers follow after review.
-- ============================================================================

-- ============================================================================
-- 11. Pathway lifecycle and department-association enforcement
-- ============================================================================

-- Pathways must be created as drafts and follow controlled lifecycle
-- transitions. Publication and archive timestamps are assigned by the
-- database rather than trusted to client-supplied values.

CREATE OR REPLACE FUNCTION public.enforce_learning_pathway_lifecycle()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_department_count integer;
BEGIN
  IF TG_OP = 'INSERT' THEN
    IF NEW.status <> 'DRAFT'
       OR NEW.published_at IS NOT NULL
       OR NEW.archived_at IS NOT NULL THEN
      RAISE EXCEPTION 'New learning pathways must begin as DRAFT';
    END IF;

    RETURN NEW;
  END IF;

  IF OLD.status = 'ARCHIVED' AND NEW.status <> 'ARCHIVED' THEN
    RAISE EXCEPTION 'Archived pathways cannot be reopened';
  END IF;

  IF OLD.status = 'PUBLISHED' AND NEW.status = 'DRAFT' THEN
    RAISE EXCEPTION 'Published pathways cannot return to DRAFT';
  END IF;

  IF NEW.pathway_type IS DISTINCT FROM OLD.pathway_type
     AND EXISTS (
       SELECT 1
       FROM public.pathway_departments
       WHERE pathway_id = OLD.id
     ) THEN
    RAISE EXCEPTION
      'Remove all department associations before changing pathway type';
  END IF;

  IF OLD.status <> 'DRAFT'
     AND NEW.pathway_type IS DISTINCT FROM OLD.pathway_type THEN
    RAISE EXCEPTION 'Pathway type cannot change after publication';
  END IF;

  IF NEW.status = 'PUBLISHED' AND OLD.status = 'DRAFT' THEN
    IF NEW.pathway_type IN ('DEPARTMENTAL', 'SPECIALITY') THEN
      SELECT count(*)
      INTO v_department_count
      FROM public.pathway_departments
      WHERE pathway_id = NEW.id;

      IF NEW.pathway_type = 'DEPARTMENTAL'
         AND v_department_count = 0 THEN
        RAISE EXCEPTION
          'A departmental pathway needs at least one department before publication';
      END IF;

      IF NEW.pathway_type = 'SPECIALITY'
         AND v_department_count <> 1 THEN
        RAISE EXCEPTION
          'A speciality pathway must have exactly one owning department before publication';
      END IF;

      IF EXISTS (
        SELECT 1
        FROM public.pathway_departments AS association
        JOIN public.departments AS department
          ON department.id = association.department_id
        WHERE association.pathway_id = NEW.id
          AND department.is_active IS NOT TRUE
      ) THEN
        RAISE EXCEPTION
          'All associated departments must be active before publication';
      END IF;
    END IF;

    IF NEW.pathway_type = 'SHARED' AND EXISTS (
      SELECT 1
      FROM public.pathway_departments
      WHERE pathway_id = NEW.id
    ) THEN
      RAISE EXCEPTION
        'Shared pathways cannot have department associations';
    END IF;

    NEW.published_at := now();
    NEW.archived_at := NULL;

  ELSIF NEW.status = 'ARCHIVED' AND OLD.status <> 'ARCHIVED' THEN
    NEW.published_at := OLD.published_at;
    NEW.archived_at := now();

  ELSE
    NEW.published_at := OLD.published_at;
    NEW.archived_at := OLD.archived_at;
  END IF;

  RETURN NEW;
END;
$$;

CREATE TRIGGER learning_pathways_lifecycle_guard
BEFORE INSERT OR UPDATE ON public.learning_pathways
FOR EACH ROW
EXECUTE FUNCTION public.enforce_learning_pathway_lifecycle();


-- Department associations may only be created, changed or removed while
-- the pathway is a draft. This prevents published audiences changing silently.

CREATE OR REPLACE FUNCTION public.enforce_pathway_department_scope()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_pathway_id uuid;
  v_pathway_type public.learning_pathway_type;
  v_pathway_status public.learning_pathway_status;
  v_department_active boolean;
BEGIN
  IF TG_OP = 'DELETE' THEN
    v_pathway_id := OLD.pathway_id;
  ELSE
    v_pathway_id := NEW.pathway_id;
  END IF;

  IF TG_OP = 'UPDATE'
     AND NEW.pathway_id IS DISTINCT FROM OLD.pathway_id THEN
    RAISE EXCEPTION 'A department association cannot be moved between pathways';
  END IF;

  SELECT pathway_type, status
  INTO v_pathway_type, v_pathway_status
  FROM public.learning_pathways
  WHERE id = v_pathway_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Learning pathway does not exist';
  END IF;

  IF v_pathway_type = 'SHARED' THEN
    RAISE EXCEPTION
      'Shared pathways cannot have department associations';
  END IF;

  IF v_pathway_type = 'SPECIALITY' AND TG_OP <> 'DELETE' THEN
    IF TG_OP = 'INSERT' THEN
      IF EXISTS (
        SELECT 1
        FROM public.pathway_departments
        WHERE pathway_id = v_pathway_id
      ) THEN
        RAISE EXCEPTION
          'A speciality pathway can have only one owning department';
      END IF;
    ELSE
      IF EXISTS (
        SELECT 1
        FROM public.pathway_departments
        WHERE pathway_id = v_pathway_id
          AND id <> OLD.id
      ) THEN
        RAISE EXCEPTION
          'A speciality pathway can have only one owning department';
      END IF;
    END IF;
  END IF;

  IF v_pathway_status <> 'DRAFT' THEN
    RAISE EXCEPTION
      'Department associations can only change while a pathway is DRAFT';
  END IF;

  IF TG_OP = 'DELETE' THEN
    RETURN OLD;
  END IF;

  SELECT is_active
  INTO v_department_active
  FROM public.departments
  WHERE id = NEW.department_id;

  IF NOT FOUND OR v_department_active IS DISTINCT FROM true THEN
    RAISE EXCEPTION
      'A pathway can only be associated with an active department';
  END IF;

  RETURN NEW;
END;
$$;

CREATE TRIGGER pathway_departments_scope_guard
BEFORE INSERT OR UPDATE OR DELETE ON public.pathway_departments
FOR EACH ROW
EXECUTE FUNCTION public.enforce_pathway_department_scope();


-- These trigger functions are invoked by their triggers, not directly by
-- application clients.

REVOKE ALL ON FUNCTION public.enforce_learning_pathway_lifecycle()
  FROM PUBLIC, anon, authenticated, service_role;

REVOKE ALL ON FUNCTION public.enforce_pathway_department_scope()
  FROM PUBLIC, anon, authenticated, service_role;



-- ============================================================================
-- 12. Learning authorisation helpers
-- ============================================================================
-- These SECURITY DEFINER helpers centralise permission checks for RLS
-- policies and RPCs. All referenced objects are schema-qualified.

CREATE OR REPLACE FUNCTION public.learning_member_is_active(
  p_member_id uuid
)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $function$
  SELECT EXISTS (
    SELECT 1
    FROM public.profiles AS profile
    WHERE profile.id = p_member_id
      AND profile.status = 'ACTIVE'::public.member_status
  );
$function$;


CREATE OR REPLACE FUNCTION public.learning_has_global_role(
  p_member_id uuid,
  p_role public.app_role
)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $function$
  SELECT
    public.learning_member_is_active(p_member_id)
    AND EXISTS (
      SELECT 1
      FROM public.role_assignments AS assignment
      WHERE assignment.member_id = p_member_id
        AND assignment.role = p_role
        AND assignment.department_id IS NULL
    );
$function$;


CREATE OR REPLACE FUNCTION public.learning_has_department_role(
  p_member_id uuid,
  p_department_id uuid,
  p_role public.app_role
)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $function$
  SELECT
    public.learning_member_is_active(p_member_id)
    AND EXISTS (
      SELECT 1
      FROM public.role_assignments AS assignment
      JOIN public.member_departments AS membership
        ON membership.member_id = assignment.member_id
       AND membership.department_id = assignment.department_id
      JOIN public.departments AS department
        ON department.id = membership.department_id
      WHERE assignment.member_id = p_member_id
        AND assignment.department_id = p_department_id
        AND assignment.role = p_role
        AND department.is_active = true
    );
$function$;


CREATE OR REPLACE FUNCTION public.learning_is_eligible_learner(
  p_member_id uuid
)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $function$
  SELECT
    public.learning_has_global_role(
      p_member_id,
      'LEARNER'::public.app_role
    )
    OR EXISTS (
      SELECT 1
      FROM public.role_assignments AS assignment
      JOIN public.member_departments AS membership
        ON membership.member_id = assignment.member_id
       AND membership.department_id = assignment.department_id
      JOIN public.departments AS department
        ON department.id = membership.department_id
      WHERE assignment.member_id = p_member_id
        AND assignment.role = 'LEARNER'::public.app_role
        AND department.is_active = true
        AND public.learning_member_is_active(p_member_id)
    );
$function$;


CREATE OR REPLACE FUNCTION public.learning_can_view_pathway(
  p_pathway_id uuid
)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $function$
  SELECT
    (SELECT auth.uid()) IS NOT NULL
    AND public.learning_member_is_active((SELECT auth.uid()))
    AND EXISTS (
      SELECT 1
      FROM public.learning_pathways AS pathway
      WHERE pathway.id = p_pathway_id
        AND (
          public.learning_has_global_role(
            (SELECT auth.uid()),
            'ADMIN'::public.app_role
          )
          OR public.learning_has_global_role(
            (SELECT auth.uid()),
            'TRAINER'::public.app_role
          )
          OR public.learning_has_global_role(
            (SELECT auth.uid()),
            'SUPERVISOR'::public.app_role
          )
          OR EXISTS (
            SELECT 1
            FROM public.pathway_departments AS association
            WHERE association.pathway_id = pathway.id
              AND (
                public.learning_has_department_role(
                  (SELECT auth.uid()),
                  association.department_id,
                  'TRAINER'::public.app_role
                )
                OR public.learning_has_department_role(
                  (SELECT auth.uid()),
                  association.department_id,
                  'SUPERVISOR'::public.app_role
                )
              )
          )
          OR (
            public.learning_is_eligible_learner((SELECT auth.uid()))
            AND (
              (
                pathway.pathway_type = 'SHARED'::public.learning_pathway_type
                AND (
                  pathway.status = 'PUBLISHED'::public.learning_pathway_status
                  OR EXISTS (
                    SELECT 1
                    FROM public.pathway_enrolments AS enrolment
                    WHERE enrolment.pathway_id = pathway.id
                      AND enrolment.learner_id = (SELECT auth.uid())
                  )
                )
              )
              OR (
                pathway.pathway_type = 'DEPARTMENTAL'::public.learning_pathway_type
                AND EXISTS (
                  SELECT 1
                  FROM public.pathway_departments AS association
                  WHERE association.pathway_id = pathway.id
                    AND public.learning_has_department_role(
                      (SELECT auth.uid()),
                      association.department_id,
                      'LEARNER'::public.app_role
                    )
                )
                AND (
                  pathway.status = 'PUBLISHED'::public.learning_pathway_status
                  OR EXISTS (
                    SELECT 1
                    FROM public.pathway_enrolments AS enrolment
                    WHERE enrolment.pathway_id = pathway.id
                      AND enrolment.learner_id = (SELECT auth.uid())
                  )
                )
              )
              OR (
                pathway.pathway_type = 'SPECIALITY'::public.learning_pathway_type
                AND EXISTS (
                  SELECT 1
                  FROM public.pathway_enrolments AS enrolment
                  WHERE enrolment.pathway_id = pathway.id
                    AND enrolment.learner_id = (SELECT auth.uid())
                )
              )
            )
          )
        )
    );
$function$;


CREATE OR REPLACE FUNCTION public.learning_can_manage_pathway(
  p_pathway_id uuid
)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $function$
  SELECT
    (SELECT auth.uid()) IS NOT NULL
    AND public.learning_member_is_active((SELECT auth.uid()))
    AND (
      public.learning_has_global_role(
        (SELECT auth.uid()),
        'ADMIN'::public.app_role
      )
      OR public.learning_has_global_role(
        (SELECT auth.uid()),
        'TRAINER'::public.app_role
      )
      OR EXISTS (
        SELECT 1
        FROM public.learning_pathways AS pathway
        JOIN public.pathway_departments AS association
          ON association.pathway_id = pathway.id
        WHERE pathway.id = p_pathway_id
          AND pathway.pathway_type IN (
            'DEPARTMENTAL'::public.learning_pathway_type,
            'SPECIALITY'::public.learning_pathway_type
          )
          AND public.learning_has_department_role(
            (SELECT auth.uid()),
            association.department_id,
            'TRAINER'::public.app_role
          )
      )
    );
$function$;


CREATE OR REPLACE FUNCTION public.learning_can_review_pathway_learner(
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
    (SELECT auth.uid()) IS NOT NULL
    AND public.learning_member_is_active((SELECT auth.uid()))
    AND public.learning_member_is_active(p_learner_id)
    AND EXISTS (
      SELECT 1
      FROM public.pathway_enrolments AS enrolment
      WHERE enrolment.pathway_id = p_pathway_id
        AND enrolment.learner_id = p_learner_id
    )
    AND (
      public.learning_has_global_role(
        (SELECT auth.uid()),
        'ADMIN'::public.app_role
      )
      OR public.learning_has_global_role(
        (SELECT auth.uid()),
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
            (SELECT auth.uid()),
            association.department_id,
            'TRAINER'::public.app_role
          )
      )
    );
$function$;


-- Policy helpers are callable by authenticated users but not anonymous users.
REVOKE ALL ON FUNCTION public.learning_member_is_active(uuid)
  FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.learning_member_is_active(uuid)
  TO authenticated;

REVOKE ALL ON FUNCTION public.learning_has_global_role(uuid, public.app_role)
  FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.learning_has_global_role(uuid, public.app_role)
  TO authenticated;

REVOKE ALL ON FUNCTION public.learning_has_department_role(uuid, uuid, public.app_role)
  FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.learning_has_department_role(uuid, uuid, public.app_role)
  TO authenticated;

REVOKE ALL ON FUNCTION public.learning_is_eligible_learner(uuid)
  FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.learning_is_eligible_learner(uuid)
  TO authenticated;

REVOKE ALL ON FUNCTION public.learning_can_view_pathway(uuid)
  FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.learning_can_view_pathway(uuid)
  TO authenticated;

REVOKE ALL ON FUNCTION public.learning_can_manage_pathway(uuid)
  FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.learning_can_manage_pathway(uuid)
  TO authenticated;

REVOKE ALL ON FUNCTION public.learning_can_review_pathway_learner(uuid, uuid)
  FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.learning_can_review_pathway_learner(uuid, uuid)
  TO authenticated;


-- Verify whether the current member may view a learner's records
-- within a particular pathway.
CREATE OR REPLACE FUNCTION public.learning_can_view_pathway_learner(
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
    (SELECT auth.uid()) IS NOT NULL
    AND public.learning_member_is_active((SELECT auth.uid()))
    AND public.learning_member_is_active(p_learner_id)
    AND EXISTS (
      SELECT 1
      FROM public.pathway_enrolments AS enrolment
      WHERE enrolment.pathway_id = p_pathway_id
        AND enrolment.learner_id = p_learner_id
    )
    AND (
      (
        (SELECT auth.uid()) = p_learner_id
        AND public.learning_is_eligible_learner(p_learner_id)
        AND public.learning_can_view_pathway(p_pathway_id)
      )
      OR public.learning_has_global_role(
        (SELECT auth.uid()),
        'ADMIN'::public.app_role
      )
      OR public.learning_has_global_role(
        (SELECT auth.uid()),
        'TRAINER'::public.app_role
      )
      OR public.learning_has_global_role(
        (SELECT auth.uid()),
        'SUPERVISOR'::public.app_role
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
          AND (
            public.learning_has_department_role(
              (SELECT auth.uid()),
              association.department_id,
              'TRAINER'::public.app_role
            )
            OR public.learning_has_department_role(
              (SELECT auth.uid()),
              association.department_id,
              'SUPERVISOR'::public.app_role
            )
          )
      )
    );
$function$;

REVOKE ALL ON FUNCTION public.learning_can_view_pathway_learner(uuid, uuid)
  FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.learning_can_view_pathway_learner(uuid, uuid)
  TO authenticated;

-- ---------------------------------------------------------------------------
-- Enrolment integrity and lifecycle protection
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.enforce_pathway_enrolment_integrity()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_pathway_type public.learning_pathway_type;
  v_pathway_status public.learning_pathway_status;
BEGIN
  IF TG_OP = 'INSERT' THEN
    -- Lock the pathway to prevent enrolment racing with publication changes.
    SELECT pathway.pathway_type, pathway.status
    INTO v_pathway_type, v_pathway_status
    FROM public.learning_pathways AS pathway
    WHERE pathway.id = NEW.pathway_id
    FOR UPDATE;

    IF NOT FOUND THEN
      RAISE EXCEPTION 'The selected learning pathway does not exist';
    END IF;

    IF v_pathway_status <> 'PUBLISHED'::public.learning_pathway_status THEN
      RAISE EXCEPTION 'Enrolment is only permitted in published pathways';
    END IF;

    IF NOT public.learning_member_is_active(NEW.learner_id)
       OR NOT public.learning_is_eligible_learner(NEW.learner_id) THEN
      RAISE EXCEPTION 'The learner must be active and eligible';
    END IF;

    IF v_pathway_type = 'DEPARTMENTAL'::public.learning_pathway_type
       AND NOT EXISTS (
         SELECT 1
         FROM public.pathway_departments AS association
         JOIN public.member_departments AS membership
           ON membership.department_id = association.department_id
          AND membership.member_id = NEW.learner_id
         JOIN public.role_assignments AS assignment
           ON assignment.department_id = association.department_id
          AND assignment.member_id = NEW.learner_id
          AND assignment.role = 'LEARNER'::public.app_role
         JOIN public.departments AS department
           ON department.id = association.department_id
         WHERE association.pathway_id = NEW.pathway_id
           AND department.is_active = true
       ) THEN
      RAISE EXCEPTION
        'The learner must belong to an associated active department with a LEARNER role';
    END IF;

    IF v_pathway_type = 'SPECIALITY'::public.learning_pathway_type
       AND NEW.enrolment_method = 'SELF'::public.learning_enrolment_method THEN
      RAISE EXCEPTION 'Speciality pathways require assigned enrolment';
    END IF;

    IF NEW.enrolment_method = 'ASSIGNED'::public.learning_enrolment_method
       AND NOT public.learning_member_is_active(NEW.assigned_by) THEN
      RAISE EXCEPTION 'The assigner must be an active member';
    END IF;

    IF NEW.status <> 'ACTIVE'::public.learning_enrolment_status
       OR NEW.completed_at IS NOT NULL THEN
      RAISE EXCEPTION 'New enrolments must begin as ACTIVE';
    END IF;

    RETURN NEW;
  END IF;

  -- Protect the original identity and source of an enrolment.
  IF NEW.id IS DISTINCT FROM OLD.id
     OR NEW.pathway_id IS DISTINCT FROM OLD.pathway_id
     OR NEW.learner_id IS DISTINCT FROM OLD.learner_id
     OR NEW.enrolment_method IS DISTINCT FROM OLD.enrolment_method
     OR NEW.assigned_by IS DISTINCT FROM OLD.assigned_by
     OR NEW.enrolled_at IS DISTINCT FROM OLD.enrolled_at
     OR NEW.created_at IS DISTINCT FROM OLD.created_at THEN
    RAISE EXCEPTION 'The identity and source of an enrolment are immutable';
  END IF;

  -- COMPLETED and WITHDRAWN are terminal states.
  IF OLD.status <> 'ACTIVE'::public.learning_enrolment_status
     AND NEW.status IS DISTINCT FROM OLD.status THEN
    RAISE EXCEPTION 'Completed or withdrawn enrolments cannot be reopened or changed';
  END IF;

  -- Completion timestamps are database-controlled.
  IF OLD.status = 'ACTIVE'::public.learning_enrolment_status
     AND NEW.status = 'COMPLETED'::public.learning_enrolment_status THEN
    NEW.completed_at := now();
  ELSIF OLD.status = 'COMPLETED'::public.learning_enrolment_status THEN
    NEW.completed_at := OLD.completed_at;
  ELSE
    NEW.completed_at := NULL;
  END IF;

  RETURN NEW;
END;
$function$;

CREATE TRIGGER pathway_enrolments_integrity_guard
  BEFORE INSERT OR UPDATE ON public.pathway_enrolments
  FOR EACH ROW
  EXECUTE FUNCTION public.enforce_pathway_enrolment_integrity();

REVOKE ALL ON FUNCTION public.enforce_pathway_enrolment_integrity()
  FROM PUBLIC, anon, authenticated, service_role;

-- Maintain enrolment update timestamps at database level.
CREATE TRIGGER pathway_enrolments_set_updated_at
  BEFORE UPDATE ON public.pathway_enrolments
  FOR EACH ROW
  EXECUTE FUNCTION public.set_updated_at();

-- ---------------------------------------------------------------------------
-- Immutable audit fields and learning-content ownership
-- ---------------------------------------------------------------------------

-- Preserve pathway creator attribution and creation time.
-- Allow ON DELETE SET NULL when the original creator profile is deleted.
CREATE OR REPLACE FUNCTION public.enforce_learning_pathway_audit_fields()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = ''
AS $$
BEGIN
  IF NEW.created_at IS DISTINCT FROM OLD.created_at THEN
    RAISE EXCEPTION USING
      ERRCODE = '23514',
      MESSAGE = 'A pathway creation timestamp cannot be changed.';
  END IF;

  IF NEW.created_by IS DISTINCT FROM OLD.created_by
     AND NOT (
       OLD.created_by IS NOT NULL
       AND NEW.created_by IS NULL
     ) THEN
    RAISE EXCEPTION USING
      ERRCODE = '23514',
      MESSAGE = 'Pathway creator attribution cannot be changed.';
  END IF;

  RETURN NEW;
END;
$$;

CREATE TRIGGER learning_pathways_audit_fields_guard
  BEFORE UPDATE ON public.learning_pathways
  FOR EACH ROW
  EXECUTE FUNCTION public.enforce_learning_pathway_audit_fields();

REVOKE ALL ON FUNCTION public.enforce_learning_pathway_audit_fields()
  FROM PUBLIC, anon, authenticated, service_role;


-- A module remains attached to its original pathway.
CREATE OR REPLACE FUNCTION public.enforce_learning_module_pathway_immutable()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = ''
AS $$
BEGIN
  IF NEW.pathway_id IS DISTINCT FROM OLD.pathway_id THEN
    RAISE EXCEPTION USING
      ERRCODE = '23514',
      MESSAGE = 'A module cannot be moved to another pathway.';
  END IF;

  RETURN NEW;
END;
$$;

CREATE TRIGGER learning_modules_pathway_immutable
  BEFORE UPDATE ON public.learning_modules
  FOR EACH ROW
  EXECUTE FUNCTION public.enforce_learning_module_pathway_immutable();

REVOKE ALL ON FUNCTION public.enforce_learning_module_pathway_immutable()
  FROM PUBLIC, anon, authenticated, service_role;


-- A lesson remains attached to its original module.
CREATE OR REPLACE FUNCTION public.enforce_learning_lesson_module_immutable()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = ''
AS $$
BEGIN
  IF NEW.module_id IS DISTINCT FROM OLD.module_id THEN
    RAISE EXCEPTION USING
      ERRCODE = '23514',
      MESSAGE = 'A lesson cannot be moved to another module.';
  END IF;

  RETURN NEW;
END;
$$;

CREATE TRIGGER learning_lessons_module_immutable
  BEFORE UPDATE ON public.learning_lessons
  FOR EACH ROW
  EXECUTE FUNCTION public.enforce_learning_lesson_module_immutable();

REVOKE ALL ON FUNCTION public.enforce_learning_lesson_module_immutable()
  FROM PUBLIC, anon, authenticated, service_role;


-- ---------------------------------------------------------------------------
-- Curriculum freeze after the first enrolment
-- ---------------------------------------------------------------------------

-- All curriculum mutations acquire the parent pathway lock before checking
-- enrolments. This serialises curriculum edits with both enrolment RPCs.
--
-- Cascaded DELETE operations are allowed through this guard because the
-- directly deleted parent module has already passed the same freeze check.

CREATE OR REPLACE FUNCTION public.enforce_learning_curriculum_freeze()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_pathway_ids uuid[] := ARRAY[]::uuid[];
  v_pathway_id uuid;
BEGIN
  -- A parent module's DELETE guard has already checked the pathway before
  -- PostgreSQL cascades deletion to its lessons and competency mappings.
  IF TG_OP = 'DELETE' AND pg_trigger_depth() > 1 THEN
    RETURN OLD;
  END IF;

  IF TG_TABLE_NAME = 'learning_modules' THEN
    IF TG_OP <> 'INSERT' THEN
      v_pathway_ids := array_append(v_pathway_ids, OLD.pathway_id);
    END IF;

    IF TG_OP <> 'DELETE' THEN
      v_pathway_ids := array_append(v_pathway_ids, NEW.pathway_id);
    END IF;

  ELSIF TG_TABLE_NAME = 'learning_lessons' THEN
    IF TG_OP <> 'INSERT' THEN
      SELECT module.pathway_id
        INTO v_pathway_id
      FROM public.learning_modules AS module
      WHERE module.id = OLD.module_id;

      IF NOT FOUND THEN
        RAISE EXCEPTION 'The lesson module could not be resolved'
          USING ERRCODE = '23503';
      END IF;

      v_pathway_ids := array_append(v_pathway_ids, v_pathway_id);
    END IF;

    IF TG_OP <> 'DELETE' THEN
      SELECT module.pathway_id
        INTO v_pathway_id
      FROM public.learning_modules AS module
      WHERE module.id = NEW.module_id;

      IF NOT FOUND THEN
        RAISE EXCEPTION 'The lesson module could not be resolved'
          USING ERRCODE = '23503';
      END IF;

      v_pathway_ids := array_append(v_pathway_ids, v_pathway_id);
    END IF;

  ELSIF TG_TABLE_NAME = 'module_competencies' THEN
    IF TG_OP <> 'INSERT' THEN
      SELECT module.pathway_id
        INTO v_pathway_id
      FROM public.learning_modules AS module
      WHERE module.id = OLD.module_id;

      IF NOT FOUND THEN
        RAISE EXCEPTION 'The competency mapping module could not be resolved'
          USING ERRCODE = '23503';
      END IF;

      v_pathway_ids := array_append(v_pathway_ids, v_pathway_id);
    END IF;

    IF TG_OP <> 'DELETE' THEN
      SELECT module.pathway_id
        INTO v_pathway_id
      FROM public.learning_modules AS module
      WHERE module.id = NEW.module_id;

      IF NOT FOUND THEN
        RAISE EXCEPTION 'The competency mapping module could not be resolved'
          USING ERRCODE = '23503';
      END IF;

      v_pathway_ids := array_append(v_pathway_ids, v_pathway_id);
    END IF;

  ELSE
    RAISE EXCEPTION 'Unsupported curriculum table: %', TG_TABLE_NAME
      USING ERRCODE = '0A000';
  END IF;

  -- Lock multiple affected pathways in a consistent order.
  FOR v_pathway_id IN
    SELECT DISTINCT candidate.pathway_id
    FROM unnest(v_pathway_ids) AS candidate(pathway_id)
    WHERE candidate.pathway_id IS NOT NULL
    ORDER BY candidate.pathway_id
  LOOP
    PERFORM 1
    FROM public.learning_pathways AS pathway
    WHERE pathway.id = v_pathway_id
    FOR UPDATE;

    IF NOT FOUND THEN
      RAISE EXCEPTION 'Learning pathway not found'
        USING ERRCODE = 'P0002';
    END IF;

    IF EXISTS (
      SELECT 1
      FROM public.pathway_enrolments AS enrolment
      WHERE enrolment.pathway_id = v_pathway_id
    ) THEN
      RAISE EXCEPTION
        'The curriculum is frozen because this pathway has an enrolment. Create a new pathway version to change its curriculum.'
        USING ERRCODE = '23514';
    END IF;
  END LOOP;

  IF TG_OP = 'DELETE' THEN
    RETURN OLD;
  END IF;

  RETURN NEW;
END;
$$;

CREATE TRIGGER learning_modules_curriculum_freeze
  BEFORE INSERT OR UPDATE OR DELETE ON public.learning_modules
  FOR EACH ROW
  EXECUTE FUNCTION public.enforce_learning_curriculum_freeze();

CREATE TRIGGER learning_lessons_curriculum_freeze
  BEFORE INSERT OR UPDATE OR DELETE ON public.learning_lessons
  FOR EACH ROW
  EXECUTE FUNCTION public.enforce_learning_curriculum_freeze();

CREATE TRIGGER module_competencies_curriculum_freeze
  BEFORE INSERT OR UPDATE OR DELETE ON public.module_competencies
  FOR EACH ROW
  EXECUTE FUNCTION public.enforce_learning_curriculum_freeze();

REVOKE ALL ON FUNCTION public.enforce_learning_curriculum_freeze()
  FROM PUBLIC, anon, authenticated, service_role;


-- ---------------------------------------------------------------------------
-- Row-level security and authenticated table privileges
-- ---------------------------------------------------------------------------

-- Enable row-level security on every Stage 4 learning table.
ALTER TABLE public.learning_pathways ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.pathway_departments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.learning_modules ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.learning_lessons ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.competencies ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.module_competencies ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.pathway_enrolments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.learner_lesson_progress ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.competency_achievements ENABLE ROW LEVEL SECURITY;

-- Remove default table access before granting the minimum required operations.
REVOKE ALL PRIVILEGES ON TABLE
  public.learning_pathways,
  public.pathway_departments,
  public.learning_modules,
  public.learning_lessons,
  public.competencies,
  public.module_competencies,
  public.pathway_enrolments,
  public.learner_lesson_progress,
  public.competency_achievements
FROM PUBLIC, anon, authenticated;

-- Pathways: row policies will control who can create and manage them.
GRANT SELECT, INSERT, UPDATE
  ON TABLE public.learning_pathways TO authenticated;

-- Associations: only authorised administrators will manage these rows.
GRANT SELECT, INSERT, UPDATE, DELETE
  ON TABLE public.pathway_departments TO authenticated;

-- Learning content: create and edit, but no direct deletion.
GRANT SELECT, INSERT, UPDATE
  ON TABLE public.learning_modules TO authenticated;

GRANT SELECT, INSERT, UPDATE
  ON TABLE public.learning_lessons TO authenticated;

-- Competencies: create and edit, but no direct deletion.
GRANT SELECT, INSERT, UPDATE
  ON TABLE public.competencies TO authenticated;

-- Module-competency links: authorised managers may add or remove links.
GRANT SELECT, INSERT, DELETE
  ON TABLE public.module_competencies TO authenticated;

-- Enrolments: direct client access is read-only.
-- Assignment, withdrawal and completion will use controlled RPCs.
GRANT SELECT
  ON TABLE public.pathway_enrolments TO authenticated;

-- Learners may manage their own progress through row policies.
GRANT SELECT, INSERT, UPDATE
  ON TABLE public.learner_lesson_progress TO authenticated;

-- Evidence submission and review will be restricted by row policies.
GRANT SELECT, INSERT, UPDATE
  ON TABLE public.competency_achievements TO authenticated;


-- ---------------------------------------------------------------------------
-- Row-level policies: pathways, content and competency catalogue
-- ---------------------------------------------------------------------------

-- Pathways: members can see only pathways permitted by the visibility helper.
CREATE POLICY learning_pathways_select
  ON public.learning_pathways
  FOR SELECT
  TO authenticated
  USING (public.learning_can_view_pathway(id));

-- Only global administrators and trainers can create pathways.
CREATE POLICY learning_pathways_insert
  ON public.learning_pathways
  FOR INSERT
  TO authenticated
  WITH CHECK (
    created_by = (SELECT auth.uid())
    AND (
      public.learning_has_global_role(
        (SELECT auth.uid()), 'ADMIN'::public.app_role
      )
      OR public.learning_has_global_role(
        (SELECT auth.uid()), 'TRAINER'::public.app_role
      )
    )
  );

-- Existing pathway managers may update pathways within their scope.
CREATE POLICY learning_pathways_update
  ON public.learning_pathways
  FOR UPDATE
  TO authenticated
  USING (public.learning_can_manage_pathway(id))
  WITH CHECK (public.learning_can_manage_pathway(id));

-- Department associations are visible only with their parent pathway.
CREATE POLICY pathway_departments_select
  ON public.pathway_departments
  FOR SELECT
  TO authenticated
  USING (public.learning_can_view_pathway(pathway_id));

-- Only global administrators may add or remove department associations.
CREATE POLICY pathway_departments_insert
  ON public.pathway_departments
  FOR INSERT
  TO authenticated
  WITH CHECK (
    added_by = (SELECT auth.uid())
    AND public.learning_has_global_role(
      (SELECT auth.uid()), 'ADMIN'::public.app_role
    )
  );

CREATE POLICY pathway_departments_delete
  ON public.pathway_departments
  FOR DELETE
  TO authenticated
  USING (
    public.learning_has_global_role(
      (SELECT auth.uid()), 'ADMIN'::public.app_role
    )
  );

-- Association records have no ordinary update operation.
REVOKE UPDATE ON TABLE public.pathway_departments FROM authenticated;

-- Modules inherit visibility and management from their parent pathway.
CREATE POLICY learning_modules_select
  ON public.learning_modules
  FOR SELECT
  TO authenticated
  USING (public.learning_can_view_pathway(pathway_id));

CREATE POLICY learning_modules_insert
  ON public.learning_modules
  FOR INSERT
  TO authenticated
  WITH CHECK (public.learning_can_manage_pathway(pathway_id));

CREATE POLICY learning_modules_update
  ON public.learning_modules
  FOR UPDATE
  TO authenticated
  USING (public.learning_can_manage_pathway(pathway_id))
  WITH CHECK (public.learning_can_manage_pathway(pathway_id));

-- Lessons inherit access through their parent module and pathway.
CREATE POLICY learning_lessons_select
  ON public.learning_lessons
  FOR SELECT
  TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.learning_modules AS module
      WHERE module.id = learning_lessons.module_id
        AND public.learning_can_view_pathway(module.pathway_id)
    )
  );

CREATE POLICY learning_lessons_insert
  ON public.learning_lessons
  FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1
      FROM public.learning_modules AS module
      WHERE module.id = learning_lessons.module_id
        AND public.learning_can_manage_pathway(module.pathway_id)
    )
  );

CREATE POLICY learning_lessons_update
  ON public.learning_lessons
  FOR UPDATE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.learning_modules AS module
      WHERE module.id = learning_lessons.module_id
        AND public.learning_can_manage_pathway(module.pathway_id)
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1
      FROM public.learning_modules AS module
      WHERE module.id = learning_lessons.module_id
        AND public.learning_can_manage_pathway(module.pathway_id)
    )
  );

-- Active members may read the shared competency catalogue.
CREATE POLICY competencies_select
  ON public.competencies
  FOR SELECT
  TO authenticated
  USING (public.learning_member_is_active((SELECT auth.uid())));

-- Only global administrators and trainers manage competency definitions.
CREATE POLICY competencies_insert
  ON public.competencies
  FOR INSERT
  TO authenticated
  WITH CHECK (
    created_by = (SELECT auth.uid())
    AND (
      public.learning_has_global_role(
        (SELECT auth.uid()), 'ADMIN'::public.app_role
      )
      OR public.learning_has_global_role(
        (SELECT auth.uid()), 'TRAINER'::public.app_role
      )
    )
  );

CREATE POLICY competencies_update
  ON public.competencies
  FOR UPDATE
  TO authenticated
  USING (
    public.learning_has_global_role(
      (SELECT auth.uid()), 'ADMIN'::public.app_role
    )
    OR public.learning_has_global_role(
      (SELECT auth.uid()), 'TRAINER'::public.app_role
    )
  )
  WITH CHECK (
    public.learning_has_global_role(
      (SELECT auth.uid()), 'ADMIN'::public.app_role
    )
    OR public.learning_has_global_role(
      (SELECT auth.uid()), 'TRAINER'::public.app_role
    )
  );

-- Module-competency mappings inherit pathway visibility and management.
CREATE POLICY module_competencies_select
  ON public.module_competencies
  FOR SELECT
  TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.learning_modules AS module
      WHERE module.id = module_competencies.module_id
        AND public.learning_can_view_pathway(module.pathway_id)
    )
  );

CREATE POLICY module_competencies_insert
  ON public.module_competencies
  FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1
      FROM public.learning_modules AS module
      WHERE module.id = module_competencies.module_id
        AND public.learning_can_manage_pathway(module.pathway_id)
    )
  );

CREATE POLICY module_competencies_delete
  ON public.module_competencies
  FOR DELETE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.learning_modules AS module
      WHERE module.id = module_competencies.module_id
        AND public.learning_can_manage_pathway(module.pathway_id)
    )
  );


-- ---------------------------------------------------------------------------
-- Row-level policies: enrolment visibility and learner lesson progress
-- ---------------------------------------------------------------------------

-- Learners and authorised learning staff may view enrolment records
-- only when they have permission to view that learner in the pathway.
CREATE POLICY pathway_enrolments_select
  ON public.pathway_enrolments
  FOR SELECT
  TO authenticated
  USING (
    public.learning_can_view_pathway_learner(pathway_id, learner_id)
  );

-- Progress visibility follows the same pathway-and-learner access boundary.
CREATE POLICY learner_lesson_progress_select
  ON public.learner_lesson_progress
  FOR SELECT
  TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.learning_lessons AS lesson
      JOIN public.learning_modules AS module
        ON module.id = lesson.module_id
      WHERE lesson.id = learner_lesson_progress.lesson_id
        AND public.learning_can_view_pathway_learner(
          module.pathway_id,
          learner_lesson_progress.learner_id
        )
    )
  );

-- Progress writes will be exposed through controlled operations.
-- Do not allow clients to forge completion states or timestamps directly.
REVOKE INSERT, UPDATE, DELETE
  ON TABLE public.learner_lesson_progress
  FROM authenticated;


-- ---------------------------------------------------------------------------
-- Row-level policies: competency evidence and review visibility
-- ---------------------------------------------------------------------------

-- Learners can read their own evidence. Global learning administrators
-- and trainers can read all evidence. Department trainers can read
-- module-linked evidence only within their authorised review scope.
CREATE POLICY competency_achievements_select
  ON public.competency_achievements
  FOR SELECT
  TO authenticated
  USING (
    (
      learner_id = (SELECT auth.uid())
      AND public.learning_member_is_active((SELECT auth.uid()))
    )
    OR public.learning_has_global_role(
      (SELECT auth.uid()), 'ADMIN'::public.app_role
    )
    OR public.learning_has_global_role(
      (SELECT auth.uid()), 'TRAINER'::public.app_role
    )
    OR (
      module_id IS NOT NULL
      AND EXISTS (
        SELECT 1
        FROM public.learning_modules AS module
        WHERE module.id = competency_achievements.module_id
          AND public.learning_can_view_pathway_learner(
            module.pathway_id,
            competency_achievements.learner_id
          )
      )
    )
  );

-- Learners may submit evidence only for themselves.
-- New evidence must remain pending and cannot include reviewer metadata.
-- Module-linked evidence must belong to an active enrolment and a
-- competency mapped to that module.
CREATE POLICY competency_achievements_insert
  ON public.competency_achievements
  FOR INSERT
  TO authenticated
  WITH CHECK (
    learner_id = (SELECT auth.uid())
    AND public.learning_member_is_active((SELECT auth.uid()))
    AND public.learning_is_eligible_learner((SELECT auth.uid()))
    AND review_status = 'PENDING'::public.competency_review_status
    AND reviewed_by IS NULL
    AND reviewed_at IS NULL
    AND reviewer_notes IS NULL
    AND (
      module_id IS NULL
      OR EXISTS (
        SELECT 1
        FROM public.learning_modules AS module
        JOIN public.module_competencies AS mapping
          ON mapping.module_id = module.id
         AND mapping.competency_id = competency_achievements.competency_id
        JOIN public.pathway_enrolments AS enrolment
          ON enrolment.pathway_id = module.pathway_id
         AND enrolment.learner_id = competency_achievements.learner_id
         AND enrolment.status = 'ACTIVE'::public.learning_enrolment_status
        WHERE module.id = competency_achievements.module_id
      )
    )
  );

-- Evidence review and amendment will be performed through controlled RPCs.
REVOKE UPDATE, DELETE
  ON TABLE public.competency_achievements
  FROM authenticated;
