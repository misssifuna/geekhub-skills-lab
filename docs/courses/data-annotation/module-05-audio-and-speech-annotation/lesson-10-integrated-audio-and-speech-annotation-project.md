# Module 05 · Lesson 10: Integrated Audio and Speech Annotation Project

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 05 — Audio and Speech Annotation  
**Lesson:** 10 — Module Capstone  
**Estimated study time:** 240–360 minutes  
**Prerequisites:** Module 05, Lessons 01–09  
**Practice data:** Synthetic examples and properly licensed, consented audio only

## 1. Welcome to the capstone

You have studied the major components of audio and speech annotation: audio fundamentals, transcription, timestamps, speaker diarization, disfluencies and vocal events, paralinguistic labels, environmental sound classification, quality assurance, tools, formats and dataset preparation.

This capstone brings those skills together in one end-to-end project.

You will take the role of an audio annotation operations team receiving a small dataset for a fictional organisation. Your responsibility is to turn the source recordings into a structured, validated, quality-assured dataset that another team can understand and use.

The project is intentionally broader than transcription. A professional delivery must preserve source integrity, follow annotation guidelines, represent uncertainty, maintain consistent timing and speaker labels, pass validation, document review decisions and include a complete handoff package.

**Important:** This is a simulated training project. All IDs, names, records and examples are synthetic. Do not upload private recordings or real personal information. For practical delivery, use synthetic audio or recordings for which you have the necessary rights, consent and approvals.

## 2. Project brief

### 2.1 Client scenario

A fictional organisation, **ClearVoice Learning**, is developing a speech-enabled learning assistant. It needs a small, carefully annotated audio dataset to evaluate speech recognition and conversational audio processing.

The client has supplied a pilot batch of short recordings. The batch may include:

- One or more speakers.
- Clear and noisy speech.
- Fillers, repetitions and self-corrections.
- Laughter and other non-speech vocalisations.
- Environmental sounds.
- Overlapping speech or events.
- Different recording conditions.

The project team must prepare the recordings, annotate them, review the results and deliver a documented dataset.

### 2.2 Project objectives

The project must produce:

1. A registered inventory of source recordings.
2. A documented audio inspection and preparation report.
3. A versioned annotation guideline and label taxonomy.
4. Segment-level transcripts with timestamps.
5. Recording-local anonymous speaker labels.
6. Required disfluency and non-speech event annotations.
7. Approved paralinguistic and environmental sound labels where applicable.
8. A quality assurance and adjudication record.
9. A validated annotation export.
10. A final dataset package with a README, manifest, schema and checksums where supported.

### 2.3 Project boundaries

The project does not require annotators to identify real-world speakers. Do not infer a speaker's identity, ethnicity, age, health, personality or other sensitive attributes from their voice.

Emotion and delivery labels must follow the approved taxonomy and be supported by audible evidence. A label must not be inferred solely from the words spoken or from assumptions about the speaker's internal state.

Do not reconstruct missing or inaudible speech. Use the project's uncertainty convention.

## 3. Project roles and responsibilities

A small project may assign multiple roles to one person, but the responsibilities should remain distinct.

| Role | Responsibility |
|---|---|
| Project lead | Confirms scope, schedule, access and delivery requirements |
| Data steward | Registers files, checks rights, protects source data and manages provenance |
| Annotator | Applies the annotation guideline consistently |
| Reviewer | Checks annotations against the audio and project rules |
| Adjudicator | Resolves disagreements and records final decisions |
| QA lead | Monitors metrics, samples, recurring errors and batch readiness |
| Dataset engineer | Validates exports, manifests, schemas and package structure |

### 3.1 Separation of duties

Where practical, the person who created an annotation should not be the only person who approves it. Independent review reduces confirmation bias.

If team size makes full separation impossible, document the limitation and introduce compensating checks, such as a second-person review of a sample or a later independent audit.

## 4. Project assumptions and acceptance rules

The following are training defaults. A real client specification takes precedence and must be documented before work begins.

| Area | Project rule |
|---|---|
| Recording IDs | Stable IDs in the form AUD-0001 |
| Speaker IDs | Anonymous and recording-local, e.g. SPEAKER_01 |
| Timestamp unit | Seconds, decimal values |
| Time reference | Original recording time unless explicitly marked as chunk-local |
| Transcript granularity | Word-level where the task requires alignment; otherwise use the approved segment policy |
| Transcription style | Strict verbatim for the pilot |
| Unintelligible speech | Use the defined uncertainty label; do not guess |
| Disfluencies | Preserve audible fillers, repetitions and false starts |
| Vocal events | Label relevant non-speech vocalisations separately from lexical speech |
| Environmental sounds | Use approved sound-event labels and timing rules |
| Overlap | Permit overlapping segments when supported by the recording |
| Emotion and delivery | Use only approved labels supported by audible evidence |
| Unknown attribution | Use the approved unknown-speaker convention |
| Export | UTF-8 JSONL plus manifest and documentation |
| Review | All pilot records receive structural validation; human review follows the sampling plan |
| Privacy | Use approved, access-controlled data only |

