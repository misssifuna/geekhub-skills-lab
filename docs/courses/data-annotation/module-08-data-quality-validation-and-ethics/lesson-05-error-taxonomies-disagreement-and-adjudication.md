# Module 08 · Lesson 05: Error Taxonomies, Disagreement and Adjudication

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 08 — Data Quality, Validation and Ethics  
**Lesson:** 05 — Error Taxonomies, Disagreement and Adjudication  
**Estimated study time:** 3–4 hours  
**Prerequisites:** Module 08, Lessons 01–04.

## 1. Introduction

Annotation work involves judgement. Even when instructions are detailed, annotators may interpret evidence differently, encounter cases the taxonomy does not cover, overlook important details or make execution mistakes. A professional operation does not hide these differences or resolve them through guesswork. It records them, investigates their causes and applies a consistent resolution process.

Three practices work together:

- **Error taxonomy:** a structured classification of the kinds of defects that can occur.
- **Disagreement analysis:** examination of where and why independent annotations differ.
- **Adjudication:** an authorised, evidence-based process for resolving a disputed annotation or policy question.

These practices help teams distinguish an individual execution error from a guideline gap, a difficult source item, a taxonomy limitation or a legitimate difference in interpretation.

**Guiding principle:** Resolve the annotation using the approved evidence and rules, preserve the decision trail, and use recurring disagreements to improve the annotation system.

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Explain the difference between an error, a disagreement, an ambiguity and an adjudication.
2. Design a practical error taxonomy for annotation operations.
3. Classify defects by type, cause, severity and scope.
4. Analyse disagreement patterns without assuming that one annotator must be wrong.
5. Distinguish annotation-level, guideline-level, data-level and tool-level problems.
6. Apply a structured adjudication workflow.
7. Use evidence, guidelines, schemas and policy precedence to reach defensible decisions.
8. Handle unresolved, genuinely ambiguous and out-of-scope cases.
9. Record decisions, rationale, guideline changes and affected records.
10. Monitor recurring disagreements and use them for continuous improvement.

## 3. Core concepts: error, disagreement, ambiguity and adjudication

These concepts are related but not interchangeable.

### 3.1 Annotation error

An annotation error occurs when the submitted output does not meet an applicable requirement.

Examples:
- A clearly positive review is labelled negative under an unambiguous sentiment rule.
- A named entity span omits a required token.
- A bounding box is placed around the wrong object.
- A speech segment timestamp exceeds the media duration.
- An LLM response is marked grounded even though the cited evidence does not support the claim.

An error should be identified against a defined requirement and available evidence—not simply because a reviewer prefers a different answer.

### 3.2 Disagreement

A disagreement occurs when two or more annotations differ on the same item or decision unit.

Disagreement can arise from:
- Different interpretations of evidence.
- Inconsistent application of a rule.
- Different guideline versions.
- A vague or incomplete definition.
- An inherently uncertain source item.
- A tool or interface issue.
- A genuine taxonomy gap.

Disagreement is an observation. It is not, by itself, proof that one annotator made an error.

### 3.3 Ambiguity

An item or instruction is ambiguous when the available evidence or governing rule supports more than one plausible interpretation, or does not adequately determine the required decision.

Examples:
- A short message such as “That was brilliant” could be sincere praise or sarcasm, but no contextual evidence is available.
- An image is too blurred to distinguish two visually similar classes.
- A speaker is off-mic and cannot be identified confidently.
- A policy uses the term “personal information” without defining its boundaries for the task.

Ambiguity may exist in the source data, the guideline, the taxonomy or the task design. These require different remedies.

### 3.4 Adjudication

Adjudication is the controlled resolution of a disagreement or uncertainty by a designated person or process with appropriate authority.

An adjudicator:
- Reviews the original evidence and competing annotations.
- Applies the approved guideline and policy hierarchy.
- Records the decision and its rationale.
- Identifies whether the case reveals a broader rule gap.
- Escalates questions beyond their authority.
- Triggers guideline clarification or corrective action when necessary.

Adjudication is not a popularity contest, a vote without rules or an opportunity to invent policy.

## 4. Why an error taxonomy matters

Without a shared classification system, teams may describe different problems using the same vague words: “wrong”, “inconsistent”, “poor quality” or “unclear”.

An error taxonomy provides a common language for:
- Comparing defects across batches and annotators.
- Finding recurring failure patterns.
- Prioritising high-impact problems.
- Identifying training and guideline needs.
- Selecting suitable corrective actions.
- Reporting quality trends.
- Determining whether a problem is local or systemic.

