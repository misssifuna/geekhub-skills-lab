# Module 08 · Lesson 07: Dataset Validation, Integrity and Automated Checks

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 08 — Data Quality, Validation and Ethics  
**Lesson:** 07 — Dataset Validation, Integrity and Automated Checks  
**Estimated study time:** 3–4 hours  
**Prerequisites:** Module 08, Lessons 01–06.

## 1. Introduction

An annotation dataset can look complete while containing serious structural or logical defects. A file may parse successfully but contain missing labels, duplicate identifiers, invalid timestamps, broken references, impossible geometry, inconsistent category names or annotations that do not match the source media. A dataset can also pass every structural check and still contain incorrect human judgements.

Dataset validation is the systematic process of checking that data meets defined rules before it is accepted, transferred, used for training, analysed or released. Integrity controls protect the relationships, provenance and trustworthiness of that data. Automated checks make repeatable tests efficient, but they must be designed, maintained and interpreted responsibly.

This lesson develops a layered validation approach:
- **Structural validation:** does the dataset conform to the required schema and file format?
- **Field validation:** are values present, correctly typed and within permitted ranges?
- **Relational validation:** do identifiers and references connect correctly?
- **Semantic validation:** do fields make sense together under task rules?
- **Modality validation:** do annotations correspond to the source text, image, audio or video?
- **Provenance and integrity validation:** can the dataset's origin, version and changes be traced?
- **Release validation:** is the dataset safe and fit for its intended downstream use?

**Guiding principle:** Passing automated checks demonstrates compliance with the checks that were designed. It does not prove that every annotation is correct.

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Explain dataset validation, data integrity and data quality assurance.
2. Design layered validation rules for annotation datasets.
3. Validate schemas, required fields, data types, formats and value ranges.
4. Detect missing values, duplicates, invalid references and inconsistent relationships.
5. Apply semantic and modality-specific validation rules.
6. Use automated tests, validation reports and reproducible pipelines.
7. Distinguish hard failures, warnings and review flags.
8. Protect data integrity through identifiers, provenance, checksums and versioning.
9. Design quarantine, correction, revalidation and release workflows.
10. Explain the limitations of automated validation and the need for human review.

## 3. Validation, verification and integrity

These terms are connected but have distinct roles.

### 3.1 Dataset validation

Validation checks whether a dataset meets specified requirements. Examples:
- Required fields are present.
- Label values belong to an approved taxonomy.
- Every referenced media file exists.
- Timestamps fall within the media duration.
- Bounding boxes have positive width and height.
- Records conform to the declared schema.

### 3.2 Verification

Verification asks whether a particular output or transformation was produced according to its specification.

Examples:
- Did the export preserve every approved record?
- Did the conversion retain Unicode text correctly?
- Did a migration preserve annotation identifiers?
- Did a preprocessing step alter timestamps or coordinates?

A dataset may pass a schema check while a faulty transformation has silently changed its meaning. Verification tests the transformation and its expected behaviour.

### 3.3 Data integrity

Data integrity concerns the accuracy, consistency and trustworthiness of data throughout its lifecycle.

Integrity includes:
- **Entity integrity:** each record has a valid, unique identity.
- **Referential integrity:** references point to valid related records or assets.
- **Domain integrity:** values obey defined types, formats and ranges.
- **Semantic integrity:** relationships and combinations of values make sense.
- **Temporal integrity:** event order and time boundaries obey task rules.
- **Provenance integrity:** source, transformation and version history are traceable.

### 3.4 Quality is broader than validation

Automated validation can check whether a label is allowed. It usually cannot determine whether the label is the correct interpretation of a nuanced sentence or ambiguous image.

A complete quality system combines:
- Automated checks.
- Human review and adjudication.
- Statistical sampling.
- Guideline governance.
- Source and process controls.
- Feedback and corrective action.

## 4. Build a validation specification before writing checks

A validation script should implement an agreed specification, not invent rules on the fly.

For each rule, document:

