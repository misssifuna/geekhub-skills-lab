# Module 09, Lesson 08 — Data Formats, Interoperability and Export

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 09 — Annotation Tools and Professional Workflows  
**Lesson:** 08 of 10  
**Level:** Foundational to professional  
**Focus:** Structured annotation data, common formats, schema design, conversion, interoperability, export validation and reliable handoff

## 1. Lesson purpose

Annotation work does not end when a label is applied. The resulting data must be represented, stored, exchanged, validated and understood by another person or system. A carefully annotated dataset can become unusable if an export loses identifiers, changes coordinate systems, drops timestamps, breaks relationships or silently changes label meanings.

This lesson explores how annotation data is structured and moved between tools. It introduces common file formats and data representations, explains schema and metadata design, and develops a practical approach to import, conversion, export and handoff. The focus is vendor-neutral: specific platforms may use different names and extensions, but the underlying data-management principles are transferable.

The central principle is simple: **an export is not successful merely because a file was downloaded. It is successful when the receiving system can interpret the data correctly and the required information has been preserved.**

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Explain the relationship between data formats, schemas and annotation guidelines.
2. Distinguish source data, annotations, metadata, identifiers and derived outputs.
3. Recognise common formats such as CSV, JSON, JSONL, XML and Parquet.
4. Explain how image, audio, video, text and LLM annotations are represented.
5. Design a schema with stable identifiers and explicit field definitions.
6. Preserve relationships, timestamps, coordinates, units and provenance during conversion.
7. Identify common interoperability failures and format-specific risks.
8. Validate imports and exports using structural, semantic and operational checks.
9. Document transformations and maintain reproducible data handoffs.
10. Produce a traceable export package suitable for downstream use.

## 3. Core vocabulary

| Term | Meaning |
|---|---|
| Data format | Representation used to encode and store data, such as JSON or CSV. |
| Schema | Formal structure, fields, types, constraints and relationships expected in a dataset. |
| Annotation guideline | Instructions defining how labels should be applied. |
| Record | A logical unit, such as one document, image, audio segment or evaluation item. |
| Field | A named attribute in a record. |
| Identifier | A value used to identify a record or entity consistently. |
| Primary key | A field or combination of fields that uniquely identifies a record. |
| Foreign key | A field that references a record in another dataset or table. |
| Metadata | Information describing data, origin, configuration or processing. |
| Serialization | Converting structured data into a storable or transferable representation. |
| Deserialization | Reading a serialized representation back into structured data. |
| Transformation | A documented change to data structure or values. |
| Interoperability | Ability of systems to exchange and correctly interpret data. |
| Data contract | Agreement defining structure, meaning, constraints and exchange expectations. |
| Provenance | Information about where data came from and how it was created or changed. |
| Round-trip test | Exporting data and importing it again to check whether important information survives. |
| Schema validation | Checking whether records conform to a defined structure and constraints. |
| Semantic validation | Checking whether values and relationships make sense in the task context. |
| Manifest | A file describing the contents and properties of a data package. |

## 4. Format, schema and guideline: three different layers

These terms are related but should not be confused.

### 4.1 Annotation guideline: what the labels mean

The guideline tells annotators how to make decisions.

Example:
- Label a message as REQUEST when the speaker asks another person or system to do something.
- Label it as INFORMATION when it primarily provides facts without requesting action.
- If both are present, follow the project's precedence rule or use multiple labels if allowed.

The guideline governs interpretation.

### 4.2 Schema: how the annotation is represented

The schema defines fields and constraints.

Example:
- record_id: string, required, unique.
- text: string, required.
- label: controlled category, required.
- annotator_id: string, required under project policy.
- guideline_version: string, required.

The schema governs structure and valid values.

### 4.3 Format: how the data is encoded

The format determines how structured information is written to a file or transmitted.

Examples:
- CSV: rows and columns.
- JSON: structured objects and arrays.
- JSONL: one JSON object per line.
- XML: nested elements and attributes.
- Parquet: columnar storage designed for efficient analytical workloads.

A JSON file can contain an invalid schema. A valid schema can be serialised into different formats. Neither a file extension nor a successful parse proves that annotation decisions follow the guideline.

## 5. Common data formats

### 5.1 CSV

Comma-Separated Values is a simple tabular format.

~~~csv
record_id,text,label,annotator_id
TXT-001,"Please send the report",REQUEST,ANN-01
TXT-002,"The office closes at five",INFORMATION,ANN-02
~~~

Strengths:
- Easy to inspect in spreadsheet applications.
- Widely supported.
- Suitable for flat, tabular records.
- Convenient for simple imports and exports.

Limitations:
- Nested structures are awkward.
- Arrays and complex relationships require conventions.
- Delimiters, quotation marks, line breaks and character encoding can cause errors.
- Empty values can be ambiguous.
- Data types are not strongly enforced by the format itself.

Use CSV when records are genuinely tabular and the receiving system agrees on column names, types and escaping rules.

### 5.2 JSON

JavaScript Object Notation represents structured objects, arrays, strings, numbers, booleans and null values.

~~~json
{
  "record_id": "IMG-0007",
  "asset": {
    "file_name": "sample-0007.jpg",
    "width": 1280,
    "height": 720
  },
  "annotations": [
    {
      "annotation_id": "ANN-001",
      "label": "bicycle",
      "bbox": {
        "x": 120,
        "y": 85,
        "width": 240,
        "height": 180
      }
    }
  ]
}
~~~

Strengths:
- Supports nested structures.
- Human-readable.
- Common in APIs and annotation platforms.
- Suitable for relationships and structured metadata.

