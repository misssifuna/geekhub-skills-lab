# Module 09 · Lesson 02: Project Setup, Taxonomies and Workspace Configuration

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 09 — Annotation Tools and Professional Workflows  
**Lesson:** 02 — Project Setup, Taxonomies and Workspace Configuration  
**Estimated study time:** 3–4 hours  
**Prerequisites:** Modules 01–08 and Module 09 Lesson 01.

## 1. Introduction

A well-selected annotation platform can still produce unreliable data when the project inside it is poorly configured. Project setup translates a business, research or model-development objective into a controlled environment in which annotators know what to do, reviewers know how to assess it, and downstream users can interpret the results.

This lesson covers the decisions between a project brief and the first production task: scope, taxonomy, schema, instructions, roles, queues, workflow states, validation, metadata and change control.

Configuration is not merely an administrator's technical task. It encodes the meaning of the project. A label definition determines what counts as evidence; a required field determines what information must be captured; a workflow transition determines when work is complete. Poor choices can systematically distort an entire dataset.

**Configure the project to represent the task faithfully, make correct work possible, and make errors detectable.**

All examples are fictional and synthetic. Use only synthetic or properly authorised data in practice.

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Translate a project brief into a configuration specification.
2. Define scope, units of work, inclusion rules and exclusion rules.
3. Design a taxonomy with stable identifiers and operational label definitions.
4. Distinguish single-label, multi-label, hierarchical and span-based annotation.
5. Design schemas, field types, constraints and missing-value semantics.
6. Version guidelines, taxonomies, schemas and project configuration.
7. Configure roles, permissions, assignment queues and review workflows.
8. Define validation rules and quality gates.
9. Preserve provenance and configuration metadata.
10. Test a project safely before production launch.
11. Assess the impact of configuration changes on existing annotations.
12. Prepare a project-readiness and handoff package.

## 3. From project brief to configuration specification

A project brief describes the problem in human terms. A configuration specification turns that description into decisions a platform can enforce or support.

### 3.1 Identify the intended use

Start by asking what the annotated data will be used for. Possible purposes include training a classifier, evaluating a model, building a retrieval index, measuring support trends, creating speech recognition data, evaluating assistant responses, mapping objects in images or video, or supporting research.

The intended use affects labels, granularity, evidence requirements, sampling, quality controls and permitted inferences.

For example, a customer-support intent dataset may need to represent the customer's requested action. A sentiment dataset represents expressed attitude. Combining both into one vague label such as negative complaint can make the data unsuitable for either purpose.

### 3.2 Define the unit of work

A unit of work is the item an annotator is asked to inspect and label. It may be one document, message, sentence, image, audio clip, video segment, prompt-response pair, conversation turn or linked group of records.

Specify whether a task contains one source item or several related items. Define the smallest unit that can be independently assigned, saved, reviewed and exported.

A conversation may be the assignment unit while each message is the annotation unit. An audio recording may be the assignment unit while each speech segment is the annotation unit. These distinctions must be explicit.

### 3.3 Define scope and boundaries

Document:
- What data is included and excluded.
- Which languages, regions, domains or time periods are in scope.
- Whether incomplete or corrupted records are accepted.
- Whether annotators may use external context.
- Whether annotators may infer unstated facts.
- Which cases require escalation.
- What constitutes a complete task.

A useful scope statement says what the project will not attempt. Scope boundaries prevent annotators from silently expanding the task.

### 3.4 Build requirements traceability

| Requirement | Configuration decision | Verification evidence |
|---|---|---|
| Each message receives one or more intents | Multi-label intent field | Test record with two valid intents |
| Entity mentions are captured | Span field with entity types | Exported offsets match source text |
| Review is mandatory | Submission enters review queue | Annotator cannot self-approve |
| Original decisions remain traceable | Event history | Audit record shows revisions |
| Language is recorded | Required language field | Missing language is blocked or flagged |
| Only authorised staff access data | Role-based access | Negative access test passes |

Each requirement should have an owner, priority, acceptance criterion and test. A requirement without a verification method is difficult to enforce.

### 3.5 Separate requirements from assumptions

An assumption is something believed to be true but not yet verified. Examples include whether a platform supports nested labels, preserves Unicode offsets, records review history or exports a required metadata field.

Maintain an assumptions log with the assumption, owner, evidence needed, due date and resolution. Do not configure an assumption as though it were a confirmed capability.

## 4. Taxonomy design: representing the meaning of labels

A taxonomy is an organised system of categories used to classify or describe items. It may be flat or hierarchical. It should reflect the project's purpose and evidence rules, not merely the labels easiest to add to an interface.

### 4.1 Start with the target concept