| Specification field | What to define |
|---|---|
| Rule ID | Stable identifier |
| Rule name | Short descriptive title |
| Purpose | Risk or requirement addressed |
| Scope | Dataset, record, field or relationship |
| Condition | Exact pass/fail logic |
| Severity | Error, warning or review flag |
| Evidence | Fields or assets needed to evaluate it |
| Owner | Responsible person or team |
| Remediation | What happens when it fails |
| Version | Rule-set version and effective date |

Example rule:

- Rule ID: TIME-004.
- Name: Segment end must not exceed media duration.
- Scope: Audio segment.
- Condition: segment end time is less than or equal to source duration.
- Severity: Error.
- Remediation: Quarantine record, inspect source and correct timestamp if evidence supports it.

A rule should be specific enough that two independent implementations produce the same result.

## 5. Layer 1 — Structural and schema validation

Structural validation checks whether the dataset has the expected shape.

### 5.1 Required fields

A record may require:
- Record ID.
- Source asset ID.
- Annotation task.
- Label or annotation payload.
- Annotator or process reference.
- Guideline version.
- Creation or submission timestamp.
- Review status.

The required fields depend on the task. Define optional fields separately from required fields.

### 5.2 Data types

Examples:
- IDs are strings or UUIDs.
- Confidence is numeric within a defined scale.
- Timestamps are numeric or a standard datetime representation.
- Labels are strings or approved enumerations.
- Bounding boxes are structured numeric values.
- Lists of spans are arrays of objects.

A numeric-looking string such as "12.5" is not necessarily equivalent to a numeric value 12.5. Define whether coercion is allowed. Silent coercion can conceal malformed data.

### 5.3 Schema enforcement

A schema defines:
- Field names.
- Data types.
- Required and optional properties.
- Permitted values.
- Nested object structures.
- Array item structures.
- Constraints and version.

JSON Schema is one common option for validating JSON data. Other environments may use database constraints, typed models, Protocol Buffers, Avro, Parquet schemas or custom validators.

Example conceptual JSON record:

~~~json
{
  "record_id": "rec-00041",
  "source_asset_id": "asset-0009",
  "task": "sentiment",
  "label": "negative",
  "guideline_version": "2.1",
  "review_status": "approved"
}
~~~

This example is illustrative. A production schema must define allowed values, field types, required fields and additional-property behaviour.

### 5.4 Unknown and unexpected fields

Decide how to handle unrecognised fields:
- Reject them.
- Allow them under a controlled extension mechanism.
- Preserve them but emit a warning.
- Map them through an approved migration.

Silently discarding unknown fields can destroy information. Silently accepting arbitrary fields can permit schema drift.

## 6. Layer 2 — Field-level validation

Field-level checks examine individual values.

### 6.1 Required and null values

Distinguish:
- Field absent.
- Field present with null.
- Empty string.
- Empty list.
- Explicit unknown or not-applicable value.

These may represent different meanings. For example, an absent label may be an export defect, while an approved "unknown" label may be a valid annotation outcome.

### 6.2 Enumerated values

A category field should use values from the approved taxonomy.

Example:
- Allowed: positive, neutral, negative, mixed, unknown.
- Invalid: pos, NEGATIVE!, favourable, unless these aliases are explicitly mapped.

Avoid inconsistent case, spelling and whitespace. Prefer controlled identifiers where display labels may change.

### 6.3 Numeric ranges

Examples:
- Confidence score between 0 and 1.
- Frame index is a non-negative integer.
- Duration is greater than zero.
- Review score is within the rubric's defined scale.

Range validation must reflect the actual task. Do not impose a generic confidence scale on a project that uses a different definition.

### 6.4 String and format checks

Examples:
- UUID format.
- ISO 8601 timestamps.
- Language tags.
- URL or URI format where required.
- Maximum text length.
- Permitted character constraints.

Format validation confirms shape, not necessarily that the value is real or accessible.

## 7. Layer 3 — Entity, uniqueness and referential integrity

### 7.1 Unique identifiers