Limitations:
- A single large JSON document may be expensive to process as a whole.
- The format does not enforce a schema without an additional validation layer.
- Numeric precision and conventions must be agreed.
- Different systems may interpret optional fields differently.

### 5.3 JSON Lines (JSONL or NDJSON)

JSONL stores one complete JSON value per line, commonly one object per line.

~~~json
{"record_id":"TXT-001","text":"Please send the report","label":"REQUEST"}
{"record_id":"TXT-002","text":"The office closes at five","label":"INFORMATION"}
{"record_id":"TXT-003","text":"Can you call tomorrow?","label":"REQUEST"}
~~~

Strengths:
- Supports streaming and incremental processing.
- Works well for large collections of independent records.
- Easy to append and process line by line.
- Common in machine-learning datasets and evaluation pipelines.

Limitations:
- Each line must be valid JSON.
- Relationships across records need explicit identifiers.
- A malformed line can disrupt processing if errors are not handled.

### 5.4 XML

Extensible Markup Language represents structured data using elements and attributes.

~~~xml
<annotation record_id="TXT-001">
  <text>Please send the report</text>
  <label>REQUEST</label>
  <annotator id="ANN-01"/>
</annotation>
~~~

Strengths:
- Supports nested structures and attributes.
- Can be validated using formal schema technologies.
- Used in document, linguistic and enterprise data workflows.

Limitations:
- More verbose than many alternatives.
- Namespaces and schema versions can complicate processing.
- Different XML conventions may represent similar data differently.

### 5.5 Parquet

Parquet is a columnar storage format commonly used in analytics and large-scale data processing.

Strengths:
- Efficient for column-oriented queries.
- Supports typed, structured data.
- Can reduce storage and processing costs for suitable workloads.
- Integrates with many data engineering tools.

Limitations:
- Not intended for casual manual editing.
- Requires compatible tools to inspect.
- Nested data support and type mappings must be considered during exchange.
- A Parquet file still needs a documented schema and meaning.

### 5.6 Other representations

Depending on the task, you may encounter:
- TSV: tab-separated tabular data.
- YAML: human-readable configuration and structured data.
- SQL tables: relational records and constraints.
- GeoJSON: geographic features and coordinates.
- WebVTT and SRT: timed text and subtitle representations.
- WAV and FLAC: audio containers or encodings.
- PNG, JPEG and TIFF: image file formats.
- MP4 and other media containers: video and audio streams.
- COCO-style JSON: image annotation structures used in computer vision workflows.
- VOC-style XML: object detection annotation representation.
- Platform-specific exports: tool-defined task and annotation structures.

A format's popularity does not make it right for every workflow. Select based on task requirements, downstream compatibility, scale, validation and governance.

## 6. Designing a reliable annotation schema

A schema is a data contract. It should be understandable by annotators, reviewers, engineers and receiving systems.

### 6.1 Define the record unit

First decide what one record represents:
- One text message.
- One document.
- One entity span.
- One image.
- One object inside an image.
- One audio segment.
- One video frame.
- One tracked object across frames.
- One model response.
- One pairwise preference decision.

Do not mix record units without a clear parent-child structure. An image record and each object annotation within it are different entities.

### 6.2 Use stable identifiers

IDs should be unique within their defined scope and should not depend on mutable properties such as a person's display name or a file's current folder position.

Illustrative ID patterns:
- DOC-000145
- IMG-000072
- AUD-000031
- VID-000019
- EVAL-000204

A project may use UUIDs or another scheme. Essential properties are uniqueness, stability and documented scope.

### 6.3 Separate source, annotation and review records

A useful conceptual design separates:
1. Source asset or input.
2. Annotation record.
3. Review or adjudication record.
4. Export or processing event.

This avoids overwriting the original source when an annotation changes and preserves the history of decisions.

### 6.4 Define every field

For each field, document:
- Name and meaning.
- Data type.
- Required or optional status.
- Allowed values or range.
- Null and missing-value behaviour.
- Units and coordinate convention where applicable.
- Example and validation rule.
- Whether the field contains sensitive information.

### 6.5 Example schema specification

| Field | Type | Required | Rule |
|---|---|---:|---|
| record_id | string | Yes | Unique and stable. |
| asset_uri | string | Yes | Approved location or reference. |
| task_type | enum | Yes | Must match an approved task type. |
| label | enum | Yes | Must exist in the versioned taxonomy. |
| annotator_id | string | Policy-dependent | Use approved pseudonymous identifier. |
| guideline_version | string | Yes | Must resolve to an approved version. |
| created_at | timestamp | Yes | ISO 8601 convention agreed by project. |
| review_status | enum | Yes | Must use controlled values. |
| confidence | number or enum | Optional | Definition and scale documented. |

Avoid vague fields such as misc, other_info or score unless their meaning and allowed values are clearly specified.

## 7. Identifiers and relationships

Many annotation datasets are relational even when stored in JSON or CSV.

### 7.1 Parent-child relationships

Examples:
- One video asset has many frame records.
- One frame has many object annotations.
- One tracked object has observations across many frames.
- One prompt has multiple candidate responses.
- One evaluation item has multiple evaluator judgements.

Represent these relationships explicitly using stable IDs.

### 7.2 Referential integrity

If an annotation references asset_id VID-00019, that asset must exist in the asset collection or approved external catalogue.

Validation should check:
- Referenced IDs exist.
- IDs are unique where required.
- Parent-child relationships are valid.
- Deleted or superseded records are handled according to policy.
- Relationship cardinality matches the schema.

### 7.3 Avoid fragile positional relationships

Do not rely on "the third row in the other file" or "the second object in the array" as a permanent identity. Sorting and filtering can change positions. Use explicit IDs.