### 4.1 Definition of done

A recording is not complete merely because text has been entered. It is complete when:

- The correct source file and recording ID are used.
- All in-scope audible content is handled according to the guideline.
- Required segments, timestamps and speaker references are present.
- Uncertainty and source limitations are represented honestly.
- Required labels follow the taxonomy.
- Structural validation passes.
- Required human review is complete.
- Corrections and adjudication decisions are recorded.
- The record is ready for export.

## 5. Phase 1 — Intake, rights and dataset inventory

### 5.1 Register the batch

On receipt:

1. Confirm the delivery came through an approved channel.
2. Confirm the intended use and rights or consent status.
3. Assign stable recording IDs.
4. Preserve original filenames in a restricted provenance record if required.
5. Compute checksums when supported.
6. Store originals in the approved source location.
7. Record the received date and batch version.
8. Restrict access to authorised team members.

Do not begin annotation if rights, consent, access authority or intended use are unclear. Escalate the issue to the project lead or data steward.

### 5.2 Example inventory

The following is a synthetic inventory for training:

| Recording ID | Duration | Channels | Initial observation | Intake status |
|---|---:|---:|---|---|
| AUD-0001 | 18.42 s | 1 | Clear single-speaker speech | Ready for inspection |
| AUD-0002 | 32.10 s | 2 | Conversation; channel review required | Ready for inspection |
| AUD-0003 | 9.75 s | 1 | Ending appears clipped | Limitation to document |
| AUD-0004 | 24.00 s | 1 | Speech with background traffic | Ready for inspection |
| AUD-0005 | 15.60 s | 1 | Short utterances and laughter | Ready for inspection |

These rows describe a fictional training batch. They do not represent actual audio files.

### 5.3 Intake checks

For each file, verify:

- File exists and can be decoded.
- File is not unexpectedly empty.
- Duration is plausible.
- Codec and container are supported.
- Sample rate and channel count are recorded.
- File is not duplicated under another ID.
- Rights and use status are approved.
- Any obvious clipping, truncation or corruption is documented.

### 5.4 Intake decision

Use a controlled status:

- **Accepted:** Suitable for the intended task.
- **Accepted with limitation:** Usable, but a known issue must be documented.
- **Quarantined:** Requires investigation before use.
- **Rejected:** Cannot be used under the project rules.

Never silently delete or replace a problematic source recording. Record the decision and reason.

## 6. Phase 2 — Audio inspection and preparation

### 6.1 Inspect the source

Listen to the recording and inspect its waveform or media properties. Do not assume that the file extension tells the whole story.

Record:
- Duration.
- Sample rate.
- Bit depth where applicable.
- Channel count.
- Container and codec.
- Clipping or distortion.
- Noise and intelligibility concerns.
- Missing or truncated portions.
- Relevant channel differences.

### 6.2 Preserve original audio

Original files remain unchanged. If a project-approved derivative is needed, create a separate file and record:

- Source recording ID and checksum.
- Output file ID and checksum.
- Transformation performed.
- Reason for transformation.
- Software and version.
- Relevant settings.
- Operator or pipeline reference.
- Date and time of processing.

Do not use aggressive denoising, silence removal, normalisation or channel mixing without project approval. A processed signal can alter evidence.

### 6.3 Chunking policy

If a recording is split into tasks, record each chunk's parent recording ID, local start and end, original offset and duration.

For a chunk beginning at 20 seconds in the original recording, an event at local time 3.4 seconds has a global time of:

\[
20 + 3.4 = 23.4 \text{ seconds}
\]

The exported annotation must clearly state whether its times are chunk-local or original-recording times.

## 7. Phase 3 — Guideline and taxonomy calibration

Before full annotation, the team must agree on what each label means.

### 7.1 Core annotation layers

The pilot may contain these layers:

| Layer | What it captures | Example |
|---|---|---|
| Transcript | Audible lexical content | "We can begin now." |
| Timing | Segment start and end | 1.20–1.55 seconds |
| Speaker | Anonymous source label | SPEAKER_01 |
| Disfluency | Filler, repetition, false start | "um", repeated word |
| Vocal event | Non-lexical human vocalisation | laughter, cough |
| Sound event | Relevant environmental or mechanical sound | traffic, door closing |
| Delivery | Audible production style | whispering, shouting |
| Emotion | Approved audible affect category | only when sufficiently supported |
| Quality flag | Source or annotation limitation | clipped ending |

