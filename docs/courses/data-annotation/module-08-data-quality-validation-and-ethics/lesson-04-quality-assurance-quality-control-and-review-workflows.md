# Module 08 · Lesson 04: Quality Assurance, Quality Control and Review Workflows

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 08 — Data Quality, Validation and Ethics  
**Lesson:** 04 — Quality Assurance, Quality Control and Review Workflows  
**Estimated study time:** 3–4 hours  
**Prerequisites:** Module 08, Lessons 01–03.

## 1. Introduction

A dataset can contain thousands of annotations and still be unreliable. Some records may have missing fields, inconsistent labels, incorrect boundaries, duplicated objects or unsupported interpretations. If the team only checks the work at the end, these problems may be expensive to repair and difficult to trace.

Professional annotation operations therefore need a planned quality system. That system defines standards before work begins, checks work while it is being produced, inspects completed outputs, routes defects to the right people and verifies that corrections actually work.

Two complementary disciplines make this possible:

- **Quality assurance (QA)** focuses on the process. It aims to prevent defects by designing sound instructions, training, tools, controls and workflows.
- **Quality control (QC)** focuses on the output. It detects defects through validation, sampling, review, testing and inspection.

Neither is sufficient alone. A well-designed process can still produce mistakes; inspection can detect mistakes but cannot sustainably compensate for a broken process.

**Guiding principle:** Build quality into the workflow, inspect the evidence, correct the cause and verify the result.

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Distinguish quality assurance, quality control, inspection, validation and adjudication.
2. Design quality gates across an annotation lifecycle.
3. Define roles and responsibilities for annotators, reviewers, quality leads and project managers.
4. Select preventive, detective and corrective controls.
5. Design first-pass review, second-pass review and risk-based escalation.
6. Calculate basic review metrics and interpret them responsibly.
7. Build defect logs, feedback loops and corrective-action records.
8. Apply sampling and review strategies without confusing them with full inspection.
9. Establish release criteria and document quality sign-off.
10. Produce a practical QA/QC plan for a synthetic annotation project.

## 3. Quality assurance and quality control

### 3.1 Quality assurance: prevent defects

QA asks whether the process is capable of producing the required result consistently.

Examples include:
- Clear, version-controlled annotation guidelines.
- A complete label taxonomy and data schema.
- Annotator onboarding and task-specific training.
- Calibration exercises before production.
- Pilot batches before large-scale work.
- Tool configuration and permission checks.
- Automated validation rules.
- Defined escalation and adjudication routes.
- Change management for labels and instructions.
- Monitoring of recurring causes of error.

QA is proactive. It reduces the probability that defects enter the dataset.

### 3.2 Quality control: detect defects

QC asks whether the actual work meets the specified requirements.

Examples include:
- Reviewing a sample of completed annotations.
- Checking required fields and permitted values.
- Comparing annotations with approved reference items.
- Inspecting bounding boxes, polygons and timestamps.
- Reviewing model-evaluation rationales against a rubric.
- Checking duplicate or inconsistent records.
- Running schema and integrity tests.
- Recording and classifying defects.
- Rechecking corrected work.

QC is detective. It identifies nonconforming output so that the team can contain and correct it.

### 3.3 Related terms

| Term | Meaning | Example |
|---|---|---|
| Quality assurance | Planned process controls to prevent defects | Train annotators using approved examples |
| Quality control | Checks that detect output defects | Inspect a sample of submitted records |
| Inspection | Examination of work against requirements | Check whether a polygon follows the object boundary |
| Validation | Evidence that specified rules or constraints are satisfied | Confirm timestamps are ordered and within audio duration |
| Verification | Confirmation that a defined requirement has been met | Check that every record has a valid ID |
| Calibration | Aligning annotators' interpretation of shared instructions | Independently label sample cases, then discuss differences |
| Adjudication | Resolving a disputed annotation under an authorised process | A reviewer decides between two competing labels |
| Corrective action | Action to remove the cause of a detected defect | Clarify an ambiguous rule and retrain the affected team |

Projects may use some terms differently. The project glossary should define them so that everyone understands the workflow.

