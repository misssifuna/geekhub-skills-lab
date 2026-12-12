# Module 10, Lesson 04 — Executing an End-to-End Annotation Project

## Lesson purpose

A project plan becomes valuable only when a team can execute it consistently. Professional annotation delivery requires coordinated people, controlled data access, clear work queues, repeatable task procedures, visible progress, disciplined escalation and traceable decisions.

This lesson moves the Synthetic Service Feedback Annotation project from its approved plan and prepared asset package into operational delivery. The dataset contains 60 fictional feedback records. It is a teaching scenario, not real customer data or evidence about an actual service.

We will follow the project from kickoff to operational closeout. Quality evidence, formal validation, adjudication analysis and final reporting receive deeper treatment in Lesson 05. Here, the emphasis is on running the work safely and predictably so that those quality activities can happen.

For now, read the material and templates. The practical labs are for later work in GeekHub Skills Lab.

## Learning objectives

By the end of this lesson, you should be able to:

1. Convert an approved project plan into an executable operational workflow.
2. Conduct a project kickoff and confirm roles, access, responsibilities and communication rules.
3. Design manageable batches, work queues and task assignments.
4. Apply a repeatable annotation procedure while preserving evidence and traceability.
5. Run a pilot and use feedback to improve execution without uncontrolled guideline changes.
6. Monitor throughput, work in progress, blockers, ageing tasks and capacity.
7. Handle ambiguity, missing information, out-of-scope records and technical failures.
8. Escalate issues to the correct person with sufficient evidence.
9. Coordinate rework, corrections, version changes and handoffs.
10. Protect data and systems throughout operational delivery.
11. Communicate progress honestly to stakeholders.
12. Close an execution cycle with a complete operational record.

## 1. From project plan to operational delivery

A plan describes what should happen. An operational workflow defines how work moves from one controlled state to another.

A professional project should not rely on informal messages such as “start annotating these files” or “send me what you finish”. Every participant needs to know:

- What work is authorised.
- Which data version is in scope.
- Which guideline and schema versions apply.
- Which tasks they own.
- What counts as a completed submission.
- Where work is recorded.
- What to do when something is unclear.
- Who can approve a change.
- How progress and incidents are reported.
- What must be handed over at the end.

Execution is the controlled conversion of project inputs into documented outputs.

### 1.1 The execution lifecycle

A useful high-level lifecycle is:

1. **Authorise:** confirm that scope, resources, permissions and acceptance expectations are approved.
2. **Kick off:** brief the team and confirm roles, access, workflow and communication.
3. **Prepare:** configure work queues, task records, assignment rules and tracking.
4. **Pilot:** execute a small representative batch and surface operational issues.
5. **Stabilise:** resolve approved pilot findings and publish controlled instructions.
6. **Produce:** process the remaining batches with routine monitoring.
7. **Review and resolve:** route blocked, disputed or returned tasks to the correct workflow.
8. **Reconcile:** account for every record and task state.
9. **Hand off:** transfer outputs, logs, unresolved items and operational notes.
10. **Close:** record completion, revoke temporary access where appropriate and preserve the project history.

The lifecycle is not always perfectly linear. A pilot may reveal that a task design is unworkable. A security incident may pause production. A new requirement may require formal change approval. The important principle is that movement between stages is deliberate and recorded.

### 1.2 Inputs and outputs

| Execution inputs | Operational outputs |
|---|---|
| Approved project charter and plan | Task and batch register |
| Dataset and source manifest | Assignment and activity records |
| Current annotation guideline | Submitted annotation records |
| Taxonomy and schema | Blocker and escalation log |
| Acceptance criteria | Rework and correction records |
| Access and security rules | Status updates and handoff notes |
| Team roles and capacity | Reconciled delivery package |

Do not treat a chat message, spreadsheet or platform status as the only source of truth unless the project explicitly designates it as such. Identify the authoritative record for each type of information.

## 2. Project kickoff and operational readiness

The kickoff aligns the people who will perform, supervise, review or receive the work. It should be short enough to remain focused and complete enough to prevent avoidable confusion.

### 2.1 Kickoff agenda

A practical agenda includes:

1. Project purpose and intended use.
2. Scope, exclusions and deliverables.
3. Dataset identity, version and permitted use.
4. Annotation task and unit of work.
5. Guideline, taxonomy and schema versions.
6. Roles, responsibilities and decision authority.
7. Work allocation and expected availability.
8. Platform or tool access.
9. Security, privacy and confidentiality requirements.
10. Task statuses and escalation routes.
11. Communication channels and reporting cadence.
12. Pilot batch, timeline and immediate next actions.

The facilitator should record decisions, owners and due dates. A meeting is not operationally complete merely because participants attended.

### 2.2 Confirm role clarity

Roles may be combined in a small project, but responsibilities should remain explicit.

| Role | Main responsibility | Typical authority |
|---|---|---|
| Project lead | Delivery coordination, scope, resources and stakeholder communication | Coordinates work; seeks approval for scope changes |
| Annotation lead | Daily task guidance, allocation and operational questions | Clarifies approved instructions; escalates policy questions |
| Annotator | Performs assigned annotation and records uncertainty | Labels within the approved guideline |
| Reviewer | Examines submitted work under the review process | Returns or flags work according to review rules |
| Adjudicator / subject expert | Resolves designated disagreements | Makes documented decisions within delegated authority |
| Data steward / administrator | Controls dataset versions, access and asset integrity | Manages approved access and data releases |
| Client or sponsor | Confirms business requirements and accepts deliverables | Approves changes and acceptance where contractually authorised |

One person may hold multiple roles, but a person should not silently approve their own exception if independent approval is required.

### 2.3 Responsibility and decision boundaries

Separate three kinds of decisions:

