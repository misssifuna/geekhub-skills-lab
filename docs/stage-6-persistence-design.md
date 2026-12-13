# Stage 6 — Assessment Persistence Design

**Status:** Proposed — pending technical review and implementation approval  
**Stage:** 6 — Assessment, Scoring, Feedback and AI Assistance  
**Depends on:** Stage 4 competency evidence and review workflow  
**Scope:** Logical persistence architecture; no database changes authorised by this document

---

## 1. Purpose

This document defines the proposed persistence architecture for formal examinations and practical assessments in GeekHub Skills Lab.

It translates the Stage 6 domain contracts into a logical data model while preserving:

- Assessment version history and historical attempt traceability.
- Separation of learner-facing content from protected marking information.
- Reliable recording of learner responses and practical submissions.
- Transparent marking, scoring, feedback and assessment decisions.
- The existing Stage 4 competency evidence and authorised review process.
- Human authority over assessment decisions and competency recognition.

This is a design proposal. It does not authorise SQL changes, migrations, database writes, production deployment or external AI integrations.

## 2. Architectural principles

### 2.1 Version-specific assessment content

An assessment is a reusable identity. Its versions contain the actual content presented to learners.

Every attempt must reference an exact assessment version.

Published versions are immutable. Changes to published content require a new version. Historical attempts must continue to resolve to the original questions, options, tasks, marking configuration and competency mappings.

### 2.2 Separate assessment from competency recognition

An assessment result is not a competency achievement.

Assessment evidence may contribute to one or more competencies through an explicit mapping to an exact assessment version. The existing Stage 4 competency evidence and review workflow remains authoritative for recognition.

Passing an assessment must never directly insert or update a competency achievement.

### 2.3 Human accountability

- Objective questions may be automatically marked using approved marking rules.
- Written responses requiring judgement must be assessed by an authorised human.
- Trainers make and record practical assessment decisions.
- A trainer's practical assessment decision is final for that assessment.
- Competency recognition remains subject to the separate authorised Stage 4 review process.
- AI may assist with feedback or analysis but cannot make final assessment or competency decisions.

### 2.4 Least privilege

Learners must only access their own attempts, responses, submissions and released results.

Protected answer keys and marking guidance must not be available through learner-facing queries.

Trainer, reviewer, supervisor and administrator access must follow their defined responsibilities and the existing role and department security model.

## 3. Proposed logical data model

The following entities are proposed. These are logical records, not approved SQL table definitions.

### 3.1 Assessment identity

**`assessments`**

Represents the reusable assessment identity.

Proposed attributes:

- `id`
- `title`
- `description`
- `kind` — `FORMAL_EXAM` or `PRACTICAL`
- `status` — `DRAFT`, `PUBLISHED` or `ARCHIVED`
- `created_by`
- `created_at`
- `updated_at`

An assessment may have multiple versions over its lifetime.

### 3.2 Assessment versions

**`assessment_versions`**

Represents a specific, historically identifiable version of an assessment.

Proposed attributes:

- `id`
- `assessment_id`
- `version_number`
- `status` — `DRAFT`, `PUBLISHED` or `ARCHIVED`
- `published_at`
- `published_by`
- `created_at`
- `created_by`

Constraints and behaviour:

- Version numbers must be positive and unique within an assessment.
- A version belongs to exactly one assessment.
- Only draft versions may be edited.
- Published versions cannot be modified.
- Archived versions are terminal.
- New attempts require both the assessment and version to be published.
- Historical attempts retain their original version reference.

Publishing should validate the complete version, including its content, answer keys, marking configuration and competency mappings.

### 3.3 Formal examination content

**`assessment_questions`**

Stores the question definitions belonging to an exact assessment version.

Proposed attributes:

- `id`
- `assessment_version_id`
- `question_type`
- `prompt`
- `points`
- `position`
- `required`
- `created_at`

**`assessment_question_options`**

Stores selectable options for objective questions.

Proposed attributes:

- `id`
- `question_id`
- `option_text`
- `boolean_value` — nullable; used for true/false questions
- `position`

Option identifiers must be stable within the question. True/false options must be represented explicitly rather than inferred from their display order.

Question and option records become immutable when their parent version is published.

### 3.4 Protected answer keys

**`assessment_answer_keys`**

Stores marking information separately from learner-facing question content.

Proposed attributes:

- `question_id`
- `explanation`
- `created_at`
- `updated_at`

