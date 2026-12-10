# Module 09, Lesson 10 — Integrated Multimodal Annotation Workflow Project

## Lesson purpose

This capstone brings together the platform, project-configuration, modality-specific, data-format and production-operation skills developed throughout Module 09. You will design and document an end-to-end workflow for a fictional multimodal dataset, from project intake and tool selection through annotation, quality review, export and professional handoff.

The project is deliberately vendor-neutral. The goal is not to master one product interface. The goal is to make defensible operational decisions, configure a coherent workflow, preserve data meaning across modalities and demonstrate that the final deliverables meet defined acceptance criteria.

All project records, names, examples and measurements in this lesson are synthetic. Do not use real client records, private conversations, personal data, credentials or confidential media in practice exercises.

## Learning objectives

By the end of this capstone, you should be able to:

1. Interpret a multimodal project brief and convert it into operational requirements.
2. Select annotation tools using task, quality, security, collaboration and interoperability criteria.
3. Define project scope, taxonomies, schemas, roles, permissions and workflow states.
4. Design coordinated text, image, audio, video and LLM annotation tasks.
5. Preserve source identity, timestamps, coordinate systems, provenance and relationships across outputs.
6. Plan pilot annotation, calibration, production allocation, review and adjudication.
7. Apply structural, semantic, quality, privacy and security validation.
8. Package a reproducible delivery with documentation, metrics, exceptions and acceptance evidence.
9. Explain trade-offs, risks and limitations to a project stakeholder.
10. Reflect on operational performance and propose evidence-based improvements.

## 1. Project scenario: Community Transport Experience Dataset

A fictional research organisation, Northstar Mobility Lab, is studying how people describe and experience public transport journeys. It has commissioned a small synthetic dataset for a prototype research assistant. The project team must annotate text feedback, still images, short audio clips, short video clips and model-generated responses to questions about the material.

The dataset is designed to test a workflow, not to make claims about real transport users or locations.

### 1.1 Synthetic project inventory

| Asset group | Quantity | Description | Main annotation purpose |
|---|---:|---|---|
| Text feedback | 120 records | Short synthetic comments | Topic, sentiment, entities and evidence spans |
| Images | 30 files | Illustrative vehicle-stop and station scenes | Objects, attributes and spatial relationships |
| Audio | 20 clips | Synthetic spoken feedback and environmental sounds | Transcription, speakers, timestamps and sound events |
| Video | 10 clips | Short staged scenes | Objects, tracks, actions and temporal events |
| LLM responses | 40 records | Model answers to supplied synthetic questions | Instruction following, groundedness and response quality |

The project contains 220 primary assets or records across five modality groups. Some records are linked: a text comment may refer to an image or clip, and an LLM response may answer a question grounded in one or more source assets.

### 1.2 Project objective

Produce a traceable, reviewed and validated multimodal annotation package that enables a downstream team to:

- Search feedback by topic and sentiment.
- Identify entities and evidence spans in text.
- Find visible objects and attributes in images.
- Review speech content, speaker turns and sound events in audio.
- Inspect objects, tracks and events over time in video.
- Evaluate whether model responses follow instructions and remain grounded in supplied evidence.
- Trace each annotation back to its source asset and guideline version.

The annotation team must not infer facts that are not supported by the supplied synthetic evidence.

### 1.3 Constraints and assumptions

For this exercise, assume:

- The data owner has authorised the synthetic assets for training and internal testing.
- The project has a fixed delivery date, but no arbitrary speed target.
- The team has a project lead, one QA lead, two reviewers, one adjudicator and six annotators.
- One annotator has audio-specialist training and another has video-specialist training; the remaining team members have general multimodal training.
- The project must be completed using approved storage and tools.
- No biometric identification, identity inference or sensitive-trait inference is required.
- The receiving team requires documented JSON exports and a human-readable quality report.

In a real engagement, these assumptions must be confirmed rather than silently adopted.

## 2. Translate the brief into requirements

Before opening an annotation platform, separate the brief into deliverables, constraints, acceptance rules and open questions.

### 2.1 Functional requirements

The workflow must support:

- Ingestion and inventory of all five modality groups.
- Stable identifiers for assets, tasks, annotations and relationships.
- Modality-specific schemas and controlled label sets.
- Annotation assignment and task-state tracking.
- Review, correction and adjudication.
- Evidence and uncertainty recording.
- Versioned guidelines and schema definitions.
- Export to the agreed structure.
- Validation and a delivery manifest.

### 2.2 Non-functional requirements

The workflow must also address:

- Role-based access and least privilege.
- Secure storage and approved data transfer.
- Auditability and traceability.
- Accessibility and reasonable usability.
- Backup and recovery arrangements.
- Scalability beyond the pilot.
- Interoperability and an exit path from the selected tools.
- Clear operational ownership and support.

### 2.3 Acceptance criteria

An acceptance criterion must be observable and testable. Example criteria:

1. Every delivered annotation references an existing source asset.
2. Every record contains the required schema and guideline version.
3. All required fields pass structural validation.
4. Timestamps are valid, ordered and within the source media duration.
5. Image and video coordinates use the declared coordinate convention.
6. Every controlled label belongs to the approved taxonomy.
7. Required review and adjudication steps are recorded.
8. Critical defects are resolved before delivery.
9. Unresolved exceptions are disclosed with an owner and rationale.
10. The manifest reconciles expected, processed, accepted, excluded and missing assets.

Do not write acceptance criteria such as “the annotations should be good” or “the team should finish quickly.” Replace vague expectations with evidence that can be inspected.

### 2.4 Open questions register

Create a register for questions that require an authorised answer.

| Question | Why it matters | Owner | Status |
|---|---|---|---|
| Are compound topics allowed? | Affects text classification cardinality | Taxonomy owner | Open |
| Should unclear speech be marked unintelligible or escalated? | Affects transcription policy | Audio lead | Open |
| Are partially occluded objects included? | Affects image and video coverage | CV lead | Open |
| Which model-response rubric is authoritative? | Affects LLM scoring | Client evaluator | Open |
| What is the required timestamp precision? | Affects media alignment | Project lead | Open |