- **Execution decisions:** routine choices already covered by the plan or guideline, such as which assigned record to process next.
- **Interpretation decisions:** questions about how a rule applies to a particular record. These may need annotation-lead guidance or adjudication.
- **Change decisions:** changes to scope, labels, schema, acceptance criteria, data use or delivery commitments. These require the designated approval process.

An annotator should not create a new label because an existing category feels inconvenient. A team lead should not alter the client-approved scope through an informal team message.

### 2.4 Readiness gate

Before production starts, verify:

- [ ] Scope and deliverables are approved.
- [ ] Dataset identity and version are confirmed.
- [ ] Source permissions and use restrictions are documented.
- [ ] Guidelines and schema are versioned and accessible.
- [ ] Team roles and escalation contacts are known.
- [ ] Access is limited to authorised people.
- [ ] Work queues and task IDs are prepared.
- [ ] Status definitions and reporting cadence are published.
- [ ] Pilot criteria and pause conditions are agreed.
- [ ] A secure location exists for project records and outputs.

If a critical item fails, pause the affected activity and resolve it before production. Do not convert an unresolved permission or security question into an operational assumption.

## 3. Design the work unit, batches and queues

The work unit is the smallest item assigned and tracked as a discrete piece of work. It may be a single record, image, audio segment, video clip, conversation, document or structured task.

For the synthetic feedback project, one feedback record is one annotation task.

### 3.1 Stable task identifiers

Give every task a stable identifier that does not depend on its current position in a spreadsheet or queue.

Example:

| Task ID | Source record ID | Batch |
|---|---|---|
| SFA-001 | SYN-001 | B01 |
| SFA-002 | SYN-002 | B01 |
| SFA-003 | SYN-003 | B01 |
| SFA-021 | SYN-021 | B02 |

The task ID identifies the work item. The source record ID identifies the underlying dataset record. Keeping them distinct helps when a task is reissued, reviewed or linked to another asset.

Do not reuse an ID after deletion or reassignment. If a task is cancelled, preserve its record and mark the reason.

### 3.2 Batch design

A batch is a manageable group of tasks processed as a unit for allocation, monitoring or review.

For 60 records, a simple teaching design is:

- Pilot: 6 records.
- Production batch B01: 18 records.
- Production batch B02: 18 records.
- Production batch B03: 18 records.

The six pilot records are part of the 60-record project total. If the project instead treats the pilot as separate from production, state that explicitly and adjust the total.

Batch size should reflect:
- Task complexity and expected duration.
- Annotator availability and experience.
- Review capacity.
- Tool limitations.
- Risk and sensitivity.
- Required delivery cadence.
- How quickly problems need to be detected.

A large batch may reduce administration but delay detection of a systematic misunderstanding. Very small batches may create excessive coordination overhead. Choose a size that supports timely feedback and control.

### 3.3 Work queues

A queue is a controlled list of tasks waiting for a defined action. Common queues include:

- Ready for assignment.
- Assigned / in progress.
- Submitted for review.
- Blocked / awaiting clarification.
- Returned for correction.
- Ready for adjudication.
- Approved / complete.
- Cancelled or excluded.

A queue should have an owner, entry conditions, exit conditions and an expected next action.

### 3.4 Task state model

A simple task state model:

| State | Meaning | Permitted next movement |
|---|---|---|
| READY | Prepared and available for allocation | ASSIGNED, CANCELLED |
| ASSIGNED | Owner and due expectation recorded | IN_PROGRESS, READY |
| IN_PROGRESS | Work has started | SUBMITTED, BLOCKED |
| BLOCKED | Work cannot safely or correctly continue | IN_PROGRESS, ESCALATED, CANCELLED |
| SUBMITTED | Annotator has completed and submitted | IN_REVIEW |
| IN_REVIEW | Review is underway | APPROVED, RETURNED, ADJUDICATION |
| RETURNED | Correction is required | IN_PROGRESS, ESCALATED |
| ADJUDICATION | Designated decision is pending | IN_REVIEW, APPROVED, RETURNED |
| APPROVED | Work passed the applicable approval process | CLOSED |
| CLOSED | Operational task is complete and reconciled | No routine movement |
| CANCELLED | Task was removed from scope with a reason | No routine movement |

Adapt this model to the platform and project. Avoid creating multiple statuses that mean the same thing. Define who may move a task between states.

### 3.5 State transitions need evidence

A status should not change without a meaningful event. For example:

- READY to ASSIGNED: assignment owner and date are recorded.
- IN_PROGRESS to BLOCKED: blocker category and explanation are recorded.
- SUBMITTED to IN_REVIEW: submission timestamp and version are available.
- IN_REVIEW to RETURNED: reviewer records a reason and required correction.
- APPROVED to CLOSED: task is included in reconciliation.

A status label without an event history is weak operational evidence.

## 4. Assignment, capacity and workload management

Task allocation should be transparent, balanced and appropriate to the work. It should not be based only on who responds fastest in a chat.

### 4.1 Assignment principles

Consider:
- Availability and agreed working hours.
- Relevant task training and calibration.
- Language or modality competence where required.
- Workload already assigned.
- Conflicts of interest or independence requirements.
- Access authorisation.
- The need for independent review or double annotation.

Do not allocate sensitive work to someone who lacks required authorisation or training.

### 4.2 Capacity estimation

A simple capacity estimate is:

\[
\text{Expected capacity} =
\text{available work hours} \times
\text{planned productive proportion}
\]

Suppose an annotator has 5 available hours for the project and the team plans for 70% of that time to be available for annotation after briefings, breaks and administration.

\[
5 \times 0.70 = 3.5 \text{ productive hours}
\]

If the pilot suggests an average of 3 minutes per record, theoretical capacity is:

\[
\frac{3.5 \times 60}{3}=70 \text{ records}
\]

This is a planning estimate, not a performance quota. It excludes unusual complexity, rework, interruptions and review. Use observed pilot data to revise assumptions.

### 4.3 Throughput is not quality