## 8. Text annotation representation

Text tasks often require character spans, token positions, labels and relationships.

### 8.1 Span annotations

~~~json
{
  "record_id": "TXT-010",
  "text": "Amina joined GeekHub in Nairobi.",
  "entities": [
    {
      "entity_id": "ENT-001",
      "start": 0,
      "end": 5,
      "text": "Amina",
      "label": "PERSON"
    },
    {
      "entity_id": "ENT-002",
      "start": 13,
      "end": 20,
      "text": "GeekHub",
      "label": "ORGANIZATION"
    },
    {
      "entity_id": "ENT-003",
      "start": 24,
      "end": 31,
      "text": "Nairobi",
      "label": "LOCATION"
    }
  ],
  "offset_unit": "unicode_code_point",
  "offset_convention": "start_inclusive_end_exclusive"
}
~~~

The example uses zero-based offsets with an inclusive start and exclusive end. Real systems may use different conventions, such as UTF-8 byte offsets, UTF-16 code units or token indices.

### 8.2 Offset hazards

Offsets can break when:
- Text is normalised after annotation.
- Newline characters are converted.
- Unicode characters are counted differently.
- Whitespace is trimmed.
- Tokenisation changes.
- Text is translated or edited.

Preserve the exact source text or a content hash and document the offset unit and convention.

### 8.3 Token-level annotations

Token tasks may require token text, token index, character start and end, label, sequence or sentence ID, and a BIO or other tagging convention.

Do not assume token boundaries from one tokenizer will match another tokenizer.

### 8.4 Text export checks

- Every span lies within the source text.
- Start is less than or equal to end according to the task convention.
- Stored text matches the selected source substring where applicable.
- Labels exist in the taxonomy.
- Overlap rules are respected.
- Token and character offsets are not mixed.
- Source text version is preserved.

## 9. Image annotation representation

Image annotation formats commonly represent image metadata and objects separately.

### 9.1 Image-level metadata

Useful fields may include image ID, file reference or URI, width and height, colour space where relevant, orientation handling, file checksum, dataset split, source and licence metadata.

### 9.2 Bounding boxes

A bounding box may be represented as:
- x_min, y_min, x_max, y_max.
- x, y, width, height.
- Centre coordinates plus width and height.
- Normalised values between 0 and 1.

These are not interchangeable without conversion.

Example using pixel coordinates and top-left origin:

~~~json
{
  "image_id": "IMG-007",
  "width": 1280,
  "height": 720,
  "bbox": {
    "x_min": 120,
    "y_min": 85,
    "x_max": 360,
    "y_max": 265,
    "unit": "pixel",
    "origin": "top_left"
  },
  "label": "bicycle"
}
~~~

A valid box should satisfy the project's rules, commonly:
- Coordinates are finite numbers.
- Minimum values do not exceed maximum values.
- Coordinates fall within image bounds, unless the project explicitly allows clipped or out-of-frame boxes.
- Width and height are positive where required.

### 9.3 Segmentation and keypoints

Masks may be stored as raster files, polygons, run-length encoding or platform-specific structures. Keypoints may include coordinates, visibility and a skeleton or landmark definition.

The export must preserve:
- Image dimensions.
- Coordinate units and origin.
- Polygon point order and closure conventions.
- Mask encoding and dimensions.
- Keypoint order and semantic names.
- Visibility or occlusion states.
- Instance identity.

A mask without its image reference and dimensions is difficult to interpret reliably.

### 9.4 Common image interoperability problems

- Pixel coordinates mistaken for normalised coordinates.
- Width-height order reversed.
- Image orientation ignored.
- Class IDs remapped incorrectly.
- Polygon winding or coordinate order changed.
- Instance IDs lost.
- Masks detached from source images.
- Cropping or resizing performed without transforming annotations.

## 10. Audio annotation representation

Audio workflows often combine media references, transcript segments, timestamps, speaker labels and event tags.

### 10.1 Segment representation

~~~json
{
  "audio_id": "AUD-031",
  "media_uri": "audio/AUD-031.wav",
  "segments": [
    {
      "segment_id": "SEG-001",
      "start": 0.42,
      "end": 1.86,
      "text": "Good morning.",
      "speaker_id": "SPK-01",
      "tags": ["speech"]
    },
    {
      "segment_id": "SEG-002",
      "start": 2.10,
      "end": 2.74,
      "text": "",
      "speaker_id": null,
      "tags": ["laughter"]
    }
  ],
  "time_unit": "seconds",
  "time_origin": "media_start"
}
~~~

### 10.2 Time and media metadata

Preserve sample rate, channel count, duration, start and end time, time origin, speaker identifiers, segment ordering, transcript conventions, event labels, language and relevant task metadata.

### 10.3 Timestamp validation

Check:
- Start and end values are numeric and finite.
- Start is not after end.
- Segments are within media duration.
- Overlap is allowed only where the task permits it.
- Time units are consistent.
- Speaker IDs resolve.
- Segment order is preserved.

Do not convert samples to seconds without using the correct sample rate. Do not round timestamps more aggressively than the task permits.

## 11. Video annotation representation

Video tasks combine temporal and spatial information.

### 11.1 Video-level metadata

Useful fields include video ID and media URI, duration, frame rate or time base, width and height, rotation/orientation, audio stream references, dataset split and source metadata.

### 11.2 Frame and time representation

A frame annotation may be keyed by frame index, presentation timestamp, time in seconds or a combination of these values.

Frame index alone may be insufficient for variable-frame-rate video. Preserve the time base and the source's timing convention.

### 11.3 Tracking representation