Not every task needs every layer. The project lead must state which layers are in scope and when a label should be omitted.

### 7.2 Label definitions

Each label should have:
- A unique identifier.
- A clear name.
- A definition.
- Inclusion criteria.
- Exclusion criteria.
- Examples.
- Boundary rules.
- Guidance for uncertainty.
- Any permitted combinations.

Example:

**Label:** NON_SPEECH_VOCALISATION_LAUGHTER

**Definition:** An audible human laughter event that is not functioning as a spoken lexical item.

**Include:** Clearly audible chuckling, giggling or laughter.

**Exclude:** A spoken word that happens to sound amused; an environmental sound that resembles laughter but is not attributable to a human vocalisation.

**Boundary:** Follow the project event-boundary convention and retain overlap where appropriate.

### 7.3 Calibration exercise

Before production, all annotators independently label the same short approved sample. Compare:
- Transcript differences.
- Word boundary differences.
- Speaker attribution differences.
- Event-label differences.
- Uncertainty decisions.
- Interpretation of emotion and delivery labels.

Discuss disagreements and revise unclear instructions. Record the guideline version used for the production batch.

## 8. Phase 4 — Annotation workflow

Use the same repeatable sequence for each recording.

### Step 1: Confirm the task

Check recording ID, source file, task scope, guideline version and required annotation layers.

### Step 2: Listen to the complete recording

Listen once without trying to annotate every detail. Understand the broad structure, number of apparent speakers and relevant sound environment.

### Step 3: Create a first-pass transcript

Capture audible words according to the strict-verbatim policy. Preserve fillers, repetitions and false starts when required. Do not silently improve grammar or rewrite the speaker's meaning.

### Step 4: Segment and align

Create the required utterance-, sentence- or word-level segments. Assign start and end times according to the agreed timing convention. Replay difficult boundaries and use waveform or spectrogram evidence as supporting information.

### Step 5: Assign speakers

Use recording-local anonymous IDs in order of first audible occurrence. Maintain consistent labels. Use unknown attribution when the source cannot be assigned reliably.

### Step 6: Annotate vocal and sound events

Label in-scope laughter, coughs, sighs, gasps and other vocalisations. Add environmental sound labels only when required. Preserve simultaneous events as overlapping intervals when the schema permits them.

### Step 7: Apply paralinguistic labels

Apply only labels defined by the taxonomy. Distinguish audible delivery from inferred emotion. Use neutral, unknown or no-label states according to the guideline.

### Step 8: Review the complete recording

Listen again while following the annotations. Check omissions, invented words, boundaries, speaker consistency and event coverage.

### Step 9: Save and record status

Save the annotation with its task ID, annotator reference, schema version and guideline version. Use the platform's workflow state, such as draft, submitted, in review or returned for correction.

## 9. Worked synthetic annotation example

This example demonstrates structure only. It is not a transcript of an actual recording.

### 9.1 Scenario

A fictional recording contains:
- A first speaker greeting the listener.
- A second speaker responding.
- A brief filler.
- A short laugh.
- A background door sound.

### 9.2 Synthetic segment table

| Segment | Start | End | Content or event | Speaker | Layer |
|---|---:|---:|---|---|---|
| SEG-001 | 0.40 | 0.92 | "Good" | SPEAKER_01 | Speech |
| SEG-002 | 0.92 | 1.35 | "morning." | SPEAKER_01 | Speech |
| SEG-003 | 1.60 | 2.05 | "Hello." | SPEAKER_02 | Speech |
| SEG-004 | 2.30 | 2.62 | "Um," | SPEAKER_02 | Disfluency |
| SEG-005 | 2.70 | 3.40 | "let's begin." | SPEAKER_02 | Speech |
| SEG-006 | 3.55 | 4.20 | laughter | SPEAKER_02 | Vocal event |
| EVT-001 | 3.80 | 4.10 | door closing | UNKNOWN | Sound event |

Notice that the laughter and door event overlap. Overlap is not automatically an error. The correct representation depends on the event policy and available evidence.

### 9.3 Synthetic JSON example