Throughput measures the amount of work completed per unit of time. It does not establish that work is correct.

A high task count may hide:
- Skipped evidence.
- Rushed decisions.
- Incorrect label use.
- Incomplete fields.
- Unreported uncertainty.
- Repeated copy-paste errors.

Never reward speed in a way that encourages guessing, concealment or unsafe handling. Interpret throughput alongside review outcomes, blockers, task complexity and working conditions.

### 4.4 Work in progress

Work in progress (WIP) is the number of tasks currently being worked on but not yet completed.

Too much WIP can cause:
- Context switching.
- Forgotten tasks.
- Delayed submissions.
- Ageing queues.
- Reduced visibility of blockers.

A practical rule is to assign a manageable number of active tasks at a time, then replenish the queue as work moves forward. The appropriate WIP limit depends on task complexity and team capacity.

### 4.5 Avoid hidden overload

A team can appear on schedule while individuals carry unsustainable workloads. Monitor distribution, not only total output. Ask whether assignments are realistic, whether people can raise blockers safely and whether review capacity matches incoming submissions.

## 5. The annotation execution procedure

A consistent procedure reduces avoidable variation and creates traceable evidence.

### 5.1 Standard task sequence

For each assigned task:

1. Open the correct task using its stable ID.
2. Confirm the source record and dataset version.
3. Confirm the applicable guideline and schema versions.
4. Read or inspect the source content without altering the original.
5. Identify the evidence relevant to the task.
6. Apply the defined decision rules.
7. Select a permitted label or structured value.
8. Complete required fields and record uncertainty where supported.
9. Check the annotation against the task instructions.
10. Save and submit through the approved workflow.
11. Confirm the submission status and timestamp.
12. Record a blocker or escalation if the task cannot be completed safely.

The exact interface differs between tools, but the underlying control points remain useful.

### 5.2 Evidence before inference

The annotator should distinguish:
- **Observed evidence:** what the source actually contains.
- **Annotation decision:** the label assigned under the guideline.
- **Inference:** a conclusion that goes beyond direct evidence.
- **Unknown or not applicable:** a state explicitly allowed by the schema.

Example fictional feedback:

“Delivery arrived two days late, but the support agent explained the delay clearly.”

If the task asks for sentiment toward the overall service, the record contains both a negative delivery experience and a positive support interaction. The annotator should follow the defined unit and label policy. They should not infer that the customer is angry unless the guideline defines a defensible way to label emotion from the text.

### 5.3 Use only approved labels

If a record does not fit the taxonomy:
- Check whether an existing label or allowed combination applies.
- Review the relevant guideline section and examples.
- Use an approved uncertainty or out-of-scope value if one exists.
- Otherwise place the task in the clarification queue.

Do not silently expand the taxonomy. A new label can affect schema compatibility, training data, downstream analysis and acceptance criteria.

### 5.4 Preserve source integrity

Never edit the source record to make annotation easier. If text normalisation or transformation is required, use the approved preparation process and preserve the original plus the transformation record.

Keep annotation output separate from source data. Link them through stable IDs.

### 5.5 Save, submit and verify

A local save is not necessarily a successful submission. After submitting:
- Confirm that the platform or repository reports the expected state.
- Check that the task ID is correct.
- Check that the output is associated with the right source version.
- Confirm required fields are present.
- Record the submission event if the platform does not retain it automatically.

If the tool fails, do not repeatedly submit blindly. Check whether a prior submission succeeded before retrying to avoid duplicates.

## 6. Pilot execution and controlled stabilisation

A pilot is a small, deliberate run used to test the operational design before full production.

### 6.1 Pilot objectives

A pilot can reveal:
- Instructions that are unclear or contradictory.
- Labels that overlap.
- Fields that are missing from the schema.
- Tool configuration problems.
- Unexpected task duration.
- Assignment or review bottlenecks.
- Unanticipated edge cases.
- Access or security weaknesses.
- Confusing status definitions.

The pilot is not merely a smaller production batch. It is a structured learning and readiness checkpoint.

### 6.2 Choose representative pilot tasks

A pilot should include ordinary examples and known edge cases. Avoid selecting only the easiest records. For the 60-record synthetic dataset, six records might include:
- A clear positive comment.
- A clear negative comment.
- A mixed-experience comment.
- A neutral factual comment.
- An ambiguous or insufficient-evidence comment.
- A record with a formatting or completeness issue.

These examples are fictional and designed to exercise workflow decisions.

### 6.3 Record pilot findings

Each finding should include:
- Finding ID.
- Task ID or affected asset.
- Description.
- Category (guideline, schema, tool, data, capacity, access or other).
- Impact.
- Proposed action.
- Decision owner.
- Approval status.
- Resolution and version reference.

Do not turn every annotator preference into a guideline change. Separate a genuine defect from a request for convenience.

### 6.4 Controlled stabilisation

If the pilot requires a change:
1. Describe the problem and evidence.
2. Identify affected tasks and assets.
3. Assess impact on scope, quality, schedule and compatibility.
4. Obtain approval from the designated owner.
5. Update the guideline, schema or configuration.
6. Assign a new version identifier.
7. communicate the change to affected people.
8. Decide whether earlier work must be revisited.
9. Record the effective date and applicable task range.

Never overwrite the only copy of an approved guideline. Preserve prior versions so that historic decisions can be interpreted correctly.

### 6.5 Calibration and production readiness

Before full production, confirm that team members understand the current instructions and can complete representative tasks. Calibration may include independent annotation of a shared sample followed by discussion of decision rules.

Calibration is not a contest. Its purpose is to identify inconsistent interpretations and clarify the operational standard. Formal agreement statistics and quality measurement are covered elsewhere in the course.

## 7. Handling ambiguity, exceptions and blockers

A blocker is an issue that prevents a task or workflow from progressing safely or correctly.