A track record can link an object identity to observations across frames.

~~~json
{
  "video_id": "VID-019",
  "track_id": "TRACK-004",
  "label": "pedestrian",
  "observations": [
    {
      "frame_index": 12,
      "timestamp_seconds": 0.48,
      "bbox": [120, 90, 180, 260]
    },
    {
      "frame_index": 13,
      "timestamp_seconds": 0.52,
      "bbox": [124, 91, 184, 261]
    }
  ]
}
~~~

The example uses an explicitly documented box convention. A production schema should name each coordinate or define the array order.

### 11.4 Video export risks

- Frame numbers shifted by one.
- Frame rate assumed constant when it is not.
- Time base omitted.
- Track identity broken across segments.
- Scene cuts not represented.
- Coordinates not adjusted after resizing.
- Audio and video timelines become misaligned.
- Missing frames mistaken for negative observations.

## 12. LLM and evaluation data representation

LLM datasets may contain prompts, conversations, candidate responses, tool traces, ratings, preference labels and rubric metadata.

### 12.1 Conversation records

~~~json
{
  "conversation_id": "CONV-0008",
  "messages": [
    {
      "message_id": "MSG-001",
      "role": "user",
      "content": "Explain the water cycle in two sentences."
    },
    {
      "message_id": "MSG-002",
      "role": "assistant",
      "content": "Water evaporates, cools and condenses into clouds. It returns to the ground as precipitation and collects in rivers, lakes and oceans."
    }
  ],
  "dataset_version": "1.0.0"
}
~~~

The role, order and content must be preserved. Do not flatten a conversation into a single text field if downstream tasks require turn boundaries.

### 12.2 Preference and ranking records

A preference record should preserve:
- Prompt or conversation ID.
- Candidate IDs.
- Preference label.
- Presentation order if relevant.
- Rubric version.
- Rationale where required.
- Evaluator or review reference under the project's access policy.

### 12.3 Tool traces

Represent tool calls as structured events where possible:
- Event ID.
- Conversation or run ID.
- Sequence number.
- Tool name.
- Arguments.
- Result or error.
- Start and completion status.
- Timestamp if required.

Avoid storing secrets or unnecessary tool payloads in the export.

### 12.4 Evaluation records

Preserve dimensions, ratings, confidence, rationale, policy/rubric version, evaluator status and adjudication history as defined by the data contract.

An aggregate score without its component ratings and rubric version may be impossible to interpret later.

## 13. Metadata, provenance and manifests

Metadata helps receiving teams understand the data package and reproduce its interpretation.

### 13.1 Dataset-level metadata

A dataset manifest may include:
- Dataset name and version.
- Description and intended use.
- Creation date.
- Source and licensing information.
- Annotation guideline version.
- Schema version.
- Label taxonomy version.
- Tool or export version.
- Record count.
- File inventory.
- Known limitations.
- Responsible team reference, where appropriate.

### 13.2 Record-level provenance

Depending on the project, record-level provenance may include source asset ID, annotation ID, annotator pseudonymous ID, creation and modification timestamps, guideline version, review status, transformation history and adjudication reference.

Collect only what is necessary and authorised.

### 13.3 Example manifest

~~~json
{
  "dataset_name": "synthetic-image-annotations",
  "dataset_version": "1.1.0",
  "schema_version": "2.0.0",
  "guideline_version": "1.4.0",
  "format": "jsonl",
  "record_count": 250,
  "created_at": "2026-12-10T09:00:00Z",
  "files": [
    {
      "path": "annotations.jsonl",
      "records": 250
    },
    {
      "path": "taxonomy.json",
      "records": 1
    }
  ],
  "limitations": [
    "Synthetic training data",
    "Not intended for production model benchmarking"
  ]
}
~~~

This is illustrative. A real manifest should follow the receiving system's contract.

## 14. Interoperability and data contracts

Interoperability means more than being able to open a file. Two systems must agree on what the fields mean.

### 14.1 Common interoperability layers

1. **Syntax:** Can the receiving system parse the file?
2. **Structure:** Are fields, nesting and relationships in the expected shape?
3. **Types:** Are strings, numbers, booleans, arrays and nulls represented correctly?
4. **Semantics:** Do labels, coordinates, timestamps and status values mean the same thing?
5. **Operational behaviour:** Can the receiving workflow use the data as intended?
6. **Governance:** Are rights, permissions, privacy and retention conditions respected?

A successful parser only addresses part of the problem.

### 14.2 Data contract essentials

Agree on:
- File format and encoding.
- Schema and version.
- Required and optional fields.
- Field types and allowed values.
- Identifier scope and uniqueness.
- Null and missing-value semantics.
- Timestamp and timezone convention.
- Coordinate and unit conventions.
- Taxonomy and guideline versions.
- File naming and directory layout.
- Error handling and rejected-record reporting.
- Delivery and acceptance criteria.

### 14.3 Compatibility mapping

When two systems use different label names, create an explicit mapping table.

| Source label | Target label | Mapping rule |
|---|---|---|
| PERSON_NAME | PERSON | Direct mapping. |
| ORG | ORGANIZATION | Direct mapping. |
| GPE | LOCATION | Map only if target taxonomy merges geopolitical entities and locations. |
| UNKNOWN | UNRESOLVED | Map only after confirming semantic equivalence. |

Do not map labels solely because their names look similar. Confirm definitions and edge cases.

### 14.4 Lossless and lossy conversion

A conversion is **lossless** when all information required by the contract is preserved.

A conversion is **lossy** when some information is removed, simplified or cannot be represented in the target format.