~~~json
{
  "recording_id": "AUD-SYN-0001",
  "schema_version": "audio-annotation-1.0",
  "guideline_version": "1.0",
  "time_reference": "original_recording_seconds",
  "segments": [
    {
      "segment_id": "SEG-001",
      "start": 0.40,
      "end": 0.92,
      "text": "Good",
      "speaker_id": "SPEAKER_01",
      "layer": "speech"
    },
    {
      "segment_id": "SEG-002",
      "start": 0.92,
      "end": 1.35,
      "text": "morning.",
      "speaker_id": "SPEAKER_01",
      "layer": "speech"
    },
    {
      "segment_id": "SEG-003",
      "start": 1.60,
      "end": 2.05,
      "text": "Hello.",
      "speaker_id": "SPEAKER_02",
      "layer": "speech"
    },
    {
      "segment_id": "SEG-004",
      "start": 2.30,
      "end": 2.62,
      "text": "Um,",
      "speaker_id": "SPEAKER_02",
      "layer": "disfluency",
      "event_type": "filler"
    },
    {
      "segment_id": "SEG-005",
      "start": 2.70,
      "end": 3.40,
      "text": "let's begin.",
      "speaker_id": "SPEAKER_02",
      "layer": "speech"
    },
    {
      "segment_id": "SEG-006",
      "start": 3.55,
      "end": 4.20,
      "event_type": "laughter",
      "speaker_id": "SPEAKER_02",
      "layer": "non_speech_vocalisation"
    }
  ],
  "sound_events": [
    {
      "event_id": "EVT-001",
      "start": 3.80,
      "end": 4.10,
      "label": "door_closing",
      "source_attribution": "unknown"
    }
  ],
  "speakers": [
    {"speaker_id": "SPEAKER_01"},
    {"speaker_id": "SPEAKER_02"}
  ]
}
~~~

This is an illustrative structure. A production schema must define whether fillers are stored as speech segments with a disfluency tag or as a separate layer. Do not mix conventions across a dataset.

## 10. Phase 5 — Quality assurance

### 10.1 Structural validation

Run automated checks before human review.

At minimum, verify:
- The output parses as valid JSON or JSONL.
- Required fields are present.
- Field values use the correct data types.
- IDs are unique within their defined scope.
- Start and end times are numeric and non-negative.
- Start time is less than end time.
- Segment times do not exceed recording duration.
- Speaker references resolve to declared speakers or an approved unknown value.
- Labels belong to the approved taxonomy.
- Overlaps follow the project's policy.
- Every annotation references a known recording.
- Every manifest path resolves to the expected file.

### 10.2 Human review

A reviewer should compare annotations with the source audio. Review:
- Missing or invented words.
- Incorrect verbatim handling.
- Word and event boundaries.
- Speaker consistency.
- Overlap representation.
- Disfluencies and vocal events.
- Sound-event labels.
- Unsupported emotion or delivery tags.
- Uncertainty and source limitations.
- Compliance with the guideline.

### 10.3 Sampling plan

For a small pilot, reviewing every recording may be practical. For larger batches, define a sampling plan that includes:
- Random samples.
- Higher-risk recordings.
- New or inexperienced annotators.
- Recordings with prior corrections.
- Difficult languages or acoustic conditions.
- Records with automated validation warnings.

Sampling rates should be justified by risk, project requirements and observed performance. Do not invent a universal percentage.

### 10.4 Metrics

Use metrics appropriate to each layer.

| Layer | Possible measure | What it tells you |
|---|---|---|
| Transcription | WER or CER | Difference between reference and produced text |
| Timing | Boundary deviation | Difference between annotated and reference boundaries |
| Diarization | DER or related measures | Speaker activity and attribution error under defined scoring rules |
| Classification | Precision, recall, F1 | Label detection performance |
| Agreement | Kappa or other agreement measure | Consistency between annotators under a defined protocol |
| Schema | Pass/fail validation rate | Structural compliance |
| Operations | Rework rate and turnaround | Workflow performance |

No single metric measures total annotation quality. A low WER does not prove correct diarization, sound-event coverage or timestamps. A high agreement score does not prove that the shared label interpretation is correct.

### 10.5 Error severity

A project may classify issues as:

- **Critical:** Privacy breach, unauthorised data use, wrong source file, corrupted output or a failure that invalidates the delivery.
- **Major:** Incorrect transcript content, speaker attribution, timing or event labels that materially affect use.
- **Minor:** Formatting or non-material inconsistency that does not change the intended annotation.
- **Observation:** Improvement opportunity or ambiguous guideline issue.

Define severity and escalation rules before production. A critical issue may require batch quarantine rather than an ordinary correction.

## 11. Phase 6 — Adjudication and corrective action

### 11.1 When adjudication is needed

Escalate when:
- Two annotators interpret an audio span differently.
- Speaker attribution remains disputed.
- A word or event is ambiguous.
- The guideline does not cover an edge case.
- A label is being applied inconsistently.
- A reviewer and annotator disagree about a correction.

### 11.2 Adjudication process

1. Identify the recording and disputed interval.
2. Retrieve the correct source audio and guideline version.
3. Record the competing annotations.
4. Replay the relevant interval with sufficient context.
5. Apply the written policy.
6. Decide, retain uncertainty or escalate to the project lead.
7. Record the rationale.
8. Update the final annotation.
9. Determine whether other records need re-review.
10. Update the guideline if the dispute reveals a genuine policy gap.

