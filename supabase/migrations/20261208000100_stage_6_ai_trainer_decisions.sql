-- ============================================================================
-- Stage 6 — Authenticated trainer decisions for AI assessment suggestions
-- ============================================================================
-- AI suggestions remain provisional. This RPC records an append-only trainer
-- decision; it does not create effective marks, release results, or award
-- competencies/badges.
-- ============================================================================

-- Permit a reason on a later APPROVED decision so corrections/superseding
-- decisions remain explainable while preserving the original approval shape.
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
      AND (reason IS NULL OR length(trim(reason)) > 0)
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

CREATE OR REPLACE FUNCTION public.submit_assessment_ai_decision(
  p_evaluation_item_id uuid,
  p_decision public.assessment_ai_approval_decision,
  p_accepted_points numeric DEFAULT NULL,
  p_accepted_qualitative_outcome text DEFAULT NULL,
  p_trainer_feedback text DEFAULT '',
  p_reason text DEFAULT NULL
)
RETURNS uuid
LANGUAGE plpgsql
VOLATILE
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_reviewer_id uuid := auth.uid();
  v_item public.assessment_ai_evaluation_items%ROWTYPE;
  v_evaluation_status public.assessment_ai_evaluation_status;
  v_attempt_status public.assessment_attempt_status;
  v_learner_id uuid;
  v_pathway_id uuid;
  v_decision_number integer;
  v_approval_id uuid;
  v_previous_decisions integer;
