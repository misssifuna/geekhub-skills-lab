# GeekHub Skills Lab --- API Implementation Blueprint

**Status:** Proposed implementation blueprint\
**Scope:** Stage 6 assessment workflows and Stage 7 recognition
foundations\
**Repository branch at review:** `feature/learner-experience-prototype`\
**Implementation status:** Planning only --- no application code or
database migrations changed during this review

------------------------------------------------------------------------

## 1. Purpose

This document translates the approved Stage 6--7 architecture and the
reviewed database/frontend contracts into an implementation plan for the
NestJS API.

It distinguishes:

-   functionality already present in the domain and application-service
    layers;
-   database capabilities and security boundaries already established;
-   missing application, persistence, API and frontend integration work;
-   the recommended implementation sequence and release gates.

The architecture document `docs/stage-6-7-architecture.md` remains the
controlling specification. This blueprint does not supersede it or
authorise changes to database migrations.

## 2. Executive summary

The repository contains a substantial assessment domain and
application-service foundation, plus a mock repository. The Stage 6
database migrations establish assessment persistence structures,
lifecycle guards, row-level security lockdown and selected
learner/trainer read operations. However, the review did not find a
production Supabase repository adapter or public trainer write RPCs for
marking, review and result release. The NestJS API is still a starter
rather than an implemented assessment API.

The existing frontend search also found no non-test consumers of the
assessment application-service functions. Consequently, the current
workflow is not yet demonstrated as connected to learner or trainer
screens.

The main implementation gaps are:

1.  Production persistence for trainer marks, reviews, feedback,
    aggregates and released results.
2.  A complete practical-assessment rubric review workflow in the
    application-service layer.
3.  NestJS authentication, authorisation, assessment endpoints and
    persistence orchestration.
4.  Frontend integration with the API.
5.  End-to-end tests across learner submission, trainer review and
    result release.

AI integration is deliberately later work. First establish reliable
human-led assessment and auditable persistence.

## 3. Verified current state

### 3.1 Domain and application services

The following assessment application-service functions exist in
`client/src/lib/assessment-service.ts`:

-   `startAssessmentAttempt`
-   `submitAssessmentAttempt`
-   `markAssessmentAttempt`
-   `reviewAssessmentAttempt`
-   `releaseAssessmentResult`

The domain module `client/src/lib/assessments.ts` contains assessment
types and pure validation logic, including question marks, rubric marks,
reviews, feedback, marking results, learner results and competency
mapping.

The application-service layer is designed to be independent of the UI
and persistence implementation. Repository contracts already exist for:

-   starting an attempt;
-   submitting an attempt;
-   automatic marking;
-   trainer review;
-   result release.

The formal trainer-review service checks that an attempt is awaiting
review, validates required manual short-answer marks, prevents duplicate
or inappropriate marks, recalculates the aggregate, and asks the
repository to save the marks, aggregate, review, feedback and attempt
completion together.

Result release is a separate service operation. It validates the attempt
state and supporting marking/review data before asking the repository to
persist the released result.

These are application-layer capabilities, not proof of production API
integration.

### 3.2 Practical-review gap

The database contains practical assessment and rubric-mark foundations.
The current application-service review workflow, however, is centred on
formal short-answer marking.

The reviewed service/repository code did not establish a complete
practical review workflow that accepts and validates:

-   rubric criteria and their maximum points;
-   criterion-level awarded points or qualitative outcomes;
-   assessor identity and feedback;
-   practical review decisions;
-   practical result aggregation and release prerequisites.

A dedicated practical-review application workflow is therefore required.
It should reuse the existing domain types and validators where
appropriate rather than creating a parallel assessment model.

### 3.3 Mock repository and frontend wiring

`client/src/lib/mock-assessment-repository.ts` implements mock
persistence for trainer review and result release.

The mock trainer-review operation stores marks, marking result, review,
feedback and the updated attempt together. The mock result-release
operation separately stores the released result and release timestamp.