The team may propose answers, but it must not convert an unresolved client decision into an undocumented production rule.

## 3. Build the project architecture

A useful architecture separates source assets, task records, annotations, review evidence and delivery outputs.

### 3.1 Logical layers

1. **Source layer:** immutable originals and source metadata.
2. **Inventory layer:** asset identifiers, checksums, modality, duration or dimensions, and relationships.
3. **Task layer:** task instructions, assignment, status and due dates.
4. **Annotation layer:** labels, spans, shapes, timestamps, events, scores and evidence.
5. **Quality layer:** review outcomes, defect codes, adjudication and validation results.
6. **Export layer:** versioned machine-readable outputs and delivery manifest.
7. **Documentation layer:** brief, guidelines, schemas, decision log, risk register and release notes.

Do not mix source files with mutable annotation outputs in a way that makes it impossible to identify the original.

### 3.2 Stable identifiers

Use identifiers that remain stable across sorting, filtering, export and re-import.

Example conventions:

| Object | Example identifier |
|---|---|
| Project | NML-MULTI-001 |
| Source asset | NML-AUD-0007 |
| Annotation task | NML-TASK-0042 |
| Annotation record | NML-ANN-0128 |
| Review record | NML-REV-0039 |
| Adjudication decision | NML-ADJ-0004 |
| Guideline release | NML-GUIDE-1.2.0 |

Identifiers should not encode sensitive personal information. They should be unique within a documented namespace and should not be recycled after deletion.

### 3.3 Relationships across modalities

A single source item may have multiple annotations. An LLM response may refer to multiple source assets. Model these relationships explicitly rather than relying on filenames or human memory.

Example relationship fields:

- source_asset_id
- related_asset_ids
- task_id
- annotation_id
- relation_type
- guideline_version
- schema_version

Use a controlled relation type such as supports, depicts, refers_to, derived_from or evaluated_against, with definitions that prevent ambiguous use.

## 4. Select tools and assign responsibilities

### 4.1 Tool-selection matrix

Do not choose a platform because it is familiar or has the longest feature list. Score candidates against the requirements that matter to this project.

| Criterion | Weight | Questions |
|---|---:|---|
| Modality support | 20% | Can it support the required annotation primitives? |
| Quality workflow | 20% | Can it support review, correction and adjudication? |
| Security and governance | 20% | Are access, audit, retention and vendor controls acceptable? |
| Interoperability | 15% | Can it import and export the required structures? |
| Collaboration | 10% | Can roles, queues and handovers be managed? |
| Usability and accessibility | 10% | Can trained annotators work accurately and safely? |
| Cost and support | 5% | Is the total operating cost sustainable? |

Weights are illustrative. Change them to reflect actual risk and contractual requirements. A high score cannot compensate for a mandatory security failure.

### 4.2 Tool categories

A project may use one integrated platform or several specialist tools. Possible categories include:

- Text annotation and document labelling.
- Image annotation and computer vision.
- Audio transcription and diarization.
- Video frame and temporal event annotation.
- LLM evaluation and preference review.
- Dataset storage, validation and transformation.
- Project tracking, communication and reporting.

A multi-tool design increases integration and access-management work. A single platform may simplify administration but may lack a specialist feature or export capability. Document the trade-off.

### 4.3 Responsibility assignment

Name an owner for each operational decision.

| Responsibility | Primary owner | Supporting roles |
|---|---|---|
| Scope and client requirements | Project lead | QA lead, client |
| Taxonomy and schema approval | Designated schema owner | Modality leads |
| Tool configuration | Platform administrator | Project lead |
| Annotation execution | Annotators | Modality specialists |
| Review and defect analysis | Reviewers | QA lead |
| Formal disagreement resolution | Adjudicator | Reviewers, schema owner |
| Sampling and release quality | QA lead | Project lead |
| Export and technical validation | Data operations owner | Platform administrator |
| Final acceptance | Authorised project owner | Client representative |

A person may hold multiple roles in a small project, but the team must identify self-review risks and introduce compensating checks.

## 5. Design the shared data model

Each modality requires specific annotation fields, but a common envelope makes the outputs easier to validate and integrate.

### 5.1 Shared annotation envelope

A conceptual record may contain:

~~~json
{
  "project_id": "NML-MULTI-001",
  "annotation_id": "NML-ANN-0128",
  "task_id": "NML-TASK-0042",
  "source_asset_id": "NML-TXT-0012",
  "modality": "text",
  "schema_version": "1.0.0",
  "guideline_version": "1.2.0",
  "annotator_id": "ANN-04",
  "created_at": "2026-12-01T10:30:00Z",
  "status": "submitted",
  "annotations": [],
  "evidence": [],
  "uncertainty": [],
  "review": {
    "status": "pending"
  }
}
~~~

This is an illustrative structure, not a universal standard. A production implementation should define data types, required fields, enumerations, timestamp rules and privacy constraints in a formal schema.

### 5.2 Common principles

- Keep source metadata separate from annotation decisions.
- Use explicit null or omission rules; do not mix them inconsistently.
- Distinguish not applicable, not observed, unknown and missing.
- Use controlled values for status and modality.
- Preserve the original source identifier.
- Record the schema and guideline version.
- Store timestamps in a consistent standard, normally UTC for interchange.
- Avoid embedding large media files inside annotation records unless the delivery contract requires it.
- Make every relationship resolvable.

### 5.3 Version compatibility

A schema change can affect earlier annotations. Record whether a new version is backward compatible, requires migration or makes earlier records invalid. Never silently reinterpret historical output under a new definition.

## 6. Create modality-specific annotation plans

### 6.1 Text plan

For each text feedback record, define:

- Primary topic label.
- Optional secondary topic labels if multi-label classification is approved.
- Sentiment label with a clear target.
- Named entities only where required and supported by text.
- Evidence spans for decisions that require them.
- Uncertainty or escalation status.

Example synthetic record:

~~~json
{
  "source_asset_id": "NML-TXT-0012",
  "text": "The waiting area was clean, but the information board was difficult to read.",
  "topics": ["FACILITIES", "INFORMATION"],
  "sentiment_by_aspect": [
    {"aspect": "waiting_area", "sentiment": "positive"},
    {"aspect": "information_board", "sentiment": "negative"}
  ],
  "evidence_spans": [
    {"start": 4, "end": 24, "label": "positive_evidence"},
    {"start": 34, "end": 83, "label": "negative_evidence"}
  ]
}
~~~

The span offsets must follow a declared convention, such as Unicode code points or UTF-8 byte offsets. Do not mix conventions. If the platform uses a different convention, document and test the conversion.

Do not assume a whole comment has one sentiment when different aspects receive different evaluations.

### 6.2 Image plan

Define the objects and attributes that matter to the project, for example:

- vehicle
- sign
- information_board
- shelter
- bench
- pedestrian_area

For each object, specify whether the task requires a bounding box, polygon, attributes or relationships. Define the coordinate origin, units, image dimensions and whether coordinates are absolute pixels or normalised values.

Example conceptual object:

~~~json
{
  "object_id": "OBJ-003",
  "label": "information_board",
  "shape": {
    "type": "bbox",
    "x_min": 120,
    "y_min": 48,
    "x_max": 420,
    "y_max": 250,
    "coordinate_system": "pixel_origin_top_left"
  },
  "attributes": {
    "visibility": "partially_obscured",
    "text_legibility": "unclear"
  }
}
~~~

Annotators must not transcribe unreadable text by guessing. If text recognition is outside scope, record the approved visibility or legibility label.

### 6.3 Audio plan

The audio workflow may include:

- Verbatim or approved normalised transcription.
- Speaker turns using anonymous speaker identifiers.
- Start and end timestamps.
- Non-speech vocalisations.
- Environmental sound events.
- Optional emotion or delivery labels only if the rubric defines them.

Example:

~~~json
{
  "source_asset_id": "NML-AUD-0007",
  "segments": [
    {
      "segment_id": "SEG-001",
      "start": 1.24,
      "end": 3.82,
      "speaker_id": "SPEAKER-01",
      "text": "The bus arrived after the display changed.",
      "event_type": "speech"
    },
    {
      "segment_id": "SEG-002",
      "start": 4.10,
      "end": 4.85,
      "speaker_id": null,
      "text": null,
      "event_type": "environmental_sound",
      "sound_label": "door_chime"
    }
  ]
}
~~~

Do not infer a real-world speaker identity. Speaker IDs are local labels for distinguishing voices within the clip, not names or identity claims.

### 6.4 Video plan

The video workflow may require:

- Frame sampling rules.
- Object labels and per-frame shapes.
- Track identifiers across frames.
- Action or event segments.
- Temporal relationships.
- Occlusion, entry, exit and visibility states.

Example:

~~~json
{
  "source_asset_id": "NML-VID-0003",
  "frame_annotations": [
    {
      "frame_index": 12,
      "timestamp_seconds": 0.48,
      "objects": [
        {
          "track_id": "TRACK-01",
          "label": "vehicle",
          "bbox": [80, 40, 460, 300]
        }
      ]
    }
  ],
  "events": [
    {
      "event_id": "EVENT-01",
      "label": "vehicle_stops",
      "start": 0.40,
      "end": 2.20,
      "participant_track_ids": ["TRACK-01"]
    }
  ]
}
~~~

The frame rate, sampling strategy and coordinate convention must be recorded. A track ID must not be reassigned to a different object merely because the object leaves and another similar object appears.

### 6.5 LLM response evaluation plan

For each model response, define the prompt, available evidence, expected task and evaluation rubric. Possible dimensions include:

- Instruction following.
- Factual correctness relative to supplied evidence.
- Groundedness and citation or evidence support.
- Completeness.
- Clarity.
- Appropriate uncertainty.
- Safety or policy compliance where relevant.

Example:

~~~json
{
  "source_asset_id": "NML-LLM-0021",
  "question_id": "Q-008",
  "response_id": "RESP-008-A",
  "scores": {
    "instruction_following": 4,
    "groundedness": 2,
    "completeness": 3,
    "clarity": 4
  },
  "overall_decision": "needs_revision",
  "evidence_notes": [
    "The response follows the requested format.",
    "One claim is not supported by the supplied source assets."
  ]
}
~~~

The score scale must be defined with behavioural anchors. A score of 4 should mean the same thing to different evaluators. Do not reward confident wording when the response is unsupported.

## 7. Define cross-modal relationships and evidence

The value of a multimodal dataset often lies in relationships between assets. These relationships must be explicit and evidence-based.

### 7.1 Relationship examples

- A text record refers to a specific station image.
- An audio clip contains a spoken description of a visible event.
- A video track depicts an object also present in an image.
- An LLM response is evaluated against a particular text, image or clip.
- A reviewer decision clarifies a relationship label.

### 7.2 Evidence discipline

For each relationship, record:

- The source assets involved.
- The relationship type.
- The evidence supporting the relationship.
- Whether the relationship is directly observed or supplied as metadata.
- The annotator or process that created it.
- The guideline and schema versions.

Do not create a link merely because two records share a filename fragment or seem thematically similar.

### 7.3 Contradictory evidence

Different modalities may appear to disagree. A spoken comment may describe a delay while a staged video shows a vehicle arriving promptly. These are not necessarily contradictions: they may refer to different times or contexts.

The team should record what each source actually supports, avoid forcing a single narrative and escalate unresolved cross-modal conflicts when the project requires a unified interpretation.

## 8. Pilot, calibration and production launch

### 8.1 Pilot sample

Select a representative pilot across all five modalities. Include routine, difficult, ambiguous and edge cases. A pilot should test the schema and workflow, not merely demonstrate that the platform can save a label.

An illustrative pilot could include:

- 12 text records.
- 5 images.
- 4 audio clips.
- 2 video clips.
- 5 LLM responses.