Each record should have a stable identity within its defined namespace.

Check:
- Duplicate record IDs.
- Duplicate annotation IDs.
- Reused asset IDs where uniqueness is required.
- ID collisions across imported batches.
- Missing IDs after transformations.

Do not assume that two identical text strings are duplicate records. Distinct source occurrences may legitimately contain identical content.

### 7.2 Referential integrity

A reference is valid only if its target exists and is appropriate.

Examples:
- Every annotation references an existing source asset.
- Every segment references an existing media file.
- Every track references a valid video and track identity.
- Every span belongs to the correct source record.
- Every adjudication record references an existing original annotation.
- Every label ID maps to an approved taxonomy version.

A dangling reference is a record that points to something missing or invalid.

### 7.3 Parent-child relationships

Check:
- Every child references a valid parent.
- Parent-child relationships obey the permitted hierarchy.
- Deleted or superseded parents are handled correctly.
- Nested annotation structures do not contain invalid cycles if cycles are prohibited.

### 7.4 Duplicate detection

Exact duplicate detection can compare stable IDs or canonicalised content. Near-duplicate detection may require similarity methods and human review.

Duplicate checks must consider task design:
- Two annotations of the same source may be intentional independent submissions.
- Repeated video frames may be expected.
- A source asset may legitimately have multiple annotation versions.
- A duplicated export row may be an actual defect.

Define what constitutes an invalid duplicate in context.

## 8. Layer 4 — Semantic and cross-field validation

Semantic validation checks whether fields make sense together.

Examples:
- If review status is approved, a reviewer reference may be required.
- If label is unknown, a reason code may be required.
- If a segment is marked non-speech, a transcript field may be prohibited or handled specially.
- If an entity type is person, an incompatible entity subtype may be invalid.
- If a record is marked out-of-scope, ordinary task labels may not be required.
- If an annotation is rejected, an approved rejection reason may be required.

### 8.1 Conditional requirements

A field may be required only under certain conditions.

Example:
- When status = adjudicated, adjudicator ID and decision rationale must be present.
- When outcome = abstain, uncertainty reason must be present.
- When object visibility = occluded, occlusion metadata may be required.

### 8.2 Cross-record consistency

Examples:
- A track ID should not refer to two different objects in the same sequence when identity rules prohibit it.
- All records in a batch should use the declared schema version.
- A taxonomy label should exist in the taxonomy version recorded for that annotation.
- A source asset's language metadata should be compatible with the task configuration.

### 8.3 Semantic checks are not all deterministic

Some semantic rules can be automated exactly. Others produce review flags rather than definitive errors.

For example, a sentiment label may be unusual given the words in a sentence, but sarcasm or context may justify it. An automated system can flag the item for review; it should not automatically overwrite the human label unless the rule is genuinely deterministic and authorised.

## 9. Layer 5 — Modality-specific validation

### 9.1 Text and NLP datasets

Checks may include:
- Character offsets fall within source text length.
- Span start is less than span end.
- Token offsets use the declared indexing convention.
- Entity spans point to the intended text.
- Overlapping spans follow the task's nesting rules.
- Coreference references point to valid mentions.
- Sentence or document IDs exist.
- Unicode normalisation and encoding are preserved.

**Offset convention matters.** A dataset must specify whether offsets are zero-based or one-based, and whether end positions are inclusive or exclusive. Mixing conventions can shift every annotation.

### 9.2 Image datasets

Checks may include:
- Image file exists and is readable.
- Dimensions match metadata.
- Bounding box coordinates are within image bounds.
- Width and height are positive.
- Polygon contains sufficient valid points.
- Keypoint visibility values use approved codes.
- Segmentation masks match the image dimensions.
- Object IDs are unique within the required scope.
- Label IDs exist in the approved taxonomy.

For a box represented by \((x_{min},y_{min},x_{max},y_{max})\), basic checks include:

\[
0\leq x_{min}<x_{max}\leq W
\]

\[
0\leq y_{min}<y_{max}\leq H
\]

