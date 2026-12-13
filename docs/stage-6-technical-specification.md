# GeekHub Skills Lab — Stage 6 Technical Specification

**Status:** Approved design direction; detailed implementation specification for review  
**Architecture reference:** `docs/stage-6-7-architecture.md`  
**Scope:** Formal examinations, practical assessments, scoring, feedback and AI-assisted evaluation  
**Implementation status:** Not yet authorised  
**Last updated:** 1 December 2026

---

## 1. Purpose

Stage 6 provides a reusable assessment engine for evaluating knowledge and practical workplace competencies across GeekHub Skills Lab.

It must support:

1. Formal examinations.
2. Question banks and examination versions.
3. Examination attempts and responses.
4. Objective and human-reviewed scoring.
5. Practical assignments and demonstrations.
6. Rubric-based assessment.
7. Practical submissions and evidence.
8. Criterion-level and overall scores.
9. Structured learner feedback.
10. Reassessment and resubmission.
11. Traceable links between assessments and competencies.
12. Optional AI-assisted evaluation with human oversight.

Stage 6 extends the existing learner experience. It does not redesign completed learner-facing stages.

## 2. Existing system integration

The following existing records must be preserved and reused:

- `competencies`
- `competency_achievements`
- `competency_review_history`
- `learning_pathways`
- `learning_modules`
- `learning_lessons`
- `module_competencies`
- `pathway_enrolments`
- `profiles`
- `role_assignments`
- `member_departments`

Existing RPCs:

- `learning_submit_competency_evidence`
- `learning_amend_competency_evidence`
- `learning_review_competency_evidence`

The existing competency evidence and review workflow remains authoritative for final competency decisions.

Assessment records provide evidence to that workflow. They must not create a competing competency decision system or duplicate learner and competency identities.

## 3. Core assessment architecture

The system will have two distinct assessment methods:

### 3.1 Formal examinations

Formal examinations evaluate knowledge, understanding and the ability to reason about concepts, procedures and principles.

They require:

- Assessment definitions and versions.
- Question banks.
- Questions and answer options.
- Marks and scoring rules.
- Pass thresholds.
- Attempt limits and reassessment rules.
- Examination instructions.
- Learner attempts and responses.
- Objective scoring where supported.
- Human marking where judgement is required.
- Results and review history.

### 3.2 Practical assessments

Practical assessments evaluate the learner's ability to perform work or demonstrate a skill.

They require:

- Practical task definitions and versions.
- Assignment and availability rules.
- Submission instructions.
- Evidence requirements.
- Rubrics and rubric versions.
- Criterion-level scores and comments.
- Overall outcomes.
- Submission and review history.
- Resubmission support.

The two methods remain distinct, but both can contribute evidence towards the same competency.

A competency may require an examination, a practical assessment, or both. The required combination must be explicitly configured for that competency.

## 4. Many-to-many assessment-to-competency model

### 4.1 Approved relationship

Assessment-to-competency mapping will be many-to-many.

This means:

- One assessment can contribute evidence to several competencies.
- One competency can require evidence from several assessments.
- Different competencies can have different assessment requirements.
- The same assessment infrastructure can serve multiple departments and pathways.

For example, a CRM practical assessment could contribute evidence towards both CRM Fundamentals and Lead Qualification. A competency such as CRM Fundamentals could require a formal examination and more than one practical demonstration.

### 4.2 Version-level traceability

The relationship must reference the specific assessment version, not merely the parent assessment.

This is essential because an assessment may change over time. A historical learner result must remain connected to the exact instructions, questions or rubric version used when the learner was assessed.

The mapping for a newly published assessment version must not silently rewrite the competency requirements associated with an earlier version.

### 4.3 Proposed junction entities

For formal examinations:

`assessment_version_competencies`

For practical assessments:

`practical_assessment_version_competencies`

Each junction record should conceptually identify:

- Assessment version.
- Competency.
- Whether the assessment is required or optional for that competency.
- The evidence contribution or purpose.
- Any applicable requirement metadata.
- Creation and audit information.

The final schema must enforce uniqueness for each assessment-version/competency pair unless a justified requirement calls for multiple separately identified mappings.

The relationship must use foreign keys to the relevant assessment version and existing competency record.

These are proposed logical names, not approved migration definitions.

### 4.4 Competency evidence requirements

The system must distinguish between:

- An assessment that can contribute evidence to a competency.
- An assessment that is required for that competency.
- Evidence that has actually been submitted and reviewed.
- A competency that has been formally verified.

