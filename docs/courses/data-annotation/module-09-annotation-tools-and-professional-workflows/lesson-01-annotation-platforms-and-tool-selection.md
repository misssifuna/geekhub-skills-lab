# Module 09 · Lesson 01: Annotation Platforms and Tool Selection

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 09 — Annotation Tools and Professional Workflows  
**Lesson:** 01 — Annotation Platforms and Tool Selection  
**Estimated study time:** 3–4 hours  
**Prerequisites:** Modules 01–08, especially annotation task design, data quality, validation and responsible data handling.

## 1. Introduction

Annotation platforms are the working environments in which people inspect source data, apply labels, record decisions, collaborate with reviewers and prepare outputs for downstream use. They may be simple spreadsheets, specialist desktop applications, browser-based platforms, internal tools or large-scale managed annotation systems.

The platform influences how work is organised, what decisions can be recorded, which errors are prevented, how disagreements are reviewed and whether outputs can be exported reliably. A poorly selected tool can make a clear task difficult. A well-selected tool can support consistency and traceability, but it cannot replace sound guidelines, trained annotators or meaningful quality control.

This lesson introduces the annotation tool landscape and a structured method for selecting tools based on requirements rather than marketing claims.

**Central principle: Select the tool that supports the task, people, data and governance requirements. Do not redesign the task around the limitations of a convenient tool without understanding the consequences.**

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Define an annotation platform and distinguish it from adjacent data tools.
2. Identify common platform categories and their strengths and limitations.
3. Translate an annotation brief into functional and non-functional tool requirements.
4. Evaluate usability, accessibility, collaboration and quality-control capabilities.
5. Assess privacy, security, vendor and data-residency considerations.
6. Compare import/export, schema, API and interoperability capabilities.
7. Conduct a structured tool evaluation using a weighted scorecard.
8. Plan a pilot and acceptance test before full deployment.
9. Recognise vendor lock-in, hidden costs and operational risks.
10. Recommend a platform with documented assumptions and limitations.

## 3. What is an annotation platform?

An annotation platform is a software environment that enables users to inspect source material and create, edit, review, organise or export annotations.

Depending on the task, it may support:
- Text classification, span labelling, named entities and relations.
- Image classification, bounding boxes, polygons, masks and keypoints.
- Audio transcription, timestamps, speaker labels and sound events.
- Video frame labelling, object tracks, actions and temporal events.
- LLM response evaluation, preference ranking, rubric scoring and safety labels.
- Dataset management, sampling, review, adjudication and export.

A platform may provide all or only some of these capabilities. A project should verify support for the exact annotation operations it requires.

### 3.1 Platform versus adjacent systems

| System | Primary purpose | Relationship to annotation |
|---|---|---|
| Annotation platform | Create and review labels | Main work environment |
| Data labelling service | May provide platform plus workforce or managed operations | Tool and service may be bundled |
| Data catalogue | Discover and govern datasets | Helps track dataset assets and metadata |
| Data storage | Store source files and outputs | Holds assets and exports |
| ETL/data pipeline | Transform and move data | Prepares imports and processes exports |
| Quality dashboard | Monitor quality and production metrics | Uses annotation and review data |
| Project management tool | Plan tasks, owners and deadlines | Coordinates work outside the annotation interface |
| Version control | Track changes to code and structured artefacts | Can version guidelines, schemas and scripts |

Do not assume a platform includes every adjacent capability. Map system boundaries and ownership.

### 3.2 Tool, platform, workflow and service

These terms are related but distinct:
- A **tool** performs a particular operation, such as drawing a polygon or transcribing audio.
- A **platform** combines multiple tools and workflow functions in one environment.
- A **workflow** defines the sequence of tasks, decisions, checks and handoffs.
- A **service** may provide people, management, infrastructure or completed annotations, in addition to software.

A vendor may sell software, managed annotation services or both. Evaluate the actual arrangement.

## 4. Categories of annotation tools

### 4.1 General-purpose and lightweight tools

Examples include controlled spreadsheets, form builders and simple database interfaces.

**Useful when:**
- The task is small and low-complexity.
- Labels are simple and tabular.
- The team needs a quick pilot.
- The data can be safely handled in the chosen environment.

**Limitations:**
- Weak support for rich media and spatial annotation.
- Manual validation may be necessary.
- Review and adjudication can become difficult.
- Concurrent editing and audit trails may be limited.
- Complex taxonomies can become fragile.