## 4. Build quality into the annotation lifecycle

Quality should not be a final checkpoint added after production. It should be designed into every stage.

### 4.1 Stage 1 — Project and task design

Before annotation begins:
- Confirm the purpose, intended use and acceptance requirements.
- Define the unit of annotation and output schema.
- Establish the taxonomy, guideline and evidence rules.
- Identify high-risk labels and failure consequences.
- Define privacy, access and retention controls.
- Determine what must be reviewed and how often.
- Assign quality ownership and escalation authority.

**Quality gate:** The task specification, schema, instructions and acceptance criteria are approved and mutually consistent.

### 4.2 Stage 2 — Data intake and preparation

Before assigning records:
- Confirm that files are accessible and readable.
- Check identifiers, file formats and expected counts.
- Detect duplicates, corrupt files and missing metadata.
- Confirm that records are within scope.
- Apply required privacy and access restrictions.
- Record source, batch and preparation version.

**Quality gate:** The annotation batch is complete enough, traceable and safe to release to authorised annotators.

### 4.3 Stage 3 — Annotator readiness

Before production:
- Confirm that annotators understand the current guideline.
- Provide task-specific training and examples.
- Run calibration exercises.
- Verify access permissions and tool configuration.
- Assess performance on suitable qualification items.
- Explain uncertainty, abstention and escalation rules.

**Quality gate:** Annotators are authorised and prepared for the task. Qualification criteria should be proportionate to task risk and should be communicated in advance.

### 4.4 Stage 4 — Pilot annotation

A pilot tests the complete workflow on a limited batch.

Review:
- Whether instructions are understood.
- Whether categories are sufficiently distinct.
- Whether the tool supports the required task.
- Whether records can be completed within realistic time.
- Whether validation rules work as intended.
- Whether reviewer capacity is sufficient.
- Whether difficult cases have a clear escalation route.

**Quality gate:** Pilot findings are resolved or explicitly accepted before scaling production.

### 4.5 Stage 5 — Production annotation

During production:
- Track batch and annotator progress.
- Run automated checks where possible.
- Monitor missing, invalid and unusual values.
- Conduct risk-based sample reviews.
- Compare reliability across appropriate samples.
- Monitor defect patterns over time.
- Pause or contain affected work when a serious issue appears.

**Quality gate:** Work remains within agreed control limits and unresolved critical issues are escalated.

### 4.6 Stage 6 — Review and correction

After annotation:
- Inspect according to the review plan.
- Classify and record defects.
- Return actionable feedback.
- Correct or adjudicate affected records.
- Verify corrections.
- Determine whether other records may share the defect.

**Quality gate:** Required reviews are complete, critical defects are resolved and residual risks are documented.

### 4.7 Stage 7 — Release and monitoring

Before delivery:
- Run final structural and semantic validation.
- Confirm required coverage and metadata.
- Check that review and adjudication records are complete.
- Confirm that the approved version is being delivered.
- Obtain authorised sign-off.
- Preserve an audit trail and release manifest.

After release:
- Monitor downstream issues and feedback.
- Record incidents and data corrections.
- Apply versioning and controlled re-release where needed.

**Quality gate:** The dataset meets documented release criteria and has an accountable approval record.

## 5. Roles and responsibilities

A small project may assign several roles to one person, but responsibilities must remain explicit.

| Role | Primary responsibility | Typical quality duties |
|---|---|---|
| Annotator | Produce annotations | Follow current instructions, self-check and flag uncertainty |
| Peer reviewer | Review another annotator's work | Inspect assigned records and document defects |
| Quality analyst | Monitor quality evidence | Analyse metrics, samples, defect trends and reports |
| Adjudicator | Resolve defined disputes | Apply policy consistently and document decisions |
| QA lead | Design and maintain process controls | Own calibration, procedures, prevention and improvement |
| Project manager | Deliver scope, time and resources | Ensure review capacity, escalation and release readiness |
| Data steward or security owner | Govern data handling | Control access, retention, privacy and approved use |

### 5.1 Separation of duties

