# Module 02 · Lesson 02: Data Quality Rules and Validation Design — Turning Requirements into Repeatable Checks

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 02 — Data Fundamentals and Preparation  
**Lesson:** 02  
**Estimated study time:** 75–90 minutes  
**Prerequisites:** Module 02, Lesson 01 — Data Inventory and Dataset Profiling; Module 01, Lessons 03–04  
**Practice data:** Synthetic examples only

## 1. Purpose

In the previous lesson, you learned how to create a data inventory and profile a dataset before changing it. Profiling tells us what is present and what appears unusual. The next question is:

**How do we decide, consistently and objectively, whether a value or record meets the requirements of the project?**

This is the purpose of data quality rules and validation.

A professional data team should not rely on an annotator's personal idea of what a “good” record looks like. It should translate the project requirements into explicit checks that can be applied repeatedly, reviewed and improved.

This lesson develops that skill. You will learn to design validation rules, distinguish errors from warnings, test records at different levels, document failures and decide what should happen next.

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Explain the difference between data profiling, data quality rules and validation.
2. Translate a project requirement into a clear, testable rule.
3. Distinguish structural, field-level, cross-field, dataset-level and semantic checks.
4. Design rules for required values, data types, formats, permitted values, ranges and uniqueness.
5. Classify validation outcomes as pass, warning, fail, not run or not applicable.
6. Separate a validation failure from a decision to correct, exclude or delete a record.
7. Create a validation rule register and a concise validation report.
8. Explain why automated checks do not replace human judgement.

## 3. From profiling to validation

These activities are related, but they are not the same.

| Activity | Main question | Example |
|---|---|---|
| Data inventory | What assets did we receive? | One CSV file, eight records, five fields |
| Data profiling | What does the dataset look like? | One blank message and two date formats |
| Data quality rule | What condition must the data meet? | Every message used for intent classification must be non-blank |
| Validation | Does the data meet that condition? | GH-VAL-008 fails the non-blank message rule |
| Remediation | What approved action should follow? | Recover the source message or quarantine the record |

Profiling is often exploratory: it helps discover patterns and possible problems. A validation rule is a documented expectation. Validation applies that expectation and records the result.

**Important:** a value is not invalid merely because it looks unusual. First establish the task requirements, field definitions and approved reference values.

For example, a missing language field may be acceptable for a text-intent task if language is optional. The same missing field may block a language-identification task. Quality is always judged in relation to a defined purpose.

## 4. What makes a good validation rule?

A good rule should be:

- **Relevant:** connected to the task or an explicit data contract.
- **Unambiguous:** two reviewers should understand it in the same way.
- **Testable:** it should be possible to determine whether it passes.
- **Specific:** it identifies the field, record or dataset condition being checked.
- **Proportionate:** its severity reflects the risk of the issue.
- **Traceable:** it has an identifier, rationale, owner or source requirement, and version.
- **Actionable:** a failure leads to a defined next step.

A vague instruction such as “check that dates look right” is not a good validation rule.

A better rule is:

> Every non-empty created_date value must be a valid calendar date in YYYY-MM-DD format and must fall within the project's documented collection period.

This tells us what field to check, what format is required, what counts as valid, and which additional boundary applies.

### 4.1 Convert requirements into rules

Use this sequence:

1. Identify the project requirement.
2. Identify the field or dataset property it concerns.
3. Define the permitted condition.
4. Decide whether the condition is mandatory or optional.
5. Define the severity of a violation.
6. Decide what happens when the rule fails.
7. Write a test example that should pass and one that should fail.

Example:

| Requirement | Validation rule | Pass example | Fail example |
|---|---|---|---|
| Each record needs an identifier | record_id must not be blank | GH-VAL-001 | blank |
| Identifiers are unique | No two records may share record_id | GH-VAL-001 and GH-VAL-002 | GH-VAL-001 repeated |
| Message is needed for intent classification | message must contain non-whitespace text | “Where is my order?” | empty string |
| Channel must use the agreed vocabulary | channel must be in the approved channel list | chat | fax, if not permitted |
| Date must follow the source contract | created_date must be a valid ISO date | 2026-10-01 | 01/10/2026 |
| Language is optional but controlled | If present, language must be in the approved language-code list | en | English, if the contract requires codes |

