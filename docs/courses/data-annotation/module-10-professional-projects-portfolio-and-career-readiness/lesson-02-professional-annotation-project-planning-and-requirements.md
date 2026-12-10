# Module 10, Lesson 02 — Professional Annotation Project Planning and Requirements

## Lesson purpose

A project charter establishes why a project should exist and what broad outcome it should produce. A delivery plan explains how that outcome will be achieved, by whom, with which resources, under which rules, and how completion will be verified.

This lesson develops the professional planning discipline needed to move from a promising project idea to an executable annotation project. It covers requirements elicitation, scope baselines, work breakdown, responsibilities, capacity, schedules, quality gates, governance, communication and change control.

The worked example continues the **Synthetic Service Feedback Annotation** project introduced in Lesson 01. It uses 60 synthetic comments and demonstrates topic classification, aspect-level sentiment and evidence spans. All records and people in examples are fictional.

For now, read the lesson and study the templates. The practical labs are intended for later completion in GeekHub Skills Lab.

## Learning objectives

By the end of this lesson, you should be able to:

1. Explain the difference between a project charter, requirements specification and delivery plan.
2. Elicit, classify and document stakeholder requirements.
3. Convert broad expectations into testable functional and non-functional requirements.
4. Define scope, exclusions, assumptions, constraints and dependencies.
5. Break work into packages, activities, milestones and deliverables.
6. Assign roles using a RACI responsibility model.
7. Estimate effort, capacity, throughput and schedule realistically.
8. Define annotation-specific data, taxonomy, schema, tooling and quality requirements.
9. Plan validation, review, adjudication, escalation and acceptance.
10. Establish security, privacy, licensing, retention and access requirements.
11. Maintain risk, issue, assumption and dependency registers.
12. Control changes and trace requirements through to evidence and sign-off.

## 1. The three planning artefacts

These documents are related but serve different purposes.

| Artefact | Main question | Typical contents |
|---|---|---|
| Project charter | Why are we doing this, and what is the broad mandate? | Purpose, objectives, sponsor, high-level scope, constraints, success measures |
| Project requirements specification (PRS) | What must the project and its outputs satisfy? | Stakeholder needs, functional and non-functional requirements, acceptance criteria |
| Project delivery plan | How will the work be organised and completed? | Work packages, owners, schedule, capacity, dependencies, quality gates, communications, risks |

A charter should not attempt to contain every implementation detail. The requirements specification makes expectations precise. The delivery plan assigns work and timing.

These documents should agree. If the charter promises 60 records but the delivery plan allocates time for only 40, the inconsistency must be resolved before work begins.

## 2. Start with stakeholder intent

A stakeholder is a person or group that can affect, be affected by, or has a legitimate interest in the project. Stakeholders may include:

- A client or project sponsor.
- The person who will use the annotated data.
- An annotation lead or project manager.
- Annotators and reviewers.
- A data steward or technical owner.
- A privacy, security or legal reviewer.
- A downstream analyst or model-development team.

Not every small portfolio project needs a large stakeholder committee. Even a solo project has roles that should be considered: the learner may act as sponsor, project manager, annotator, reviewer and data steward. Separating those responsibilities conceptually helps reveal conflicts and missing checks.

### 2.1 Understand the intended use

Before asking how many records to annotate, establish what the output is meant to support.

Useful questions include:

- What decision, analysis or model-development activity will use the annotations?
- Who is the intended user?
- What does a correct and useful output look like?
- What errors would be especially costly?
- Which labels are required, and which are merely interesting?
- What is the expected unit of annotation: document, sentence, phrase, aspect, event or frame?
- What should happen when evidence is missing or ambiguous?
- Which formats, metadata and delivery channels are required?
- May the data be retained, reused, or shown in a portfolio?

A request such as “label customer feedback” is not yet an actionable requirement. It does not define the label set, unit, treatment of mixed sentiment, output structure or intended use.

### 2.2 Elicitation methods

Requirements elicitation means gathering and clarifying needs before committing to a design.

| Method | Useful when | Watch out for |
|---|---|---|
| Structured interview | A stakeholder can explain needs and constraints | Leading questions and unrecorded decisions |
| Workshop | Several roles need to agree on workflow or definitions | Dominant voices and unresolved disagreement |
| Document review | Existing briefs, schemas or contracts exist | Old documents may be obsolete |
| Observation | The real workflow differs from its written description | Do not collect unnecessary personal information |
| Survey | Many users need to provide comparable input | Questions may be misunderstood |
| Prototype review | Stakeholders need to react to a concrete example | A prototype may be mistaken for a final commitment |
| Sample annotation review | Label definitions are unclear in practice | A small sample may not represent edge cases |

Record the date, participants or roles, questions, findings, decisions and unresolved items. For a solo learning project, record your own assumptions and the evidence behind them.

### 2.3 Ask neutral clarification questions

Weak question: “You want positive, negative and neutral labels, correct?”

This suggests an answer and may hide a more complex requirement.

Better questions:
- “Which sentiment categories are needed for the intended analysis?”
- “How should mixed or changing sentiment be represented?”
- “Should sentiment apply to the whole comment or to individual aspects?”
- “What should annotators do when the text does not provide enough evidence?”

Clarification should reduce uncertainty, not pressure stakeholders to approve the first interpretation.

## 3. Classify requirements

Requirements should be specific enough to test. A useful classification separates functional requirements from quality and operational requirements.

### 3.1 Functional requirements

Functional requirements describe what the project, workflow or output must do.

Examples:
- Each source record must receive a unique project identifier.
- Each record must receive exactly one primary topic from the approved taxonomy.
- Each identified aspect must have a sentiment label from the approved set.
- Each evidence span must refer to an exact substring of the source text.
- Annotators must be able to mark a record for review.
- The final dataset must be exportable as JSONL.

### 3.2 Non-functional requirements

Non-functional requirements describe qualities or constraints on how the work is performed or delivered.

Examples:
- Only authorised project members may access working data.
- The final output must be valid UTF-8 JSONL.
- The dataset must be reproducible from versioned source and guideline files.
- The review process must be documented.
- The project must use only synthetic or otherwise authorised data.
- The final package must include a data dictionary and validation report.

A requirement can be functional and also have a measurable quality threshold. The important point is to identify what is expected and how it will be verified.

### 3.3 Requirements should be testable

Avoid vague words such as “good”, “fast”, “user-friendly”, “complete” or “accurate” unless they are defined.

| Vague statement | Testable version |
|---|---|
| The dataset should be complete | Exactly 60 source records must be present; each must have a unique ID and all required fields |
| Annotations must be accurate | All records pass structural validation; a defined review sample is checked against the guideline and disagreements are recorded |
| The process should be fast | The project schedule allocates a stated number of working hours and includes preparation, annotation, review and packaging |
| The files should be secure | Access is limited to named authorised roles; credentials are not stored in the repository; publication contains only approved synthetic data |
| The report should be useful | The report includes scope, methods, counts, validation results, known limitations and unresolved issues |