where \(W\) and \(H\) are image width and height in the declared coordinate system.

Normalised coordinates require a different permitted range, typically 0 to 1. Do not mix pixel coordinates and normalised coordinates.

### 9.3 Audio datasets

Checks may include:
- Audio asset exists and can be decoded.
- Sample rate and channel metadata are valid.
- Segment start is non-negative.
- Segment end is greater than start.
- Segment end does not exceed audio duration.
- Speaker IDs exist in the recording's speaker registry.
- Overlap is permitted or prohibited according to task rules.
- Transcript and event labels follow the schema.
- Timestamps use a consistent time unit.

Example:

\[
0\leq t_{start}<t_{end}\leq T
\]

where \(T\) is the audio duration.

### 9.4 Video datasets

Checks may include:
- Video file is accessible.
- Frame indices fall within the video.
- Timestamps are within duration.
- Frame timestamps are consistent with the declared frame-rate model.
- Track IDs are valid and scoped correctly.
- Bounding boxes fit the relevant frame dimensions.
- Track start and end order is valid.
- Event segments obey temporal rules.
- Missing frames or discontinuities are handled explicitly.

Variable frame-rate video requires care. Do not assume frame number multiplied by a nominal frame duration always produces the correct presentation timestamp.

### 9.5 LLM and AI evaluation datasets

Checks may include:
- Prompt, response and context references are present.
- Rubric and policy versions are recorded.
- Preference pairs contain the required candidates.
- Ranking values are within allowed ranges.
- Tool calls and results use valid structures.
- Evaluation labels belong to the approved rubric.
- Refusal or safety outcomes include required evidence references.
- Grounding references point to the supplied context where required.
- Evaluation records are linked to the correct model or system version.

An automated structural check cannot establish that an answer is factually correct or that a refusal is appropriate. Those are evaluation judgements requiring evidence and task-specific review.

## 10. Layer 6 — Provenance, lineage and version integrity

A trustworthy dataset should be traceable from source to released output.

### 10.1 Provenance metadata

Useful metadata may include:
- Dataset ID and version.
- Source asset ID or secure reference.
- Collection or ingestion date.
- Annotation task and schema version.
- Guideline version.
- Tool and export version.
- Annotation or processing actor.
- Review and adjudication references.
- Transformation history.
- Release identifier.

Collect only metadata needed for legitimate operational, audit and governance purposes. Avoid unnecessary personal information.

### 10.2 Data lineage

Lineage describes how data moves and changes through a workflow.

Example:

~~~text
Source assets
    |
    v
Ingestion and metadata checks
    |
    v
Annotation platform
    |
    v
Independent review and adjudication
    |
    v
Normalisation and transformation
    |
    v
Automated validation
    |
    v
Approved dataset release
~~~

Each transformation should be documented and reproducible where feasible.

### 10.3 Versioning

Version separately where appropriate:
- Dataset release.
- Schema.
- Annotation guidelines.
- Label taxonomy.
- Validation rule set.
- Tool and transformation code.

A dataset version alone may not tell a reviewer which rules were applied. Preserve the full compatibility context.

### 10.4 Checksums and file integrity

A cryptographic hash such as SHA-256 can help detect whether a file has changed.

For a file \(F\):

\[
h=SHA256(F)
\]

A later hash can be compared with the recorded value. If the hashes differ, the file bytes differ.

A checksum does not prove that the original file was correct, authorised or free from malicious content. It helps detect changes relative to a trusted recorded value.

### 10.5 Immutable audit records

For important events, preserve an append-only or otherwise controlled audit history:
- Who or what performed the action.
- What changed.
- When it changed.
- Which version was involved.
- Why the change occurred.
- Which approval or ticket authorised it.

Restrict access to audit logs and protect them from unauthorised alteration.

## 11. Automated validation architecture

A reliable validation system should be modular, reproducible and observable.

### 11.1 Typical pipeline