The sample is deliberately small. Actual pilot size should reflect variation, risk and the number of decisions that need testing.

### 8.2 Calibration process

1. Give annotators the same approved instructions and examples.
2. Ask them to annotate a shared calibration sample independently.
3. Compare labels, spans, shapes, timestamps and evaluation scores.
4. Classify disagreements by cause.
5. Adjudicate material cases.
6. Update examples or guidelines through change control.
7. Repeat calibration on affected categories.
8. Record the release that is approved for production.

Do not use calibration merely to force identical answers. The aim is to establish a shared interpretation of the approved standard.

### 8.3 Go/no-go decision

Production should begin only when:

- The brief and acceptance criteria are approved.
- The source inventory reconciles.
- The schema and guideline versions are released.
- The pilot demonstrates that the workflow is usable.
- Critical ambiguities have an owner and disposition.
- Required roles and access are configured.
- Review, adjudication and escalation routes are operational.
- Export and validation have been tested.
- Privacy and security checks are complete.

If a mandatory condition fails, record a no-go decision and the corrective action. A deadline does not make an unsafe or invalid workflow ready.

## 9. Production allocation and workflow states

### 9.1 Work allocation

Allocate by modality competence, complexity, availability and current workload. Avoid giving all difficult audio or video tasks to one specialist without backup planning.

A practical approach:

- General annotators handle trained text and routine image tasks.
- The audio specialist supports complex transcription and diarization.
- The video specialist supports track and event conventions.
- Reviewers are assigned by modality competence.
- The adjudicator handles unresolved interpretation questions.
- The QA lead monitors quality across modalities.
- The project lead balances the end-to-end schedule.

### 9.2 Workflow states

Use a consistent lifecycle with modality-specific task details:

Ready → Assigned → In progress → Submitted → In review → Changes requested or Adjudication → Validating → Accepted.

Also define Blocked, Rejected and Cancelled states with controlled reasons. A task must not skip mandatory review or validation because a queue is busy.

### 9.3 Queue monitoring

Monitor each queue separately:

- Ready for assignment.
- In progress.
- Submitted for review.
- Returned for correction.
- Awaiting adjudication.
- Awaiting technical validation.
- Blocked.

A growing downstream queue may indicate a bottleneck. Rebalance capacity or fix the process rather than automatically increasing upstream assignments.

## 10. Quality assurance across modalities

A single generic quality score cannot reveal every modality-specific failure. Use common quality principles with modality-specific checks.

### 10.1 Shared quality dimensions

- Accuracy: does the annotation match the evidence and standard?
- Completeness: are required items and fields present?
- Consistency: are similar cases treated similarly?
- Validity: does the output conform to the schema and constraints?
- Traceability: can the output be linked to its source and history?
- Timeliness: was the work completed within the agreed schedule?
- Integrity: has the data remained unaltered except through authorised processing?

### 10.2 Modality-specific checks

| Modality | Important checks |
|---|---|
| Text | Span boundaries, offsets, label validity, sentiment target, entity evidence |
| Image | Correct object class, shape quality, coordinate bounds, attributes |
| Audio | Transcript accuracy, speaker consistency, timestamp alignment, event labels |
| Video | Track continuity, frame alignment, event boundaries, coordinate validity |
| LLM | Rubric adherence, evidence support, instruction following, score consistency |

### 10.3 Review sampling

Use a risk-based review plan. Review all high-risk or mandatory cases and sample routine cases according to an approved plan. The sampling design should identify the population, sampling unit, method, frequency, confidence expectations and response to defects.

A sample is not automatically representative merely because it is large. Consider modality, class, annotator, complexity, language and known risk areas.

### 10.4 Defect severity

An illustrative severity model:

- **Critical:** creates a material safety, privacy, security or delivery-integrity risk; release must stop.
- **Major:** materially changes the intended label, event, relationship or evaluation outcome.
- **Minor:** limited defect that does not materially change interpretation but still requires correction or recording.
- **Observation:** improvement opportunity that is not a nonconformity.

Define project-specific examples and release rules. Severity should reflect impact, not who made the error.

## 11. Adjudication and guideline improvement

When reviewers disagree, first determine what kind of disagreement occurred:

- Evidence disagreement: people observed different things in the source.
- Boundary disagreement: people selected different spans, shapes or timestamps.
- Taxonomy disagreement: a label definition is unclear or overlapping.
- Procedure disagreement: people followed different workflow steps.
- Tool disagreement: the interface or conversion changed the result.
- Missing-context disagreement: the brief does not contain enough information.

The adjudicator records the decision, evidence, applicable guideline version and rationale. If the issue reveals a systemic ambiguity, the schema or guideline owner should raise a controlled change request.

Do not silently overwrite an earlier annotation. Preserve the review history and the authorised final decision.

## 12. Data integrity and interoperability

### 12.1 Export strategy

Create a separate, documented export for each modality if that best preserves the data structure, then include a shared manifest and relationship file. Alternatively, use a unified container with explicit modality-specific sections.

The receiving team must be able to identify:

- Which source assets were processed.
- Which schema and guideline versions apply.
- Which records were accepted.
- Which records were excluded or blocked.
- Which annotations relate to other assets.
- Which transformations occurred.
- Which validation checks passed or failed.

### 12.2 Coordinate and timestamp preservation

Image and video geometry must declare coordinate origin, units, dimensions and normalisation. Audio and video timestamps must declare units, time base, precision and whether boundaries are inclusive or exclusive.

Test conversions using known examples. A valid JSON file can still contain semantically incorrect coordinates or shifted timestamps.

### 12.3 Text offset preservation

Text offsets depend on the encoding and indexing convention. Test examples containing accented characters, emoji, combining marks and non-Latin scripts. Record whether offsets are code points, UTF-16 code units, UTF-8 bytes or another explicit convention.

### 12.4 Round-trip testing

Before release:

1. Export a representative sample.
2. Validate it against the target schema.
3. Import it into a clean test environment where possible.
4. Compare identifiers, labels, relationships and geometry.
5. Check that timestamps and text offsets still refer to the intended evidence.
6. Record any loss or transformation.
7. Approve the export process only after the expected information survives.

