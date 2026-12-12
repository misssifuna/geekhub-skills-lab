-- ============================================================================
-- Stage 6 — Learner-safe published assessment discovery and content
-- ============================================================================
-- Assessment tables intentionally have no direct learner SELECT policies.
-- These RPCs expose only published learner content for active enrolments.
-- Answer keys, marking configuration and attempt data are never returned.
-- ============================================================================

CREATE OR REPLACE FUNCTION public.get_my_available_assessments()
RETURNS TABLE (
  assessment_id uuid,
  title text,
  description text,
  assessment_type public.assessment_kind,
  assessment_version_id uuid,
  version_number integer,
  instructions text,
  duration_minutes integer,
  pass_percentage numeric,
  maximum_score numeric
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

  RETURN QUERY
  SELECT
    assessment.id,
    assessment.title,
    assessment.description,
    assessment.assessment_type,
    version.id,
    version.version_number,
    version.instructions,
    version.duration_minutes,
    version.pass_percentage,
    version.maximum_score
  FROM public.pathway_enrolments AS enrolment
  JOIN public.assessments AS assessment
    ON assessment.pathway_id = enrolment.pathway_id
  JOIN public.assessment_versions AS version
    ON version.id = assessment.current_published_version_id
   AND version.assessment_id = assessment.id
  WHERE enrolment.learner_id = v_user_id
    AND enrolment.status = 'ACTIVE'::public.learning_enrolment_status
    AND assessment.status = 'ACTIVE'::public.assessment_status
    AND version.status = 'PUBLISHED'::public.assessment_version_status
  ORDER BY assessment.title, assessment.id;
END;
$function$;

REVOKE ALL ON FUNCTION public.get_my_available_assessments()
  FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.get_my_available_assessments()
  TO authenticated;

COMMENT ON FUNCTION public.get_my_available_assessments() IS
  'Lists published assessments in the authenticated eligible learner active pathways.';

CREATE OR REPLACE FUNCTION public.get_published_assessment_for_learner(
  p_assessment_id uuid
)
RETURNS jsonb
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_user_id uuid := auth.uid();
  v_result jsonb;
BEGIN
  IF v_user_id IS NULL
     OR NOT public.learning_member_is_active(v_user_id)
     OR NOT public.learning_is_eligible_learner(v_user_id) THEN
    RAISE EXCEPTION 'An active eligible learner must be authenticated'
      USING ERRCODE = '42501';
  END IF;

  IF p_assessment_id IS NULL THEN
    RAISE EXCEPTION 'Assessment ID is required'
      USING ERRCODE = '22023';
  END IF;

  SELECT pg_catalog.jsonb_build_object(
    'assessment', pg_catalog.jsonb_build_object(
      'id', assessment.id,
      'title', assessment.title,
      'description', assessment.description,
      'assessment_type', assessment.assessment_type,
      'status', assessment.status,
      'current_published_version_id', version.id,
      'created_at', assessment.created_at,
      'updated_at', assessment.updated_at
    ),
    'version', pg_catalog.jsonb_build_object(
      'id', version.id,
      'assessment_id', version.assessment_id,
      'version_number', version.version_number,
      'status', version.status,
      'instructions', version.instructions,
      'duration_minutes', version.duration_minutes,
      'pass_percentage', version.pass_percentage,
      'maximum_score', version.maximum_score
    ),
    'questions', COALESCE((
      SELECT pg_catalog.jsonb_agg(
        pg_catalog.jsonb_build_object(
          'id', question.id,
          'assessment_version_id', question.assessment_version_id,
          'question_type', question.question_type,
          'prompt', question.prompt,
          'points', question.points,
          'position', question.position,
          'is_required', question.is_required,
          'options', COALESCE((
            SELECT pg_catalog.jsonb_agg(
              pg_catalog.jsonb_build_object(
                'id', option.id,
                'question_id', option.question_id,
                'option_text', option.option_text,
                'boolean_value', option.boolean_value,
                'position', option.position
              )
              ORDER BY option.position
            )
            FROM public.assessment_question_options AS option
            WHERE option.question_id = question.id
          ), '[]'::jsonb)
        )
        ORDER BY question.position
      )
      FROM public.assessment_questions AS question
      WHERE question.assessment_version_id = version.id
    ), '[]'::jsonb)
  )
  INTO v_result
  FROM public.assessments AS assessment
  JOIN public.assessment_versions AS version
    ON version.id = assessment.current_published_version_id
   AND version.assessment_id = assessment.id
  WHERE assessment.id = p_assessment_id
    AND assessment.status = 'ACTIVE'::public.assessment_status
    AND version.status = 'PUBLISHED'::public.assessment_version_status
    AND EXISTS (
      SELECT 1
      FROM public.pathway_enrolments AS enrolment
      WHERE enrolment.pathway_id = assessment.pathway_id
        AND enrolment.learner_id = v_user_id
        AND enrolment.status = 'ACTIVE'::public.learning_enrolment_status
    );

  RETURN v_result;
END;
$function$;

REVOKE ALL ON FUNCTION public.get_published_assessment_for_learner(uuid)
  FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.get_published_assessment_for_learner(uuid)
  TO authenticated;

COMMENT ON FUNCTION public.get_published_assessment_for_learner(uuid) IS
  'Returns published learner-visible assessment content for an active pathway enrolment; never returns answer keys or marking configuration.';
