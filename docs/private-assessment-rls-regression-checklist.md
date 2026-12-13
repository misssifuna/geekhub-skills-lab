# Private Assessment RLS Regression Checklist

**Purpose:** Validate the forward-only migration `20261213200000_enable_rls_on_private_assessment_operations.sql` before it is applied to any shared or production Supabase project.

**Scope:** The five private tables in `assessment_private`. This checklist is a test plan, not evidence that the migration has been deployed or that the workflows have already passed.

## 1. Safety and test-environment gate

- [ ] Use a disposable local Supabase stack or an isolated non-production Supabase project.
- [ ] Confirm the test database schema and migration history match the intended starting point.
- [ ] Use synthetic learner, trainer, administrator and AI-evaluator fixtures only.
- [ ] Take a restorable snapshot before applying the migration.
- [ ] Record the starting migration version and the target commit.
- [ ] Do not use production learner records, answer keys, assessor credentials or real secrets as test fixtures.
- [ ] Do not place a Supabase `service_role` key in browser code, logs, test reports or committed files.
- [ ] Do not run this migration against the connected production project as part of this checklist.

**Stop condition:** If the test environment cannot be isolated, restored and verified, stop. Do not substitute a production test.

## 2. Objects in scope

Confirm that all five tables exist before testing:

- [ ] `assessment_private.controlled_operations`
- [ ] `assessment_private.attempt_operations`
- [ ] `assessment_private.review_result_correction_pairs`
- [ ] `assessment_private.ai_evaluation_operations`
- [ ] `assessment_private.ai_assessor_accounts`

Capture a before-and-after snapshot of each table's owner, RLS flag, grants and policies. The intended post-migration state is:

| Property | Expected result |
|---|---|
| Owner | Remains `postgres` |
| RLS | Enabled |
| Client policies | None |
| Direct table grants to `anon`, `authenticated`, `service_role` | None added |
| Schema USAGE for `anon`, `authenticated`, `service_role` | No change |
| Function owner, definition and EXECUTE ACL | No change |

## 3. Migration-level checks

- [ ] Apply the migration once in the isolated test environment.
- [ ] Confirm it completes successfully and records the expected migration version.
- [ ] Confirm `relrowsecurity = true` for all five tables.
- [ ] Confirm no policies were created on those tables.
- [ ] Confirm table ownership remains unchanged.
- [ ] Confirm no direct table grants were added or broadened.
- [ ] Confirm schema privileges remain unchanged.
- [ ] Compare relevant function definitions, owners, security mode, search paths and EXECUTE ACLs before and after; they must be unchanged.
- [ ] Confirm the migration did not alter any assessment, attempt, response, result, review or assessor-account data.

Suggested catalog inspection (run with a privileged test-database inspection role):

```sql
SELECT
  n.nspname AS schema_name,
  c.relname AS table_name,
  pg_get_userbyid(c.relowner) AS owner,
  c.relrowsecurity AS rls_enabled,
  c.relforcerowsecurity AS rls_forced
FROM pg_class AS c
JOIN pg_namespace AS n ON n.oid = c.relnamespace
WHERE n.nspname = 'assessment_private'
  AND c.relname IN (
    'controlled_operations',
    'attempt_operations',
    'review_result_correction_pairs',
    'ai_evaluation_operations',
    'ai_assessor_accounts'
  )
ORDER BY c.relname;

SELECT schemaname, tablename, policyname, roles, cmd
FROM pg_policies
WHERE schemaname = 'assessment_private'
  AND tablename IN (
    'controlled_operations',
    'attempt_operations',
    'review_result_correction_pairs',
    'ai_evaluation_operations',
    'ai_assessor_accounts'
  )
ORDER BY tablename, policyname;
```

Expected: five rows in the first query with RLS enabled; zero rows in the second query.

## 4. Direct-access denial checks

Run these checks using the corresponding database roles and realistic JWT/session context, not by relying only on a superuser inspection:

- [ ] `anon` cannot directly read or mutate any of the five tables.
- [ ] `authenticated` cannot directly read or mutate any of the five tables, including when the session belongs to a learner, trainer or administrator.
- [ ] `service_role` does not gain direct table access merely because it has a service role JWT; its existing lack of schema USAGE and direct table grants remains unchanged.
- [ ] No broad `PUBLIC` policy or grant provides an alternate path.
- [ ] Direct-access failures are expected and are not mistaken for a workflow regression.