Before naming labels, define the concept being annotated. For a fictional support-message project, possible target concepts include:
- **Customer intent:** what action or information the customer seeks.
- **Sentiment:** the expressed positive, neutral or negative attitude.
- **Urgency:** how quickly the request requires attention under a defined policy.
- **Topic:** the subject matter mentioned.

These are different dimensions. A message can be about billing, express frustration, request a refund and be urgent. Treating these as mutually exclusive alternatives loses information.

### 4.2 Use operational definitions

Every label needs a definition that allows two trained annotators to apply it consistently.

A useful label definition contains:
1. Stable machine-readable label ID.
2. Readable display name.
3. Definition of the label.
4. Inclusion criteria.
5. Exclusion criteria.
6. Positive examples.
7. Negative examples.
8. Boundary examples.
9. Relationships to parent, child or compatible labels.
10. Escalation rule for insufficient evidence.

Example:

| Attribute | Definition |
|---|---|
| Label ID | billing.refund_request |
| Display name | Refund request |
| Definition | The customer explicitly asks for money already paid to be returned |
| Include | “Please refund my payment” |
| Exclude | “How much does a refund cost?” |
| Boundary | “I do not want this order anymore” — apply only if the guideline defines cancellation as an implied refund request |
| Escalate | The message is too incomplete to determine the requested action |

Boundary rules matter. Annotators must not invent a policy for implied intent.

### 4.3 Stable IDs and display names

Use stable identifiers independent of interface wording. A display name can be improved for clarity without changing the underlying label identity.

Example:
- ID: account.password_reset
- Display name: Reset password

Avoid using a display name as the permanent identifier if it may be renamed, translated or reformatted. IDs should be unique, predictable and documented. Never reuse a retired ID for a different meaning.

### 4.4 Hierarchical taxonomies

A hierarchy groups related labels under parent categories.

- account
  - account.login_issue
  - account.password_reset
  - account.profile_update
- billing
  - billing.payment_failed
  - billing.refund_request
  - billing.invoice_request
- delivery
  - delivery.track_order
  - delivery.late_order
  - delivery.address_change

A hierarchy can help navigation and reporting, but parent labels need defined semantics. Does selecting a child automatically imply its parent? Is the parent itself selectable? Must annotators select both? Configure and document the answer.

### 4.5 Label cardinality and compatibility

The taxonomy must specify how many labels can be assigned to an item.

- **Single-label:** exactly one label is selected from a set.
- **Optional single-label:** zero or one label is permitted.
- **Multi-label:** several compatible labels may be selected.
- **Hierarchical:** labels have parent-child relationships.
- **Span-based:** a label is attached to a character or token range.
- **Relational:** labels connect two or more entities or events.

Do not make a field single-label simply because the interface defaults to it. Test whether real examples can legitimately contain multiple concepts.

If labels are mutually exclusive, document why. If labels may co-occur, define valid combinations where necessary.

### 4.6 Avoid taxonomy design traps

Common failures include overlapping labels with no tie-break rule; vague labels such as important; mixing topic, sentiment and intent; excessive granularity; categories too broad for the intended task; an unrestricted other label; labels requiring guesses about hidden motives; inconsistent levels of abstraction; unclear parent-child selection; and labels encoding sensitive assumptions without a justified and approved purpose.

A taxonomy should be as simple as possible while preserving distinctions required by the use case.

## 5. Taxonomy versioning and lifecycle

Taxonomies evolve as projects discover new cases, correct definitions or change objectives. Uncontrolled changes can make records from different periods incomparable.

### 5.1 Version every material change

A taxonomy version identifies a known set of label IDs, names, definitions, relationships and rules.

Record:
- Version number and effective date.
- Change owner and approver.
- Labels added, changed, deprecated or removed.
- Reason for each change.
- Affected tasks and datasets.
- Migration or reannotation requirements.
- Compatibility notes.

A convention such as 1.0.0, 1.1.0 and 2.0.0 can be used if the project defines what each level means. A wording clarification with no semantic effect may be a minor revision; a new label may be a compatible addition; a change in label meaning may require a major version. Consistency matters more than the specific numbering convention.

### 5.2 Deprecation versus deletion

Deprecating a label means it should not be used for new work after a defined point, while historical records remain interpretable. Deleting a label or reusing its ID can destroy meaning.

A lifecycle may include:
- Proposed.
- Active.
- Deprecated.
- Retired.

A retired label remains documented in the historical taxonomy. New records should use an approved successor only after a migration rule is established.

### 5.3 Change impact assessment

Before changing a label, ask:
- Does the definition change interpretation of old examples?
- Must completed records be reviewed?
- Can old and new versions be combined for analysis?
- Does a model training pipeline need a version filter?
- Must annotators and reviewers recalibrate?
- Does the export schema change?
- Is a mapping from old to new labels valid, or misleading?

Never silently relabel historical data based on a new definition.

## 6. Schema and field configuration