Common examples:
- Source content is missing or unreadable.
- A record is duplicated unexpectedly.
- A label is not defined.
- Two instructions conflict.
- The tool cannot save or load the task.
- A task appears to contain data outside the approved scope.
- Permission to use a particular asset is unclear.
- An access or security concern arises.

### 7.1 A disciplined escalation pattern

Use this sequence:

1. **Pause:** do not guess or take an unauthorised workaround.
2. **Preserve:** retain the task ID and relevant non-sensitive evidence.
3. **Classify:** identify whether the issue is content, guideline, schema, technical, access, scope or safety related.
4. **Record:** create an issue entry with time, impact and current status.
5. **Route:** send it to the designated owner.
6. **Contain:** prevent affected tasks or data from spreading if necessary.
7. **Resolve:** follow the approved decision.
8. **Communicate:** tell affected team members what changed.
9. **Reconcile:** identify whether any earlier work needs correction.

Do not send sensitive source content into an unapproved chat or ticketing system merely to explain the problem. Use approved secure references or redacted descriptions.

### 7.2 Escalation levels

| Level | Example | Route |
|---|---|---|
| L1 — Routine clarification | An example is unclear but the task can safely wait | Annotation lead |
| L2 — Workflow or schema issue | A required field is missing or tasks cannot be assigned | Project lead / data steward |
| L3 — Scope or acceptance change | A stakeholder requests new labels or a new deliverable | Authorised sponsor / change owner |
| L4 — Security, privacy or safety incident | Suspected unauthorised access or disclosure | Security/privacy contact immediately under incident procedure |

The project should define actual names, channels and response expectations before work begins. The table is a generic model, not a substitute for an organisation's incident policy.

### 7.3 Good escalation messages

A useful escalation is concise and actionable:

- **Task:** SFA-024.
- **Issue type:** guideline clarification.
- **Observed condition:** the text describes two service aspects.
- **Rule checked:** current guideline section on overall sentiment.
- **Why blocked:** the permitted decision rule does not resolve the mixed case.
- **Action taken:** task moved to BLOCKED; no label submitted.
- **Decision needed:** confirm the approved interpretation or revise the guidance.
- **Impact:** one task currently blocked; related records will be checked for the same pattern.

Avoid blame, speculation or unnecessary personal information.

### 7.4 When to stop work

Pause the affected activity when:
- The data use permission is uncertain.
- A possible privacy or security incident occurs.
- The current instructions cannot be applied consistently.
- A system defect may corrupt or expose work.
- The scope has materially changed without approval.
- A safety risk is not controlled.

A schedule pressure does not authorise unsafe work.

## 8. Team coordination and communication cadence

Coordination makes dependencies visible and gives people a predictable way to ask for help.

### 8.1 Daily operational check-in

A brief daily check-in may cover:
- What was completed since the previous update?
- What is planned next?
- What is blocked?
- Is anyone overloaded or waiting for review?
- Has a risk, incident or guideline question emerged?

A written update can replace a meeting when the team is small or distributed. The aim is shared visibility, not meetings for their own sake.

### 8.2 Weekly project review

A weekly review may cover:
- Batch completion and remaining work.
- Throughput trends and task complexity.
- Ageing tasks and blockers.
- Review queue and rework volume.
- Capacity and upcoming availability.
- Change requests and decisions awaiting approval.
- Risks, incidents and mitigations.
- Stakeholder commitments and upcoming milestones.

### 8.3 Channel discipline

Define which channel is authoritative for:
- Task-level questions.
- Formal project decisions.
- Urgent incidents.
- File and asset exchange.
- Stakeholder status reports.

Chat is useful for coordination but should not be the only record of a decision that changes scope, labels, acceptance criteria or permissions. Transfer the decision into the approved project log.

### 8.4 Meeting and message etiquette

Professional communication should:
- Refer to task IDs and versions.
- Separate facts from assumptions.
- State the action needed and by when.
- Avoid exposing unnecessary source data.
- Record decisions and owners.
- Respect time zones and agreed working hours.
- Avoid public blame for individual mistakes.
- Make it safe to raise uncertainty and risks early.

## 9. Monitoring project health

Operational monitoring answers whether work is moving through the system and where intervention is needed. It does not replace formal quality evaluation.

### 9.1 Core operational measures

| Measure | Meaning | What it can reveal |
|---|---|---|
| Tasks received | Work items accepted into the project | Intake volume |
| Tasks assigned | Work allocated to owners | Allocation progress |
| Tasks in progress | Active work | WIP and potential overload |
| Tasks submitted | Work awaiting review or next stage | Production output |
| Tasks approved | Work that passed the defined approval step | Accepted progress |
| Tasks blocked | Work unable to proceed | Operational friction |
| Tasks returned | Work requiring correction | Rework demand |
| Queue age | Time a task has remained in a state | Delays and bottlenecks |
| Throughput | Tasks completed per time period | Delivery pace |
| Rework rate | Share of submitted work returned for correction | A signal for investigation, not a standalone verdict |
| Capacity utilisation | Assigned workload relative to available capacity | Potential overload or underuse |

Always define the denominator, time window and status rules for a metric. For example, “20 completed” is ambiguous unless the report explains whether completed means submitted, reviewed or approved.

### 9.2 Example operational snapshot

Assume a fictional checkpoint in the 60-record project:

| State | Tasks |
|---|---:|
| Ready | 0 |
| Assigned / in progress | 8 |
| Blocked | 2 |
| Submitted / in review | 12 |
| Returned for correction | 3 |
| Approved | 35 |
| Closed | 0 |
| **Total** | **60** |

The counts reconcile to 60. The team should investigate the two blocked tasks and three returned tasks, check review capacity for the 12 submitted items and confirm whether the eight active tasks are within reasonable WIP limits.

This snapshot does not mean 35 tasks are fully closed if the workflow requires a separate closeout step. Nor does it prove that the approved tasks are error-free; it reports the operational state under the defined process.

