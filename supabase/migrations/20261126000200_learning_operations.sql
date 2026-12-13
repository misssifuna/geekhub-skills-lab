-- GeekHub Skills Lab: controlled learning operations.
-- Draft migration: review before applying to any Supabase project.
-- Depends on:
--   20261110000100_identity_and_organisation.sql
--   20261126000100_learning_pathways.sql
--
-- This migration centralises enrolment, lesson-progress and competency-review
-- writes behind SECURITY DEFINER RPCs. It does not apply itself.

BEGIN;

-- ---------------------------------------------------------------------------
-- 1. Append-only competency review history
-- ---------------------------------------------------------------------------

CREATE TABLE public.competency_review_history (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  achievement_id uuid NOT NULL
    REFERENCES public.competency_achievements(id) ON DELETE RESTRICT,
  learner_id uuid NOT NULL
    REFERENCES public.profiles(id) ON DELETE RESTRICT,
  competency_id uuid NOT NULL
    REFERENCES public.competencies(id) ON DELETE RESTRICT,
  module_id uuid,
  pathway_id uuid,
  previous_status public.competency_review_status NOT NULL,
  new_status public.competency_review_status NOT NULL,
  reviewer_id uuid NOT NULL
    REFERENCES public.profiles(id) ON DELETE RESTRICT,
  reviewer_notes text,
  reviewed_at timestamptz NOT NULL DEFAULT now(),

  CONSTRAINT competency_review_history_status_transition
    CHECK (
      (previous_status = 'PENDING'
        AND new_status IN ('ACHIEVED', 'NOT_YET_DEMONSTRATED'))
      OR
      (previous_status = 'ACHIEVED' AND new_status = 'REVOKED')
    )
);

CREATE INDEX competency_review_history_achievement_idx
  ON public.competency_review_history(achievement_id, reviewed_at);

CREATE INDEX competency_review_history_learner_idx
  ON public.competency_review_history(learner_id, reviewed_at DESC);

CREATE INDEX competency_review_history_reviewer_idx
  ON public.competency_review_history(reviewer_id, reviewed_at DESC);

ALTER TABLE public.competency_review_history ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON TABLE public.competency_review_history
  FROM PUBLIC, anon, authenticated, service_role;

GRANT SELECT ON TABLE public.competency_review_history TO authenticated;

CREATE POLICY competency_review_history_select
  ON public.competency_review_history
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
      pathway_id IS NOT NULL
      AND public.learning_can_view_pathway_learner(
        pathway_id,
        learner_id
      )
    )
  );

-- Evidence must enter through the validated submission RPC.
REVOKE INSERT ON TABLE public.competency_achievements
  FROM authenticated;

-- Maintain update timestamps for controlled evidence/progress changes.
CREATE TRIGGER learner_lesson_progress_set_updated_at
  BEFORE UPDATE ON public.learner_lesson_progress
  FOR EACH ROW
  EXECUTE FUNCTION public.set_updated_at();

CREATE TRIGGER competency_achievements_set_updated_at
  BEFORE UPDATE ON public.competency_achievements
  FOR EACH ROW
  EXECUTE FUNCTION public.set_updated_at();


-- ---------------------------------------------------------------------------
-- 2. Self-enrolment
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.learning_self_enrol(
  p_pathway_id uuid
)
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_learner_id uuid := (SELECT auth.uid());
  v_pathway_type public.learning_pathway_type;
  v_pathway_status public.learning_pathway_status;
  v_enrolment_id uuid;