A schema defines the structure of an annotation record: fields, types, allowed values, relationships and constraints.

### 6.1 Common field types

| Field type | Example | Typical use |
|---|---|---|
| String | source_id | Text identifiers and notes |
| Integer | speaker_count | Whole-number quantities |
| Decimal | confidence_score | Measured values where justified |
| Boolean | contains_audio | True/false properties |
| Enum | language_code | One value from an approved list |
| Array | intent_labels | Multiple values |
| Object | review_metadata | Structured nested information |
| Span | entity_mentions | Text ranges with labels |
| Geometry | bounding_box | Spatial annotation |
| Timestamp/interval | start_ms, end_ms | Temporal annotation |
| Relation | subject, relation, object | Links between entities or records |

Choose types that match the data's meaning. A date should not be arbitrary free text if a validated date type is available. Approved categories should not be unconstrained text.

### 6.2 Required and optional fields

A required field must be supplied before a task can reach the defined completion state. An optional field may be omitted when not applicable or not available.

Do not mark a field required merely to make the form look complete. Ask whether the information is necessary and whether annotators can reliably observe it.

Distinguish fields required for interpretation, fields required only for certain task types, optional descriptive metadata and system-generated metadata annotators should not edit.

### 6.3 Missing-value semantics

Missing information can have different meanings. Avoid collapsing them into a blank string or generic null.

- **Unknown:** value cannot be determined from available evidence.
- **Not applicable:** field does not apply to this item.
- **Not observed:** relevant evidence was not present or accessible.
- **Not provided:** source did not supply the information.
- **Withheld:** access is intentionally restricted.
- **Unresolved:** a decision is pending review.

Use only distinctions the project needs. Define them in the schema and instructions, and ensure exports preserve them.

### 6.4 Constraints and validation

Examples:
- source_id must be unique and non-empty.
- language_code must be from the approved language list.
- intent_labels must contain a valid label when required.
- start_ms must be less than end_ms.
- Bounding-box coordinates must be within image dimensions.
- A relation's source and target IDs must exist.
- A reviewer decision must include a reason when returning an item.
- A confidence score, if used, must be within its defined range and have a clear interpretation.

Validation can be structural, semantic or procedural. Structural validation checks types and required fields. Semantic validation checks whether values make sense together. Procedural validation checks whether the correct workflow steps occurred.

A valid JSON record can still contain an incorrect annotation. Schema validation is necessary but does not replace human quality review.

## 7. Guidelines, rubrics and data dictionaries

A platform form is not a substitute for a complete annotation guideline.

### 7.1 Separate the artefacts

- **Project brief:** why the project exists, scope, deliverables and constraints.
- **Annotation guideline:** how to make annotation decisions.
- **Taxonomy:** what labels exist and how they relate.
- **Schema:** how annotations are represented.
- **Rubric:** how quality or model responses are scored.
- **Data dictionary:** what each field means, its type and allowed values.
- **Workflow specification:** how tasks move through the project.
- **Configuration record:** actual settings deployed in the platform.

These artefacts should agree. A guideline permitting multiple labels conflicts with a single-select field. A schema allowing null values conflicts with an instruction requiring every record to have a label unless the null state is defined.

### 7.2 Make guidance usable at the point of work

Good guidance includes a concise task summary; decision rules in a consistent order; positive, negative and boundary examples; uncertainty instructions; escalation paths; version and effective date; links to the taxonomy and data dictionary; and a record of material clarifications.

Use examples resembling the actual task distribution. Include difficult cases, not only obvious examples.

### 7.3 Clarification log

When an annotator raises an ambiguity, record the question, approved answer, owner, date, affected guideline section and whether the answer changes existing labels. Share the clarification consistently with all affected annotators.

Do not let private chat messages become the only source of a project rule.

## 8. Workspace roles and permissions

Roles determine who can see, create, edit, review, approve, export or administer project resources.

### 8.1 Common roles

| Role | Typical responsibilities |
|---|---|
| Project owner | Accountable for scope, delivery and approvals |
| Project administrator | Configures workspace and access |
| Taxonomy/schema steward | Maintains controlled definitions and structure |
| Annotator | Labels assigned items |
| Reviewer | Checks submitted work and returns or approves it |
| Adjudicator | Resolves defined disagreements |
| Quality analyst | Monitors quality and reports patterns |
| Data engineer | Manages ingestion, validation and export |
| Auditor/observer | Reads approved evidence without changing records |

One person may hold multiple roles in a small project, but incompatible duties and approval requirements should be considered.

### 8.2 Least privilege

Give each user only the access needed for their responsibilities. Test permissions rather than relying on role names.

Examples:
- Annotators can edit assigned work but cannot change taxonomy.
- Reviewers can comment and return tasks but cannot change project-wide access settings.
- Administrators should not automatically approve their own work where separation is required.
- Observers can inspect approved records but cannot modify them.
- Export access is restricted to authorised roles.