A mapping alone does not prove that a learner has completed an assessment or demonstrated a competency.

The competency review process must consider the actual assessment evidence and the configured requirements.

### 4.5 Example

Suppose GeekHub defines:

**Competency:** CRM Fundamentals

Required evidence:

1. CRM Fundamentals Examination.
2. CRM Practical: Create and qualify a lead.
3. CRM Practical: Maintain an accurate customer record.

The examination version is linked to CRM Fundamentals through `assessment_version_competencies`.

Each practical task version is linked through `practical_assessment_version_competencies`.

A practical assessment may also map to Lead Qualification. Its result can therefore contribute evidence to both competencies without duplicating the submission.

The authorised competency reviewer still makes the final decision for each competency.

## 5. Proposed logical data model

The following entities are design proposals, not existing database objects or approved migrations.

### 5.1 Formal examination domain

| Entity | Responsibility |
|---|---|
| `assessments` | Parent examination definition |
| `assessment_versions` | Versioned examination content and rules |
| `question_banks` | Reusable question collections |
| `questions` | Individual examination questions |
| `question_options` | Answer options and protected answer keys |
| `assessment_questions` | Questions included in an assessment version |
| `assessment_version_competencies` | Version-specific competency mappings |
| `assessment_attempts` | Individual learner attempts |
| `assessment_responses` | Learner answers |
| `assessment_results` | Calculated examination outcomes |

Relationships:

- One assessment has multiple versions.
- One version contains multiple questions.
- Questions may be reused across assessment versions.
- One assessment version may map to multiple competencies.
- One competency may be linked to multiple assessment versions.
- One learner may have multiple attempts, subject to attempt rules.
- Each attempt belongs to one specific assessment version.
- Responses belong to an attempt and question.
- Results identify the assessment version and scoring rules used.

### 5.2 Practical assessment domain

| Entity | Responsibility |
|---|---|
| `practical_assessments` | Parent practical task definition |
| `practical_assessment_versions` | Versioned instructions and requirements |
| `rubrics` | Rubric definitions |
| `rubric_versions` | Versioned scoring criteria |
| `rubric_criteria` | Individual criteria and descriptors |
| `practical_assessment_version_competencies` | Version-specific competency mappings |
| `practical_submissions` | Learner submission records |
| `submission_evidence` | Evidence descriptions and references |
| `criterion_scores` | Criterion-level evaluation |
| `practical_reviews` | Overall review and outcome |

Relationships:

- One practical assessment has multiple versions.
- A practical assessment version references its applicable rubric version.
- One version may map to multiple competencies.
- One competency may require evidence from multiple practical assessment versions.
- A submission records the exact task and rubric versions used.
- A submission may contain multiple evidence items.
- Criterion scores reference the applicable rubric criteria.
- Resubmissions create new records and preserve earlier submissions and reviews.

### 5.3 Feedback domain

Proposed entity:

`assessment_feedback`

Conceptual fields:

- `id`
- `learner_id`
- `assessment_attempt_id` (nullable)
- `practical_submission_id` (nullable)
- `reviewer_id`
- `overall_score`
- `outcome`
- `strengths`
- `improvement_areas`
- `recommended_activities`
- `reassessment_instructions`
- `reviewed_at`
- `created_at`
- `updated_at`

Exactly one of `assessment_attempt_id` or `practical_submission_id` must be populated.

Criterion-level comments should remain connected to their scoring records instead of being unnecessarily duplicated.

### 5.4 AI evaluation domain

Proposed entity:

`assessment_ai_suggestions`

Conceptual fields:

- `id`
- `assessment_attempt_id` (nullable)
- `practical_submission_id` (nullable)
- `provider`
- `model`
- `prompt_version`
- `suggestion_payload`
- `trainer_decision`
- `trainer_notes`
- `reviewed_by`
- `reviewed_at`
- `created_at`

The payload must follow a validated response structure.

An AI suggestion must never be represented as a final human assessment or competency decision.

## 6. Assessment configuration and versioning

Assessment definitions should support:

- Name and description.
- Assessment type.
- Associated pathway or module where applicable.
- Competency mappings.
- Instructions.
- Publication status.
- Version.
- Required or optional designation.
- Pass threshold.
- Attempt limit.
- Reassessment policy.
- Availability rules where appropriate.

Published versions must be immutable after use.

Changes to questions, instructions, scoring rules, rubric criteria or competency mappings must be made through a new version where they affect the assessment requirements.

Historical attempts and submissions must retain their original version references.

## 7. Formal examination workflow

