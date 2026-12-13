# GeekHub Skills Lab — Stage 6 and Stage 7 Architecture

**Status:** Approved architecture  
**Scope:** Assessment, scoring, feedback, AI-assisted evaluation and competency recognition  
**Stages covered:** Stage 6 and Stage 7  
**Implementation status:** Architecture approved; implementation not yet authorised  
**Last updated:** 1 December 2026

---

## 1. Purpose

This document defines the architecture for the next two stages of GeekHub Skills Lab.

- **Stage 6** introduces formal examinations, practical assessments, scoring, feedback and optional AI-assisted evaluation.
- **Stage 7** introduces competency recognition, badge management, award history and a foundation for future certificates.

The objective is to make learning outcomes measurable, assessment fair and transparent, feedback useful, and recognition evidence-based.

This architecture extends the existing learner experience and learning foundation. It does not reopen or redesign completed learner-facing stages.

## 2. Product principles

The implementation must follow these principles:

1. Assessment decisions must be explainable and attributable.
2. Learners must understand assessment requirements and how their work is evaluated.
3. Formal examinations and practical assessments must remain distinct assessment methods.
4. The assessment method required must depend on the competency being assessed.
5. Practice activities must not be confused with formal assessment results.
6. AI may assist evaluation but must not make final competency or recognition decisions.
7. Competency decisions and badge awards must have an authorised human decision-maker.
8. Assessment attempts, submissions, reviews and recognition history must be traceable.
9. Existing role, department and learner access boundaries must be preserved.
10. Integrations must remain read-only unless a separate workflow is explicitly approved.

## 3. Stage 6 — Assessment, scoring and feedback

### 3.1 Purpose

Stage 6 turns learner activity and submitted evidence into structured assessment outcomes.

It provides the mechanisms for:

- Formal examinations.
- Practical assignments and demonstrations.
- Rubric-based evaluation.
- Criterion-level and overall scoring.
- Trainer review and feedback.
- Reassessment and resubmission.
- Optional AI-assisted evaluation.
- Evidence that can support a competency decision.

A completed lesson or practice activity alone must not automatically establish competency.

### 3.2 Formal examinations

Formal examinations measure a learner's understanding of concepts, principles, procedures and relevant knowledge.

The examination system should support:

- Assessment definitions and versioning.
- Question banks and reusable questions.
- Multiple-choice and other supported question types.
- Answer options and protected answer keys.
- Marks and question-level scoring.
- Pass marks and assessment rules.
- Time limits where appropriate.
- Attempt limits and reassessment rules.
- Examination instructions and learner acknowledgement.
- Attempt start, save, submission and result processing.
- Review of responses that require human judgement.

Objective questions may be automatically scored using protected answer keys. Questions requiring interpretation or professional judgement must be reviewed by an authorised assessor.

Submitted attempts must be preserved. Corrections and subsequent reviews must not silently rewrite the original submitted responses.

An examination version must remain unchanged once it has been used for an attempt. Changes to an examination should create a new version.

Practice quizzes and formative knowledge checks must remain separate from formal examination attempts and results.

**Illustrative logical data entities:**

- `assessments`
- `assessment_versions`
- `question_banks`
- `questions`
- `question_options`
- `assessment_questions`
- `assessment_attempts`
- `assessment_responses`
- `assessment_results`

These are proposed names, not approved database objects or migration definitions.

### 3.3 Practical assessments

Practical assessments determine whether a learner can apply knowledge and perform the work required by a competency.

They should support:

- Practical task definitions and versions.
- Assignment of practical tasks to learners.
- Submission instructions and deadlines where applicable.
- Rubrics and rubric versions.
- Rubric criteria and performance descriptors.
- Evidence descriptions and references.
- Submission history and resubmission.
- Criterion-level scores and comments.
- Overall assessment outcomes.
- Reviewer feedback and reassessment instructions.

A practical submission must preserve the evidence and version that were actually assessed. A resubmission creates a new submission record or version; it must not erase the earlier submission or its review history.