### 8.3 Access lifecycle

Define how access is requested, approved, granted, reviewed and removed. Remove access promptly when a person leaves the project or no longer needs it. Use individual accounts rather than shared logins so actions remain attributable.

For sensitive projects, review access periodically and retain an audit trail of permission changes.

## 9. Assignment queues and workload configuration

A queue is the controlled pool of work available for assignment. Queue design affects throughput, fairness, quality and the representativeness of reviewed work.

### 9.1 Batch design

Batch size should balance context switching, task complexity, review capacity, calibration needs, due dates, fatigue and monitoring needs.

Very large batches may hide emerging errors. Very small batches may create excessive overhead. Use pilots to determine a sensible size.

### 9.2 Assignment strategies

Common strategies include manual assignment, round-robin distribution, skill- or language-based assignment, capacity-aware assignment, priority queues, randomised assignment and double annotation for agreement measurement or high-risk items.

The assignment method should be documented. If some annotators receive only easy examples, performance comparisons become misleading.

### 9.3 Blind review and independent annotation

When independent judgements are required, annotators should not see one another's labels before submission. A reviewer may need to see the original decision only after completing an independent assessment, depending on the study design.

Configure the interface to match the intended measurement. If the goal is inter-annotator agreement, showing the first annotator's answer to the second can contaminate the comparison.

### 9.4 Workload and fatigue

Monitor task difficulty, time, repeated exposure to distressing content where relevant, and reviewer capacity. Do not use raw speed as the sole measure of performance. Provide breaks and escalation procedures appropriate to the task.

## 10. Workflow states and transitions

A workflow defines how an item moves from creation to approved output. A typical lifecycle may include:

1. **Draft:** prepared but not released.
2. **Ready:** configuration and source data pass pre-assignment checks.
3. **Assigned:** allocated to an authorised annotator.
4. **In progress:** annotation has started.
5. **Submitted:** required fields are complete.
6. **In review:** reviewer is assessing the submission.
7. **Returned:** corrections or clarification are required.
8. **Resubmitted:** annotator has addressed the return.
9. **Adjudication:** a designated person resolves disagreement.
10. **Approved:** record passes required review.
11. **Exported:** approved record is included in a controlled output.
12. **Archived:** retained under project rules.

Not every project needs every state. Define valid transitions and who may perform them.

### 10.1 Transition rules

Examples:
- A task cannot be submitted while required fields are invalid.
- An annotator cannot approve their own work if independent review is required.
- A returned task must include an actionable reason.
- An approved record cannot be edited without a controlled correction process.
- Export can include only records in an approved state.
- Reopened records retain their previous history.

### 10.2 Audit history

An audit record should capture relevant events such as user or system actor, event type, record or task identifier, timestamp and time zone, previous and new values where appropriate, reason or comment, guideline/taxonomy/schema versions and workflow transition.

Audit logs should be protected against unauthorised alteration. Avoid recording unnecessary sensitive content in event descriptions.

## 11. Calibration, gold tasks and quality gates

Calibration aligns annotators on the guideline before production. Gold tasks are items with trusted reference annotations used to assess performance or detect drift.

### 11.1 Calibration sequence

1. Train annotators on purpose and rules.
2. Provide representative examples.
3. Ask participants to annotate independently.
4. Compare results with reference decisions.
5. Discuss disagreement patterns.
6. Clarify guidance where needed.
7. Repeat with a fresh sample.
8. Record readiness decisions.

Calibration is not simply a test to rank people. It helps discover unclear rules, training gaps and task-design problems.

### 11.2 Gold-task governance

Gold tasks should have documented reference decisions and rationale, be reviewed by qualified experts, cover common and difficult cases, be refreshed when taxonomy changes, be protected from accidental disclosure where appropriate, and be monitored for ambiguity or outdated references.

A gold task that has become ambiguous is not a reliable measure. Review the reference set periodically.

### 11.3 Quality gates

Examples include required-field completion, valid label IDs, allowed label combinations, correct span or geometry structure, timestamp consistency, review completion, gold-task thresholds and adjudication of designated high-risk items.

Thresholds should be justified and approved. A single score should not conceal systematic weaknesses in a particular language, label or task type.

## 12. Metadata and provenance

Metadata explains where a record came from, how it was processed and under which rules it was annotated.

Useful fields may include stable source ID, project ID, dataset and batch ID, task ID, annotator and reviewer IDs, creation and submission timestamps, source language or modality, guideline version, taxonomy version, schema version, tool version where relevant, review and adjudication status, and export batch ID.

Capture only metadata that has a defined purpose and is authorised. Use pseudonymous staff identifiers where appropriate. Do not put secrets or unnecessary personal information in annotation records.

### 12.1 Provenance chain