A spreadsheet is not automatically unsuitable. It is unsuitable when its limitations conflict with project requirements or controls.

### 4.2 Specialist text annotation platforms

These may support:
- Document and sentence classification.
- Entity and span annotation.
- Relations and event extraction.
- Coreference and discourse labels.
- Search, filtering and batch review.
- Pre-annotation and model-assisted suggestions.

Evaluate span behaviour, overlapping labels, nested entities, relation representation, Unicode handling, language support and export semantics.

### 4.3 Computer vision platforms

These may support:
- Image classification.
- Bounding boxes and rotated boxes.
- Polygons and masks.
- Keypoints and skeletons.
- Video frame navigation and object tracking.
- Attribute and relationship labels.

Evaluate coordinate conventions, image scaling, polygon editing, interpolation, occlusion handling, track identity, frame sampling and export compatibility.

### 4.4 Audio and speech platforms

These may support:
- Playback and waveform navigation.
- Transcription and text alignment.
- Word and utterance timestamps.
- Speaker diarization.
- Non-speech vocal events.
- Emotion or paralinguistic labels.

Evaluate timestamp precision, audio playback controls, channel handling, overlap representation, speaker identity policy and export time units.

### 4.5 Video annotation platforms

Video tools may combine frame extraction, timeline controls, spatial labels and track management.

Evaluate:
- Frame-rate and timestamp handling.
- Seeking and playback speed.
- Object track continuity.
- Keyframe interpolation.
- Occlusion and reappearance workflows.
- Temporal event boundaries.
- Exported frame and track references.

### 4.6 LLM and generative AI evaluation platforms

These may support:
- Prompt and response review.
- Rubric-based scoring.
- Pairwise preference comparisons.
- Factuality and groundedness assessment.
- Safety and refusal labels.
- Tool-use and trajectory evaluation.
- Human feedback and adjudication.

Evaluate evidence presentation, rubric versioning, pairwise randomisation, blind review, confidence capture, rationale fields, safety escalation and provenance of model outputs.

### 4.7 Custom-built internal tools

A team may build its own application when standard platforms do not meet critical requirements.

Advantages can include:
- Exact workflow fit.
- Custom integrations.
- Control over data model and user experience.
- Tailored permissions and reporting.

Risks include:
- Engineering and maintenance cost.
- Security responsibility.
- Accessibility and usability gaps.
- Incomplete audit and export functions.
- Dependency on a small number of developers.
- Long-term support burden.

Custom software is not automatically more secure or cheaper. Total lifecycle cost matters.

## 5. Convert the project brief into requirements

Tool selection should begin with a requirements document, not a vendor shortlist.

### 5.1 Functional requirements

Functional requirements describe what the system must do.

Examples:
- Import specified source formats.
- Display source material at usable resolution.
- Support the required label types.
- Enforce required fields and allowed values.
- Save draft and submitted annotations.
- Assign work to authorised users.
- Support review, correction and adjudication.
- Record guideline and schema versions.
- Export data in a documented format.
- Provide required search, filtering and reporting.

Use testable language. “Easy to use” is not a complete requirement. “A trained annotator can complete the defined task without losing labels when navigating between records” is more testable.

### 5.2 Non-functional requirements

Non-functional requirements describe how the system should operate.

Examples:
- Performance and responsiveness.
- Availability and recovery.
- Accessibility and language support.
- Security and privacy controls.
- Scalability and concurrency.
- Maintainability and support.
- Interoperability and portability.
- Usability and learning effort.
- Cost and licensing predictability.

### 5.3 Requirement priority

A practical classification:
- **Must have:** A release-blocking requirement.
- **Should have:** Important; a documented workaround may be acceptable temporarily.
- **Could have:** Useful improvement, not essential to initial delivery.
- **Out of scope:** Explicitly excluded from this selection.

Do not allow a vendor demonstration to silently redefine a must-have requirement as optional.

### 5.4 Requirements traceability matrix

| ID | Requirement | Priority | Verification method | Result |
|---|---|---|---|---|
| FR-01 | Support overlapping entity spans | Must | Functional test | Pending |
| FR-02 | Export source IDs and offsets | Must | Export inspection | Pending |
| NFR-01 | Restrict project access by role | Must | Permission test | Pending |
| NFR-02 | Support keyboard navigation | Should | Usability test | Pending |
| NFR-03 | Provide documented export API | Should | Technical review | Pending |

