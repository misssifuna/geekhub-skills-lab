# Implementation and Supabase Migration Reconciliation

**Review date:** 13 December 2026  
**Repository:** `misssifuna/geekhub-skills-lab`  
**Reviewed branch:** `feature/learner-experience-prototype`  
**Database inspection:** Read-only inspection of the connected Supabase project

## 1. Executive status

The learner-experience branch contains the React client, NestJS API foundation, Supabase migrations, assessment workflows and the CRM learning pathway. The hosted database has 29 recorded migration versions.

The branch now contains 29 migration files whose timestamps and names align with all 29 remote migration records. The two previously mismatched files have been renamed to the versions already recorded by Supabase. Their SQL blob contents were preserved unchanged:

| Previous local filename | Aligned filename | Remote history |
|---|---|---|
| `20261210130000_stage_7_submitted_attempt_response_review.sql` | `20261210094157_stage_7_submitted_attempt_response_review.sql` | `20261210094157` — `stage_7_submitted_attempt_response_review` |
| `20261212150000_publish_crm_fundamentals_pathway.sql` | `20261212143658_publish_crm_fundamentals_pathway.sql` | `20261212143658` — `publish_crm_fundamentals_pathway` |

This is a repository-side filename reconciliation only. It does not apply, repair or alter any database migration.

## 2. Verification of the submitted-response-review migration

The remote definition of `public.get_assessment_attempt_responses(uuid)` was inspected using PostgreSQL's function catalog and `pg_get_functiondef`.

The deployed function definition matches the implementation in the repository migration:

- It requires an authenticated, active, eligible learner.
- It looks up the attempt using both the supplied attempt ID and the authenticated learner ID.
- It allows review only for formal assessments.
- It returns the learner's saved response values and timestamps for the attempt's assessment version.
- It does not return answer keys.
- It locks the attempt row for share while reading responses.

The deployed function is owned by `postgres`, is `SECURITY DEFINER`, and sets an empty search path. Its observed ACL grants execution to `authenticated` and the owner; there is no execution grant to `anon`, `PUBLIC` or `service_role`. The deployed function comment also matches the repository migration's comment.

The database therefore reflects the intended response-review function and access grant in the migration file.

## 3. Verification of the CRM pathway migration

The hosted database contains the expected CRM pathway:

- Title: **CRM Fundamentals and Sales Support**
- Slug: `crm-fundamentals-sales-support`
- Type: `SHARED`
- Status: `PUBLISHED`
- Module: **CRM Fundamentals and Professional Practice**
- Module position: 1
- Lessons: 6, at positions 1 through 6

The pathway's creator matches the UUID specified by the migration. The pathway has a publication timestamp.

The six remote lesson titles and complete `content_markdown` values were compared directly against the six SQL string literals in the repository migration. All six titles and all six content bodies matched exactly. The remote summaries, learning objectives, durations, positions and required flags also match the migration's intended lesson data.

This verifies the migration's substantive pathway, module and lesson effects against the current SQL file. The Supabase migration-history table records version and name rather than a SQL checksum, so it cannot independently prove which exact bytes were submitted to the database at execution time. The live database effects nevertheless match the current migration content.

## 4. Migration-history reconciliation result

The read-only comparison found 29 local migration files and 29 remote migration records. After the two filename alignments:

- Every local migration timestamp has a corresponding remote history version.
- Every remote history version has a corresponding local migration file.
- The two renamed migration files retain their original Git blob contents.
- No migration SQL was edited, replaced or reapplied.

This removes the two known timestamp discrepancies. It does not authorise a migration push, repair, reset or any other database-changing operation. Continue to inspect migration state before any future deployment.

## 5. Stage 6 and Stage 7 naming clarification

The approved architecture defines:

- **Stage 6:** formal examinations, practical assessments, scoring, feedback, trainer review and optional AI-assisted evaluation.
- **Stage 7:** competency recognition, badges, award history and the future certificate foundation.