Where feasible, the person who creates an annotation should not be the only person who approves it. Independent review reduces the risk of unnoticed self-confirmation.

For low-risk work, peer review or automated validation may be proportionate. For high-consequence labels, sensitive datasets or strict contractual requirements, stronger independent review and documented approval may be necessary.

The reviewer must have:
- The correct guideline and schema version.
- Access to the evidence needed for the decision.
- A clear review rubric.
- Authority to accept, reject or escalate.
- A route to request clarification.

## 6. Preventive, detective and corrective controls

A mature system uses three control types.

### 6.1 Preventive controls

These reduce the chance that a defect occurs:
- Clear instructions and boundary examples.
- Training and calibration.
- Required-field and allowed-value constraints.
- Tool permissions and interface safeguards.
- Data preparation and scope checks.
- Standardised templates.
- Controlled guideline updates.

### 6.2 Detective controls

These identify defects after or while they occur:
- Automated schema validation.
- Range and relationship checks.
- Duplicate detection.
- Peer review and expert review.
- Gold or benchmark items.
- Random and risk-based sampling.
- Agreement measurement.
- Trend monitoring and anomaly detection.

### 6.3 Corrective controls

These respond to detected defects:
- Correct affected records.
- Reopen or reprocess an affected batch.
- Escalate ambiguous cases.
- Update instructions or schemas.
- Retrain or recalibrate the team.
- Repair validation rules or tools.
- Reassess previously delivered data where necessary.

A correction to one record does not necessarily correct the underlying cause. If a rule is ambiguous, correcting a single label leaves the same risk in every similar record.

## 7. Review workflow design

A review workflow defines what happens from submission to acceptance.

### 7.1 A standard review sequence

1. **Submit:** Annotator submits a completed record or batch.
2. **Automated validation:** System checks structure, required fields, permitted values and deterministic constraints.
3. **Review selection:** Workflow assigns records for peer, expert or risk-based review.
4. **Independent inspection:** Reviewer evaluates the annotation against the evidence and current guideline.
5. **Decision:** Reviewer accepts, rejects, corrects where authorised, or escalates.
6. **Feedback:** Annotator receives a specific explanation linked to the rule or evidence.
7. **Correction:** Annotator or authorised reviewer makes the required change.
8. **Verification:** Corrected work is checked again.
9. **Closure:** Defect status and review outcome are recorded.
10. **Trend analysis:** Quality lead checks whether the issue is isolated or systemic.

### 7.2 Review outcomes

Use a controlled set of review outcomes. For example:

| Outcome | Meaning | Next action |
|---|---|---|
| Accepted | Meets requirements | Close review |
| Accepted with note | Meets requirements but a non-blocking observation is recorded | Close and monitor |
| Correction required | Specific defect can be corrected | Return with actionable feedback |
| Escalated | Rule or evidence is ambiguous or disputed | Send to authorised adjudicator |
| Rejected batch | Systemic or critical defect makes the batch unsuitable | Contain and follow rework procedure |
| Not reviewable | Evidence or access is insufficient | Resolve access/data issue before decision |

Do not use vague outcomes such as “bad work” or “needs improvement” without recording the actual issue.

### 7.3 Reviewer instructions

Reviewers should answer:
- What requirement applies?
- What evidence is available?
- What exactly is wrong or uncertain?
- Is the defect critical, major or minor under the project's severity scheme?
- Does the issue affect one record or potentially many?
- Is the decision within the reviewer's authority?
- What action and verification are required?

Reviewers should not invent new rules while reviewing. If the guideline does not resolve a case, escalate it and document the gap.

## 8. Review depth and review models

Different tasks require different review intensity.

### 8.1 First-pass review

The first review checks the work soon after submission. It catches common errors while context is fresh and before the batch moves downstream.

Possible checks:
- Required fields and valid labels.
- Obvious evidence mismatches.
- Missing or duplicated annotations.
- Boundary and formatting issues.
- Task-specific rubric compliance.

### 8.2 Second-pass or expert review

A second reviewer may inspect:
- High-risk categories.
- Disputed or escalated cases.
- A sample of first-pass decisions.
- New or revised annotation tasks.
- Records with unusual patterns.
- Work from a newly onboarded team.