### 11.3 Adjudication record

~~~json
{
  "case_id": "ADJ-0001",
  "recording_id": "AUD-SYN-0001",
  "segment_id": "SEG-004",
  "issue_type": "label_disagreement",
  "annotation_a": "filler",
  "annotation_b": "lexical_word",
  "decision": "filler",
  "rationale": "The project definition classifies this hesitation sound as a filler.",
  "guideline_version": "1.0",
  "status": "resolved"
}
~~~

This synthetic record demonstrates the minimum idea. A real adjudication log should also capture authorised reviewer references, decision timestamps and any required audit metadata.

### 11.4 Corrective action

If a repeated error is found, do not simply correct individual records. Investigate its cause:
- Unclear guideline?
- Insufficient training?
- Tool interface problem?
- Incorrect source media?
- Missing taxonomy label?
- Workload or review issue?

Choose an action, assign an owner and verify that the action reduces recurrence.

## 12. Phase 7 — Dataset export and validation

### 12.1 Export controls

Before export:
- Confirm the final annotation status.
- Confirm the schema and taxonomy versions.
- Confirm that corrections and adjudication are included.
- Confirm time-reference conventions.
- Confirm that speaker IDs and segment IDs are stable.
- Exclude internal comments or personal information not approved for delivery.
- Preserve the audit trail in the approved internal location.

### 12.2 Cross-file validation

The export, manifest and media files must agree.

For example:
- An annotation's recording ID must exist in the manifest.
- Its audio path must resolve to the intended file.
- Its segment times must fit within that file's duration.
- Its speaker IDs must resolve within the declared scope.
- Its labels must exist in the taxonomy version named by the record.
- Its checksum must match the delivered source or approved derivative.

### 12.3 Round-trip test

Import a small exported sample into the intended downstream system or a clean validation environment. Confirm that:
- The file parses.
- All required fields remain present.
- Timestamps retain their precision.
- Overlaps are preserved where supported.
- Text and labels are not silently changed.
- Speaker references remain consistent.

A successful export button click is not proof of a valid delivery.

## 13. Phase 8 — Final handoff

### 13.1 Recommended package structure

~~~text
clearvoice-audio-pilot-v1/
├── README.md
├── manifest.csv
├── audio/
│   ├── AUD-0001.wav
│   ├── AUD-0002.flac
│   └── ...
├── annotations/
│   └── annotations.jsonl
├── schema/
│   ├── annotation-schema.json
│   └── taxonomy.yaml
├── guidelines/
│   └── audio-annotation-guidelines-v1.md
├── qa/
│   ├── validation-report.json
│   ├── qa-summary.csv
│   └── adjudication-log.jsonl
├── provenance/
│   └── processing-log.csv
└── checksums/
    └── sha256.txt
~~~

Adapt the package to the client's requirements. Keep restricted provenance and audit information in approved access-controlled locations; do not expose it in a public package.

### 13.2 Handoff README

~~~markdown
# ClearVoice Audio Pilot — Dataset Package

## Package details
- Dataset version: 1.0
- Package date:
- Project reference:
- Schema version:
- Guideline version:
- Taxonomy version:

## Scope
- Annotation tasks:
- Languages:
- Recording count:
- Total audio duration:
- Known exclusions:

## Contents
- Audio files:
- Annotation export:
- Manifest:
- Schema and taxonomy:
- Guidelines:
- QA and adjudication reports:
- Processing log:
- Checksums:

## Conventions
- Timestamp unit:
- Time reference:
- Segment granularity:
- Speaker ID scope:
- Overlap policy:
- Uncertainty policy:

## Validation
- Structural validation:
- Media validation:
- Human review:
- Round-trip test:
- Open issues:

## Rights and access
- Approved use:
- Access restrictions:
- Retention requirements:
- Data owner or project contact reference:

## Known limitations
- List documented limitations and unresolved issues.
~~~

### 13.3 Delivery sign-off

The project lead should confirm:
- Scope is complete.
- Rights and access requirements were followed.
- All required files are included.
- Validation reports are available.
- Open issues are disclosed.
- The package version is unambiguous.
- The receiving team can access and interpret the package.

## 14. Project management and production tracking

A professional workflow tracks both annotation quality and operational progress.

### 14.1 Example task statuses

- **Registered:** Recording is in the inventory.
- **Prepared:** Media inspection and required preparation are complete.
- **Assigned:** Task has an authorised annotator.
- **In progress:** Annotation is underway.
- **Submitted:** Annotator has submitted the work.
- **In review:** Reviewer is checking the annotation.
- **Returned:** Corrections are required.
- **Adjudication:** A disagreement requires a decision.
- **Approved:** Required checks have passed.
- **Exported:** Included in a validated package.
- **Blocked:** Work cannot proceed until an issue is resolved.