Examples:
- Flattening nested entities into a CSV may lose hierarchy.
- Converting precise timestamps to whole seconds loses temporal precision.
- Mapping several source labels to one target label loses category distinctions.
- Removing reviewer history loses provenance.
- Converting polygons to bounding boxes loses boundary detail.

Lossy conversion may be acceptable if explicitly approved and documented. It must never happen silently.

## 15. Character encoding, escaping and file hygiene

### 15.1 Character encoding

UTF-8 is a common choice for interoperable text exchange, but the encoding should be declared and verified.

Watch for garbled accented characters, broken non-Latin scripts, replacement characters, unexpected byte-order marks and different newline conventions.

Do not assume that a file opened correctly in one editor will be interpreted identically by every system.

### 15.2 Escaping and delimiters

CSV fields containing commas, quotation marks or line breaks need correct quoting and escaping. JSON strings must escape characters according to JSON syntax. XML has its own escaping rules.

A manually assembled export can produce valid-looking but malformed records. Prefer reliable serializers and parsers.

### 15.3 File naming and directory layout

Use stable, descriptive names and avoid ambiguous names such as final2_latest_revised.csv.

Example package:

~~~text
delivery/
  README.md
  manifest.json
  schema/
    annotation-schema-v2.json
    taxonomy-v3.json
  data/
    annotations-0001.jsonl
    annotations-0002.jsonl
  media/
    images/
    audio/
    video/
  reports/
    validation-report.json
    known-issues.md
~~~

The package should not include media or sensitive data unless the delivery agreement authorises it.

## 16. Import workflows and pre-ingestion checks

Before importing data into an annotation platform or downstream system:

1. Confirm the source and permission to use it.
2. Confirm file format, encoding and compression.
3. Inspect the manifest and file inventory.
4. Validate schema and taxonomy versions.
5. Check record counts and unique identifiers.
6. Verify media references and file availability.
7. Check coordinate, timestamp and unit conventions.
8. Test a small sample import.
9. Review how the platform renders representative records.
10. Record import errors and corrections.
11. Run the full import only after the pilot succeeds.
12. Reconcile source and imported counts.

Do not treat a green "import complete" message as proof that every field was mapped correctly.

## 17. Export workflows and post-export checks

A reliable export workflow is controlled and repeatable.

### 17.1 Before export

- Confirm the approved project and dataset version.
- Confirm the intended export scope.
- Check whether records are draft, submitted, reviewed or adjudicated.
- Select the agreed schema and format.
- Confirm whether source media should be included or referenced.
- Check access and privacy requirements.
- Record the export configuration.

### 17.2 After export

- Confirm files exist and are readable.
- Parse files using a compatible parser.
- Validate schema and value constraints.
- Reconcile record counts.
- Check unique IDs and relationships.
- Inspect representative records across task types.
- Verify media links and file checksums where required.
- Compare important values against the source platform.
- Review warnings and rejected records.
- Generate a validation report.
- Obtain acceptance before treating the handoff as complete.

### 17.3 Round-trip testing

A round-trip test exports a sample, imports it into a clean or controlled environment and checks whether the resulting records preserve the required information.

Compare IDs, labels, span offsets, coordinates, timestamps, relationships, metadata, review states and provenance.

Some systems intentionally transform data on import. Document expected transformations and compare against the agreed contract rather than demanding byte-for-byte identity.

## 18. Validation layers and common errors

### 18.1 Syntax validation

Can the file be parsed?
- Valid JSON or JSONL.
- Correct CSV quoting.
- Well-formed XML.
- Readable Parquet metadata.

### 18.2 Schema validation

Does each record contain the correct fields and types?
- Required fields present.
- No unexpected type substitutions.
- Controlled values are valid.
- Nested structures follow the schema.
- Nullability rules are respected.

### 18.3 Semantic validation

Does the content make sense?
- End timestamp is not before start timestamp.
- Coordinates fit declared dimensions.
- Label is compatible with the task.
- Referenced IDs exist.
- A reviewed record has an appropriate review state.
- An entity span matches the intended text.
- A track does not silently change identity.

### 18.4 Operational validation

Can the receiving system use the data?
- Media can be accessed.
- Records appear in the expected task queue.
- Required fields are visible.
- Relationships render correctly.
- Downstream jobs complete.
- No critical warnings remain.

### 18.5 Frequent failure patterns

| Failure | Likely consequence | Prevention |
|---|---|---|
| Duplicate IDs | Records overwrite or become ambiguous. | Uniqueness checks. |
| Missing foreign keys | Broken relationships. | Referential-integrity validation. |
| Wrong coordinate convention | Misplaced boxes or masks. | Explicit units and origin. |
| Timestamp unit mismatch | Incorrect alignment. | Declare and validate units. |
| Label mapping error | Changed annotation meaning. | Versioned mapping table and review. |
| Unicode corruption | Text becomes unreadable. | Encoding checks and round-trip tests. |
| Dropped metadata | Loss of provenance. | Required-field checks and manifest. |
| Silent rounding | Precision loss. | Define precision and tolerance. |
| Flattened nested data | Lost hierarchy. | Compatible structure or documented mapping. |
| Partial export | Incomplete dataset. | Count reconciliation and export logs. |

## 19. Versioning and change management

Data contracts evolve. New labels are added, fields become required, and platform exports change.

### 19.1 Version the right things

Track versions for dataset, schema, taxonomy, annotation guideline, export mapping, tool or platform configuration, and validation rules.

A dataset version does not automatically tell a consumer which schema or taxonomy it uses.

### 19.2 Schema changes

Common changes include adding an optional field, adding a required field, renaming a field, changing a field type, removing a field, changing label definitions, or changing coordinate and timestamp conventions.