A quality target must be appropriate to the task and sample size. Do not invent a percentage merely to make a plan look scientific. If a threshold is a project assumption, label it as provisional and obtain approval before treating it as an acceptance rule.

## 4. Build a requirements specification

A PRS records the requirements in a consistent structure. Each requirement should have:

- A unique identifier.
- A concise statement using “must” for mandatory requirements.
- A rationale explaining why it matters.
- A priority.
- A verification method.
- An owner or source.
- A status and version.

### 4.1 Priority

One simple prioritisation method is:

- **Must:** essential for a valid and safe delivery.
- **Should:** important, but a documented workaround may be possible.
- **Could:** useful enhancement if capacity permits.
- **Won't this release:** explicitly excluded from the current delivery.

This is a planning aid, not a substitute for legal, contractual or safety obligations. A mandatory privacy requirement cannot be downgraded because it is inconvenient.

### 4.2 Requirement identifiers

Use stable identifiers such as:
- STK-001 for stakeholder needs.
- DATA-001 for data requirements.
- ANN-001 for annotation requirements.
- QA-001 for quality requirements.
- SEC-001 for security and privacy.
- OPS-001 for operational requirements.
- DEL-001 for delivery and documentation.

Do not recycle an identifier when a requirement is removed. Mark it withdrawn and preserve the history.

### 4.3 Example requirements register

| ID | Requirement | Priority | Verification |
|---|---|---|---|
| DATA-001 | The project dataset must contain 60 synthetic feedback records | Must | Count records and inspect source manifest |
| DATA-002 | Each record must have a unique immutable record ID | Must | Automated uniqueness check |
| ANN-001 | Each record must have one primary topic from the approved taxonomy | Must | Label-set and cardinality validation |
| ANN-002 | Aspect sentiment must use the approved sentiment vocabulary | Must | Schema and taxonomy validation |
| ANN-003 | Every evidence span must match a substring in its source record | Must | Automated substring check |
| QA-001 | The pilot must be reviewed before full annotation is completed | Must | Pilot review record |
| QA-002 | All flagged ambiguous records must have a documented disposition | Must | Review and adjudication log |
| SEC-001 | Only synthetic records may be included in the public portfolio package | Must | Source review and release checklist |
| OPS-001 | The project must maintain versioned guidelines and schema | Should | Repository history and version metadata |
| DEL-001 | Delivery must include JSONL, data dictionary, validation report and README | Must | Delivery manifest inspection |

## 5. Establish the scope baseline

Scope defines the work included in the project and the boundaries beyond which the team must not proceed without an approved change.

### 5.1 In scope

For the running example:
- Generate or curate 60 fictional service-feedback comments.
- Assign one primary topic per record.
- Identify supported aspects and sentiment.
- Record evidence spans for aspect-level decisions.
- Pilot the guideline and schema.
- Annotate, review and validate the records.
- Produce a documented JSONL export and a short project report.

### 5.2 Out of scope

- Collecting real customer messages.
- Identifying or inferring the identity of a writer.
- Inferring protected or sensitive traits.
- Determining whether a complaint is factually true.
- Predicting customer churn or making decisions about real people.
- Training or deploying a production model.
- Publishing client or third-party confidential information.

Explicit exclusions prevent a small annotation project from quietly becoming an unrelated analytics or profiling project.

### 5.3 Assumptions, constraints and dependencies

These terms are not interchangeable.

- **Assumption:** something treated as true for planning, but not yet confirmed.
- **Constraint:** a fixed boundary the project must operate within.
- **Dependency:** something the project needs from another activity, person, system or decision.
- **Risk:** an uncertain event that could affect objectives.
- **Issue:** a problem that has already occurred.

Example:

| Type | Example | How to manage it |
|---|---|---|
| Assumption | 60 synthetic records can be prepared without external data | Validate during dataset preparation |
| Constraint | The project has one learner and a limited study schedule | Set a realistic work-in-progress limit |
| Dependency | The taxonomy must be approved before the pilot | Add a milestone and owner |
| Risk | Mixed sentiment may be interpreted inconsistently | Pilot edge cases and revise guidance |
| Issue | The export contains duplicate IDs | Log, correct and revalidate |

## 6. Define deliverables and acceptance criteria

A deliverable is a tangible output. An acceptance criterion describes the condition that output must satisfy.

| Deliverable | Example acceptance criteria |
|---|---|
| Project requirements specification | Requirements have IDs, priorities and verification methods |
| Synthetic dataset | 60 records, unique IDs, documented synthetic origin |
| Annotation guideline | Defines labels, units, edge cases, evidence and escalation |
| Annotation schema | Required fields, types, allowed values and version are specified |
| Annotated dataset | Required labels and evidence fields are populated according to the rules |
| QA and validation report | Checks performed, findings, corrections and limitations are documented |
| Final package | Files match the manifest and can be opened and validated |

Acceptance criteria should be observable. “The guideline is clear” is not enough. A stronger criterion is: “The guideline defines every approved label, provides inclusion and exclusion rules, and includes worked examples for mixed sentiment and insufficient evidence.”

### 6.1 Definition of done

The definition of done is the shared checklist that prevents a team from declaring completion while important work remains.

For this project, completion requires:
1. All 60 approved synthetic records are accounted for.
2. Every record has a unique ID.
3. Required annotation fields conform to the schema.
4. Ambiguous cases have a documented disposition.
5. Validation has been run and failures resolved or explicitly accepted.
6. The planned review has been completed and recorded.
7. The final export matches the manifest.
8. The README explains purpose, data origin, methods and limitations.
9. No restricted or personal data is present in the public package.
10. The project owner has reviewed and signed off the delivery.

## 7. Break the work into manageable packages

A work breakdown structure (WBS) divides the project into smaller, manageable pieces. It is organised around deliverables or phases, not simply a list of people.

A work package should be small enough to estimate, assign, track and verify.

### 7.1 Example work breakdown structure