A repository-wide search of non-test frontend source found the service
definitions and mock repository factory, but no actual screen/component
consumers of the workflow functions. This indicates that UI integration
remains unproven and is likely outstanding.

### 3.4 Database foundations and security boundary

The reviewed Stage 6 migrations are:

-   `supabase/migrations/20261203000100_stage_6_assessment_foundations.sql`
-   `supabase/migrations/20261205000100_stage_6_assessment_attempts_and_results.sql`

The second migration establishes assessment attempts, responses,
question marks, rubric marks, marking results, reviews, feedback,
attempt results and AI evaluation persistence. The review also confirmed
lifecycle guards, foreign-key/check constraints, RLS lockdown and
restricted function privileges.

Relevant learner operations include starting attempts, saving responses
and submitting attempts. Trainer read operations include:

-   `get_assessment_attempts_for_review(uuid)`
-   `get_formal_attempt_responses_for_review(uuid)`
-   `get_practical_attempt_submission_for_review(uuid)`

The trainer read RPCs use the authenticated caller context, check
`auth.uid()`, and enforce trainer/pathway access. The NestJS API must
therefore forward the authenticated trainer's JWT when calling these
operations. It must not substitute the Supabase service-role identity
for trainer-scoped reads.

The review did not find public trainer write RPCs for inserting/updating
question marks, rubric marks, attempt reviews or released results.
Private triggers and operation guards exist, but they do not themselves
provide a callable application write path.

The database has transaction-scoped operation authorisation. Private
operation records identify the attempt, operation and authenticated
actor; guards verify the matching operation within the transaction. Any
future write RPCs must preserve this model and satisfy the relevant
guards. Do not bypass it with direct table writes.

### 3.5 Existing AI persistence

The database includes AI evaluation run/item persistence and trainer
decision records, together with service-role RPCs for creating,
starting, adding items to, completing, failing and cancelling AI
evaluation runs.

This is persistence infrastructure, not an integrated AI provider or
callable AI assessment endpoint. No external provider integration was
established by this review.

The architecture requires AI output to remain advisory. It must not
autonomously finalise marks, assessment outcomes, competency decisions
or badges.

## 4. Target architecture

Retain the existing TypeScript assessment domain and application-service
rules wherever practical. NestJS should provide the server boundary and
orchestrate the existing application capabilities rather than duplicate
business rules.

Recommended logical flow:

``` text
Learner / Trainer UI
        |
        v
NestJS API
  - Authentication
  - Role and pathway authorisation
  - DTO validation
  - Assessment controllers
  - Application-service orchestration
        |
        v
Assessment application services
  - Start / submit
  - Automatic marking
  - Formal trainer review
  - Practical rubric review
  - Result release
        |
        v
Repository interfaces
        |
        v
Supabase persistence adapter
  - Trainer-scoped reads using caller JWT
  - Approved transactional write RPCs
  - No direct client table writes
        |
        v
Supabase database
  - RLS and grants
  - Lifecycle guards
  - Transaction-scoped operation checks
  - Audit metadata
```

The exact module and folder layout should follow the existing NestJS
project conventions after a focused inspection of `api/src`. Avoid
moving or duplicating domain code until its current import/build
boundaries are understood.

## 5. Authentication and authorisation requirements

1.  Authenticate every learner/trainer API request.
2.  Derive the actor identity from the verified access token; never
    trust a caller-supplied `learnerId`, `reviewerId` or `assessorId` as
    proof of identity.
3.  Enforce role, department/pathway and learner-scope permissions on
    the server.
4.  Forward the caller's JWT for trainer-scoped Supabase read RPCs so
    database checks evaluate the actual user.
5.  Keep the Supabase service-role key server-side only. Use it only for
    operations explicitly designed for trusted server execution; it is
    not a replacement for trainer identity.
6.  Never expose answer keys or private marking configuration to learner
    endpoints.
7.  Do not grant browser clients direct write access to assessment
    tables.
8.  Record the authenticated actor and reason for authorised
    corrections.