### 9.3 Queue ageing

A queue can contain few tasks but still be unhealthy if those tasks have been waiting too long.

Track:
- Time entered into the current state.
- Time since last meaningful action.
- Expected service or response target.
- Reason for delay.
- Owner of the next action.

Use ageing thresholds that match the project. A one-hour threshold may be reasonable for an urgent production blocker but inappropriate for a low-priority question in a multi-day project.

### 9.4 Interpret metrics carefully

Metrics can be gamed when people are rewarded for a number without regard to its meaning.

Examples:
- Closing tasks prematurely to improve completion counts.
- Splitting one task into several trivial tasks to inflate throughput.
- Avoiding difficult records to maintain speed.
- Hiding blockers rather than recording them.
- Returning work without useful correction instructions.
- Reducing review effort to clear a queue.

Use multiple measures and inspect the underlying workflow. Metrics should support decisions, not replace professional judgement.

## 10. Rework, corrections and version control

Rework is not automatically a failure. It is a controlled part of a workflow when an item needs correction or clarification.

### 10.1 Distinguish correction types

- **Individual correction:** a specific task needs a field or label corrected.
- **Systemic correction:** a shared misunderstanding affects multiple tasks.
- **Data correction:** source preparation or record linkage is defective.
- **Guideline correction:** an instruction is incomplete or ambiguous.
- **Schema correction:** the output structure does not support the approved task.
- **Tool correction:** a configuration or platform issue affects saved work.

The type determines the scope of investigation and who may approve the fix.

### 10.2 Rework record

A rework record should capture:
- Task ID.
- Original submission version.
- Return reason.
- Required correction.
- Person or role responsible.
- Date returned.
- Date resubmitted.
- New output version.
- Reviewer or decision reference.
- Final state.

Do not overwrite the original record without preserving history where auditability is required.

### 10.3 Change control during production

A change request should state:
1. What is changing.
2. Why it is needed.
3. Which tasks, assets and people are affected.
4. Whether the change alters scope, cost, timing or acceptance.
5. Whether completed work must be revisited.
6. Who has authority to approve it.
7. When the change takes effect.
8. Which version becomes authoritative.

An approved change should be reflected in the project plan, instructions, schema, tracker and stakeholder communication as applicable.

### 10.4 Version references

A task submission should be interpretable in context. Where relevant, record:
- Dataset version.
- Guideline version.
- Schema version.
- Tool or configuration version.
- Annotation output version.
- Annotator and submission timestamp.
- Review or adjudication reference.

A label without its governing instruction version may be difficult to interpret months later.

## 11. Operational security and responsible handling

Security is part of daily execution, not a final checklist.

### 11.1 Least privilege

Give each person only the access needed for their role and current tasks. Review access when responsibilities change and revoke temporary access when it is no longer required.

### 11.2 Approved tools and storage

Use only the tools, storage locations and transfer methods authorised for the project. Do not:
- Upload client records to a personal cloud drive.
- Paste confidential records into public AI assistants.
- Share passwords or access tokens in messages.
- Download restricted data to an unmanaged device.
- Create unofficial copies for convenience.
- Publish screenshots containing private task information.

### 11.3 Secure work habits

- Lock the device when away.
- Use approved authentication and account protections.
- Keep operating systems and approved tools maintained.
- Avoid public or shared devices for confidential work.
- Check recipients before sharing files.
- Use approved secure deletion or return procedures.
- Report suspected incidents promptly.

### 11.4 Incident response

If data is sent to the wrong recipient, an account is compromised or unauthorised access is suspected:
1. Stop the affected activity.
2. Follow the organisation's incident reporting process immediately.
3. Preserve relevant evidence without spreading the data further.
4. Do not attempt an unauthorised investigation or conceal the incident.
5. Follow containment, notification and remediation instructions from the authorised incident owner.
6. Record the incident reference and operational impact.
7. Resume only when the authorised owner confirms it is safe.

This lesson is educational and does not replace legal advice, contractual requirements or an organisation's incident response plan.

## 12. Stakeholder updates and expectation management

Stakeholders need accurate information about delivery, risks and decisions. Do not report a task as accepted when it has only been submitted.

### 12.1 A useful status update

A status update should include:
- Reporting period and project version.
- Total work in scope.
- Current state counts.
- Completed milestones.
- Main blockers and their owners.
- Risks and mitigation.
- Decisions required.
- Changes since the last update.
- Next period's priorities.
- Any forecast changes to delivery.

### 12.2 Example update

**Project:** Synthetic Service Feedback Annotation  
**Reporting point:** End of production checkpoint 2  
**Scope:** 60 fictional records

- 35 records have reached the approved state.
- 12 are submitted and awaiting review.
- 8 are actively in progress.
- 2 are blocked pending clarification.
- 3 have been returned with documented correction instructions.
- No scope change has been approved.
- The next priority is to resolve the two blockers and maintain review capacity for incoming submissions.

This update reports status without claiming that all work is complete. The counts should always reconcile to the task register.

### 12.3 Communicate forecast changes early

If the project is likely to miss a milestone, explain:
- What changed.
- What evidence supports the forecast.
- Which tasks or dependencies are affected.
- What options exist.
- What decision or support is needed.
- What remains uncertain.

Do not promise a recovery date before checking capacity and dependencies.

## 13. Worked example: execute the 60-record project

We now apply the workflow to the fictional project introduced in earlier lessons.

### 13.1 Project setup

- Project: Synthetic Service Feedback Annotation.
- Dataset: 60 fictional feedback records.
- Unit of work: one record per task.
- Primary task: apply the approved service-feedback labels.
- Assets: dataset manifest, guideline, taxonomy, schema, task tracker and project plan.
- Team: one project lead, one annotation lead, three annotators and one reviewer. The reviewer may be a separate person or an appropriately independent role in a small teaching simulation.
- Pilot: six records.
- Production: three batches of 18 records, with the six pilot records included in the overall 60.

