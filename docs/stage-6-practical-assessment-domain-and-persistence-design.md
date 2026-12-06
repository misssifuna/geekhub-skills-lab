# GeekHub Skills Lab

## Stage 6 — Practical Assessment Domain and Persistence Design

**Status:** Approved design direction; detailed database contract still to be produced  
**Scope:** Practical submissions, resubmissions, trainer reviews, rubric scoring, corrections and result release  
**Design principle:** Preserve evidence and decisions; never silently overwrite assessment history.

---

## 1. Design objectives

The practical assessment workflow must:

1. Preserve every learner submission and resubmission as a distinct record.
2. Allow trainer-requested improvements without consuming another assessment attempt.
3. Keep the maximum number of assessment attempts separate from the maximum number of resubmissions.
4. Associate every review with exactly one submission revision.
5. Preserve original trainer decisions and make corrections auditable.
6. Support numeric, qualitative and hybrid rubrics.
7. Link every released result to the exact submission and review that produced it.
8. Support authorised reopening of terminal decisions, with a recorded reason.
9. Keep formal assessment workflows operational and unchanged.
10. Keep assessment decisions separate from Stage 4 competency recognition.

## 2. Core domain concepts

| Concept | Meaning |
|---|---|
| Assessment | The published assessment definition |
| Assessment version | The exact published configuration used by a learner |
| Attempt | One independently counted assessment participation |
| Submission revision | One identifiable version of the learner's practical work |
| Review cycle | A trainer's evaluation of one submission revision |
| Review version | The original or corrected decision within a review cycle |
| Result release | The authorised publication of an assessment outcome |
| Competency achievement | A separate, authorised recognition decision |

A resubmission is not a new attempt. A review correction is not a new learner submission. A result release is not a competency award.

## 3. Proposed logical data model

This is a logical model, not an instruction to create these exact physical table names without the subsequent database-contract review.

### 3.1 Existing shared entities to retain

Retain the existing:

- `assessments`
- `assessment_versions`
- `assessment_attempts`
- `assessment_practical_tasks`

These remain the shared foundation. The attempt continues to identify the learner, assessment, exact assessment version and attempt number.

The existing maximum-attempt policy remains separate from the practical resubmission policy.

### 3.2 Practical rubric configuration

Introduce versioned rubric configuration.

**Proposed `assessment_practical_rubric_versions`**

| Attribute | Purpose |
|---|---|
| `id` | Rubric version identity |
| `practical_task_id` | Task being assessed |
| `version_number` | Sequential rubric version |
| `scoring_mode` | `NUMERIC`, `QUALITATIVE` or `HYBRID` |
| `status` | Draft, published or retired |
| `created_at` | Creation timestamp |
| `published_at` | Publication timestamp |

**Existing `assessment_practical_task_marking_criteria`**

Retain the existing criterion concept, subject to a migration design that associates each criterion with the applicable rubric version.

Potential attributes to add or formalise:

- `rubric_version_id`
- `criterion_code`
- nullable `maximum_points`
- `position`
- criterion description

**Proposed `assessment_rubric_performance_levels`**

Defines qualitative descriptors available for a criterion.

| Attribute | Purpose |
|---|---|
| `id` | Descriptor identity |
| `criterion_id` | Parent criterion |
| `level_code` | Stable machine-readable value |
| `label` | Human-readable label |
| `description` | Observable performance description |
| `position` | Display order |

Published rubric versions and their criteria/descriptors must be immutable. An amended rubric creates a new version rather than changing the rubric used by an existing attempt.

### 3.3 Practical submission revisions

Replace the single-effective-submission model with a revision-aware model.

**Proposed `practical_submission_revisions`**

| Attribute | Purpose |
|---|---|
| `id` | Submission revision identity |
| `attempt_id` | Parent assessment attempt |
| `revision_number` | Sequential revision number |
| `status` | `DRAFT` or `SUBMITTED` |
| `submission_description` | Learner's explanation |
| `submitted_by` | Authenticated learner |
| `submitted_at` | Submission timestamp |
| `created_at` | Initial record creation |
| `supersedes_submission_id` | Previous revision, if any |

Recommended constraints:

- Unique `(attempt_id, revision_number)`.
- At most one active draft per attempt.
- A submitted revision cannot be edited or deleted.
- The learner must own the attempt.
- The revision must reference the exact assessment version used by that attempt.
- Revision numbers are allocated transactionally.
- A resubmission creates a new record, never an update to a previously submitted revision.