Second-pass review should have a defined purpose. Repeating the same inspection without a distinct control objective adds cost without necessarily improving assurance.

### 8.3 Full review versus sampling

**Full review** means every record receives the defined review. It may be justified for small batches or high-consequence work.

**Sampling** means only a selected subset is inspected. It can reduce cost and provide useful estimates, but it cannot guarantee that every unreviewed record is correct.

Sampling approaches include:
- Random sampling.
- Stratified sampling by label, source or annotator.
- Risk-based sampling.
- Systematic sampling at a fixed interval, when ordering does not create bias.
- Targeted sampling of known difficult or failure-prone cases.

A targeted sample is useful for diagnosis but should not be treated as a representative estimate of the entire batch unless the sampling design supports that inference.

### 8.4 Risk-based review

Review intensity should reflect both the likelihood and consequence of a defect.

A simple risk model is:

\[
Risk = Likelihood \times Impact
\]

A project may use ordinal scores, such as 1–5 for likelihood and 1–5 for impact. The resulting product is a prioritisation aid, not a scientifically precise probability.

Examples:
- A minor punctuation inconsistency in an internal exploratory dataset may be low risk.
- A missed safety-critical event may be high risk.
- A privacy leak may require immediate containment regardless of its frequency.
- A systematic class-mapping error may affect an entire batch.

High-risk items may need full review, expert approval or additional controls. Low-risk items may be managed through sampling and automated checks.

## 9. Automated quality checks

Automation is effective for rules that can be expressed clearly and tested deterministically.

### 9.1 Structural checks

Examples:
- Required fields are present.
- Field types are correct.
- IDs are unique.
- Enumerated labels are valid.
- Timestamps use the required format.
- JSON or CSV can be parsed.
- Required metadata is populated.

### 9.2 Semantic and relationship checks

Examples:
- Start time is earlier than end time.
- Timestamp is within media duration.
- Bounding-box coordinates fall within image dimensions.
- Referenced speaker IDs exist.
- Track IDs remain consistent under the task's rules.
- An entity relation references valid entities.
- A label is permitted for the selected task type.

These checks can detect contradictions but may not determine whether an annotation is semantically correct.

### 9.3 Example validation logic

The following pseudocode illustrates basic timestamp validation:

~~~python
def validate_segment(segment, media_duration):
    errors = []

    if segment["start"] < 0:
        errors.append("Start time cannot be negative.")

    if segment["end"] <= segment["start"]:
        errors.append("End time must be after start time.")

    if segment["end"] > media_duration:
        errors.append("Segment exceeds media duration.")

    return errors
~~~

A successful validation means the record satisfies these programmed rules. It does not prove that the word or event was correctly identified.

### 9.4 Human review remains necessary

Automated checks cannot reliably resolve every question of meaning, intent, ambiguity, visual interpretation or policy application.

Use automation for repeatable constraints and humans for contextual judgement. Where models assist review, document their role and retain appropriate human oversight. Never treat an automated score as unquestionable ground truth.

## 10. Defect classification and severity

A shared defect taxonomy helps teams compare quality evidence over time.

### 10.1 Example defect categories

| Category | Example |
|---|---|
| Completeness | Required annotation missing |
| Label accuracy | Wrong intent or class assigned |
| Boundary accuracy | Entity span or object boundary is incorrect |
| Temporal accuracy | Incorrect segment start or end |
| Structural validity | Invalid field type or malformed record |
| Consistency | Same evidence treated differently without a rule-based reason |
| Evidence compliance | Label relies on information not permitted by the guideline |
| Taxonomy issue | Correct concept has no suitable available label |
| Traceability | Source, annotator or guideline version is missing |
| Privacy or security | Sensitive information exposed or access control bypassed |

### 10.2 Severity levels

A project may define levels such as:

- **Critical:** Creates serious safety, privacy, legal, security or high-consequence risk; may require immediate containment.
- **Major:** Materially changes the meaning or usefulness of the annotation or causes a systematic defect.
- **Minor:** A limited issue that does not materially alter the intended interpretation or downstream use.
- **Observation:** A non-defect improvement opportunity or pattern to monitor.