The exact labels and acceptance criteria are defined in the earlier project assets. This lesson does not invent new labels.

### 13.2 Kickoff

The project lead confirms the approved scope, the dataset version, the current guideline and schema, each person's role, secure access, communication channels and the escalation matrix.

The annotation lead demonstrates one task and explains how to record uncertainty. The reviewer explains the return process. Everyone confirms where official decisions and changes will be recorded.

### 13.3 Pilot

Six representative records are assigned. Annotators work independently where the pilot design requires it. The annotation lead observes:
- Whether tasks load correctly.
- Whether instructions are understandable.
- Whether task IDs map to the right source records.
- Whether the schema accepts valid outputs.
- How long work takes.
- Which questions recur.

A mixed-experience record exposes an unclear instruction. The task is blocked and logged. The team does not improvise a new label.

### 13.4 Pilot decision

The project lead reviews the issue with the authorised decision owner. If the existing guideline already resolves the question, the annotation lead communicates the correct interpretation and records the clarification. If a genuine guideline change is needed, it is approved, versioned and communicated before affected production tasks proceed.

The team decides whether pilot annotations remain valid under the clarified rule or need rework. The decision is recorded against the relevant guideline version.

### 13.5 Production batches

The remaining records are released in three batches of 18. The annotation lead allocates tasks according to availability and capacity. Each annotator receives a manageable WIP limit. Tasks move through READY, ASSIGNED, IN_PROGRESS and SUBMITTED.

The reviewer processes the review queue. Returned work includes a task-specific reason and required action. Blocked work remains visible in the tracker rather than disappearing into private messages.

### 13.6 Monitoring

At each checkpoint, the project lead reconciles state counts against the total of 60. The team examines queue age, blockers, review capacity and task distribution. A rise in returned tasks triggers investigation rather than pressure to work faster.

The project lead sends a factual status update and identifies any decision required from the sponsor.

### 13.7 Closeout

Before operational closeout, the team:
- Accounts for all 60 task IDs.
- Confirms the current state of every task.
- Links outputs to source and instruction versions.
- Records unresolved exceptions.
- Preserves assignment, issue, change and handoff logs.
- Confirms that files are stored in the approved location.
- Removes unnecessary temporary access.
- Transfers the package to the next stage.

The project is not declared complete merely because all records have been opened or submitted. The defined acceptance and closeout conditions must be met.

## 14. Operational templates

The following templates are intentionally tool-neutral. A team may implement them in a spreadsheet, project-management tool, annotation platform or controlled database. Select one authoritative location for each register.

### 14.1 Batch tracker

| Batch ID | Task range / count | Owner | Release date | Target date | State | Notes |
|---|---|---|---|---|---|---|
| PILOT | 6 tasks | Annotation lead | TBD | TBD | Planned | Representative pilot |
| B01 | 18 tasks | Assigned at release | TBD | TBD | Planned | Production |
| B02 | 18 tasks | Assigned at release | TBD | TBD | Planned | Production |
| B03 | 18 tasks | Assigned at release | TBD | TBD | Planned | Production |

### 14.2 Assignment log

| Task ID | Assignee | Assigned by | Assigned at | Due expectation | Current state | Reassigned? |
|---|---|---|---|---|---|---|
| SFA-001 | Annotator A | Annotation lead | Timestamp | Date/time | ASSIGNED | No |
| SFA-002 | Annotator B | Annotation lead | Timestamp | Date/time | ASSIGNED | No |

Use real timestamps and authorised staff identifiers in an actual project. The example names are fictional.

### 14.3 Issue and escalation log

| Field | Description |
|---|---|
| Issue ID | Stable issue identifier |
| Date/time raised | When the issue was identified |
| Task / asset | Affected task or project asset |
| Category | Guideline, schema, data, tool, access, scope, safety or other |
| Description | Factual, minimal explanation |
| Impact | Tasks, people, schedule or deliverables affected |
| Immediate action | Pause, contain, block or workaround if authorised |
| Owner | Person responsible for resolution |
| Decision / resolution | Approved outcome |
| Status | Open, investigating, waiting, resolved or closed |
| Related version | Guideline, schema or dataset version |

### 14.4 Escalation matrix

| Issue category | First contact | Escalation owner | Pause condition |
|---|---|---|---|
| Routine interpretation | Annotation lead | Project lead / adjudicator | If no safe rule can be applied |
| Missing or corrupt asset | Data steward | Project lead | If source integrity is uncertain |
| Tool failure | Tool administrator | Project lead | If work may be lost or corrupted |
| Scope or acceptance change | Project lead | Authorised sponsor | Until approval is documented |
| Privacy or security concern | Designated incident contact | Security/privacy owner | Immediately for affected activity |

Replace role names with actual contacts before launch.

### 14.5 Change log

| Change ID | Requested change | Reason | Impact assessment | Approver | Effective version/date | Affected tasks |
|---|---|---|---|---|---|---|
| CHG-001 | Example: clarify a decision rule | Pilot finding | Review affected sample | Authorised owner | Version/date | Listed IDs |

### 14.6 Daily status update

**Date:**  
**Project / batch:**  
**Tasks completed by state:**  
**Work planned next:**  
**Blockers:**  
**Decisions needed:**  
**Risks or incidents:**  
**Capacity / review constraints:**  
**Owner and next update:**

### 14.7 Handoff record

| Field | Required information |
|---|---|
| Project and release ID | Unique project/release reference |
| Sender and recipient | Authorised roles or people |
| Handoff date | Date/time |
| Dataset version | Exact version |
| Guideline and schema versions | Exact versions |
| Task reconciliation | Total and state counts |
| Output location | Approved secure reference |
| Included registers | Assignment, issue, change and review references |
| Open items | Unresolved tasks and owner |
| Restrictions | Use, access, retention and sharing limitations |
| Acceptance | Recipient acknowledgement or documented exception |