Each requirement should have an owner, test method and acceptance criterion.

## 6. Evaluate the annotation experience

A platform can technically support a task while making it unnecessarily difficult for annotators.

### 6.1 Interface clarity

Inspect:
- Visibility of instructions and label definitions.
- Clear distinction between draft, submitted and reviewed states.
- Predictable navigation.
- Undo and correction behaviour.
- Clear warnings for invalid or incomplete work.
- Useful keyboard shortcuts.
- Consistent placement of controls.
- Ability to inspect source evidence while labelling.

### 6.2 Cognitive load

The interface should help annotators focus on the evidence and decision. Excessive menus, hidden controls, repeated context switching and ambiguous status indicators increase cognitive load.

Evaluate whether the interface:
- Shows the relevant context.
- Avoids unnecessary repeated data entry.
- Supports the task's natural sequence.
- Makes uncertainty and escalation visible.
- Prevents accidental submission or destructive edits.

### 6.3 Accessibility

Consider:
- Keyboard-only operation.
- Screen-reader compatibility where required.
- Colour contrast and non-colour status cues.
- Text resizing and zoom.
- Captions or transcripts where appropriate.
- Clear focus indicators.
- Avoidance of unnecessary time pressure.
- Support for assistive technologies.

Accessibility requirements should be tested with representative users and the relevant assistive technology, not assumed from a vendor statement.

### 6.4 Usability testing

Observe representative annotators performing realistic tasks. Measure task completion, errors, time, requests for assistance and user-reported friction. Do not optimise only for speed; a fast workflow that increases defects is not an improvement.

## 7. Collaboration, roles and workflow controls

### 7.1 Common roles

A project may define:
- Project administrator.
- Project manager.
- Annotator.
- Reviewer.
- Adjudicator.
- Quality analyst.
- Data engineer.
- Privacy/security owner.
- Read-only auditor.

One person may hold multiple roles in a small project, but high-impact permissions should be deliberately controlled.

### 7.2 Role-based access

Verify that:
- Users can access only assigned projects and data.
- Annotators cannot change protected project configuration unless authorised.
- Reviewers can inspect and return work.
- Adjudicators can resolve disputes with a traceable decision.
- Administrators' actions are logged.
- Read-only reviewers cannot accidentally edit source data.
- Accounts can be promptly disabled when access is no longer needed.

Test permissions using separate test accounts and synthetic records.

### 7.3 Assignment and queue management

Look for:
- Work allocation by skill, language or modality.
- Workload visibility.
- Clear queue states.
- Due dates and priority rules.
- Reassignment and escalation.
- Duplicate assignment prevention where required.
- Sampling and blind-review support.

Automatic assignment rules should be transparent and monitored for unintended concentration or unfair workload distribution.

### 7.4 Review and adjudication

A platform should make it possible to preserve original decisions, reviewer feedback, corrections and final outcomes. Determine whether the system supports the project's actual review policy, rather than assuming a generic approve/reject button is enough.

## 8. Quality and validation capabilities

Inspect whether the platform can:
- Require mandatory fields.
- Restrict values to an approved taxonomy.
- Apply conditional validation.
- Prevent invalid submissions.
- Flag suspicious or incomplete annotations.
- Support gold-standard or calibration tasks where appropriate.
- Sample submitted work for review.
- Record reviewer feedback.
- Track defect categories and correction cycles.
- Export review history.

Platform validation should complement, not replace, independent dataset validation. Some checks are better implemented in a separate reproducible pipeline.

### 8.1 Pre-annotation and AI assistance

Some tools offer model-generated labels, suggestions, auto-segmentation or speech recognition.

Before enabling them:
1. Confirm that project policy permits model assistance.
2. Identify the model and version.
3. Record which labels were machine-generated and which were human-reviewed.
4. Define what level of human verification is required.
5. Evaluate error patterns and automation bias.
6. Ensure annotators can reject or correct suggestions.
7. Prevent unreviewed suggestions from being treated as ground truth.
8. Document the model's limitations and provenance.

Automation may improve throughput but can also spread systematic errors. Measure net quality impact.

## 9. Data import and export requirements

### 9.1 Import

Test:
- Supported file types and encoding.
- Maximum file size and batch size.
- Stable source identifiers.
- Directory and asset structure.
- Metadata preservation.
- Duplicate handling.
- Error reporting for rejected files.
- Media duration, dimensions and frame-rate interpretation.
- Unicode and multilingual content.
- Version and schema compatibility.