1. An authorised trainer creates an assessment.
2. The trainer creates or selects questions.
3. The trainer configures marks, instructions, pass requirements and attempt rules.
4. The trainer maps the assessment version to relevant competencies.
5. The assessment is reviewed and published.
6. An eligible learner receives access.
7. The learner acknowledges examination instructions.
8. The system creates an attempt tied to the published version.
9. The learner submits responses.
10. Supported objective questions are automatically scored.
11. Questions requiring judgement enter a human marking queue.
12. The system calculates the result when all required scoring is complete.
13. Feedback is made available to the learner.

Submitted attempts must be preserved and attributable.

Answer keys must never be exposed through learner-facing queries or responses.

## 8. Practical assessment workflow

1. An authorised trainer creates a practical task.
2. The trainer defines instructions and evidence requirements.
3. A rubric version is attached.
4. The trainer maps the practical task version to relevant competencies.
5. The task is published or assigned.
6. The learner reviews the requirements.
7. The learner submits a description and evidence.
8. The submission is preserved with its task and rubric versions.
9. An authorised reviewer evaluates each rubric criterion.
10. Criterion scores and comments are recorded.
11. The system calculates the overall result.
12. The reviewer records feedback and an outcome.
13. The learner receives the result.
14. If reassessment is required, the learner creates a new submission without deleting the previous one.

## 9. Scoring model

The system must distinguish:

- Raw marks.
- Weighted criterion scores.
- Overall percentage.
- Pass threshold.
- Assessment outcome.
- Competency decision.

For weighted practical assessments:

`Overall score = Sum of weighted criterion scores`

The calculation must use the rubric version attached to the submission.

Missing or unassessed criteria must not silently be treated as zero unless the rubric explicitly defines that behaviour.

Every final result must identify the assessment version and scoring method used.

An examination pass is not automatically a competency achievement.

A practical assessment pass is evidence towards a competency, but the final competency decision remains with an authorised reviewer.

## 10. Feedback and learner experience

The existing learner Feedback area should become the assessment results and feedback centre.

It should present:

- Formal examination history.
- Practical submission history.
- Overall results.
- Criterion-level scores.
- Reviewer comments.
- Strengths and improvement areas.
- Recommended learning activities.
- Reassessment requirements.
- Review history.
- Clear distinction between practice and formal assessment.

The learner must be able to understand why a result was awarded and what is required next.

## 11. Human review and permissions

| Role | Responsibilities |
|---|---|
| Learner | Take examinations and submit practical work |
| Trainer | Create assessments, evaluate work and prepare feedback |
| Supervisor | Monitor department progress and coaching needs |
| Authorised competency reviewer | Make final competency decisions |
| Administrator | Manage configuration and explicitly authorised administration |

Actual permissions must be reconciled with existing role assignments, department assignments and RLS policies before implementation.

Access to an administration interface must not automatically grant permission to review every learner or make every competency decision.

The database must enforce the same boundaries as the interface.

## 12. Competency evidence integration

Assessment results and submissions should provide traceable evidence for the existing competency workflow.

The intended process is:

1. An assessment version is mapped to one or more competencies.
2. The learner completes the assessment.
3. The result or practical evidence is preserved.
4. The relevant evidence is submitted or linked to the existing competency evidence workflow.
5. An authorised reviewer evaluates the evidence against the competency requirements.
6. The existing competency review workflow records the final decision.
7. The decision and review history remain available for Stage 7 recognition.

The existing `learning_review_competency_evidence` RPC must be retained and its permission behaviour verified before use.

The implementation must decide how assessment references are represented in competency evidence. It should avoid relying only on free-text descriptions where a durable relational reference is required.

The final schema must preserve evidence provenance: which assessment version, attempt or submission supported a competency decision.

## 13. AI provider abstraction

The application should use an internal provider abstraction rather than depend directly on one AI vendor.

Proposed interface:

`AssessmentAIProvider`

Conceptual operations:

- `evaluateExaminationResponse()`
- `evaluatePracticalSubmission()`
- `suggestCriterionScores()`
- `draftFeedback()`
- `suggestLearningActivities()`

The interface must use typed request and response structures.

AI may:

- Compare evidence against rubric criteria.
- Identify missing or unclear evidence.
- Suggest scores with explanations.
- Draft feedback.
- Identify strengths and improvement areas.
- Recommend relevant learning activities.

AI must not:

- Award or revoke competencies.
- Independently finalise assessment outcomes.
- Issue or revoke badges.
- Invent evidence.
- Bypass role permissions or human approval.