1. **Ingest:** receive dataset and metadata.
2. **Register:** assign dataset, batch and version identifiers.
3. **Preflight:** check file presence, readability, encoding and size.
4. **Parse:** load data using the declared format.
5. **Schema validation:** enforce structure and types.
6. **Field validation:** check required values and domains.
7. **Relational validation:** check keys, references and uniqueness.
8. **Semantic validation:** apply cross-field and task rules.
9. **Modality validation:** check source and annotation geometry or timing.
10. **Provenance validation:** confirm required lineage and version metadata.
11. **Report:** produce a machine-readable and human-readable result.
12. **Route:** pass, warn, quarantine or reject according to policy.
13. **Correct and revalidate:** rerun the same versioned checks.
14. **Release:** approve only when required gates pass.

### 11.2 Validation result categories

Use clear outcomes:

- **Pass:** all applicable checks passed.
- **Warning:** a condition deserves attention but does not automatically block release.
- **Review required:** automated checks cannot decide; human assessment is needed.
- **Error:** a defined requirement failed.
- **Critical failure:** a high-consequence condition requires containment or escalation.
- **Not evaluated:** the check could not run because required evidence or tooling was unavailable.

Do not treat a skipped check as a pass.

### 11.3 Hard failures versus warnings

Examples of likely hard failures:
- Duplicate primary key.
- Invalid JSON that cannot be parsed.
- Missing mandatory source asset.
- Timestamp outside the permitted media duration.
- Label value absent from the required taxonomy.

Examples of possible warnings or review flags:
- Unusually long text.
- Rare label combination.
- Low confidence.
- Unusually large bounding box.
- Unexpected but permitted speaker overlap.

Severity depends on the project specification. A warning should have an owner and a defined disposition; otherwise warnings become ignored noise.

## 12. Test design and automated checks

### 12.1 Unit tests

Test individual validation functions.

Examples:
- Does the timestamp validator reject a negative start?
- Does the coordinate validator reject a box outside image bounds?
- Does the label validator reject an unknown category?
- Does the unique-ID validator detect duplicates?

### 12.2 Integration tests

Test connected components together:
- Can the pipeline load the schema?
- Does the parser preserve Unicode text?
- Does the exporter preserve record IDs?
- Does the validation report link to the correct records?
- Does a quarantine result prevent an unauthorised release?

### 12.3 Regression tests

A regression test checks that a previously fixed defect does not return.

Maintain synthetic test fixtures for known problems:
- Off-by-one text offsets.
- Duplicate IDs.
- Invalid timestamps.
- Missing asset references.
- Unexpected nulls.
- Malformed nested structures.

### 12.4 Property-based and boundary testing

Test general properties across many generated inputs.

Examples:
- A valid timestamp interval must always have end greater than start.
- A normalised coordinate must remain in the declared range.
- A valid record ID must be unique within its required namespace.
- A valid span must not exceed the source length.

Boundary tests should include:
- Minimum and maximum permitted values.
- Empty and missing fields.
- Single-character spans.
- Zero-duration and maximum-duration cases.
- Very large arrays or files.
- Unicode and multi-byte characters.
- Unexpected ordering and duplicates.

### 12.5 Test the validator itself

Validation code can contain bugs. Test it with:
- Known-valid examples.
- Known-invalid examples.
- Boundary cases.
- Historical defects.
- Different schema versions.
- Deliberately malformed files.

A validator that has never been tested against known failures should not be treated as a reliable gate.

## 13. Validation reports and defect triage

A validation report should help a person understand and act on failures.

Useful fields:
- Dataset and batch ID.
- Dataset version.
- Schema and rule-set versions.
- Run ID and timestamp.
- Number of records examined.
- Number of checks executed.
- Pass, warning, review and failure counts.
- Rule ID for each finding.
- Record or secure asset reference.
- Severity.
- Evidence or field path.
- Suggested remediation.
- Validation software version.

### 13.1 Summary versus finding counts

Distinguish:
- Number of records with at least one issue.
- Number of issue occurrences.
- Number of failed validation rules.
- Number of critical failures.

