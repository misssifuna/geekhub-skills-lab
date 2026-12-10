# Module 10, Lesson 05 — Quality Evidence, Validation and Project Reporting

## Lesson purpose

Professional annotation is not complete merely because tasks have been submitted or a dataset has been exported. A credible delivery must show what was checked, how it was checked, what the results mean, which limitations remain and whether the agreed acceptance criteria have been met.

This lesson develops the evidence layer of the Synthetic Service Feedback Annotation project. We will examine validation rules, review design, sampling, annotation consistency, error analysis, adjudication records, acceptance decisions, reproducibility and professional reporting.

The worked example continues the same teaching scenario: 60 fictional service-feedback records. No real customer data is used. Numerical results are illustrative and must not be presented as empirical findings from a real service or production dataset.

The focus is not to make every metric look impressive. It is to make every claim proportionate to the evidence.

For now, read the material. The practical labs are for later practice in GeekHub Skills Lab.

## Learning objectives

By the end of this lesson, you should be able to:

1. Explain the difference between operational completion, validation and quality assurance.
2. Translate acceptance criteria into measurable checks and evidence.
3. Design an appropriate review and sampling plan.
4. Distinguish automated validation from human quality review.
5. Calculate and interpret basic completeness, validity, error and agreement measures.
6. Analyse disagreement and recurring error patterns.
7. Document adjudication decisions and their impact.
8. Assess whether a dataset is ready for acceptance or requires remediation.
9. Report methods, results, limitations and residual risks transparently.
10. Prepare a reproducible quality evidence package.

## 1. What counts as quality evidence?

Quality evidence is the documented information that supports a conclusion about whether work meets defined requirements.

It may include:
- Dataset manifests and record counts.
- Schema and format validation results.
- Required-field and allowed-value checks.
- Human review records.
- Sampling design and sample selection records.
- Inter-annotator agreement results where appropriate.
- Error categories and severity assessments.
- Adjudication decisions.
- Correction and rework history.
- Version and provenance records.
- Acceptance test results.
- Known limitations and unresolved issues.

A statement such as “the dataset is high quality” is not evidence. It is a conclusion that requires a defined standard and supporting observations.

### 1.1 Evidence must connect claim to method

A defensible quality claim should answer:

1. **Claim:** What exactly are we saying?
2. **Requirement:** Which agreed criterion does the claim relate to?
3. **Method:** What check or review was performed?
4. **Scope:** Which records, fields or versions were examined?
5. **Result:** What was observed?
6. **Interpretation:** What does the result support, and what does it not support?
7. **Traceability:** Where can another person inspect the evidence?

Example:

- Claim: All 60 records contain a unique task identifier.
- Requirement: Every task must have a non-empty, unique task ID.
- Method: Automated uniqueness and null checks against the delivery manifest.
- Scope: Dataset release v1.0, 60 records.
- Result: 60 non-empty IDs; 60 unique IDs; zero duplicates.
- Interpretation: The identifier requirement passed for the checked release.
- Traceability: Validation script output and manifest checksum stored with release v1.0.

This is narrower and more useful than claiming that the entire dataset is error-free.

### 1.2 Quality is multidimensional

Quality may include:
- **Completeness:** required records and fields are present.
- **Validity:** values conform to defined rules.
- **Consistency:** equivalent cases are treated consistently.
- **Accuracy:** labels reflect the source and task definition.
- **Reliability:** decisions are sufficiently reproducible under the defined conditions.
- **Timeliness:** work is delivered within agreed time constraints.
- **Uniqueness:** duplicate records or identifiers are controlled.
- **Traceability:** decisions can be linked to sources, instructions and actors.
- **Fitness for purpose:** the dataset supports the intended downstream use.
- **Responsible handling:** privacy, consent, licensing and security requirements are respected.

A dataset may pass schema validation while containing incorrect labels. It may have high agreement while consistently applying a flawed guideline. No single metric establishes every dimension.

## 2. Operational completion, validation and quality assurance

These concepts overlap but are not interchangeable.

### 2.1 Operational completion

Operational completion asks whether the planned work has moved through the workflow and whether all tasks are accounted for.

Examples:
- Are all 60 task IDs present?
- Does each task have a final workflow state?
- Are open blockers assigned to owners?
- Are required output files included?
- Has the handoff record been completed?

Operational completion does not prove that labels are correct.

### 2.2 Validation

Validation checks whether data and outputs satisfy explicit structural, logical, technical or business rules.

Examples:
- Required fields are present.
- Labels belong to the approved taxonomy.
- Dates follow the expected format.
- Each annotation references an existing source ID.
- A start time does not exceed an end time.
- A categorical value belongs to the permitted set.

Validation is often automatable, but some requirements need human interpretation.

### 2.3 Quality assurance and quality control

Quality assurance (QA) concerns the process designed to prevent defects and make quality repeatable. Quality control (QC) examines outputs to detect defects.

A practical distinction:
- QA: train annotators, maintain guidelines, calibrate decisions, control versions and design the workflow.
- QC: inspect completed work, run checks, identify errors and determine whether corrections are needed.

A strong project uses both. Inspection at the end cannot fully compensate for unclear requirements or poor process design.

### 2.4 Verification and validation

In common quality-management language:
- Verification asks whether the output conforms to specified requirements.
- Validation asks whether the output is suitable for its intended use.

For example, a file may conform to a JSON schema (verification) but still fail to represent the distinctions needed by a downstream model (fitness-for-purpose validation).

Define these terms in the project report if the client or organisation uses them differently.

## 3. Translate acceptance criteria into testable checks

Acceptance criteria should be agreed before results are known. Otherwise, teams may unconsciously adjust the standard to fit the observed outcome.

### 3.1 Acceptance criteria should be specific

Weak criterion:
- “Annotations should be good.”

Stronger criteria:
- Every in-scope source record must have exactly one task ID.
- All required output fields must be present.
- Label values must belong to the approved taxonomy version.
- Every annotation must reference a valid source record.
- All records selected for review must have a recorded review outcome.
- Critical privacy or security incidents must be resolved through the authorised process before release.
- Human review must follow the approved sampling plan.
- Any unresolved high-severity issue must be disclosed and handled according to the acceptance agreement.

Some criteria are binary; others require a threshold or judgement. Specify how each is assessed.

### 3.2 Acceptance matrix