### 14.2 Example production tracker

| Recording ID | Intake | Annotation | Review | Validation | Final status |
|---|---|---|---|---|---|
| AUD-0001 | Accepted | Submitted | Approved | Passed | Ready |
| AUD-0002 | Accepted | In review | Pending | Pending | In progress |
| AUD-0003 | Accepted with limitation | Submitted | Pending | Passed with note | Review required |
| AUD-0004 | Accepted | Assigned | Pending | Pending | In progress |
| AUD-0005 | Accepted | Submitted | Returned | Pending | Correction required |

The statuses above are synthetic examples. In a real tracker, use controlled values and record who changed a status and when.

### 14.3 Operational indicators

Track:
- Recordings received and accepted.
- Annotation completion.
- Review completion.
- Validation pass rate.
- Correction and rework rate.
- Adjudication volume.
- Recurring error categories.
- Turnaround time.
- Blocked tasks and reasons.

Speed is useful only when quality and compliance remain within the project's acceptance criteria.

## 15. Common capstone failure modes

| Failure | Why it matters | Prevention |
|---|---|---|
| Guessing unclear words | Introduces false training data | Use uncertainty conventions |
| Rewriting speech | Destroys verbatim evidence | Follow the transcription policy |
| Inconsistent speaker IDs | Breaks speaker continuity | Use recording-local conventions |
| Rounded timestamps too aggressively | Reduces alignment precision | Define precision and tolerance |
| Treating overlap as impossible | Loses simultaneous events | Preserve valid overlaps |
| Overusing emotion labels | Adds unsupported interpretation | Require audible evidence |
| Ignoring environmental events | Reduces event coverage | Follow task scope and taxonomy |
| Converting source audio without logs | Breaks traceability | Preserve originals and log derivatives |
| Exporting without validation | Creates unusable records | Validate structure and cross-file references |
| Reviewing only easy recordings | Hides difficult failure modes | Use risk-based sampling |
| Failing to record adjudication | Repeats disagreements | Maintain a decision log |
| Including personal data in filenames | Exposes sensitive information | Use neutral stable identifiers |

## 16. Capstone deliverables

A complete training submission should contain the following artefacts. In a real course cohort, these may be submitted as files, a repository folder or an approved platform workspace.

1. **Project plan:** Scope, roles, acceptance criteria and workflow.
2. **Dataset inventory:** Recording IDs, media properties, rights status and initial observations.
3. **Preparation report:** File checks, source limitations and transformation log.
4. **Annotation guideline:** Transcript, timing, speaker, event, uncertainty and label conventions.
5. **Taxonomy:** Approved labels, definitions and examples.
6. **Annotation export:** Structured transcript and event annotations.
7. **Validation report:** Structural and cross-file check results.
8. **QA summary:** Human review findings, metrics and error categories.
9. **Adjudication log:** Disputes, decisions and rationales.
10. **Handoff package:** README, manifest, schema, media references, annotations and required documentation.

### 16.1 Suggested assessment rubric

| Assessment area | Weight |
|---|---:|
| Intake, rights and provenance | 10% |
| Audio inspection and preparation | 10% |
| Transcript accuracy and verbatim policy | 15% |
| Timing and segmentation | 15% |
| Speaker and event annotation | 15% |
| Taxonomy and paralinguistic consistency | 10% |
| QA, validation and adjudication | 15% |
| Dataset packaging and handoff | 10% |
| **Total** | **100%** |

The assessor should define the pass mark before the cohort begins. Critical privacy or data-integrity failures should be treated as mandatory remediation regardless of the numerical score.

## 17. Practical capstone labs

These activities form the integrated project. They are intended for future delivery through GeekHub Skills Lab. Use only synthetic or properly licensed and consented audio.

### Lab 1 — Intake and source registration

Create a synthetic batch of at least five recording records. Assign stable IDs, record media properties, document rights status and identify any source limitations.

**Deliverables:**
- Dataset inventory.
- Intake decision for each record.
- Provenance fields and source checksum plan.

### Lab 2 — Guideline and taxonomy design

Write a concise guideline for transcription, timing, speakers, disfluencies, vocal events, sound events and uncertainty. Define at least eight labels with inclusion and exclusion rules.

**Deliverables:**
- Versioned annotation guideline.
- Taxonomy table.
- Two ambiguous examples and their resolution rules.

### Lab 3 — Integrated annotation

