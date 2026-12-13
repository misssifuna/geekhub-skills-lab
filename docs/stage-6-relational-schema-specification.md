# Stage 6: Relational Schema Specification

**Project:** GeekHub Skills Lab  
**Stage:** 6 — Assessment, Scoring, Feedback and AI Assistance  
**Status:** Proposed relational design for review  
**Depends on:** Stage 6 architecture, technical specification and persistence design  
**Database:** Supabase / PostgreSQL

---

## 1. Purpose and scope

This document translates the approved Stage 6 architecture and persistence decisions into a proposed relational database design.

It identifies:

- Existing learning-domain tables that Stage 6 must integrate with.
- New assessment-domain tables and their relationships.
- Primary keys, foreign keys, uniqueness rules and important constraints.
- Assessment versioning and attempt lifecycle.
- Formal and practical assessment persistence.
- Marking, review, result release and correction.
- Version-specific competency mapping.
- Assessment assignment and role-based access.
- Row-level security and controlled database operations.
- Privacy, retention and audit requirements.

This is a schema specification, not executable SQL.

No database changes, migrations, RLS changes, grants, functions or RPCs are authorised by this document alone.

## 2. Design principles

The relational model must preserve these principles:

1. Published assessment versions are immutable.
2. Every attempt references exactly one published assessment version.
3. Attempt numbering is continuous across versions of the same assessment.
4. Each assessment permits a maximum of five attempts.
5. Only attempts one and two count towards the official assessment score and pass decision. Attempts three to five are for practice and improvement.
6. A new attempt cannot begin until the preceding attempt has been submitted and its result released.
7. Formal examinations support objective automatic marking and subjective trainer marking.
8. Practical assessments support submissions, rubric-based marking and a trainer's final assessment decision.
9. A trainer's practical assessment decision is final for that assessment. No second approver is required before its result is released.
10. Formal assessment review and result release remain distinct operations.
11. Assessment results may contribute evidence to existing Stage 4 competency reviews, but do not automatically award competencies.
12. Effective submissions, marks, reviews and results may be corrected through authorised updates. Corrections record who made the change, when and why.
13. AI may assist with feedback and analysis but cannot make final assessment or competency decisions.
14. Learners must never gain access to answer keys or unreleased results.
15. Access must be enforced by database policies and controlled server-side operations, not merely by hiding interface controls.

## 3. Existing database structures

The following structures already exist and should be reused.

### 3.1 Identity and role model

The existing `public.app_role` enum contains:

- `ADMIN`
- `TRAINER`
- `SUPERVISOR`
- `LEARNER`

Role assignments may be global or department-specific. A global assignment has a null `department_id`.

Existing access helpers include:

- `learning_member_is_active(member_id)`
- `learning_has_global_role(member_id, role)`
- `learning_has_department_role(member_id, department_id, role)`
- `learning_is_eligible_learner(member_id)`
- `learning_can_view_pathway(pathway_id)`
- `learning_can_manage_pathway(pathway_id)`
- `learning_can_view_pathway_learner(pathway_id, learner_id)`
- `learning_can_review_pathway_learner(pathway_id, learner_id)`

These helpers should be reused where their existing meaning matches the required Stage 6 operation.

They must not be treated as a complete assessment-authorisation system. In particular, pathway visibility does not prove that a trainer has been assigned to a particular assessment or learner.

### 3.2 Existing learning and competency tables

| Existing table | Stage 6 relationship |
|---|---|
| `profiles` | Learners, trainers, reviewers and other actors |
| `role_assignments` | Global and departmental roles |
| `member_departments` | Department membership |
| `departments` | Department scope |
| `learning_pathways` | Learning pathway context |
| `pathway_departments` | Department-to-pathway association |
| `learning_modules` | Module context |
| `module_competencies` | Existing module-to-competency mapping |
| `pathway_enrolments` | Learner enrolment and pathway scope |
| `competencies` | Shared competency catalogue |
| `competency_achievements` | Authoritative competency evidence and review status |
| `competency_review_history` | Existing competency decision history |

Stage 6 must not create a parallel competency catalogue or replace the Stage 4 evidence-review workflow.

### 3.3 Existing competency workflow

The existing controlled operations are:

- `learning_submit_competency_evidence`
- `learning_amend_competency_evidence`
- `learning_review_competency_evidence`

The existing review operation controls competency decisions and records review history.

Stage 6 should integrate released assessment evidence into this workflow. A passing assessment is evidence that may support a competency decision; it is not itself an authorised competency award.

## 4. Proposed assessment-domain tables

The following tables are proposed new Stage 6 structures.

### 4.1 `assessments`

Represents the stable identity of an assessment across its published versions.

Proposed columns:

| Column | Type | Purpose |
|---|---|---|
| `id` | uuid, primary key | Assessment identity |
| `slug` | text, unique | Stable machine-readable identifier |
| `title` | text | Assessment title |
| `description` | text, nullable | Assessment description |
| `assessment_type` | enum | `FORMAL` or `PRACTICAL` |
| `status` | enum | Draft, active or archived lifecycle |
| `maximum_attempts` | integer | Defaults to 5 |
| `official_attempt_limit` | integer | Defaults to 2 |
| `created_by` | uuid, FK to profiles | Creator |
| `created_at` | timestamptz | Creation time |
| `updated_at` | timestamptz | Last update time |

Constraints:

- `maximum_attempts` must be positive and must not exceed the approved policy limit of five.
- `official_attempt_limit` must be positive and no greater than `maximum_attempts`.
- The approved default policy is five attempts, of which the first two count officially.
- Changes to attempt policy must not silently alter the rules governing attempts already in progress or completed. A formally approved policy revision and its effective scope must be defined before implementation.

### 4.2 `assessment_versions`

Stores versioned assessment content and marking configuration.

Proposed columns:

| Column | Type | Purpose |
|---|---|---|
| `id` | uuid, primary key | Version identity |
| `assessment_id` | uuid, FK to assessments | Parent assessment |
| `version_number` | integer | Sequential version number |
| `status` | enum | `DRAFT`, `PUBLISHED` or `RETIRED` |
| `instructions` | text | Candidate instructions |
| `duration_minutes` | integer, nullable | Time limit where applicable |
| `pass_percentage` | numeric, nullable | Formal pass threshold |
| `maximum_score` | numeric | Maximum available score |
| `marking_configuration` | jsonb or normalised child structures | Version-specific marking rules |
| `created_by` | uuid, FK to profiles | Version creator |
| `created_at` | timestamptz | Creation time |
| `published_by` | uuid, nullable, FK to profiles | Publisher |
| `published_at` | timestamptz, nullable | Publication time |

Constraints and rules:

- Unique `(assessment_id, version_number)`.
- A version must belong to one stable assessment.
- Only a draft version may be edited.
- Publishing requires validation of all required content, answer keys, scoring rules and competency mappings.
- Published content and marking rules are immutable.
- Changes to published content require a new version.
- An attempt must reference a published version.
- Retiring a version must not invalidate attempts already associated with it.

### 4.3 `assessment_questions`

Stores formal examination questions belonging to a specific version.

Proposed columns:

| Column | Type | Purpose |
|---|---|---|
| `id` | uuid, primary key | Question identity |
| `assessment_version_id` | uuid, FK to assessment_versions | Owning version |
| `question_number` | integer | Display order |
| `question_type` | enum | Single choice, multiple choice, true/false or short answer |
| `question_text` | text | Question content |
| `points` | numeric | Maximum question score |
| `is_required` | boolean | Whether a response is required |
| `created_at` | timestamptz | Creation time |

Constraints:

- Unique `(assessment_version_id, question_number)`.
- Points must be non-negative.
- The question must belong to a draft version when created or edited.
- A composite unique key on `(id, assessment_version_id)` should support version-consistent foreign keys from responses and answer keys.

### 4.4 `assessment_question_options`

Stores selectable options for choice-based questions.

Proposed columns:

| Column | Type | Purpose |
|---|---|---|
| `id` | uuid, primary key | Option identity |
| `question_id` | uuid, FK to assessment_questions | Parent question |
| `option_key` | text | Stable option identifier |
| `option_text` | text | Displayed option |
| `display_order` | integer | Display order |
| `created_at` | timestamptz | Creation time |

Constraints:

- Unique `(question_id, option_key)`.
- Unique `(question_id, id)` for composite references.
- Option identifiers must be nonblank and stable within the question.
- Published options are immutable.

### 4.5 `assessment_answer_keys`

Stores protected marking information separately from learner-visible question content.

Proposed columns:

| Column | Type | Purpose |
|---|---|---|
| `question_id` | uuid, primary key, FK to assessment_questions | One answer-key record per question |
| `expected_answer` | text, nullable | Expected text for applicable question types |
| `explanation` | text, nullable | Trainer or learner feedback explanation |
| `created_at` | timestamptz | Creation time |
| `updated_at` | timestamptz | Last update time |

The answer-key table must never be exposed through learner-facing queries or learner-authorised database access.

### 4.6 `assessment_answer_key_options`

Stores correct option relationships for choice-based questions.

Proposed columns:

| Column | Type | Purpose |
|---|---|---|
| `question_id` | uuid | Parent question |
| `option_id` | uuid | Correct option belonging to that question |
| `created_at` | timestamptz | Creation time |

Constraints:

- Composite primary key `(question_id, option_id)`.
- Composite foreign key `(question_id, option_id)` to the corresponding question option.
- This design avoids storing an unvalidated array of option identifiers in the answer-key record.
- The database must ensure that an answer-key option belongs to the same question as its answer key.

A question may have one or more correct options depending on its question type and marking configuration.

### 4.7 `assessment_attempts`

Represents an individual learner attempt.

Proposed columns:

| Column | Type | Purpose |
|---|---|---|
| `id` | uuid, primary key | Attempt identity |
| `assessment_id` | uuid, FK to assessments | Stable assessment identity |
| `assessment_version_id` | uuid, FK to assessment_versions | Exact version attempted |
| `learner_id` | uuid, FK to profiles | Candidate |
| `attempt_number` | integer | Continuous number across versions |
| `status` | enum | Attempt lifecycle |
| `started_at` | timestamptz | Start time |
| `submitted_at` | timestamptz, nullable | Submission time |
| `created_at` | timestamptz | Creation time |
| `updated_at` | timestamptz | Last update time |

Constraints:

- Unique `(assessment_id, learner_id, attempt_number)`.
- Attempt number must be between one and five under the approved policy.
- The referenced assessment version must belong to the referenced assessment.
- The referenced version must have been published and eligible for use when the attempt was created.
- Attempt numbering is continuous across all versions of the assessment.
- A learner cannot start another attempt while an earlier attempt remains unsubmitted or its result remains unreleased.
- The server must enforce attempt limits and lifecycle transitions transactionally.