A traceable record should make it possible to answer:
- Which source item was annotated?
- Which version of the instructions applied?
- Which taxonomy and schema were active?
- Who performed and reviewed the work?
- What changed during review?
- Why was a final decision made?
- Which export contains the record?

If a downstream consumer cannot interpret an annotation without guessing its version or origin, the handoff is incomplete.

## 13. Project configuration testing

Do not launch into full production immediately after configuring fields and roles. Test with a small, representative sample.

### 13.1 Configuration test categories

- **Functional:** Can users create, save, submit and review tasks? Are label types and conditional fields correct?
- **Validation:** Are invalid values rejected or flagged? Are valid boundary cases accepted?
- **Permissions:** Can each role perform only authorised actions? Does access removal take effect?
- **Workflow:** Are transitions correct? Are return reasons and adjudication history retained?
- **Data:** Are source IDs preserved? Are Unicode text, offsets, timestamps and coordinates handled correctly?
- **Usability:** Can representative annotators understand the task? Are instructions readable, accessible and easy to find?

### 13.2 Test cases and expected results

| Test case | Action | Expected result |
|---|---|---|
| Missing required label | Submit without label | Submission blocked with clear message |
| Valid multi-label item | Select two compatible labels | Submission accepted |
| Invalid label combination | Select prohibited pair | Validation error |
| Annotator edits taxonomy | Attempt taxonomy change | Permission denied |
| Reviewer returns item | Return with reason | Returned state and reason logged |
| Export unapproved item | Attempt export | Item excluded or export blocked |
| Unicode text span | Annotate accented characters | Offsets follow documented convention |
| Duplicate source ID | Import duplicate | Duplicate detected and handled by policy |

### 13.3 Pilot acceptance criteria

Define criteria before the pilot begins. They may include all critical functional tests passing, no unresolved high-risk permission defects, taxonomy disagreements understood, export passing independent validation, annotators completing representative tasks, adequate review capacity, and known limitations having owners and mitigations.

A pilot that reveals defects has served its purpose. Do not redefine success after the fact to conceal failures.

## 14. Change control and backwards compatibility

Configuration changes can affect work already completed or in progress.

### 14.1 Change request contents

A change request should state what is changing, why, who requested and approved it, affected artefacts, affected users and records, whether retraining or recalibration is required, whether reannotation or migration is required, effective date and rollback method.

### 14.2 Avoid mixed-version ambiguity

Do not combine annotations produced under materially different definitions without preserving version metadata. If two versions are analytically compatible, document the evidence for that conclusion. If they are not compatible, separate them or apply a reviewed migration.

### 14.3 Freeze points

For a defined production batch, consider freezing the taxonomy and schema after calibration. Necessary corrections can still occur through controlled change management, but the project should identify the effective point and affected records.

## 15. Worked example: configuring a multilingual support-message project

A fictional organisation wants to classify synthetic customer messages in English and Kiswahili. The project needs intent labels, selected entity spans, language metadata and human review.

### 15.1 Brief and scope

**Purpose:** Create a labelled dataset to evaluate a support-message routing model.

**In scope:** short customer messages, English and Kiswahili, one or more explicit intents, and entity spans for order references and product names where present.

**Out of scope:** inferring customer identity, guessing intent from external account records, translating messages unless a separate approved task is created, or making actual refund/account decisions.

**Unit of work:** one message. A conversation ID may connect related messages without merging their annotation records.

### 15.2 Taxonomy

| Label ID | Display name | Meaning |
|---|---|---|
| delivery.track_order | Track order | Requests current order location or status |
| delivery.late_order | Late delivery | Reports that an expected delivery is overdue |
| billing.refund_request | Refund request | Explicitly requests return of money paid |
| billing.payment_failed | Payment failed | Reports a failed or declined payment |
| account.password_reset | Password reset | Requests help resetting account password |
| other.unclassified | Unclassified | Evidence is insufficient or no defined intent applies, under project rules |

The project allows multiple compatible intents. other.unclassified cannot be combined with a specific intent. The guideline defines how to treat messages containing several requests.

### 15.3 Schema

A simplified conceptual record:

~~~json
{
  "source_id": "MSG-000184",
  "language_code": "sw",
  "text": "Naomba kufuatilia oda yangu ORD-4821",
  "intent_labels": ["delivery.track_order"],
  "entities": [
    {
      "start": 29,
      "end": 37,
      "text": "ORD-4821",
      "label": "ORDER_REFERENCE"
    }
  ],
  "guideline_version": "1.0.0",
  "taxonomy_version": "1.0.0",
  "schema_version": "1.0.0",
  "review_status": "approved"
}
~~~

This is illustrative, not a universal schema. The actual offset convention, indexing basis and Unicode behaviour must be specified and tested. The entity text must match the exact source substring at the declared offsets.