#### Rubric model

Rubrics should use configurable criteria, weights and performance descriptors.

An illustrative scale is:

| Score | Meaning |
|---|---|
| 0 | No evidence demonstrated |
| 1 | Beginning |
| 2 | Developing |
| 3 | Competent |
| 4 | Strong |

A rubric may assign different weights to criteria. The final percentage or score should be calculated using the rubric version applicable to that submission.

**Illustrative CRM Foundations rubric:**

| Criterion | Illustrative weight |
|---|---:|
| Accuracy of business information | 20% |
| Quality of research sources | 20% |
| Lead qualification | 20% |
| CRM record completeness | 20% |
| Presentation and organisation | 20% |

The example is a starting point, not a universal rubric. Each competency should have criteria appropriate to the work being assessed.

**Illustrative logical data entities:**

- `practical_assessments`
- `practical_assessment_versions`
- `rubrics`
- `rubric_versions`
- `rubric_criteria`
- `practical_submissions`
- `submission_evidence`
- `criterion_scores`
- `practical_reviews`

These are proposed names, not approved database objects or migration definitions.

### 3.4 How examinations and practical assessments combine

Skills Lab will support both formal examinations and practical assessments.

The required assessment combination will be determined by the competency:

- Some competencies may require a formal examination.
- Some may require a practical demonstration.
- Some may require both.
- A competency should not be forced to use both methods where one is not relevant.

For example, a CRM proficiency competency may require knowledge of CRM principles and a practical demonstration of accurate CRM work.

The competency definition and its assessment requirements must make the required evidence clear to the learner and reviewer.

Passing an examination is not automatically the same as demonstrating a practical competency.

### 3.5 Feedback and scoring

Feedback is a core part of Stage 6, not an afterthought.

The learner should receive useful and understandable feedback, including where applicable:

- Assessment name and version.
- Submission or attempt reference.
- Overall score and outcome.
- Criterion-level scores.
- Criterion-level explanations.
- Demonstrated strengths.
- Areas requiring improvement.
- Recommended learning activities.
- Reassessment or resubmission requirements.
- Reviewer identity and review date.
- Assessment and review history.

Feedback outcomes may include:

- Passed.
- Not yet passed.
- Reassessment required.
- Under review.
- Withdrawn.

The exact outcome rules must be defined for each assessment type.

A formal examination result, practical assessment result and competency achievement are related but distinct records.

### 3.6 Competency evidence and final decisions

The existing `competency_achievements` and `competency_review_history` records remain the authoritative competency evidence and decision layer.

Stage 6 assessment records should provide traceable supporting evidence for competency review. They must not introduce a second, competing competency decision system.

The existing `learning_review_competency_evidence` RPC should be retained for final competency decisions, subject to verification of its permissions and behaviour before implementation.

The intended flow is:

1. Learner completes a formal examination or practical task.
2. The assessment attempt or practical submission is preserved.
3. Objective scoring and/or human review takes place.
4. The learner receives assessment feedback.
5. Relevant evidence is submitted or linked to the competency evidence workflow.
6. An authorised reviewer makes the competency decision.
7. The decision and review history are preserved.
8. Verified competencies become eligible for Stage 7 recognition.

Lesson completion alone must not award a competency.

### 3.7 AI-assisted assessment

AI is an optional assistance layer within Stage 6.

It may help an authorised trainer or reviewer:

- Compare submitted evidence against rubric criteria.
- Identify missing or unclear evidence.
- Suggest criterion scores with explanations.
- Draft feedback.
- Identify strengths and improvement areas.
- Recommend relevant learning activities.
- Highlight inconsistencies for human review.

AI must not:

- Award or revoke a competency.
- Finalise a formal examination or practical assessment outcome without the required human review.
- Issue or revoke a badge.
- Write final learner decisions autonomously.
- Invent evidence or claim that a learner demonstrated something not present in the submission.
- Bypass role, department or reviewer permissions.