BEGIN
  IF v_learner_id IS NULL
     OR NOT public.learning_member_is_active(v_learner_id)
     OR NOT public.learning_is_eligible_learner(v_learner_id) THEN
    RAISE EXCEPTION 'An active, eligible learner account is required'
      USING ERRCODE = '42501';
  END IF;

  SELECT pathway.pathway_type, pathway.status
    INTO v_pathway_type, v_pathway_status
  FROM public.learning_pathways AS pathway
  WHERE pathway.id = p_pathway_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Learning pathway not found'
      USING ERRCODE = 'P0002';
  END IF;

  IF v_pathway_status <> 'PUBLISHED'::public.learning_pathway_status THEN
    RAISE EXCEPTION 'Only published pathways accept enrolments'
      USING ERRCODE = '23514';
  END IF;

  IF v_pathway_type = 'SPECIALITY'::public.learning_pathway_type THEN
    RAISE EXCEPTION 'Speciality pathways require assigned enrolment'
      USING ERRCODE = '42501';
  END IF;

  INSERT INTO public.pathway_enrolments (
    pathway_id,
    learner_id,
    enrolment_method,
    status,
    assigned_by
  )
  VALUES (
    p_pathway_id,
    v_learner_id,
    'SELF'::public.learning_enrolment_method,
    'ACTIVE'::public.learning_enrolment_status,
    NULL
  )
  RETURNING id INTO v_enrolment_id;

  RETURN v_enrolment_id;
END;
$function$;


-- ---------------------------------------------------------------------------
-- 3. Administrator/trainer assignment
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.learning_assign_learner(
  p_pathway_id uuid,
  p_learner_id uuid
)
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_actor_id uuid := (SELECT auth.uid());
  v_pathway_type public.learning_pathway_type;
  v_pathway_status public.learning_pathway_status;
  v_is_global_manager boolean;
  v_enrolment_id uuid;
BEGIN
  IF v_actor_id IS NULL
     OR NOT public.learning_member_is_active(v_actor_id) THEN
    RAISE EXCEPTION 'An active authenticated member is required'
      USING ERRCODE = '42501';
  END IF;

  IF NOT public.learning_member_is_active(p_learner_id)
     OR NOT public.learning_is_eligible_learner(p_learner_id) THEN
    RAISE EXCEPTION 'The selected learner must be active and eligible'
      USING ERRCODE = '23514';
  END IF;

  SELECT pathway.pathway_type, pathway.status
    INTO v_pathway_type, v_pathway_status
  FROM public.learning_pathways AS pathway
  WHERE pathway.id = p_pathway_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Learning pathway not found'
      USING ERRCODE = 'P0002';
  END IF;

  IF v_pathway_status <> 'PUBLISHED'::public.learning_pathway_status THEN
    RAISE EXCEPTION 'Only published pathways accept enrolments'
      USING ERRCODE = '23514';
  END IF;

  v_is_global_manager :=
    public.learning_has_global_role(v_actor_id, 'ADMIN'::public.app_role)
    OR public.learning_has_global_role(v_actor_id, 'TRAINER'::public.app_role);

  IF NOT public.learning_can_manage_pathway(p_pathway_id) THEN
    RAISE EXCEPTION 'You are not authorised to assign learners to this pathway'
      USING ERRCODE = '42501';
  END IF;

  -- A departmental trainer may assign only a learner who is a LEARNER
  -- in the same active department through which the trainer manages
  -- this departmental pathway.
  IF v_pathway_type IN (
      'DEPARTMENTAL'::public.learning_pathway_type,
      'SPECIALITY'::public.learning_pathway_type
    )
     AND NOT v_is_global_manager
     AND NOT EXISTS (
       SELECT 1
       FROM public.pathway_departments AS association
       JOIN public.departments AS department
         ON department.id = association.department_id
        AND department.is_active IS TRUE
       JOIN public.member_departments AS learner_membership
         ON learner_membership.department_id = association.department_id
        AND learner_membership.member_id = p_learner_id
       JOIN public.role_assignments AS learner_role
         ON learner_role.member_id = p_learner_id
        AND learner_role.department_id = association.department_id
        AND learner_role.role = 'LEARNER'::public.app_role
       WHERE association.pathway_id = p_pathway_id
         AND public.learning_has_department_role(
           v_actor_id,
           association.department_id,
           'TRAINER'::public.app_role
         )
     ) THEN
    RAISE EXCEPTION
      'A departmental trainer may assign only learners in the same authorised pathway department'
      USING ERRCODE = '42501';
  END IF;

  INSERT INTO public.pathway_enrolments (
    pathway_id,
    learner_id,
    enrolment_method,
    status,
    assigned_by
  )
  VALUES (
    p_pathway_id,
    p_learner_id,
    'ASSIGNED'::public.learning_enrolment_method,
    'ACTIVE'::public.learning_enrolment_status,
    v_actor_id
  )
  RETURNING id INTO v_enrolment_id;

  RETURN v_enrolment_id;