One record can fail several rules. Do not add finding counts and call the result the number of defective records.

### 13.2 Triage

A sensible triage order is:
1. Critical privacy, safety or security exposure.
2. Data loss, corruption or broken provenance.
3. Defects that affect many records or downstream interpretation.
4. Structural and referential failures.
5. Local field errors.
6. Warnings and improvement opportunities.

The exact order should reflect the project's risk policy.

### 13.3 Root cause and corrective action

For each recurring failure, investigate:
- Source or ingestion.
- Annotation instructions.
- Annotator training.
- Tool behaviour.
- Transformation code.
- Schema migration.
- Export or integration.
- Review and release controls.

Correct the cause where possible. Repeatedly patching individual records without addressing a systemic issue is not a durable solution.

## 14. Quarantine, correction and release gates

### 14.1 Quarantine

Quarantine isolates records or batches that should not proceed until reviewed.

Examples:
- A batch contains invalid references.
- A file checksum differs from the trusted manifest.
- A critical policy field is missing.
- A transformation unexpectedly changes record counts.
- A validation run cannot determine whether the export is complete.

Quarantine should preserve the original input and record the reason. Avoid silently deleting problematic records.

### 14.2 Correction

Corrections should:
- Be authorised.
- Preserve original values or history where required.
- Record who or what made the change.
- Link to a defect or adjudication case.
- Use the approved guideline and schema version.
- Trigger revalidation.

### 14.3 Release gates

A release gate defines conditions that must be met before publication or downstream handoff.

Example gates:
- Schema validation passes.
- No unresolved critical failures.
- Referential integrity passes.
- Required provenance metadata is present.
- All mandatory review outcomes are complete.
- Known warnings have documented disposition.
- Dataset version and manifest are recorded.
- Release owner approves.

A release gate is a governance control. A green automated status must not bypass required human approvals.

### 14.4 Revalidation

After a correction or transformation:
- Rerun affected checks.
- Rerun dependent checks where a change may have downstream effects.
- Compare record counts and key distributions.
- Confirm that previously valid records remain valid.
- Record the new run and output version.

Do not simply edit the validation report to mark an issue resolved. Re-run the test against the corrected dataset.

## 15. Security, privacy and responsible validation

Validation pipelines process potentially sensitive source material and annotations.

Good practice includes:
- Apply least-privilege access.
- Avoid printing personal or confidential content into general logs.
- Use secure asset references instead of duplicating source files in reports.
- Protect temporary files and intermediate exports.
- Encrypt data in transit and at rest according to policy.
- Define retention and deletion schedules.
- Separate production and test data.
- Use synthetic fixtures for development where possible.
- Review third-party validation services before sending data to them.
- Record access and release approvals.

A validation report should reveal enough to diagnose the problem without unnecessarily exposing the underlying sensitive content.

## 16. Practical labs

Use synthetic data only. Do not place private learner, client or personal information into practice files.

### Lab 1 — Write a validation specification

Design at least 12 validation rules for a text annotation dataset.

Include:
- Three schema or field rules.
- Two uniqueness or reference rules.
- Three semantic or cross-field rules.
- Two provenance rules.
- Two release rules.

For every rule, define an ID, purpose, condition, severity and remediation.

### Lab 2 — Inspect a synthetic dataset

Consider these records:

~~~json
[
  {
    "record_id": "r-001",
    "source_asset_id": "a-001",
    "label": "positive",
    "guideline_version": "1.0"
  },
  {
    "record_id": "r-001",
    "source_asset_id": "a-002",
    "label": "neutral",
    "guideline_version": "1.0"
  },
  {
    "record_id": "r-003",
    "source_asset_id": "a-404",
    "label": "unknown_label",
    "guideline_version": "1.0"
  },
  {
    "record_id": "r-004",
    "source_asset_id": "a-004",
    "label": null,
    "guideline_version": null
  }
]
~~~