## 13. Privacy, security and responsible handling

Even synthetic projects should model safe operations.

- Use approved accounts, devices, storage and transfer routes.
- Apply least privilege and review access periodically.
- Keep credentials and tokens out of source files and annotation notes.
- Do not copy source data into personal messaging or unapproved AI tools.
- Separate annotator identifiers from real-world identities where possible.
- Avoid collecting personal or sensitive attributes unless explicitly necessary, lawful and authorised.
- Define retention, deletion and backup rules.
- Preserve audit records without exposing unnecessary source content.
- Report suspected data exposure or integrity incidents promptly.
- Remove access when a person leaves the project or changes role.

For real projects, confirm the applicable legal basis, consent and notice obligations, data-processing terms, international transfer conditions and contractual controls with the responsible organisation. A course exercise is not a substitute for legal or security review.

## 14. Production dashboard and operational metrics

Use a balanced dashboard to understand delivery, quality, flow and risk.

| Metric | Example definition | Why it matters |
|---|---|---|
| Inventory reconciliation | Expected assets matched to registered assets | Detects missing or duplicate source items |
| Accepted throughput | Accepted units per defined period | Measures deliverable output |
| First-pass acceptance | Accepted without correction ÷ reviewed | Indicates initial quality |
| Rework rate | Returned for correction ÷ reviewed | Shows correction burden |
| Review backlog | Tasks awaiting review, by age | Reveals downstream congestion |
| Turnaround time | Defined completion event minus start event | Tracks timeliness |
| Validation pass rate | Records passing automated checks ÷ records checked | Detects structural defects |
| Critical defect count | Open critical defects | Supports release control |
| Cost per accepted unit | Included project cost ÷ accepted units | Connects cost with accepted output |

Every metric needs a clear numerator, denominator, time window, source and owner. Do not rank individuals using raw counts without accounting for complexity, quality, task mix and opportunity.

### 14.1 Synthetic worked dashboard

Assume the following end-of-pilot results:

| Measure | Result |
|---|---:|
| Assets expected | 220 |
| Assets registered | 220 |
| Tasks submitted | 220 |
| Tasks reviewed | 220 |
| Accepted first pass | 198 |
| Returned for correction | 22 |
| Accepted after correction | 220 |
| Structural validation failures before correction | 8 |
| Open critical defects at release | 0 |

Calculations:

- First-pass acceptance = 198 ÷ 220 × 100 = 90%.
- Rework rate = 22 ÷ 220 × 100 = 10%.
- Final acceptance = 220 ÷ 220 × 100 = 100%.
- Critical release defects = 0.

These figures are synthetic and do not imply that a 90% first-pass rate is suitable for every project. The team should examine defect type, modality and root cause before deciding whether the process is ready to scale.

## 15. Risk register and incident handling

Maintain a project risk register with risk, likelihood, impact, controls, owner and status.

Example risks:

| Risk | Potential impact | Preventive or detective control |
|---|---|---|
| Missing source assets | Incomplete coverage | Inventory reconciliation and checksums |
| Taxonomy ambiguity | Inconsistent labels | Pilot, calibration and adjudication |
| Reviewer bottleneck | Delayed acceptance | Queue monitoring and backup reviewers |
| Incorrect coordinate conversion | Invalid spatial labels | Round-trip geometry tests |
| Timestamp drift | Misaligned speech or events | Known-sample alignment tests |
| Unapproved tool use | Data exposure | Approved-tool register and access controls |
| Export duplication | Incorrect delivery | Stable IDs, uniqueness checks and manifest |
| Guideline version mismatch | Inconsistent decisions | Version pinning and change notifications |

For an incident, contain the affected workflow, preserve evidence, notify the authorised owner, assess scope and impact, recover through a controlled procedure, verify integrity and document corrective actions. Do not resume release merely because the tool is available again.

## 16. Delivery package and handoff

A professional delivery is more than a folder of annotation files.

### 16.1 Suggested package structure

~~~text
NML-MULTI-001-delivery/
  README.md
  manifest.json
  source_inventory.csv
  annotations/
    text.jsonl
    images.jsonl
    audio.jsonl
    video.jsonl
    llm-evaluations.jsonl
    relationships.jsonl
  schemas/
    shared-envelope.schema.json
    text.schema.json
    image.schema.json
    audio.schema.json
    video.schema.json
    llm-evaluation.schema.json
  guidelines/
    annotation-guidelines-v1.2.0.pdf
    taxonomy-v1.0.0.json
  quality/
    qa-summary.md
    validation-results.json
    adjudication-log.csv
    exception-register.csv
  operations/
    workflow-summary.md
    change-log.md
    release-notes.md
~~~

The exact format is determined by the receiving team's requirements. Do not include source media unless it is part of the authorised delivery.

### 16.2 Manifest contents

The manifest should identify:

- Project and release identifiers.
- Delivery date and responsible owner.
- Source inventory totals by modality.
- Processed, accepted, excluded and blocked counts.
- File names, formats and checksums.
- Schema and guideline versions.
- Validation status.
- Known limitations and exceptions.
- Contact or escalation route.

### 16.3 Handoff meeting

A concise handoff should cover:

1. What was delivered.
2. How it was produced.
3. Which standards and versions apply.
4. What quality checks were performed.
5. What was accepted, excluded or left unresolved.
6. Known limitations and risks.
7. How to reproduce or validate the package.
8. Who owns follow-up questions.

The receiving party should acknowledge receipt and record acceptance or specific defects. Delivery and acceptance are related but distinct events.

## 17. End-to-end worked example

Consider a synthetic feedback item linked to an image and an audio clip.

### 17.1 Intake

The inventory registers:

- Text asset NML-TXT-0012.
- Image asset NML-IMG-0004.
- Audio asset NML-AUD-0007.

The project metadata states that the three assets are related. The team records the relationship supplied by the data owner and does not infer additional relationships.