A taxonomy should be detailed enough to support useful analysis but simple enough that annotators and reviewers can apply it consistently.

## 5. Designing an error taxonomy

A practical taxonomy can classify defects across several dimensions. These dimensions should be kept distinct: one defect can have a type, a cause, a severity and a scope.

### 5.1 Dimension A — Error type

| Error type | Meaning | Example |
|---|---|---|
| Omission | Required content or annotation is missing | A visible target object is not labelled |
| Commission | An annotation is added where none is justified | A background texture is labelled as an object |
| Misclassification | Wrong category or label is selected | A refund request is labelled as account access |
| Boundary or localisation | Incorrect start/end, span or spatial boundary | Entity span excludes a required token |
| Attribute error | Incorrect attribute or property | Object colour or speaker emotion is unsupported |
| Relationship error | Incorrect link between entities or objects | Wrong subject-object relation |
| Identity or continuity | Identity is assigned or maintained incorrectly | Track ID switches between two objects |
| Temporal error | Incorrect event timing or sequence | Speech segment begins too late |
| Structural or schema error | Output violates format or field constraints | Required field missing or invalid type |
| Evidence or grounding error | Decision is unsupported by allowed evidence | Annotator infers a fact not present in source |
| Policy or instruction error | Applicable rule is misunderstood or misapplied | Annotator ignores an explicit exclusion |
| Traceability error | Required provenance is absent or incorrect | Wrong guideline version recorded |

A project can extend these categories for its modality. Avoid creating overlapping labels without definitions.

### 5.2 Dimension B — Root-cause category

The visible defect does not always reveal its cause.

| Root-cause category | Possible explanation |
|---|---|
| Knowledge or training | Annotator did not understand the rule |
| Attention or execution | Rule was understood but applied incorrectly |
| Guideline ambiguity | Rule permits multiple interpretations |
| Taxonomy limitation | No suitable label exists |
| Source-data limitation | Evidence is missing, noisy, blurred or incomplete |
| Tool or interface | UI, export or validation behaviour caused an issue |
| Workflow or workload | Poor routing, time pressure or fatigue contributed |
| Version control | Different guideline or schema versions were used |
| Governance or policy | Authority, precedence or ownership was unclear |

Root-cause classification should be evidence-based. Do not automatically classify every defect as an annotator training issue.

### 5.3 Dimension C — Severity

Severity describes the consequence of the defect under the project's intended use.

A possible scale:

- **Critical:** creates serious safety, privacy, security, legal or high-consequence risk; immediate containment may be required.
- **Major:** materially changes meaning, label validity or downstream usefulness, or indicates a systemic problem.
- **Minor:** limited defect with low impact on the intended use.
- **Observation:** improvement opportunity or unusual pattern that is not currently a defect.

Severity must be defined for the project. A timestamp error of a few milliseconds may be minor in one task and major in another. A privacy exposure may be critical even if it affects only one record.

### 5.4 Dimension D — Scope

Scope indicates how widely the defect may affect the dataset.

- **Record-level:** confined to one record.
- **Annotator-level:** potentially associated with one annotator's work.
- **Batch-level:** may affect a defined batch or time period.
- **Guideline-level:** may affect everyone applying a rule.
- **Tool-level:** may affect outputs produced using a particular tool or configuration.
- **Project-level:** may affect the full dataset or multiple batches.

Scope is initially a hypothesis. Investigate before declaring that a defect is isolated.

### 5.5 Use multiple dimensions together

Example defect record:

- Type: Misclassification.
- Root cause: Guideline ambiguity.
- Severity: Major.
- Scope: Batch-level.
- Evidence: Refund examples are treated inconsistently under two plausible guideline interpretations.
- Action: Hold affected batch, obtain policy clarification, identify similar records and review them.

This is more useful than simply recording “wrong label”.

## 6. Error taxonomy design principles

A useful taxonomy should be:

1. **Operational:** categories describe defects that can actually be recognised.
2. **Distinct:** categories should minimise overlap or define precedence when overlap is unavoidable.
3. **Complete enough:** common and consequential defects have a place.
4. **Actionable:** classification helps identify an appropriate response.
5. **Stable:** categories should not change without version control.
6. **Understandable:** annotators and reviewers can apply definitions consistently.
7. **Evidence-based:** a category is selected because the record supports it.
8. **Task-aware:** the taxonomy reflects the modality and downstream use.