| WBS | Work package | Output |
|---|---|---|
| 1.0 | Project initiation | Approved charter and scope |
| 1.1 | Confirm intended use and stakeholders | Stakeholder notes |
| 1.2 | Confirm requirements and acceptance | PRS and acceptance matrix |
| 2.0 | Data preparation | Source dataset and manifest |
| 2.1 | Generate synthetic records | 60-record source file |
| 2.2 | Profile and inspect records | Dataset profile |
| 2.3 | Confirm IDs and exclusions | Clean source manifest |
| 3.0 | Annotation design | Guideline, taxonomy and schema |
| 3.1 | Define topics and aspects | Taxonomy |
| 3.2 | Define sentiment and evidence rules | Guideline |
| 3.3 | Define output structure | Schema and examples |
| 4.0 | Pilot and calibration | Pilot findings and revised rules |
| 4.1 | Annotate pilot subset | Pilot annotations |
| 4.2 | Review disagreements | Decision log |
| 4.3 | Freeze initial release | Versioned guideline and schema |
| 5.0 | Main annotation | Annotated dataset |
| 5.1 | Annotate assigned records | Completed annotation batches |
| 5.2 | Review flagged records | Review dispositions |
| 6.0 | Quality and validation | QA evidence |
| 6.1 | Run automated checks | Validation results |
| 6.2 | Conduct human review | Review report |
| 6.3 | Resolve and retest defects | Corrected release candidate |
| 7.0 | Packaging and handoff | Final delivery package |
| 7.1 | Prepare documentation | README and data dictionary |
| 7.2 | Prepare manifest and report | Manifest and final report |
| 7.3 | Sign off and archive | Acceptance record |

The WBS can be expanded when the project is larger. Avoid breaking work into meaningless micro-tasks that cost more to manage than to complete.

### 7.2 Sequence the work

Some activities can run in parallel, while others must wait for earlier outputs.

For example:
- Requirements clarification precedes taxonomy design.
- Taxonomy and schema design precede the pilot.
- Pilot findings precede the guideline freeze.
- Main annotation follows the approved pilot rules.
- Final QA follows annotation, although automated checks can run continuously.
- Packaging follows resolution of release-blocking defects.

A dependency map makes these relationships visible. A schedule that ignores dependencies may show an attractive completion date that cannot be achieved.

## 8. Assign roles and decision rights with RACI

RACI is a responsibility-assignment model:

- **Responsible (R):** performs the work.
- **Accountable (A):** owns the outcome and approves completion.
- **Consulted (C):** provides input before a decision.
- **Informed (I):** receives updates after or during the decision.

A task should normally have one clearly identified accountable role. Several people may be responsible for doing the work. Consulted stakeholders participate in two-way communication; informed stakeholders receive updates.

### 8.1 Example RACI matrix

Roles:
- Sponsor (SP)
- Project lead (PL)
- Annotator (AN)
- Reviewer (RV)
- Data/security adviser (DS)

| Activity | SP | PL | AN | RV | DS |
|---|---|---|---|---|---|
| Confirm project purpose | A | R | I | I | C |
| Approve requirements | A | R | C | C | C |
| Define taxonomy and guideline | I | A/R | C | C | I |
| Prepare synthetic dataset | I | A | R | C | C |
| Complete annotations | I | A | R | C | I |
| Review sample | I | A | C | R | I |
| Resolve label-rule disagreement | I | A/R | C | C | I |
| Approve privacy and release checks | I | R | I | I | A |
| Accept final delivery | A | R | I | C | C |

In a solo portfolio project, one person may occupy several roles. Record the roles separately anyway. Where possible, use an independent reviewer for a sample, because reviewing one's own work can hide systematic errors.

### 8.2 Decision rights

Clarify who can:
- Approve a taxonomy or guideline change.
- Resolve an annotation disagreement.
- Pause work because of a privacy or security concern.
- Accept a deliverable.
- Approve additional scope, time or cost.
- Authorise publication.

An annotator should not independently redefine a client taxonomy merely because a different label seems more intuitive. Record the uncertainty and follow the agreed escalation route.

## 9. Estimate effort and capacity

A schedule is only credible when it reflects the work that can actually be completed.

### 9.1 Separate effort from duration

- **Effort** is the amount of labour required, often measured in person-hours.
- **Duration** is the elapsed calendar or working time needed to complete the activity.

A task estimated at six person-hours may take one person most of a working day, or three people two hours each if it can be safely divided and coordinated. Coordination and review overhead still matter.

### 9.2 Estimate from a pilot

Avoid estimating annotation throughput from optimism. Run a representative pilot.

Suppose a pilot suggests that one record takes an average of 4 minutes to annotate, excluding review and setup.

For 60 records:

- Annotation effort = 60 × 4 minutes = 240 minutes = 4 hours.
- If each record also requires an average of 1 minute of review, review effort = 60 minutes = 1 hour.
- Dataset preparation, requirements, guideline design, pilot calibration, validation and packaging require additional time.

The four-hour annotation estimate is not a four-hour project estimate.

The pilot average is only an estimate. Record variation, difficult cases, interruptions, tool friction and rework.

### 9.3 Capacity planning

Capacity is the amount of effort a person or team can realistically provide during a period.

If one learner has 90 minutes available on each of four evenings, nominal weekly capacity is six hours. Actual productive capacity may be lower after meetings, context switching and unexpected interruptions.

A practical plan:
1. Identify available working periods.
2. Reserve time for review, documentation and administration.
3. Estimate work using pilot evidence.
4. Compare effort with available capacity.
5. Add a reasonable contingency.
6. Re-plan when assumptions change.

Do not fill every available hour. A plan with no buffer is fragile.

### 9.4 Throughput and quality

Throughput measures work completed per unit of time, such as records per hour. It is useful for capacity planning but can create harmful incentives if treated as the only performance measure.

Track quality alongside throughput:
- Records completed.
- Records returned for correction.
- Defect categories.
- Review findings.
- Escalations.
- Rework time.

If speed rises while error rates also rise, the workflow may be optimising the wrong thing.

## 10. Build a realistic schedule

A project schedule translates work packages and dependencies into dates or time periods.

### 10.1 Milestones

Milestones are significant checkpoints, not ordinary tasks.

Example milestones:
- M1 — Requirements and scope approved.
- M2 — Dataset and provenance record ready.
- M3 — Taxonomy, guideline and schema approved.
- M4 — Pilot reviewed and rules frozen.
- M5 — Main annotation complete.
- M6 — QA and validation complete.
- M7 — Final package accepted.

Each milestone should have a clear completion condition.

### 10.2 Critical path and buffers

The critical path is the longest chain of dependent activities that determines the earliest possible project completion. Delays to critical-path activities generally delay the whole project unless the plan is changed.

For a small annotation project, the critical sequence may be:
requirements → taxonomy/schema → pilot → guideline revision → main annotation → final QA → acceptance.

Some documentation and source preparation can occur in parallel, provided they do not rely on unsettled decisions.

A buffer is reserved time for uncertainty. It is not permission to delay work unnecessarily. Use it for plausible rework, access delays or difficult cases.

### 10.3 Example schedule

| Phase | Planned effort | Exit condition |
|---|---:|---|
| Requirements and scope | 2.0 hours | PRS and acceptance criteria reviewed |
| Synthetic data preparation | 1.5 hours | 60 records and manifest checked |
| Taxonomy, guideline and schema | 3.0 hours | Version 1.0 ready for pilot |
| Pilot and calibration | 2.0 hours | Pilot issues resolved or documented |
| Main annotation | 4.0 hours | All records annotated |
| QA and validation | 2.5 hours | Release-blocking defects resolved |
| Documentation and packaging | 2.0 hours | Delivery package complete |
| Contingency reserve | 1.5 hours | Used only when needed and recorded |
| **Total planning allowance** | **18.5 hours** | **Acceptance and handoff** |