BEGIN
  IF v_reviewer_id IS NULL THEN
    RAISE EXCEPTION 'Authentication is required to decide an AI assessment suggestion.'
      USING ERRCODE = '42501';
  END IF;

  IF NOT public.learning_member_is_active(v_reviewer_id) THEN
    RAISE EXCEPTION 'An active reviewer account is required.'
      USING ERRCODE = '42501';
  END IF;

  IF p_evaluation_item_id IS NULL OR p_decision IS NULL THEN
    RAISE EXCEPTION 'An evaluation item and decision are required.'
      USING ERRCODE = '22023';
  END IF;

  IF p_trainer_feedback IS NULL THEN
    RAISE EXCEPTION 'Trainer feedback cannot be NULL.'
      USING ERRCODE = '22023';
  END IF;

  -- Lock the item first. This serializes decisions for this item and makes
  -- the decision number calculation safe under concurrent requests.
  SELECT item.*
  INTO v_item
  FROM public.assessment_ai_evaluation_items AS item
  WHERE item.id = p_evaluation_item_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'The AI evaluation item does not exist.'
      USING ERRCODE = 'P0002';
  END IF;

  SELECT
    evaluation.status,
    attempt.status,
    attempt.learner_id,
    assessment.pathway_id
  INTO
    v_evaluation_status,
    v_attempt_status,
    v_learner_id,
    v_pathway_id
  FROM public.assessment_ai_evaluations AS evaluation
  JOIN public.assessment_attempts AS attempt
    ON attempt.id = evaluation.attempt_id
   AND attempt.assessment_version_id = evaluation.assessment_version_id
  JOIN public.assessments AS assessment
    ON assessment.id = attempt.assessment_id
  WHERE evaluation.id = v_item.evaluation_id
    AND evaluation.attempt_id = v_item.attempt_id
    AND evaluation.assessment_version_id = v_item.assessment_version_id
  FOR UPDATE OF evaluation, attempt;

  IF NOT FOUND
     OR v_evaluation_status <> 'COMPLETED'
     OR v_attempt_status <> 'AWAITING_REVIEW' THEN
    RAISE EXCEPTION
      'Only completed AI evaluations for attempts awaiting review can be decided.'
      USING ERRCODE = '55000';
  END IF;

  IF NOT public.learning_can_review_pathway_learner(
    v_pathway_id,
    v_learner_id
  ) THEN
    RAISE EXCEPTION
      'You are not authorised to review this learner on this pathway.'
      USING ERRCODE = '42501';
  END IF;

  SELECT
    count(*),
    COALESCE(MAX(approval.decision_number), 0) + 1
  INTO
    v_previous_decisions,
    v_decision_number
  FROM public.assessment_ai_approvals AS approval
  WHERE approval.evaluation_item_id = v_item.id;

  IF p_decision = 'APPROVED'::public.assessment_ai_approval_decision THEN
    -- Approval means accepting the AI suggestion unchanged.
    IF p_accepted_points IS DISTINCT FROM v_item.proposed_points
       OR p_accepted_qualitative_outcome
          IS DISTINCT FROM v_item.proposed_qualitative_outcome THEN
      RAISE EXCEPTION
        'An approved decision must preserve the AI-proposed values.'
        USING ERRCODE = '22023';
    END IF;

  ELSIF p_decision = 'ADJUSTED'::public.assessment_ai_approval_decision THEN
    IF p_reason IS NULL OR length(pg_catalog.btrim(p_reason)) = 0 THEN
      RAISE EXCEPTION 'An adjusted decision requires a reason.'
        USING ERRCODE = '22023';
    END IF;

    IF p_accepted_points IS NULL
       AND (
         p_accepted_qualitative_outcome IS NULL
         OR length(pg_catalog.btrim(p_accepted_qualitative_outcome)) = 0
       ) THEN
      RAISE EXCEPTION
        'An adjusted decision must supply accepted points or a qualitative outcome.'
        USING ERRCODE = '22023';
    END IF;

    IF p_accepted_points IS NOT DISTINCT FROM v_item.proposed_points
       AND p_accepted_qualitative_outcome
           IS NOT DISTINCT FROM v_item.proposed_qualitative_outcome THEN
      RAISE EXCEPTION
        'An adjusted decision must change at least one AI-proposed value.'
        USING ERRCODE = '22023';
    END IF;

  ELSIF p_decision = 'REJECTED'::public.assessment_ai_approval_decision THEN
    IF p_accepted_points IS NOT NULL
       OR p_accepted_qualitative_outcome IS NOT NULL THEN
      RAISE EXCEPTION
        'A rejected suggestion cannot contain accepted values.'
        USING ERRCODE = '22023';
    END IF;

    IF p_reason IS NULL OR length(pg_catalog.btrim(p_reason)) = 0 THEN
      RAISE EXCEPTION 'A rejected decision requires a reason.'
        USING ERRCODE = '22023';
    END IF;
  ELSE
    RAISE EXCEPTION 'Unsupported AI assessment decision.'
      USING ERRCODE = '22023';
  END IF;

  IF v_previous_decisions > 0
     AND (p_reason IS NULL OR length(pg_catalog.btrim(p_reason)) = 0) THEN
    RAISE EXCEPTION 'A subsequent decision requires a reason.'
      USING ERRCODE = '22023';
  END IF;

  IF p_accepted_points IS NOT NULL
     AND (
       p_accepted_points < 0
       OR p_accepted_points > v_item.maximum_points
     ) THEN
    RAISE EXCEPTION
      'Accepted points must be between zero and the item maximum (%).',
      v_item.maximum_points
      USING ERRCODE = '22023';
  END IF;

  IF v_item.question_id IS NOT NULL
     AND p_decision <> 'REJECTED'::public.assessment_ai_approval_decision
     AND p_accepted_points IS NULL THEN
    RAISE EXCEPTION
      'Formal short-answer decisions require accepted numeric points.'
      USING ERRCODE = '22023';
  END IF;

  INSERT INTO public.assessment_ai_approvals (
    evaluation_item_id,
    evaluation_id,
    attempt_id,
    assessment_version_id,
    decision_number,
    decision,
    accepted_points,
    accepted_qualitative_outcome,
    trainer_feedback,
    reviewer_id,
    reason
  )
  VALUES (
    v_item.id,
    v_item.evaluation_id,
    v_item.attempt_id,
    v_item.assessment_version_id,
    v_decision_number,
    p_decision,
    p_accepted_points,
    CASE
      WHEN p_accepted_qualitative_outcome IS NULL THEN NULL
      ELSE pg_catalog.btrim(p_accepted_qualitative_outcome)
    END,
    p_trainer_feedback,
    v_reviewer_id,
    CASE
      WHEN p_reason IS NULL THEN NULL
      ELSE pg_catalog.btrim(p_reason)
    END
  )
  RETURNING id INTO v_approval_id;

  RETURN v_approval_id;
END;
$function$;

REVOKE ALL ON FUNCTION public.submit_assessment_ai_decision(
  uuid,
  public.assessment_ai_approval_decision,
  numeric,
  text,
  text,
  text
) FROM PUBLIC, anon, authenticated, service_role;

GRANT EXECUTE ON FUNCTION public.submit_assessment_ai_decision(
  uuid,
  public.assessment_ai_approval_decision,
  numeric,
  text,
  text,
  text
) TO authenticated;

COMMENT ON FUNCTION public.submit_assessment_ai_decision(
  uuid,
  public.assessment_ai_approval_decision,
  numeric,
  text,
  text,
  text
) IS
  'Records an authenticated, pathway-authorised trainer decision on a completed AI assessment suggestion. Decisions are append-only and do not themselves create marks or release results.';
