# Module 02 · Lesson 05: Annotation-Ready Dataset Packaging and Handoff

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 02 — Data Fundamentals and Preparation  
**Lesson:** 05  
**Estimated study time:** 90–120 minutes  
**Prerequisites:** Module 02, Lessons 01–04  
**Practice data:** Synthetic examples only

## 1. Purpose

A dataset can be profiled, cleaned, validated and split correctly, yet still fail when it reaches the annotation team. Files may be missing, identifiers may be unstable, instructions may be unclear, labels may have conflicting definitions, or the annotation platform may reject the format.

This lesson teaches you to turn prepared data into a controlled, understandable and testable handoff package.

**A handoff is not simply sending a file. It is transferring a task with enough context, rules, metadata and safeguards for another person or system to perform it correctly.**

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Explain what makes a dataset annotation-ready.
2. Distinguish source data, prepared data, annotation packages and completed annotation deliveries.
3. Identify the documents, files and metadata required in a handoff.
4. Design a practical folder structure and data dictionary.
5. Define a data contract for annotation inputs and outputs.
6. Preserve stable identifiers, provenance, versions and split boundaries.
7. Check privacy, licensing, access and modality-specific asset requirements.
8. Validate a package before releasing it to annotators or an annotation platform.
9. Document acceptance criteria, ownership, escalation and sign-off.

## 3. What does annotation-ready mean?

An annotation-ready dataset is more than a clean dataset. It is a set of records that can be safely and consistently consumed by the intended annotation workflow.

A package is ready when:

- Every task record has a stable, unique identifier.
- The task purpose and scope are clear.
- Annotators have the current schema and guidelines.
- Fields, formats, allowed values and null meanings are documented.
- Media assets are present or reliably referenced and accessible.
- Records are assigned to appropriate batches without violating split or access rules.
- Privacy, consent, licensing and security requirements have been checked.
- The expected output format and acceptance criteria are explicit.
- The package has been validated and its version can be reproduced.

### Four different artefacts

| Artefact | Meaning | Example |
|---|---|---|
| Source dataset | Original collected material, retained under its source controls | Raw customer support export |
| Prepared dataset | Cleaned, standardised, profiled and appropriately split records | Validated ticket records with stable IDs |
| Annotation package | Prepared records plus task brief, schema, guidelines, manifests and batch metadata | Versioned package assigned to annotators |
| Annotation delivery | Completed labels, review outcomes and delivery metadata | Validated ticket labels with adjudication status |

Do not overwrite the source dataset with an annotation-ready copy. Preserve the source and make each transformation traceable.

## 4. The handoff package: what must be included?

A reliable package normally contains the following components. The exact set depends on task complexity and modality.

| Component | What it answers | Typical contents |
|---|---|---|
| Package README | What is this package and how is it used? | Purpose, version, owner, contents, setup steps |
| Task brief | What are we trying to accomplish? | Objective, scope, intended use, exclusions |
| Data files | What records should be annotated? | CSV, JSONL, Parquet or approved asset references |
| Data dictionary | What does each field mean? | Type, required status, allowed values, null semantics |
| Annotation schema | What labels and structures must be returned? | Label names, types, constraints, hierarchy |
| Annotation guidelines | How should decisions be made? | Definitions, decision rules, examples, edge cases |
| Batch manifest | Which records belong to which work unit? | Batch ID, record IDs, assignment metadata |
| Split manifest | Which evaluation partition does each record belong to? | Dataset version, record ID, split, group and method |
| QA plan | How will quality be checked? | Sampling, gold items, review, adjudication |
| Escalation guide | What happens when an annotator is uncertain? | Issue categories, escalation route, response expectations |
| Change log | What changed between package versions? | Version, date, change, impact, approval |
| Security instructions | What may annotators access or retain? | Approved storage, access limits, deletion/retention rules |

For a small exercise, some documents may be combined. For a production workflow, keep responsibilities and versions clear even if files are consolidated.

## 5. A practical folder structure

A predictable structure helps people find the right artefact and makes automated checks easier.

```text
northstar-ticket-annotation-v1.0/
├── README.md
├── task-brief.md
├── data/
│   ├── records.jsonl
│   └── assets/
├── schemas/
│   ├── input-schema.json
│   └── annotation-output-schema.json
├── guidelines/
│   ├── annotation-guidelines-v1.0.md
│   └── decision-examples.md
├── manifests/
│   ├── package-manifest.csv
│   ├── batch-manifest.csv
│   └── split-manifest.csv
├── qa/
│   ├── qa-plan.md
│   └── escalation-guide.md
├── examples/
│   ├── synthetic-input.json
│   └── synthetic-annotated-output.json
└── CHANGELOG.md
```