9.  Keep credentials in server environment configuration and out of
    source control, logs and API responses.

## 6. API surface proposal

These are proposed endpoint contracts, not existing routes. Confirm
naming and DTO shapes against the current NestJS conventions before
implementation.

  -----------------------------------------------------------------------------------------------------
  Method            Proposed route                                  Purpose           Access
  ----------------- ----------------------------------------------- ----------------- -----------------
  GET               `/assessments`                                  List assessments  Authenticated,
                                                                    visible to the    scoped
                                                                    caller            

  GET               `/assessments/:assessmentId`                    Read published    Authenticated,
                                                                    assessment        scoped
                                                                    metadata          

  POST              `/assessments/:assessmentId/attempts`           Start an attempt  Eligible learner

  GET               `/attempts/:attemptId`                          Read own attempt  Owning learner or
                                                                    state             authorised
                                                                                      reviewer

  PUT               `/attempts/:attemptId/responses/:questionId`    Save/update an    Owning learner,
                                                                    allowed response  in permitted
                                                                                      state

  PUT               `/attempts/:attemptId/practical-submission`     Save practical    Owning learner,
                                                                    submission data   in permitted
                                                                                      state

  POST              `/attempts/:attemptId/submit`                   Submit attempt    Owning learner

  GET               `/trainer/assessments/:assessmentId/attempts`   List reviewable   Authorised
                                                                    attempts          trainer

  GET               `/trainer/attempts/:attemptId/submission`       Read review       Authorised
                                                                    material without  trainer
                                                                    answer-key        
                                                                    leakage           

  POST              `/trainer/attempts/:attemptId/review`           Save formal or    Authorised
                                                                    practical human   trainer
                                                                    review            

  POST              `/trainer/attempts/:attemptId/result-release`   Release a         Authorised
                                                                    validated result  reviewer/role

  GET               `/learners/me/assessment-results`               List the          Owning learner
                                                                    learner's         
                                                                    released results  
  -----------------------------------------------------------------------------------------------------

Implementation notes:

-   The route list is a proposal, not a commitment to expose every
    operation immediately.
-   Keep trainer review and result release as distinct operations,
    matching the existing service design and database lifecycle.
-   A practical submission should have a clear draft/save/submit
    contract. The exact behaviour must be reconciled with the existing
    database submission correction and immutability rules.
-   Use explicit response DTOs. Do not return database rows wholesale.
-   Consider idempotency and safe retry behaviour for submission, review
    and release requests.
-   Return consistent validation, permission and lifecycle-conflict
    errors without leaking private assessment data.

## 7. Persistence work required

### 7.1 Build a production repository adapter

Implement production adapters for the existing repository interfaces,
keeping domain/application services independent of Supabase SDK details.

At minimum, map:

-   assessment/version reads;
-   learner attempt reads and creation;
-   response reads and saves;
-   practical submission reads and saves;
-   automatic marking persistence;
-   trainer review reads and writes;
-   result release reads and writes.

Do not treat the mock repository as production persistence.

### 7.2 Add controlled trainer write operations

Before implementing the adapter, design and review database RPC
contracts for the missing trainer writes. The required operations
include:

-   initial formal question marks;
-   initial practical rubric marks;
-   trainer review/decision and feedback;
-   aggregate marking result updates;
-   result release;
-   authorised corrections with reason and actor attribution.

These operations must execute the related writes atomically where the
domain requires it. They must insert the correct private operation
record in the same transaction so existing guards can validate the
write.

Formal review should atomically persist the required marks, aggregate,
review and feedback. Practical review should atomically persist
criterion marks, decision, assessor feedback and any required aggregate.
Result release remains a separate, guarded operation after the
assessment is complete and eligible.

The existing paired review/result correction rule must remain intact:
where required, a review correction and its corresponding result
correction must be performed together in one transaction.

Do not disable triggers, weaken RLS, grant broad table privileges or
write around the guards to make the API easier to implement.

### 7.3 JWT and service-role separation