The answer key is one-to-one with an applicable question.

**`assessment_answer_key_options`**

Stores the correct selectable options associated with an answer key.

Proposed attributes:

- `question_id`
- `option_id`
- `created_at`

Each option reference must identify an option belonging to the same question. Database-level relational constraints must enforce this relationship. This avoids relying on an array of identifiers that cannot independently guarantee question-option ownership.

Security requirements:

- Learner-facing queries must never return answer keys.
- Learners must not have direct access to this entity.
- Access must be restricted to trusted marking services and explicitly authorised assessment personnel.
- RLS and database privileges must enforce the separation.
- Application-level omission of answer keys is not sufficient security.
- Answer keys must remain immutable after publication.

Short-answer questions do not require selectable correct-option identifiers.

### 3.5 Practical assessment content

**`practical_assessment_tasks`**

Stores practical tasks associated with an exact assessment version.

Proposed attributes:

- `id`
- `assessment_version_id`
- `title`
- `instructions`
- `expected_deliverables`
- `position`
- `required`
- `created_at`

Task definitions are immutable after publication.

### 3.6 Assessment-to-competency mappings

**`assessment_version_competencies`**

Maps an exact assessment version to the competencies it is intended to support.

Proposed attributes:

- `id`
- `assessment_version_id`
- `competency_id`
- `requirement` — `REQUIRED` or `OPTIONAL`
- `evidence_purpose`
- `created_at`
- `created_by`

Relationship:

- One assessment version may map to multiple competencies.
- One competency may receive evidence from multiple assessment versions.
- Each mapping must target an exact assessment version.
- Duplicate competency mappings within the same version are prohibited.
- Database-level uniqueness must enforce `(assessment_version_id, competency_id)`.

The mapping describes intended evidence contribution. It does not establish learner completion or competency achievement.

The existing `competencies` records remain the source of competency identity. No replacement competency table is proposed.

### 3.7 Learner attempts

**`assessment_attempts`**

Records an individual learner's attempt against an exact assessment version.

Proposed attributes:

- `id`
- `learner_id`
- `assessment_version_id`
- `attempt_number`
- `status`
- `started_at`
- `submitted_at`
- `completed_at`
- `created_at`
- `updated_at`

The assessment kind should be resolved through the referenced assessment version rather than independently maintained as conflicting data.

Proposed lifecycle:

- `IN_PROGRESS`
- `SUBMITTED`
- `AUTO_GRADED`
- `AWAITING_REVIEW`
- `REVIEWED`

Attempt creation must verify that the assessment and version are published and that the learner is eligible to participate.

The attempt must retain its version reference permanently.

The final policy for attempt limits, retakes and numbering remains to be confirmed.

### 3.8 Objective and written responses

**`assessment_attempt_responses`**

Stores responses to individual questions.

Proposed attributes:

- `id`
- `attempt_id`
- `question_id`
- `response`
- `saved_at`
- `created_at`
- `updated_at`

The response representation must support:

- Single-choice answers.
- Multiple-choice answers.
- True/false answers.
- Short written answers.

The system must validate that each question belongs to the assessment version referenced by the attempt.

A learner must not submit responses to questions from another assessment or version.

The final policy for response amendments after submission must be defined before implementation.

### 3.9 Practical submissions

**`practical_assessment_submissions`**

Stores the single effective practical submission for an assessment attempt.

Proposed attributes:

- `id`
- `attempt_id` — unique; one effective submission per attempt
- `submission_description`
- `evidence_reference`
- `submitted_at`
- `created_at`
- `updated_at`
- `updated_by` — nullable until an update occurs
- `update_reason` — nullable until an update occurs

Practical submissions are separate from formal examination responses.

Permitted resubmissions or corrections update the effective submission record rather than creating mandatory historical submission versions. Updates must record who made the change, when it occurred and why.

Evidence references must point to approved internal storage or another explicitly authorised evidence source.

Security requirements:

- Private evidence must not be exposed through public URLs.
- Access must be checked against the owning learner, authorised trainer and applicable reviewer permissions.
- Permitted resubmissions and corrections update the effective submission record.
- Updates must record who made the change, when it occurred and why.
- External transmission of real learner evidence requires separate approval.

A separate append-only submission history or mandatory submission-version table is not required.

### 3.10 Question-level marking

**`assessment_question_marks`**

Stores marks awarded to individual questions.

Proposed attributes:

- `id`
- `attempt_id`
- `question_id`
- `points_earned`
- `maximum_points`
- `marking_method`
- `marked_by` — nullable for system-generated objective marks
- `marked_at`
- `marking_notes`
- `updated_at`
- `updated_by` — nullable until a correction occurs
- `update_reason` — nullable until a correction occurs

Marking methods should distinguish automatic marking from human marking.

Constraints:

- One effective mark is maintained per question for each attempt, enforced by uniqueness on `(attempt_id, question_id)`.
- Earned marks cannot be negative or exceed the maximum.
- The question must belong to the attempt's assessment version.
- Short-answer marks require human assessment.
- Marking records must be attributable to their source.
- Authorised corrections update the effective mark and record who changed it, when and why.

Mandatory append-only mark history is not required.

### 3.11 Assessment reviews

**`assessment_attempt_reviews`**

Stores the assessment-level human decision and feedback.

Proposed attributes:

- `id`
- `attempt_id`
- `reviewer_id`
- `decision`
- `feedback`
- `reviewed_at`
- `created_at`
- `updated_at`
- `updated_by` — nullable until a correction occurs
- `update_reason` — nullable until a correction occurs

Maintain one effective assessment review per attempt, enforced by uniqueness on `attempt_id`. Authorised corrections update the effective decision and feedback, recording who changed them, when and why.

Supported decisions:

- `PASSED`
- `NOT_PASSED`
- `NEEDS_REVISION`

For practical assessments:

- The trainer evaluates the submitted work.
- The trainer records the decision and feedback.
- The trainer's decision is final for the practical assessment.
- No second assessment approver is required before releasing that assessment outcome.
- A separate competency review may still be required.

For formal examinations, human review is used where written responses or other criteria require human judgement.

The system must distinguish an assessment review from a competency evidence review.

### 3.12 Assessment results

**`assessment_attempt_results`**

Stores the final assessment outcome released to the learner.

Proposed attributes:

- `id`
- `attempt_id`
- `score_earned`
- `score_available`
- `score_percentage`
- `pass_threshold`
- `outcome`
- `feedback`
- `graded_at`
- `released_at` — nullable until the result is released
- `created_at`
- `updated_at`
- `updated_by` — nullable until a correction occurs
- `update_reason` — nullable until a correction occurs

Maintain one effective result per attempt, enforced by uniqueness on `attempt_id`. Authorised corrections update the effective result and record who made the change, when and why.

A result may have no numerical score where a practical assessment is evaluated qualitatively.

Results must be consistent with the underlying question marks, marking rules and applicable assessment decision.

A result must not be released while required human marking or review remains incomplete.

The result must remain linked to the exact attempt and therefore its exact assessment version.

## 4. Relationships

The principal relationships are:

```text
assessments
    |
    +---- assessment_versions
                |
                +---- assessment_questions
                |          |
                |          +---- assessment_question_options
                |          |
                |          +---- assessment_answer_keys [protected]
                |                     |
                |                     +---- assessment_answer_key_options
                |
                +---- practical_assessment_tasks
                |
                +---- assessment_version_competencies
                |
                +---- assessment_attempts
                           |
                           +---- assessment_attempt_responses
                           |
                           +---- practical_assessment_submissions
                           |
                           +---- assessment_question_marks
                           |
                           +---- assessment_attempt_reviews
                           |
                           +---- assessment_attempt_results

assessment_version_competencies
    |
    +---- existing competencies

```

## 5. Assessment workflows

### 5.1 Formal examination

1. An authorised creator prepares a draft assessment.
2. Questions, options, answer keys, marking rules and competency mappings are configured.
3. The complete version is validated.
4. An authorised person publishes the version.
5. An eligible learner starts an attempt.
6. Responses are saved against the attempt.
7. The learner submits the attempt.
8. Objective questions are automatically marked where permitted.
9. Written responses requiring judgement are sent for human marking.
10. The system calculates the result when all required marking is complete.
11. The result is released to the learner.
12. Relevant evidence may enter the existing competency-review process.

### 5.2 Practical assessment

1. An authorised creator publishes a practical assessment version.
2. An eligible learner starts the attempt.
3. The learner completes the tasks and submits the work.
4. The submission and evidence references are recorded.
5. An authorised trainer evaluates the submission.
6. The trainer records `PASSED`, `NOT_PASSED` or `NEEDS_REVISION`, together with feedback.
7. The trainer's decision becomes the final practical assessment outcome.
8. The result is released to the learner.
9. Where applicable, the evidence proceeds through the existing Stage 4 review workflow.