### 9.2 Export

Confirm that the platform exports:
- Source record or asset IDs.
- Annotation IDs.
- Labels and attributes.
- Coordinates or timestamps in documented units.
- Annotator and review metadata where permitted.
- Guideline/schema versions.
- Status and provenance.
- Required relations and track identities.
- Confidence or uncertainty fields where part of the task.

### 9.3 Round-trip testing

Import a small synthetic dataset, annotate it, export it and compare the result with the expected structure. Check for lost labels, changed IDs, offset shifts, coordinate transformations, missing metadata and unexpected null values.

A successful download is not proof of a correct export.

## 10. Privacy, security and vendor assessment

A platform may process personal, confidential or commercially sensitive data. Tool selection must include responsible data handling.

### 10.1 Security questions

Ask:
- How are users authenticated?
- Are roles and permissions granular?
- Is data encrypted in transit and at rest?
- Are audit logs available?
- Can project access be revoked?
- How are backups handled?
- Are exports controlled?
- How are vulnerabilities and incidents managed?
- Can the organisation configure retention and deletion?
- Are test and production environments separated?

The project should obtain evidence appropriate to its risk level. Do not rely solely on marketing claims or an unverified badge.

### 10.2 Privacy and contractual questions

Determine:
- What data the vendor receives.
- The purposes for which it may be processed.
- Whether the vendor uses customer data to train models.
- Where data is stored and processed.
- Which subprocessors are involved.
- Whether cross-border processing occurs.
- How long data is retained.
- How deletion and return are handled.
- How incidents are reported.
- What contractual and audit rights exist.

Obtain review from authorised privacy, security and legal specialists. The annotator should not independently approve a vendor for sensitive production data.

### 10.3 Data minimisation

Before uploading data, ask whether the platform needs the full source record. Use approved redaction, masking, minimisation or restricted access where compatible with the task.

### 10.4 Vendor exit and portability

Plan for the end of the relationship:
- Can all annotations and metadata be exported?
- Are export formats documented?
- Can the team retain guideline and taxonomy versions?
- Can data be deleted and deletion evidenced?
- Are there fees for exports or account closure?
- Can the project continue if the vendor changes pricing or discontinues a feature?

## 11. Cost, licensing and total cost of ownership

The advertised subscription price is only one part of cost.

Consider:
- Per-seat, per-project or usage-based pricing.
- Storage and bandwidth.
- API and export charges.
- Premium features.
- Support and onboarding.
- Training and migration.
- Custom development.
- Security and compliance work.
- Human review and quality operations.
- Vendor exit and data extraction.
- Internal administration and maintenance.

A low-cost tool can become expensive if it creates extensive manual work. A more expensive platform may be justified if it materially reduces risk or operational overhead. Evaluate using the same task and assumptions.

## 12. Structured tool evaluation and scorecard

### 12.1 Set mandatory gates first

Before weighted scoring, identify requirements that cannot be compromised. Examples include:
- Required modality and annotation capability.
- Acceptable privacy/security arrangements.
- Necessary access controls.
- Usable export of required fields.
- Contractual approval.
- Accessibility needs essential to the workforce.

A high average score cannot compensate for failure of a mandatory gate.

### 12.2 Weighted scorecard

Assign a weight to each criterion and score each candidate using an agreed scale, such as 1–5. Define what each score means before evaluating.

| Criterion | Example weight |
|---|---:|
| Task and modality fit | 20 |
| Quality and review controls | 15 |
| Data security and privacy | 20 |
| Export and interoperability | 15 |
| Usability and accessibility | 10 |
| Collaboration and workflow | 10 |
| Cost and support | 10 |
| **Total** | **100** |

Weighted score:

\[
S = \sum_{i=1}^{k} w_i r_i
\]

where \(w_i\) is the normalised weight and \(r_i\) is the candidate's rating. If weights are expressed as percentages, divide the weighted total by 100 to retain the rating scale.

Scores support comparison; they do not replace due diligence. Record evidence and confidence for each rating.

### 12.3 Example comparison

The following is a fictional demonstration, not a ranking of real products.

| Criterion | Weight | Platform A | Platform B |
|---|---:|---:|---:|
| Task fit | 20 | 5 | 4 |
| Quality controls | 15 | 4 | 3 |
| Security/privacy | 20 | 3 | 5 |
| Interoperability | 15 | 5 | 3 |
| Usability/accessibility | 10 | 4 | 4 |
| Collaboration | 10 | 4 | 4 |
| Cost/support | 10 | 3 | 4 |