These are illustrative planning estimates, not universal productivity standards. Replace them with evidence from the actual pilot and available capacity.

## 11. Annotation-specific requirements

A generic project plan is not sufficient. Annotation projects need explicit requirements for the data, labels, evidence and annotation workflow.

### 11.1 Data requirements

Specify:
- Modality and file types.
- Expected record count and unit of analysis.
- Required identifiers and metadata.
- Language or locale, where relevant.
- Inclusion and exclusion rules.
- Duplicate handling.
- Missing or corrupted record handling.
- Data provenance and permission basis.
- Retention and deletion expectations.
- Dataset partitioning, if relevant.

For the running example, the unit is one synthetic feedback comment. A comment may contain several aspects, but the primary topic is assigned once according to the project rule.

### 11.2 Taxonomy requirements

Define:
- Label names and stable identifiers.
- Definitions and decision boundaries.
- Inclusion and exclusion rules.
- Whether labels are single-label or multi-label.
- Parent-child relationships.
- Mutually exclusive and overlapping categories.
- Unknown, not-applicable and insufficient-evidence handling.
- Examples and counterexamples.
- Version and change history.

A label list without definitions is not a complete taxonomy.

### 11.3 Granularity requirements

Granularity specifies the level at which an annotation is made.

Examples:
- Document-level topic.
- Sentence-level intent.
- Token-level named entity.
- Aspect-level sentiment.
- Frame-level object detection.
- Time-bounded audio event.

Granularity affects workload, schema design and consistency. Two annotators cannot be expected to agree if one labels the whole comment and another labels every clause, unless the guideline explicitly permits both.

### 11.4 Schema and metadata requirements

Specify:
- Required and optional fields.
- Data types and allowed values.
- Null handling.
- Identifier rules.
- Evidence representation.
- Confidence or uncertainty fields, if required.
- Annotator and reviewer metadata.
- Timestamps and version fields.
- Export format and encoding.

Example record shape:

~~~json
{
  "record_id": "SFB-001",
  "primary_topic": "delivery",
  "aspects": [
    {
      "aspect": "arrival_time",
      "sentiment": "negative",
      "evidence": "arrived two hours late"
    }
  ],
  "review_status": "approved",
  "guideline_version": "1.0"
}
~~~

This is an illustrative structure. The project must define whether a record can contain multiple aspects, how spans are represented, and which fields are mandatory. The example does not contain real customer data.

### 11.5 Edge cases

Requirements should state how to handle:
- Mixed sentiment.
- Sarcasm or figurative language.
- Multiple topics.
- No identifiable aspect.
- Insufficient context.
- Contradictory statements.
- Typos and non-standard language.
- Unsupported inference.
- Duplicate or empty records.

If a case is not covered, annotators should use the agreed uncertainty or escalation mechanism rather than invent a rule.

## 12. Guidelines, schema and version control

Guidelines and schemas are controlled project artefacts. Changing them after annotation has begun can change the meaning of existing labels.

### 12.1 Versioning practice

Use a clear version such as 1.0, 1.1 or 2.0, and record:
- Version number.
- Date.
- Author or approver role.
- Summary of changes.
- Reason for change.
- Affected labels or fields.
- Whether previous records need re-review.

A major version may represent an incompatible change; a minor version may add clarification or compatible fields. Define the project's own versioning policy and apply it consistently.

### 12.2 Freeze points

A freeze point is a controlled moment when a version is approved for a phase.

For example:
- Draft 0.1 for internal design.
- Version 0.9 for pilot.
- Version 1.0 approved for main annotation.
- Version 1.1 for a documented clarification, if compatible.

A freeze does not mean the rules can never change. It means changes must be deliberate, recorded and assessed for impact.

### 12.3 Rework impact

When a rule changes, ask:
1. Which records were annotated under the old rule?
2. Which labels or fields are affected?
3. Is the change clarifying or redefining the task?
4. Must all affected records be re-annotated?
5. Who approves the revised output?
6. How will the final report explain the version history?

## 13. Tools, infrastructure and access requirements

Select tools based on task requirements, not brand familiarity.

Document:
- Annotation platform or agreed file-based workflow.
- Supported input and export formats.
- Schema validation method.
- Version control location.
- Storage and backup arrangements.
- Access roles and permission levels.
- Device and connectivity needs.
- Audit logging and activity history, where available.
- Export ownership and portability.
- Recovery process if a tool becomes unavailable.

### 13.1 Access control

Apply least privilege: each person should receive only the access needed for their role.

For a synthetic portfolio project:
- Keep the repository free of credentials and access tokens.
- Use public examples only when the content is safe to publish.
- Do not upload private data to a tool merely because it is convenient.
- Review repository history before publishing, because removing a file from the latest version does not necessarily remove it from history.
- Separate working files from approved release artefacts.

### 13.2 Tool failure and fallback

A fallback plan may specify:
- Which local file format is acceptable.
- How work is backed up.
- How duplicate edits are prevented.
- How changes are reconciled after service recovery.
- Who decides whether work should pause.

A fallback must preserve the same schema, access protections and auditability. A spreadsheet is not automatically a safe substitute for a controlled platform.

## 14. Quality planning and acceptance

Quality should be designed into the plan, not added after all annotation is complete.

### 14.1 Quality gates

A quality gate is a checkpoint that must be passed before work proceeds or a deliverable is accepted.

| Gate | Check | Decision |
|---|---|---|
| G1 — Requirements | Scope, labels and acceptance criteria are clear | Approve design or clarify |
| G2 — Data readiness | Sources, IDs, exclusions and permissions are checked | Release dataset for pilot |
| G3 — Pilot | Rules work on representative examples | Revise or freeze guideline |
| G4 — Production | Required annotations are present | Continue, correct or escalate |
| G5 — Validation | Structural and semantic checks are complete | Accept candidate or return defects |
| G6 — Release | QA, documentation and security checks pass | Approve handoff |

### 14.2 Automated and human checks

Automated checks are useful for:
- Required fields.
- Data types.
- Allowed labels.
- Unique identifiers.
- Valid JSON or JSONL.
- Evidence-span boundaries.
- Referential integrity.
- Missing or duplicate records.

Human review is needed for:
- Whether the label fits the guideline.
- Whether the evidence supports the interpretation.
- Whether ambiguity was handled correctly.
- Whether the taxonomy is adequate.
- Whether the output is useful for its intended purpose.

Passing a schema validator does not prove semantic correctness.

### 14.3 Sampling and review