AI output must be clearly labelled as a suggestion. The authorised human reviewer remains responsible for the final assessment and competency decision.

#### Provider-independent architecture

The application should use an internal provider abstraction rather than depend directly on one AI vendor.

Conceptual components:

- `AssessmentAIProvider`
- `AssessmentInput`
- `AssessmentSuggestion`

The provider interface should allow the implementation to change providers without rewriting the assessment workflow.

The system should validate AI responses against a strict typed structure before displaying or storing them.

Where AI suggestions are retained, the system should record relevant metadata such as:

- Provider.
- Model.
- Prompt or evaluation template version.
- Request timestamp.
- Assessment and submission reference.
- Suggested scores and explanations.
- Trainer acceptance, edits or rejection.

AI processing must take place server-side. Private provider credentials must never be exposed to the browser.

#### Privacy and cost controls

No real learner evidence should be sent to an external AI provider until privacy, retention, data-use and security implications have been reviewed.

The first implementation should use a mock provider and synthetic assessment data. This allows the workflow and user interface to be built and tested without incurring inference costs or disclosing learner information.

A later provider decision must consider cost, availability, quotas, data handling, latency and hardware requirements. A free account or read token must not be assumed to include free inference.

### 3.8 Stage 6 user interfaces

#### Learner interface

Extend the existing learner experience rather than replacing it.

The existing Feedback area should become the learner's assessment results and feedback centre.

It should present:

- Formal examination history and results.
- Practical assessment submissions and results.
- Criterion-level feedback.
- Overall outcomes.
- Reassessment requirements.
- Submission and review history.
- Clearly labelled AI-assisted feedback where applicable.

Learners should be able to distinguish practice results from formal assessment results.

#### Trainer interface

Provide a focused assessment and review workspace for authorised trainers.

It should support:

- Assessment and question management.
- Practical assignment management.
- Rubric creation and versioning.
- Assigned learner review queues.
- Submission and attempt inspection.
- Criterion-level scoring.
- AI suggestions where enabled.
- Feedback preparation.
- Review decisions and audit history.

#### Supervisor interface

Supervisors should be able to monitor learners within their authorised department scope.

They should see relevant progress, assessment status, performance gaps and coaching needs without gaining unrestricted access to other departments' records.

#### Administrator interface

Extend the existing administration workspace with an Assessment Management area.

It should support authorised management of assessment definitions, question banks, practical assessments, rubrics, review configuration and AI settings.

Administrative access must not automatically imply permission to make every assessment or competency decision. Decision authority must be explicit.

## 4. Stage 7 — Competency recognition and badges

### 4.1 Purpose

Stage 7 converts verified competencies into traceable internal recognition.

Recognition should be based on assessed and approved evidence, not merely on participation or lesson completion.

### 4.2 Competency verification

A competency becomes eligible for recognition only when its defined evidence and assessment requirements have been satisfied and an authorised reviewer has approved the competency decision.

The existing competency evidence and review history remain authoritative.

Stage 7 must preserve the link between:

- The learner.
- The competency.
- The supporting assessment or practical evidence.
- The review decision.
- The authorised reviewer.
- The resulting recognition.

### 4.3 Badge definitions

The system should support badge definitions with:

- Name and description.
- Badge image or visual asset.
- Department or cross-department scope.
- Competencies required.
- Criteria and eligibility rules.
- Issuer or authorised awarding role.
- Badge version.
- Active or retired status.

Badge criteria must be versioned so that later changes do not rewrite the requirements under which an earlier badge was awarded.

**Illustrative logical data entities:**

- `badges`
- `badge_versions`
- `badge_criteria`
- `badge_awards`
- `badge_award_history`

These are proposed names, not approved database objects or migration definitions.

### 4.4 Eligibility and award approval

The system may automatically detect when a learner satisfies the configured eligibility requirements.

However, detecting eligibility is not the same as issuing a badge.