Assume:
- Record IDs must be unique.
- Every source asset must exist.
- Allowed labels are positive, neutral, negative and unknown.
- Guideline version is required.
- Label cannot be null.

Identify every detectable defect. Classify each by validation layer and severity. State which external asset checks require access to the asset registry.

### Lab 3 — Validate image geometry

A source image has width 640 pixels and height 480 pixels. The dataset contains these boxes in pixel coordinates:

1. (10, 20, 200, 300)
2. (100, 50, 100, 200)
3. (-5, 10, 60, 80)
4. (500, 400, 700, 470)

For each box, test:
- Positive width and height.
- Non-negative minimum coordinates.
- Maximum coordinates within image dimensions.
- Correct ordering.

Identify valid and invalid boxes and explain the relevant rule.

### Lab 4 — Validate audio intervals

An audio file has duration 12.5 seconds. Consider:

| Segment | Start | End |
|---|---:|---:|
| A | 0.0 | 1.2 |
| B | 1.2 | 2.4 |
| C | 4.5 | 4.1 |
| D | -0.1 | 0.7 |
| E | 11.9 | 12.8 |

Identify:
- Valid intervals.
- Negative timestamps.
- Reversed or zero-length intervals.
- End times beyond media duration.
- Any overlap or gap questions that need task-specific policy.

### Lab 5 — Design automated tests

Write pseudocode or actual code for validators that check:
- Unique record IDs.
- Required fields.
- Approved labels.
- Valid text spans.
- Valid timestamp intervals.
- Existing source asset references.

Include at least one known-valid, known-invalid and boundary test for each validator.

### Lab 6 — Create a validation pipeline

Design a pipeline for a video annotation dataset from ingestion to release.

Include:
- Schema and format checks.
- Asset checks.
- Frame and timestamp validation.
- Track identity checks.
- Provenance and version checks.
- Validation report.
- Quarantine conditions.
- Correction and revalidation.
- Human release approval.

Identify which checks are deterministic and which should create review flags.

### Lab 7 — Build a release-readiness report

Create a synthetic report with:
- Dataset and version.
- Total records.
- Number of records with issues.
- Total findings.
- Critical, major and minor counts.
- Checks passed, failed and not evaluated.
- Open remediation items.
- Guideline, schema and rule-set versions.
- Final release recommendation and rationale.

Explain why a dataset with zero structural errors may still require annotation quality review.

## 17. Knowledge check

1. What is the difference between schema validation and semantic validation?
2. Why is a valid JSON file not necessarily a valid annotation dataset?
3. What is entity integrity?
4. What is referential integrity?
5. Why should missing, null, empty and unknown values be distinguished?
6. Why should a validator not silently coerce unexpected values?
7. What is the difference between a hard failure and a review flag?
8. Why must text offset conventions be documented?
9. Give two examples of modality-specific validation.
10. What does a checksum establish, and what does it not establish?
11. Why should validation rules be versioned?
12. What is the purpose of regression tests?
13. Why should a not-evaluated check not be counted as passed?
14. What is quarantine, and why should original inputs be preserved?
15. Why is human review still necessary after automated validation passes?

### Answer key with explanations

1. **Schema validation checks structure, types and declared constraints; semantic validation checks whether values and relationships make sense under task rules.** A record can be structurally valid but semantically contradictory.
2. **JSON parsing only confirms that the content is syntactically valid JSON.** It does not establish required fields, approved labels, valid references or correct annotations.
3. **Entity integrity ensures that each record has a valid identity**, usually a unique primary key within its namespace.
4. **Referential integrity ensures that references point to valid existing entities or assets.** It prevents dangling links.
5. **They can represent different operational states.** An absent required field may be a defect, while unknown may be an approved annotation outcome.
6. **Silent coercion can hide malformed data and alter meaning.** Conversion rules should be explicit and logged.
7. **A hard failure violates a defined requirement; a review flag identifies a case that needs human judgement or additional evidence.**
8. **Zero-based versus one-based indexing and inclusive versus exclusive end positions change where spans point.** Mixing conventions creates systematic errors.
9. **Examples:** bounding boxes must fit image dimensions; audio segment end must not exceed media duration; text spans must fit source length.
10. **A checksum helps detect byte-level changes relative to a trusted recorded hash.** It does not prove correctness, authorisation or absence of malicious content.
11. **Versioning makes checks reproducible and clarifies which rules governed a dataset release.** It also supports migration and audit.
12. **Regression tests confirm that known defects do not reappear after code or rule changes.**
13. **A check that did not run provides no evidence of passing.** It must be reported transparently.
14. **Quarantine isolates questionable data from normal release flow while it is investigated.** Preserving originals supports recovery and audit.
15. **Automated checks cannot reliably resolve every nuanced interpretation or assess all forms of factual correctness.** Human judgement, sampling and adjudication remain essential.