The project plan should specify:
- What will be reviewed.
- How records will be selected.
- Whether review is independent.
- How disagreements are recorded.
- Who adjudicates.
- What happens when recurring defects appear.
- Whether a defect triggers broader re-review.

A small portfolio project may review all records if feasible. A larger project may use risk-based or statistically informed sampling. State the method and its limitations; do not present a convenience sample as a guarantee of overall accuracy.

### 14.4 Acceptance and sign-off

Acceptance should be based on the agreed criteria, not on whether the project feels finished.

Record:
- Deliverable and version.
- Criteria checked.
- Evidence reviewed.
- Exceptions or accepted limitations.
- Person or role approving.
- Date and decision.
- Outstanding actions, if any.

A sign-off is not a claim that the dataset is perfect. It confirms that the defined acceptance conditions have been met or that specific exceptions have been transparently accepted by the authorised decision-maker.

## 15. Communication and reporting plan

A communication plan states who needs which information, how often, in what format and from whom.

| Communication | Audience | Frequency or trigger | Format |
|---|---|---|---|
| Project kickoff | All project roles | Start | Brief or meeting |
| Progress update | Sponsor and project lead | Agreed weekly or milestone cadence | Short status report |
| Annotation clarification | Annotators and lead | When ambiguity occurs | Decision log or approved channel |
| Risk escalation | Accountable owner | When trigger is reached | Risk/issue record |
| QA findings | Lead and annotators | At review checkpoints | QA report |
| Change request | Sponsor and affected roles | Before changed work begins | Change request |
| Final handoff | Sponsor and intended users | At completion | Delivery package and acceptance record |

A useful status update reports:
- Work completed during the period.
- Work planned next.
- Milestone status.
- Quality or validation findings.
- Risks, issues and dependencies.
- Decisions required.
- Changes to forecast or scope.

Do not hide delays until the deadline. Early, factual communication gives stakeholders more options.

## 16. Risk, issue, assumption and dependency management

Keep separate registers or clearly separated categories.

### 16.1 Example risk register

| ID | Risk | Likelihood | Impact | Response | Owner |
|---|---|---|---|---|---|
| R-01 | Mixed sentiment creates inconsistent labels | Medium | Medium | Include pilot examples and adjudication rules | Project lead |
| R-02 | Scope expands beyond 60 records | Medium | Medium | Use change control and protect the baseline | Project lead |
| R-03 | Evidence spans are recorded inconsistently | Medium | High | Define span convention and run validation | Annotation lead |
| R-04 | A public package accidentally includes non-synthetic data | Low | High | Source review and release checklist | Data steward |
| R-05 | Tool outage delays work | Low | Medium | Maintain versioned local backup and fallback procedure | Project lead |
| R-06 | Schedule underestimates review and rework | Medium | Medium | Use pilot estimates and contingency | Project lead |

Likelihood and impact scales should be defined for the project. A risk score can help prioritise, but it should not conceal a high-consequence issue behind arithmetic.

### 16.2 Triggers and responses

A risk entry is more useful when it identifies a trigger.

Example:
- Risk: repeated disagreement on mixed sentiment.
- Trigger: the same edge case causes two or more unresolved disagreements during the pilot.
- Response: pause main annotation, clarify the rule, update examples and recheck pilot records.
- Owner: project lead.

### 16.3 Issue management

An issue is already happening. Record:
- What happened.
- When it was detected.
- Which records or deliverables are affected.
- Severity and immediate containment.
- Owner and target resolution.
- Root cause, where appropriate.
- Verification after correction.

Do not quietly edit outputs without recording a material defect and its resolution.

## 17. Change control and scope management

A change request is a proposal to alter an approved requirement, deliverable, timeline, resource, quality target or scope boundary.

### 17.1 Change-control steps

1. Describe the requested change.
2. Record who requested it and why.
3. Identify affected requirements and deliverables.
4. Assess effects on effort, schedule, quality, risks, permissions and dependencies.
5. Identify options, including deferral or rejection.
6. Obtain approval from the authorised decision-maker.
7. Update the baseline documents and version history.
8. Communicate the decision.
9. Verify that implementation matches the approved change.

Do not start extra work on the assumption that approval will arrive later.

### 17.2 Example

A stakeholder asks to add a new “staff attitude” label to the 60-record project.

Before accepting:
- Is this within the original intended use?
- Does the taxonomy define the label objectively?
- Can annotators identify it from text without inferring personality?
- Does it overlap with existing service-interaction labels?
- Will the guideline, schema and validation rules change?
- Must the pilot be repeated?
- How much rework and schedule impact will result?

The request may be accepted, deferred or rejected. The important point is that the decision is explicit and traceable.

## 18. Requirements traceability

A requirements traceability matrix (RTM) connects each requirement to its design, implementation and verification evidence.

It helps answer:
- Has every requirement been addressed?
- Which deliverable satisfies it?
- How will it be tested?
- Where is the evidence?
- Has a change left a requirement untested?

### 18.1 Example traceability matrix

| Requirement ID | Requirement summary | Design / work package | Verification | Evidence |
|---|---|---|---|---|
| DATA-001 | 60 synthetic records | WBS 2.1 | Count and source review | Dataset manifest |
| DATA-002 | Unique IDs | WBS 2.2 | Uniqueness test | Validation output |
| ANN-001 | One primary topic | WBS 3.1 and 5.0 | Allowed-value and cardinality checks | Annotated JSONL |
| ANN-003 | Evidence matches source | WBS 3.2 and 6.1 | Substring validation | Validation report |
| QA-001 | Pilot reviewed | WBS 4.0 | Inspect review record | Pilot decision log |
| SEC-001 | Public package is synthetic only | WBS 7.0 | Release review | Release checklist |
| DEL-001 | Required files delivered | WBS 7.1–7.3 | Manifest comparison | Handoff manifest |

A requirement without verification evidence is not yet demonstrated. A test without a linked requirement may be unnecessary or may reveal an unrecorded expectation that should be formalised.

## 19. Worked example — the 60-record service-feedback project

This section brings the planning concepts together.

### 19.1 Project objective

Produce a documented, validated annotation dataset containing 60 synthetic service-feedback comments. Each record receives one primary topic and any supported aspect-level sentiment annotations with evidence spans.

### 19.2 Planning baseline

| Area | Baseline |
|---|---|
| Purpose | Demonstrate a complete, responsible text annotation workflow |
| Dataset | 60 synthetic comments |
| Unit | One comment per record |
| Primary topic | One approved label per record |
| Aspect sentiment | Zero or more supported aspect annotations |
| Evidence | Exact text span for each aspect sentiment |
| Outputs | PRS, taxonomy, guideline, schema, JSONL, QA report, README and manifest |
| Quality approach | Pilot, review, automated validation and documented adjudication |
| Data responsibility | Synthetic records only; no real customer data |
| Publication | Public portfolio package after release review |
| Exclusions | Identity inference, sensitive-trait inference, factual verification and production deployment |

