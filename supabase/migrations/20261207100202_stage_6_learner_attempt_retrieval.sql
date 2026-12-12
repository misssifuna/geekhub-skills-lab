-- ============================================================================
-- GeekHub Skills Lab: Stage 6 — Learner attempt retrieval
-- ============================================================================
-- Exposes a learner's own attempt metadata through an authenticated RPC.
-- Attempts remain inaccessible through direct table grants and RLS.
-- ============================================================================

CREATE OR REPLACE FUNCTION public.get_my_assessment_attempt(
  p_attempt_id uuid
)
RETURNS TABLE (
  attempt_id uuid,
  assessment_id uuid,
  assessment_version_id uuid,
  learner_id uuid,
  assessment_type public.assessment_kind,
  attempt_number smallint,
  attempt_status public.assessment_attempt_status,
  started_at timestamptz,
  submitted_at timestamptz,
  completed_at timestamptz
)
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_user_id uuid := auth.uid();
BEGIN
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

  -- Return no row for an unknown attempt or one owned by another learner.
  -- This avoids exposing whether another learner's attempt exists.
  RETURN QUERY
  SELECT
    attempt.id,
    attempt.assessment_id,
    attempt.assessment_version_id,
    attempt.learner_id,
    assessment.assessment_type,
    attempt.attempt_number,
    attempt.status,
    attempt.started_at,
    attempt.submitted_at,
    attempt.completed_at
  FROM public.assessment_attempts AS attempt
  JOIN public.assessments AS assessment
    ON assessment.id = attempt.assessment_id
  WHERE attempt.id = p_attempt_id
    AND attempt.learner_id = v_user_id;
END;
$function$;

REVOKE ALL ON FUNCTION public.get_my_assessment_attempt(uuid)
  FROM PUBLIC, anon, authenticated, service_role;

GRANT EXECUTE ON FUNCTION public.get_my_assessment_attempt(uuid)
  TO authenticated;

COMMENT ON FUNCTION public.get_my_assessment_attempt(uuid) IS
  'Returns metadata for the authenticated eligible learner own assessment attempt only.';