For each category, document:
- Name and stable code.
- Definition.
- Inclusion criteria.
- Exclusion criteria.
- Positive examples.
- Near-miss or boundary examples.
- Severity guidance where appropriate.
- Recommended escalation or corrective action.
- Version and effective date.

Do not confuse the defect taxonomy with the annotation label taxonomy. The annotation taxonomy describes what annotators are trying to label; the error taxonomy describes how submitted work can fail to meet requirements.

## 7. Disagreement analysis

Disagreement analysis examines differences systematically rather than treating every difference as an isolated dispute.

### 7.1 Identify the unit of comparison

Before calculating or reviewing disagreement, define what is being compared:
- A whole record.
- A classification decision.
- A field or attribute.
- A token or entity span.
- A bounding box or polygon.
- A speaker identity.
- A timestamp boundary.
- An event or relationship.
- An evaluation dimension or rubric score.

Two annotators may agree at record level but disagree on individual fields. A single aggregate score can conceal these differences.

### 7.2 Preserve independent decisions

When measuring disagreement, annotators should make their decisions independently before seeing one another's work or an adjudicated answer.

If annotators discuss each item before submitting, their outputs may reflect consensus rather than independent judgement. That may be useful in collaborative production, but it is not a clean measure of independent agreement.

Preserve:
- Original annotation from each annotator.
- Annotator and record identifiers.
- Guideline and schema versions.
- Submission timestamps.
- Any confidence or uncertainty field.
- Review and adjudication outcomes separately.

Do not overwrite original decisions with the final adjudicated label.

### 7.3 Build a disagreement matrix

For a simple two-category classification task, a disagreement matrix can show where two annotators differ.

Synthetic example, 100 records:

| | Annotator B: Positive | Annotator B: Negative | Total from A |
|---|---:|---:|---:|
| Annotator A: Positive | 40 | 10 | 50 |
| Annotator A: Negative | 10 | 40 | 50 |
| Total from B | 50 | 50 | 100 |

The diagonal contains agreements: 40 + 40 = 80.

The off-diagonal contains disagreements: 10 + 10 = 20.

Observed agreement:

\[
P_o=\frac{80}{100}=0.80
\]

Observed disagreement:

\[
D_o=1-P_o=0.20
\]

This table shows the amount and direction of disagreement. It does not explain why it occurred. The team must inspect the underlying examples and applicable rules.

### 7.4 Examine patterns, not only totals

Break down disagreements by:
- Label and category.
- Annotator pair or team.
- Batch and source.
- Guideline version.
- Language or locale.
- Difficulty or confidence.
- Tool and interface version.
- Record type and relevant attributes.

Example: overall agreement may appear healthy, while a rare but safety-critical category has repeated disagreement. Aggregate reporting alone would hide this risk.

### 7.5 Distinguish disagreement patterns

Common patterns include:

- **Random or isolated disagreement:** occasional differences without an obvious recurring cause.
- **Systematic disagreement:** repeated differences in the same direction or category.
- **Boundary disagreement:** annotators agree on the concept but differ on exact span, box or timestamp.
- **Taxonomy disagreement:** annotators interpret label definitions or precedence differently.
- **Evidence disagreement:** annotators rely on different parts of the source or apply different evidence standards.
- **Confidence disagreement:** one annotator is certain while another identifies uncertainty.
- **Version disagreement:** annotators used different instructions or schemas.

Each pattern suggests a different investigation.

## 8. From disagreement to diagnosis

A disciplined review asks what kind of problem the disagreement represents.

### 8.1 Annotation execution error

The guideline is clear, the evidence is sufficient and one annotation fails to follow the rule.

**Response:** Correct the annotation, provide specific feedback and consider targeted coaching or calibration.

### 8.2 Guideline ambiguity

The rule does not distinguish the competing interpretations.

**Response:** Escalate the policy question, clarify the rule, add examples, version the guideline and identify records that may be affected.

### 8.3 Taxonomy gap

The evidence is clear, but no available label adequately represents it.

**Response:** Escalate to the taxonomy owner. Do not force an unsuitable label merely to complete the field. Use an approved unknown, other, abstain or escalation route if one exists.

### 8.4 Source-data ambiguity or insufficiency

The source does not contain enough evidence for a confident decision.