Severity must be defined for the task. A missing punctuation mark may be minor in one dataset and consequential in a verbatim legal transcription task.

### 10.3 Defect records

A defect log should include:
- Defect ID.
- Project and batch.
- Record ID or safe reference.
- Defect category and severity.
- Description of expected versus actual result.
- Evidence and guideline reference.
- Detection method and reviewer.
- Containment and correction.
- Root-cause category.
- Verification outcome.
- Closure date and authorised owner.

Avoid storing unnecessary personal or sensitive content in defect logs. Use controlled references to the source record where possible.

## 11. Review metrics and operational indicators

Metrics help teams understand process performance. No single metric describes all dimensions of quality.

### 11.1 Review coverage

\[
Review\ Coverage=\frac{\text{Records reviewed}}{\text{Eligible records}}\times100
\]

If 120 of 600 eligible records are reviewed:

\[
Review\ Coverage=\frac{120}{600}\times100=20\%
\]

Coverage describes how much work was inspected, not how accurate the whole dataset is.

### 11.2 Defect rate

A simple record-level defect rate is:

\[
Defect\ Rate=\frac{\text{Reviewed records with one or more defects}}{\text{Records reviewed}}\times100
\]

If 18 of 120 reviewed records contain at least one defect, the record-level defect rate is 15%.

State whether the unit is a record, field, annotation or defect occurrence. These denominators produce different results.

### 11.3 First-pass acceptance rate

\[
First\text{-}Pass\ Acceptance=\frac{\text{Records accepted without rework}}{\text{Records initially submitted for review}}\times100
\]

If 102 of 120 records pass first review:

\[
\frac{102}{120}\times100=85\%
\]

Do not confuse first-pass acceptance with final acceptance after corrections.

### 11.4 Rework rate

A project may define rework rate as the proportion of submitted records returned for correction:

\[
Rework\ Rate=\frac{\text{Records returned for correction}}{\text{Records reviewed}}\times100
\]

Define whether repeated returns count once per record or once per review cycle.

### 11.5 Escalation rate

\[
Escalation\ Rate=\frac{\text{Records escalated}}{\text{Records reviewed}}\times100
\]

A high escalation rate may indicate unclear guidance, complex data or appropriate caution on a high-risk task. It is not automatically evidence of poor annotator performance.

### 11.6 Defect recurrence

Track whether the same defect reappears after corrective action. Recurrence can reveal that the intervention addressed symptoms rather than the root cause.

### 11.7 Balanced quality dashboard

A useful dashboard may combine:
- Review coverage.
- First-pass acceptance.
- Record-level defect rate.
- Defects by severity and category.
- Rework and escalation rates.
- Agreement or benchmark results.
- Missing and invalid field rates.
- Review turnaround time.
- Defect recurrence.
- Open corrective actions.

Avoid incentives that encourage reviewers to approve work quickly or annotators to avoid reporting uncertainty. Metrics should support learning and risk control, not encourage concealment.

## 12. Feedback, correction and verification

Feedback is a quality control and learning mechanism. It should be specific, evidence-based and connected to the rule.

### 12.1 Actionable feedback structure

A useful review comment includes:

1. **Location:** Record, field, span, object or timestamp.
2. **Observation:** What the submitted annotation contains.
3. **Requirement:** The relevant guideline rule.
4. **Evidence:** What in the source supports the review finding.
5. **Action:** What must be corrected or clarified.
6. **Escalation:** Whether the issue needs a policy decision.

Weak feedback: “Wrong label. Fix it.”

Better feedback: “Record 024 is labelled account access. The message explicitly requests a refund for a completed payment, which meets the billing definition in Guideline 2.1. Please change the label to billing. If you believe the account-access rule also applies, escalate with the relevant evidence.”

### 12.2 Verify the correction

After correction:
- Re-run automated validation.
- Reinspect the changed field or record.
- Confirm that related fields remain consistent.
- Record who verified the correction.
- Close only when the required evidence is present.