| Requirement | Evidence | Test method | Owner | Pass condition |
|---|---|---|---|---|
| Record coverage | Dataset manifest | Count and ID reconciliation | Data steward | All in-scope IDs accounted for |
| Required fields | Validation output | Null / empty checks | QA lead | No prohibited missing fields |
| Allowed labels | Taxonomy and output | Membership check | QA lead | No unapproved values |
| Source linkage | Source manifest | Referential integrity check | Data steward | Every annotation links to a valid source |
| Review coverage | Review log | Sample reconciliation | Reviewer | Approved plan completed |
| Decision consistency | Double-annotated sample | Agreement analysis | QA lead | Meets agreed interpretation / investigation rule |
| Critical issues | Issue register | Open-issue review | Project lead | No release-blocking issue remains unresolved |
| Delivery package | Handoff checklist | Manual package inspection | Project lead | Required assets and records included |

A pass condition should be precise enough that two competent reviewers would reach the same conclusion.

### 3.3 Define severity

Not all defects have equal impact. A useful severity model:

- **Critical:** creates a serious privacy, security, safety, legal or material integrity concern; may require immediate pause or release block.
- **Major:** materially affects task meaning, label correctness, record linkage or downstream use.
- **Minor:** limited defect that does not materially change the intended interpretation but still requires correction or tracking.
- **Observation:** improvement opportunity or non-defect finding.

Severity definitions must be adapted to the project. Do not downgrade a serious issue merely to preserve a milestone.

### 3.4 Define defect disposition

For each finding, decide whether it should be:
- Corrected before release.
- Corrected in a later controlled release.
- Accepted as a documented limitation by an authorised owner.
- Excluded from scope with a recorded reason.
- Escalated for further investigation.
- Treated as a release blocker.

The annotator or reviewer who discovers a defect does not necessarily have authority to waive an acceptance requirement.

## 4. Build a layered validation strategy

No single check can detect every defect. Use multiple layers, each designed to catch a different class of problem.

### 4.1 Layer 1 — File and package checks

Check:
- Expected files are present.
- File names and folder structure follow the delivery specification.
- Files can be opened and parsed.
- Encoding is supported.
- File sizes are plausible.
- Checksums or other integrity references are recorded where appropriate.
- No temporary, backup or unintended files are included.

A package that cannot be opened by the recipient is not a successful delivery, even if the underlying annotations are correct.

### 4.2 Layer 2 — Structural validation

Check:
- Required columns or keys exist.
- Data types are correct.
- Fields use expected formats.
- Records are represented consistently.
- Nested objects or arrays follow the agreed structure.
- Required identifiers are non-empty and unique.

### 4.3 Layer 3 — Referential and relational validation

Check:
- Every annotation points to an existing source record.
- Every task ID maps to the intended source ID.
- No prohibited orphan annotation exists.
- Relationships use valid identifiers.
- One-to-one or one-to-many constraints are respected.
- Deleted or cancelled tasks are represented according to the data model.

### 4.4 Layer 4 — Semantic and rule validation

Check:
- Labels belong to the approved taxonomy.
- Mutually exclusive values are not assigned together.
- Conditional fields are populated when required.
- Values are logically compatible.
- The annotation follows the task's unit-of-analysis rule.
- Uncertainty and out-of-scope states are used only as permitted.

Semantic rules may need custom code or human review.

### 4.5 Layer 5 — Human quality review

Human review is needed for questions that cannot be reliably reduced to simple structural rules, such as:
- Does the label reflect the source evidence?
- Has the annotator followed the guideline?
- Is a span boundary correct?
- Does the annotation preserve the intended meaning?
- Has uncertainty been handled appropriately?
- Is the output biased by unsupported inference?

Human review must use a defined rubric, not vague impressions.

### 4.6 Layer 6 — Release validation

Before release, verify:
- The exact output version is identified.
- Validation was run against that version.
- Findings have dispositions.
- Required corrections are complete.
- Known limitations are documented.
- The handoff package matches the approved release.
- The acceptance decision is recorded by the authorised person.

## 5. Automated validation rules

Automated checks are repeatable and efficient for deterministic conditions. They are only as good as their rule definitions and implementation.

### 5.1 Completeness checks

Examples:
- Required field is not null.
- Text field is not empty or whitespace-only.
- Every source record in scope appears in the task register.
- Every completed task has an output record.

Completeness is not the same as correctness. A field may be present but contain an incorrect value.

### 5.2 Uniqueness checks

Examples:
- Task IDs are unique.
- Record IDs are unique where the data model requires uniqueness.
- Duplicate submissions are detected.
- Repeated source content is flagged for investigation where duplicates are not expected.

Do not automatically delete similar records. Similarity may be legitimate, and duplicate detection requires a defined policy.

### 5.3 Allowed-value checks

Suppose the fictional project has an approved set of service-feedback categories. A validator can test whether every category belongs to the published list.

Conceptual pseudocode:

~~~python
allowed_labels = {"positive", "negative", "neutral", "mixed", "uncertain"}

for record in annotations:
    if record["label"] not in allowed_labels:
        report_error(record["task_id"], "Unapproved label")
~~~

This checks taxonomy membership. It does not establish that the chosen label is semantically correct.

### 5.4 Referential integrity checks

Conceptual pseudocode:

~~~python
source_ids = {record["source_id"] for record in source_manifest}

for annotation in annotations:
    if annotation["source_id"] not in source_ids:
        report_error(annotation["task_id"], "Unknown source reference")
~~~

This detects references that do not resolve to the source manifest. A more complete implementation should also test expected cardinality and detect duplicate or missing mappings.

### 5.5 Cross-field logic checks

Examples:
- If status is “excluded”, an exclusion reason is required.
- If uncertainty is “true”, an uncertainty explanation may be required by the schema.
- If a task is marked “approved”, a review reference must exist when review is mandatory.
- If an event has an end time, it must not precede its start time.

Cross-field rules should be documented with examples and tested against valid edge cases.

### 5.6 Validation output should be actionable

A useful validation report includes:
- Rule ID and rule version.
- File or dataset version checked.
- Task or record ID.
- Field or location.
- Expected condition.
- Observed condition.
- Severity.
- Result.
- Timestamp.
- Validator version.
- Resolution status.

Avoid a report that says only “validation failed”. The team needs to know what failed and where.

## 6. Human review design