The approved process is:

1. The system identifies a potentially eligible learner.
2. An authorised administrator or designated recognition officer reviews the eligibility record.
3. The authorised person approves or rejects the award.
4. The award is recorded with its criteria version, issuer and issue date.
5. The learner sees the verified badge in their workspace.
6. Any later suspension or revocation requires an authorised decision and recorded reason.

Learners must never be able to award badges to themselves.

### 4.5 Recognition management interface

Add a Recognition Management area to the administration workspace.

It should support:

- Badge definition and version management.
- Criteria configuration.
- Eligibility queues.
- Award approval.
- Award history.
- Suspension and revocation with reasons.
- Issuer and decision audit records.

The recognition interface should make it clear which competencies and evidence support each proposed award.

### 4.6 Learner recognition interface

The existing Badges area should become the learner's verified recognition record.

It should distinguish:

- Earned and verified badges.
- Badges for which the learner is not yet eligible.
- Requirements still outstanding.
- Award dates.
- Badge descriptions and associated competencies.
- Verification information where available.

Illustrative locked badges must not be presented as actual awards.

### 4.7 Future certificates

A certificate framework may be introduced after the internal badge system is reliable.

Future certificates should have:

- Unique references.
- A clear issuing authority.
- Issue and, where applicable, expiry dates.
- A record of the supporting achievement.
- Privacy-safe verification.

GeekHub Skills Lab must not make claims of formal accreditation or external qualification recognition unless separately authorised and supported by the appropriate accreditation.

Public verification must reveal only the information necessary to verify authenticity. Private learner feedback, assessment answers, scores and submitted evidence must not be exposed.

## 5. Relationship between feedback, competency decisions and badges

Feedback and badges are connected, but they are not the same process.

| Layer | Purpose | Authority |
|---|---|---|
| Assessment and scoring | Measures performance against assessment requirements | Authorised assessor |
| Feedback | Explains results and improvement requirements | Authorised reviewer |
| Competency decision | Confirms whether competency has been demonstrated | Authorised competency reviewer |
| Badge recognition | Recognises an approved competency or combination of competencies | Authorised recognition officer |

The intended flow is:

**Learning → Practice → Assessment → Scoring and feedback → Competency decision → Badge eligibility → Human award approval → Verified badge**

This separation prevents a quiz score, lesson completion or AI suggestion from being mistaken for a verified competency.

## 6. Security, access control and audit

Stage 6 and Stage 7 must preserve the existing role and department access model.

Required controls include:

- Row-level security on all learner-specific assessment and recognition data.
- Learners may access only their own permitted attempts, submissions, results and feedback.
- Trainers may access only the learners and assessments within their authorised scope.
- Supervisors may see only the relevant department information they are permitted to access.
- Administrative permissions must be explicitly defined.
- Answer keys and protected examination data must not be exposed through learner-facing queries.
- Submitted attempts and evidence must remain attributable and traceable.
- Assessment and rubric versions must be preserved.
- Review decisions and recognition actions must be auditable.
- AI provider credentials must remain server-side.
- AI suggestions must not bypass human approval.
- External integrations remain read-only unless separately approved.

Security-definer functions must be reviewed for ownership, search path, execution grants and permission checks. Their use must not be assumed safe solely because they execute on the server.

### Existing Stage 4 assurance dependency

The Stage 4 review recorded a release HOLD pending mandatory RLS identity-isolation and concurrency assurance checks (GAP-01 and GAP-02).

Other follow-up items include department lifecycle behaviour, historical evidence review policy and review-history assertions.

Local migration application and local development do not constitute production release approval.

Stage 6 and Stage 7 production release must not bypass these outstanding assurance requirements. New assessment and recognition policies must also undergo their own security and behavioural testing.

## 7. Proposed implementation sequence

The following are logical implementation units, not created migrations or approved database changes.

### Stage 6