For a systemic issue, sample or reprocess other records that may have been affected.

## 13. Root-cause analysis and corrective action

Repeated defects require investigation beyond individual correction.

### 13.1 Ask why the defect occurred

Possible root-cause groups:
- **Instruction:** unclear, contradictory or incomplete guideline.
- **Training:** insufficient onboarding or calibration.
- **Data:** missing context, corrupt media or poor source quality.
- **Tool:** interface, configuration or validation failure.
- **Workflow:** excessive workload, poor routing or inadequate review.
- **Taxonomy:** overlapping, missing or unsuitable labels.
- **Governance:** unclear ownership, version control or approval.
- **Human factors:** fatigue, interruption or unrealistic production pressure.

Do not assume the annotator is the root cause merely because the defect appears in their submission.

### 13.2 Corrective and preventive action

A structured corrective-action record can contain:

| Field | Example |
|---|---|
| Problem | Repeated confusion between billing and account-access labels |
| Immediate containment | Hold affected batch from release |
| Root cause | Guideline does not define refund requests after failed login |
| Corrective action | Clarify precedence rule and add examples |
| Preventive action | Add calibration item and automated review flag where feasible |
| Owner | QA lead |
| Due date | Agreed project date |
| Effectiveness check | Fresh independent sample and category-level review |
| Closure evidence | Updated guideline, training record and reliability report |

A corrective action is not complete merely because a document was edited. The team must test whether the change reduced the problem.

## 14. Release gates and quality sign-off

Release criteria should be agreed before production. They should reflect the intended use and risk.

A release checklist may require:
- All in-scope records accounted for.
- Required schema and integrity checks passed.
- Critical defects resolved.
- Major defects resolved or formally dispositioned.
- Required review coverage achieved.
- Reliability results reviewed where required.
- Adjudication decisions recorded.
- Privacy and security checks passed.
- Correct guideline and dataset versions identified.
- Data dictionary and release manifest included.
- An authorised person has approved release.

A project may allow documented exceptions. An exception should state the unresolved issue, its impact, mitigation, approving authority and any restriction on downstream use.

Never silently waive a failed quality gate.

## 15. Quality assurance across annotation modalities

The QA/QC framework is shared, but review criteria must match the data type.

### 15.1 Text and NLP

Check:
- Label definitions and category selection.
- Entity span boundaries and types.
- Tokenisation and normalisation rules.
- Coreference and relation consistency.
- Evidence compliance and unsupported inference.
- Required offsets and character encoding.

### 15.2 Audio and speech

Check:
- Verbatim or normalised transcription policy.
- Speaker identity consistency.
- Word and segment boundaries.
- Timestamp order and duration.
- Disfluencies and non-speech event labels.
- Audio-grounded evidence rather than unsupported transcript assumptions.

### 15.3 Images and computer vision

Check:
- Class taxonomy and object completeness.
- Bounding-box or polygon quality.
- Occlusion and truncation rules.
- Duplicate and missed objects.
- Instance identity and attribute consistency.
- Coordinate validity and image dimensions.

### 15.4 Video and tracking

Check:
- Frame sampling and temporal coverage.
- Track identity continuity.
- Object entry, exit and occlusion handling.
- Event boundaries and temporal labels.
- Motion and interaction consistency.
- Cross-frame identity switches.

### 15.5 LLM and AI evaluation

Check:
- Rubric alignment and evidence grounding.
- Correct interpretation of instructions.
- Factuality and completeness.
- Safety and policy decisions.
- Preference-ranking rationale.
- Tool-use success and trace fidelity.
- Whether evaluator judgements are supported by the supplied context.

The review form should not be identical for every modality. Use a common quality framework with task-specific inspection criteria.

## 16. Practical labs

Use synthetic examples and fictional project data. The purpose is to design a defensible quality workflow, not to grade real workers.

### Lab 1 — Classify the control

For each action, identify whether it is primarily QA, QC or corrective action. Some actions may support more than one category; explain the primary purpose.

