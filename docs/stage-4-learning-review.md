# Stage 4 Learning System — Review Record

**Review date:** 27 November 2026  
**Review status:** Static and rollback-only behavioural review completed  
**Release decision:** HOLD — mandatory assurance checks outstanding

## 1. Purpose

This document records the review of the Stage 4 learning pathways and learning operations implementation.

The review assessed the migration SQL and associated rollback-only test suites, identified assurance gaps, and established which checks must pass before permanent migration application.

This review does not authorise code changes, test changes, or database modifications.

## 2. Files reviewed

### Migrations

- `supabase/migrations/20261126000100_learning_pathways.sql`
- `supabase/migrations/20261126000200_learning_operations.sql`

### Test suites

- `supabase/test_learning_pathways.sql`
- `supabase/test_learning_operations.sql`

## 3. Review outcome

No confirmed defects were identified in the reviewed migration SQL or test suites.

The implementation includes:

- Learning pathways, departments, modules, lessons, competencies and enrolments.
- Role- and department-aware access policies.
- Row-level security on the Stage 4 learning tables.
- Database-enforced pathway publication and enrolment rules.
- Curriculum immutability after the first enrolment.
- Controlled learning operations through authenticated RPC functions.
- Competency evidence submission, amendment and review workflows.
- Review-history records for competency decisions and revocations.
- Transactional locking around important enrolment, curriculum and evidence operations.

Both rollback-only test suites passed. Their execution was followed by checks confirming that the Stage 4 tables and temporary test users were not left in the permanent database.

These results support the reviewed behaviour but do not establish complete security or concurrency assurance.

## 4. Test coverage already demonstrated

The existing tests exercise:

- Pathway creation and publication.
- Curriculum changes before enrolment.
- Curriculum mutation restrictions after enrolment.
- Continued curriculum protection after completed and withdrawn enrolments.
- Re-enrolment behaviour.
- Parent-module deletion and associated cascade behaviour.
- Self-enrolment and assigned enrolment.
- Learner eligibility and department-based assignment restrictions.
- Lesson starting and completion.
- Pathway completion requirements.
- Enrolment withdrawal restrictions.
- Competency evidence submission and amendment.
- Competency review decisions and revocation.
- Department trainer review restrictions.
- Creation of competency review-history records.

## 5. Assurance gaps

### GAP-01 — RLS identity isolation

**Priority:** Mandatory release gate

The existing tests exercise important RPC authorization rules, but they do not comprehensively establish table-level isolation under different authenticated identities and roles.

**Required verification:**

- Test access as separate authenticated users.
- Test relevant global and department roles.
- Verify that learners cannot read or modify another learner's restricted records.
- Verify that trainers and supervisors see only records permitted by their authority.
- Verify that direct table access cannot bypass restrictions enforced by RPC functions.
- Include both permitted and denied access cases.

**Pass condition:** The effective table-level access boundaries match the intended role, department and learner ownership rules.

### GAP-02 — Concurrent enrolment and curriculum mutation

**Priority:** Mandatory release gate

The migration uses pathway row locks to coordinate first enrolment and curriculum changes. Existing tests demonstrate the intended behaviour in sequential transactions, but do not establish the outcome under simultaneous transactions.

**Required verification:**

- Run concurrent transactions attempting the first enrolment and a curriculum mutation.
- Test both transaction orderings.
- Confirm that locking serializes the operations.
- Confirm that no curriculum mutation can succeed after an enrolment has committed.
- Confirm that no inconsistent or partially applied state remains after either transaction succeeds or fails.

**Pass condition:** Concurrent operations preserve the curriculum-freeze invariant regardless of transaction ordering.

### GAP-03 — Department lifecycle

**Priority:** Policy decision and targeted testing

The intended behaviour when a department or a learner's department membership is deactivated after publication or enrolment needs to be explicitly established.

**Required follow-up:**

- Inspect the existing department lifecycle and membership representation.
- Agree on the intended access and management behaviour after deactivation.
- Add targeted tests.
- Make implementation changes only if the agreed policy requires them.

### GAP-04 — Historical evidence review

**Priority:** Policy decision and targeted testing

The intended treatment of module-linked competency evidence associated with completed or withdrawn enrolments needs explicit confirmation.

**Required follow-up:**

- Decide whether authorised reviewers may review historical evidence.
- Define the expected behaviour for inactive learners and historical enrolments.
- Test the agreed policy.

### GAP-05 — Review-history integrity assertions

**Priority:** Audit-test improvement

Existing tests establish that review-history records are created, but the assertions should be strengthened.

**Required follow-up:**

Assert the recorded previous status, new status, reviewer identity, revocation reason where applicable, and timestamps.

## 6. Release decision

Permanent application of the Stage 4 migrations is **ON HOLD**.

GAP-01 and GAP-02 are mandatory gates. Both must be tested, pass, and have their results reviewed before permanent Stage 4 migration application is considered.

GAP-03, GAP-04 and GAP-05 remain documented follow-ups. Their policy decisions and targeted tests should be addressed explicitly; any resulting implementation changes require separate approval.

Passing the mandatory checks does not automatically authorise migration application. Migration application remains a separate decision requiring explicit approval.

## 7. Scope limitations

This review was not:

- An independent penetration test.
- A complete security audit.
- A production Supabase configuration review.
- A verification of every possible role and policy combination.
- A concurrency test.
- A production deployment assessment.

The test suites were executed in rollback-only transactions. Their successful completion does not establish that the migrations have been permanently applied.

## 8. Change and approval record

At the time of this review:

- No Stage 4 migration has been permanently applied.
- Rollback-only test execution left no Stage 4 tables or temporary test users behind.
- No review-document or implementation file has been modified as part of the review.
- No Git staging, commit, reset or restore operation has been performed.
- No database modification has been authorised by this review.

Any future changes to implementation files, test files or database state must receive separate, explicit approval.

---

**Review conclusion:** The reviewed Stage 4 implementation has passed its existing rollback-only behavioural tests, with no confirmed defects identified during static review. Permanent application remains on hold pending successful RLS identity-isolation and concurrency assurance checks.