### 17.2 Annotation

The text annotator labels the comment's topics and aspect-level sentiment, preserving evidence spans.

The image annotator labels the visible information board and records that its text is partially obscured.

The audio annotator transcribes the spoken comment, identifies a local speaker turn and marks the door chime as an environmental sound event.

### 17.3 Cross-modal review

A reviewer checks whether each annotation is supported by its own source. The reviewer confirms that the audio transcript does not automatically prove what is visible in the image, and that the image's obscured text must not be reconstructed from the spoken comment unless the project explicitly defines a cross-modal inference task.

### 17.4 LLM evaluation

A model response summarises the three assets. Evaluators check each factual claim against the available evidence. A claim about the unreadable sign is marked unsupported if no source establishes its wording.

### 17.5 Validation

The pipeline verifies:

- All three source IDs exist.
- The relationship record points to valid assets.
- Text offsets are within the text length.
- Image coordinates are within image dimensions.
- Audio timestamps are within clip duration.
- Controlled labels are valid.
- Required review fields are present.
- Schema and guideline versions are recorded.

### 17.6 Acceptance

The record is accepted only after the required review, correction and validation steps are complete. The delivery manifest records the accepted outputs and any disclosed limitations.

This example illustrates an important principle: multimodal integration creates opportunities for richer analysis, but it also creates a risk of unsupported inference. Each annotation must remain traceable to its evidence.

## 18. Common capstone failure modes

1. **Starting production before the pilot:** unresolved schema problems are multiplied across the dataset. Test the workflow first.
2. **Choosing a tool before defining requirements:** a convenient interface may not support secure review or reliable export. Define mandatory criteria first.
3. **Using one schema for every modality:** different annotation primitives become difficult to validate. Use a shared envelope with modality-specific structures.
4. **Losing source identity during export:** downstream records cannot be traced. Preserve stable identifiers and test reconciliation.
5. **Mixing coordinate conventions:** shapes shift or become invalid. Declare and test the coordinate system.
6. **Ignoring text offset conventions:** evidence spans point to the wrong characters. Test Unicode edge cases.
7. **Treating timestamps as interchangeable:** time bases and frame rates may differ. Declare units and conversions.
8. **Inferring across modalities without authority:** the team creates unsupported claims. Keep evidence provenance explicit.
9. **Measuring only annotation volume:** downstream review and rework are hidden. Measure accepted output and flow.
10. **Skipping adjudication records:** decisions cannot be reconstructed. Preserve rationale and version context.
11. **Treating a valid file as a valid dataset:** syntax checks do not prove semantic correctness. Run structural and semantic validation.
12. **Delivering without a manifest:** the receiving team cannot reconcile scope. Include counts, versions, checksums and exceptions.

## 19. Practical labs

These labs are designed for later practice in GeekHub Skills Lab. Use only synthetic or appropriately licensed data.

### Lab 1 — Requirements and acceptance matrix

**Tasks:**
1. Convert the scenario into at least 12 functional requirements.
2. Identify at least 8 non-functional requirements.
3. Write 10 measurable acceptance criteria.
4. Create an open-questions register with owners.
5. Mark mandatory requirements separately from preferences.

**Deliverable:** project requirements and acceptance matrix.

**Success criteria:** each requirement has a rationale, owner or verification method; vague quality language is replaced by observable tests.

### Lab 2 — Tool selection and architecture decision

**Tasks:**
1. Define mandatory and weighted tool-selection criteria.
2. Compare two hypothetical tool architectures: one integrated platform and a multi-tool workflow.
3. Score each option using a documented scale.
4. Identify security or export failures that would disqualify an option.
5. Write an architecture decision record explaining the selected approach and trade-offs.

**Deliverable:** tool comparison and architecture decision record.

**Success criteria:** the decision is evidence-based, security gates are not averaged away and exit options are considered.

### Lab 3 — Shared envelope and modality schemas

**Tasks:**
1. Design a shared annotation envelope.
2. Define modality-specific fields for text, image, audio, video and LLM evaluation.
3. Specify required, optional, nullable and controlled fields.
4. Define identifier, timestamp, coordinate and text-offset conventions.
5. Create at least five valid and five invalid synthetic examples.

**Deliverable:** schema specification and test examples.

**Success criteria:** the model preserves provenance, avoids ambiguous null handling and supports automated validation.

### Lab 4 — Cross-modal annotation and evidence map

**Tasks:**
1. Create a small synthetic set with at least one record from each modality.
2. Annotate each source independently.
3. Create explicit cross-modal relationship records.
4. Record evidence for each relationship.
5. Identify at least three tempting but unsupported inferences and explain why they must be excluded.

**Deliverable:** multimodal annotation sample and evidence map.

**Success criteria:** every annotation and relationship is traceable to a source and evidence type.

### Lab 5 — Pilot and calibration plan

**Tasks:**
1. Select a representative pilot sample across modalities and complexity.
2. Design independent calibration tasks.
3. Create a disagreement taxonomy.
4. Define adjudication and guideline-change steps.
5. Write go/no-go criteria for production launch.

**Deliverable:** pilot protocol and calibration report template.

**Success criteria:** the pilot tests real workflow risks and the launch decision has explicit evidence requirements.

### Lab 6 — Quality and validation test suite

**Tasks:**
1. Define modality-specific review checks.
2. Write structural validation rules for IDs, labels, timestamps, offsets and coordinates.
3. Design a risk-based sampling plan.
4. Create critical, major and minor defect examples.
5. Define release-blocking conditions and retest requirements.

**Deliverable:** QA plan and validation test suite specification.

**Success criteria:** automated checks and human review complement each other; critical defects cannot be hidden by an aggregate score.

### Lab 7 — Production dashboard and risk review

**Tasks:**
1. Build a dashboard with at least eight balanced metrics.
2. State the numerator, denominator, time window and data source for each.
3. Create a synthetic backlog and capacity scenario.
4. Identify the bottleneck and propose a response.
5. Add at least six risks with owners and controls.

**Deliverable:** operational dashboard specification and risk register.