Before calculating a total, verify mandatory requirements. If Platform A fails a non-negotiable privacy requirement, it is not eligible regardless of its score.

### 12.4 Evidence confidence

For every score, record whether it is based on:
- Vendor documentation.
- Demonstration.
- Contractual evidence.
- Independent testing.
- Pilot results.
- User interviews.
- Assumption not yet verified.

A score based only on a sales demonstration should have lower evidence confidence than a score supported by a reproducible pilot.

## 13. Pilot design and acceptance testing

Never select a production platform solely from a presentation.

### 13.1 Pilot goals

A pilot should answer:
- Can the tool perform the actual task?
- Can representative annotators use it?
- Are required controls available?
- Are exports correct?
- Does it scale to the expected workload?
- Are quality and productivity acceptable?
- Can privacy and security requirements be met?
- Are costs predictable?

### 13.2 Pilot dataset

Use a small, representative, synthetic or properly authorised dataset. Include ordinary cases, boundary cases, rare labels, difficult media, multilingual content where relevant and examples that exercise validation rules.

Do not use sensitive production data in a pilot unless the platform and processing arrangements have been approved.

### 13.3 Acceptance tests

Examples:
1. User with annotator role cannot edit taxonomy.
2. Required label is enforced before submission.
3. A reviewer can return an item with a reason.
4. Adjudication preserves original and final decisions.
5. Export retains source IDs and annotation metadata.
6. Timestamps remain within the expected unit and duration.
7. Coordinates remain consistent with the declared image dimensions.
8. An unauthorised user cannot access the project.
9. Deactivated user loses access.
10. Exported files pass independent schema validation.

### 13.4 Pilot success criteria

Define thresholds in advance. Include quality, task completion, usability, accessibility, export correctness, security and operational effort. Do not change acceptance criteria after seeing results simply to make a preferred candidate pass.

## 14. Implementation and change management

Once a platform is selected:
1. Obtain required approvals and contract.
2. Configure a test project.
3. Set roles and least-privilege access.
4. Load approved guidelines, taxonomy and schema.
5. Test imports and exports.
6. Train annotators and reviewers.
7. Run a controlled pilot.
8. Resolve defects and update configuration.
9. Approve production readiness.
10. Monitor performance and review changes.

### 14.1 Configuration governance

Treat project configuration as a controlled artefact. Record changes to:
- Labels and taxonomy.
- Required fields.
- Validation rules.
- Assignment logic.
- User roles.
- Review thresholds.
- Export settings.
- Pre-annotation models.
- Retention and access policies.

Material changes may require retraining, recalibration, revalidation or re-review.

### 14.2 Training and support

Training should include:
- Task purpose and intended use.
- Guideline and taxonomy navigation.
- Interface operation.
- Saving and submission states.
- Uncertainty and escalation.
- Privacy and security rules.
- Error correction and feedback.
- Accessibility features.
- Practice on representative examples.

Provide a safe route for reporting tool defects. Annotators should not invent workarounds that alter the meaning of the data.

## 15. Worked example: selecting a tool for a multilingual text project

A fictional project must classify 20,000 synthetic support messages into a controlled intent taxonomy. Some messages contain multiple intents. The team requires:
- Multi-label classification.
- Text spans for selected entities.
- Reviewer correction and adjudication.
- Role-based access.
- Guideline version tracking.
- Export with stable source IDs.
- Secure handling of authorised data.

### Step 1: Define must-haves

Multi-label support, span annotation, review history, role controls and correct export are mandatory. A tool without these features is excluded.

### Step 2: Prepare test cases

Create synthetic messages with:
- One clear intent.
- Multiple intents.
- Ambiguous intent.
- Entity spans with punctuation.
- Unicode and non-English text.
- Empty or malformed fields.
- A record that should be escalated.

### Step 3: Pilot

Ask representative annotators to label the same sample independently. Observe task completion, errors and interface friction. Have reviewers inspect the audit trail.

### Step 4: Inspect export

Verify source IDs, labels, span offsets, language metadata, guideline version and review status. Check offset conventions and Unicode behaviour.

### Step 5: Assess governance

Review access controls, retention, vendor terms, data processing and incident processes with authorised specialists.

### Step 6: Recommend

