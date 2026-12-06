# Supabase Migration Reconciliation Report

**Project:** GeekHub Skills Lab  
**Supabase project ref:** `finukwbrtwjvhoonykkl`  
**Region:** `eu-central-1`  
**Reconciliation date:** 7 December 2026  
**Scope:** Read-only comparison of local migration files, remote migration history, and selected remote schema objects.

## 1. Executive summary

The remote Supabase project contains **four migration-history records**. These correspond by migration name to the first four local migrations, but their remote version identifiers differ from the local filenames.

The later local migrations reviewed in this reconciliation are **not deployed remotely**. Their corresponding migration-history records and distinctive schema objects were absent from the read-only checks.

The remote project therefore reflects the initial identity, organisation, security, onboarding, and avatar-storage foundation only. It does not currently reflect the later role-management, department-management, learning-pathway, learning-operations, or Stage 6 assessment work reviewed here.

**No database changes, migration-history repairs, migration-file edits, or deployments were performed as part of this reconciliation.**

## 2. Remote migration history

The remote `supabase_migrations.schema_migrations` table contained these four records:

| Remote version | Migration name |
|---|---|
| `20261122154311` | `identity_and_organisation` |
| `20261122154317` | `security_hardening` |
| `20261122154327` | `onboarding_and_profile_management` |
| `20261122154332` | `ensure_member_avatars_bucket` |

The corresponding local migration filenames use different version identifiers:

| Migration | Local version | Remote version | Comparison result |
|---|---:|---:|---|
| `identity_and_organisation` | `20261110000100` | `20261122154311` | SQL structure and content reviewed; appears equivalent, but exact byte-for-byte equality was not established |
| `security_hardening` | `20261120000100` | `20261122154317` | Exact SQL content match |
| `onboarding_and_profile_management` | `20261120165150` | `20261122154327` | Substantive operations match; formatting differs |
| `ensure_member_avatars_bucket` | `20261120172959` | `20261122154332` | Exact SQL content match |

Supabase migration history uses version identifiers. Matching names and SQL content do not make two different version identifiers the same history entry. The local/remote version discrepancy should therefore remain visible and be assessed deliberately before any future migration-history operation.

## 3. Later local migrations: remote deployment checks

For each migration below, read-only queries checked the remote migration history and distinctive tables, functions, triggers, or schema objects introduced by that migration.

| Local migration | Main scope | Remote finding |
|---|---|---|
| `20261124211854_role_management.sql` | Role-change guards and role assignment/change/removal RPCs | Not deployed; no matching history entry, distinctive functions, or guard trigger found |
| `20261125000100_restrict_role_guard_function.sql` | Restricts execution of the role guard function | Not deployed; version absent and referenced guard function/trigger absent |
| `20261125215412_department_management.sql` | Department visibility, membership guards, and department/role RPCs | Not deployed; no matching history entry, distinctive functions, or relevant guard triggers found |
| `20261126000100_learning_pathways.sql` | Learning pathways, modules, lessons, competencies, enrolments, and progress | Not deployed; no matching history entry, learning tables, distinctive functions, or triggers found |
| `20261126000200_learning_operations.sql` | Learning enrolment, lesson, competency evidence, and review operations | Not deployed; no matching history entry, review-history table, or distinctive RPCs found |
| `20261203000100_stage_6_assessment_foundations.sql` | Assessment definitions, versions, questions, answer keys, practical tasks, and controlled publication | Not deployed; no matching history entry, assessment foundation tables, private schema, distinctive functions, or triggers found |
| `20261205000100_stage_6_assessment_attempts_and_results.sql` | Attempts, responses, submissions, marking, reviews, feedback, results, and AI evaluation workflow | Not deployed; no matching history entry, attempt/results/AI tables, private schema objects, distinctive functions, or triggers found |

### Important distinction: existing base tables

The remote project does contain `departments`, `member_departments`, and `role_assignments`. Those tables were created by the initial identity-and-organisation foundation. Their presence is **not** evidence that the later department-management or role-management migrations were deployed.

## 4. Remote schema baseline

The final baseline read-only query returned:

| Inventory item | Remote count/status |
|---|---:|
| Migration-history records | 4 |
| Tables in `public` | 5 |
| Functions in `public` | 5 |
| Triggers in `public` | 3 |
| `assessment_private` schema | Absent |

The five remote public tables were:

- `departments`
- `member_departments`
- `onboarding_progress`
- `profiles`
- `role_assignments`

The earlier table inventory showed row-level security enabled on all five tables. At the time of inspection, `profiles` and `role_assignments` each contained two rows; the other three tables contained zero rows. These row counts are a point-in-time observation, not a data-integrity assessment.

## 5. Interpretation and risks

1. **Migration version drift:** The four initial local migrations have version identifiers different from their remote history counterparts. This must be considered before attempting to reconcile migration history.
2. **Local schema is ahead of remote:** The later role, department, learning, and assessment migrations reviewed here are local-only from the remote project's perspective.
3. **Do not infer deployment from filenames or table presence:** Deployment conclusions were based on remote history and checks for distinctive objects, not merely on local filenames or pre-existing base tables.
4. **Assessment functionality is not available from the inspected remote schema:** The assessment foundations, attempts/results, and AI evaluation objects checked for were absent.
5. **This report is not a deployment plan:** It does not prescribe baselining, migration repair, version renaming, or applying migrations. Those actions require a separate review and explicit approval.

## 6. Recommended next step

Before any deployment is considered, perform a separate, reviewed migration-readiness exercise. It should establish the intended canonical migration history, verify the exact local files and their order, inspect dependencies and current remote policies/data, and define a tested recovery strategy. Keep that exercise separate from this read-only reconciliation.

## 7. Read-only assurance and limitations

- Remote checks used read-only inspection queries.
- No migration was applied.
- No remote schema, data, or migration-history record was changed.
- No local migration file was edited during the reconciliation.
- The exact byte-for-byte comparison was confirmed for the security-hardening and avatar-bucket migrations. The identity migration was reviewed structurally/content-wise, and the onboarding migration was compared for substantive operations; those two were not certified as byte-identical.
- Findings describe the project state observed on 7 December 2026 and should be rechecked before future deployment decisions.

---
*Prepared for GeekHub Skills Lab project documentation.*