**Response:** Apply the uncertainty policy. This may mean abstaining, using an unknown label, requesting additional context or marking the record unresolvable.

### 8.5 Tool or schema defect

The interface or output system prevents correct annotation or transforms data incorrectly.

**Response:** Contain affected output, preserve evidence, report the technical issue and validate corrected exports.

### 8.6 Policy conflict

Two approved rules appear to conflict or the decision has legal, safety or governance implications.

**Response:** Escalate to the authorised policy owner. An annotator or reviewer should not resolve a governance conflict by personal preference.

## 9. Adjudication: purpose and authority

Adjudication provides a controlled decision for a disputed item, unclear rule or unresolved annotation.

### 9.1 What adjudication should achieve

- Apply the correct version of the governing instructions.
- Resolve the immediate item where evidence permits.
- Explain why the selected outcome is justified.
- Identify cases where no defensible label is possible.
- Detect rule gaps and recurring error patterns.
- Preserve competing annotations and the final decision.
- Inform training, guidelines and quality monitoring.

### 9.2 Who can adjudicate?

An adjudicator should have:
- Relevant task knowledge.
- Access to source evidence and annotation history.
- Familiarity with the current guideline and policy hierarchy.
- Independence from inappropriate production pressure.
- Authority to make the relevant decision.
- A route to escalate matters beyond their authority.

A subject-matter expert may be needed for specialist domains. A policy owner may be required for safety or governance questions. A technical owner may need to resolve schema or tool disputes.

### 9.3 Adjudicator independence

The adjudicator should not simply endorse the highest-ranking annotator or the most senior person's preference. They should assess the evidence and rules.

Where practical:
- Preserve independent submissions before adjudication.
- Hide annotator identity during initial review if identity could bias judgement.
- Require a rationale tied to the guideline.
- Record conflicts of interest or authority limitations.
- Allow escalation or second review for high-consequence decisions.

## 10. The adjudication workflow

A standard adjudication process can follow these stages.

### Stage 1 — Trigger and intake

A case may be referred because:
- Two annotations conflict.
- A reviewer rejects an annotation.
- An annotator flags uncertainty.
- A guideline does not cover the case.
- A serious defect or recurring pattern is detected.
- A policy or safety issue requires specialist review.

Create a case reference and record the disputed decision unit.

### Stage 2 — Preserve evidence

Collect:
- Original source item or secure reference.
- Each independent annotation.
- Relevant metadata and permitted context.
- Guideline and schema version used.
- Prior review comments.
- Automated validation results where relevant.
- Any confidence or uncertainty indicators.

Preserve original annotations. Do not edit the evidence in a way that removes the basis for review.

### Stage 3 — Establish the governing rule

The adjudicator identifies:
- The task definition.
- Applicable annotation guideline.
- Label taxonomy and schema.
- Project-specific precedence rules.
- Approved exceptions and escalation procedures.
- Effective versions at the time of annotation.

If instructions conflict, follow the documented authority hierarchy. If no hierarchy exists, escalate rather than inventing one.

### Stage 4 — Examine evidence independently

The adjudicator:
- Reviews the source.
- Identifies relevant evidence.
- Compares the competing outputs.
- Checks whether each output follows the applicable rule.
- Distinguishes observable evidence from assumptions.
- Considers whether the source is genuinely insufficient.

Do not treat majority preference as proof. Three people can share the same misunderstanding.

### Stage 5 — Select an authorised outcome

Possible outcomes include:
- Accept annotator A's decision.
- Accept annotator B's decision.
- Select a third outcome supported by the guideline.
- Correct a field or boundary.
- Mark unknown, uncertain or not applicable under the approved schema.
- Abstain or declare the item unresolvable.
- Escalate for policy, taxonomy or technical decision.
- Return the case for additional evidence if permitted.

The adjudicator must not force certainty where the evidence does not support it.

### Stage 6 — Record rationale

A decision record should state:
- The selected outcome.
- The evidence relied upon.
- The applicable guideline rule and version.
- Why competing interpretations were not selected.
- Any uncertainty or limitation.
- The adjudicator and decision date.
- Whether the decision applies only to this record or clarifies a broader rule.

### Stage 7 — Apply the decision

Update the production record through the authorised process. Preserve the original submissions and link the final record to the adjudication case.

### Stage 8 — Assess wider impact

Ask:
- Are similar records likely to be affected?
- Did other annotators use the same interpretation?
- Does the same rule appear in previous batches?
- Does the guideline need revision?
- Is retraining or re-review required?
- Is a delivered dataset affected?