**Success criteria:** measures cover quality, delivery, flow, capacity and governance without encouraging speed-only behaviour.

### Lab 8 — Final delivery and stakeholder handoff

**Tasks:**
1. Assemble a synthetic delivery folder structure.
2. Create a manifest with counts, versions, checksums and exceptions.
3. Run a structural and semantic validation checklist.
4. Write a QA summary and release note.
5. Prepare a short stakeholder handoff explaining scope, methods, quality, limitations and next steps.

**Deliverable:** complete capstone delivery package and handoff brief.

**Success criteria:** another trained team can understand, validate and use the package without relying on undocumented verbal explanations.

## 20. Knowledge check

Choose the best answer. The answer key and explanations follow the questions.

### Questions

**1. What is the primary purpose of this capstone workflow?**

A. To maximise the number of labels regardless of quality.  
B. To produce traceable, reviewed, validated and usable multimodal outputs.  
C. To force every modality into an identical annotation structure.  
D. To select the most popular annotation platform.

**2. Why should project requirements be written before selecting tools?**

A. Tool choice should be based on task, governance and delivery needs.  
B. It prevents the team from comparing platforms.  
C. It removes the need for a pilot.  
D. It guarantees that all tools support every modality.

**3. Which design best supports both consistency and modality-specific detail?**

A. One flat table with no modality field.  
B. A shared envelope with modality-specific annotation structures.  
C. Separate records with no common identifiers.  
D. A single free-text field for all labels.

**4. What should happen when a relationship between two assets is not supported by evidence?**

A. Create the relationship because the assets appear similar.  
B. Ask the LLM to decide without review.  
C. Leave the relationship unasserted or escalate according to the project rules.  
D. Copy the relationship from a neighbouring record.

**5. Why must image and video coordinates declare a coordinate convention?**

A. To make the JSON file shorter.  
B. To ensure geometry can be interpreted and transformed correctly.  
C. To avoid storing image dimensions.  
D. To guarantee that every object has a rectangular shape.

**6. What is the safest way to handle text offsets across systems?**

A. Assume all tools count characters in the same way.  
B. Remove all non-ASCII characters.  
C. Declare the indexing convention and test conversions with Unicode examples.  
D. Recalculate offsets manually after every export.

**7. Which condition is a strong reason to stop production launch?**

A. A reviewer requests a clearer dashboard.  
B. A mandatory privacy control or critical schema requirement is not satisfied.  
C. The pilot includes a routine example.  
D. The team has documented a minor improvement opportunity.

**8. What is the purpose of independent calibration?**

A. To rank annotators publicly.  
B. To test whether trained people interpret the approved standard consistently and reveal unclear rules.  
C. To eliminate adjudication.  
D. To let each annotator create a personal taxonomy.

**9. Which statement about cross-modal evidence is correct?**

A. A spoken statement always proves what an image depicts.  
B. Similar filenames prove that two assets show the same event.  
C. Each annotation should be supported by its source, and cross-modal links need explicit evidence or authorised metadata.  
D. LLM-generated summaries can replace source review.

**10. What does a round-trip export test help verify?**

A. That the annotation platform has an attractive interface.  
B. That identifiers, labels, timestamps, offsets and geometry survive export and re-import as intended.  
C. That no human review is needed.  
D. That every record has the same number of fields.

**11. Which metric is most directly concerned with accepted output rather than raw submissions?**

A. Number of tasks opened.  
B. Accepted throughput.  
C. Number of messages sent.  
D. Number of annotators logged in.

**12. What is the best way to handle a material disagreement between reviewers?**

A. Delete the disputed record.  
B. Let the most senior annotator silently overwrite it.  
C. Use the authorised adjudication process and preserve the evidence and rationale.  
D. Average the labels even when labels are categorical.

**13. What should a delivery manifest help the receiving team do?**

A. Reconcile scope, files, versions, counts, validation and exceptions.  
B. Reconstruct private passwords.  
C. Replace the annotation files.  
D. Hide excluded records.

**14. Why is a valid JSON file not necessarily a valid annotation dataset?**

A. JSON cannot store annotation data.  
B. Syntax validity does not prove semantic correctness, provenance or acceptance.  
C. JSON files cannot contain timestamps.  
D. All annotation data must be stored in spreadsheets.

**15. Which statement best describes a professional multimodal handoff?**

A. Send the files and assume the receiving team understands them.  
B. Deliver files with documentation, validation evidence, versions, limitations and a clear acceptance route.  
C. Include every source file whether authorised or not.  
D. Omit exceptions to make the project appear complete.

### Answer key and explanations

1. **B — The goal is reliable, traceable delivery.** A multimodal workflow must preserve evidence and data integrity while meeting the defined acceptance standard.

2. **A — Requirements provide the basis for tool selection.** Without them, a team may choose a tool that cannot meet security, review, export or task needs.

3. **B — Shared structure plus modality-specific detail.** A common envelope supports integration while specialised fields preserve the meaning of each annotation type.

4. **C — Do not invent relationships.** Unsupported links should remain absent or be escalated through the approved process.

5. **B — Coordinate conventions determine geometry meaning.** Origin, units, dimensions and normalisation must be known for shapes to remain correctly positioned.

6. **C — Text indexing differs across systems.** Unicode examples expose conversion errors that ordinary ASCII-only tests may miss.

7. **B — Mandatory controls are release gates.** A critical privacy or schema failure cannot be waived merely to meet a deadline.

8. **B — Calibration tests shared interpretation.** It reveals ambiguity and training needs; it is not a public ranking exercise.

9. **C — Evidence and provenance must remain explicit.** One modality does not automatically establish facts about another.

10. **B — Round-trip tests expose conversion loss.** They help confirm that data retains its intended meaning across system boundaries.

11. **B — Accepted throughput counts work that passed the acceptance gate.** Raw submissions may still contain defects or require review.

12. **C — Adjudication must be authorised and traceable.** Preserve the original work, evidence, decision and applicable guideline version.