A draft may be edited before submission. Once submitted, its contents and evidence references are locked.

**Proposed `practical_submission_evidence`**

One revision may contain several evidence items.

| Attribute | Purpose |
|---|---|
| `id` | Evidence identity |
| `submission_revision_id` | Parent submission revision |
| `practical_task_id` | Relevant task, where applicable |
| `evidence_type` | File, link, document, image or other supported type |
| `storage_reference` | Private storage object reference |
| `description` | Evidence explanation |
| `uploaded_by` | Authenticated uploader |
| `uploaded_at` | Upload timestamp |

Evidence must be associated with the revision, not merely with the attempt. A later revision must not replace the earlier revision's evidence. Storage access must be separately authorised; a database reference must not make a file publicly accessible.

### 3.4 Practical review cycles

**Proposed `practical_review_cycles`**

A review cycle evaluates exactly one submitted revision.

| Attribute | Purpose |
|---|---|
| `id` | Review cycle identity |
| `submission_revision_id` | Exact submission being reviewed |
| `cycle_number` | Cycle number within the attempt |
| `created_at` | Cycle creation timestamp |

Recommended constraint: unique `(submission_revision_id, cycle_number)`.

A new submission revision receives its own review cycle. A review cycle must never be silently moved to another submission.

**Proposed `practical_review_versions`**

This table preserves the review decision and its corrections.

| Attribute | Purpose |
|---|---|
| `id` | Review version identity |
| `review_cycle_id` | Parent review cycle |
| `version_number` | Sequential review version |
| `decision` | `PASSED`, `NOT_PASSED` or `NEEDS_REVISION` |
| `reviewer_id` | Authenticated trainer |
| `feedback_summary` | Overall trainer feedback |
| `reviewed_at` | Review timestamp |
| `correction_reason` | Required for a corrected version |
| `supersedes_review_version_id` | Previous version, if any |

The original review version remains immutable. A correction creates a new review version, identifying the previous version and recording who made the correction and why.

**Proposed `practical_review_criterion_marks`**

Stores criterion-level evaluation for a particular review version.

| Attribute | Purpose |
|---|---|
| `id` | Mark identity |
| `review_version_id` | Review version |
| `criterion_id` | Rubric criterion |
| `awarded_points` | Nullable numeric mark |
| `performance_level_id` | Nullable qualitative descriptor |
| `assessor_feedback` | Criterion-specific feedback |
| `assessor_id` | Authenticated assessor |
| `marked_at` | Marking timestamp |

Constraints and validation:

- One effective criterion mark per criterion per review version.
- Numeric marks cannot be negative or exceed the criterion maximum.
- Numeric-only criteria require a numeric mark.
- Qualitative-only criteria require an allowed performance level.
- Hybrid criteria follow their published rubric configuration.
- Marks cannot reference criteria outside the rubric version applicable to the assessment.
- Corrected marks belong to a new review version; previous marks remain available.

### 3.5 Feedback

Practical feedback must be connected to the relevant review version.

Feedback may include:

- Overall strengths.
- Areas requiring improvement.
- Criterion-specific observations.
- Required actions before resubmission.
- General trainer guidance.

Feedback should not be stored only against the attempt. That would make it difficult to identify which submission and review it concerns.

The existing formal feedback workflow should retain its current behaviour. Practical feedback can use a dedicated relationship to the practical review version.

### 3.6 Practical result releases

Introduce a practical-specific result release record rather than forcing qualitative-only results into the existing numeric aggregate model.

**Proposed `practical_assessment_result_releases`**

| Attribute | Purpose |
|---|---|
| `id` | Result release identity |
| `attempt_id` | Parent attempt |
| `submission_revision_id` | Exact evaluated submission |
| `review_cycle_id` | Exact review cycle |
| `review_version_id` | Exact decision version |
| `release_number` | Sequential release number |
| `outcome` | Assessment decision |
| `points_earned` | Nullable numeric total |
| `maximum_points` | Nullable numeric maximum |
| `percentage` | Nullable numeric percentage |
| `released_by` | Authorised releasing actor |
| `released_at` | Release timestamp |
| `supersedes_result_id` | Previous release, if applicable |

Rules:

- A result must reference one exact submission revision and review version.
- Only an eligible final decision can be released as a final result.
- `NEEDS_REVISION` is an improvement instruction, not a final pass or fail.
- Numeric totals and percentages are populated only where the rubric supports them.
- Qualitative-only results retain a null numeric score and percentage.
- A subsequent authorised reassessment or correction creates a new release record.
- Previous releases remain preserved and can be marked superseded without deletion.