### Stage 9 — Close and monitor

Close only after required actions are completed:
- Final annotation recorded.
- Rationale saved.
- Required corrections verified.
- Guideline or taxonomy action assigned.
- Affected records assessed.
- Follow-up monitoring defined.

## 11. Decision rules and difficult cases

### 11.1 Use evidence before preference

The decision should be based on:
1. The source evidence.
2. The applicable annotation instructions.
3. The approved taxonomy and schema.
4. The authorised policy hierarchy.
5. Documented escalation decisions.

Personal opinion should not override the task definition.

### 11.2 Majority vote is not a universal solution

Voting may help identify the most common interpretation, but it does not establish correctness. If every annotator misunderstands an ambiguous instruction, a majority vote merely repeats the same mistake.

Use voting only where the project has explicitly defined it as an appropriate decision mechanism, and retain a route for expert review and unresolved cases.

### 11.3 Tie or unresolved disagreement

If two annotators disagree and the adjudicator cannot resolve the case:
- Do not choose randomly.
- Do not force a label to meet throughput targets.
- Use an approved uncertainty or abstention outcome.
- Escalate to the appropriate owner.
- Record what evidence or rule is missing.
- Consider excluding the item from a release if it cannot safely meet requirements.

### 11.4 Out-of-scope cases

If a record falls outside the task:
- Apply the documented out-of-scope label or status.
- Preserve the reason.
- Avoid inventing a new class.
- Refer taxonomy expansion requests to the owner.

### 11.5 Uncertainty and confidence

Confidence scores can help prioritise review, but confidence is not proof of correctness. A confident annotator can be wrong; a cautious annotator can be correct.

Define what confidence means, how it is collected and what action it triggers. Do not compare confidence scores across annotators unless the scale is calibrated and interpreted consistently.

## 12. Modality-specific disagreement and adjudication

The adjudication principles are shared, but evidence and comparison units vary by modality.

### 12.1 Text and NLP

Common disputes:
- Entity type.
- Exact span boundaries.
- Nested or overlapping entities.
- Sentiment versus emotion.
- Coreference links.
- Whether implied information is permitted.

Adjudication should cite the relevant text, span policy and examples. For span tasks, define whether boundaries are inclusive or exclusive and how punctuation, whitespace and nested entities are handled.

### 12.2 Audio and speech

Common disputes:
- Exact wording in noisy audio.
- Speaker identity.
- Word boundaries and timestamps.
- Disfluency versus non-speech vocalisation.
- Emotion or delivery labels.

Adjudicators should review the audio itself, not only the transcript, and apply the project's playback, context and timestamp precision rules. If speech is unintelligible, use the approved uncertainty convention.

### 12.3 Images and computer vision

Common disputes:
- Object presence or class.
- Occlusion and truncation.
- Box or polygon boundaries.
- Small or ambiguous objects.
- Attribute assignment and instance identity.

Use the image and spatial annotation rules. Define acceptable boundary tolerance and object visibility criteria. A reviewer should not demand pixel-perfect boundaries if the task defines a different tolerance.

### 12.4 Video and tracking

Common disputes:
- Track identity switches.
- Object entry and exit.
- Occlusion handling.
- Event start and end.
- Frame-level label consistency.

Review the relevant temporal context, not a single isolated frame when continuity is part of the task. Preserve frame references and track history.

### 12.5 LLM and AI evaluation

Common disputes:
- Whether a response follows all instructions.
- Factuality and groundedness.
- Safety category and refusal appropriateness.
- Preference ranking.
- Tool-use success.
- Rubric interpretation.

Adjudicators should use the actual prompt, response, available context, tool trace and rubric. Do not infer hidden model reasoning or unsupported facts. Separate a response's style preference from objective rubric failures.

## 13. Metrics for error and adjudication operations

Metrics should be defined with explicit denominators and units.

### 13.1 Error rate by reviewed unit

\[
Error\ Rate=\frac{\text{Reviewed units with one or more confirmed errors}}{\text{Reviewed units}}\times100
\]

If 24 of 200 reviewed records contain at least one confirmed error:

\[
Error\ Rate=\frac{24}{200}\times100=12\%
\]

This is a record-level error rate. It is not the number of individual defect occurrences.

### 13.2 Defect frequency by category

\[
Category\ Frequency=\frac{\text{Defects in a category}}{\text{All recorded defects}}\times100
\]