This is an illustrative structure, not a universal standard. Store only files that are needed. Do not put credentials, private client records or re-identification keys in a teaching package or public repository.

## 6. File formats and data contracts

A data contract describes what a producer promises to provide and what a consumer is entitled to expect. It reduces avoidable disagreement between data preparation, annotation operations and downstream engineering.

### 6.1 Common formats

| Format | Useful for | Watch out for |
|---|---|---|
| CSV | Simple tabular records and spreadsheet review | Quoting, delimiters, embedded newlines, type ambiguity |
| JSON | Nested objects or one complete document | Large files can be cumbersome for streaming |
| JSONL / NDJSON | One JSON object per line; convenient for annotation pipelines | Every line must be valid JSON; encoding must be consistent |
| Parquet | Columnar analytical storage and large datasets | Not every annotation tool accepts it directly |
| Image/audio/video files | Modality-specific annotation | File size, codecs, permissions, stable references and integrity |

Choose the format supported by the receiving tool and the task. Do not choose a format merely because it is familiar.

### 6.2 Define the contract

For every field, specify:

- Field name and purpose.
- Data type and format.
- Whether it is required or optional.
- Allowed values or constraints.
- Whether null is permitted and what null means.
- Whether the field is visible to annotators.
- Whether it is an identifier, instruction, source attribute or annotation target.
- Whether it contains sensitive or restricted information.

Also specify file-level rules such as UTF-8 encoding, delimiter and quoting rules, date/time format and timezone, language conventions, units, line-ending expectations, compression and maximum file or record sizes.

### 6.3 Example data dictionary

| Field | Type | Required? | Meaning / rule |
|---|---|---:|---|
| record_id | string | Yes | Stable unique ID; never use row number as identity |
| customer_group_id | string | Yes for grouped work | Pseudonymous group key used for leakage controls |
| message_text | string | Yes | Ticket text to classify |
| created_at | ISO 8601 string | Yes | Source event time with timezone |
| language | string | Yes | Language code under the project convention |
| source_version | string | Yes | Version or snapshot identifier |
| annotation_status | string | No | Operational status; not a target label |

An empty string, a missing field and a JSON null are not automatically equivalent. Define their meanings. For example, an empty string may mean “present but blank”, while null may mean “not supplied”. If the distinction matters, enforce it in validation.

## 7. Stable identifiers, provenance and versioning

### Stable identifiers

A record ID must remain stable when records are reordered, exported again or moved between batches. Do not use a spreadsheet row number as the record's identity.

Identifiers should not unnecessarily encode names, phone numbers, email addresses or other personal information. Use a project-approved opaque or pseudonymous identifier.

### Provenance

For each record, retain enough metadata to answer:

- Which source system or approved collection produced it?
- Which source snapshot or dataset version did it come from?
- Which transformations were applied?
- Which schema and guideline versions governed annotation?
- Which package and batch contained it?
- Which review or adjudication events changed its status?

Keep sensitive source details in appropriately controlled systems. A public or broadly shared manifest should use safe references rather than exposing confidential source locations or personal data.

### Versioning

Version the package as a whole and version independently changing artefacts such as schemas and guidelines.

A simple convention might be:

- **Major version:** incompatible changes, such as renaming a required field or changing label meaning.
- **Minor version:** backward-compatible additions, such as an optional metadata field or a new documented example.
- **Patch version:** corrections that do not change the task contract, such as fixing a typo.

This convention is a project policy, not a universal rule. The important point is to record what changed, when, why, who approved it and whether existing annotations need review.

Never silently replace instructions while a batch is in progress. Pause, assess impact, communicate the change and record which batch used which version.

## 8. Annotation instructions and schema alignment

The task brief, schema and guidelines must agree.

- The **task brief** explains the objective and scope.
- The **schema** defines the structure and allowed labels.
- The **guidelines** explain how to choose and apply those labels.
- The **examples** demonstrate ordinary cases, edge cases and prohibited interpretations.

### Example: ticket classification

Suppose the fictional Northstar task uses these labels:

| Label | Definition | Example evidence |
|---|---|---|
| DELIVERY | A delivery, shipment or arrival problem | “My parcel has not arrived.” |
| BILLING | A charge, invoice or payment issue | “I was charged twice.” |
| ACCOUNT | Login, password or account-access issue | “I cannot sign in.” |
| OTHER | In-scope message that fits none of the defined categories | A request unrelated to delivery, billing or access |

The guideline must explain what to do when a message mentions two issues, contains no usable information, is in an unsupported language or cannot be classified confidently. If multiple labels are allowed, the schema must represent multiple labels. If only one label is allowed, the decision rule for choosing the primary issue must be explicit.

A label name alone is not a definition. Annotators need operational criteria and examples.

## 9. Batch manifests and assignment metadata

A batch manifest links stable records to operational work units.

Example fields:

| Field | Purpose |
|---|---|
| package_version | Package version |
| batch_id | Stable batch identifier |
| record_id | Record assigned to the batch |
| task_type | Annotation task |
| schema_version | Required output schema |
| guideline_version | Instructions to follow |
| assignment_status | Prepared, assigned, in progress, submitted, reviewed |
| annotator_ref | Approved pseudonymous annotator reference, if needed |
| due_at | Deadline with timezone, if applicable |

Use a separate assignment system or access-controlled manifest for personal staff details. Do not put unnecessary personal information into a dataset package.

The batch plan should define batch size, workload expectations, assignment rules, overlap, review capacity, deadlines, reassignment and how partially completed batches are handled.

Do not break a record across batches if the task requires its full context. For example, a conversation-level annotation may need all messages from that conversation in the same work unit.

## 10. Modality-specific packaging considerations

### Text

- Preserve original text unless a documented transformation is required.
- Maintain character encoding and language metadata.
- Define whether markup, emojis, URLs and formatting are retained.
- Avoid truncation that removes context needed for the decision.

### Images

- Use stable asset IDs and approved file references.
- Specify supported formats, dimensions and any orientation rules.
- Check that files open and that annotators have permission to access them.
- Do not publish private images or expose hidden metadata unnecessarily.

### Audio

- Document codec, sample rate, channel count and duration where relevant.
- Specify language, transcription conventions, speaker labelling and timestamp rules.
- Check playback and ensure referenced audio files are accessible.

### Video

- Document codec, frame rate, duration and timestamp convention.
- Specify whether annotation is frame-based, clip-based or event-based.
- Define how frames are sampled and how timestamps map to the source.
- Check that the complete required clip or frame sequence is available.

For all media, verify that asset references resolve to the intended files. A manifest entry is not proof that the underlying media is present or usable.

## 11. Privacy, licensing and access controls

Before handoff, confirm:

1. The project has an approved purpose and authority to use the data.
2. Consent, contractual permissions, copyright and licensing conditions have been checked where applicable.
3. Personal or sensitive information has been minimised or handled under approved controls.
4. Annotators receive only the access required for their task.
5. Downloading, copying, retention and deletion rules are clear.
6. Test, gold and restricted records are protected from unauthorised access.
7. Any external platform or AI service is approved for the data classification.
8. Logs and examples do not expose confidential content.

Pseudonymisation is not the same as anonymisation. A pseudonymous record may still be personal data if it can be linked back to an individual. Follow the applicable law, contracts and organisational policies; do not assume that removing names makes a dataset safe to publish.

For training materials and public repositories, use synthetic or appropriately licensed data.

## 12. Worked example: Northstar handoff package

Northstar is preparing a fictional support-ticket classification task. The objective is to label each ticket with one primary category. The project has already completed profiling, cleaning and grouped splitting.

### 12.1 Package README excerpt

```text
Package: Northstar Ticket Classification
Package version: 1.0.0
Dataset snapshot: NS-SUPPORT-2026-10-SYNTH
Task: Assign one primary category to each ticket
Schema version: 1.0.0
Guidelines version: 1.0.0
Input format: UTF-8 JSONL
Expected output: JSONL
Data classification: Synthetic training example
Owner: Data Operations Lead
Status: Ready for pilot review
```

### 12.2 Synthetic input record

```json
{
  "record_id": "NS-TKT-00017",
  "customer_group_id": "CUST-GRP-004",
  "created_at": "2026-10-12T09:35:00Z",
  "language": "en",
  "message_text": "I was charged twice for the same order.",
  "source_version": "NS-SUPPORT-2026-10-SYNTH"
}
```

### 12.3 Expected annotation output