Human review assesses aspects of quality that require judgement. It must be designed to reduce arbitrary or inconsistent reviewer decisions.

### 6.1 Define the review rubric

A review rubric may cover:

| Dimension | Review question |
|---|---|
| Evidence alignment | Is the label supported by the source? |
| Guideline compliance | Was the current instruction applied? |
| Taxonomy compliance | Is the label valid and used correctly? |
| Completeness | Are all required fields present? |
| Boundary / granularity | Is the unit or span correctly defined? |
| Uncertainty handling | Is uncertainty used appropriately? |
| Traceability | Can the decision be linked to its source and version? |

Each dimension needs clear pass, fail or not-applicable rules. Provide examples of common errors.

### 6.2 Reviewer independence

Where practical, the reviewer should not simply approve their own annotation. Independent review helps detect blind spots and conflicts of interest.

Small projects may not have enough people for complete separation of duties. If roles must be combined, document the arrangement and add proportionate safeguards, such as a second-person review of high-risk decisions.

### 6.3 Blind review

Blind review means the reviewer assesses an item without being influenced by the original annotator's decision, where the platform and task design permit it.

It can help reveal whether the evidence and guideline lead independent reviewers to similar decisions. Blind review is not always practical or appropriate; the project should specify when it is used.

### 6.4 Review outcomes

Common outcomes:
- **Pass:** meets the review criteria.
- **Pass with observation:** acceptable, but a non-blocking improvement is recorded.
- **Return for correction:** a defined defect needs correction.
- **Escalate:** the reviewer cannot resolve the issue under delegated authority.
- **Exclude:** the task is outside scope under an approved rule.

Use consistent outcome definitions and retain the reviewer rationale.

## 7. Sampling strategies for quality review

Reviewing every annotation may be expensive or unnecessary for some projects. Sampling can provide useful evidence, but the method must match the risk and the claim being made.

### 7.1 Census review

A census review checks every item in the defined population.

Advantages:
- Direct coverage of all items for the checks performed.
- Useful for small datasets or high-risk requirements.
- Avoids sampling uncertainty for the reviewed criteria.

Limitations:
- Can be costly.
- Human reviewers may still make errors.
- A full check of one dimension does not establish every other dimension.
- It may delay delivery.

For 60 fictional records, a full human review may be feasible in a teaching exercise, but feasibility should be assessed rather than assumed.

### 7.2 Random sampling

A random sample gives each eligible item a known chance of selection under the sampling design.

Use it when the goal is to estimate performance across a defined population and no important subgroup should be ignored.

Record:
- Population definition.
- Sampling frame.
- Sample size.
- Randomisation method or seed where reproducibility matters.
- Exclusions.
- Date and dataset version.

Do not call a sample random if it was selected because the records were convenient.

### 7.3 Stratified sampling

Stratified sampling divides the population into relevant groups and samples within each group.

Possible strata:
- Label category.
- Annotator.
- Batch.
- Modality.
- Language.
- Difficulty band.
- Risk level.

This helps ensure that small but important groups are represented. If sample sizes differ from population proportions, account for the design when estimating an overall rate.

### 7.4 Risk-based sampling

Risk-based review prioritises records that have a higher likelihood or consequence of error.

Examples:
- Ambiguous records.
- New or changed labels.
- Tasks completed by newly onboarded annotators.
- Records affected by a guideline change.
- High-impact classes.
- Records with prior correction history.

Risk-based sampling is useful for finding defects but may not estimate the overall population error rate without an appropriate statistical design.

### 7.5 Systematic sampling

Systematic sampling selects items at a regular interval from an ordered population, often after a random start.

It is easy to implement but can be biased if the ordering contains a pattern that aligns with the interval.

### 7.6 Sampling plan template

| Element | Example entry |
|---|---|
| Population | All 60 tasks in release v1.0 |
| Purpose | Review guideline compliance and label correctness |
| Method | Stratified random sample plus targeted risk review |
| Strata | Batch and assigned annotator |
| Sample size | Defined and approved before review |
| Selection record | Saved seed / selected task IDs |
| Reviewer | Named authorised reviewer |
| Rubric | Review rubric v1.0 |
| Escalation | Major and critical findings routed under project procedure |
| Limitations | Sample results do not establish every record is correct |

A sample size should be justified by risk, desired precision, cost and the claim being made. Do not select a number simply because it looks professional.

## 8. Basic quality metrics and calculations

Metrics help summarise evidence. Always state definitions, denominators, exclusions and the dataset version.

### 8.1 Completeness rate

\[
\text{Completeness rate} =
\frac{\text{records meeting completeness rule}}
{\text{records assessed}} \times 100
\]

If 58 of 60 records contain every required field:

\[
\frac{58}{60}\times100 = 96.67\%
\]

The report should identify the two incomplete records and whether they block acceptance.

### 8.2 Validity rate

\[
\text{Validity rate} =
\frac{\text{values passing defined validation rules}}
{\text{values assessed}} \times 100
\]

The denominator must be clear. A project may report field-level validity, record-level validity or rule-level pass rate. These are different measures.

### 8.3 Error rate

\[
\text{Error rate} =
\frac{\text{items with one or more defined errors}}
{\text{items reviewed}} \times 100
\]

If 4 of 20 reviewed tasks contain at least one major error, the observed major-error task rate is 20% for that reviewed set.

Do not confuse number of errors with number of affected tasks. One task may contain several errors.

### 8.4 Correction rate

\[
\text{Correction rate} =
\frac{\text{reviewed tasks returned for correction}}
{\text{reviewed tasks}} \times 100
\]

State whether a task returned more than once is counted once or multiple times. A task-level correction rate and a correction-event rate answer different questions.

### 8.5 Agreement rate

For simple categorical decisions, raw agreement is:

\[
\text{Agreement} =
\frac{\text{matching decisions}}
{\text{paired decisions}} \times 100
\]

If two annotators agree on 17 of 20 paired tasks:

\[
\frac{17}{20}\times100=85\%
\]

Raw agreement is easy to explain but does not adjust for agreement expected by chance. It may also hide class imbalance. Use a measure suited to the task and data.

### 8.6 Precision, recall and F1

For a binary classification task, treating a designated class as positive:

\[
\text{Precision} = \frac{TP}{TP+FP}
\]

\[
\text{Recall} = \frac{TP}{TP+FN}
\]

\[
F1 = 2 \times \frac{\text{Precision}\times\text{Recall}}
{\text{Precision}+\text{Recall}}
\]