If 30 of 100 recorded defects are boundary errors, boundary errors account for 30% of recorded defects.

A record can contain multiple defects, so category frequencies may count occurrences rather than unique records. State the unit.

### 13.3 Adjudication rate

\[
Adjudication\ Rate=\frac{\text{Units referred for adjudication}}{\text{Units reviewed or submitted}}\times100
\]

Choose and document the denominator. A rate based on all submitted records is not directly comparable to one based only on reviewed records.

### 13.4 Adjudication overturn rate

One possible definition is:

\[
Overturn\ Rate=\frac{\text{Adjudicated cases where the initial reviewed decision changed}}{\text{Adjudicated cases}}\times100
\]

Define exactly which initial decision is being compared: first annotator, first reviewer or another stage. A high rate may indicate weak first-pass review, difficult cases or a guideline gap; it is not automatically evidence of poor adjudication.

### 13.5 Recurrence rate

Track how often the same defect type or root cause reappears after corrective action. Define the observation period, affected population and denominator.

### 13.6 Time to resolution

Measure elapsed time from case creation to a documented resolution. Report median and distribution where possible; averages can be distorted by a few very long cases.

### 13.7 Interpret metrics together

A falling adjudication rate might indicate clearer guidance—or it might mean annotators are no longer escalating uncertain cases. Pair metrics with sample inspection, feedback and risk analysis.

Never use a single metric as a complete measure of annotation quality or as a simplistic ranking of individual annotators.

## 14. Adjudication records and audit trail

A defensible decision must be reconstructable.

A useful adjudication record contains:

| Field | Purpose |
|---|---|
| Case ID | Stable reference for the dispute |
| Project and batch | Identifies the operational context |
| Record ID or secure reference | Locates the source without unnecessary data duplication |
| Decision unit | Identifies the field, span, object, timestamp or full record |
| Original annotations | Preserves each independent submission |
| Guideline/schema version | Establishes the governing requirements |
| Disagreement category | Describes the nature of the dispute |
| Evidence reference | Shows what source material was examined |
| Final outcome | Records the authorised decision |
| Rationale | Explains why the decision follows the rule |
| Adjudicator | Identifies the authorised decision-maker |
| Date and status | Supports traceability |
| Wider-impact assessment | Identifies similar records or batches |
| Follow-up action | Assigns guideline, training or tool changes |

Protect the record under the project's privacy and access rules. Do not copy sensitive source material into an unrestricted dispute log.

## 15. Turning disagreements into improvement

Adjudication should feed a continuous improvement loop.

1. **Collect:** Preserve disagreements and defects in a structured system.
2. **Classify:** Assign error type, cause, severity and scope.
3. **Analyse:** Identify recurring patterns and affected groups.
4. **Prioritise:** Consider frequency, impact and downstream risk.
5. **Improve:** Update instructions, taxonomy, training, tools or workflow.
6. **Validate:** Test the change on representative examples.
7. **Monitor:** Check whether the problem recurs.
8. **Document:** Preserve versions, decisions and effectiveness evidence.

### 15.1 When to update the guideline

A guideline update may be justified when:
- Multiple reasonable interpretations repeatedly occur.
- A common case is not covered.
- Examples contradict the written rule.
- A rule conflicts with another rule.
- A taxonomy label is repeatedly misapplied because its definition is incomplete.
- A policy or task requirement has changed.

Do not update a guideline merely to make one isolated annotator's preferred answer appear correct. Changes should be justified, approved, versioned and communicated.

### 15.2 Reassess previous work

A newly clarified rule may affect annotations already completed. Determine:
- Which batches used the old rule.
- Which records are likely affected.
- Whether the issue changes downstream conclusions.
- Whether re-review, relabelling or a release note is required.
- Whether previous deliveries need correction or notification.

## 16. Practical labs

Use synthetic examples and fictional records only.

### Lab 1 — Build an error taxonomy

Create a taxonomy with at least eight error types. For each type, write:
- A stable code.
- A definition.
- Inclusion and exclusion criteria.
- One positive example.
- One near-miss example.
- A possible root cause.
- A recommended action.

Include at least one omission, commission, misclassification, boundary, structural, evidence and traceability error.

### Lab 2 — Classify the defect

Classify each synthetic case by error type, likely cause, severity and possible scope.