Suggested lifecycle:

`IN_PROGRESS` → `SUBMITTED` → `UNDER_REVIEW` → `RELEASED`

A failed, passed or practice attempt still retains its attempt record and exact version reference.

The first two attempts count towards the official assessment decision. Attempts three to five are practice/improvement attempts and must be clearly distinguished in result presentation and reporting.

### 4.8 `assessment_responses`

Stores learner responses to formal examination questions.

Proposed columns:

| Column | Type | Purpose |
|---|---|---|
| `id` | uuid, primary key | Response identity |
| `attempt_id` | uuid | Parent attempt |
| `assessment_version_id` | uuid | Version consistency |
| `question_id` | uuid | Answered question |
| `response_value` | jsonb | Selected option identifiers, boolean or text response |
| `created_at` | timestamptz | Initial save time |
| `updated_at` | timestamptz | Last save time |

Constraints:

- Unique `(attempt_id, question_id)`.
- Composite foreign key `(attempt_id, assessment_version_id)` to the attempt.
- Composite foreign key `(question_id, assessment_version_id)` to the question.
- A response must belong to the exact version used by the attempt.
- Draft responses may be updated while an attempt is in progress.
- Once submitted, responses are locked.
- Exceptional reopening is an authorised administrative operation with a recorded authoriser, time and reason.

### 4.9 `assessment_practical_tasks`

Stores practical tasks within a practical assessment version.

Proposed columns:

| Column | Type | Purpose |
|---|---|---|
| `id` | uuid, primary key | Task identity |
| `assessment_version_id` | uuid, FK to assessment_versions | Owning version |
| `task_number` | integer | Display order |
| `title` | text | Task title |
| `instructions` | text | Task instructions |
| `maximum_score` | numeric | Maximum task score |
| `created_at` | timestamptz | Creation time |

Constraints:

- Unique `(assessment_version_id, task_number)`.
- Maximum score must be non-negative.
- Published task content is immutable.

### 4.10 `assessment_rubric_criteria`

Stores practical assessment marking criteria.

Proposed columns:

| Column | Type | Purpose |
|---|---|---|
| `id` | uuid, primary key | Criterion identity |
| `assessment_version_id` | uuid, FK to assessment_versions | Owning version |
| `criterion_name` | text | Criterion title |
| `criterion_description` | text | What is being assessed |
| `maximum_points` | numeric | Maximum available points |
| `display_order` | integer | Display order |
| `created_at` | timestamptz | Creation time |

Constraints:

- Criteria belong to one assessment version.
- Maximum points must be positive.
- Published rubric criteria are immutable.
- Qualitative outcomes may be supported where a numeric score alone is insufficient.

### 4.11 `practical_assessment_submissions`

Stores the effective practical submission for an attempt.

Proposed columns:

| Column | Type | Purpose |
|---|---|---|
| `id` | uuid, primary key | Submission identity |
| `attempt_id` | uuid, unique, FK to assessment_attempts | One effective submission per attempt |
| `submission_description` | text, nullable | Learner explanation |
| `evidence_reference` | text, nullable | File or evidence reference |
| `submitted_at` | timestamptz | Submission time |
| `created_at` | timestamptz | Initial creation time |
| `updated_at` | timestamptz | Last correction time |
| `updated_by` | uuid, nullable, FK to profiles | Person making the latest correction |
| `update_reason` | text, nullable | Reason for the latest correction |

Rules:

- One effective practical submission exists per attempt.
- A permitted resubmission or correction updates the effective record.
- Each correction records who made it, when and why.
- A learner may submit or amend only within the permitted attempt lifecycle.
- An authorised trainer may correct a practical submission within their assessment scope.
- A correction must not silently erase the fact that a correction occurred.

No mandatory append-only submission history or separate submission-version table is required by the approved policy.

### 4.12 `assessment_question_marks`

Stores the effective mark for each formal question in an attempt.

Proposed columns:

| Column | Type | Purpose |
|---|---|---|
| `id` | uuid, primary key | Mark identity |
| `attempt_id` | uuid | Parent attempt |
| `question_id` | uuid | Marked question |
| `awarded_points` | numeric | Effective score |
| `marking_method` | enum | `AUTOMATIC` or `MANUAL` |
| `marker_id` | uuid, nullable, FK to profiles | Human marker where applicable |
| `feedback` | text, nullable | Question-level feedback |
| `marked_at` | timestamptz | Marking time |
| `updated_at` | timestamptz | Last correction time |
| `updated_by` | uuid, nullable, FK to profiles | Person making correction |
| `update_reason` | text, nullable | Correction reason |

Constraints:

- Unique `(attempt_id, question_id)`.
- Awarded points must be between zero and the question's maximum points.
- The question must belong to the attempt's assessment version.
- Objective questions may be marked automatically.
- Subjective questions require authorised manual marking.
- An authorised marker may correct the effective mark, recording who, when and why.
- A mark correction must trigger appropriate recalculation or invalidation of any dependent provisional result.

No mandatory append-only mark history is required.

### 4.13 `assessment_rubric_marks`

Stores the effective practical rubric mark for each criterion in an attempt.

Proposed columns:

| Column | Type | Purpose |
|---|---|---|
| `id` | uuid, primary key | Rubric mark identity |
| `attempt_id` | uuid | Parent attempt |
| `criterion_id` | uuid, FK to assessment_rubric_criteria | Assessed criterion |
| `awarded_points` | numeric, nullable | Numeric score where applicable |
| `qualitative_outcome` | text, nullable | Qualitative assessment |
| `assessor_feedback` | text, nullable | Criterion feedback |
| `assessor_id` | uuid, FK to profiles | Trainer making the assessment |
| `marked_at` | timestamptz | Marking time |
| `updated_at` | timestamptz | Last correction time |
| `updated_by` | uuid, nullable, FK to profiles | Person making correction |
| `update_reason` | text, nullable | Correction reason |

Constraints:

- Unique `(attempt_id, criterion_id)`.
- The criterion must belong to the attempt's assessment version.
- Numeric marks must not exceed the criterion's maximum.
- The authorised trainer may correct the effective rubric mark with a recorded reason.
- Qualitative outcomes must be supported without forcing every practical assessment into a numerical pass threshold.

### 4.14 `assessment_reviews`

Stores the effective trainer review or practical assessment decision for an attempt.

Proposed columns:

| Column | Type | Purpose |
|---|---|---|
| `id` | uuid, primary key | Review identity |
| `attempt_id` | uuid, unique, FK to assessment_attempts | One effective review per attempt |
| `review_type` | enum | `FORMAL_RECOMMENDATION` or `PRACTICAL_DECISION` |
| `recommendation` | enum, nullable | Formal recommended outcome |
| `practical_decision` | enum, nullable | Practical assessment outcome |
| `feedback` | text, nullable | Overall trainer feedback |
| `reviewer_id` | uuid, FK to profiles | Trainer responsible |
| `reviewed_at` | timestamptz | Review time |
| `updated_at` | timestamptz | Last correction time |
| `updated_by` | uuid, nullable, FK to profiles | Person making correction |
| `update_reason` | text, nullable | Correction reason |

Rules:

- Formal examinations require the trainer's review and recommendation before result release.
- Practical assessments require the trainer's final assessment decision.
- A practical decision does not require a second approver before result release.
- A review correction updates the effective review and records who, when and why.
- The review must be performed by a trainer authorised for the assessment and learner scope.
- Database constraints or controlled operations must ensure that review type and outcome fields are consistent.

### 4.15 `assessment_results`

Stores the effective result for an attempt.

Proposed columns:

| Column | Type | Purpose |
|---|---|---|
| `id` | uuid, primary key | Result identity |
| `attempt_id` | uuid, unique, FK to assessment_attempts | One effective result per attempt |
| `total_score` | numeric, nullable | Effective score |
| `maximum_score` | numeric | Maximum score |
| `percentage_score` | numeric, nullable | Calculated percentage |
| `outcome` | enum | Pass, not pass or applicable practical outcome |
| `is_official_attempt` | boolean | Whether the attempt counts officially |
| `release_status` | enum | `PROVISIONAL` or `RELEASED` |
| `released_by` | uuid, nullable, FK to profiles | Authorised releasing person |
| `released_at` | timestamptz, nullable | Release time |
| `created_at` | timestamptz | Creation time |
| `updated_at` | timestamptz | Last correction time |
| `updated_by` | uuid, nullable, FK to profiles | Person making correction |
| `update_reason` | text, nullable | Correction reason |

Rules:

- One effective result exists per attempt.
- A result remains provisional until all required marking and review steps are complete.
- A formal result is released only after the required trainer review and recommendation.
- A practical result may be released after the trainer's final practical decision.
- Attempts one and two are official; attempts three to five are practice/improvement attempts.
- A result correction after release requires an authorised administrator or senior reviewer and a recorded reason.
- Result release identity and time must be retained.
- Recalculation after an authorised mark correction must not silently leave a stale released result in place.

The exact list of practical outcome values and whether all practical assessments require a numeric percentage must be settled during implementation of the assessment service.

## 5. Assessment assignments and staff scope

Existing pathway helpers establish pathway visibility, but Stage 6 also requires explicit assessment assignment.

### 5.1 `assessment_assignments`

Defines who is expected or permitted to take an assessment.

Proposed columns:

| Column | Type | Purpose |
|---|---|---|
| `id` | uuid, primary key | Assignment identity |
| `assessment_id` | uuid, FK to assessments | Assessment |
| `assessment_version_id` | uuid, FK to assessment_versions | Assigned version |
| `learner_id` | uuid, nullable, FK to profiles | Direct learner assignment |
| `pathway_id` | uuid, nullable, FK to learning_pathways | Pathway assignment |
| `department_id` | uuid, nullable, FK to departments | Department assignment |
| `assigned_by` | uuid, FK to profiles | Assigning person |
| `assigned_at` | timestamptz | Assignment time |
| `available_from` | timestamptz, nullable | Availability start |
| `due_at` | timestamptz, nullable | Due date |
| `status` | enum | Active, withdrawn or completed |

Rules:

- Exactly one assignment target is specified: direct learner, pathway or department.
- The assigned version must belong to the assigned assessment.
- The version must be published.
- A pathway or department assignment must resolve to eligible learners through validated membership/enrolment rules.
- Duplicate active assignments for the same target and version must be prevented.
- Assignment changes must not rewrite the version associated with an existing attempt.