Where:
- TP = true positives.
- FP = false positives.
- FN = false negatives.

Precision asks: of the items predicted positive, how many were positive under the reference standard? Recall asks: of the reference-positive items, how many were identified?

These metrics require a defensible reference standard. They should not be used as if a reviewer’s decision were infallible.

### 8.7 Confusion matrix

A confusion matrix compares predicted or annotated categories against a reference category.

For a binary example:

|  | Reference positive | Reference negative |
|---|---:|---:|
| Annotated positive | TP | FP |
| Annotated negative | FN | TN |

For multiple classes, use a row and column for each class. Inspect which categories are confused, not just the total accuracy.

### 8.8 Metrics need context

Always report:
- The population and sample.
- The unit of analysis.
- The reference standard.
- The period and dataset version.
- The formula and denominator.
- Missing or excluded observations.
- Uncertainty or confidence interval when appropriate.
- Whether the result is descriptive or inferential.

A percentage without context is easy to misinterpret.

## 9. Inter-annotator agreement and reliability evidence

Agreement analysis examines how consistently multiple annotators apply a task definition to the same items. It is not identical to correctness.

### 9.1 When to measure agreement

Agreement may be useful when:
- A task involves subjective judgement.
- A new guideline is being introduced.
- Multiple annotators label the same sample.
- A project needs evidence of consistency.
- A class or category is frequently disputed.
- The client has specified a reliability requirement.

It may be less meaningful when tasks are not independently annotated, when labels are not comparable or when the sample is too small for the intended inference.

### 9.2 Raw agreement limitations

Raw agreement is intuitive, but:
- It does not adjust for chance agreement.
- It can be inflated by a dominant category.
- It does not show the type or severity of disagreement.
- It can hide poor performance on rare but important labels.

Report it with class distributions and other appropriate evidence.

### 9.3 Cohen's kappa

Cohen's kappa is commonly used for two annotators assigning categorical labels to the same items:

\[
\kappa = \frac{P_o-P_e}{1-P_e}
\]

Where:
- \(P_o\) is observed agreement.
- \(P_e\) is expected agreement under the measure's chance model.

Kappa requires careful interpretation. Prevalence and marginal distributions can affect it. A single universal threshold should not be treated as a context-free definition of acceptable annotation.

### 9.4 Fleiss' kappa and other measures

Fleiss' kappa is commonly used for multiple raters under suitable categorical-rating assumptions. Other tasks may call for Krippendorff's alpha, intraclass correlation or task-specific agreement measures.

Choose a statistic based on:
- Number of annotators.
- Type and scale of labels.
- Missing ratings.
- Whether categories are nominal or ordered.
- Whether the task involves spans, boundaries or continuous values.
- Whether the assumptions of the statistic are satisfied.

Do not select a metric merely because it is familiar.

### 9.5 Agreement does not prove truth

Two annotators can agree and both be wrong because:
- The guideline is incorrect.
- The source is misleading.
- The taxonomy is incomplete.
- Training material teaches a shared misconception.
- The task definition is not fit for purpose.

Agreement should be interpreted with guideline review, evidence inspection and adjudication.

### 9.6 Report disagreement patterns

Beyond a single score, examine:
- Which labels are confused.
- Which annotators or batches show recurring differences.
- Whether disagreement clusters around certain source types.
- Whether guideline examples are missing.
- Whether uncertainty is used consistently.
- Whether the disagreement is harmless or materially changes downstream use.

## 10. Error taxonomy and root-cause analysis

An error taxonomy provides consistent categories for describing defects.

### 10.1 Example error categories

| Category | Example |
|---|---|
| Omission | Required label or field is missing |
| Commission | An unsupported label is added |
| Misclassification | Evidence is assigned to the wrong category |
| Boundary error | Span or segment boundaries are incorrect |
| Granularity error | Annotation is too broad or too narrow |
| Evidence error | Decision is not supported by the source |
| Guideline error | Rule is misunderstood or applied inconsistently |
| Schema error | Output does not conform to structure |
| Linkage error | Annotation references the wrong source |
| Duplicate error | Task or output is duplicated |
| Privacy / security issue | Data is exposed or handled outside approved controls |

Define categories so that reviewers can apply them consistently. A defect may have a primary category and contributing factors.

### 10.2 Root cause versus symptom

A symptom describes what happened. A root cause explains why it happened.

Example:
- Symptom: several records use an incorrect label.
- Possible root cause: two labels have overlapping definitions.
- Contributing factor: training examples do not show mixed cases.
- Process weakness: no pilot review of the disputed category.
- Corrective action: clarify the distinction, add examples, calibrate the team and review affected tasks.

Do not blame an individual before examining instructions, tools, workload and process conditions.

### 10.3 Pareto analysis

A Pareto-style summary orders defect categories by frequency or impact. It can help identify where corrective effort may have the greatest effect.

However:
- Frequency is not the same as severity.
- A rare critical issue may deserve immediate action.
- Small samples can produce unstable rankings.
- Multiple errors in one task may complicate counts.

Use both severity and frequency in prioritisation.

### 10.4 Corrective and preventive action

A corrective action addresses an identified defect. A preventive action reduces the likelihood of recurrence.

A useful record includes:
- Finding.
- Immediate containment.
- Root-cause analysis.
- Corrective action.
- Preventive action.
- Owner.
- Due date.
- Evidence of completion.
- Effectiveness check.

An action is not complete simply because someone says it was done. Verify that it addressed the cause and did not create another problem.

## 11. Adjudication and reference decisions

Adjudication resolves designated disagreements or ambiguous cases through an authorised process.

### 11.1 When adjudication is appropriate

Use adjudication when:
- Independent annotators disagree on a material decision.
- The guideline does not resolve a case.
- A high-impact label needs an authorised determination.
- Reviewers cannot reach a defensible conclusion.
- A project requires a reference label for evaluation.

Not every minor variation requires a formal adjudication panel. The process should be proportionate.

### 11.2 Adjudication workflow

1. Identify the disputed task and preserve original annotations.
2. Confirm the applicable source, guideline and schema versions.
3. Gather the evidence and the annotators' rationales.
4. Determine whether the disagreement is covered by an existing rule.
5. Refer the case to the authorised adjudicator.
6. Record the decision and rationale.
7. Identify whether the decision affects similar tasks.
8. Decide whether guidance or schema changes are required.
9. Record the final reference decision and version.
10. Communicate the resolution to affected team members.