13. **A — The manifest supports reconciliation.** It helps the receiving team understand what was delivered and what remains exceptional.

14. **B — Syntax is only one layer of validity.** A structurally parseable file may still contain invalid labels, wrong timestamps or unsupported claims.

15. **B — Handoff includes evidence and context.** A professional delivery makes scope, quality, limitations and acceptance responsibilities clear.

## 21. Capstone quality checklist

### Scope and governance
- [ ] Project brief, objectives and constraints are recorded.
- [ ] Functional and non-functional requirements are defined.
- [ ] Acceptance criteria are measurable.
- [ ] Open questions have owners and dispositions.
- [ ] Data use, privacy and security approvals are documented.

### Tools and architecture
- [ ] Tool selection is based on documented requirements.
- [ ] Mandatory security and export criteria are satisfied.
- [ ] Roles and permissions follow least privilege.
- [ ] Source, task, annotation, quality and export layers are separated.
- [ ] Stable identifiers and relationship conventions are defined.

### Schemas and annotation
- [ ] Shared envelope and modality-specific schemas are versioned.
- [ ] Text offset conventions are declared and tested.
- [ ] Image and video coordinate systems are declared and tested.
- [ ] Audio and video timestamp conventions are documented.
- [ ] LLM evaluation rubrics contain behavioural anchors.
- [ ] Cross-modal relationships have explicit evidence.
- [ ] Uncertainty and unsupported evidence are handled consistently.

### Production and quality
- [ ] Pilot sample covers modalities and edge cases.
- [ ] Calibration and adjudication are documented.
- [ ] Production launch criteria are met.
- [ ] Queues, task states and ownership are clear.
- [ ] Review sampling and defect severity rules are approved.
- [ ] Critical defects block release.
- [ ] Dashboard metrics have defined formulas and denominators.

### Export and handoff
- [ ] Exports pass structural and semantic validation.
- [ ] Round-trip tests are completed where applicable.
- [ ] Inventory totals reconcile with the manifest.
- [ ] Versions, checksums and transformations are recorded.
- [ ] Exceptions and limitations are disclosed.
- [ ] QA summary and release notes are included.
- [ ] Receiving-party acceptance is recorded.

## 22. Reflection and portfolio presentation

A strong portfolio presentation explains not only what was produced, but why the workflow was designed that way.

Prepare a concise case study with:

1. **Problem:** the fictional project objective and data modalities.
2. **Requirements:** scope, acceptance criteria and constraints.
3. **Architecture:** tools, data layers and integration decisions.
4. **Annotation design:** schemas, taxonomies and modality-specific conventions.
5. **Operations:** roles, queues, allocation, review and escalation.
6. **Quality:** validation, sampling, adjudication and defect analysis.
7. **Delivery:** package structure, manifest, metrics and limitations.
8. **Reflection:** what worked, what changed and what you would improve.

Use screenshots or sample outputs only when they contain synthetic or appropriately licensed content. Remove credentials, private workspace details and any data that should not be public.

## 23. Module 09 completion criteria

A learner completes Module 09 when they can:

1. Compare annotation tools against documented operational requirements.
2. Explain how to configure a project, taxonomy, schema, workspace and permissions.
3. Describe appropriate text, image, audio, video and LLM annotation workflows.
4. Select and interpret suitable data formats and export conventions.
5. Design production queues, roles, workload allocation and handovers.
6. Measure quality, accepted throughput, backlog and rework responsibly.
7. Preserve provenance, identifiers, timestamps, offsets and coordinate systems.
8. Apply review, adjudication, validation and controlled change processes.
9. Prepare a complete, traceable delivery and handoff package.
10. Explain the risks, limitations and trade-offs in an integrated multimodal workflow.

## 24. Lesson summary

This capstone demonstrates that professional annotation is an end-to-end data operation. Modality expertise matters, but reliable delivery also depends on requirements, tool selection, architecture, schemas, production planning, quality controls, interoperability, security and clear handoff.

The central lessons are:

- Begin with requirements and acceptance criteria.
- Choose tools against the actual task and governance needs.
- Use a shared data envelope with modality-specific structures.
- Preserve source identity and evidence across every transformation.
- Treat cross-modal relationships as explicit claims requiring support.
- Pilot and calibrate before scaling.
- Balance accepted delivery, quality, timeliness and sustainable workload.
- Validate meaning as well as file syntax.
- Preserve decisions, versions, exceptions and provenance.
- Deliver documentation and acceptance evidence alongside data.

A professional annotation workflow is successful when another authorised team can understand what was done, reproduce the relevant checks, trace decisions to evidence and use the outputs without guessing.

## 25. Further reading and reference points

Consult current official documentation and project-specific requirements when implementing real workflows.

- **W3C Web Annotation Data Model:** a model for representing annotations and their targets. https://www.w3.org/TR/annotation-model/
- **W3C PROV Overview:** concepts for describing the provenance of data and activities. https://www.w3.org/TR/prov-overview/
- **JSON Schema:** a vocabulary for describing and validating JSON structures. https://json-schema.org/
- **COCO dataset format:** a widely used structure for computer-vision annotations. https://cocodataset.org/
- **WebVTT:** a text format for captions and timed text tracks. https://www.w3.org/TR/webvtt1/
- **NIST Privacy Framework:** a voluntary framework for identifying and managing privacy risk. https://www.nist.gov/privacy-framework
- **NIST Cybersecurity Framework:** guidance for managing and communicating cybersecurity risk. https://www.nist.gov/cyberframework
- **Kanban Guide:** principles for visualising and managing workflow. https://kanbanguides.org/
- **Git documentation:** version control concepts for schemas, guidelines and project artefacts. https://git-scm.com/doc

These resources are reference points, not a substitute for project-specific contractual, technical, legal or security requirements.

---

**End of Module 09, Lesson 10.**

**Module 09 is complete.** The next module is Module 10 — Professional Projects, Portfolio and Career Readiness. We will shift from the operational workflow itself to building professional project evidence, a portfolio, a capstone presentation and a credible route into data annotation and AI data operations work.