Some changes are backward-compatible; others are breaking changes. Define a versioning policy and communicate changes before downstream systems depend on them.

### 19.3 Preserve migration history

For each transformation or migration, record:
- Source version.
- Target version.
- Transformation script or procedure version.
- Date and responsible process.
- Records affected.
- Known losses or limitations.
- Validation outcome.
- Rollback or recovery approach where relevant.

Do not overwrite the only copy of an original dataset during migration.

## 20. Worked example: converting an image annotation export

### Scenario

A fictional annotation team labels images in a platform that exports bounding boxes in pixel coordinates using the format:

[x_min, y_min, x_max, y_max]

The receiving application expects:

[x, y, width, height]

with the same pixel origin at the top-left.

### Step 1 — Inspect the source contract

Source record:
- Image ID: IMG-007
- Width: 1280
- Height: 720
- Box: [120, 85, 360, 265]
- Label: bicycle

### Step 2 — Confirm the conversion rule

For the stated convention:
- x = x_min
- y = y_min
- width = x_max - x_min
- height = y_max - y_min

### Step 3 — Convert the values

- x = 120
- y = 85
- width = 360 - 120 = 240
- height = 265 - 85 = 180

### Step 4 — Validate bounds

- Right edge: 120 + 240 = 360, within width 1280.
- Bottom edge: 85 + 180 = 265, within height 720.
- Width and height are positive.

### Step 5 — Preserve context

The target record must retain image ID, image dimensions, label, annotation ID, coordinate unit, origin, source schema version, target schema version and transformation record.

### Step 6 — Compare the receiving system

Import a small sample and verify that the displayed box covers the same object. A mathematically correct conversion can still be wrong if the target expects normalised coordinates or a different origin.

### Step 7 — Record the conversion

Document the formula, mapping, validation results and any limitations. Keep the original source export.

This example shows why conversion must be based on explicit conventions, not assumptions about what a field name means.

## 21. Practical labs

These labs are intended for later practice in GeekHub Skills Lab. Use synthetic or properly licensed data. Do not include private learner records, client media, credentials or confidential datasets in public repositories.

### Lab 1 — Inspect and compare common formats

**Objective:** Recognise how the same logical records appear in different formats.

**Tasks:**
1. Create five synthetic text annotation records.
2. Represent them as CSV.
3. Represent the same records as JSON.
4. Represent them as JSONL.
5. Inspect how each format handles nested fields and empty values.
6. Identify information that is awkward or ambiguous in each representation.
7. Write a short format-selection recommendation for a receiving team.

**Deliverable:** Three equivalent sample exports and a comparison note.  
**Acceptance criteria:** The learner can explain format strengths and limitations without confusing format with schema.

### Lab 2 — Design a data contract

**Objective:** Specify a schema that a producer and consumer can both understand.

**Tasks:**
1. Select one synthetic annotation task.
2. Define the record unit.
3. List field names, types and meanings.
4. Mark required and optional fields.
5. Define controlled values and null behaviour.
6. Specify identifiers and relationships.
7. Declare timestamp, coordinate or offset conventions where relevant.
8. Add schema and taxonomy versions.

**Deliverable:** Data contract specification and example records.  
**Acceptance criteria:** A receiving developer can interpret every field without relying on undocumented assumptions.

### Lab 3 — Preserve text spans and offsets

**Objective:** Prevent text annotation corruption during export.

**Tasks:**
1. Create a synthetic paragraph containing punctuation and non-ASCII characters.
2. Annotate several entity spans.
3. Record the offset convention and unit.
4. Export the text and spans to JSON.
5. Reload the record and verify selected substrings.
6. Simulate a normalisation or newline change.
7. Observe whether offsets still resolve correctly.
8. Document the safe transformation procedure.

**Deliverable:** Text-span dataset and offset validation report.  
**Acceptance criteria:** Every span resolves to the intended text under the declared offset convention.

### Lab 4 — Convert image bounding boxes

**Objective:** Convert coordinate representations without changing object location.

**Tasks:**
1. Create synthetic image metadata and bounding boxes.
2. Record the source coordinate convention.
3. Convert from corner coordinates to x-y-width-height.
4. Convert a sample to normalised coordinates if required.
5. Check image dimensions and bounds.
6. Compare source and target geometry.
7. Record formulas and rounding rules.
8. Identify boxes that violate validation constraints.

**Deliverable:** Conversion table and geometry QA report.  
**Acceptance criteria:** Converted boxes preserve the same geometry within the defined tolerance.

### Lab 5 — Validate audio and video timing

**Objective:** Preserve temporal alignment during data exchange.

**Tasks:**
1. Create synthetic audio segments and video frame observations.
2. Declare the time unit and origin.
3. Validate segment start and end values.
4. Check media duration bounds.
5. Represent a short video sequence using frame indices and timestamps.
6. Identify a hypothetical constant-frame-rate assumption that would be unsafe.
7. Check speaker and track references.
8. Document timing limitations.

**Deliverable:** Temporal annotation sample and validation report.  
**Acceptance criteria:** Timestamps, frame references and relationships are internally consistent and use explicit units.

### Lab 6 — Build a manifest and provenance record

**Objective:** Package data so another team can understand its contents and origin.

**Tasks:**
1. Create a small synthetic annotation package.
2. Prepare a manifest with dataset, schema and guideline versions.
3. List files and record counts.
4. Include permitted source and licence details.
5. Record the export process and known limitations.
6. Generate checksums for package files if the tooling supports it.
7. Review the manifest for unnecessary personal information.

**Deliverable:** Dataset package manifest and provenance note.  
**Acceptance criteria:** A recipient can identify the package contents, versions, scope and limitations.

