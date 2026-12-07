-- ============================================================================
-- Stage 6 — AI assessment trainer-decision RPC contract tests
-- ============================================================================
-- Run against a disposable database after applying all migrations through
-- 20261208000100_stage_6_ai_trainer_decisions.sql.
--
-- These rollback-only checks cover the RPC's catalog/security contract and
-- unauthenticated rejection. Behavioural tests requiring seeded learner,
-- pathway, assessment, attempt and evaluation fixtures are maintained as a
-- separate integration-test follow-up; this script does not invent fixtures
-- or mutate persistent data.
-- ============================================================================

BEGIN;

DO $tests$
DECLARE
  v_function regprocedure;
  v_definition text;
  v_config text[];
BEGIN
  SELECT pg_catalog.to_regprocedure(
    'public.submit_assessment_ai_decision(uuid,public.assessment_ai_approval_decision,numeric,text,text,text)'
  )
  INTO v_function;

  IF v_function IS NULL THEN
    RAISE EXCEPTION 'TEST FAILED: trainer decision RPC is missing';
  END IF;

  SELECT pg_catalog.pg_get_functiondef(v_function)
  INTO v_definition;

  IF position('SECURITY DEFINER' IN upper(v_definition)) = 0 THEN
    RAISE EXCEPTION 'TEST FAILED: RPC must be SECURITY DEFINER';
  END IF;

  SELECT proconfig
  INTO v_config
  FROM pg_catalog.pg_proc
  WHERE oid = v_function;

  IF NOT ('search_path=""' = ANY(COALESCE(v_config, ARRAY[]::text[]))) THEN
    RAISE EXCEPTION 'TEST FAILED: RPC must pin an empty search_path';
  END IF;

  IF NOT pg_catalog.has_function_privilege(
    'authenticated', v_function, 'EXECUTE'
  ) THEN
    RAISE EXCEPTION 'TEST FAILED: authenticated role lacks RPC execute';
  END IF;

  IF pg_catalog.has_function_privilege('anon', v_function, 'EXECUTE')
     OR pg_catalog.has_function_privilege('service_role', v_function, 'EXECUTE')
     OR EXISTS (
       SELECT 1
       FROM pg_catalog.pg_proc AS procedure
       CROSS JOIN LATERAL pg_catalog.aclexplode(
         COALESCE(
           procedure.proacl,
           pg_catalog.acldefault('f', procedure.proowner)
         )
       ) AS privilege
       WHERE procedure.oid = v_function
         AND privilege.grantee = 0
         AND privilege.privilege_type = 'EXECUTE'
     ) THEN
    RAISE EXCEPTION 'TEST FAILED: RPC execute is broader than intended';
  END IF;

  IF pg_catalog.has_table_privilege(
    'authenticated', 'public.assessment_ai_approvals', 'SELECT'
  ) OR pg_catalog.has_table_privilege(
    'authenticated', 'public.assessment_ai_approvals', 'INSERT'
  ) THEN
    RAISE EXCEPTION 'TEST FAILED: authenticated users have direct AI decision table access';
  END IF;

  RAISE NOTICE 'PASS: RPC exists, is SECURITY DEFINER, and pins an empty search_path';
  RAISE NOTICE 'PASS: only authenticated role can execute the trainer decision RPC';
  RAISE NOTICE 'PASS: authenticated users cannot directly read or insert AI decisions';
END;
$tests$;

-- Exercise the authentication guard as an authenticated database role with
-- no JWT subject. The call must fail before any item lookup or write.
SET LOCAL ROLE authenticated;
SELECT pg_catalog.set_config('request.jwt.claim.sub', '', true);
SELECT pg_catalog.set_config('request.jwt.claim.role', 'authenticated', true);

DO $unauthenticated$
BEGIN
  BEGIN
    PERFORM public.submit_assessment_ai_decision(
      NULL,
      NULL,
      NULL,
      NULL,
      '',
      NULL
    );
    RAISE EXCEPTION 'TEST FAILED: unauthenticated call was accepted';
  EXCEPTION
    WHEN insufficient_privilege THEN
      RAISE NOTICE 'PASS: unauthenticated caller is rejected';
  END;
END;
$unauthenticated$;

RESET ROLE;
ROLLBACK;