Record the exact SQLSTATE/error and role used. Do not weaken grants or add client policies to make these checks pass.

## 5. Trusted assessment workflow regression checks

Exercise the existing application/RPC entry points identified in the applied assessment migrations. Use the supported application workflow rather than directly inserting into private operation tables.

### Learner attempt lifecycle

- [ ] An eligible learner can start or prepare an allowed formal assessment attempt through the established workflow.
- [ ] An ineligible learner cannot start an attempt.
- [ ] A learner cannot access another learner's attempt by changing an attempt identifier.
- [ ] Saved responses can be submitted through the supported workflow.
- [ ] Attempt finalisation preserves the existing state-transition and authorization rules.
- [ ] A learner can retrieve their own permitted attempt history and submitted-response review.
- [ ] Review output contains the learner's submitted responses and permitted metadata, but never answer keys.
- [ ] Formal result release/retrieval works for the intended learner and remains correctly scoped.
- [ ] Unreleased, unrelated or unauthorised results remain inaccessible.

### Trainer review and result correction

- [ ] An authorised trainer/reviewer can retrieve only the reviews within their existing scope.
- [ ] A valid correction operation creates the paired review and result-correction records atomically.
- [ ] The correction audit information and actor attribution remain correct.
- [ ] A correction with a missing or invalid paired record is rejected.
- [ ] A deliberately induced failure between paired writes rolls back both writes.
- [ ] An unauthorised trainer or learner cannot invoke the correction workflow.
- [ ] Existing trigger enforcement and transaction-scoped operation authorization continue to work.

### AI-assisted evaluation

- [ ] The AI evaluation lifecycle succeeds through its existing trusted server-side entry point.
- [ ] The operation is callable only by its intended privileged server role.
- [ ] Learner and trainer client roles cannot invoke privileged AI evaluation operations.
- [ ] AI evaluation remains associated with the correct assessment attempt and version.
- [ ] Evaluation output does not disclose answer keys or assessor-account secrets.
- [ ] Assessor-account authorization and identity checks remain effective.
- [ ] Failed or interrupted evaluation operations leave no unauthorized or orphaned operation state.

**Important:** Use the actual function signatures and grants from the checked-in migrations and the target test database. This checklist intentionally does not invent RPC names or parameter shapes.

## 6. Negative and boundary tests

- [ ] Unknown or malformed operation identifiers are rejected.
- [ ] Replayed, expired, consumed or out-of-order operation authorizations are rejected according to the existing workflow rules.
- [ ] A user cannot elevate their role by changing request metadata or JWT claims they do not control.
- [ ] Cross-learner and cross-assessment identifier substitution is rejected.
- [ ] Concurrent attempt or correction operations preserve existing locking and uniqueness guarantees.
- [ ] Transaction rollback removes partial workflow changes.
- [ ] No private operation row is exposed through PostgREST or another client-facing query path.

## 7. Regression evidence to retain

For each test, record:

| Field | Record |
|---|---|
| Environment | Local disposable stack or isolated project identifier (never credentials) |
| Commit | Git commit SHA containing the migration |
| Migration | Version and execution result |
| Test case | Checklist item and workflow exercised |
| Role/context | Database role and synthetic actor type |
| Expected | Expected allow/deny and state change |
| Actual | Observed result and SQLSTATE/HTTP status where relevant |
| Evidence | Redacted test output or CI run link |
| Result | Pass, fail, blocked or not run |

Do not include JWTs, API keys, passwords, learner personal data, answer keys or AI assessor secrets in evidence.

## 8. Release decision

The migration is eligible for a separate deployment review only when:

- [ ] All migration-level checks pass.
- [ ] All direct-access denial checks pass.
- [ ] All positive trusted-workflow tests pass.
- [ ] All negative and boundary tests pass.
- [ ] No function ownership, definition, search-path, grant or data drift is observed.
- [ ] Evidence is reviewed and the test environment can be restored.

If any trusted workflow fails after RLS is enabled, do not add broad policies or grants as a quick fix. Stop, identify the exact execution context and function path, and revise the design in a new forward-only migration only after review.

**Current status:** Checklist prepared. The RLS migration remains committed to the feature branch only and has not been applied to the connected Supabase project. No database deployment is authorized by this document.