## 18. Common mistakes to avoid

- Treating parse success as dataset validity.
- Writing validation rules without an approved specification.
- Confusing annotation taxonomy values with error categories.
- Assuming all missing and null values mean the same thing.
- Allowing silent type conversion.
- Checking record IDs without defining their uniqueness scope.
- Ignoring dangling asset and annotation references.
- Validating coordinates without knowing the coordinate system.
- Mixing inclusive and exclusive text offsets.
- Assuming nominal frame rate is sufficient for all video timestamps.
- Treating heuristic anomaly flags as confirmed errors.
- Counting skipped checks as passed.
- Updating rules without version control.
- Editing reports instead of rerunning validation.
- Releasing a batch with unresolved critical defects.
- Exposing sensitive source content in logs.
- Assuming automated validation proves annotation correctness.

## 19. Professional checklist

Before validation:
- [ ] Population, dataset version and intended use are defined.
- [ ] Schema and taxonomy versions are known.
- [ ] Validation rules have owners and documented conditions.
- [ ] Source assets and reference registries are accessible.
- [ ] Sensitive data handling requirements are defined.

During validation:
- [ ] Files parse using the declared format.
- [ ] Required fields and data types are checked.
- [ ] Values and enumerations are checked.
- [ ] Identifiers and references are validated.
- [ ] Cross-field and modality-specific rules are applied.
- [ ] Provenance and version metadata are checked.
- [ ] Warnings, failures and skipped checks are distinguished.
- [ ] Reports do not expose unnecessary sensitive content.

Before release:
- [ ] Critical failures are resolved or release is blocked.
- [ ] Corrections are traceable.
- [ ] Affected checks have been rerun.
- [ ] Record counts and key distributions are reconciled.
- [ ] Open warnings have documented dispositions.
- [ ] Required human review and approvals are complete.
- [ ] Dataset manifest and version are recorded.
- [ ] Release decision is documented.

## 20. Completion criteria

You have completed this lesson when you can:

1. Design a layered validation specification.
2. Validate schema, field, uniqueness and referential constraints.
3. Write semantic and modality-specific validation rules.
4. Explain provenance, lineage, checksums and version control.
5. Design automated unit, integration, regression and boundary tests.
6. Interpret validation reports without confusing findings and defective records.
7. Implement quarantine, correction, revalidation and release gates.
8. Explain why automated checks complement rather than replace human quality review.

## 21. Further reading

- JSON Schema. *The JSON Schema Specification* — structural validation of JSON documents.
- W3C. *Data on the Web Best Practices* — metadata, provenance, quality and reuse.
- W3C. *PROV-O: The PROV Ontology* — provenance representation.
- ISO 8000 series. *Data quality* — data quality concepts and management.
- ISO/IEC 25012:2008. *Software engineering — Software product Quality Requirements and Evaluation (SQuaRE) — Data quality model.*
- NIST. *Secure Software Development Framework (SSDF)* — secure development and verification practices.
- NIST/SEMATECH. *e-Handbook of Statistical Methods* — process quality and measurement.

**Next lesson:** Module 08 · Lesson 08 — Bias, Fairness and Representation in Annotated Data.