1. Writing a clear annotation guideline before production.
2. Inspecting 50 submitted records.
3. Returning a record for correction.
4. Running a schema check on every submission.
5. Conducting calibration before a new task.
6. Updating a confusing label definition after reviewing recurring defects.
7. Verifying that corrected timestamps fall within the audio duration.
8. Recording and analysing defect recurrence.

### Lab 2 — Design quality gates

Design a seven-stage workflow for a fictional image-annotation project.

For each stage, specify:
- Required input.
- Main activity.
- Responsible role.
- Evidence retained.
- Exit or acceptance condition.

Include project design, data intake, annotator readiness, pilot, production, review and release.

### Lab 3 — Calculate review metrics

A fictional batch contains 600 records. Reviewers inspect 120 records. Of those:
- 102 are accepted on first pass.
- 18 contain one or more defects.
- 12 are returned for correction.
- 6 are escalated.

Calculate:
1. Review coverage.
2. Record-level defect rate.
3. First-pass acceptance rate.
4. Rework rate, using records returned for correction as the numerator.
5. Escalation rate.

Explain why the number of defects may differ from the number of defective records if some records contain multiple defects.

**Expected results:** Review coverage = 20%; defect rate = 15%; first-pass acceptance = 85%; rework rate = 10%; escalation rate = 5%.

### Lab 4 — Build a defect log

Create five fictional defect entries covering:
- A missing required field.
- An incorrect category.
- A timestamp outside media duration.
- A privacy-related issue.
- An ambiguous guideline rule.

For each, assign severity, evidence, owner, containment or correction, verification and closure status.

### Lab 5 — Root-cause analysis

A team repeatedly labels refund requests as account-access issues. The problem appears across several annotators and batches.

Tasks:
1. List at least four possible root causes.
2. Identify evidence that would help distinguish them.
3. Propose immediate containment.
4. Propose corrective and preventive actions.
5. Define an effectiveness check using a fresh sample.

### Lab 6 — Write a release decision

A fictional dataset has passed structural validation, but a small number of major label defects remain unresolved. The review coverage target has been met, and the release deadline is approaching.

Write a release decision that:
- States whether the dataset can be released.
- Identifies the unresolved risk.
- Names the authorised decision-maker.
- Describes containment or mitigation.
- States whether an exception is permitted.
- Defines the evidence needed before final release.

Do not assume that meeting a review-coverage target automatically makes a dataset acceptable.

## 17. Knowledge check

1. What is the central difference between QA and QC?
2. Why should quality controls be designed before production?
3. What is a quality gate?
4. Why is independent review valuable?
5. What is the difference between full review and sampling?
6. Why should a targeted sample not automatically be used to estimate production-wide defect rates?
7. Name three preventive controls and three detective controls.
8. What does review coverage measure?
9. How does first-pass acceptance differ from final acceptance?
10. Why should a defect taxonomy include severity?
11. What information makes reviewer feedback actionable?
12. Why must corrected work be verified?
13. What is root-cause analysis intended to discover?
14. Why is quality sign-off more than a checklist exercise?
15. How should a team respond when a serious defect may affect an entire batch?

### Answer key with explanations

1. **QA prevents defects by improving the process; QC detects defects in the output.** Both are necessary for a reliable operation.
2. **Pre-production design reduces avoidable variation and makes requirements testable.** Late inspection alone is costly and cannot repair every process weakness.
3. **A quality gate is a defined checkpoint with evidence-based exit criteria.** Work should not move forward until the required conditions are met or an authorised exception is documented.
4. **It reduces the risk that an annotator's own assumptions go unnoticed.** Independent review offers another examination of the evidence and rules.
5. **Full review inspects every eligible item under the defined review; sampling inspects a selected subset.** Sampling reduces cost but cannot guarantee every unreviewed item is correct.
6. **A targeted sample deliberately concentrates on selected risk areas and may not reflect production prevalence.** Its purpose may be diagnosis rather than unbiased estimation.
7. **Preventive:** training, clear guidelines, controlled schemas. **Detective:** review sampling, automated validation, benchmark checks. Other valid examples are acceptable.
8. **It measures the proportion of eligible records that were inspected.** It does not directly measure the accuracy of the whole dataset.
9. **First-pass acceptance counts records accepted without rework; final acceptance may include records corrected and later approved.** The distinction reveals rework burden.
10. **Severity helps prioritise defects according to their consequences.** A critical privacy issue should not be treated like a minor formatting inconsistency.
11. **Location, observation, applicable requirement, evidence, requested action and escalation route.** Specific feedback enables a reproducible correction.
12. **A correction can be incomplete or introduce another error.** Verification confirms that the required change is actually effective.
13. **It identifies the underlying process or system cause, not merely the visible symptom.** This enables preventive improvement.
14. **Sign-off confirms that authorised people reviewed the evidence, risks and exceptions.** It is an accountable release decision.
15. **Contain affected work, assess scope, notify the responsible quality owner, investigate and correct or reprocess affected records, then verify before release.** Serious defects should not be silently waived.