Select only a candidate that passes mandatory gates and demonstrates acceptable task performance. Record trade-offs, unresolved issues and a migration plan.

The key lesson: platform selection is a controlled decision supported by tests, not a popularity contest.

## 16. Practical labs

Use synthetic or properly licensed data only. These exercises are intended for later completion in GeekHub Skills Lab.

### Lab 1 — Map the tool landscape

**Objective:** Distinguish platforms from adjacent systems.

**Tasks:**
1. Select a fictional annotation project.
2. List its source storage, annotation platform, quality dashboard, project management system and export destination.
3. Describe each system's responsibility.
4. Identify handoffs and potential data-loss points.

**Deliverable:** A system context diagram and responsibility table.

**Acceptance criteria:** System boundaries and data flows are clear; no capability is assumed without verification.

### Lab 2 — Convert a brief into requirements

**Objective:** Write testable tool requirements.

**Tasks:**
1. Write a short project brief.
2. Identify functional and non-functional requirements.
3. Classify each as must, should, could or out of scope.
4. Define a verification method and acceptance criterion.
5. Identify requirements that require specialist approval.

**Deliverable:** Requirements traceability matrix with at least 15 entries.

**Acceptance criteria:** Requirements are specific, testable and linked to evidence.

### Lab 3 — Build a tool evaluation scorecard

**Objective:** Compare candidate platforms consistently.

**Tasks:**
1. Define mandatory gates.
2. Choose weighted criteria and normalise weights.
3. Define the 1–5 rating scale.
4. Score two fictional candidates using supplied evidence.
5. Record confidence and unresolved assumptions.
6. Explain why a high score cannot override a failed mandatory gate.

**Deliverable:** Completed scorecard and recommendation.

**Acceptance criteria:** Scoring is reproducible, assumptions are visible and mandatory gates are applied first.

### Lab 4 — Design a pilot

**Objective:** Create a representative tool pilot.

**Tasks:**
1. Define pilot questions and scope.
2. Create a synthetic sample with ordinary and boundary cases.
3. Define participant roles.
4. Write at least ten acceptance tests.
5. Define quality, usability, export and security evidence.
6. Establish pass/fail criteria before testing.

**Deliverable:** Pilot plan and test protocol.

**Acceptance criteria:** Tests cover the real task and do not use unapproved sensitive data.

### Lab 5 — Test import/export interoperability

**Objective:** Detect data loss during round-trip conversion.

**Tasks:**
1. Create synthetic records with stable IDs and labels.
2. Define a source schema and expected export.
3. Simulate import, annotation and export.
4. Compare IDs, labels, offsets, timestamps or coordinates as appropriate.
5. Record missing or transformed fields.
6. Propose a validation step.

**Deliverable:** Round-trip test report.

**Acceptance criteria:** The report identifies exact mismatches and confirms that export semantics are documented.

### Lab 6 — Review security and vendor controls

**Objective:** Prepare a vendor due-diligence checklist.

**Tasks:**
1. Define the sensitivity of the fictional dataset.
2. List authentication, access, encryption, logging and deletion questions.
3. Identify vendor/subprocessor and data-location questions.
4. Map required approvals.
5. Create a risk register for unanswered questions.
6. Define conditions that would block production use.

**Deliverable:** Vendor assessment checklist and risk register.

**Acceptance criteria:** The assessment distinguishes evidence from vendor claims and does not pretend to grant legal or security approval.

### Lab 7 — Plan implementation and training

**Objective:** Create a controlled rollout plan.

**Tasks:**
1. Define configuration owners.
2. Prepare role assignments.
3. Plan guideline and taxonomy loading.
4. Create a training sequence.
5. Define pilot exit criteria.
6. Plan change control and rollback.

**Deliverable:** Implementation and training plan.

**Acceptance criteria:** Owners, dependencies, controls and readiness checks are explicit.

### Lab 8 — Produce a platform selection recommendation

**Objective:** Communicate the decision to project leadership.

**Tasks:**
1. Summarise project requirements.
2. Present mandatory gate results.
3. Compare candidate scorecards.
4. Explain evidence confidence and trade-offs.
5. State risks and mitigations.
6. Recommend selection, further testing or rejection.

**Deliverable:** A concise decision memo.

**Acceptance criteria:** Recommendation is evidence-based and makes uncertainty visible.

## 17. Knowledge check

### Questions

**1. What should happen before comparing annotation platforms?**