A rule must come from an agreed requirement, schema, data dictionary or authorised project decision. Do not invent a constraint because it seems tidy.

## 5. Five useful levels of validation

### 5.1 Structural validation

Structural checks ask whether the dataset has the expected shape.

Examples:

- Is the expected file present?
- Can the file be opened and parsed?
- Are required columns present?
- Are unexpected columns handled according to the contract?
- Does a JSON record have the expected object structure?
- Are media files present where referenced?

A missing required column can affect every record. It is often better to stop the pipeline and report the structural problem than to continue producing misleading row-level results.

### 5.2 Field-level validation

Field-level checks examine individual values.

Common rule types include:

| Rule type | Example |
|---|---|
| Requiredness | record_id cannot be blank |
| Type | rating must be an integer |
| Format | date must follow YYYY-MM-DD |
| Range | rating must be from 1 to 5 |
| Allowed values | channel must be chat, email, web or whatsapp |
| Length | message must not exceed an agreed maximum |
| Pattern | a project code must follow an agreed pattern |
| Reference check | language must appear in an approved code list |

A field rule should be task-specific. Do not require a customer's age in a dataset whose only purpose is classifying support-message intent unless the project has a legitimate, authorised reason to collect it.

### 5.3 Cross-field validation

Cross-field rules compare two or more fields in the same record.

Examples:

- If review_status is APPROVED, reviewer_id must be present.
- If annotation_status is COMPLETE, primary_label must contain an approved label.
- If a record is marked as an image task, an image reference must be present.
- If a delivery_status is DELIVERED, delivered_at must be present.

These rules express relationships that cannot be checked by looking at one field in isolation.

### 5.4 Dataset-level validation

Dataset-level checks examine relationships across records or across files.

Examples:

- record_id is unique across the entire dataset.
- Every annotation record refers to an existing source record.
- Every referenced image or audio file exists.
- No record appears in two model-evaluation splits where the split policy forbids overlap.
- Required categories or groups have been covered according to the project plan.
- Record counts reconcile with the intake manifest and documented exclusions.

A crucial distinction: a rule such as “record_id is unique” cannot be reliably checked by validating each record in isolation. The validator must compare records across the dataset.

### 5.5 Semantic and human review

Some important quality questions concern meaning rather than structure.

Examples:

- Does the message actually express a delivery complaint?
- Does the transcription accurately reflect the speech?
- Does an image box tightly cover the object under the annotation guidelines?
- Does a response answer the user's question?
- Is a model-generated explanation factually supported?

A program can check whether a label is one of the permitted values. It cannot always determine whether the label is correct.

Semantic validation may require trained human review, a reference answer, expert adjudication or a carefully designed evaluation process. An automated model can assist, but its judgement must not be treated as ground truth without evidence.

## 6. Validation outcomes: pass, warning and fail

Use consistent outcome definitions.

| Outcome | Meaning | Typical handling |
|---|---|---|
| PASS | The record or dataset satisfies the rule | Continue |
| WARNING | An unusual condition needs attention but does not automatically block the task | Retain with a documented note or review |
| FAIL | A required condition is violated | Hold, correct under an approved rule, exclude or escalate |
| NOT RUN | The check could not be performed | Resolve the dependency or report the limitation |
| NOT APPLICABLE | The rule does not apply to this record or task | Record why where needed |

A warning is not a hidden pass. It means someone must understand the issue and decide whether it affects the intended use.

A failure is not an instruction to delete data. It is evidence that a condition has not been met. The disposition must follow the project policy.

### 6.1 Severity and outcome are related but different

The same outcome can have different consequences depending on the rule.

- A missing required message may block intent annotation.
- A missing optional language field may only need a warning.
- An absent README file may be a documentation issue, not a reason to discard source records.
- A duplicate identifier may make record linkage unsafe and require a hold.

Define severity or blocking behaviour in the rule register. Do not let each annotator decide it independently.

## 7. Build a validation rule register

A **validation rule register** is the controlled list of checks that a project applies.

A useful register contains:

| Field | Purpose |
|---|---|
| rule_id | Stable rule reference |
| rule_name | Short descriptive name |
| scope | File, field, record, cross-field or dataset |
| requirement_source | Brief, schema, data dictionary or approved decision |
| rule_definition | Exact condition to test |
| severity | Blocking, major, minor or informational |
| failure_action | Hold, warn, correct, escalate or other approved action |
| owner | Person or role responsible for the rule |
| version | Rule-set version |
| test_examples | Examples that should pass and fail |

### 7.1 Example rule register

For the fictional Northstar support-message task, the project owner has approved the following data contract:

- Each record must have a non-empty, unique record_id.
- Each record must have a non-blank message because the task is text-intent classification.
- channel must be chat, email, web or whatsapp.
- created_date must be a valid date in YYYY-MM-DD format within October 2026.
- language is optional. If supplied, it must be a recognised lower-case two-letter language code from the project's reference list.
- The original message text must be preserved unchanged.

| Rule ID | Scope | Rule | Severity | Failure action |
|---|---|---|---|---|
| VAL-001 | Field | record_id is present | Blocking | Hold record |
| VAL-002 | Dataset | record_id is unique | Blocking | Hold conflicting records for investigation |
| VAL-003 | Field | message is non-blank after whitespace check | Blocking | Hold record; seek authorised recovery |
| VAL-004 | Field | channel is in approved list | Major | Hold or map only with approved mapping |
| VAL-005 | Field | created_date is a valid ISO date in October 2026 | Major | Hold until source convention is confirmed |
| VAL-006 | Field | language is optional; if present, it must be an approved code | Minor | Flag for correction or review |
| VAL-007 | Process | source message remains unchanged | Blocking | Restore from preserved source and investigate |

This register gives annotators and reviewers a shared standard. It also makes later changes visible: if the project adds SMS as an approved channel, the data contract and rule-set version should be updated deliberately.

## 8. Worked example: validate a synthetic dataset

We will use a small fictional support-message dataset. The rules in Section 7.1 have already been approved for this exercise.

### 8.1 Source records

| Row | Record ID | Message | Channel | Created date | Language |
|---:|---|---|---|---|---|
| 1 | GH-VAL-001 | Where is my order? | chat | 2026-10-01 | en |
| 2 | GH-VAL-002 | I was charged twice. | email | 2026-10-01 | en |
| 3 | GH-VAL-003 | Can I pay by M-Pesa? | web | 2026-10-02 | en |
| 4 | GH-VAL-004 | My parcel arrived damaged. | chat | 2026-10-02 | en |
| 5 | GH-VAL-005 | I cannot sign in. | web | 2026-10-03 | *(blank)* |
| 6 | GH-VAL-006 | Thank you for the quick help. | email | 2026-10-03 | English |
| 7 | GH-VAL-007 | Where is my order? | chat | 01/10/2026 | en |
| 8 | GH-VAL-008 | *(blank)* | whatsapp | 2026-10-04 | en |
| 9 | GH-VAL-009 | My payment is pending. | sms | 2026-10-04 | en |
| 10 | GH-VAL-001 | Can I update my address? | web | 2026-10-05 | en |

### 8.2 Apply the rules

**Rows 1–4:** all supplied values satisfy the stated rules. These records pass the checks shown.

**Row 5:** language is blank. Language is optional under this task's contract, so the record does not fail the intent-classification requirement. Record a warning or informational note if the project tracks metadata completeness.

**Row 6:** “English” is not an approved two-letter code. Do not silently replace it with “en”. Flag the value and apply the project's approved mapping or correction process.

**Row 7:** the date uses 01/10/2026. The contract requires ISO format. More importantly, the slash-formatted value may be interpreted differently under different date conventions. Hold it until the source convention is confirmed; do not guess.

**Row 8:** the message is blank. This record fails a blocking rule for text-intent classification. Seek an authorised source recovery or quarantine it according to the project policy.

**Row 9:** sms is not in the approved channel list. This is a contract violation. Do not add sms to the permitted values merely because it appears in the file. Ask the owner whether the data dictionary should be revised or whether the value is a source error.

**Row 10:** the record ID duplicates row 1. Both rows are affected by the dataset-level uniqueness rule. Do not decide which one to delete based only on row order. Compare authorised source references and obtain a documented disposition.