1. A reviewer finds that a clearly visible object was omitted from 40 records produced with the same tool configuration.
2. A single annotator labels a clear refund request as account access even though the guideline explicitly defines refund requests as billing.
3. Two annotators use different but plausible interpretations of a phrase because the guideline does not define sarcasm.
4. Exported timestamps are shifted by a consistent amount after a tool update.
5. A record includes a correct label but omits the required source reference.
6. A blurred image does not provide enough evidence to distinguish two permitted classes.

Explain which classifications are confirmed and which require investigation.

### Lab 3 — Analyse a disagreement matrix

Use the synthetic matrix below:

| | B: Positive | B: Negative | Total |
|---|---:|---:|---:|
| A: Positive | 40 | 10 | 50 |
| A: Negative | 10 | 40 | 50 |
| Total | 50 | 50 | 100 |

Calculate:
1. Number of agreements.
2. Number of disagreements.
3. Observed agreement.
4. Observed disagreement.

Then explain why these figures do not identify the root cause of disagreement.

**Expected results:** 80 agreements; 20 disagreements; observed agreement = 80%; observed disagreement = 20%.

### Lab 4 — Run a mock adjudication

Two annotators independently label the synthetic message:

“Fantastic. Another two-hour wait for a simple delivery.”

The project asks for sentiment classification, but its guideline does not explain sarcasm or how to use surrounding context.

Annotator A selects positive. Annotator B selects negative.

Prepare an adjudication record containing:
- Disputed item and original decisions.
- Evidence available and evidence missing.
- Applicable guideline version.
- Whether the rule is sufficient.
- A provisional decision or approved uncertainty outcome.
- Rationale and escalation route.
- Proposed guideline clarification.
- A plan to identify other affected records.

Do not assume that the negative label is automatically correct without considering the task's evidence rules.

### Lab 5 — Design an adjudication workflow

Create a workflow for a video-tracking project with disagreements about track identity after occlusion.

Specify:
- Trigger conditions.
- Evidence and frame context to preserve.
- Adjudicator qualifications.
- Track continuity rules.
- Possible outcomes.
- How the final decision is recorded.
- How related tracks are checked.
- How recurring issues are reported.

### Lab 6 — Investigate a systemic defect

A synthetic batch shows a repeated confusion between two intent labels. The issue appears across multiple annotators.

Develop a response that includes:
1. Immediate containment.
2. Error classification.
3. Evidence to investigate.
4. Root-cause hypotheses.
5. Adjudication and guideline action.
6. Identification of affected records.
7. Retraining or calibration where justified.
8. Effectiveness checks on a fresh sample.

### Lab 7 — Build an adjudication dashboard

Design a dashboard with at least six measures, including:
- Adjudication rate.
- Error categories.
- Severity distribution.
- Time to resolution.
- Overturn rate.
- Defect recurrence.

For each measure, define its numerator, denominator, unit, reporting period and one interpretation caveat.

## 17. Knowledge check

1. Why is disagreement not automatically an error?
2. What is the difference between an error taxonomy and an annotation label taxonomy?
3. Why should error type, root cause, severity and scope be separate dimensions?
4. Give two examples of a guideline-level problem.
5. Why should independent annotations be preserved before adjudication?
6. What is the purpose of an adjudicator?
7. Why is majority voting not a universal adjudication method?
8. What should happen when the source evidence is insufficient?
9. Why must the governing guideline version be recorded?
10. What is the difference between a record-level error rate and defect frequency?
11. Why should an adjudication decision include a rationale?
12. When might a decision require escalation to a policy or taxonomy owner?
13. Why should a newly clarified rule trigger an assessment of earlier batches?
14. What can a high adjudication overturn rate indicate?
15. Why should adjudication metrics be interpreted alongside qualitative evidence?

### Answer key with explanations

