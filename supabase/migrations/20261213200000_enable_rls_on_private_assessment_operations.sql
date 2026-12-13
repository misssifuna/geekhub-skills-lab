-- Add defence-in-depth row-level security to private assessment operation tables.
--
-- These tables are intentionally not exposed to anon, authenticated, or service_role.
-- Their trusted access paths are SECURITY DEFINER functions owned by postgres.
-- No client policies are created: ordinary client roles must continue to have no
-- direct access. The postgres owner retains its existing BYPASSRLS behaviour.
--
-- This migration only enables RLS; it does not change grants, function ownership,
-- function definitions, or the existing workflow authorization checks.

BEGIN;

ALTER TABLE assessment_private.controlled_operations
  ENABLE ROW LEVEL SECURITY;

ALTER TABLE assessment_private.attempt_operations
  ENABLE ROW LEVEL SECURITY;

ALTER TABLE assessment_private.review_result_correction_pairs
  ENABLE ROW LEVEL SECURITY;

ALTER TABLE assessment_private.ai_evaluation_operations
  ENABLE ROW LEVEL SECURITY;

ALTER TABLE assessment_private.ai_assessor_accounts
  ENABLE ROW LEVEL SECURITY;

COMMENT ON TABLE assessment_private.controlled_operations IS
  'Private assessment lifecycle operation records. RLS is enabled with no client policies; trusted database functions perform authorised access.';

COMMENT ON TABLE assessment_private.attempt_operations IS
  'Private assessment attempt operation records. RLS is enabled with no client policies; trusted database functions perform authorised access.';

COMMENT ON TABLE assessment_private.review_result_correction_pairs IS
  'Private transaction-scoped paired review/result correction records. RLS is enabled with no client policies; trusted database functions perform authorised access.';

COMMENT ON TABLE assessment_private.ai_evaluation_operations IS
  'Private AI evaluation operation records. RLS is enabled with no client policies; trusted database functions perform authorised access.';

COMMENT ON TABLE assessment_private.ai_assessor_accounts IS
  'Private AI assessor identity and authorisation records. RLS is enabled with no client policies; trusted database functions perform authorised access.';

COMMIT;