## 15. Common execution failures and how to prevent them

| Failure | Why it matters | Preventive control |
|---|---|---|
| Starting without a readiness check | People may use wrong data or instructions | Formal readiness gate |
| Unclear task ownership | Work is duplicated or abandoned | Stable task IDs and assignment log |
| Oversized batches | Problems are detected late | Pilot and manageable batch sizes |
| Too much work in progress | Tasks age and context is lost | WIP limits and queue monitoring |
| Informal guideline changes | Decisions become inconsistent | Versioned change control |
| Hidden blockers | Delivery forecasts become misleading | Visible issue queue and safe escalation |
| Speed-only targets | Accuracy and safety may suffer | Balanced operational measures |
| Unrecorded rework | History and accountability disappear | Rework log and version references |
| Unapproved file sharing | Data exposure risk | Approved storage and least privilege |
| Premature completion claims | Stakeholders receive false assurance | State definitions and reconciliation |
| No handoff owner | Outputs become difficult to use | Named recipient and handoff record |

## 16. Practical labs — for later GeekHub Skills Lab practice

These labs use the fictional 60-record project. They are included now so the complete learning material is available; you do not need to complete them while reading.

### Lab 1 — Build the operational workflow

Create a workflow from intake to closeout. Define each task state, entry condition, exit condition, owner and permitted transition.

**Deliverable:** workflow diagram or state-transition table.

### Lab 2 — Design batches and stable task IDs

Allocate the 60 fictional records into a six-record pilot and three 18-record production batches. Create stable task IDs and map each to a source record ID.

**Deliverable:** batch register and task manifest.

### Lab 3 — Prepare a kickoff pack

Write a kickoff agenda, role matrix, readiness checklist and communication plan for the fictional team.

**Deliverable:** kickoff pack with decisions, owners and due dates.

### Lab 4 — Simulate task execution

Use a small set of synthetic feedback records. For each task, record the source version, guideline version, evidence, annotation decision, submission time and state.

**Deliverable:** task execution log with at least six records.

### Lab 5 — Run a pilot and log findings

Simulate a six-record pilot. Introduce at least three operational findings, such as an unclear instruction, a missing field and a tool issue. Classify each, assign an owner and record the resolution path.

**Deliverable:** pilot report and issue log.

### Lab 6 — Monitor project health

Create a checkpoint snapshot for all 60 tasks. Ensure the state counts reconcile. Identify the oldest queue, WIP concerns and the next operational actions.

**Deliverable:** operational dashboard or status table with interpretation.

### Lab 7 — Practise escalation and change control

Write one routine clarification, one schema-related escalation and one hypothetical security incident notification using safe, non-sensitive descriptions. Create a change request for a proposed guideline update.

**Deliverable:** escalation examples and completed change record.

### Lab 8 — Complete an operational handoff

Prepare a handoff package containing task reconciliation, output references, version information, issue and change logs, open items and recipient acknowledgement.

**Deliverable:** operational handoff record and closeout checklist.

## 17. Knowledge check

Answer each question before reading the explanation. These questions test operational judgement rather than memorisation.

### Question 1

What is the main difference between a project plan and an operational workflow?

A. A plan is only for clients.  
B. A plan describes intended work; a workflow defines how tasks move through controlled steps.  
C. A workflow replaces all project documentation.  
D. There is no meaningful difference.

**Answer: B.** A plan establishes objectives, scope and intended delivery. The workflow makes execution repeatable by defining task states, ownership, transitions and evidence.

### Question 2

A team member discovers that a label does not fit a record. What should they do first?

A. Invent a new label.  
B. Select the closest label without comment.  
C. Check the guideline and approved uncertainty or escalation route.  
D. Delete the record.

**Answer: C.** Annotators must use the approved taxonomy. If the rule does not resolve the case, they should record uncertainty and escalate rather than silently changing the schema.

### Question 3

Why should task IDs remain stable?

A. They make spreadsheets look professional.  
B. They preserve traceability across assignment, submission, review and correction.  
C. They eliminate the need for source IDs.  
D. They guarantee annotation accuracy.

**Answer: B.** Stable identifiers connect operational events to the same work item even when its owner, state or queue changes.

### Question 4

Which is the strongest reason to use a pilot?

A. To avoid documenting the project.  
B. To test instructions, tools, task design and operational assumptions before scaling.  
C. To let the fastest annotator finish all tasks.  
D. To prove that the final dataset is error-free.

**Answer: B.** A pilot exposes workflow and design problems while the affected volume is still manageable. It does not prove final quality.

### Question 5

A task is blocked because the source file is missing. What is the best action?

A. Recreate the source from memory.  
B. Mark it complete.  
C. Record the task and issue, route it to the data owner and wait for an authorised resolution.  
D. Substitute an unrelated file.

**Answer: C.** The issue must remain visible and traceable. Unauthorised substitution or reconstruction would compromise source integrity.

### Question 6

Which statement about throughput is correct?

A. Higher throughput always means better work.  
B. Throughput should be interpreted alongside quality, complexity, blockers and capacity.  
C. Throughput makes review unnecessary.  
D. Throughput should be maximised regardless of safety.

**Answer: B.** Throughput is a pace measure, not a correctness measure. Used alone, it can encourage rushed or incomplete work.

### Question 7

A team lead wants to change a label definition after production has started. What is required?

A. A quick verbal instruction only.  
B. A controlled change request, impact assessment, approval, version update and communication.  
C. Quietly edit the guideline file.  
D. Ask each annotator to decide independently.

**Answer: B.** A change can affect completed work and downstream compatibility. Its authority, timing and affected tasks must be recorded.

### Question 8

What does work in progress (WIP) describe?

A. All tasks ever received.  
B. Tasks currently being worked on but not yet completed.  
C. Only rejected tasks.  
D. The number of project staff.