### 11.3 Adjudication record

| Field | Description |
|---|---|
| Case ID | Stable dispute identifier |
| Task ID | Affected work item |
| Original decisions | Preserved annotator outputs |
| Evidence | Relevant source reference and observations |
| Guideline version | Rule set used |
| Disagreement type | Category of difference |
| Adjudicator | Authorised decision-maker |
| Decision | Final outcome |
| Rationale | Explanation grounded in the rule and evidence |
| Wider impact | Other tasks potentially affected |
| Follow-up | Training, guideline, schema or rework action |
| Closure | Date and status |

### 11.4 Reference standards and gold data

A gold or reference set is a collection of items with labels established through a defined expert or adjudication process.

A reference set should have:
- A clear purpose.
- Provenance and permission.
- Version control.
- Defined decision authority.
- Documented rationale where appropriate.
- Review when the guideline changes.
- Controls against leakage into training or evaluation where relevant.

Do not call a set “gold” merely because a senior person labelled it. Describe how reference decisions were established and their limitations.

## 12. Evaluate findings and decide on remediation

Quality findings need a disposition. A list of errors without decisions is not a completed quality process.

### 12.1 Finding lifecycle

A useful lifecycle:
- Detected.
- Recorded.
- Classified.
- Severity assessed.
- Assigned to an owner.
- Investigated.
- Corrected, accepted or escalated.
- Verified.
- Closed with evidence.

### 12.2 Correction scope

When a defect is found, determine whether it affects:
- One task.
- A batch.
- One annotator's work.
- A label category.
- A particular guideline version.
- All tasks processed during a period.
- The full dataset.

A single observed error may be isolated or may indicate a systemic problem. Investigate before choosing the correction scope.

### 12.3 Re-review after correction

After correction:
- Re-run relevant automated checks.
- Re-review affected tasks where needed.
- Confirm the new output version.
- Check whether the correction introduced another defect.
- Update the finding and rework logs.
- Preserve the original evidence.

A correction should be verified against the original requirement, not merely checked for whether a file changed.

### 12.4 Residual risk

Some issues may remain after reasonable remediation. Record:
- What remains unresolved.
- Why it remains.
- Which records or requirements are affected.
- Likelihood and impact where assessed.
- Mitigations.
- Who accepted the residual risk.
- Whether the issue limits downstream use.

Never conceal a known limitation to make a delivery appear cleaner.

## 13. Acceptance decisions and release gates

Acceptance is a formal decision against agreed criteria. It should be made by the person or organisation authorised to accept the deliverable.

### 13.1 Possible release outcomes

- **Accepted:** all required acceptance conditions are met.
- **Accepted with documented exceptions:** authorised recipient accepts specified non-blocking limitations.
- **Conditionally accepted:** release is permitted subject to defined follow-up actions, where the agreement allows this.
- **Rejected / not accepted:** one or more material requirements are not met.
- **On hold:** a decision cannot be made because evidence or approval is missing.

Use the contractual or organisational terminology. Do not invent a conditional-acceptance option if the agreement does not provide one.

### 13.2 Release gate checklist

- [ ] Correct release and dataset version identified.
- [ ] In-scope task count reconciled.
- [ ] Structural validation completed.
- [ ] Referential integrity checks completed.
- [ ] Semantic checks completed where defined.
- [ ] Human review completed according to plan.
- [ ] Findings classified and dispositions recorded.
- [ ] Required corrections verified.
- [ ] Critical issues resolved or release blocked.
- [ ] Limitations and exclusions documented.
- [ ] Output package inspected.
- [ ] Provenance and version information included.
- [ ] Acceptance decision recorded by authorised owner.

### 13.3 Do not confuse threshold with proof

A threshold is a decision rule. It is not a guarantee of universal correctness.

For example, a project may agree that a particular sampled review result is sufficient for a release decision. That does not mean every unreviewed item is known to be correct. The report must state what was actually examined and what inference is justified.

## 14. Statistical interpretation and uncertainty

Statistical evidence should be communicated carefully, especially when sample sizes are small.

### 14.1 Sample estimates are uncertain

A sample proportion is an estimate of a population proportion under the sampling design. It has uncertainty.

For a simple random sample, confidence intervals can describe uncertainty under the relevant assumptions. For small samples or proportions near 0 or 1, use an appropriate interval method rather than relying automatically on a simple normal approximation.

### 14.2 Finite population matters

When sampling a substantial fraction of a small finite dataset, the sampling design and finite population correction may matter. If the project reviews every item, there is no sampling uncertainty for that defined population and review criterion, but reviewer error and measurement limitations remain.

### 14.3 Avoid unsupported generalisation

If 18 of 20 reviewed tasks pass, you can report that 18 of the 20 reviewed tasks passed. You should not automatically claim that 90% of every possible task, future batch or source population will pass.

Generalisation depends on:
- How the sample was selected.
- Whether the sample represents the population.
- Whether the population is stable.
- The review rubric's reliability.
- Whether tasks are independent.
- Whether the same process and guideline apply.

### 14.4 Small datasets

For a 60-record teaching dataset, counts are often more informative than a percentage alone.

Report “4 of 20 reviewed tasks had a major finding (20%)” rather than only “20% had errors”. The count helps readers understand the scale.

## 15. Quality reporting: structure and content

A quality report is a controlled account of what was delivered and what the evidence supports.

### 15.1 Recommended report structure

1. Executive summary.
2. Project purpose and scope.
3. Dataset and release identification.
4. Requirements and acceptance criteria.
5. Methods and quality controls.
6. Validation checks and results.
7. Human review design and results.
8. Agreement and adjudication findings, where applicable.
9. Error analysis and corrective actions.
10. Acceptance decision and release status.
11. Limitations, exclusions and residual risks.
12. Reproducibility and traceability references.
13. Appendices and supporting evidence.

### 15.2 Executive summary

The summary should answer:
- What was assessed?
- Which version was assessed?
- What methods were used?
- What were the most important results?
- Were acceptance criteria met?
- What remains unresolved?
- What decision is requested or recorded?

Avoid marketing language and unsupported superlatives.

### 15.3 Methods section