### 5.2 `assessment_staff_assignments`

Defines the staff authorised to perform assessment operations.

Proposed columns:

| Column | Type | Purpose |
|---|---|---|
| `id` | uuid, primary key | Staff assignment identity |
| `assessment_assignment_id` | uuid, FK to assessment_assignments | Learner or cohort assignment |
| `staff_member_id` | uuid, FK to profiles | Assigned staff member |
| `responsibility` | enum | `ASSESSOR`, `MARKER`, `REVIEWER` or `RESULT_RELEASER` where permitted |
| `assigned_by` | uuid, FK to profiles | Assigning administrator or authorised manager |
| `assigned_at` | timestamptz | Assignment time |
| `status` | enum | Active or withdrawn |

Rules:

- The staff member must be active.
- The staff member must hold an appropriate global or departmental role.
- The responsibility must be compatible with the staff member's role and scope.
- Supervisors may receive monitoring visibility but must not receive marking, review, correction or release authority merely by virtue of being supervisors.
- Staff assignment must be checked server-side for every protected operation.

A separate supervisor-monitoring assignment may be introduced if required to express individual learner monitoring relationships. It must not grant assessment write permissions.

## 6. Assessment-to-competency mapping

### 6.1 `assessment_version_competencies`

Maps a specific published assessment version to competencies.

Proposed columns:

| Column | Type | Purpose |
|---|---|---|
| `id` | uuid, primary key | Mapping identity |
| `assessment_version_id` | uuid, FK to assessment_versions | Exact assessment version |
| `competency_id` | uuid, FK to competencies | Target competency |
| `is_required` | boolean | Whether the mapping is required |
| `evidence_purpose` | text, nullable | What the assessment demonstrates |
| `created_by` | uuid, FK to profiles | Mapping creator |
| `created_at` | timestamptz | Creation time |

Constraints:

- Unique `(assessment_version_id, competency_id)`.
- Mappings are created or changed only while the assessment version is a draft.
- Published mappings are immutable.
- A single assessment version may map to multiple competencies.
- A competency may be mapped to multiple assessment versions.
- Mapping does not itself establish achievement.

### 6.2 `assessment_competency_evidence`

Links a released assessment result to the corresponding Stage 4 competency evidence record.

Proposed columns:

| Column | Type | Purpose |
|---|---|---|
| `id` | uuid, primary key | Evidence-link identity |
| `assessment_result_id` | uuid, FK to assessment_results | Released result |
| `assessment_version_competency_id` | uuid, FK to assessment_version_competencies | Exact version-to-competency mapping |
| `competency_achievement_id` | uuid, nullable, FK to competency_achievements | Stage 4 evidence record |
| `created_at` | timestamptz | Link creation time |

Constraints and rules:

- A result may support multiple competency mappings.
- A mapping must belong to the assessment version used by the result's attempt.
- Only released results may generate competency evidence.
- The linked Stage 4 achievement must refer to the same competency.
- The evidence record must enter the existing Stage 4 pending-review process.
- A reviewer makes the final competency decision using existing Stage 4 authorisation.
- A passing assessment must never directly set a competency to `ACHIEVED`.
- The implementation must use a controlled operation to create the Stage 4 evidence record and link it to the assessment result.
- The existing Stage 4 evidence workflow remains authoritative.

The exact implementation may use a nullable assessment-result reference on `competency_achievements` instead of this bridge table, but the final design must preserve the same referential guarantees and must not rely only on an unvalidated text reference.

## 7. Relationship overview

The principal relationships are:

```text
assessments
  └── assessment_versions
        ├── assessment_questions
        │     ├── assessment_question_options
        │     └── assessment_answer_keys
        │            └── assessment_answer_key_options
        ├── assessment_practical_tasks
        ├── assessment_rubric_criteria
        └── assessment_version_competencies
                    └── competencies

assessments
  └── assessment_attempts
        ├── assessment_responses
        ├── practical_assessment_submissions
        ├── assessment_question_marks
        ├── assessment_rubric_marks
        ├── assessment_reviews
        └── assessment_results
                └── assessment_competency_evidence
                        └── competency_achievements

assessment_assignments
  └── assessment_staff_assignments
              └── authorised staff scope

assessment_supervisor_assignments
  └── assigned learner monitoring scope
## 8. Referential integrity and indexing
The database must enforce relationships and invariants wherever practical. Application validation alone is insufficient for security-sensitive or cross-record relationships.
### 8.1 Assessment identity and versions
- assessment_versions.assessment_id references assessments.id.
- Each assessment version has a unique version number within its assessment.
- A published version is immutable. Changes to questions, options, answer keys, tasks, rubrics, competency mappings, scoring rules or pass thresholds require a new version.
- Attempts reference the exact version used when they were created.
- A version cannot be deleted while attempts or other retained records reference it.
- The assessment's current published version must reference a version belonging to that assessment.
### 8.2 Questions, options and answer keys
- Questions belong to one assessment version.
- Options belong to one question.
- Answer keys belong to one question.
- An answer-key option must reference an option belonging to the same question as its answer key.
- Enforce this with a composite foreign key, supported by a corresponding unique constraint on the question-option relationship.
- Objective questions must have a valid answer key before publication.
- Questions that require manual marking must have suitable marking criteria and maximum marks.
- Practical-only assessment versions need not contain formal examination questions.
### 8.3 Attempts and responses
- An attempt references one assessment and one exact assessment version.
- The referenced version must belong to the referenced assessment.
- Attempt numbers are unique per learner and assessment, across all versions.
- Responses belong to an attempt and a question in that attempt's exact assessment version.
- Enforce one effective response per question per attempt with a unique constraint on (attempt_id, question_id).
- Enforce one effective attempt number per learner and assessment with a unique constraint on (assessment_id, learner_id, attempt_number).
- Enforce the five-attempt limit transactionally in the controlled attempt-creation operation. A simple maximum-value check on the attempt number is not sufficient to prevent concurrent requests from exceeding the limit.
### 8.4 Practical submissions and marks
- One effective practical submission exists per attempt.
- One effective question mark exists per question per attempt.
- One effective rubric mark exists per rubric criterion per attempt.
- Each question or rubric mark must reference an item belonging to the attempt's exact assessment version.
- Marks must not exceed the maximum marks configured for the relevant question or criterion.
- The database must prevent duplicate effective records through unique constraints.
### 8.5 Reviews and results
- One effective assessment review exists per attempt.
- One effective result exists per attempt.
- Review and result records must reference the same attempt and its assessment version.
- A result cannot be released before all required marking and review steps are complete.
- A released result must have a release timestamp and releasing actor.
- A provisional result must not appear as a released result to the learner.
- Corrections to effective records must preserve the required update actor, timestamp and reason.
### 8.6 Assessment-to-competency integrity
- A competency mapping references one published assessment version and one existing competency.
- Enforce uniqueness on (assessment_version_id, competency_id).
- Assessment competency evidence references the exact result, attempt, mapping and Stage 4 evidence record.
- The referenced mapping must belong to the version used by the referenced attempt.
- The competency in the mapping must be the same competency in the Stage 4 evidence record.
- Enforce the final relationship using composite foreign keys or an equivalent database-enforced constraint design. For example, provide the necessary unique key on (id, competency_id) in competency_achievements, then reference both values from the bridge.
- A controlled database operation must create or associate the Stage 4 evidence record and the assessment bridge record together. It must not leave a partially linked assessment-evidence relationship if one operation fails.
### 8.7 Indexing
At minimum, consider indexes for:
- Assessment versions by assessment and publication status.
- Questions by assessment version and display order.
- Attempts by learner, assessment and creation time.
- Attempts by assessment version and status.
- Responses by attempt.
- Practical submissions by attempt.
- Question and rubric marks by attempt.
- Reviews and results by attempt and status.
- Assignments by assessment, target and active status.
- Staff assignments by assigned staff member and assignment.
- Supervisor assignments by supervisor and learner.
- Competency mappings by assessment version and competency.
- Assessment competency evidence by result and Stage 4 achievement.
Indexes must support actual query and RLS patterns. Avoid adding redundant indexes without evidence that they improve the intended workload.
## 9. Database security and access model
All assessment-domain tables containing learner work, marks, reviews, results, answer keys or evidence must have Row Level Security enabled.

RLS is a database enforcement boundary, not a substitute for controlled operations. Sensitive state transitions must be performed through narrowly scoped server-side functions or RPCs.
### 9.1 Learners
Learners may:
- Read assessments and published versions available to them.
- Read their own permitted attempt information.
- Create attempts only when eligible, assigned or otherwise authorised, and within the attempt limit.
- Create and amend responses while an attempt is in progress.
- Submit an attempt through the controlled submission operation.
- Read their own released results and learner-safe feedback.
- Submit permitted practical evidence and read their own submission status.
- Read their own Stage 4 competency evidence and review outcomes.
Learners must not:
- Read answer keys or protected marking configuration.
- Read other learners' attempts, submissions, marks, reviews or results.
- Read provisional or unreleased results.
- Change submitted formal responses unless an authorised exceptional reopening has occurred.
- Directly edit marks, reviews, results or competency decisions.
- Delete submitted attempts or released results.
### 9.2 Trainers and assessors
Trainers may access assessment work only within their explicit assessment and learner assignment scope.

Depending on the assigned responsibility, an authorised trainer may:
- Read assigned learner attempts and submissions.
- Mark assigned formal questions.
- Assess assigned practical submissions.
- Record the practical assessment decision.
- Review and recommend formal results.
- Correct records within their authorised responsibility, recording the required correction metadata.
A trainer's practical assessment decision is final for that practical assessment. It does not require a second approver before the practical assessment result is released. It does not, however, award a competency or replace the Stage 4 review.

Global TRAINER membership alone must not automatically grant unrestricted access to every assessment or every learner's assessment records.
### 9.3 Authorised reviewers
Reviewers may read and act on assessment records only within their explicit authorised scope.

Their responsibilities may include reviewing formal assessment recommendations, making decisions assigned to them and correcting reviews where authorised.

Stage 4 competency decisions remain governed by the existing Stage 4 review permissions and controlled operation.
### 9.4 Supervisors
Supervisors have read-only access to assigned learners and the assessment information needed to monitor progress.
- Supervisor access must be represented by an explicit learner-monitoring assignment or an equivalent narrowly scoped relationship.
- A supervisor must not gain assessment marking, submission amendment, review, result release or competency approval rights merely by holding the SUPERVISOR role.
- Do not reuse broad Stage 4 global supervisor visibility as the Stage 6 assessment access rule.
- Supervisors must not see answer keys or protected marking configuration unless a separate explicit permission is approved.
### 9.5 Administrators
Administrators may manage assessment configuration and perform specifically authorised exceptional actions, including formal attempt reopening and approved result corrections.

Administrative access must still follow least privilege. Routine administration must not silently alter published versions, erase submitted work or bypass audit metadata.
### 9.6 Security implementation requirements
- Enable RLS on every new assessment-domain table.
- Revoke unintended access from PUBLIC and anon.
- Grant authenticated access only where required by the policy design.
- Review existing default privileges and grants before introducing new tables or functions.
- Use SECURITY DEFINER only where necessary.
- For security-definer functions, set a safe search path, fully qualify object references, validate the authenticated actor and check the actor's current scope.
- Do not trust caller-supplied learner IDs, role names, assessment IDs or assignment scope without validating them against database records.
- Ensure answer-key queries cannot be reached through learner-facing views, functions, nested relationships or generic data-access helpers.
- Test direct table access and RPC access separately.
- Review policies for both read and write operations, including update ownership and permitted column changes.
## 10. Controlled database operations
The application must not directly perform sensitive state transitions by updating tables without the required server-side validation.

The following operations are expected to be implemented as controlled database functions or equivalent trusted server-side operations.
Operation	Required responsibility
Create attempt	Validate eligibility, assignment, version, previous attempt state and attempt limit; allocate the next continuous number transactionally
Save response	Validate attempt ownership, open state and question membership in the attempt version
Submit formal attempt	Validate completeness and lock submitted responses
Reopen formal attempt	Validate authorised administrator, exceptional reason and reopening conditions
Submit practical work	Validate attempt and evidence requirements; create or update the effective submission
Mark objective responses	Apply the published answer key and scoring configuration without exposing the key to learners
Record manual marks	Validate assigned marker, question, maximum marks and correction metadata
Record rubric marks	Validate assigned assessor, criterion, permitted score and correction metadata
Record practical decision	Validate authorised trainer and practical assessment rules
Review formal assessment	Validate required marking, reviewer authority and recommendation
Calculate provisional result	Apply the exact published scoring configuration and eligible attempt policy
Release result	Validate required review and release authority; record release actor and time
Correct released result	Validate elevated authority, correction reason and recalculation rules
Create competency evidence	Create or associate the Stage 4 pending evidence and assessment bridge atomically
Review competency evidence	Continue to use the existing Stage 4 controlled review operation

The exact function names and signatures will be settled during implementation design. No function in this specification is permission to create or execute a migration.
## 11. Effective records, scoring and result rules
### 11.1 Effective-record policy
The assessment domain uses one effective record for each permitted business relationship:
- One effective practical submission per attempt.
- One effective response per question per attempt.
- One effective mark per question per attempt.
- One effective rubric mark per criterion per attempt.
- One effective assessment review per attempt.
- One effective result per attempt.
Permitted corrections update the effective record and record who made the change, when and why. A separate append-only history for every such record is not mandatory.

This policy does not remove the existing Stage 4 competency_review_history workflow or its history records.
### 11.2 Attempt policy
- Maximum of five attempts per assessment across all published versions.
- Attempt numbering is continuous across versions.
- Only attempts one and two count towards the official assessment score and pass decision.
- Attempts three, four and five are for practice and improvement and must be clearly identified as non-official.
- A new attempt may be created only after the previous attempt has been submitted and its result released.
- Attempts beyond five are not permitted unless the institutional policy is formally revised and approved.
- The attempt limit and official-attempt rule must be enforced by the database operation, not merely by disabling a user-interface button.
The assessment version and applicable policy must be retained with each attempt so later publication changes do not silently change the rules for an existing attempt.
### 11.3 Formal assessment marking
- Objective responses are marked automatically using the answer key and published marking configuration.
- Subjective responses are marked manually by an authorised trainer or marker.
- Partial credit is supported where the published question configuration permits it.
- A provisional score may be calculated only after all required marking is complete.
- The trainer reviews the provisional result and records a recommendation.
- The result is released only after the required review and release checks.
- Corrections after release require an authorised actor, a reason and update metadata.
### 11.4 Practical assessment
- Practical work is assessed against the published task and rubric requirements.
- An authorised trainer records the practical decision.
- The trainer's practical decision is final for that assessment; no second approval is required before releasing the practical assessment result.
- Corrections must identify the authorised actor, timestamp and reason.
- The practical result does not automatically award a Stage 4 competency.
### 11.5 Result calculation and release
The effective result must identify the attempt on which it is based and retain enough information to reproduce or explain the result under the applicable published rules.

The implementation must distinguish at least:
- Provisional result: calculated but not released.
- Released result: approved for learner visibility.
- Corrected released result: the effective released result has been changed through an authorised correction.
The exact result outcome vocabulary, including pass, fail and qualitative outcomes, must be finalised against the assessment types and published marking rules before implementation.
### 11.6 Published configuration
Published assessment content and rules are immutable. This includes:
- Questions and options.
- Answer keys and explanations.
- Practical tasks and rubrics.
- Competency mappings.
- Maximum marks and scoring rules.
- Pass thresholds and qualitative outcome rules.
- Time limits and other attempt conditions.
Changes require a new assessment version. Existing attempts remain linked to the version with which they began.
## 12. Assessment-to-competency evidence integration
The existing Stage 4 competency workflow remains the authoritative process for recording and approving competency achievement.

The assessment domain provides traceable evidence; it does not replace competency review.
### 12.1 Evidence flow
1. An assessment version is mapped to one or more competencies.
2. A learner completes an assessment attempt using that exact version.
3. The required marking and review steps are completed.
4. The assessment result is released.
5. A controlled operation determines whether the result is eligible to contribute competency evidence.
6. The operation creates or associates a pending Stage 4 competency evidence record.
7. An assessment bridge links the evidence to the exact assessment result, attempt and competency mapping.
8. An authorised Stage 4 reviewer makes the competency decision through the existing Stage 4 workflow.
### 12.2 Evidence eligibility
The mapping must state whether a competency contribution is required or optional and describe the intended evidence contribution.

Eligibility must be determined using the published assessment-version mapping and applicable result rules. A mere attempt, incomplete submission, provisional score or unreleased result is not sufficient to create completed assessment evidence.

A passing result may qualify as evidence, but it must never directly set competency_achievements.review_status to ACHIEVED.
### 12.3 Bridge integrity
The assessment bridge must preserve the following traceability:
- Assessment result.
- Assessment attempt.
- Exact assessment version.
- Exact version-to-competency mapping.
- Stage 4 competency achievement record.
- The same competency ID across the mapping and achievement record.
These relationships must be enforced through database constraints and a controlled transactional operation.

If the implementation instead adds a nullable assessment-result reference directly to competency_achievements, it must still enforce the same version, attempt and competency relationships. A free-text evidence reference alone is not sufficient.
### 12.4 Existing Stage 4 boundaries
- Do not replace learning_submit_competency_evidence.
- Do not bypass learning_review_competency_evidence.
- Do not alter the meaning of existing Stage 4 review statuses.
- Do not create an assessment-specific route to award ACHIEVED.
- Do not weaken existing reviewer-scope checks.
- Any extension to Stage 4 must be separately reviewed for compatibility and security.
## 13. Privacy, retention and deletion
Assessment records may contain learner submissions, personal information and links to evidence. Access must be restricted to the learner and authorised staff within their assigned scope.

The implementation must:
- Retain assessment attempts, released results and competency evidence for the institutional retention period.
- Prevent learners from deleting submitted attempts or released results.
- Restrict access to evidence references and any stored evidence content.
- Support authorised administrative deletion or anonymisation where required by applicable privacy law and institutional policy.
- Preserve records needed for legitimate assessment verification, disputes and competency review.
- Record authorised deletion or anonymisation actions where required by the retention policy.
- Avoid cascading deletion that silently removes assessment evidence needed for an existing competency decision.
- Define retention periods and deletion triggers in a separate GeekHub retention policy before production use.
No fixed retention duration is assumed by this specification.
## 14. AI data boundary
The assessment architecture may support AI-assisted feedback, explanations or marking assistance through the provider-independent abstraction described in the Stage 6 architecture and technical specification.

The following boundaries apply:
- AI may assist; it must not make autonomous final assessment or competency decisions.
- Human-authorised assessment decisions remain authoritative.
- AI output must be distinguishable from trainer-authored feedback and marks.
- Provider credentials and secrets must remain server-side.
- The initial implementation must use a mock provider and synthetic data.
- No identifiable real learner submission or evidence may be transmitted to an external AI provider without separate explicit approval.
- No external AI provider may be installed or connected as part of this schema specification.
- Any future provider integration requires a privacy, security, cost and data-processing review.
## 15. Implementation sequence
Implementation should proceed in controlled, reviewable increments.
1. Schema review: reconcile this specification with the existing migration history, actual constraints, grants, RLS policies and Stage 4 functions.
2. Final relational design: settle exact column types, enums, composite keys, uniqueness constraints, indexes and deletion behaviour.
3. Security design: define table-by-table RLS policies, controlled operations, role scope and permission tests.
4. Migration proposal: prepare a migration for review without applying it.
5. Domain services: implement assessment lifecycle and validation using the approved schema.
6. Controlled operations: implement and test attempt creation, submission, marking, review, release, correction and competency evidence association.
7. Synthetic test data: test the complete lifecycle using non-identifiable synthetic learners and assessments.
8. Learner and staff integration: connect the existing learner experience and staff workflows without rebuilding completed Stage 4/5 functionality.
9. AI mock integration: verify provider-independent interfaces using synthetic data only.
10. Security and regression testing: test direct database access, RLS, RPC permissions, role boundaries, version immutability, attempt limits and Stage 4 compatibility.
11. Release review: obtain explicit approval before any production deployment or use of real learner data.
Each implementation increment must preserve unrelated working-tree changes and be reviewed before it is staged or committed.
## 16. Approval boundaries
This document is a relational design specification. It does not authorise implementation or execution of database changes.

The following require separate review and explicit approval:
- Creating or altering database tables, columns, enums, indexes or constraints.
- Creating or applying database migrations.
- Changing RLS policies, grants, default privileges or database roles.
- Creating or changing database functions and RPCs.
- Modifying existing Stage 4 tables, functions or review behaviour.
- Writing, updating or deleting database records.
- Installing or connecting an external AI provider.
- Sending identifiable learner data or evidence to an external service.
- Changing production configuration or deploying to production.
- Staging or committing files, except for specifically approved files.

---

**End of Stage 6 relational schema specification**