**Answer: B.** WIP helps teams see active workload and identify overload, context switching and tasks that are not moving.

### Question 9

A task has been submitted but has not been reviewed. Which statement is accurate?

A. It is necessarily accepted.  
B. It is necessarily closed.  
C. It is submitted and awaiting the next defined workflow step.  
D. It should be counted as rejected.

**Answer: C.** Status definitions matter. Submission is not the same as approval or closeout.

### Question 10

What should a useful escalation include?

A. Blame and speculation.  
B. The task reference, factual issue, rule checked, action taken, impact and decision needed.  
C. A full copy of confidential data in an unapproved chat.  
D. Only the words “please help”.

**Answer: B.** An escalation should be actionable and minimise unnecessary data exposure.

### Question 11

Why is it important to reconcile task counts?

A. To make every report longer.  
B. To confirm that all in-scope tasks are accounted for and no work has disappeared between states.  
C. To avoid tracking individual task IDs.  
D. To guarantee that every annotation is correct.

**Answer: B.** Reconciliation detects missing, duplicated or misclassified work. It does not by itself establish annotation quality.

### Question 12

Which is an appropriate response to a suspected data disclosure?

A. Delete all evidence and say nothing.  
B. Continue working to meet the deadline.  
C. Stop the affected activity and follow the authorised incident reporting and containment process.  
D. Forward the data to more colleagues to investigate.

**Answer: C.** Prompt reporting and controlled containment reduce further exposure. Staff should not conceal incidents or conduct unauthorised investigations.

### Question 13

Why should a rework record preserve the original submission reference?

A. To make correction slower.  
B. To retain a traceable history of what was submitted, why it was returned and what changed.  
C. To prevent the task from being corrected.  
D. To replace the dataset manifest.

**Answer: B.** Version history supports accountability and helps explain decisions over time.

### Question 14

A status report says 40 tasks are complete, but the project defines completion as approval and the 40 tasks are merely submitted. What is wrong?

A. Nothing; submitted and approved mean the same thing.  
B. The report uses a misleading status definition and overstates progress.  
C. The task IDs should be deleted.  
D. The project should stop tracking review.

**Answer: B.** Reporting must use the project's defined states. Submitted work may still require review, correction or adjudication.

### Question 15

What is the purpose of an operational handoff?

A. To transfer files without explanation.  
B. To transfer outputs, versions, task reconciliation, restrictions, open issues and ownership to an authorised recipient.  
C. To end all accountability.  
D. To replace acceptance criteria.

**Answer: B.** A handoff makes the work understandable and usable by the receiving person or team, including where unresolved items remain.

## 18. Lesson completion criteria

A learner has completed this lesson when they can explain and demonstrate how to:

- Translate an approved plan into an operational workflow.
- Run a kickoff and confirm role and access boundaries.
- Design stable task IDs, batches and work queues.
- Allocate tasks according to capacity and competence.
- Execute and submit a task using the approved guideline and schema.
- Run a pilot and manage controlled stabilisation.
- Record and escalate blockers without guessing.
- Monitor task states, WIP, throughput and queue age.
- Manage corrections and controlled changes.
- Apply basic security and incident-response discipline.
- Communicate accurate status and prepare a traceable handoff.

## 19. Key terms

| Term | Meaning |
|---|---|
| Operational workflow | Defined sequence of activities, states and decisions through which work moves |
| Work unit | Smallest separately assigned and tracked item |
| Batch | Manageable group of work units processed together |
| Work queue | Tasks waiting for a defined action |
| Task state | Recorded stage of a work item |
| WIP | Work in progress; active tasks not yet completed |
| Throughput | Amount of work completed per unit of time |
| Pilot | Small controlled run used to test operational assumptions |
| Calibration | Alignment of team interpretation against approved instructions |
| Blocker | Issue preventing safe or correct progress |
| Escalation | Routing an issue to an authorised decision-maker or owner |
| Rework | Additional work required to correct or resolve a task |
| Change control | Formal assessment, approval and recording of changes |
| Reconciliation | Checking that all in-scope work is accounted for |
| Handoff | Controlled transfer of outputs and responsibility |

## 20. Further reading and reference points

Use current official documentation and the rules that apply to the actual project. These resources provide useful foundations:

- [NIST Privacy Framework](https://www.nist.gov/privacy-framework) — privacy risk management and organisational practices.
- [NIST Cybersecurity Framework](https://www.nist.gov/cyberframework) — governance, protection, detection, response and recovery concepts.
- [ISO 9001 quality management overview](https://www.iso.org/iso-9001-quality-management.html) — process control, responsibilities and continual improvement.
- [W3C PROV Overview](https://www.w3.org/TR/prov-overview/) — provenance concepts for describing entities, activities and agents.
- [OWASP Cheat Sheet Series](https://cheatsheetseries.owasp.org/) — practical security guidance for application and data-handling contexts.
- [UK Information Commissioner's Office — data protection principles](https://ico.org.uk/for-organisations/uk-gdpr-guidance-and-resources/data-protection-principles/) — an accessible explanation of data protection principles; apply the relevant law in the project's jurisdiction.
- The current annotation platform's official documentation — task assignment, permissions, review queues, exports and audit logs.
- The project's approved contract, data-sharing terms, incident procedure and annotation guidelines — these govern the actual engagement.

## 21. Looking ahead

Lesson 04 has taken the project from an approved plan and prepared dataset into controlled operational execution. We have established task states, batches, roles, queues, pilot procedures, escalation routes, monitoring, change control and handoff records.

Next is **Module 10, Lesson 05 — Quality Evidence, Validation and Project Reporting**. We will examine how to demonstrate that the delivered annotations meet requirements: sampling and review evidence, validation results, error analysis, acceptance decisions, limitations, reproducibility and a defensible project report.

The central professional habit is simple: make the work traceable, make uncertainty visible, and never confuse activity with evidence of success.