```json
{
  "record_id": "NS-TKT-00017",
  "label": "BILLING",
  "confidence": "high",
  "needs_review": false,
  "guideline_version": "1.0.0"
}
```

The output repeats the stable record ID so it can be joined safely to the input. It does not rely on row order. Confidence and review fields are included only because this task's output contract requires them; do not add fields that the project has not approved.

### 12.4 Example batch manifest

| package_version | batch_id | record_id | schema_version | guideline_version |
|---|---|---|---|---|
| 1.0.0 | PILOT-001 | NS-TKT-00017 | 1.0.0 | 1.0.0 |
| 1.0.0 | PILOT-001 | NS-TKT-00018 | 1.0.0 | 1.0.0 |
| 1.0.0 | PILOT-002 | NS-TKT-00019 | 1.0.0 | 1.0.0 |

### 12.5 Pilot acceptance criteria

The pilot is accepted only when:

- All records load in the intended annotation tool.
- Required fields are present and correctly typed.
- Every record has a unique, stable ID.
- Annotators can access the correct guideline version.
- The label options match the approved schema.
- The instructions cover the pilot's observed edge cases.
- Submitted outputs pass structural validation.
- Disagreements and unclear cases are logged and reviewed.
- No prohibited data or unauthorised asset is exposed.

The pilot is not accepted merely because files were uploaded successfully. The team must test the full workflow from opening an input record to exporting and validating an annotation.

## 13. Package validation before release

Use a release gate rather than relying on visual inspection alone.

### Structural checks

- Required files and folders exist.
- File names and paths follow the package convention.
- Files open and use the declared encoding and format.
- Every JSONL line parses independently.
- Required fields and data types match the input schema.
- IDs are unique where uniqueness is required.
- Manifest record IDs match the records actually included.
- Referenced assets exist and can be opened.
- Checksums or file sizes are recorded where integrity verification is required.

### Semantic checks

- Task brief, schema and guidelines describe the same task.
- Every allowed label has a definition and decision rule.
- Null, blank, unknown and not-applicable values are distinguished.
- Edge cases and escalation routes are documented.
- Split and group restrictions are preserved.
- The expected output can be joined to the input by stable ID.

### Operational and security checks

- A test import into the target annotation tool succeeds.
- A small sample has been reviewed by a human.
- Access permissions are correct.
- Gold answers and restricted partitions are protected.
- Privacy, licensing and retention requirements are met.
- Package owner and recipient are identified.
- Version and change log are complete.

### Example validation pseudocode

```python
# Illustrative checks; adapt to the actual package and schema.
assert all(record.get("record_id") for record in records)

record_ids = [record["record_id"] for record in records]
assert len(record_ids) == len(set(record_ids))

manifest_ids = [row["record_id"] for row in manifest]
assert set(manifest_ids) == set(record_ids)

allowed_labels = {"DELIVERY", "BILLING", "ACCOUNT", "OTHER"}
for annotation in sample_outputs:
    assert annotation["record_id"] in set(record_ids)
    assert annotation["label"] in allowed_labels
```

These checks illustrate basic integrity. Production validation should use a formal schema validator, report actionable errors and test all relevant constraints, not just a sample.

## 14. Handoff, acceptance and sign-off

A good handoff names both the sender and the receiver and makes acceptance observable.

| Role | Responsibility |
|---|---|
| Data preparer | Builds package and records lineage |
| Task or project owner | Approves purpose, scope and task rules |
| Annotation lead | Confirms instructions, batches and readiness |
| Annotator | Uses the assigned package version and reports blockers |
| QA reviewer | Checks outputs against schema and guidelines |
| Data or platform engineer | Confirms ingestion and export compatibility |

### Handoff record

A handoff record should capture:

- Package name and version.
- Dataset snapshot and record count.
- Included batch IDs and record counts.
- Schema and guideline versions.
- Validation report and unresolved issues.
- Access method and recipient group.
- Date/time of transfer.
- Sender and receiving owner.
- Acceptance, rejection or conditional acceptance.
- Any agreed corrective actions.

**Do not mark a package accepted while critical defects remain unresolved.** If acceptance is conditional, list the conditions, owner and deadline.

## 15. Practical lab — Build an annotation-ready package

Use synthetic Northstar-style support tickets only. You may design the package on paper or in a local folder; do not use real customer data.

### Part A — Define the task

Write a short task brief stating the objective, intended annotator, unit of annotation, scope, exclusions and expected output.

### Part B — Create the package structure

