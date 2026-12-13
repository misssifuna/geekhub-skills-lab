-- Allow learners to review their own saved responses after submission.
-- Ownership and formal-assessment checks remain enforced; answer keys are never returned.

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

  -- A learner may review responses only for their own attempt.
  -- The lock prevents a concurrent attempt transition while responses are read.
  SELECT
    attempt.assessment_version_id,
    assessment.assessment_type
  INTO
    v_assessment_version_id,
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

  IF v_assessment_type <> 'FORMAL'::public.assessment_kind THEN
    RAISE EXCEPTION 'Saved response review is available only for formal examinations'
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

COMMENT ON FUNCTION public.get_assessment_attempt_responses(uuid) IS
  'Returns saved responses for the authenticated eligible learner own formal assessment attempt, including submitted attempts; never returns answer keys.';