### 15.4 Roles and workflow

- Annotator: labels assigned messages.
- Reviewer: checks labels and entity spans.
- Adjudicator: resolves defined disagreements.
- Administrator: manages access and configuration.
- Quality analyst: monitors error patterns and calibration.

Workflow: Ready → Assigned → In progress → Submitted → In review → Approved or Returned → Resubmitted → Approved. Selected disagreements enter Adjudication.

### 15.5 Validation and pilot

Test missing language code, unknown intent ID, two compatible intents, an invalid combination, entity offsets around punctuation, Kiswahili Unicode handling, annotator attempts to change taxonomy, reviewer return without a reason, export of an unapproved task and duplicate source ID.

The project should not launch until critical configuration, permissions, workflow and export tests pass.

## 16. Practical labs

These labs are designed for later completion in GeekHub Skills Lab. Use fictional briefs and synthetic records.

### Lab 1 — Convert a brief into a configuration specification

**Objective:** Translate a narrative project request into testable setup decisions.

**Tasks:**
1. Write a one-page fictional project brief.
2. Define intended use and unit of work.
3. Identify in-scope and out-of-scope data.
4. List functional and non-functional requirements.
5. Record assumptions and verification owners.
6. Build a requirements traceability table with at least 12 rows.

**Deliverable:** Project configuration specification.  
**Acceptance criteria:** Every critical requirement has an owner, configuration decision and verification method.

### Lab 2 — Design a taxonomy

**Objective:** Create an operational label system.

**Tasks:**
1. Choose one target concept, such as customer intent.
2. Create 8–12 labels with stable IDs.
3. Write definitions, inclusion and exclusion rules.
4. Add positive, negative and boundary examples.
5. Define cardinality and label compatibility.
6. Identify ambiguous or overlapping labels and revise them.

**Deliverable:** Taxonomy catalogue and decision rules.  
**Acceptance criteria:** Labels are distinct enough to apply consistently and do not mix unrelated dimensions.

### Lab 3 — Create a taxonomy versioning plan

**Objective:** Manage controlled label changes.

**Tasks:**
1. Create a version 1 taxonomy.
2. Propose one new label, one wording clarification and one semantic change.
3. Classify the impact of each change.
4. Decide whether existing records require review or migration.
5. Create a change log and deprecation policy.

**Deliverable:** Versioned taxonomy and change-impact assessment.  
**Acceptance criteria:** Historical label meaning is preserved and material changes are traceable.

### Lab 4 — Design a schema and data dictionary

**Objective:** Define annotation record structure.

**Tasks:**
1. Identify required fields.
2. Assign types and allowed values.
3. Mark fields required, conditional or optional.
4. Define missing-value semantics.
5. Write at least eight validation rules.
6. Create valid and invalid synthetic records.

**Deliverable:** Schema specification, data dictionary and test records.  
**Acceptance criteria:** Each field has a clear meaning and invalid examples fail for an explainable reason.

### Lab 5 — Configure roles and workflow

**Objective:** Design a controlled annotation lifecycle.

**Tasks:**
1. Define project roles and responsibilities.
2. Create a permission matrix.
3. Draw workflow states and valid transitions.
4. Define who can return, approve and adjudicate.
5. Specify audit events.
6. Test at least five prohibited actions.

**Deliverable:** Role-permission matrix and workflow diagram.  
**Acceptance criteria:** Least privilege is applied and critical actions remain attributable.

### Lab 6 — Design queues and calibration

**Objective:** Prepare work allocation and readiness controls.

**Tasks:**
1. Estimate batch size and reviewer capacity.
2. Define assignment strategy and skill requirements.
3. Identify which items need double annotation.
4. Create a synthetic calibration set.
5. Define gold-task governance and pass criteria.
6. Explain how to monitor fatigue and uneven task difficulty.

**Deliverable:** Queue plan and calibration protocol.  
**Acceptance criteria:** Assignment decisions are explainable and quality measurement is not contaminated by answer sharing.

### Lab 7 — Build a configuration test plan

**Objective:** Test project readiness before launch.

**Tasks:**
1. Create at least 12 test cases across functionality, validation, permissions, workflow, data and usability.
2. Specify preconditions, action and expected result.
3. Define severity levels.
4. Record test evidence.
5. Identify blocking defects.
6. Define pilot acceptance criteria.

**Deliverable:** Configuration test plan and pilot report template.  
**Acceptance criteria:** Critical controls are tested with valid and invalid cases.

### Lab 8 — Prepare a production handoff pack

**Objective:** Make the project reproducible and auditable.

**Tasks:**
1. Assemble the approved brief, guideline, taxonomy and schema.
2. Add version and ownership information.
3. Include role and workflow configuration.
4. Add validation and calibration evidence.
5. Document known limitations and escalation routes.
6. Create a launch checklist and rollback plan.