Annotate an approved short sample using the required layers. Include at least:
- One transcript segment.
- One timestamped speaker turn.
- One disfluency or vocal event if present.
- One uncertainty or limitation decision where appropriate.
- One sound event if the sample and project scope support it.

Do not invent events to satisfy a checklist. If the audio does not contain a category, record that it is absent or not applicable.

**Deliverables:**
- Structured annotation export.
- Annotator notes for genuine uncertainties.

### Lab 4 — Independent review and adjudication

Have a second reviewer inspect the sample. Record disagreements, evidence, decisions and any guideline clarification. If working alone, simulate two competing annotation hypotheses and document the adjudication method without pretending an independent review occurred.

**Deliverables:**
- QA review sheet.
- Adjudication log.
- Corrected annotation version.

### Lab 5 — Validation and dataset packaging

Build the manifest, validate identifiers and timestamps, verify file references, check schema compliance and assemble the package structure.

**Deliverables:**
- Validation report.
- Manifest.
- Schema and taxonomy.
- Checksums where supported.
- Package README.

### Lab 6 — Final handoff presentation

Present the package as if handing it to a client or downstream engineering team. Explain:
- What the dataset contains.
- How annotations were produced.
- Which rules and versions were used.
- What quality checks were performed.
- What limitations remain.
- How another team can validate and reuse the package.

**Deliverables:**
- Final handoff package.
- Short delivery note or presentation.
- Self-assessment against the rubric.

## 18. Final project checklist

### Governance and intake
- [ ] Scope and intended use are documented.
- [ ] Rights, consent and access requirements are confirmed.
- [ ] Stable recording IDs are assigned.
- [ ] Original files are preserved.
- [ ] Provenance and media properties are recorded.

### Preparation
- [ ] Files decode successfully or are quarantined.
- [ ] Audio quality issues are documented.
- [ ] Transformations are approved and logged.
- [ ] Chunk offsets and time references are explicit.
- [ ] Pilot ingestion has been tested.

### Annotation
- [ ] Guideline and taxonomy versions are recorded.
- [ ] Transcript follows the approved verbatim policy.
- [ ] Timestamps follow the specified precision and tolerance.
- [ ] Speaker labels are consistent and anonymous.
- [ ] Disfluencies and vocal events are represented correctly.
- [ ] Environmental events are included only as required.
- [ ] Paralinguistic labels are supported by audible evidence.
- [ ] Uncertainty and limitations are not concealed.

### Quality and adjudication
- [ ] Automated validation has passed or exceptions are documented.
- [ ] Human review is complete according to the plan.
- [ ] Errors are classified and corrected.
- [ ] Disagreements have recorded decisions.
- [ ] Recurring problems have corrective actions.
- [ ] Open issues are disclosed.

### Delivery
- [ ] Export parses and preserves required fields.
- [ ] Manifest and annotation references agree.
- [ ] Package includes schema, taxonomy and guidelines.
- [ ] QA and adjudication records are included as approved.
- [ ] README explains the package and conventions.
- [ ] Checksums and version information are recorded where required.
- [ ] Access and retention rules are respected.
- [ ] Receiving team can validate the package.

## 19. Knowledge check

**1. Why is transcription alone insufficient for an integrated audio annotation project?**

Suggested answer: The project may also require timestamps, speaker attribution, disfluencies, vocal and environmental events, paralinguistic labels, quality records and structured dataset packaging.

**2. What should happen when a recording's rights or consent status is unclear?**

Suggested answer: Quarantine or block it from annotation and escalate to the responsible project lead or data steward. Do not assume permission.

**3. Why should original audio files be preserved when derivatives are created?**

Suggested answer: Originals preserve source evidence and allow transformations to be traced, checked or reproduced.

**4. A chunk begins at 75 seconds in the original recording. An event starts at 4.8 seconds within that chunk. What is the global start time?**

Suggested answer: 75 + 4.8 = 79.8 seconds.

**5. Should two overlapping sound events automatically be treated as a timestamp error?**

Suggested answer: No. Real audio can contain simultaneous events. The project policy should define how valid overlaps are represented.

**6. Why are anonymous, recording-local speaker IDs useful?**

Suggested answer: They preserve conversational attribution without claiming to identify a real-world person and reduce unnecessary personal data collection.

**7. Does a low word error rate prove that diarization and sound-event annotation are correct?**

Suggested answer: No. WER measures transcript differences and does not independently evaluate speaker attribution, event detection or timing.

**8. What is adjudication?**

Suggested answer: A documented process for resolving annotation disagreements by reviewing the source evidence and applying the approved guideline.

**9. Why is cross-file validation necessary?**

Suggested answer: It checks that annotation records, recording IDs, file paths, durations, speaker references, taxonomy labels and manifest entries agree.

**10. What should a professional handoff include beyond the audio files?**