Describe:
- Population and sample.
- Selection method.
- Reviewer roles and independence.
- Validation rules and versions.
- Review rubric.
- Agreement statistic, if used.
- Adjudication procedure.
- Tools and versions.
- Date or reporting period.
- Deviations from the planned method.

A reader should be able to understand how the evidence was generated.

### 15.4 Results section

Present:
- Counts and denominators.
- Pass/fail results by criterion.
- Findings by severity.
- Error categories.
- Review outcomes.
- Rework completed.
- Open issues.
- Comparison with agreed thresholds, if any.

Separate observations from interpretation. A table of results should not hide exclusions or missing data.

### 15.5 Limitations section

Potential limitations include:
- Small dataset.
- Non-random or risk-based review.
- Incomplete source metadata.
- Ambiguous guideline definitions.
- Reviewer subjectivity.
- Limited language or modality coverage.
- Lack of independent reference labels.
- Tool constraints.
- Unreviewed records.
- Results that apply only to one release or project context.

Limitations are not admissions of incompetence. They define the boundaries of the evidence.

## 16. Worked example: quality assessment of the 60-record project

This section uses fictional illustrative values to demonstrate reporting. They are not actual results from the repository, a client project or a production service.

### 16.1 Release scope

- Project: Synthetic Service Feedback Annotation.
- Dataset: 60 fictional records.
- Release under assessment: v1.0.
- Task unit: one record per task.
- Output: structured annotations plus manifest, guideline and schema references.
- Acceptance criteria: those agreed in the project plan.

### 16.2 Structural checks

Illustrative results:

| Check | Result | Interpretation |
|---|---:|---|
| In-scope records in manifest | 60 / 60 | Coverage reconciles |
| Non-empty task IDs | 60 / 60 | Completeness check passes |
| Unique task IDs | 60 / 60 | No duplicate IDs detected |
| Source references resolve | 60 / 60 | Referential check passes |
| Required fields populated | 58 / 60 | Two records need investigation |
| Labels in approved taxonomy | 60 / 60 | No unapproved values detected |

These checks support specific structural claims. They do not establish that all 60 labels are semantically correct.

### 16.3 Human review sample

Suppose the agreed review plan selects 20 tasks for a human review. The sample is stratified across batches and annotators, with selected task IDs retained.

Illustrative outcome:
- 16 pass without findings.
- 2 pass with minor observations.
- 2 are returned for correction.
- One of the returned tasks has a major label error.
- One has an incomplete rationale field.

The report must state that these are results for the 20 reviewed tasks, not a census of all 60.

### 16.4 Agreement example

Suppose two annotators independently label 20 shared tasks and match on 17.

Raw agreement is:

\[
17/20 \times 100 = 85\%
\]

The project should inspect the three disagreements, the class distribution and whether a chance-adjusted statistic is appropriate. It should not declare the whole dataset 85% accurate.

### 16.5 Findings and remediation

Illustrative findings:
- VAL-001: two records have incomplete required fields. Owner: data steward. Action: correct and rerun completeness validation.
- QA-002: one reviewed task has a major misclassification. Owner: annotation lead. Action: investigate the relevant rule and inspect similar tasks.
- QA-003: one rationale field is incomplete. Owner: assigned annotator. Action: return for correction.
- CAL-001: three paired decisions differ on mixed-experience feedback. Owner: annotation lead. Action: review the relevant guideline example and adjudicate the cases.

Each finding receives a status, evidence reference and verification record.

### 16.6 Release decision

The illustrative evidence does not automatically justify acceptance. The project lead must check the actual agreement:
- Are the two incomplete records corrected?
- Has the major label error been investigated for wider impact?
- Are the returned tasks corrected and re-reviewed?
- Are disputed cases adjudicated?
- Have all validation checks been rerun on the final release?
- Are any unresolved issues release blockers under the agreed criteria?

Only the authorised recipient can make the formal acceptance decision. The report must record that decision and any exceptions.

## 17. Quality evidence package and reproducibility

The evidence package should allow another competent practitioner to inspect what was checked and understand the basis of the conclusions.

### 17.1 Recommended package structure

~~~text
quality-evidence/
├── README.md
├── release-manifest.csv
├── acceptance-matrix.csv
├── validation/
│   ├── validation-rules.md
│   ├── validation-results.csv
│   └── validator-version.txt
├── review/
│   ├── sampling-plan.md
│   ├── selected-task-ids.csv
│   ├── review-rubric.md
│   └── review-results.csv
├── agreement/
│   ├── agreement-method.md
│   └── agreement-results.csv
├── adjudication/
│   └── adjudication-log.csv
├── findings/
│   ├── error-register.csv
│   └── corrective-actions.csv
├── reporting/
│   └── quality-report.md
└── handoff/
    ├── acceptance-record.md
    └── handoff-checklist.md
~~~

Do not include sensitive source content in a public or portfolio-facing evidence package. Use approved references, synthetic examples or redacted evidence where appropriate.

### 17.2 Reproducibility record

Record:
- Dataset version and checksum where appropriate.
- Guideline and schema versions.
- Validation rule version.
- Script or tool version.
- Sampling method and seed when relevant.
- Selected task IDs.
- Review rubric version.
- Date and responsible roles.
- Known deviations.
- Output release identifier.

Reproducibility does not always mean another person will obtain identical human judgements. It means the method, inputs and decision context are sufficiently documented to repeat checks and understand differences.

### 17.3 Evidence integrity

Protect evidence from accidental or unauthorised changes:
- Restrict write access.
- Preserve release snapshots.
- Record versions and timestamps.
- Use checksums for file integrity when appropriate.
- Separate draft reports from approved reports.
- Keep a change history.
- Follow retention and deletion requirements.

A checksum can help detect file changes; it does not prove the file's content is correct or lawful.

## 18. Communicating quality results responsibly

The way results are described can be as important as the calculations.

### 18.1 Use precise language

Prefer:
- “All 60 task IDs were unique in release v1.0.”
- “The 20-task review sample contained two tasks returned for correction.”
- “Three disagreements were referred for adjudication.”
- “The selected sample does not establish that every unreviewed task is correct.”

Avoid:
- “The dataset is 100% accurate.”
- “There are no errors” when only a sample was reviewed.
- “The model-ready dataset is perfect.”
- “The client approved everything” without an acceptance record.

### 18.2 Separate fact, interpretation and recommendation