Use the user's access token for trainer-scoped reads and any RPCs whose
guards rely on `auth.uid()`.

For trusted server operations that intentionally require service-role
execution, define a narrow, explicit boundary. Verify the caller's
authorisation in the API and preserve actor attribution in the database
operation contract. Do not assume a service-role request automatically
represents the trainer.

## 8. Application-service work required

1.  Preserve and test the existing start, submit, automatic marking,
    formal review and result-release services.
2.  Add a practical-review service using rubric marks, criterion
    validation, assessor feedback and practical decision rules.
3.  Ensure all marks are tied to the exact attempt and assessment
    version.
4.  Validate points against each question or rubric criterion maximum.
5.  Require a valid qualitative outcome or points where the schema
    requires one.
6.  Prevent duplicate, unknown or out-of-scope marks.
7.  Ensure unresolved human review prevents result release.
8.  Keep formal recommendation and practical decision semantics
    distinct.
9.  Preserve correction reasons, reviewer identity and update history.
10. Do not award Stage 4 competencies automatically as a side effect of
    a trainer review or result release.

## 9. AI integration boundary

AI integration should follow reliable human-led assessment, not precede
it.

The first implementation should use a mock provider with synthetic
assessment evidence. Preserve the provider-independent abstractions
described by the architecture:

-   `AssessmentAIProvider`
-   `AssessmentInput`
-   `AssessmentSuggestion`

AI suggestions may identify evidence relevant to rubric criteria, flag
missing or unclear evidence, suggest provisional criterion scores and
explanations, draft feedback, or recommend learning activities.

AI must not:

-   finalise assessment results;
-   replace an authorised trainer's review;
-   autonomously award or revoke competencies or badges;
-   invent learner evidence;
-   bypass pathway, department or reviewer permissions.

Persist provider/model identifiers, prompt/template version, request
timestamp, assessment/submission reference, suggestions and the
trainer's acceptance, edits or rejection.

Do not send real learner evidence to an external provider until privacy,
retention, data-use, security and cost reviews are completed. An API key
or free account does not establish free inference or acceptable data
handling.

## 10. Frontend integration

Once the API contracts and persistence operations are stable:

1.  Identify the actual learner and trainer screen components and their
    current data sources.
2.  Connect learner assessment listing, attempt start, response saving,
    practical submission and submission confirmation to the API.
3.  Connect trainer review queues and formal review screens to the
    trainer endpoints.
4.  Build or complete practical rubric-review screens.
5.  Connect result release to an explicit authorised trainer action.
6.  Ensure learner result screens show released results only.
7.  Keep provisional AI suggestions visually and semantically distinct
    from final human decisions.
8.  Remove mock repository use from production flows while retaining
    mocks for unit/component tests.

Do not assume that the presence of service functions means a screen is
already wired to them.

## 11. Testing strategy

### Unit tests

-   Existing domain validators and service rules.
-   Formal manual-mark completeness and duplicate prevention.
-   Practical rubric maximums, outcomes and decision validation.
-   Result release eligibility.
-   Correction actor/reason requirements.

### Repository and database integration tests

-   Caller JWT is preserved for trainer reads.
-   Unauthorised trainers cannot access another pathway's learners.
-   Learners cannot read answer keys or another learner's attempt.
-   Direct table writes remain unavailable to browser roles.
-   RPCs satisfy operation-record and trigger guards.
-   Multi-record review writes are atomic.
-   Result release fails when review/marking prerequisites are
    incomplete.
-   Paired review/result corrections cannot be split across
    transactions.

### API tests

-   Authentication and role enforcement.
-   DTO validation and lifecycle conflicts.
-   Correct error mapping without sensitive data leakage.
-   Idempotent or safely retryable submission/review/release behaviour.

### End-to-end tests

-   Learner starts and submits a formal attempt.
-   Objective questions are automatically marked.
-   A formal attempt requiring human review is queued.
-   Trainer reviews and saves manual marks, feedback and decision.
-   Authorised reviewer releases the result.
-   Learner sees only the released result.
-   Learner submits a practical task and an authorised trainer completes
    rubric review and release.