**Deliverable:** Project setup and readiness pack.  
**Acceptance criteria:** Another authorised operator can understand the configuration, identify active versions and run the approved workflow without guessing.

## 17. Knowledge check

### Questions

**1. What is the primary purpose of a project configuration specification?**

A. Make the interface visually attractive.  
B. Translate project requirements into explicit, testable settings and controls.  
C. Replace the project brief.  
D. Remove the need for training.

**2. Why must intended use be defined before designing a taxonomy?**

A. It determines which distinctions and evidence are meaningful.  
B. It determines platform brand colours.  
C. It guarantees agreement.  
D. It removes the need for a schema.

**3. Which is the strongest operational label definition?**

A. A short label name with no examples.  
B. A definition with inclusion, exclusion, positive, negative and boundary examples.  
C. A label chosen by the most senior annotator.  
D. A category that can mean different things to different teams.

**4. What is the advantage of a stable label ID?**

A. It makes display names impossible to change.  
B. It separates machine-readable identity from wording that may be revised or translated.  
C. It eliminates versioning.  
D. It guarantees correct annotation.

**5. When is multi-label classification appropriate?**

A. Whenever the interface supports checkboxes.  
B. When one item can legitimately contain multiple target concepts under project rules.  
C. When annotators disagree.  
D. When no taxonomy exists.

**6. What is the safest treatment of a deprecated label?**

A. Reuse its ID for an unrelated meaning.  
B. Erase every historical occurrence.  
C. Retain its historical definition and document an approved successor or migration rule.  
D. Let each annotator decide what it meant.

**7. Which statement about schema validation is correct?**

A. A structurally valid record is necessarily semantically correct.  
B. Schema validation checks structure and constraints but does not replace annotation review.  
C. Schema validation is useful only for images.  
D. It makes guidelines unnecessary.

**8. Why distinguish unknown from not applicable?**

A. They communicate different states and may have different analytical meanings.  
B. They are always interchangeable.  
C. It makes every field mandatory.  
D. It prevents export.

**9. Which access design best reflects least privilege?**

A. Every team member is an administrator.  
B. Annotators can edit project-wide taxonomy settings.  
C. Each role receives only the permissions needed for its responsibilities.  
D. All users share one account.

**10. Why might blind independent annotation be required?**

A. To hide project objectives.  
B. To prevent one annotator's decision influencing another when independent agreement is being measured.  
C. To eliminate adjudication.  
D. To reduce the number of labels.

**11. What should happen when a reviewer returns a task?**

A. The original annotation history should be erased.  
B. The return should include an actionable reason and be recorded in workflow history.  
C. The annotator should guess the reviewer's intention.  
D. The item should be exported immediately.

**12. Which metadata is especially important for interpreting an annotation later?**

A. The annotator's favourite colour.  
B. The active guideline, taxonomy and schema versions.  
C. An unrelated marketing campaign.  
D. The computer wallpaper.

**13. What is a good response to a material taxonomy change during production?**

A. Apply it silently to all records.  
B. Assess impact, approve and version the change, communicate it, and determine whether recalibration or reannotation is needed.  
C. Let each annotator choose when to adopt it.  
D. Delete the old taxonomy.

**14. What is the purpose of configuration testing?**

A. Prove the project owner is always right.  
B. Verify fields, rules, permissions, workflows and exports before production.  
C. Avoid pilot work.  
D. Test only whether users can log in.

**15. When is a project ready for production?**

A. As soon as the first annotator is invited.  
B. When critical configuration and permission tests pass, guidance is approved, calibration is complete and pilot acceptance criteria are met.  
C. When all labels have attractive names.  
D. When no one has asked a question.

### Answer key and explanations

1. **B** — Configuration turns broad requirements into settings and tests that can be verified.
2. **A** — Intended use determines which distinctions are necessary and which would be irrelevant or misleading.
3. **B** — Operational definitions reduce ambiguity by showing what qualifies and what does not.
4. **B** — Stable IDs protect machine-readable references when display wording changes.
5. **B** — Multi-label design should reflect the actual task, not interface convenience.
6. **C** — Historical records must remain interpretable; changes need documented mappings and effective dates.
7. **B** — Structural validity cannot prove that the label matches the evidence.
8. **A** — Unknown and not applicable represent different conditions and should not be conflated.
9. **C** — Least privilege limits unnecessary access and reduces accidental or unauthorised changes.
10. **B** — Independent judgements are needed when measuring agreement without influence.
11. **B** — Actionable return reasons support correction, learning and traceability.
12. **B** — Version metadata establishes the rules under which a decision was made.
13. **B** — Controlled changes protect consistency and identify affected records and people.
14. **B** — Testing reveals configuration defects before they affect production data.
15. **B** — Production readiness requires evidence across configuration, guidance, people, controls and pilot results.