The first implementation should use a mock provider and synthetic data.

No real learner evidence should be sent to an external AI provider until privacy, retention, data-use and security requirements have been reviewed.

AI credentials must remain server-side. Provider responses must be validated before display or storage.

Where suggestions are retained, record provider, model, prompt version, timestamp, assessment reference and the trainer's acceptance, edits or rejection.

A free account or read token must not be assumed to include free inference.

## 14. Application service boundaries

Proposed service modules:

- `src/lib/assessments.ts`
- `src/lib/examinations.ts`
- `src/lib/practical-assessments.ts`
- `src/lib/assessment-feedback.ts`
- `src/lib/assessment-ai.ts`

These locations must be reconciled with the actual repository structure before implementation.

Database operations must use narrowly scoped functions or queries with server-enforced permission checks.

Protected answer keys and provider credentials must never be exposed through learner-facing frontend responses.

## 15. User interface responsibilities

### Learner

- Examination history and results.
- Practical task instructions and submissions.
- Criterion-level feedback.
- Reassessment requirements.
- Review history.

### Trainer

- Examination and question management.
- Practical task management.
- Rubric management.
- Examination marking queue.
- Practical submission review queue.
- Scoring and feedback editor.
- AI suggestion review.

### Supervisor

- Department-scoped learner progress.
- Assessment completion and outstanding work.
- Performance gaps and coaching needs.
- Relevant competency readiness.

### Administrator

- Assessment configuration.
- Question bank administration.
- Rubric and version management.
- Authorised review configuration.
- AI provider configuration and governance.

## 16. Implementation sequence

### Phase 6.1 — Assessment foundation

- Reconcile existing repository and schema.
- Finalise assessment entity relationships.
- Finalise many-to-many competency mappings.
- Define assessment and publication statuses.
- Define versioning rules.
- Define role and access matrix.
- Define evidence provenance and retention requirements.

### Phase 6.2 — Formal examinations

- Question banks.
- Question and option management.
- Assessment versioning and publishing.
- Learner attempts.
- Response persistence.
- Objective scoring.
- Human marking.
- Results and history.

### Phase 6.3 — Practical assessments

- Practical task management.
- Rubric definitions and versioning.
- Version-specific competency mapping.
- Learner submissions.
- Evidence references.
- Criterion scoring.
- Review history.
- Resubmission workflow.

### Phase 6.4 — Feedback and competency integration

- Structured feedback.
- Learner results interface.
- Trainer review interface.
- Supervisor visibility.
- Evidence provenance.
- Integration with the existing competency workflow.

### Phase 6.5 — AI assistance

- Provider abstraction.
- Mock provider.
- Synthetic-data evaluation.
- Trainer suggestion review.
- Audit and privacy controls.
- External provider evaluation only after separate approval.

## 17. Testing and acceptance criteria

### Security

- Learners cannot access other learners' attempts or submissions.
- Learners cannot retrieve answer keys.
- Trainers cannot review learners outside their authorised scope.
- Department boundaries are enforced by the database.
- AI credentials remain server-side.

### Relationships and traceability

- One assessment version can map to multiple competencies.
- One competency can map to multiple assessment versions.
- Mappings identify exact versions.
- Historical attempts retain their original assessment version.
- Historical submissions retain their task and rubric versions.
- Evidence can be traced from assessment to competency review.
- Removing or changing a future mapping cannot rewrite historical decisions.

### Functional

- Examination attempts are saved correctly.
- Objective scoring is accurate.
- Human-reviewed questions are handled correctly.
- Practical rubric calculations are accurate.
- Resubmission preserves earlier evidence and reviews.
- Feedback references the correct attempt or submission.
- Competency decisions use the existing authorised workflow.

### Audit

- Assessment and rubric versions are identifiable.
- Reviewers are recorded.
- Scoring and review history is preserved.
- AI suggestions are distinguishable from human decisions.
- Corrections and reassessments remain traceable.

### Release

- Mandatory security and behavioural tests pass.
- Existing Stage 4 assurance gaps are addressed before production release.
- Local testing does not imply production approval.

## 18. Implementation boundary

This document records the Stage 6 technical design direction.

It does not authorise:

- Database schema changes.
- Migration creation or application.
- Application code changes.
- AI provider installation.
- Transmission of real learner evidence to an external AI service.
- Production deployment.

Those actions require separate approval after the detailed design, security requirements and implementation scope have been agreed.

The existing worktree and unrelated project changes must be preserved throughout implementation.