1. **Different annotations can arise from ambiguity, source limitations, taxonomy gaps or version differences.** A disagreement must be investigated against evidence and the applicable rule before it is called an error.
2. **An annotation label taxonomy defines the concepts being annotated; an error taxonomy defines ways the annotation can fail requirements.** They serve different operational purposes.
3. **They answer different questions:** what failed, why it may have failed, how serious it is and how widely it may affect work. Keeping them separate supports better analysis and action.
4. **Examples:** a rule does not define sarcasm; two instructions conflict about overlapping entities; a category lacks boundary examples. Each may create repeated disagreement.
5. **Original submissions provide evidence of independent judgement and preserve the audit trail.** Overwriting them hides the nature and frequency of disagreement.
6. **The adjudicator applies authorised rules and evidence to resolve a dispute, documents the outcome and identifies wider implications.** The role is not simply to choose a preferred annotator.
7. **A majority can share the same misunderstanding or be influenced by the same ambiguous rule.** Voting is suitable only where explicitly justified and controlled.
8. **Use the approved uncertainty, abstention, unknown or escalation path.** Do not force a confident label without evidence.
9. **The rule in force determines how the annotation should be evaluated.** Version information supports fair review and reproducibility.
10. **Record-level error rate counts records with one or more confirmed errors; defect frequency counts defect occurrences in a category or across categories.** A record may contain multiple defects.
11. **A rationale explains how the decision follows the evidence and rules.** It supports consistency, learning and later audit.
12. **When the decision changes policy, creates a new label, resolves conflicting governance requirements or exceeds the adjudicator's authority.**
13. **Earlier work may have been produced under the unclear or superseded rule.** Affected batches may require review, relabelling or documented release action.
14. **It may indicate weak initial review, difficult cases, unclear guidelines or a mismatch in reviewer interpretation.** Investigate before assigning blame.
15. **Metrics can hide context, sampling bias and changing escalation behaviour.** Qualitative case review helps explain what the numbers mean.

## 18. Common mistakes to avoid

- Treating every disagreement as proof that one annotator is wrong.
- Confusing an annotation label taxonomy with an error taxonomy.
- Recording only the visible defect and ignoring its possible root cause.
- Using vague categories that reviewers interpret differently.
- Assuming that the majority interpretation is correct.
- Allowing an adjudicator to invent a new rule without approval.
- Overwriting original annotations after adjudication.
- Ignoring guideline and schema versions.
- Forcing a label when evidence is insufficient.
- Treating confidence as proof.
- Failing to investigate whether a defect affects other records.
- Updating guidelines without version control or communication.
- Measuring adjudication performance with one metric alone.
- Storing unnecessary sensitive source content in dispute logs.

## 19. Professional checklist

Before adjudication:
- [ ] The disputed decision unit is identified.
- [ ] Original annotations are preserved.
- [ ] Source evidence and relevant context are available.
- [ ] Guideline and schema versions are known.
- [ ] The case is classified without assuming its root cause.
- [ ] An authorised adjudicator is assigned.

During adjudication:
- [ ] Evidence is examined independently.
- [ ] The governing rule and precedence are applied.
- [ ] Competing interpretations are considered fairly.
- [ ] Uncertainty is acknowledged where evidence is insufficient.
- [ ] The outcome is within the adjudicator's authority.
- [ ] Rationale and evidence references are recorded.

After adjudication:
- [ ] Final output is linked to original submissions.
- [ ] Required corrections are verified.
- [ ] Wider impact and similar records are assessed.
- [ ] Guideline, taxonomy or training actions are assigned.
- [ ] Relevant versions and decisions are traceable.
- [ ] Recurrence and effectiveness are monitored.

## 20. Completion criteria

You have completed this lesson when you can:

1. Distinguish error, disagreement, ambiguity and adjudication.
2. Design an error taxonomy with separate type, cause, severity and scope dimensions.
3. Analyse a disagreement matrix and explain its limitations.
4. Diagnose likely causes without prematurely blaming annotators.
5. Run a documented adjudication process using evidence and authorised rules.
6. Handle uncertainty, ties, out-of-scope cases and policy escalation.
7. Preserve original annotations and create an auditable decision record.
8. Use disagreement patterns to improve guidelines, training and quality controls.

## 21. Further reading

- ISO 9000:2015. *Quality management systems — Fundamentals and vocabulary.*
- ISO 9001:2015. *Quality management systems — Requirements.*
- ISO 19011:2018. *Guidelines for auditing management systems.*
- Krippendorff, K. (2018). *Content Analysis: An Introduction to Its Methodology* (4th ed.). SAGE.
- Artstein, R., & Poesio, M. (2008). Inter-coder agreement for computational linguistics. *Computational Linguistics, 34*(4), 555–596.
- NIST/SEMATECH. *e-Handbook of Statistical Methods* — measurement, process monitoring and quality improvement concepts.
- Association for Computing Machinery (ACM). *Code of Ethics and Professional Conduct* — professional responsibility and accountable decision-making.

**Next lesson:** Module 08 · Lesson 06 — Sampling Strategies and Statistical Quality Monitoring.