Several applied migration filenames use the `stage_7_` prefix for AI trainer review, attempt preparation, trainer finalisation, result release and learner attempt history. Those behaviours belong conceptually to the Stage 6 assessment and AI-assistance lifecycle described in the architecture. Stage 7 should remain the competency-recognition and badge layer.

This is a documentation and naming inconsistency. The applied migration filenames were deliberately preserved; only the two mismatched timestamps were aligned with remote history. The Stage 7-prefixed historical files were not renamed.

The two core Stage 6 migrations remain:

- `20261203000100_stage_6_assessment_foundations.sql`
- `20261205000100_stage_6_assessment_attempts_and_results.sql`

The later trainer/AI workflow migrations extend assessment handling; they do not, by their filenames alone, establish that competency badges or awards have been implemented.

## 6. Read-only database observations

The read-only inspection found:

- 29 remote migration records.
- Stage 6 assessment foundation and attempts/results migrations are recorded as applied.
- Assessment, attempt, response, marking and AI-evaluation structures are present.
- The CRM Fundamentals and Sales Support pathway is present and published.
- The expected learner assessment retrieval and formal-result release functions are present.

These observations establish database objects and selected workflow state, not complete end-to-end production readiness. Application tests, access-control tests and live learner sign-in still require separate verification.

## 7. Private-schema RLS finding

The Supabase security advisor flagged five tables in the `assessment_private` schema because Row Level Security (RLS) is disabled:

- `controlled_operations`
- `attempt_operations`
- `review_result_correction_pairs`
- `ai_evaluation_operations`
- `ai_assessor_accounts`

A read-only privilege check found that neither `anon` nor `authenticated` has schema USAGE or direct SELECT, INSERT or UPDATE privileges on these tables. The advisor's broad “fully exposed” description is therefore not supported by those specific grants.

RLS being disabled is still a defence-in-depth concern. Before enabling it, inspect table ownership and the ownership/security properties of the SECURITY DEFINER functions that use these tables. Do not enable RLS blindly: first establish whether trusted internal functions rely on owner privileges or other execution paths.

The follow-up read-only inspection confirmed that all five tables are owned by `postgres`, have no direct client-role grants, and are in a schema for which `anon`, `authenticated` and `service_role` lack USAGE. The relevant private helper functions and public workflow functions are owned by `postgres`, use `SECURITY DEFINER`, set an empty search path, and have restricted EXECUTE ACLs. Their privileged execution model relies on the existing `postgres` owner context, which has `BYPASSRLS`.

A forward-only migration has now been added to the feature branch:

`20261213200000_enable_rls_on_private_assessment_operations.sql`

It enables RLS on the five private tables and adds explanatory table comments. It creates no client policies and changes no grants, function ownership or function definitions. Since the trusted functions run as the table owner, the proposed RLS setting is intended to preserve their existing execution path while adding a default-deny layer to any future direct access.

**This migration is prepared in Git only. It has not been applied to Supabase.** The assessment and AI workflow regression checks still need to be run in a safe test environment before deployment.

## 8. Migration filename hygiene

Four existing migration filenames end in `.sql.sql`. Their version timestamps are present in remote history. This is a naming-quality issue, not a migration-history mismatch. They were not renamed as part of this reconciliation because changing already-applied migration filenames for cosmetic reasons is unnecessary and could introduce avoidable migration-history risk.

## 9. Scope and release boundaries

This review and report did not:

- Apply, repair, reset or otherwise change Supabase migrations.
- Change database tables, functions, grants or RLS policies.
- Merge either open pull request.
- Update `main` or rebase the feature branch onto another branch.
- Change Cloudflare Pages, Render or other production configuration.

The two known local/remote migration timestamp discrepancies have been reconciled on the feature branch. The private-schema ownership and privilege review is documented above. A dedicated regression checklist is available at [`docs/private-assessment-rls-regression-checklist.md`](./private-assessment-rls-regression-checklist.md); it covers migration-level checks, direct-access denial, trusted assessment and AI workflows, negative cases, and release evidence. These tests have not yet been run against an isolated test database. Production readiness and release approval remain separate decisions.