- **Fact:** 2 of 20 reviewed tasks were returned.
- **Interpretation:** the review found correction needs in 10% of the reviewed sample.
- **Recommendation:** inspect similar tasks and assess whether a systemic issue exists.

This separation makes it easier for a client or reviewer to challenge the interpretation without disputing the underlying count.

### 18.3 Disclose AI assistance and automation

If scripts, AI systems or automated tools assisted with validation or report preparation:
- State what was automated.
- Identify the tool or method where required.
- Describe human oversight.
- Confirm what was independently checked.
- Do not imply an automated check performed semantic review if it did not.

Follow client, platform, assessment and organisational disclosure requirements.

### 18.4 Protect confidentiality

Quality reports should contain only the information needed by the intended recipient. Avoid including personal data, credentials, restricted platform content or unnecessary copies of source records.

A portfolio version may require a separate redacted or synthetic report. Do not publish a client report merely because you authored it.

## 19. Common quality reporting mistakes

| Mistake | Why it is a problem | Better practice |
|---|---|---|
| Reporting percentages without denominators | Readers cannot assess scale | Show counts and denominators |
| Treating schema validity as label accuracy | Structural checks do not assess meaning | Combine automated and human review |
| Calling a convenience sample random | Misrepresents the evidence | Document the actual selection method |
| Reporting agreement as accuracy | Annotators can agree and be wrong | Explain the reference standard and limitations |
| Hiding unresolved findings | Creates false assurance | Record open issues and disposition |
| Changing thresholds after seeing results | Weakens the acceptance decision | Agree criteria before evaluation |
| Overstating sample results | Unsupported generalisation | State population, sample and uncertainty |
| Omitting versions | Results cannot be reproduced | Identify exact release and rule versions |
| Treating every defect equally | Critical risks may be overlooked | Use severity and impact |
| Publishing confidential evidence | Breaches trust and may cause harm | Use authorised, redacted or synthetic artefacts |

## 20. Practical labs — for later GeekHub Skills Lab practice

These labs use synthetic data and the 60-record project. They are included for later completion after reading the course notes.

### Lab 1 — Convert requirements into an acceptance matrix

Take the project requirements and define a measurable acceptance criterion, evidence source, test method, owner and pass condition for each.

**Deliverable:** acceptance matrix with at least ten criteria.

### Lab 2 — Build automated validation rules

Create validation rules for required fields, unique task IDs, allowed labels, valid source references and cross-field logic. Run them against a synthetic dataset containing deliberate defects.

**Deliverable:** validation rules, test data and machine-readable results.

### Lab 3 — Design a sampling plan

Design a review plan for the 60 records. Explain the population, sampling frame, purpose, sample method, strata, selection process and limitations.

**Deliverable:** documented sampling plan and selected task IDs.

### Lab 4 — Calculate and interpret quality metrics

Using a synthetic review dataset, calculate completeness, validity, task-level error rate, correction rate and raw agreement. State each denominator and explain what the metric does not prove.

**Deliverable:** metric worksheet and interpretation notes.

### Lab 5 — Perform human review and classify errors

Review a set of synthetic annotations using a defined rubric. Record pass, observation, return or escalation outcomes and classify each defect.

**Deliverable:** review log and error register.

### Lab 6 — Conduct adjudication

Create at least three fictional disagreement cases. Preserve original decisions, examine evidence and guideline versions, record an authorised resolution and assess wider impact.

**Deliverable:** adjudication log and follow-up actions.

### Lab 7 — Prepare a quality report

Write a report containing scope, methods, results, limitations, open findings, corrective actions and a release recommendation. Clearly distinguish sample findings from population claims.

**Deliverable:** professional quality report.

### Lab 8 — Assemble the evidence package

Package the manifest, validation results, sampling plan, review records, adjudication log, findings, report and acceptance record. Verify that all artefacts refer to the same release.

**Deliverable:** reproducible quality evidence package and handoff checklist.

## 21. Knowledge check

Answer each question before reading the explanation.

### Question 1

A dataset passes every JSON schema check. What can you conclude?

A. Every annotation is semantically correct.  
B. The dataset is unbiased.  
C. The checked data conforms to the tested structural rules.  
D. The client must accept it.

**Answer: C.** Schema validation checks structure and specified constraints. It does not establish semantic correctness, fairness, fitness for purpose or contractual acceptance.

### Question 2

What makes a quality claim defensible?

A. Confident wording.  
B. A clear requirement, method, scope, result, interpretation and traceable evidence.  
C. A high percentage.  
D. Approval from the person who performed the work.

**Answer: B.** A defensible claim connects a defined requirement to a documented method and result, while stating the limits of the conclusion.

### Question 3

What is the main difference between QA and QC?

A. QA designs and improves the process; QC examines outputs for defects.  
B. QA is performed only by clients.  
C. QC replaces training.  
D. They are always identical.

**Answer: A.** QA aims to prevent defects through process design and controls. QC checks work products to identify defects.

### Question 4

A project reviews 20 tasks selected because they were easiest to access. Can the team describe this as a random sample?

A. Yes, if the sample is large enough.  
B. Yes, if the results look representative.  
C. No; it is a convenience selection unless a random method was used.  
D. Yes, if the reviewer is independent.

**Answer: C.** Random sampling requires a defined random selection process. Convenience selection may be useful for some purposes but must be described honestly.

### Question 5

If 17 of 20 paired annotations match, what does raw agreement equal?

A. 17%  
B. 80%  
C. 85%  
D. 95%

**Answer: C.** \(17/20 \times 100 = 85\%\). This is raw agreement for those paired decisions, not proof of accuracy across the full dataset.

### Question 6

Why might raw agreement be misleading?

A. It cannot be calculated.  
B. It does not adjust for chance agreement and may be affected by class imbalance.  
C. It always understates consistency.  
D. It measures only file size.

**Answer: B.** Raw agreement is useful but limited. A suitable chance-adjusted or task-specific measure may be needed, alongside category-level analysis.

### Question 7

What does a confusion matrix help reveal?

A. Only the number of files.  
B. Which categories are being confused relative to a reference standard.  
C. Whether the dataset is licensed.  
D. Whether every annotator worked the same hours.

**Answer: B.** A confusion matrix shows the pattern of agreement and error between predicted or annotated categories and reference categories.

### Question 8

Two annotators agree on every task. Does this prove the labels are correct?