-   An unauthorised user is prevented from reviewing, releasing or
    correcting results.

Use synthetic learner data in development and automated tests.

## 12. Stage 7 recognition boundary

Stage 7 should build on verified competency evidence and authorised
decisions, not create a duplicate assessment or competency truth source.

The Stage 6 API should not silently award badges. Stage 7 should
introduce separate recognition workflows for:

-   badge definitions and versioned criteria;
-   eligibility detection;
-   authorised approval/rejection;
-   award history;
-   authorised suspension/revocation with reasons;
-   learner-facing earned and outstanding recognition;
-   privacy-safe verification.

Eligibility is not an award. Learners must not self-award. Locked or
illustrative badges must not appear as verified awards. Certificate
functionality should remain a later foundation until badge recognition
is reliable and accreditation claims can be substantiated.

## 13. Recommended implementation sequence

  -------------------------------------------------------------------------
  Step                    Work package              Exit condition
  ----------------------- ------------------------- -----------------------
  1                       Inspect current `api/src` NestJS conventions and
                          structure and package     existing auth are
                          boundaries                understood

  2                       Finalise practical-review Unit-tested practical
                          domain/service contract   review rules

  3                       Design controlled         Reviewed transaction,
                          database write RPCs       actor and guard
                                                    contracts

  4                       Implement and test        All existing security
                          RPCs/migrations           and lifecycle guards
                                                    pass

  5                       Implement production      Existing application
                          Supabase repositories     services run against
                                                    real persistence

  6                       Implement NestJS          Authenticated API
                          assessment                contract tests pass
                          module/controllers/DTOs   

  7                       Connect learner and       End-to-end human
                          trainer screens           assessment workflow
                                                    passes

  8                       Add mock AI provider      Suggestions remain
                          using synthetic evidence  advisory and auditable

  9                       Complete Stage 6 release  Human-led assessment is
                          gates                     reliable and secure

  10                      Begin Stage 7 recognition Stage 6 evidence and
                          work                      decision records are
                                                    authoritative
  -------------------------------------------------------------------------

This sequence is intentionally conservative. Do not build all
controllers against guessed RPC names or schemas before the database
contracts are agreed.

## 14. Stage 6 release gates

Stage 6 is not complete until tests demonstrate:

-   correct learner and trainer access scope;
-   answer-key confidentiality;
-   immutable assessment/version attribution;
-   reliable submission and resubmission history;
-   correct deterministic objective marking;
-   complete manual and practical review;
-   feedback linked to the correct attempt;
-   atomic marking/review persistence;
-   explicit and authorised result release;
-   correction history and reasons;
-   AI cannot alter or finalise human decisions;
-   no unreviewed result is released;
-   no direct browser write path bypasses database controls.

## 15. Stage 7 release gates

Stage 7 must demonstrate:

-   no learner self-award;
-   eligibility is distinct from approval and award;
-   criteria version used for each award is preserved;
-   only authorised roles can approve, suspend or revoke;
-   suspension/revocation requires a reason and preserves history;
-   every award links to verified competency evidence;
-   learner-facing recognition is accurate;
-   verification exposes no private learner information.

## 16. Scope and change control

This blueprint records findings from a read-only review. It does not
authorise:

-   changing existing migrations;
-   creating or applying migrations;
-   modifying RLS policies, grants or triggers;
-   adding provider credentials or calling an external AI service;
-   changing frontend behaviour;
-   changing Notion, Trello or other connected workspaces;
-   staging, committing, resetting or otherwise changing Git state.

Before each implementation work package, inspect the exact files and
agree on its scope. Keep database changes separate from API code changes
and validate each layer before proceeding.

------------------------------------------------------------------------

**Controlling reference:** `docs/stage-6-7-architecture.md`\
**Related references:** `docs/stage-6-persistence-design.md`,
`docs/stage-6-relational-schema-specification.md`,
`docs/stage-6-technical-specification.md`