### Lab 7 — Perform schema and semantic validation

**Objective:** Detect structural and meaning-level errors.

**Tasks:**
1. Prepare a valid synthetic dataset.
2. Introduce duplicate IDs, missing fields and invalid label values.
3. Introduce a broken foreign key.
4. Introduce an invalid timestamp or out-of-bounds box.
5. Run structural validation.
6. Run semantic validation.
7. Separate warnings from blocking errors.
8. Produce a machine-readable or tabular validation report.

**Deliverable:** Validation rules and defect report.  
**Acceptance criteria:** The learner detects each introduced defect and explains why it matters.

### Lab 8 — Complete an export and round-trip handoff

**Objective:** Demonstrate a controlled, reproducible data handoff.

**Tasks:**
1. Select a small synthetic annotation dataset.
2. Confirm the source schema and export scope.
3. Export into the agreed target format.
4. Validate syntax, schema, semantics and relationships.
5. Reconcile record counts.
6. Import the export into a clean test environment.
7. Compare key fields and relationships with the source.
8. Document expected transformations and any loss.
9. Prepare a delivery manifest and acceptance checklist.

**Deliverable:** Export package, round-trip report and handoff note.  
**Acceptance criteria:** The receiving workflow can use the package and all required information is preserved or documented as an approved transformation.

## 22. Knowledge check

### Questions

**1. What is the difference between a format and a schema?**

A. They are identical terms.  
B. A format encodes data; a schema defines expected structure, fields, types and constraints.  
C. A schema is always a spreadsheet.  
D. A format defines annotation meaning.

**2. Which statement about CSV is most accurate?**

A. CSV naturally represents deeply nested objects without conventions.  
B. CSV is useful for tabular records but complex nested structures require additional conventions or another format.  
C. CSV enforces all field types automatically.  
D. CSV cannot contain text.

**3. What is a key advantage of JSONL?**

A. It guarantees semantic correctness.  
B. It supports processing independent JSON records line by line.  
C. It automatically validates foreign keys.  
D. It eliminates the need for a schema.

**4. Why should annotation records use stable identifiers?**

A. To make filenames longer.  
B. To preserve identity and relationships when records are sorted, filtered or moved.  
C. To avoid documenting data types.  
D. To replace provenance.

**5. What can happen when text is normalised after span annotation?**

A. Character offsets may point to the wrong text.  
B. The taxonomy automatically improves.  
C. All annotations become correct.  
D. The file format changes to XML.

**6. Which information is essential when interpreting image bounding boxes?**

A. The annotator's preferred colour.  
B. Coordinate order, units, origin and image dimensions.  
C. The export filename alone.  
D. The number of rows in a spreadsheet.

**7. Why must audio timestamps declare their units and origin?**

A. So the receiving system can interpret their timing correctly.  
B. To make the transcript shorter.  
C. To remove the need for media metadata.  
D. So every segment has the same duration.

**8. Why may frame index alone be insufficient for some video datasets?**

A. Frame indices are always text.  
B. Variable-frame-rate media may require timestamps and time-base information to preserve timing.  
C. Video has no temporal structure.  
D. Frame indices cannot be stored in JSON.

**9. What does referential integrity check?**

A. Whether a file has a pleasant name.  
B. Whether referenced records and identifiers actually exist and relationships are valid.  
C. Whether every label is positive.  
D. Whether a dataset has been compressed.

**10. What is a lossy conversion?**

A. A conversion that preserves all required information.  
B. A conversion that removes, simplifies or cannot represent some information.  
C. A conversion that changes only the file extension.  
D. A conversion that always fails.

**11. Which is the best description of a data contract?**

A. An informal promise that the file should open.  
B. An agreement defining structure, meaning, constraints and exchange expectations.  
C. A list of annotator names.  
D. A backup of the original media only.

**12. What does a round-trip test help establish?**

A. Whether exported data can be re-imported while preserving the information required by the contract.  
B. Whether the original annotator worked quickly.  
C. Whether every file is small.  
D. Whether the dataset needs no further review.

**13. Which validation layer checks whether a bounding box lies within image dimensions?**

A. Syntax only.  
B. Semantic validation.  
C. File naming validation.  
D. User-interface styling.

**14. Why should schema and taxonomy versions be recorded separately?**

A. Because they describe different things: structure versus label definitions.  
B. Because versioning is unnecessary.  
C. Because every dataset must use two file formats.  
D. Because taxonomy versions replace record IDs.

**15. A platform reports that an export completed successfully. What should the team do next?**

A. Deliver it immediately without inspection.  
B. Validate the files, reconcile counts, inspect representative records and test receiving-system compatibility.  
C. Delete the source data.  
D. Assume all relationships were preserved.

### Answer key and explanations

1. **B** — The format describes encoding; the schema describes expected structure and constraints.
2. **B** — CSV is effective for flat tables, but nested data needs explicit conventions or a structure better suited to it.
3. **B** — JSONL supports streaming and record-by-record processing, but it does not itself validate meaning or relationships.
4. **B** — Stable IDs preserve identity independently of record order or location.
5. **A** — Changes to characters or whitespace can invalidate offsets unless the transformation is controlled and offsets are recalculated.
6. **B** — Coordinates cannot be interpreted correctly without their convention and image dimensions.
7. **A** — Units and origin determine how timestamps map to the media timeline.
8. **B** — Variable frame rates and time bases can make a simple frame-index assumption inaccurate.
9. **B** — Referential integrity ensures linked records exist and relationships remain valid.
10. **B** — Lossy conversion removes or simplifies information and must be documented and approved.
11. **B** — A data contract aligns producer and consumer expectations beyond mere file readability.
12. **A** — Round-trip testing checks whether required information survives export and re-import.
13. **B** — Bounds are a meaning-level constraint involving coordinates and image dimensions.
14. **A** — Schema describes the structure; taxonomy describes the label set and meanings.
15. **B** — A successful download or export operation does not prove data correctness or compatibility.