A. Select the cheapest tool.  
B. Define task requirements, constraints and mandatory controls.  
C. Ask annotators to choose based on appearance.  
D. Purchase a trial for every vendor.

**2. Which statement best distinguishes a platform from a workflow?**

A. A platform is the sequence of decisions; a workflow is the software.  
B. A platform is a software environment; a workflow is the sequence of tasks and decisions.  
C. They are identical.  
D. A workflow always requires automation.

**3. Why are mandatory gates applied before weighted scoring?**

A. To make the scorecard shorter.  
B. To prevent a high average score from concealing failure of a non-negotiable requirement.  
C. To favour the most expensive vendor.  
D. To avoid testing.

**4. What is a round-trip test?**

A. Repeating a task twice without saving.  
B. Importing data, processing it, exporting it and comparing the output with expected structure and meaning.  
C. Asking two vendors for a quote.  
D. Testing only the login screen.

**5. Which is the strongest evidence of export compatibility?**

A. A vendor says the platform supports JSON.  
B. A screenshot of the export menu.  
C. A reproducible test showing required IDs, labels, metadata and offsets survive export and pass validation.  
D. A file downloads successfully.

**6. What is a key risk of model-assisted pre-annotation?**

A. It always reduces throughput.  
B. Annotators may over-trust systematic model errors and treat suggestions as ground truth.  
C. It removes the need for guidelines.  
D. It guarantees consistency.

**7. What should a platform pilot use when production data has not been approved for the candidate platform?**

A. Real customer records copied to a personal account.  
B. Synthetic or properly licensed and authorised test data.  
C. A public file with unknown provenance.  
D. Annotator personal data.

**8. Which statement about a weighted scorecard is correct?**

A. It replaces security review.  
B. It is objective regardless of evidence quality.  
C. It supports structured comparison but depends on defined criteria, evidence and mandatory gates.  
D. It guarantees the selected tool will scale.

**9. Which feature best supports traceable adjudication?**

A. Overwriting the original label.  
B. Preserving original decisions, reviewer comments and final outcomes with version and user history.  
C. Deleting disagreements.  
D. Hiding review status.

**10. Why should accessibility be evaluated during tool selection?**

A. It is only a visual preference.  
B. It affects whether intended users can perform tasks effectively and equitably.  
C. It matters only after deployment.  
D. It can be inferred from the vendor logo.

**11. What is vendor lock-in?**

A. A vendor's normal login process.  
B. Dependence that makes it difficult or costly to move data, workflows or operations to another provider.  
C. A project password.  
D. A data validation rule.

**12. Which is an example of a non-functional requirement?**

A. Support polygon annotation.  
B. Allow multi-label classification.  
C. Enforce role-based access and meet defined availability expectations.  
D. Add an entity span.

**13. Why should annotators not invent workarounds when a tool behaves unexpectedly?**

A. Workarounds are always slower.  
B. Unapproved workarounds may alter data meaning, bypass controls or damage traceability.  
C. Only administrators can use computers.  
D. Tool defects should never be reported.

**14. Which statement about vendor security claims is responsible?**

A. A marketing statement proves compliance.  
B. A security badge removes the need for review.  
C. Claims should be supported by evidence and assessed against project risk and contractual requirements.  
D. Vendors do not need to disclose subprocessors.

**15. What is the best reason to document a platform decision?**

A. To create paperwork regardless of value.  
B. To preserve requirements, evidence, trade-offs, approvals and assumptions for future review.  
C. To avoid monitoring after deployment.  
D. To guarantee that the platform never changes.

### Answer key and explanations

1. **B** — Requirements establish what the platform must support and what controls are non-negotiable.
2. **B** — The platform is the environment; the workflow defines the work sequence and decisions.
3. **B** — Critical requirements must not be traded away through averaging.
4. **B** — Round-trip testing verifies that structure and meaning survive the complete import/export path.
5. **C** — Actual reproducible output testing is stronger than a feature claim or download confirmation.
6. **B** — Automation bias can cause people to accept incorrect suggestions without adequate independent review.
7. **B** — Use data whose use is authorised and proportionate to the pilot.
8. **C** — Scores organise evidence; they do not replace mandatory controls or due diligence.
9. **B** — Traceability requires preserving the history and reasons for decisions.
10. **B** — Accessibility affects effective participation and task performance.
11. **B** — Lock-in arises when portability is difficult, costly or technically constrained.
12. **C** — Access control and availability describe operating qualities; polygon support and label operations are functional capabilities.
13. **B** — Unapproved workarounds can compromise integrity, security and auditability.
14. **C** — Claims must be assessed using relevant evidence and the project's actual risk context.
15. **B** — Documentation makes the decision explainable, reviewable and revisitable.

