# Implementation and Supabase Migration Reconciliation

**Review date:** 13 December 2026  
**Repository:** `misssifuna/geekhub-skills-lab`  
**Reviewed branch:** `feature/learner-experience-prototype`  
**Reviewed branch head:** `a41651ae068f7e9bd05a7d2bba2f072bcabc700d`  
**Database inspection:** Read-only inspection of the connected Supabase project

## 1. Executive status

The learner-experience branch contains the React client, NestJS API foundation, Supabase migrations, assessment workflows and the CRM learning pathway. The hosted database has 29 recorded migration versions. The branch also contains 29 migration files.

Twenty-seven local migration timestamps match the hosted migration history. Two do not:

| Local migration file | Version recorded remotely | Remote migration name |
|---|---|---|
| `20261210130000_stage_7_submitted_attempt_response_review.sql` | `20261210094157` | `stage_7_submitted_attempt_response_review` |
| `20261212150000_publish_crm_fundamentals_pathway.sql` | `20261212143658` | `publish_crm_fundamentals_pathway` |

The remote versions are absent from the local migration directory, while the two local versions are absent from remote history. This is a migration-version alignment issue, not evidence that the SQL itself failed.

**Do not run `supabase db push`, `migration repair`, a reset, or any other migration-changing command until the two entries have been reconciled.** The local files may otherwise be treated as pending migrations.

## 2. What the repository history establishes

The submitted-response-review migration content is present in commit `a0ebff7c800af477886c0712af56f0422af24cfe`, created at 09:41:52 UTC on 10 December. The current branch file has the same Git blob as that commit.

The CRM pathway migration's current content is present in commit `2eb3bf7c4837da6e7780a1bae65fd41cf0861735`, created at 14:36:52 UTC on 12 December. The current branch file has the same Git blob as that commit. That commit contains the correction to create the pathway as DRAFT before publishing it.

The corresponding remote migration versions were recorded seconds after those commits. This is strong timing and history evidence that the local files are related to the migrations applied remotely. However, Supabase migration history records the version and name; it does not provide a checksum of the SQL that was applied. Therefore, this evidence does **not** independently prove byte-for-byte identity between the remote SQL execution and the current files.

### Required reconciliation

Before changing either filename:

1. Verify the actual deployed effect of each migration against the current database.
2. For the response-review migration, compare the deployed function definition and its grants with the SQL in the repository.
3. For the CRM migration, verify the pathway, module and six lesson records created by the migration without exposing learner-specific records.
4. Establish whether the SQL executed remotely is identical to the current committed file.

If identity is established, align the local filenames to the already-recorded remote versions without changing SQL content. If the SQL differs, preserve the applied history and prepare a new forward-only migration for any required correction. Do not edit or replace an already-applied migration to disguise a schema difference.

## 3. Stage 6 and Stage 7 naming clarification

The approved architecture defines:

- **Stage 6:** formal examinations, practical assessments, scoring, feedback, trainer review and optional AI-assisted evaluation.
- **Stage 7:** competency recognition, badges, award history and the future certificate foundation.

Several applied migration filenames use the `stage_7_` prefix for AI trainer review, attempt preparation, trainer finalisation, result release and learner attempt history. Those behaviours belong conceptually to the Stage 6 assessment and AI-assistance lifecycle described in the architecture. Stage 7 should remain the competency-recognition and badge layer.

This is a documentation and naming inconsistency. It is not a reason to rename applied migration files. Preserve their recorded names and versions; clarify their functional classification in architecture and implementation documentation.

The two core Stage 6 migrations remain:

- `20261203000100_stage_6_assessment_foundations.sql`
- `20261205000100_stage_6_assessment_attempts_and_results.sql`

The later trainer/AI workflow migrations extend assessment handling; they do not, by their filenames alone, establish that competency badges or awards have been implemented.

## 4. Read-only database observations

The read-only inspection found:

- 29 remote migration records.
- Stage 6 assessment foundation and attempts/results migrations are recorded as applied.
- Assessment, attempt, response, marking and AI-evaluation structures are present.
- The CRM Fundamentals and Sales Support pathway is present and published.
- The expected learner assessment retrieval and formal-result release functions are present.

These observations establish database objects and selected workflow state, not complete end-to-end production readiness. Application tests, access-control tests and live learner sign-in still require separate verification.

## 5. Private-schema RLS finding

The Supabase security advisor flagged five tables in the `assessment_private` schema because Row Level Security (RLS) is disabled:

- `controlled_operations`
- `attempt_operations`
- `review_result_correction_pairs`
- `ai_evaluation_operations`
- `ai_assessor_accounts`

A read-only privilege check found that neither `anon` nor `authenticated` has schema USAGE or direct SELECT, INSERT or UPDATE privileges on these tables. The advisor's broad “fully exposed” description is therefore not supported by those specific grants.

RLS being disabled is still a defence-in-depth concern. Before enabling it, inspect table ownership and the ownership/security properties of the SECURITY DEFINER functions that use these tables. Do not enable RLS blindly: first establish whether trusted internal functions rely on owner privileges or other execution paths.

No RLS, grants, functions or table definitions were changed during this review.

## 6. Migration filename hygiene

Four existing migration filenames end in `.sql.sql`. Their version timestamps are present in remote history. This is a naming-quality issue, not one of the two version mismatches above. Do not rename applied migration files as a cosmetic cleanup without confirming the Supabase CLI's handling and preserving the exact recorded versions.

## 7. Scope and release boundaries

This review and report do not:

- Apply, repair, reset or otherwise change Supabase migrations.
- Change database tables, functions, grants or RLS policies.
- Merge either open pull request.
- Update `main` or rebase the feature branch onto another branch.
- Change Cloudflare Pages, Render or other production configuration.

The next safe engineering step is to finish the two migration identity checks, then prepare a separate, reviewed branch change to align the local migration history. Security hardening and branch reconciliation should remain independently reviewable.