## 23. Common data-format and export mistakes

1. Assuming a file extension proves that the contents are valid.
2. Treating a valid JSON parse as proof of schema compliance.
3. Confusing annotation guidelines with data schemas.
4. Using row position as a record identifier.
5. Omitting foreign keys or parent-child relationships.
6. Changing label meanings during mapping.
7. Mixing pixel and normalised coordinates.
8. Forgetting whether coordinates start at the top-left or another origin.
9. Reversing width and height.
10. Losing text offsets after normalisation.
11. Treating frame rate as constant without checking the source.
12. Rounding timestamps without an agreed tolerance.
13. Ignoring character encoding and escaping.
14. Dropping reviewer history or provenance.
15. Silently flattening nested structures.
16. Failing to reconcile source and export record counts.
17. Delivering an export without a manifest.
18. Overwriting the source dataset during conversion.
19. Ignoring warnings and rejected records.
20. Assuming successful import means the receiving system interpreted every field correctly.

## 24. Quality checklist for formats, interoperability and export

### Structure and schema
- [ ] Record unit is clearly defined.
- [ ] Format is suitable for the data structure and receiving workflow.
- [ ] Schema version is recorded.
- [ ] Required and optional fields are defined.
- [ ] Field types and controlled values are validated.
- [ ] IDs are stable and unique within their scope.
- [ ] Relationships and foreign keys resolve.

### Modality-specific meaning
- [ ] Text offset unit and convention are explicit.
- [ ] Image dimensions and coordinate conventions are preserved.
- [ ] Audio timestamps and time origin are explicit.
- [ ] Video frame indices, timestamps and time base are preserved.
- [ ] LLM message order, candidate IDs and evaluation metadata are retained.
- [ ] Units and precision are documented.

### Interoperability
- [ ] Producer and consumer agree on the data contract.
- [ ] Label mappings are explicit and versioned.
- [ ] Lossy transformations are identified and approved.
- [ ] Character encoding and escaping are correct.
- [ ] File names and package layout are documented.
- [ ] Target-system compatibility has been tested.

### Export and handoff
- [ ] Export scope and project version are confirmed.
- [ ] Record counts reconcile.
- [ ] Syntax and schema validation pass.
- [ ] Semantic and operational checks pass.
- [ ] Media references and checksums are verified where required.
- [ ] Manifest and provenance are included.
- [ ] Round-trip testing is completed where appropriate.
- [ ] Known issues and limitations are disclosed.
- [ ] Receiving-team acceptance is recorded.

## 25. Further reading and reference points

Consult current official documentation for the tools and standards used by a project.

- **JSON specification (ECMA-404):** Defines JSON data interchange syntax.
- **JSON Schema:** Provides a way to describe and validate JSON structures.
- **W3C XML specifications:** Reference material for XML structure and related validation technologies.
- **Apache Parquet documentation:** Explains the columnar storage format and its schema model.
- **RFC 4180:** A commonly referenced description of CSV conventions.
- **COCO dataset format documentation and examples:** Useful for understanding a widely used image-annotation representation; implementations may differ.
- **GeoJSON specification (RFC 7946):** Defines a JSON-based format for geographic data.
- **W3C PROV:** Provides concepts for representing provenance.
- **Frictionless Data specifications:** Offers practical approaches to describing tabular data packages and validation.
- **Data contracts and schema-evolution guidance from established data-engineering platforms:** Useful for understanding compatibility and controlled change.

Always verify the exact specification and implementation supported by the receiving platform. A format standard does not guarantee that every tool implements every feature identically.

## 26. Completion criteria

You have completed this lesson when you can:

1. Explain the difference between guideline, schema and format.
2. Compare CSV, JSON, JSONL, XML and Parquet for appropriate use cases.
3. Design a schema with clear field definitions and stable identifiers.
4. Preserve parent-child relationships and referential integrity.
5. Represent text spans without corrupting offsets.
6. Interpret image coordinates and bounding-box conventions.
7. Preserve audio and video timing information.
8. Structure LLM conversation, preference and evaluation records.
9. Build a manifest and retain appropriate provenance.
10. Define a data contract between producer and consumer.
11. Identify and document lossy transformations.
12. Validate syntax, schema, semantics and operational compatibility.
13. Perform a controlled export and round-trip test.
14. Produce a reliable delivery package and handoff report.

## 27. Lesson summary

Annotation data must remain understandable after it leaves the tool in which it was created. Formats such as CSV, JSON, JSONL, XML and Parquet provide different ways to encode information, but none automatically guarantees correct annotation meaning. A schema defines fields and constraints; annotation guidelines define how labels are applied; and a data contract aligns the producer and consumer.

Reliable exchange depends on stable identifiers, explicit relationships, modality-specific conventions and provenance. Text offsets, image coordinates, audio timestamps, video time bases and LLM conversation structures are especially vulnerable to silent corruption during conversion. Interoperability therefore requires more than successful parsing: syntax, structure, types, semantics, operations and governance all matter.

A professional export workflow confirms scope, validates records, reconciles counts, checks representative examples, tests the receiving system and documents any transformation or limitation. Round-trip testing provides additional evidence that required information survives the journey.

**Preserve the meaning, not merely the file. Validate the structure, document the transformation and prove the handoff.**