The existing formal result model remains unchanged.

## 4. Scoring modes

### Numeric

Every criterion requires a numeric mark.

- Points earned = sum of awarded criterion points.
- Maximum points = sum of applicable criterion maximums.
- Percentage = points earned / maximum points × 100.

A percentage is only calculated where the numeric maximum is valid and greater than zero.

### Qualitative

Every criterion requires a valid performance descriptor. The result communicates the trainer's decision and qualitative feedback. It does not create an artificial numeric score or percentage.

### Hybrid

The rubric supports numeric marks and qualitative descriptors according to each criterion's configuration. Only actual numeric marks contribute to numeric totals. Qualitative descriptors remain independently visible in the result.

A rubric's published scoring configuration determines which fields are required. The API must not infer a scoring mode from the values submitted by a trainer.

## 5. Submission and review lifecycle

The proposed practical lifecycle is:

`IN_PROGRESS → SUBMITTED → AWAITING_REVIEW`

From review:

- `NEEDS_REVISION` → `AWAITING_RESUBMISSION`
- `PASSED` → `REVIEWED`
- `NOT_PASSED` → `REVIEWED`

After `AWAITING_RESUBMISSION`, the learner may create another submission revision within the same attempt, subject to the revision limit. The new submission returns the workflow to `AWAITING_REVIEW`.

After a terminal decision, no further revision is permitted unless an authorised trainer explicitly reopens the assessment.

### Reopening

Reopening must record:

- The attempt.
- The previous terminal decision.
- The authorised actor.
- The timestamp.
- The reason.
- The resulting workflow state.

Reopening does not erase the previous review or result release. It permits a new revision and review cycle within the same attempt, unless the applicable policy explicitly requires a new attempt.

## 6. Attempt limits and revision limits

These are independent controls.

**Maximum attempts** controls how many separately counted assessment attempts a learner may make.

**Maximum resubmissions** controls how many additional practical submission revisions are allowed within one attempt.

The assessment version should carry an explicit practical resubmission policy, including:

- Maximum resubmissions.
- Whether the limit can be extended by an authorised trainer.
- Whether an extension requires a reason.
- Whether reopening a terminal decision changes the available revision allowance.

The revision limit must be enforced transactionally. Two concurrent submissions must not bypass it.

The actual numerical revision limit remains a policy decision; this design does not invent one.

## 7. Review corrections and audit history

A correction must never overwrite the original review decision or criterion marks.

A correction operation should:

1. Authenticate the trainer.
2. Confirm the trainer is authorised for the learner's pathway.
3. Identify the exact review cycle.
4. Require a correction reason.
5. Create a new review version.
6. Record the corrected criterion marks and decision.
7. Preserve the previous version.
8. Reconcile any affected result release through an authorised correction operation.

Where an already released result changes, the review correction and corresponding result correction must be committed atomically.

The audit history must identify the original reviewer, correcting actor, timestamps, reasons and superseded records.

## 8. Authorisation and database transaction boundaries

The browser must not write directly to protected assessment tables.

The NestJS API should:

- Derive actor identity from the verified access token.
- Enforce role, pathway and learner scope.
- Forward the caller's JWT for trainer-scoped reads and operations that depend on `auth.uid()`.
- Use service-role execution only for narrowly defined trusted operations.
- Preserve authenticated actor attribution.
- Validate lifecycle transitions and rubric constraints.
- Use controlled database RPCs for protected writes.

The database should enforce final integrity rules, including revision numbering, review-to-submission relationships, immutable submitted records and authorised corrections.

### Required atomic operations

**Submit revision**

- Validate attempt ownership and state.
- Validate the revision limit.
- Lock the attempt for revision allocation.
- Finalise the draft.
- Record submission timestamp and actor.
- Update the workflow state.

**Complete practical review**

- Validate reviewer permissions.
- Validate the exact submission revision.
- Validate all required criterion marks.
- Save the review version.
- Save criterion marks and feedback.
- Record the practical decision.
- Update the workflow state.

**Release practical result**

- Confirm a releasable final decision.
- Confirm all required review data exists.
- Create the release record referencing the exact review version.
- Record the releasing actor and timestamp.

**Correct review/result**

- Require an authorised correction reason.
- Preserve prior records.
- Create the corrected review version.
- Reconcile the result release in the same transaction where required.