### 8.3 Validation summary

| Issue | Affected row(s) | Rule | Outcome | Next action |
|---|---|---|---|---|
| Optional language missing | 5 | VAL-006 | WARNING | Retain for intent task; note missing metadata |
| Language value not in approved code format/list | 6 | VAL-006 | FAIL | Check approved mapping |
| Ambiguous date representation | 7 | VAL-005 | FAIL | Confirm source date convention |
| Blank message | 8 | VAL-003 | FAIL | Recover or quarantine under policy |
| Unsupported channel | 9 | VAL-004 | FAIL | Confirm dictionary or escalate |
| Duplicate record ID | 1 and 10 | VAL-002 | FAIL | Investigate both source records |

Notice that row 7 repeats the message text in row 1. That alone is not a duplicate-record failure. The confirmed issue in this example is the repeated identifier on rows 1 and 10. Repeated text may be legitimate when two separate customers send the same common message.

### 8.4 What happens after validation?

Validation is not the end of the process.

1. Preserve the original source file.
2. Produce a validation report with rule IDs and affected record references.
3. Apply only approved corrections or mappings to a working copy.
4. Hold unresolved records where required.
5. Record exclusions and their reasons.
6. Rerun the same validation rules after authorised changes.
7. Compare the new results with the previous run.
8. Publish the prepared dataset only when release conditions are met.

If a rule changes, version the rule set and explain why. Do not silently change the standard halfway through a project.

## 9. Validation reports and issue logs

A validation report communicates the outcome of a validation run. An issue log tracks the follow-up work.

A concise validation report can include:

- Dataset ID and version.
- Rule-set name and version.
- Date of validation.
- Tool or method used.
- Total records checked.
- Number of passes, warnings, failures and checks not run.
- Failure counts by rule.
- Records held or excluded.
- Known limitations.
- Reviewer or approval status.

An issue log can include:

| Issue ID | Record reference | Rule ID | Finding | Owner/action | Status |
|---|---|---|---|---|---|
| ISS-001 | GH-VAL-008 | VAL-003 | Blank message | Seek authorised recovery | Open |
| ISS-002 | GH-VAL-001 / row 10 | VAL-002 | Duplicate identifier | Compare source references | Open |

Use record references and aggregate counts where possible. Do not copy personal or confidential source values into reports unless the approved process requires them.

### 9.1 Record the rule-set version

Imagine a project changes its required channel vocabulary from:

- chat
- email
- web
- whatsapp

to:

- chat
- email
- web
- whatsapp
- sms

That is a change to the data contract. Record the effective date, approval, reason and new rule-set version. Revalidate affected data under the correct version and preserve earlier results for auditability.

## 10. A short introduction to automated validation

Validation can be manual, automated or hybrid.

A spreadsheet can support simple checks such as:

- Is a cell blank?
- Is a value in an allowed list?
- Does an ID occur more than once?
- Is a number within a range?

Programming languages and data-validation libraries can automate more complex checks.

For example, JSON Schema can describe the expected structure and constraints of an individual JSON object. A simplified schema might require a record_id and message, restrict channel to an approved list, and specify a date format.

However, be aware of important limitations:

- A per-record schema does not automatically prove that IDs are unique across an entire dataset.
- A format keyword may need the validator to be configured to assert the format.
- A pattern that checks two lowercase letters does not prove that a value is an official language code.
- A structural validator cannot determine whether a customer message has been labelled correctly.

Use the right tool for the right level of check. A validator is only as reliable as the rules, reference data and configuration behind it.

## 11. Practical lab — Design and run a validation plan

You are a junior data operations assistant at GeekHub. A fictional project owner supplies the ten Northstar records in Section 8.

Use the approved data contract from Section 7.1.

### Part A — Build a rule register

Write at least seven rules. Include:

1. Required identifier.
2. Unique identifier across the dataset.
3. Non-blank message.
4. Approved channel values.
5. Valid date format and collection period.
6. Optional language with a defined code rule.
7. Preservation of the original message.

For each rule, record its ID, scope, definition, severity, failure action and one pass/fail example.

### Part B — Classify validation outcomes

For rows 1–10, create a table with:

- Row number.
- Rule ID.
- PASS, WARNING or FAIL.
- Evidence or observed condition.
- Proposed next action.

A record may have more than one result. Do not force every record into a single overall status without explaining how you combined its rule outcomes.

### Part C — Decide record disposition

For each failed or warned record, choose a proposed action:

- Retain.
- Retain with warning.
- Hold for review.
- Correct using an approved mapping.
- Recover from an authorised source.
- Exclude only if permitted and documented.
- Escalate to the data owner.

Explain why the action is proportionate to the issue.

### Part D — Write a validation report

Prepare a short report containing:

1. Dataset name and version.
2. Rule-set version.
3. Number of records checked.
4. Number of passes, warnings and failures by rule.
5. Issues requiring owner decisions.
6. Records that should be held from annotation.
7. Limitations of the validation process.
8. Your release recommendation.

### Part E — Test the rules with edge cases

Create three additional synthetic test records:

- One that should pass every rule.
- One that should fail a blocking rule.
- One that should generate a warning but remain usable for the stated intent task.

Explain which rule each record tests. Do not use real customer data.

### Part F — Reflection

In 100–150 words, explain why automated validation cannot replace semantic review in an annotation project. Include an example where a record can pass every structural rule but still have an incorrect annotation label.

## 12. Quality checklist

Before submitting your work, confirm:

- [ ] Every rule is connected to an explicit project requirement or approved data contract.
- [ ] Each rule identifies its field or scope.
- [ ] Each rule has a clear, testable condition.
- [ ] Required and optional fields are distinguished.
- [ ] Permitted values come from an approved vocabulary.
- [ ] Cross-record rules are checked across the dataset, not only one row at a time.
- [ ] Warning and failure conditions are not confused.
- [ ] A failed record is not automatically deleted.
- [ ] Source data is preserved.
- [ ] Corrections and mappings are authorised and traceable.
- [ ] Validation results include rule IDs and dataset versions.
- [ ] Checks are rerun after approved changes.
- [ ] Semantic correctness is reviewed separately where required.
- [ ] Reports avoid unnecessary exposure of sensitive source values.

## 13. Knowledge check

Answer in your own words:

1. How does data profiling differ from validation?
2. What makes a validation rule testable?
3. Give one example each of a structural, field-level, cross-field and dataset-level check.
4. Why is uniqueness usually a dataset-level check?
5. What is the difference between a warning and a failure?
6. Does a validation failure automatically mean a record should be deleted? Explain.
7. Why should requiredness depend on the task?
8. What is the purpose of a validation rule register?
9. Why must an ambiguous date not be silently converted?
10. Can a record pass structural validation and still have a wrong annotation? Give an example.
11. Why should the rule-set version appear in the validation report?
12. What should happen after an authorised correction is made?

## 14. Completion criteria

You complete this lesson when you can:

- Translate project requirements into explicit validation rules.
- Identify checks at structural, field, cross-field and dataset levels.
- Distinguish pass, warning, fail, not-run and not-applicable outcomes.
- Build a validation rule register with clear actions.
- Review a synthetic dataset and produce a validation summary.
- Recommend proportionate record dispositions without deleting data blindly.
- Explain the limits of automated validation and the need for semantic review.

**Lesson deliverable:** a Validation Rule Register, a record-level validation results table, a concise validation report and an issue log using synthetic records.

## 15. Looking ahead

The next lesson will build on profiling and validation by examining **data cleaning, transformation and standardisation in greater depth**. You will learn how to make authorised changes safely, preserve raw values, document transformation logic and verify that the prepared dataset still meets its requirements.

## 16. Further reading

- [JSON Schema](https://json-schema.org/) — a vocabulary for describing and validating JSON structure.
- [Great Expectations documentation](https://docs.greatexpectations.io/) — concepts and tools for defining and running data-quality expectations.
- [Frictionless Data Table Schema](https://specs.frictionlessdata.io/table-schema/) — a specification for describing tabular data fields and constraints.
- [W3C Data on the Web Best Practices](https://www.w3.org/TR/dwbp/) — guidance on data quality, metadata, provenance and reuse.

These references support the lesson. The approved project brief, data contract, schema, owner decisions and applicable handling requirements remain authoritative for a real dataset.