A. Yes, agreement proves truth.  
B. No; both annotators may share the same misunderstanding or follow a flawed guideline.  
C. Yes, if they are experienced.  
D. Yes, if the dataset is small.

**Answer: B.** Agreement is evidence of consistency, not necessarily correctness. The guideline, source evidence and task definition still need scrutiny.

### Question 9

What should happen when a major error is detected in one reviewed task?

A. Correct only that task without investigation.  
B. Delete the review record.  
C. Assess severity and possible wider impact, record the finding and determine the required correction scope.  
D. Ignore it if the overall percentage is low.

**Answer: C.** An isolated defect may indicate a systemic issue. The team should investigate affected tasks and preserve the evidence and disposition.

### Question 10

Which statement about adjudication is correct?

A. It silently replaces the original annotations.  
B. It resolves designated disagreements through an authorised, documented decision process.  
C. It is always performed by the fastest annotator.  
D. It removes the need for guidelines.

**Answer: B.** Adjudication preserves original decisions, records the final rationale and identifies any wider guideline or rework implications.

### Question 11

A report states that 90% of a dataset is correct after reviewing 20 randomly selected tasks. What is the main concern?

A. Percentages should never be used.  
B. The report may overstate what a sample result supports and should state the sample, method and uncertainty.  
C. Random samples are always invalid.  
D. Human review is unnecessary.

**Answer: B.** A sample result does not establish the exact correctness of every unreviewed item. Report the observed sample result and explain the inference limits.

### Question 12

Who should formally accept a deliverable?

A. Any annotator.  
B. The person who exported the file.  
C. The authorised client or organisational acceptance owner under the agreed process.  
D. The person who created the report, automatically.

**Answer: C.** Acceptance authority should be defined in the project agreement or governance process and recorded.

### Question 13

Why should a quality report identify dataset and guideline versions?

A. To increase document length.  
B. To make the evidence interpretable and support reproducibility.  
C. To avoid describing methods.  
D. To guarantee no future changes.

**Answer: B.** Results are meaningful only in relation to the exact data and instructions assessed.

### Question 14

Which is the best way to report a known limitation?

A. Omit it to avoid concern.  
B. Describe the limitation, affected scope, likely impact and any mitigation or residual risk.  
C. Call it a success.  
D. Replace the result with an estimate.

**Answer: B.** Transparent limitations help recipients make informed decisions about use and further work.

### Question 15

A validation script reports that all labels belong to the approved taxonomy. What does that establish?

A. All labels are correct for their source records.  
B. No annotator made a mistake.  
C. All tested label values are members of the approved set.  
D. The dataset is ready for every downstream use.

**Answer: C.** Membership validation checks whether values are permitted. Human or task-specific checks are still needed to determine whether each label is appropriate.

## 22. Lesson completion criteria

A learner has completed this lesson when they can:

- Distinguish operational completion, validation, QA and QC.
- Translate acceptance criteria into testable checks.
- Design layered automated and human validation.
- Explain the strengths and limitations of sampling approaches.
- Calculate and interpret basic quality metrics with correct denominators.
- Select and explain an appropriate agreement measure.
- Classify errors and investigate potential root causes.
- Document adjudication and corrective actions.
- Assess findings against release criteria.
- Prepare a quality report with methods, results and limitations.
- Assemble a traceable evidence package for an identified release.

## 23. Key terms

| Term | Meaning |
|---|---|
| Quality evidence | Documented information supporting a claim about requirements or quality |
| Acceptance criterion | Agreed condition that a deliverable must satisfy |
| Validation | Checking data or outputs against defined rules or intended-use requirements |
| Verification | Checking conformity to specified requirements |
| Quality assurance | Process controls designed to prevent defects and support consistent quality |
| Quality control | Inspection and testing used to identify defects |
| Census review | Review of every item in a defined population |
| Random sample | Sample selected through a defined random process |
| Stratified sample | Sample selected within defined population groups |
| Risk-based sample | Sample prioritised according to risk |
| Completeness | Presence of required records and fields |
| Validity | Conformity to defined value or logic rules |
| Raw agreement | Proportion of paired decisions that match |
| Cohen's kappa | Chance-adjusted agreement measure for two raters under suitable categorical conditions |
| Confusion matrix | Table comparing predicted or annotated categories with reference categories |
| Adjudication | Authorised resolution of a disagreement or ambiguous case |
| Reference standard | Defined set of decisions used as a comparison basis |
| Residual risk | Risk remaining after mitigation |
| Acceptance | Formal decision against agreed delivery criteria |
| Reproducibility | Ability to understand and repeat the documented method using identified inputs and versions |

## 24. Further reading and reference points

Consult current official documentation and choose methods appropriate to the task:

- [NIST/SEMATECH Engineering Statistics Handbook](https://www.itl.nist.gov/div898/handbook/) — statistical methods, sampling, measurement and process analysis.
- [NIST Privacy Framework](https://www.nist.gov/privacy-framework) — privacy risk management and responsible data practices.
- [NIST Cybersecurity Framework](https://www.nist.gov/cyberframework) — governance, protection, detection, response and recovery.
- [ISO 9001 quality management overview](https://www.iso.org/iso-9001-quality-management.html) — process control, evidence and continual improvement.
- [W3C PROV Overview](https://www.w3.org/TR/prov-overview/) — provenance concepts for recording entities, activities and agents.
- [scikit-learn model evaluation documentation](https://scikit-learn.org/stable/modules/model_evaluation.html) — confusion matrices, precision, recall and related evaluation measures; adapt carefully when assessing human annotation.
- [Cohen's 1960 paper, A coefficient of agreement for nominal scales](https://doi.org/10.1177/001316446002000104) — foundational description of Cohen's kappa.
- The current annotation platform's official documentation — review queues, audit trails, export validation and task history.
- The project's approved requirements, acceptance criteria, review rubric and data-handling policy — these govern the actual engagement.

## 25. Looking ahead

Lesson 05 has established how to demonstrate quality rather than merely assert it. We have connected requirements to validation, sampling, human review, metrics, error analysis, adjudication, acceptance and reporting.

Next is **Module 10, Lesson 06 — Building a Professional Data Annotation Portfolio**. We will turn project evidence into a portfolio that demonstrates capability honestly, protects confidential information and allows a prospective client or employer to understand the work.

The central principle: a professional report does not hide uncertainty. It shows exactly what was checked, what was found, what was corrected and what the evidence can reasonably support.