No trigger, RLS policy or private operation guard should be disabled to simplify these operations.

## 9. Formal assessment compatibility

The formal assessment workflow should continue using its existing:

- Question responses.
- Automatic marking.
- Manual question marks.
- Formal review recommendations.
- Formal feedback.
- Numeric marking aggregates.
- Result release process.

The practical workflow should not repurpose formal question-mark records to store rubric marks. It should also avoid using a neutral pass threshold or fabricated numeric score merely to satisfy a formal result function.

Shared concepts may be reused where they genuinely match, but practical and formal decision semantics must remain distinct.

## 10. Stage 4 competency recognition boundary

A practical assessment result is evidence of assessed performance. It is not itself a competency award.

The existing authorised competency review process remains authoritative.

A practical result may contribute evidence to a competency review, but:

- A passed assessment must not automatically award a badge.
- An AI suggestion must not award a badge.
- A learner must not self-award recognition.
- A trainer's practical review must not bypass the competency approval workflow.

## 11. Migration and implementation strategy

The implementation should be additive and staged.

### Phase A — Domain contract

- Define practical submission revision types.
- Define review cycle and review version types.
- Define scoring modes and criterion validation.
- Define revision and reopening policies.
- Add practical-specific service contracts.
- Preserve and test existing formal services.

### Phase B — Database design and migration

- Introduce revision-aware submission records.
- Introduce review cycles and review versions.
- Introduce practical criterion marks and feedback relationships.
- Introduce practical result releases.
- Add controlled RPCs and transaction-scoped operation records.
- Add the necessary RLS, grants, constraints and triggers.

Existing practical records must be considered during migration. Where possible, the current submission becomes revision 1 and its current review becomes the first review cycle/version.

Historical corrections that were previously overwritten cannot be reconstructed if their earlier values were never stored. This limitation must be documented rather than concealed.

Do not drop existing structures until the new workflow has been validated and a safe compatibility path has been established.

### Phase C — Application and API

- Implement a dedicated practical-review application service.
- Implement production repository adapters.
- Implement controlled NestJS endpoints and DTOs.
- Keep authenticated trainer identity intact.
- Add idempotency and safe retry handling.

### Phase D — Frontend

- Learner submission and revision history.
- Trainer practical-review queue.
- Rubric-based marking interface.
- Revision requests and improvement guidance.
- Result and feedback history.
- Clear distinction between provisional, released and superseded results.

### Phase E — Verification

Test the full lifecycle using synthetic learners and evidence before using real learner records.

## 12. Acceptance criteria

The practical workflow is not ready for release until tests demonstrate:

- Every submitted revision remains independently retrievable.
- A learner cannot edit a submitted revision.
- A learner cannot submit beyond the configured revision limit.
- A trainer cannot review a revision outside their authorised scope.
- Every review cycle identifies exactly one submission revision.
- Every criterion mark belongs to the correct review version.
- Numeric, qualitative and hybrid scoring behave correctly.
- Qualitative-only results never receive invented numeric totals.
- `NEEDS_REVISION` permits a revision within the same attempt.
- Independent reassessment creates a new attempt and counts against the attempt limit.
- Terminal decisions cannot be reopened without authorisation and a reason.
- Corrections preserve prior decisions and marks.
- Released results identify the exact submission revision and review version.
- Formal assessment tests continue passing.
- No practical assessment decision automatically awards a competency.
- No unauthorised direct database write can bypass the workflow.

## 13. Decisions still requiring explicit policy confirmation

The domain structure is sufficiently defined to proceed to detailed technical contracts. The following values or policies must not be guessed:

1. The default maximum number of resubmissions per attempt.
2. Whether a trainer may extend that limit, and which role may authorise the extension.
3. Whether a terminal `NOT_PASSED` decision may be reopened by the same trainer or requires a higher-level authoriser.
4. Whether all practical tasks must be resubmitted together or whether individual tasks can be revised independently.

## 14. Next technical deliverable

Before writing migration SQL, produce a database contract and migration mapping that identifies, table by table:

- Existing table and constraint.
- Proposed target table or extension.
- Required foreign keys and unique constraints.
- Existing trigger and RLS implications.
- Backfill treatment for existing practical records.
- New RPC operations and their transaction boundaries.

The current database attempt lifecycle does not yet include `AWAITING_RESUBMISSION`. That transition and its guards must be designed deliberately rather than changing only the application status.

**Implementation status:** Design direction approved. No database migrations or application changes are authorised by this document alone.