| Unit | Scope |
|---|---|
| 6.1 | Assessment definitions, versions and question banks |
| 6.2 | Examination attempts, responses, scoring and results |
| 6.3 | Practical assessment definitions, rubric versions and criteria |
| 6.4 | Practical submissions, evidence, criterion scores and feedback |
| 6.5 | AI suggestions, provider abstraction, privacy controls and audit |

### Stage 7

| Unit | Scope |
|---|---|
| 7.1 | Badge definitions, versions and eligibility criteria |
| 7.2 | Badge awards, approval, history, suspension and revocation |
| 7.3 | Learner recognition interface and privacy-safe verification |

Implementation should begin with the assessment and data model, followed by service-layer workflows, role-scoped administration and learner-facing results. AI integration should follow only after the human assessment workflow is reliable.

Badge recognition should be built on the verified competency decision process rather than independently duplicating it.

## 8. Assurance and release gates

### Stage 6 release gates

Before release, verify:

- Learners cannot access other learners' assessment records.
- Answer keys remain protected.
- Trainers cannot review learners outside their authorised scope.
- Assessment versions remain immutable after use.
- Submitted attempts and practical evidence remain attributable.
- Scoring calculations match the applicable rubric or examination version.
- Resubmission preserves previous submissions and reviews.
- Feedback is linked to the correct attempt or submission.
- AI suggestions cannot independently alter results or competency decisions.
- AI processing respects privacy and provider configuration.
- Relevant actions are auditable.

### Stage 7 release gates

Before release, verify:

- Learners cannot award badges to themselves.
- Eligibility is calculated against the correct criteria version.
- Only authorised people can approve awards.
- Award history is preserved.
- Suspension and revocation require authorised action and a reason.
- Recognition remains linked to verified competencies.
- Learner and public verification interfaces expose no private assessment information.

### Production readiness

Production readiness requires a separate security and release assessment. Passing local tests or applying local migrations is not sufficient evidence for production deployment.

## 9. Scope boundaries

The following remain outside the initial Stage 6 and Stage 7 implementation unless separately approved:

- Fully autonomous AI marking or competency decisions.
- Advanced examination proctoring or guarantees against cheating.
- Covert monitoring or unrestricted desktop capture.
- Public learner registration or a public learning marketplace.
- External write access to Trello, HubSpot or Notion.
- Formal accreditation claims.
- Public disclosure of private assessment evidence or feedback.
- A separate NestJS API solely for these stages.
- A full external digital-credential standard implementation.

## 10. Decisions recorded

The following architecture decisions have been approved:

1. **Both assessment methods:** Skills Lab will support formal examinations and practical assessments. The required combination will depend on the competency.
2. **Human assessment authority:** Trainers assess and recommend; authorised reviewers make final competency decisions. Supervisors oversee progress, and administrators manage the system and explicitly authorised recognition processes.
3. **Human badge approval:** The system may detect badge eligibility automatically, but a human must approve the award.
4. **AI is assistive:** AI may provide suggestions, but it cannot independently finalise assessment outcomes, competency decisions or badge awards.
5. **Provider independence:** AI integration will use an internal provider abstraction.
6. **Mock-first AI implementation:** Synthetic data and a mock provider will be used before any real learner evidence is sent to an external AI service.
7. **Existing competency records remain authoritative:** Stage 7 will build on the existing competency evidence and review-history model.
8. **Preserve the learner experience:** Existing learner-facing areas will be extended, not rebuilt.
9. **Read-only integrations:** External systems remain read-only unless a separate workflow is approved.
10. **Separate release approval:** Architecture approval does not authorise code changes, database changes, migrations or production deployment.

## 11. Approval and implementation boundary

This document records the approved Stage 6 and Stage 7 architecture.

Approval of this architecture authorises its preservation as project documentation. It does not, by itself, authorise implementation.

Before any application code, database schema, migration, integration write operation or deployment is changed, the exact implementation scope must be agreed separately.

The existing worktree and unrelated project changes must be preserved throughout implementation.