A second assessment approver is not required before releasing a practical assessment outcome.

A practical assessment decision must not automatically create, approve, revoke or modify a competency achievement.

## 6. Stage 4 integration boundary

The existing Stage 4 competency model remains authoritative.

Existing records include:

- `competencies`
- `module_competencies`
- `competency_achievements`
- `competency_review_history`

Existing evidence submission, amendment and review RPCs remain the authorised route for competency evidence decisions.

Stage 6 may provide assessment outcomes and evidence references to that workflow, but must not bypass it.

In particular:

- Assessment passing does not equal competency achievement.
- Assessment failure does not automatically revoke an existing competency.
- Assessment feedback is not a competency reviewer decision.
- A trainer's practical assessment authority does not automatically grant authority to approve competency achievements.
- Competency review history must remain auditable.

The mechanism for transferring assessment evidence into Stage 4 must be designed and reviewed before implementation. It must not duplicate or weaken existing review controls.

## 7. Security and access control

RLS and database permissions must be designed before persistence implementation.

### Learners

May:

- Read published assessments available to them.
- Start eligible attempts.
- Read and update their own permitted in-progress responses.
- Submit their own practical work.
- Read their own released results and feedback.

Must not:

- Read protected answer keys.
- Read another learner's attempts or submissions.
- Change submitted responses or marks outside an authorised workflow.
- Approve their own assessment or competency outcomes.

### Trainers

May, subject to assigned responsibilities:

- Access assessment content needed for delivery.
- Review assigned learner submissions.
- Mark eligible written responses.
- Record practical assessment decisions and feedback.

A trainer role must not automatically grant global access to all learner evidence.

### Competency reviewers

May review competency evidence through the existing Stage 4 permissions and workflow.

Assessment review permissions must not silently expand competency approval permissions.

### Supervisors

May oversee permitted learner progress and operational status.

Supervision does not automatically grant marking or competency approval authority.

### Administrators

May manage authorised system configuration and assessment administration.

Administrative access must not bypass audit requirements or silently alter historical assessment outcomes.

### Database safeguards

- Apply RLS to all learner-sensitive assessment records.
- Audit existing broad role policies before adding new policies.
- Use least-privilege grants.
- Protect answer keys independently from learner-facing content.
- Use secure functions for sensitive state transitions.
- Apply explicit ownership and `search_path` controls to security-definer functions.
- Validate role, learner identity, attempt ownership and version consistency server-side.
- Record meaningful audit metadata for decisions and changes.
- Do not rely solely on client-side validation.

No security policy should be weakened to simplify assessment integration.

## 8. Auditability and controlled updates

The persistence design must preserve the integrity of published assessment content and maintain an accurate current record of each learner's assessment outcome.

The system must retain or reliably identify:

- The exact assessment version presented to a learner.
- The questions and practical tasks included in that version.
- The learner's effective submitted responses and practical evidence references.
- The effective marks awarded and the marking method.
- The identity of the human marker or trainer.
- The effective assessment decision and feedback.
- The result currently released to the learner.

### Controlled update policy

- Published assessment versions and their constituent content remain immutable.
- Draft responses may be edited while an attempt is in progress.
- Permitted practical resubmissions update the effective submission record.
- Authorised mark corrections update the effective mark.
- Authorised review corrections update the effective assessment decision and feedback.
- Authorised result corrections update the effective released result.
- Each correction must record the responsible person, timestamp and reason.
- Appropriate permissions must be enforced server-side.
- Updates must not silently bypass the assessment lifecycle or alter competency decisions.

The design does not require append-only history or a separate version record for every submission, mark, review or result.

Retention, deletion, privacy and correction requirements must be considered before implementation.

## 9. AI integration boundary

AI assistance remains provider-independent.

Potential future uses include:

- Drafting feedback suggestions.
- Supporting rubric interpretation.
- Identifying areas requiring trainer attention.
- Summarising learner progress.

AI must not:

- Make final practical assessment decisions.
- Approve competency achievements.
- Change assessment marks without authorised human action.
- Access protected answer keys through learner-facing interfaces.
- Receive real learner evidence through an external provider without separate approval.

The initial implementation should use mock providers and synthetic data.

## 10. Implementation sequence

The proposed implementation sequence is:

1. Review and approve the logical persistence model.
2. Reconcile the proposal with the existing Supabase schema, migrations, RLS policies and RPCs.
3. Produce a detailed relational schema specification.
4. Complete a security and permissions review.
5. Review database constraints, indexes, lifecycle transitions and audit requirements.
6. Obtain separate approval for database migrations.
7. Implement and test approved migrations locally.
8. Build repository and service layers using the existing TypeScript domain contracts.
9. Integrate the assessment workflow with the existing learner experience.
10. Test access isolation, lifecycle enforcement, historical integrity and Stage 4 integration.
11. Review release readiness before production deployment.

Each phase must preserve unrelated working-tree changes and existing security controls.

## 11. Settled policy decisions

The following policies have been approved and must guide the detailed relational schema.

### 11.1 Attempts and retakes

- Attempt numbering is continuous across all published versions of an assessment.
- A learner may take a maximum of five attempts per assessment.
- Only attempts one and two count towards the official assessment score and pass decision.
- Attempts three to five are practice and improvement attempts.
- A new attempt may begin only after the previous attempt has been submitted and its result released.
- Attempts beyond the five-attempt limit are not permitted unless the policy is formally revised.
- Every attempt remains linked to its exact assessment version.

### 11.2 Formal examination amendments

- Submitted formal examination responses are locked by default.
- An authorised administrator may exceptionally reopen an attempt.
- Reopening records the authorising person, timestamp and reason.
- Subsequent amendments must identify who made them.
- Reopening must not silently erase the original submission state.

### 11.3 Formal examination review and release

- Objective questions are automatically marked.
- Subjective questions receive manual trainer marking.
- A provisional score is calculated after all required marking is complete.
- The trainer reviews the marking and recommends the result.
- The result is released after the required review.
- Corrections after release require authorised action and a recorded reason.

### 11.4 Stage 4 competency evidence

- Assessment versions map explicitly to competencies.
- Completed assessments may provide competency evidence.
- Evidence links to the exact assessment version, attempt and result.
- Evidence enters the existing Stage 4 pending-review workflow.
- An authorised reviewer makes the final competency decision.
- Passing an assessment does not automatically award a competency.

### 11.5 Access and permissions

- Learners access their own permitted assessment records and released results.
- Trainers access assigned assessments and learners within their authorised scope.
- Authorised reviewers access competency evidence and reviews within their scope.
- Supervisors have read-only oversight of assigned learners.
- Administrators manage assessment configuration and authorised exceptional actions.
- Answer keys and unreleased results remain protected.
- Database policies and server-side functions enforce permissions.

### 11.6 Marking configuration

- Objective questions support configurable marks and partial credit.
- Subjective questions support trainer-defined marking criteria and maximum marks.
- Formal examinations support configurable pass thresholds.
- Practical assessments support configurable rubrics and qualitative criteria.
- The trainer's practical assessment decision is final for that assessment; no second approver is required.
- Qualitative outcomes are supported where numerical scores are unsuitable.
- Published marking rules and thresholds are immutable for that version.

### 11.7 Audit and controlled corrections

- Important records retain creation timestamps and creator identity where applicable.
- Corrections record who made the change, when it occurred and why.
- Authorised markers and reviewers may correct records within their permissions.
- Released-result corrections require an administrator or specifically authorised senior reviewer.
- Original assessor and result-release identities are retained.
- Published assessment versions are immutable; changes require a new version.
- Mandatory append-only history for submissions, marks, reviews and results is not required.

### 11.8 Retention, deletion and privacy

- Assessment evidence and supporting files are access-restricted.
- Learners cannot delete submitted attempts or released results themselves.
- Authorised deletion or anonymisation must comply with applicable privacy obligations.
- Records needed for legitimate audit, disputes or competency verification must be protected.
- Retention and deletion actions are documented and access-controlled.
- No identifiable learner evidence is sent to external AI providers without separate approval.
- Retention periods are governed by GeekHub's approved records-retention policy.

These approved policies must be reflected in the detailed relational schema, security review and implementation tests.

## 12. Approval boundaries

This document does not authorise:

- Creating or modifying database tables.
- Writing or applying Supabase migrations.
- Changing RLS policies or database grants.
- Creating or modifying database functions or RPCs.
- Writing assessment records to a database.
- Installing an external AI provider.
- Sending real learner information or evidence to external services.
- Deploying changes to production.

Those activities require separate review and explicit approval.

---

**End of proposed Stage 6 persistence design.**