Suggested answer: At minimum, structured annotations, manifest, schema, taxonomy, guidelines, validation and QA reports, version information and a README. Other records such as checksums and processing logs should be included as required.

**11. Why should emotion labels be used cautiously?**

Suggested answer: Emotion is an interpretation, not a directly observable fact. Labels should follow defined criteria and be supported by audible evidence rather than assumptions about a speaker's internal state.

**12. What is the difference between an annotation being submitted and being approved?**

Suggested answer: Submitted means the annotator has handed in the work. Approved means required review and validation criteria have been satisfied.

## 20. Capstone completion criteria

The capstone is complete when the learner can demonstrate an end-to-end workflow and explain the decisions made at each stage.

The learner should be able to:
- Receive and register audio data responsibly.
- Inspect audio properties and preserve source integrity.
- Apply a consistent annotation guideline.
- Produce accurate transcript and event annotations.
- Align segments to the agreed time reference.
- Maintain anonymous and consistent speaker labels.
- Represent overlap, uncertainty and source limitations honestly.
- Apply only justified paralinguistic and sound-event labels.
- Validate annotation structure and cross-file references.
- Review, adjudicate and document quality issues.
- Package and explain a reproducible dataset handoff.

The assessor should evaluate both the artefacts and the reasoning behind them. A correct-looking file produced through undocumented or unsafe handling is not a professional result.

## 21. Module 05 completion: Audio and Speech Annotation

Congratulations on reaching the end of Module 05.

The module has developed a connected set of capabilities:

| Lesson | Capability |
|---|---|
| 01 — Audio Data and Speech Annotation Fundamentals | Understand audio signals, tasks and annotation units |
| 02 — Audio Transcription and Verbatim Annotation | Capture spoken language faithfully |
| 03 — Time Alignment, Segmentation and Timestamps | Align annotation to the audio timeline |
| 04 — Speaker Diarization and Speaker Identification | Track who spoke when without inferring identity |
| 05 — Speech Disfluencies, Non-Speech Vocalisations and Events | Represent speech irregularities and vocal events |
| 06 — Emotion, Tone and Paralinguistic Annotation | Describe supported audible delivery and affect |
| 07 — Audio Classification and Environmental Sound Annotation | Label audio scenes and sound events |
| 08 — Audio Annotation Quality Assurance and Adjudication | Measure, review and resolve annotation quality |
| 09 — Audio Annotation Tools, Formats and Dataset Preparation | Select tools and prepare reliable datasets |
| 10 — Integrated Audio and Speech Annotation Project | Deliver an end-to-end audio annotation project |

### 21.1 What a learner should now understand

Audio annotation is a coordinated data operation. It requires careful listening, explicit guidelines, time-aware segmentation, disciplined speaker attribution, appropriate event labels, structured data, quality controls and responsible handling of source recordings.

The professional annotator does not guess to make a dataset look complete. They distinguish what is audible from what is uncertain, what is observed from what is inferred, and what is required from what is optional.

### 21.2 Module completion standard

A learner who completes the module should be able to contribute to supervised audio annotation projects and understand the quality, privacy and data-management practices expected in professional workflows.

Completion of this learning module is not a vendor certification or proof of production experience. Practical competence should be demonstrated through reviewed work and appropriately supervised projects.

## 22. Further reading and reference points

Use current official documentation and project specifications when implementing real workflows:

- **International Phonetic Association:** Reference material on phonetic transcription and the International Phonetic Alphabet.
- **W3C WebVTT:** Timed text tracks and caption-related representation.
- **JSON Schema:** Structured data validation and schema design.
- **IETF RFC 6716 and RFC 7845:** Opus codec and Ogg encapsulation references.
- **FFmpeg documentation:** Audio inspection and conversion capabilities.
- **NIST speech and speaker-recognition evaluation resources:** Background on speech and diarization evaluation practices.
- **EBU audio and broadcast specifications:** Audio file and metadata practices.
- **Your approved annotation platform documentation:** Current task configuration, review, export and access-control behaviour.
- **Your project's own guidelines and data dictionary:** The authoritative source for task-specific conventions.

Verify current versions and suitability before using any tool or specification in a production project.

## 23. Final reflection

A professional audio annotation dataset is not simply a collection of transcripts. It is a documented, traceable representation of audio evidence, built under explicit rules and checked before use.

The quality of the result depends on every stage: intake, preparation, annotation, review, adjudication, validation and handoff. A failure at any stage can undermine the value of the entire dataset.

The central professional habit is disciplined evidence handling: listen carefully, label consistently, preserve uncertainty, protect source data and document decisions.

**Module 05 is complete.**

**Next module:** Module 06 — Video Annotation and Object Tracking.