## 18. Project setup and readiness checklist

### Purpose and scope
- [ ] Intended use and target concept are documented.
- [ ] Unit of work and annotation unit are distinguished.
- [ ] Inclusion and exclusion rules are explicit.
- [ ] Assumptions and unresolved questions have owners.

### Taxonomy and guidance
- [ ] Labels have stable IDs and clear display names.
- [ ] Definitions include inclusion and exclusion criteria.
- [ ] Positive, negative and boundary examples are available.
- [ ] Cardinality and label compatibility are defined.
- [ ] Taxonomy version and effective date are recorded.
- [ ] Guidelines, rubric and clarification log are aligned.

### Schema and data
- [ ] Field names, types and constraints are documented.
- [ ] Required, conditional and optional fields are distinguished.
- [ ] Missing-value semantics are defined.
- [ ] Source IDs and provenance metadata are preserved.
- [ ] Export structure has been independently validated.

### Roles and workflow
- [ ] Role responsibilities are documented.
- [ ] Least-privilege permissions are tested.
- [ ] Workflow states and valid transitions are defined.
- [ ] Review, return and adjudication rules are clear.
- [ ] Audit history captures material changes.
- [ ] Access removal and periodic review are planned.

### Operations and quality
- [ ] Queue and batch strategy is documented.
- [ ] Calibration and gold-task governance are approved.
- [ ] Quality gates and escalation paths are defined.
- [ ] Configuration test cases pass.
- [ ] Pilot acceptance criteria are met.
- [ ] Change control and rollback plans exist.

### Production handoff
- [ ] Active versions are identified.
- [ ] Owners and support contacts are known.
- [ ] Known limitations are documented.
- [ ] Annotators and reviewers have completed orientation.
- [ ] Production launch has authorised approval.

## 19. Common project-configuration mistakes

1. Configuring the platform before understanding intended use.
2. Treating a taxonomy as a list of convenient menu options.
3. Mixing intent, topic, sentiment and urgency in one label set.
4. Using display names as unstable machine identifiers.
5. Omitting boundary examples and escalation rules.
6. Making every field mandatory without a clear purpose.
7. Treating blank, unknown and not applicable as equivalent.
8. Allowing annotators to modify controlled taxonomy settings.
9. Showing prior labels during supposedly independent annotation.
10. Exporting records that have not passed required review.
11. Changing label definitions without recording the effective version.
12. Assuming a valid schema guarantees a correct annotation.
13. Launching without testing permissions and negative cases.
14. Measuring annotators only by speed or volume.
15. Failing to preserve configuration and decision history.

## 20. Further reading and reference points

Consult current official documentation and determine which references apply to the project.

- **JSON Schema:** Specification for describing and validating JSON data structures.
- **W3C Web Annotation Data Model:** Model for representing annotations and their relationships to resources.
- **W3C Data on the Web Best Practices:** Guidance on metadata, provenance, quality and data reuse.
- **W3C PROV:** Recommendations for representing provenance information.
- **NIST Cybersecurity Framework:** Risk-based framework for cybersecurity governance and controls.
- **NIST Privacy Framework:** Resource for identifying and managing privacy risk.
- **ISO 8000 series:** Standards related to data quality.
- **ISO/IEC 11179 series:** Metadata registries and representation of data elements.
- **BPMN 2.0:** Standard notation for describing business processes and workflows.
- **WCAG:** Accessibility guidance for web content and interfaces.

Standards and product documentation evolve. Consult current official editions and obtain appropriate specialist review for legal, privacy, security and compliance decisions. A reference is not proof that a project or platform is compliant.

## 21. Completion criteria

You have completed this lesson when you can:
1. Convert a project brief into a configuration specification.
2. Define the unit of work, scope and boundaries.
3. Create a taxonomy with operational definitions and stable IDs.
4. Explain cardinality, hierarchy and label compatibility.
5. Version labels and assess the impact of changes.
6. Design a schema with meaningful types, constraints and missing-value semantics.
7. Align guidelines, rubrics and data dictionaries.
8. Configure roles, queues and workflow states using least privilege.
9. Specify calibration, gold tasks, validation and quality gates.
10. Preserve metadata, provenance and audit history.
11. Write and execute a configuration test plan.
12. Produce a production-readiness and handoff pack.

## 22. Lesson summary

Project setup is where a project's purpose becomes an operational system. The brief defines why the work matters; the taxonomy defines what distinctions annotators make; the schema defines how decisions are represented; roles and workflows define how work moves; validation and provenance make the output testable and interpretable.

A professional project does not rely on undocumented assumptions or individual memory. Its rules are explicit, versioned, tested and accessible to the people who need them.

**Define the task. Govern the labels. Validate the structure. Control the workflow. Preserve the evidence.**