### 19.3 Sample milestones

| Milestone | Exit evidence |
|---|---|
| M1 Requirements approved | PRS, scope and acceptance matrix |
| M2 Data ready | 60 records, unique IDs and manifest |
| M3 Annotation design ready | Taxonomy, guideline and schema version |
| M4 Pilot complete | Pilot review and decision log |
| M5 Annotation complete | 60 records accounted for |
| M6 Quality complete | Validation and QA reports |
| M7 Delivery accepted | README, manifest and sign-off |

### 19.4 Example day-by-day plan

This is an illustrative sequence for a learner with a few focused work sessions. Adapt it to actual availability.

| Session | Focus | Expected output |
|---|---|---|
| 1 | Confirm requirements and scope | Approved planning baseline |
| 2 | Prepare synthetic data | Dataset and manifest |
| 3 | Define taxonomy, guideline and schema | Version 0.9 design pack |
| 4 | Pilot and calibrate | Pilot log and version 1.0 |
| 5–6 | Main annotation | Annotated records |
| 7 | Review and validation | QA findings and corrected candidate |
| 8 | Documentation and handoff | Final project package |

The schedule is a sequence, not a promise that every phase fits into one session. Use actual pilot effort and available capacity to revise it.

### 19.5 Example delivery decision

The project is ready for acceptance only when the final records, validation results, review findings and documentation agree. If 60 records are present but several evidence spans do not match the source, the dataset is not ready merely because the file opens. If a defect is accepted as a documented limitation, the authorised reviewer must record that decision and its implications.

## 20. Practical labs

These labs are for later completion in GeekHub Skills Lab. Reading them now is enough; you do not need to complete them before continuing through the course.

### Lab 1 — Stakeholder discovery

**Tasks**
1. Identify at least four stakeholder roles for a proposed annotation project.
2. Write five neutral questions that clarify intended use and output expectations.
3. Select two elicitation methods and explain why they fit.
4. Record assumptions and unresolved questions.

**Deliverable:** stakeholder register and elicitation notes.

**Success criteria:** needs are separated from assumptions, questions are neutral, and unresolved decisions remain visible.

### Lab 2 — Requirements specification

**Tasks**
1. Write at least ten requirements for the 60-record project.
2. Include functional and non-functional requirements.
3. Assign unique IDs and priorities.
4. Add a verification method to every requirement.
5. Rewrite vague requirements as testable statements.

**Deliverable:** project requirements specification and requirements register.

**Success criteria:** each requirement is clear, necessary, traceable and verifiable.

### Lab 3 — Scope baseline and acceptance criteria

**Tasks**
1. Write the project objective.
2. Define in-scope and out-of-scope work.
3. List assumptions, constraints and dependencies separately.
4. Define at least six deliverables.
5. Write measurable acceptance criteria and a definition of done.

**Deliverable:** scope statement and acceptance matrix.

**Success criteria:** boundaries are explicit and completion can be independently checked.

### Lab 4 — Work breakdown and sequencing

**Tasks**
1. Create a WBS with at least three levels where useful.
2. Identify work packages and their outputs.
3. Map dependencies between work packages.
4. Identify milestones and exit conditions.
5. Mark tasks that can safely run in parallel.

**Deliverable:** WBS and dependency map.

**Success criteria:** the plan covers the full lifecycle and does not schedule dependent work prematurely.

### Lab 5 — RACI and decision rights

**Tasks**
1. Identify project roles.
2. Create a RACI matrix for at least eight activities.
3. Ensure each activity has one accountable role.
4. Identify decisions requiring sponsor or specialist approval.
5. Explain how the model changes for a solo project.

**Deliverable:** RACI matrix and decision-rights note.

**Success criteria:** responsibility, accountability, consultation and information flows are distinguishable.

### Lab 6 — Capacity and schedule estimate

**Tasks**
1. Create a pilot estimate for annotation time.
2. Calculate effort for the full dataset.
3. Add preparation, review, validation, documentation and contingency.
4. Compare effort with realistic available capacity.
5. Create milestones and a schedule with dependencies.

**Deliverable:** effort estimate and project schedule.

**Success criteria:** assumptions are explicit and the schedule includes quality and delivery work, not annotation alone.

### Lab 7 — Quality, risk and communication plan

**Tasks**
1. Define at least four quality gates.
2. Specify automated and human review activities.
3. Create a risk register with owners, triggers and responses.
4. Create a communication plan.
5. Define the acceptance and escalation process.

**Deliverable:** quality plan, risk register and communication plan.

**Success criteria:** the project has preventive controls, review evidence and clear escalation routes.

### Lab 8 — Traceability and change control

**Tasks**
1. Build an RTM linking requirements to deliverables and tests.
2. Create a sample change request to add a new annotation label.
3. Assess its impact on scope, schedule, schema, guideline and QA.
4. Record an approve, defer or reject decision with rationale.
5. Update the relevant baseline versions.

**Deliverable:** RTM and completed change request.

**Success criteria:** requirements can be traced to evidence and changes are assessed before implementation.

## 21. Knowledge check

Choose the best answer. Explanations follow the questions.

### Questions

**1. What is the primary purpose of a project requirements specification?**

A. To advertise the project.  
B. To describe what the project and its outputs must satisfy.  
C. To replace the project schedule.  
D. To record only the final results.

**2. Which statement is a functional requirement?**

A. The project must use authorised access controls.  
B. The final package should be reproducible.  
C. Each record must have one approved primary topic label.  
D. The project should be easy to understand.

**3. Which is the strongest testable requirement?**

A. The dataset must be excellent.  
B. The annotation must be professional.  
C. Every record must have a unique ID and one primary topic from the approved label set.  
D. The team should work quickly.

**4. What is an assumption?**

A. A confirmed problem that has already occurred.  
B. A condition treated as true for planning but not yet confirmed.  
C. A fixed legal boundary.  
D. A task that must happen first.

**5. What does the A in RACI represent?**

A. Annotator.  
B. Approver only, regardless of context.  
C. Accountable.  
D. Assistant.

**6. Why should a work breakdown structure be created?**

A. To divide project work into manageable packages and outputs.  
B. To replace requirements.  
C. To guarantee that no risks occur.  
D. To list only the names of team members.

**7. What is the difference between effort and duration?**

A. They are always identical.  
B. Effort is labour required; duration is elapsed time.  
C. Duration is labour required; effort is elapsed time.  
D. Effort applies only to large projects.

**8. Why is a pilot useful for estimating annotation work?**

A. It guarantees that every record will take the same time.  
B. It provides evidence about task complexity, throughput and likely rework.  
C. It removes the need for quality assurance.  
D. It proves the taxonomy is perfect.

**9. What should happen when an annotation guideline changes after production begins?**