END;
$function$;


-- ---------------------------------------------------------------------------
-- 4. Withdrawal
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.learning_withdraw_enrolment(
  p_enrolment_id uuid
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_actor_id uuid := (SELECT auth.uid());
  v_learner_id uuid;
  v_pathway_id uuid;
  v_pathway_type public.learning_pathway_type;
  v_is_global_manager boolean;
BEGIN
  IF v_actor_id IS NULL
     OR NOT public.learning_member_is_active(v_actor_id) THEN
    RAISE EXCEPTION 'An active authenticated member is required'
      USING ERRCODE = '42501';
  END IF;

  SELECT enrolment.learner_id,
         enrolment.pathway_id,
         pathway.pathway_type
    INTO v_learner_id, v_pathway_id, v_pathway_type
  FROM public.pathway_enrolments AS enrolment
  JOIN public.learning_pathways AS pathway
    ON pathway.id = enrolment.pathway_id
  WHERE enrolment.id = p_enrolment_id
  FOR UPDATE OF enrolment;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Enrolment not found'
      USING ERRCODE = 'P0002';
  END IF;

  IF v_actor_id <> v_learner_id THEN
    v_is_global_manager :=
      public.learning_has_global_role(v_actor_id, 'ADMIN'::public.app_role)
      OR public.learning_has_global_role(v_actor_id, 'TRAINER'::public.app_role);

    IF NOT public.learning_can_manage_pathway(v_pathway_id) THEN
      RAISE EXCEPTION 'You are not authorised to withdraw this learner'
        USING ERRCODE = '42501';
    END IF;

    IF v_pathway_type IN (
      'DEPARTMENTAL'::public.learning_pathway_type,
      'SPECIALITY'::public.learning_pathway_type
    )
       AND NOT v_is_global_manager
       AND NOT EXISTS (
         SELECT 1
         FROM public.pathway_departments AS association
         JOIN public.departments AS department
           ON department.id = association.department_id
          AND department.is_active IS TRUE
         JOIN public.member_departments AS learner_membership
           ON learner_membership.department_id = association.department_id
          AND learner_membership.member_id = v_learner_id
         JOIN public.role_assignments AS learner_role
           ON learner_role.member_id = v_learner_id
          AND learner_role.department_id = association.department_id
          AND learner_role.role = 'LEARNER'::public.app_role
         WHERE association.pathway_id = v_pathway_id
           AND public.learning_has_department_role(
             v_actor_id,
             association.department_id,
             'TRAINER'::public.app_role
           )
       ) THEN
      RAISE EXCEPTION
        'A departmental trainer may withdraw only learners in the same authorised pathway department'
        USING ERRCODE = '42501';
    END IF;
  END IF;

  UPDATE public.pathway_enrolments
  SET status = 'WITHDRAWN'::public.learning_enrolment_status,
      completed_at = NULL
  WHERE id = p_enrolment_id
    AND status = 'ACTIVE'::public.learning_enrolment_status;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Only active enrolments can be withdrawn'
      USING ERRCODE = '23514';
  END IF;
END;
$function$;


-- ---------------------------------------------------------------------------
-- 5. Lesson progress
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.learning_start_lesson(
  p_lesson_id uuid
)
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_learner_id uuid := (SELECT auth.uid());
  v_pathway_id uuid;
  v_enrolment_status public.learning_enrolment_status;
  v_progress_id uuid;
BEGIN
  IF v_learner_id IS NULL
     OR NOT public.learning_member_is_active(v_learner_id)
     OR NOT public.learning_is_eligible_learner(v_learner_id) THEN
    RAISE EXCEPTION 'An active, eligible learner account is required'
      USING ERRCODE = '42501';
  END IF;

  SELECT module.pathway_id
    INTO v_pathway_id
  FROM public.learning_lessons AS lesson
  JOIN public.learning_modules AS module
    ON module.id = lesson.module_id
  WHERE lesson.id = p_lesson_id;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Lesson not found'
      USING ERRCODE = 'P0002';
  END IF;

  SELECT enrolment.status
    INTO v_enrolment_status
  FROM public.pathway_enrolments AS enrolment
  WHERE enrolment.pathway_id = v_pathway_id
    AND enrolment.learner_id = v_learner_id
    AND enrolment.status = 'ACTIVE'::public.learning_enrolment_status
  FOR UPDATE;

  IF NOT FOUND
     OR v_enrolment_status <> 'ACTIVE'::public.learning_enrolment_status THEN
    RAISE EXCEPTION 'An active enrolment is required to access this lesson'
      USING ERRCODE = '42501';
  END IF;

  INSERT INTO public.learner_lesson_progress (
    learner_id,
    lesson_id,
    status,
    started_at,
    last_accessed_at
  )
  VALUES (
    v_learner_id,
    p_lesson_id,
    'IN_PROGRESS'::public.lesson_progress_status,
    now(),
    now()
  )
  ON CONFLICT (learner_id, lesson_id)
  DO UPDATE
    SET last_accessed_at = now()
    WHERE public.learner_lesson_progress.status =
      'IN_PROGRESS'::public.lesson_progress_status
  RETURNING id INTO v_progress_id;

  IF v_progress_id IS NULL THEN
    SELECT progress.id
      INTO v_progress_id
    FROM public.learner_lesson_progress AS progress
    WHERE progress.learner_id = v_learner_id
      AND progress.lesson_id = p_lesson_id;
  END IF;

  RETURN v_progress_id;
END;
$function$;


CREATE OR REPLACE FUNCTION public.learning_complete_lesson(
  p_lesson_id uuid
)
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_learner_id uuid := (SELECT auth.uid());
  v_pathway_id uuid;
  v_enrolment_status public.learning_enrolment_status;
  v_progress_id uuid;
BEGIN
  IF v_learner_id IS NULL
     OR NOT public.learning_member_is_active(v_learner_id)
     OR NOT public.learning_is_eligible_learner(v_learner_id) THEN
    RAISE EXCEPTION 'An active, eligible learner account is required'
      USING ERRCODE = '42501';
  END IF;

  SELECT module.pathway_id
    INTO v_pathway_id
  FROM public.learning_lessons AS lesson
  JOIN public.learning_modules AS module
    ON module.id = lesson.module_id
  WHERE lesson.id = p_lesson_id;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Lesson not found'
      USING ERRCODE = 'P0002';
  END IF;

  SELECT enrolment.status
    INTO v_enrolment_status
  FROM public.pathway_enrolments AS enrolment
  WHERE enrolment.pathway_id = v_pathway_id
    AND enrolment.learner_id = v_learner_id
    AND enrolment.status = 'ACTIVE'::public.learning_enrolment_status
  FOR UPDATE;

  IF NOT FOUND
     OR v_enrolment_status <> 'ACTIVE'::public.learning_enrolment_status THEN
    RAISE EXCEPTION 'An active enrolment is required to complete this lesson'
      USING ERRCODE = '42501';
  END IF;

  SELECT progress.id
    INTO v_progress_id
  FROM public.learner_lesson_progress AS progress
  WHERE progress.learner_id = v_learner_id
    AND progress.lesson_id = p_lesson_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Start the lesson before marking it complete'
      USING ERRCODE = '23514';
  END IF;

  UPDATE public.learner_lesson_progress
  SET status = 'COMPLETED'::public.lesson_progress_status,
      completed_at = COALESCE(completed_at, now()),
      last_accessed_at = now()
  WHERE id = v_progress_id
    AND status = 'IN_PROGRESS'::public.lesson_progress_status;

  RETURN v_progress_id;
END;
$function$;


-- A learner may complete an enrolment only after every required lesson
-- has a COMPLETED progress record. Empty pathways are not auto-completable.
CREATE OR REPLACE FUNCTION public.learning_complete_pathway_enrolment(
  p_enrolment_id uuid
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_learner_id uuid := (SELECT auth.uid());
  v_pathway_id uuid;
  v_enrolment_status public.learning_enrolment_status;
  v_required_count bigint;
BEGIN
  IF v_learner_id IS NULL
     OR NOT public.learning_member_is_active(v_learner_id)
     OR NOT public.learning_is_eligible_learner(v_learner_id) THEN
    RAISE EXCEPTION 'An active, eligible learner account is required'
      USING ERRCODE = '42501';
  END IF;

  SELECT enrolment.pathway_id, enrolment.status
    INTO v_pathway_id, v_enrolment_status
  FROM public.pathway_enrolments AS enrolment
  WHERE enrolment.id = p_enrolment_id
    AND enrolment.learner_id = v_learner_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Your enrolment was not found'
      USING ERRCODE = 'P0002';
  END IF;

  IF v_enrolment_status <> 'ACTIVE'::public.learning_enrolment_status THEN
    RAISE EXCEPTION 'Only active enrolments can be completed'
      USING ERRCODE = '23514';
  END IF;

  SELECT count(*)
    INTO v_required_count
  FROM public.learning_modules AS module
  JOIN public.learning_lessons AS lesson
    ON lesson.module_id = module.id
  WHERE module.pathway_id = v_pathway_id
    AND lesson.is_required IS TRUE;

  IF v_required_count = 0 THEN
    RAISE EXCEPTION 'A pathway must contain at least one required lesson before completion'
      USING ERRCODE = '23514';
  END IF;

  IF EXISTS (
    SELECT 1
    FROM public.learning_modules AS module
    JOIN public.learning_lessons AS lesson
      ON lesson.module_id = module.id
    LEFT JOIN public.learner_lesson_progress AS progress
      ON progress.lesson_id = lesson.id
     AND progress.learner_id = v_learner_id
     AND progress.status = 'COMPLETED'::public.lesson_progress_status
    WHERE module.pathway_id = v_pathway_id
      AND lesson.is_required IS TRUE
      AND progress.id IS NULL
  ) THEN
    RAISE EXCEPTION 'Complete all required lessons before completing this pathway'
      USING ERRCODE = '23514';
  END IF;

  UPDATE public.pathway_enrolments
  SET status = 'COMPLETED'::public.learning_enrolment_status
  WHERE id = p_enrolment_id;
END;
$function$;


-- ---------------------------------------------------------------------------
-- 6. Competency evidence submission and amendment
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.learning_submit_competency_evidence(
  p_competency_id uuid,
  p_evidence_description text DEFAULT NULL,
  p_evidence_reference text DEFAULT NULL,
  p_module_id uuid DEFAULT NULL
)
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_learner_id uuid := (SELECT auth.uid());
  v_achievement_id uuid;
BEGIN
  IF v_learner_id IS NULL
     OR NOT public.learning_member_is_active(v_learner_id)
     OR NOT public.learning_is_eligible_learner(v_learner_id) THEN
    RAISE EXCEPTION 'An active, eligible learner account is required'
      USING ERRCODE = '42501';
  END IF;

  IF NULLIF(btrim(COALESCE(p_evidence_description, '')), '') IS NULL
     AND NULLIF(btrim(COALESCE(p_evidence_reference, '')), '') IS NULL THEN
    RAISE EXCEPTION 'Provide an evidence description or reference'
      USING ERRCODE = '23514';
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM public.competencies AS competency
    WHERE competency.id = p_competency_id
  ) THEN
    RAISE EXCEPTION 'Competency not found'
      USING ERRCODE = 'P0002';
  END IF;

  IF p_module_id IS NOT NULL
     AND NOT EXISTS (
       SELECT 1
       FROM public.learning_modules AS module
       JOIN public.module_competencies AS mapping
         ON mapping.module_id = module.id
        AND mapping.competency_id = p_competency_id
       JOIN public.pathway_enrolments AS enrolment
         ON enrolment.pathway_id = module.pathway_id
        AND enrolment.learner_id = v_learner_id
        AND enrolment.status = 'ACTIVE'::public.learning_enrolment_status
       WHERE module.id = p_module_id
     ) THEN
    RAISE EXCEPTION
      'Module-linked evidence requires an active enrolment and a competency mapped to that module'
      USING ERRCODE = '42501';
  END IF;

  INSERT INTO public.competency_achievements (
    learner_id,
    competency_id,
    module_id,
    review_status,
    evidence_description,
    evidence_reference,
    reviewed_by,
    reviewer_notes,
    reviewed_at
  )
  VALUES (
    v_learner_id,
    p_competency_id,
    p_module_id,
    'PENDING'::public.competency_review_status,
    NULLIF(btrim(p_evidence_description), ''),
    NULLIF(btrim(p_evidence_reference), ''),
    NULL,
    NULL,
    NULL
  )
  RETURNING id INTO v_achievement_id;

  RETURN v_achievement_id;
END;
$function$;


CREATE OR REPLACE FUNCTION public.learning_amend_competency_evidence(
  p_achievement_id uuid,
  p_evidence_description text,
  p_evidence_reference text DEFAULT NULL
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_learner_id uuid := (SELECT auth.uid());
  v_status public.competency_review_status;
BEGIN
  IF v_learner_id IS NULL
     OR NOT public.learning_member_is_active(v_learner_id)
     OR NOT public.learning_is_eligible_learner(v_learner_id) THEN
    RAISE EXCEPTION 'An active, eligible learner account is required'
      USING ERRCODE = '42501';
  END IF;

  IF NULLIF(btrim(COALESCE(p_evidence_description, '')), '') IS NULL
     AND NULLIF(btrim(COALESCE(p_evidence_reference, '')), '') IS NULL THEN
    RAISE EXCEPTION 'Provide an evidence description or reference'
      USING ERRCODE = '23514';
  END IF;

  SELECT achievement.review_status
    INTO v_status
  FROM public.competency_achievements AS achievement
  WHERE achievement.id = p_achievement_id
    AND achievement.learner_id = v_learner_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Your competency evidence was not found'
      USING ERRCODE = 'P0002';
  END IF;

  IF v_status <> 'PENDING'::public.competency_review_status THEN
    RAISE EXCEPTION 'Only pending evidence may be amended'
      USING ERRCODE = '23514';
  END IF;

  UPDATE public.competency_achievements
  SET evidence_description = NULLIF(btrim(p_evidence_description), ''),
      evidence_reference = NULLIF(btrim(p_evidence_reference), '')
  WHERE id = p_achievement_id;
END;
$function$;


-- ---------------------------------------------------------------------------
-- 7. Competency review and revocation
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.learning_review_competency_evidence(
  p_achievement_id uuid,
  p_decision public.competency_review_status,
  p_reviewer_notes text DEFAULT NULL
)
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_reviewer_id uuid := (SELECT auth.uid());
  v_learner_id uuid;
  v_competency_id uuid;
  v_module_id uuid;
  v_pathway_id uuid;
  v_previous_status public.competency_review_status;
  v_history_id uuid;
BEGIN
  IF v_reviewer_id IS NULL
     OR NOT public.learning_member_is_active(v_reviewer_id) THEN
    RAISE EXCEPTION 'An active reviewer account is required'
      USING ERRCODE = '42501';
  END IF;

  IF p_decision IS NULL OR p_decision NOT IN (
    'ACHIEVED'::public.competency_review_status,
    'NOT_YET_DEMONSTRATED'::public.competency_review_status,
    'REVOKED'::public.competency_review_status
  ) THEN
    RAISE EXCEPTION 'Invalid competency review decision'
      USING ERRCODE = '23514';
  END IF;

  SELECT achievement.learner_id,
         achievement.competency_id,
         achievement.module_id,
         achievement.review_status
    INTO v_learner_id,
         v_competency_id,
         v_module_id,
         v_previous_status
  FROM public.competency_achievements AS achievement
  WHERE achievement.id = p_achievement_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Competency evidence not found'
      USING ERRCODE = 'P0002';
  END IF;

  IF NOT public.learning_member_is_active(v_learner_id) THEN
    RAISE EXCEPTION 'Only active learners may have competency evidence reviewed'
      USING ERRCODE = '42501';
  END IF;

  IF v_module_id IS NOT NULL THEN
    SELECT module.pathway_id
      INTO v_pathway_id
    FROM public.learning_modules AS module
    WHERE module.id = v_module_id;
  END IF;

  IF v_pathway_id IS NULL THEN
    IF NOT (
      public.learning_has_global_role(
        v_reviewer_id, 'ADMIN'::public.app_role
      )
      OR public.learning_has_global_role(
        v_reviewer_id, 'TRAINER'::public.app_role
      )
    ) THEN
      RAISE EXCEPTION
        'Only global administrators and trainers may review unlinked evidence'
        USING ERRCODE = '42501';
    END IF;
  ELSIF NOT public.learning_can_review_pathway_learner(
    v_pathway_id,
    v_learner_id
  ) THEN
    RAISE EXCEPTION 'You are not authorised to review this learner'
      USING ERRCODE = '42501';
  END IF;

  IF v_previous_status = 'PENDING'::public.competency_review_status THEN
    IF p_decision NOT IN (
      'ACHIEVED'::public.competency_review_status,
      'NOT_YET_DEMONSTRATED'::public.competency_review_status
    ) THEN
      RAISE EXCEPTION
        'Pending evidence must first be reviewed as achieved or not yet demonstrated'
        USING ERRCODE = '23514';
    END IF;
  ELSIF v_previous_status = 'ACHIEVED'::public.competency_review_status THEN
    IF p_decision <> 'REVOKED'::public.competency_review_status THEN
      RAISE EXCEPTION
        'An achieved competency may only transition to revoked'
        USING ERRCODE = '23514';
    END IF;
    IF NULLIF(btrim(COALESCE(p_reviewer_notes, '')), '') IS NULL THEN
      RAISE EXCEPTION 'A reason is required to revoke an achievement'
        USING ERRCODE = '23514';
    END IF;
  ELSE
    RAISE EXCEPTION
      'This evidence has already received a final review decision'
      USING ERRCODE = '23514';
  END IF;

  UPDATE public.competency_achievements
  SET review_status = p_decision,
      reviewed_by = v_reviewer_id,
      reviewer_notes = NULLIF(btrim(p_reviewer_notes), ''),
      reviewed_at = now()
  WHERE id = p_achievement_id;

  INSERT INTO public.competency_review_history (
    achievement_id,
    learner_id,
    competency_id,
    module_id,
    pathway_id,
    previous_status,
    new_status,
    reviewer_id,
    reviewer_notes,
    reviewed_at
  )
  VALUES (
    p_achievement_id,
    v_learner_id,
    v_competency_id,
    v_module_id,
    v_pathway_id,
    v_previous_status,
    p_decision,
    v_reviewer_id,
    NULLIF(btrim(p_reviewer_notes), ''),
    now()
  )
  RETURNING id INTO v_history_id;

  RETURN v_history_id;
END;
$function$;


-- ---------------------------------------------------------------------------
-- 8. Restrict RPC execution to authenticated members
-- ---------------------------------------------------------------------------

REVOKE ALL ON FUNCTION public.learning_self_enrol(uuid)
  FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.learning_self_enrol(uuid)
  TO authenticated;

REVOKE ALL ON FUNCTION public.learning_assign_learner(uuid, uuid)
  FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.learning_assign_learner(uuid, uuid)
  TO authenticated;

REVOKE ALL ON FUNCTION public.learning_withdraw_enrolment(uuid)
  FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.learning_withdraw_enrolment(uuid)
  TO authenticated;

REVOKE ALL ON FUNCTION public.learning_start_lesson(uuid)
  FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.learning_start_lesson(uuid)
  TO authenticated;

REVOKE ALL ON FUNCTION public.learning_complete_lesson(uuid)
  FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.learning_complete_lesson(uuid)
  TO authenticated;

REVOKE ALL ON FUNCTION public.learning_complete_pathway_enrolment(uuid)
  FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.learning_complete_pathway_enrolment(uuid)
  TO authenticated;

REVOKE ALL ON FUNCTION public.learning_submit_competency_evidence(
  uuid, text, text, uuid
) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.learning_submit_competency_evidence(
  uuid, text, text, uuid
) TO authenticated;

REVOKE ALL ON FUNCTION public.learning_amend_competency_evidence(
  uuid, text, text
) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.learning_amend_competency_evidence(
  uuid, text, text
) TO authenticated;

REVOKE ALL ON FUNCTION public.learning_review_competency_evidence(
  uuid, public.competency_review_status, text
) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.learning_review_competency_evidence(
  uuid, public.competency_review_status, text
) TO authenticated;

COMMIT;