Create the folder tree from Section 5, adapting it to your task. Include a README and change log.

### Part C — Define the data contract

Create a data dictionary with at least six fields. Specify type, required status, meaning, allowed values and null behaviour.

### Part D — Create the schema and guidelines

Define at least four labels. For each label, include a definition, positive example, non-example or boundary case, and decision rule. State what to do when evidence is insufficient or multiple categories appear.

### Part E — Prepare synthetic records

Create at least 12 synthetic records in JSONL or CSV. Give each a stable unique ID. Include only fields required by your task. Keep any grouping and split metadata consistent with Lesson 04.

### Part F — Build the manifests

Create:
- A package manifest with package version, dataset snapshot, schema and guideline versions.
- A batch manifest assigning every record to a batch.
- A split reference or manifest that preserves the intended train/validation/test or other partition boundaries.

Do not mix records across restricted partitions merely to make batches equal in size.

### Part G — Design QA and escalation

Write a QA plan that specifies review method, review sample, critical errors, disagreement handling, escalation route and acceptance threshold. Explain who can see gold answers.

### Part H — Validate and hand off

Run your checks manually or with code. Record pass/fail results, defects and fixes. Write a short handoff note naming the receiving role and the conditions for acceptance.

### Part I — Reflection

In 100–150 words, explain why a clean CSV alone is not an annotation-ready package.

## 16. Quality checklist

- [ ] The source dataset is preserved separately from prepared and packaged data.
- [ ] The package has a clear purpose, owner and version.
- [ ] The task brief defines scope, exclusions and unit of annotation.
- [ ] Input and output contracts are documented.
- [ ] Stable record IDs are used; row order is not identity.
- [ ] Data dictionary defines types, required fields and null semantics.
- [ ] Schema, guidelines and examples are aligned and versioned.
- [ ] Batch and split manifests are complete and consistent.
- [ ] Media references resolve and assets are usable.
- [ ] Provenance and transformations are traceable.
- [ ] Privacy, licensing, permissions and retention are addressed.
- [ ] Gold answers and restricted data are protected.
- [ ] Structural and semantic validation has passed.
- [ ] The target tool has been tested with a sample import/export.
- [ ] QA, escalation and acceptance criteria are explicit.
- [ ] Handoff and sign-off are recorded.
- [ ] Only synthetic or appropriately licensed teaching data is committed.

## 17. Knowledge check

1. What makes a dataset annotation-ready beyond being clean?
2. Explain the difference between a prepared dataset and an annotation package.
3. Name six components of a production handoff package.
4. What is a data contract, and why does an annotation team need one?
5. Why should a row number not be used as a stable record identifier?
6. Explain the difference between a missing field, an empty string and null.
7. Why must the task brief, schema and guidelines agree?
8. What should a batch manifest record?
9. Give two packaging concerns specific to audio or video.
10. Why is pseudonymisation not necessarily anonymisation?
11. Name three structural checks and three semantic checks.
12. What evidence should be captured when a package is handed over and accepted?

## 18. Completion criteria

You complete this lesson when you can explain annotation readiness; distinguish source, prepared, package and delivery artefacts; produce a package folder structure; define a data dictionary and data contract; align a schema with practical guidelines; create stable IDs and manifests; describe privacy and modality-specific controls; validate a package; and document handoff acceptance.

**Lesson deliverable:** a synthetic annotation package containing a README, task brief, data dictionary, schema, guidelines, records, manifests, QA and escalation plan, validation report and handoff note.

## 19. Looking ahead

The next lesson should build on this handoff by examining how annotation work is ingested, configured and managed in annotation platforms: task setup, project configuration, user roles, batch assignment, workflow states and export handling.

## 20. Further reading

- [JSON Lines](https://jsonlines.org/): a practical format for records stored one JSON value per line.
- [JSON Schema](https://json-schema.org/learn/getting-started-step-by-step): defining and validating structured JSON data.
- [W3C Data on the Web Best Practices](https://www.w3.org/TR/dwbp/): metadata, data quality, identifiers and reuse.
- [Frictionless Data — Data Package](https://specs.frictionlessdata.io/data-package/): describing datasets and their resources with metadata.
- [NIST Privacy Framework](https://www.nist.gov/privacy-framework): a risk-based approach to managing privacy.

Use the project brief, approved data contract, applicable law and organisational security requirements as the authority for any real dataset. This lesson's package layout and examples are teaching patterns, not a substitute for project-specific controls.