## 18. Professional tool-selection checklist

### Requirements
- [ ] Project purpose and task types are defined.
- [ ] Functional and non-functional requirements are documented.
- [ ] Must-have requirements and acceptance criteria are explicit.
- [ ] Intended users and accessibility needs are understood.

### Task fit
- [ ] Required modalities and label types are supported.
- [ ] Boundary and complex cases can be represented.
- [ ] Guidelines and taxonomies can be versioned.
- [ ] Review and adjudication match the workflow.

### Usability and collaboration
- [ ] Representative users have tested the interface.
- [ ] Keyboard and accessibility needs are assessed.
- [ ] Roles and permissions are tested.
- [ ] Work allocation and escalation are clear.

### Quality and interoperability
- [ ] Validation capabilities are understood.
- [ ] Import/export has been tested with representative data.
- [ ] IDs, offsets, timestamps and coordinates are preserved.
- [ ] Audit history and provenance are available.
- [ ] Independent validation is planned.

### Privacy and security
- [ ] Data sensitivity and processing purpose are known.
- [ ] Vendor and subprocessor arrangements are reviewed.
- [ ] Access, retention, deletion and incident controls are evidenced.
- [ ] Required legal, privacy and security approvals are obtained.

### Commercial and operational
- [ ] Total cost of ownership is assessed.
- [ ] Support and maintenance responsibilities are clear.
- [ ] Portability and exit arrangements are documented.
- [ ] Pilot success criteria are met.
- [ ] Production readiness is approved.

## 19. Common tool-selection mistakes

1. Choosing a platform before defining the task.
2. Treating a long feature list as proof of fit.
3. Ignoring export semantics and testing only the download.
4. Assuming platform validation guarantees annotation correctness.
5. Overlooking accessibility and annotator experience.
6. Using production data in an unapproved trial.
7. Treating vendor security statements as independent evidence.
8. Ignoring hidden costs and exit fees.
9. Allowing a weighted score to override mandatory controls.
10. Enabling AI pre-annotation without measuring its error patterns.
11. Failing to version project configuration.
12. Selecting a tool without a migration and exit plan.

## 20. Further reading and reference points

Consult current official documentation and assess applicability to the project.

- **W3C Web Content Accessibility Guidelines (WCAG):** A reference for evaluating web content accessibility.
- **NIST Cybersecurity Framework:** A risk-based resource for cybersecurity governance and controls.
- **NIST Privacy Framework:** A resource for identifying and managing privacy risk.
- **ISO/IEC 27001:** Information security management system requirements.
- **ISO/IEC 27701:** Privacy information management guidance and requirements in applicable editions.
- **JSON Schema:** A specification for describing and validating JSON structures.
- **W3C Web Annotation Data Model:** A model for representing annotations on web resources.
- **COCO dataset format documentation:** A widely used format reference in computer vision workflows.
- **ELAN documentation:** A specialist tool reference for multimedia transcription and annotation.
- **Label Studio documentation:** An example of a configurable data labelling platform; evaluate current features and terms independently.

Documentation and product features change. Always consult the current official documentation, contract and security materials. Mentioning a standard or tool does not imply certification, endorsement or suitability for every project.

## 21. Completion criteria

You have completed this lesson when you can:

1. Explain the annotation platform landscape.
2. Distinguish tools, platforms, workflows and managed services.
3. Convert a project brief into testable requirements.
4. Evaluate task fit, usability, accessibility and collaboration.
5. Assess quality controls and model-assisted workflows.
6. Verify import/export and round-trip behaviour.
7. Identify privacy, security, vendor and portability risks.
8. Build and interpret a tool-selection scorecard.
9. Design a pilot with measurable acceptance criteria.
10. Produce a documented, evidence-based selection recommendation.

## 22. Lesson summary

Annotation tools shape the way work is performed, reviewed and delivered. The right choice depends on the task, the people using it, the quality controls required, the data being processed and the conditions under which the project operates.

A professional tool decision is therefore a governance and operations decision as much as a software decision.

**Choose with requirements. Verify with tests. Operate with controls. Export with evidence.**