A. Annotators should silently apply the new rule.  
B. The old version should be deleted.  
C. The change should be assessed, approved, versioned and its impact on existing records evaluated.  
D. The project should ignore the change.

**10. Which statement about quality gates is correct?**

A. They are checkpoints with defined conditions for proceeding or accepting work.  
B. They are informal motivational messages.  
C. They replace all human review.  
D. They are only needed at project closure.

**11. What does a requirements traceability matrix connect?**

A. Team members to their salaries.  
B. Requirements to design, deliverables, verification and evidence.  
C. Risks to unrelated projects.  
D. Meeting dates to holidays.

**12. Which is an issue rather than a risk?**

A. The annotation platform may become unavailable next week.  
B. Mixed sentiment could cause disagreement.  
C. The export currently contains duplicate record IDs.  
D. The project may need more review time.

**13. What is the best response to a request that expands the approved annotation scope?**

A. Begin immediately and ask for approval later.  
B. Assess impact and obtain an authorised decision before changing the baseline.  
C. Ignore all stakeholder requests.  
D. Add the work without changing the schedule.

**14. Why is automated validation not sufficient on its own?**

A. Automated checks can never inspect structured data.  
B. It may verify structure and allowed values but cannot establish every semantic judgement.  
C. Human review is always unnecessary.  
D. Valid JSON is automatically correct annotation.

**15. What is the most important purpose of a communication plan?**

A. To increase the number of meetings.  
B. To define who needs what information, when, how and from whom.  
C. To prevent stakeholders from asking questions.  
D. To replace the risk register.

### Answer key and explanations

1. **B — The PRS defines what must be satisfied.** It translates stakeholder needs into requirements that can be designed and verified.

2. **C — It describes a required output behaviour.** The other examples describe quality or operational characteristics.

3. **C — It is observable and testable.** It identifies a unique ID and a constrained label set.

4. **B — An assumption is unconfirmed but used for planning.** It should be validated or monitored rather than silently treated as fact.

5. **C — Accountable.** The accountable role owns the outcome; responsible roles perform the work.

6. **A — The WBS organises the work.** It helps estimate, assign, sequence and monitor deliverables.

7. **B — Effort is labour; duration is elapsed time.** Several people may contribute effort within a shorter duration, subject to coordination and task dependencies.

8. **B — A pilot supplies real planning evidence.** It reveals complexity, timing, unclear rules and potential rework.

9. **C — Changes require controlled assessment.** Versioning and impact analysis protect consistency and make rework visible.

10. **A — A quality gate is a defined checkpoint.** It prevents work from advancing when mandatory conditions have not been met.

11. **B — Traceability links requirements to evidence.** It helps identify missing implementation or verification.

12. **C — The duplicate IDs already exist.** The other options describe uncertain future events or conditions.

13. **B — Assess and approve before changing the baseline.** This protects scope, schedule, quality and accountability.

14. **B — Structural validity is not semantic correctness.** Human judgement is still required for meaning, evidence and ambiguous cases.

15. **B — Communication is planned information flow.** The plan reduces surprises and makes decisions and escalation more reliable.

## 22. Project planning templates

The following templates can be copied into a project folder and adapted. Replace bracketed prompts with project-specific information. Do not leave provisional assumptions looking like approved commitments.

### 22.1 Project requirements specification template

~~~markdown
# Project Requirements Specification

## Document control
- Project:
- Document owner:
- Version:
- Date:
- Status: Draft / In review / Approved
- Approver:

## 1. Purpose and intended use
- Problem:
- Intended users:
- Intended use:
- Decisions or activities supported:
- Known limitations:

## 2. Scope
### In scope
- 

### Out of scope
- 

## 3. Stakeholders
| Role | Interest / need | Decision rights | Contact route |
|---|---|---|---|

## 4. Requirements
| ID | Requirement | Rationale | Priority | Source / owner | Verification | Status |
|---|---|---|---|---|---|---|

## 5. Data requirements
- Modality and format:
- Unit of annotation:
- Dataset size:
- Languages / locale:
- Required metadata:
- Inclusion and exclusion:
- Provenance and permission:
- Retention and deletion:

## 6. Annotation requirements
- Taxonomy:
- Granularity:
- Label cardinality:
- Evidence rules:
- Uncertainty and escalation:
- Edge cases:
- Guideline version:

## 7. Technical and operational requirements
- Tooling:
- Schema:
- Export:
- Storage:
- Access roles:
- Backup and recovery:

## 8. Quality and acceptance
- Validation rules:
- Human review:
- Sampling:
- Adjudication:
- Acceptance criteria:
- Definition of done:

## 9. Assumptions, constraints and dependencies
| Type | Description | Validation / owner |
|---|---|---|

## 10. Approval
| Role | Name or identifier | Decision | Date |
|---|---|---|---|
~~~

### 22.2 Project delivery plan template

~~~markdown
# Project Delivery Plan

## 1. Project baseline
- Objective:
- Scope version:
- Requirements version:
- Target completion:
- Planning assumptions:

## 2. Deliverables
| ID | Deliverable | Owner | Due / milestone | Acceptance evidence |
|---|---|---|---|---|

## 3. Work breakdown
| WBS ID | Work package | Activities | Output | Owner | Dependency |
|---|---|---|---|---|---|

## 4. Roles and RACI
| Activity | Sponsor | Lead | Annotator | Reviewer | Data / security |
|---|---|---|---|---|---|

## 5. Effort and capacity
| Work package | Estimate | Basis / assumption | Available capacity | Buffer |
|---|---:|---|---:|---:|

## 6. Schedule and milestones
| ID | Activity / milestone | Start | Finish | Dependency | Exit condition |
|---|---|---|---|---|---|

## 7. Quality plan
| Gate | Check | Method | Owner | Evidence | Pass condition |
|---|---|---|---|---|---|

## 8. Communication
| Audience | Information | Channel | Cadence / trigger | Owner |
|---|---|---|---|---|

## 9. Risks, issues and dependencies
| ID | Type | Description | Trigger / impact | Response | Owner | Status |
|---|---|---|---|---|---|---|

## 10. Change control
- Request route:
- Impact assessment:
- Approval authority:
- Baseline update procedure:
- Communication procedure:

## 11. Handoff and acceptance
- Package contents:
- Validation evidence:
- Known limitations:
- Approver:
- Acceptance date:
~~~

### 22.3 Requirements traceability matrix template

| Requirement ID | Requirement summary | Design / WBS item | Deliverable | Verification method | Evidence location | Status |
|---|---|---|---|---|---|---|
| REQ-001 | [Requirement] | [WBS / design] | [Output] | [Test / review] | [File or record] | Not started |

### 22.4 Change request template

~~~markdown
# Change Request

- Change ID:
- Requester / role:
- Date:
- Current baseline version:

## Requested change
[Describe the proposed change.]

## Reason
[Why is the change needed?]

## Impact assessment
- Requirements:
- Scope and deliverables:
- Taxonomy / guideline / schema:
- Existing annotations and rework:
- Quality and acceptance:
- Schedule and effort:
- Data permissions / security:
- Risks and dependencies:

## Options
- Approve:
- Defer:
- Reject:
- Alternative:

## Decision
- Decision:
- Approver:
- Date:
- Rationale:

## Implementation and verification
- Updated documents:
- New versions:
- Communication:
- Verification evidence:
~~~

## 23. Planning quality checklist

### Requirements
- [ ] Intended use and users are documented.
- [ ] Stakeholders and decision rights are identified.
- [ ] Requirements are specific, necessary and testable.
- [ ] Functional and non-functional requirements are distinguished.
- [ ] Each requirement has an ID, priority and verification method.
- [ ] Open questions and assumptions are visible.

### Scope and deliverables
- [ ] In-scope and out-of-scope work are explicit.
- [ ] Constraints and dependencies are documented.
- [ ] Deliverables have measurable acceptance criteria.
- [ ] A definition of done exists.
- [ ] Changes require impact assessment and approval.

### Work and schedule
- [ ] Work is broken into manageable packages.
- [ ] Dependencies and milestones are mapped.
- [ ] Roles and accountability are clear.
- [ ] Estimates use pilot evidence where possible.
- [ ] Capacity includes review, administration and documentation.
- [ ] The schedule includes contingency.

### Annotation and quality
- [ ] Data, taxonomy, granularity and schema requirements are defined.
- [ ] Edge cases and uncertainty handling are specified.
- [ ] Guideline and schema versions are controlled.
- [ ] Quality gates and review methods are planned.
- [ ] Automated checks and human judgement are both represented.
- [ ] Acceptance evidence is traceable.

### Governance and communication
- [ ] Privacy, security, licensing and retention requirements are addressed.
- [ ] Risks, issues, assumptions and dependencies are distinguished.
- [ ] Escalation routes and owners are identified.
- [ ] Stakeholders know how progress and decisions will be communicated.
- [ ] Handoff and sign-off are planned.

## 24. Common planning failures

1. **Starting annotation before clarifying the intended use.** The result may be technically neat but irrelevant.
2. **Using vague requirements.** If no one can test a requirement, acceptance becomes subjective.
3. **Treating assumptions as facts.** Unverified assumptions can quietly become schedule and quality failures.
4. **Ignoring out-of-scope work.** Uncontrolled additions consume capacity and undermine the original objective.
5. **Estimating only annotation time.** Preparation, calibration, review, validation and packaging are real work.
6. **Assigning responsibility without authority.** People may be held accountable for decisions they cannot make.
7. **Changing guidelines informally.** This can make records from different periods incomparable.
8. **Treating valid files as valid annotations.** Syntax checks cannot settle semantic questions.
9. **Leaving acceptance until the end.** Criteria should be agreed before work begins.
10. **Communicating only when something goes wrong.** Early status reporting makes risks manageable.
11. **Publishing before a release review.** A portfolio package must be checked for data rights, privacy and accidental disclosure.
12. **Confusing completion with perfection.** A professional delivery records known limitations and accepted exceptions.

## 25. Reflection

Consider these questions as you read:

1. Which requirement in a project brief is most likely to be misunderstood?
2. What evidence would help you estimate annotation effort more accurately?
3. Which project decisions should an annotator be allowed to make independently?
4. What should happen when two stakeholders request conflicting outcomes?
5. How would you detect a change in annotation rules that requires rework?
6. Which quality checks can be automated, and which require human judgement?
7. What would make a project schedule credible rather than merely optimistic?
8. How can a solo learner preserve independent review and traceability?

## 26. Completion criteria

You have completed this lesson when you can:

1. Explain the purpose of a charter, PRS and delivery plan.
2. Identify stakeholders and elicit requirements without leading them.
3. Write testable functional and non-functional requirements.
4. Define scope, exclusions, assumptions, constraints and dependencies.
5. Create deliverables and measurable acceptance criteria.
6. Build a WBS and sequence work using dependencies and milestones.
7. Apply RACI and identify decision rights.
8. Estimate effort and capacity using pilot evidence.
9. Plan annotation-specific data, taxonomy, schema and tooling requirements.
10. Design quality gates, validation, review and acceptance.
11. Create communication and risk-management plans.
12. Explain change control and requirements traceability.
13. Complete a coherent project planning pack for the 60-record synthetic example.

## 27. Lesson summary

Professional annotation work begins before the first label is applied. A sound plan turns the project charter into requirements, deliverables, responsibilities, a realistic schedule and verifiable acceptance conditions.

Remember:

- Clarify intended use before designing labels.
- Convert expectations into testable requirements.
- Make scope and exclusions explicit.
- Break work into manageable packages.
- Assign responsibility and decision rights.
- Estimate using evidence, not optimism.
- Include quality, documentation and handoff in the schedule.
- Control guideline, schema and scope changes.
- Link every requirement to verification evidence.
- Communicate risks and decisions early.
- Treat privacy, licensing and security as project requirements, not afterthoughts.

The next lesson moves from planning into responsible dataset creation: how to build or select practice data, document provenance and permissions, prepare project assets, and package a dataset that is safe to annotate and demonstrate.

## 28. Further reading and reference points

Use current official documentation and the requirements of the specific project, platform and jurisdiction.

- **Project Management Institute — Project Management Basics:** introductory concepts for scope, planning, stakeholders and delivery. https://www.pmi.org/about/learn-about-pmi/what-is-project-management
- **NASA Systems Engineering Handbook:** useful reference for requirements development, verification, validation and traceability. https://www.nasa.gov/reference/systems-engineering-handbook/
- **W3C PROV Overview:** concepts for documenting provenance across data and activities. https://www.w3.org/TR/prov-overview/
- **W3C Web Annotation Data Model:** a model for representing annotations and their targets. https://www.w3.org/TR/annotation-model/
- **JSON Schema:** a standard vocabulary for describing and validating JSON structures. https://json-schema.org/
- **NIST Privacy Framework:** a voluntary framework for identifying and managing privacy risk. https://www.nist.gov/privacy-framework
- **NIST Cybersecurity Framework:** guidance for managing cybersecurity risk. https://www.nist.gov/cyberframework
- **Creative Commons — About CC Licences:** an overview of licence conditions and attribution. https://creativecommons.org/share-your-work/cclicenses/
- **Git documentation:** version control concepts for maintaining project history. https://git-scm.com/doc

These references support further study; they do not replace a project's actual contract, licence, organisational policy or applicable law.

---

**End of Module 10, Lesson 02.**

**Next lesson: Module 10, Lesson 03 — Building Responsible Practice Datasets and Project Assets.**