## 18. Common mistakes to avoid

- Treating QA and QC as interchangeable.
- Waiting until the end of a project to introduce quality checks.
- Reviewing work without a defined rubric or current guideline.
- Assuming that a reviewed sample proves every unreviewed record is correct.
- Using a targeted high-risk sample as an unbiased production estimate.
- Measuring review speed while ignoring review accuracy.
- Giving feedback without evidence or a rule reference.
- Correcting individual records while ignoring a systemic root cause.
- Allowing reviewers to invent policy during inspection.
- Treating automated validation as proof of semantic correctness.
- Closing defects before corrections are verified.
- Releasing a dataset with unresolved critical defects and no authorised exception.
- Using metrics to punish uncertainty reporting or discourage escalation.

## 19. Professional checklist

Before production:
- [ ] Task requirements, schema and guidelines are approved.
- [ ] Quality roles and escalation authority are assigned.
- [ ] Preventive, detective and corrective controls are documented.
- [ ] Pilot and calibration requirements are defined.
- [ ] Sampling and review depth are justified by task risk.
- [ ] Acceptance and release criteria are agreed.

During production:
- [ ] Batch and version traceability are maintained.
- [ ] Automated checks run as specified.
- [ ] Reviewers use the approved rubric and evidence.
- [ ] Defects are categorised and prioritised.
- [ ] Serious issues are contained and escalated.
- [ ] Feedback and corrections are traceable.

Before release:
- [ ] Required review coverage is achieved.
- [ ] Critical defects are resolved.
- [ ] Major defects are resolved or formally dispositioned.
- [ ] Corrections have been verified.
- [ ] Final integrity and privacy checks pass.
- [ ] Quality evidence and exceptions are documented.
- [ ] An authorised person approves the release.

After release:
- [ ] Feedback and incidents are monitored.
- [ ] Recurring defects trigger root-cause analysis.
- [ ] Corrective actions have effectiveness checks.
- [ ] Dataset and guideline versions remain traceable.

## 20. Completion criteria

You have completed this lesson when you can:

1. Explain QA, QC, validation, inspection and corrective action.
2. Map quality gates across the annotation lifecycle.
3. Assign review responsibilities and define escalation routes.
4. Select review depth and sampling methods based on risk.
5. Calculate and interpret review coverage, defect rate, first-pass acceptance, rework and escalation rates.
6. Create a defect log and a traceable correction workflow.
7. Conduct a basic root-cause analysis and propose an effectiveness check.
8. Define evidence-based release criteria and sign-off.

## 21. Further reading

- ISO 9000:2015. *Quality management systems — Fundamentals and vocabulary.*
- ISO 9001:2015. *Quality management systems — Requirements.*
- ISO 19011:2018. *Guidelines for auditing management systems.*
- NIST/SEMATECH. *e-Handbook of Statistical Methods* — process monitoring and statistical quality concepts.
- ASQ. *Quality Resources* — quality assurance, quality control, corrective action and process improvement.
- Krippendorff, K. (2018). *Content Analysis: An Introduction to Its Methodology* (4th ed.). SAGE — reliability and systematic content analysis.

**Next lesson:** Module 08 · Lesson 05 — Error Taxonomies, Disagreement and Adjudication.
