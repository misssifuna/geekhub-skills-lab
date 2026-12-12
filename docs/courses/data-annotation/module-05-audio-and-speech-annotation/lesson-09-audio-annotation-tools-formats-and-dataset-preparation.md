# Module 05 · Lesson 09: Audio Annotation Tools, Formats and Dataset Preparation

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 05 — Audio and Speech Annotation  
**Lesson:** 09  
**Estimated study time:** 180–240 minutes  
**Prerequisites:** Module 05, Lessons 01–08  
**Practice data:** Synthetic examples and properly licensed, consented audio only

## 1. Lesson purpose

Audio annotation is not performed in a vacuum. Annotators work with audio files, playback and waveform tools, annotation interfaces, task instructions, structured output formats, quality checks and handoff procedures. A good annotation can still become unusable if its source file is misidentified, its timestamps use the wrong time base, its output format is malformed or its metadata is lost during export.

This lesson examines the tools and data formats used in audio annotation workflows. It also explains how to prepare, organise, validate and package audio datasets so that annotators, reviewers, engineers and downstream systems can work from the same reliable information.

The goal is not to promote one platform as universally best. Tool choice depends on the annotation task, data sensitivity, team size, budget, required integrations, language coverage, output format and quality controls. A professional annotator should understand the workflow well enough to evaluate a tool rather than simply learn where to click.

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Explain the roles of audio players, waveform editors, annotation platforms, validators and dataset-management tools.
2. Evaluate annotation tools against task, usability, security, collaboration and export requirements.
3. Distinguish common audio containers, codecs and uncompressed formats.
4. Explain how sample rate, bit depth, channels and duration affect audio data.
5. Identify common annotation output formats, including JSON, JSON Lines, CSV, TSV and task-specific formats.
6. Design a consistent directory structure and dataset manifest.
7. Preserve recording identity, provenance, consent status and annotation version information.
8. Validate audio files and annotations before ingestion and handoff.
9. Recognise format conversion risks and avoid destructive preprocessing.
10. Prepare a reproducible audio annotation package with documentation and quality evidence.

## 3. The audio annotation toolchain

An audio annotation workflow usually involves several tools. Some projects use one integrated platform; others combine specialised applications.

### 3.1 Audio playback tools

A playback tool lets an annotator listen to the recording, navigate to a time range, replay difficult sections and inspect audio properties. Useful features may include:

- Accurate play, pause, seek and replay controls.
- Playback speed adjustment without unintentionally changing the source.
- Waveform display and time ruler.
- Channel selection or stereo playback.
- Looping a selected region.
- Keyboard shortcuts.
- Clear indication of the current playhead position.
- Ability to open supported file formats without silently altering the source.

Playback speed controls are useful, but annotators should verify important decisions at normal speed. Slowing audio can make some phonetic details easier to hear while also changing perception.

### 3.2 Waveform and audio editing tools

A waveform displays signal amplitude over time. It can help locate speech onsets, pauses, clipping and transient events. A spectrogram displays energy across time and frequency, which can reveal patterns not obvious in a waveform.

Common capabilities include:

- Zooming and scrolling through a recording.
- Selecting a time interval.
- Displaying waveform and spectrogram views.
- Inspecting channels independently.
- Measuring duration and sample properties.
- Exporting a selected region when permitted.
- Adding markers or labels.

Waveform shape is supporting evidence, not a substitute for listening. A visible spike is not automatically a particular sound, and a quiet waveform region may still contain intelligible speech.

### 3.3 Annotation platforms

An annotation platform provides a task interface and stores labels. Depending on the project, it may support:

- Transcript entry and text normalisation.
- Word- or utterance-level timestamps.
- Speaker labels and turn management.
- Non-speech vocalisation and event labels.
- Emotion, delivery and acoustic tags.
- Audio classification.
- Multiple annotators and reviewer roles.
- Commenting, adjudication and audit history.
- Export to structured formats.
- Task assignment, progress tracking and access controls.

A platform's feature list does not prove that its implementation meets a project's needs. Test the actual workflow with representative audio and edge cases before selecting it.

### 3.4 Validation and data-management tools

These tools help inspect files and annotations at scale. They may check:

- File existence and readability.
- Supported codecs and media properties.
- Duration and channel count.
- Required metadata.
- Schema compliance.
- Timestamp ranges and ordering.
- Referential integrity between recordings, segments and speakers.
- Duplicate identifiers.
- Missing or unexpected files.
- Dataset version and manifest consistency.

Validation can be implemented in a platform, a command-line workflow, a script or a combination. The important requirement is that checks are repeatable and their results are recorded.

## 4. Choosing an annotation tool

A professional tool evaluation begins with requirements, not brand popularity.

### 4.1 Functional requirements

Ask whether the tool supports the task:

| Requirement | Questions to test |
|---|---|
| Transcription | Can annotators enter and revise text efficiently? |
| Alignment | Does it support the required utterance-, word- or event-level timing? |
| Diarization | Can speakers be created, renamed and consistently assigned? |
| Event annotation | Can multiple overlapping events be represented? |
| Taxonomies | Can approved labels and attributes be configured? |
| Uncertainty | Can unknown or uncertain cases be recorded? |
| Review | Can reviewers comment, correct and adjudicate? |
| Export | Does the export preserve all required fields? |
| Validation | Can rules be checked before submission? |
| Scale | Does the tool remain usable for the expected dataset size? |

### 4.2 Usability and accessibility

Evaluate the annotator's real experience:

- Can a new annotator understand the interface after reasonable training?
- Are common actions available through predictable controls?
- Can the annotator navigate long recordings without losing context?
- Are labels and keyboard shortcuts discoverable?
- Is the waveform readable at different zoom levels?
- Does the interface support the languages and scripts in the project?
- Can the interface be used with the team's available devices and connectivity?
- Are accessibility needs considered?

A fast interface that encourages incorrect boundaries is not a good tool.

### 4.3 Collaboration and governance

For team workflows, consider:

- Role-based permissions.
- Assignment and review states.
- Annotation history and change logs.
- Versioned guidelines and taxonomies.
- Reviewer and adjudicator workflows.
- Export permissions.
- Data residency and retention settings.
- Account security and authentication.
- Team activity records.
- Support and incident procedures.

### 4.4 Security and privacy

Audio may contain personal or confidential information. Before uploading data, establish:

- Who owns or controls the recording.
- Whether the project has the necessary consent or other lawful basis.
- Which vendors and subprocessors may access it.
- Where the data is stored and processed.
- Whether the vendor uses customer content to train or improve its models.
- How access is controlled and logged.
- How long audio and annotations are retained.
- How deletion and export requests are handled.
- Whether the tool is approved for the data classification.

Do not upload private client, learner or personal recordings to a public platform merely because it offers a convenient free tier. Use approved environments and follow the project's data-protection requirements.

### 4.5 A tool evaluation scorecard

Use a scorecard to compare candidate tools. A simple scale is 1 (poor fit), 2 (limited), 3 (adequate), 4 (strong) and 5 (excellent). Mark a requirement as not applicable only when the project genuinely does not need it.

| Evaluation area | Weight | Candidate A | Candidate B |
|---|---:|---:|---:|
| Task functionality | 25% |  |  |
| Export and integration | 15% |  |  |
| Usability | 15% |  |  |
| Quality and review controls | 15% |  |  |
| Security and privacy | 20% |  |  |
| Cost and operational support | 10% |  |  |

A weighted score can help structure discussion, but it does not override mandatory requirements. A tool that fails a required privacy or export condition should not be selected merely because its total score is high.

## 5. Common audio formats and what they mean

Audio files involve at least two important concepts: the **container** and the **codec**.

- A **container** organises audio and possibly other streams and metadata in a file.
- A **codec** encodes or decodes the audio signal. It may be lossless or lossy.

The filename extension alone does not always establish the actual encoding. Inspect the file's media properties.

### 5.1 WAV

WAV is a common container for audio, often used with uncompressed PCM audio. It is convenient for many annotation and machine-learning workflows because it can preserve a straightforward representation of the signal.

Advantages:
- Broad support in audio tools.
- Often stores uncompressed PCM.
- Useful for precise signal processing and annotation.
- Straightforward duration and sample calculations when properties are known.

Limitations:
- Larger files than compressed formats.
- A WAV extension does not guarantee a particular encoding or sample format.
- Metadata support and handling can vary between tools.

### 5.2 FLAC

FLAC is a lossless compressed audio format. It reduces file size while preserving the encoded audio samples exactly.

Advantages:
- Smaller than uncompressed PCM in many cases.
- No lossy audio compression.
- Useful for archival and processing workflows where supported.

Limitations:
- Some annotation platforms may not support it directly.
- Files may need conversion for particular tools.
- Conversion and metadata handling should be tested.

### 5.3 MP3 and AAC

MP3 and AAC are commonly used lossy compression formats. They can reduce storage and transfer costs substantially.

Advantages:
- Smaller files.
- Broad support across consumer devices and applications.
- Useful for streaming and distribution.

Limitations:
- Lossy compression may remove or alter audio detail.
- Repeated lossy re-encoding can compound quality loss.
- Compression artefacts can affect transcription or acoustic annotation.

For high-precision work, use the highest-quality approved source available. Do not convert a lossy file repeatedly or claim that converting it to WAV restores information already discarded.

### 5.4 OGG and Opus

OGG is a container commonly associated with Vorbis or Opus audio. Opus is designed for efficient speech and audio compression and is widely used in real-time communication.

Tool support varies. Verify the exact codec and container combination rather than assuming all OGG files behave identically.

### 5.5 Format comparison

| Format or encoding | Typical characteristic | Annotation consideration |
|---|---|---|
| WAV with PCM | Often uncompressed | Useful working format; larger storage |
| FLAC | Lossless compression | Preserves samples; verify tool support |
| MP3 | Lossy compression | Compression may affect subtle detail |
| AAC | Lossy compression | Common distribution format; inspect quality |
| OGG with Opus | Efficient compressed audio | Confirm platform compatibility |
| OGG with Vorbis | Lossy compressed audio | Confirm codec and decoding support |

A project should define an accepted format profile, including container, codec, sample rate, channel policy and any required bit depth.

## 6. Audio properties that must be preserved

### 6.1 Sample rate

Sample rate is the number of audio samples captured per second, measured in hertz (Hz). For example, 16,000 samples per second is written as 16 kHz.

A higher sample rate can represent a wider frequency range, but higher is not automatically better for every task. The required sample rate depends on the recording source and project needs.

Do not change the sample rate casually. Resampling creates a new representation and should be performed using a documented method.

### 6.2 Bit depth

For PCM audio, bit depth describes the number of bits used to represent each sample. Common values include 16-bit and 24-bit PCM.

Bit depth affects quantisation precision and file size. It should be recorded accurately, not guessed from the filename.

### 6.3 Channels

A file may be mono, stereo or contain more channels.

- **Mono:** One channel.
- **Stereo:** Two channels, often representing left and right.
- **Multichannel:** More than two channels, potentially representing separate microphones or spatial channels.

Do not automatically downmix stereo or multichannel audio. Separate channels may help distinguish speakers or preserve source information. Follow the project policy and retain the original source.

### 6.4 Duration, samples and file size

For uncompressed PCM audio, a simplified estimate of raw audio data size is:

\\[
\\text{Bytes} = \\text{Duration} \\times \\text{Sample Rate} \\times \\text{Channels} \\times \\frac{\\text{Bit Depth}}{8}
\\]

Example: one minute of mono, 16 kHz, 16-bit PCM audio:

\\[
60 \\times 16,000 \\times 1 \\times 2 = 1,920,000 \\text{ bytes}
\\]

This is approximately 1.92 MB using decimal megabytes, before container overhead and metadata. Actual file size may differ.

The formula applies to uncompressed PCM sample data. It does not directly predict the size of MP3, AAC, FLAC or Opus files.

### 6.5 Sample index and time

For constant sample rate audio, a sample index can be converted to time:

\\[
t = \\frac{n}{f_s}
\\]

Where:
- **t** is time in seconds.
- **n** is the sample index.
- **f_s** is the sample rate in samples per second.

At 16 kHz, sample index 80,000 corresponds to:

\\[
80,000 / 16,000 = 5 \\text{ seconds}
\\]

This relationship is useful when validating timestamps and understanding sample-based annotation tools.

## 7. Metadata and provenance

A recording should be accompanied by enough metadata to identify and process it without exposing unnecessary personal information.

### 7.1 Recommended recording metadata

A dataset manifest may contain:

- Stable recording ID.
- Relative file path.
- File checksum.
- Container and codec.
- Duration.
- Sample rate.
- Bit depth where applicable.
- Channel count.
- Language or task-relevant language code, where known and appropriate.
- Recording date or source date only when required and permitted.
- Source or collection reference.
- Consent or rights status.
- Data classification and access restrictions.
- Dataset version.
- Processing history.

Avoid storing a speaker's real name, phone number, address or other personal details unless strictly necessary, authorised and protected.

### 7.2 Provenance

Provenance records where a recording came from and how it was handled. It may include:

- Collection method.
- Source organisation or approved collection reference.
- Rights and consent documentation reference.
- Original filename.
- Date received.
- Original file checksum.
- Any conversion or normalisation operation.
- Tool and software version.
- Operator or process identifier.
- Output checksum.

Provenance makes it possible to trace an annotation back to the approved source and understand transformations that may affect the signal.

### 7.3 Checksums

A cryptographic checksum such as SHA-256 can help verify file integrity. If the checksum of a file changes, its bytes have changed. This does not prove that the file is authentic or that its contents are correct; it is an integrity check.

Store checksums in the manifest and recompute them after transfer or packaging when required.

## 8. Annotation output formats

A format should be selected according to the structure and downstream use of the task.

### 8.1 JSON

JSON is useful for nested structures such as recordings containing segments, speakers, labels and metadata.

Synthetic example:

~~~json
{
  "recording_id": "AUD-0007",
  "audio_file": "audio/AUD-0007.wav",
  "duration_seconds": 12.4,
  "sample_rate_hz": 16000,
  "channels": 1,
  "schema_version": "audio-annotation-1.0",
  "segments": [
    {
      "segment_id": "SEG-001",
      "start": 0.42,
      "end": 1.18,
      "text": "Good morning.",
      "speaker_id": "SPEAKER_01",
      "tags": []
    },
    {
      "segment_id": "SEG-002",
      "start": 1.40,
      "end": 2.05,
      "event_type": "laughter",
      "speaker_id": "SPEAKER_01",
      "tags": ["non_speech_vocalisation"]
    }
  ],
  "speakers": [
    {
      "speaker_id": "SPEAKER_01",
      "description": "First audible speaker in this recording"
    }
  ]
}
~~~

JSON is flexible, but flexibility creates a need for a precise schema. Define required fields, data types, allowed labels, null handling and overlap rules.

### 8.2 JSON Lines (JSONL)

JSONL stores one JSON object per line. It is useful when each line represents one recording, segment or task item and records need to be streamed or processed independently.

Synthetic example:

~~~jsonl
{"recording_id":"AUD-0007","segment_id":"SEG-001","start":0.42,"end":1.18,"text":"Good morning.","speaker_id":"SPEAKER_01"}
{"recording_id":"AUD-0007","segment_id":"SEG-002","start":1.40,"end":2.05,"event_type":"laughter","speaker_id":"SPEAKER_01"}
~~~

The project must define whether a line represents a recording or a segment. Mixing these conventions makes processing difficult.

### 8.3 CSV and TSV

CSV and TSV are tabular formats. They work well for flat segment-level records and spreadsheet review.

Example columns:

~~~text
recording_id,segment_id,start,end,text,speaker_id,event_type
AUD-0007,SEG-001,0.42,1.18,"Good morning.",SPEAKER_01,
AUD-0007,SEG-002,1.40,2.05,,SPEAKER_01,laughter
~~~

Limitations:
- Nested structures are awkward.
- Lists and multiple tags need an agreed encoding.
- Commas, quotes, tabs and line breaks require correct escaping.
- Empty values, nulls and missing fields must be distinguished by policy.
- A spreadsheet may silently reinterpret timestamps or identifiers.

Use CSV or TSV only when the schema is sufficiently flat and import/export behaviour has been tested.

### 8.4 Task-specific formats

Some tools and research workflows use task-specific formats for speech recognition, diarization, alignment or event detection. Examples include:

- Plain text transcripts paired with audio.
- Time-marked transcript formats such as WebVTT or SRT for captioning.
- RTTM-style representations for diarization and time-marked speaker activity.
- Tool-specific JSON exports.
- Dataset-specific manifests and annotation conventions.

A format's existence does not mean it supports every task. Caption formats, for example, may not preserve word-level speaker and event metadata required by a richer annotation project.

### 8.5 Format selection principles

Choose a format that:

1. Represents every required annotation field.
2. Preserves timing precision and speaker relationships.
3. Supports the expected downstream tools.
4. Can be validated automatically.
5. Is documented and versioned.
6. Can be reviewed by humans without ambiguous interpretation.
7. Does not discard provenance or quality information.

## 9. Dataset directory structure

A consistent directory layout reduces confusion and makes packages easier to validate.

Example:

~~~text
audio-dataset/
├── README.md
├── manifest.csv
├── schema/
│   ├── audio-annotation.schema.json
│   └── taxonomy.yaml
├── audio/
│   ├── AUD-0001.wav
│   ├── AUD-0002.wav
│   └── AUD-0003.flac
├── annotations/
│   ├── train.jsonl
│   └── validation.jsonl
├── reviews/
│   ├── qa-summary.csv
│   └── adjudication-log.csv
├── documentation/
│   ├── annotation-guidelines.md
│   ├── data-dictionary.md
│   └── conversion-log.csv
└── checksums/
    └── sha256.txt
~~~

This is an example, not a universal folder convention. Adapt it to the platform, project and data sensitivity. Restrict access to audio and review records according to the approved policy.

### 9.1 Naming conventions

Use stable, predictable identifiers. For example:

- Recording: AUD-0001
- Segment: AUD-0001-SEG-0001
- Speaker: SPEAKER_01 within a recording, if the policy is recording-local
- Review: QA-0001

Avoid names that expose personal information. Do not use a person's name, phone number or email address as a recording filename.

## 10. The dataset manifest

A manifest connects recording IDs to files and metadata. It is often the starting point for ingestion and validation.

Synthetic CSV example:

~~~csv
recording_id,relative_path,duration_seconds,sample_rate_hz,channels,format,language,rights_status,split
AUD-0001,audio/AUD-0001.wav,18.42,16000,1,WAV_PCM,en,approved,train
AUD-0002,audio/AUD-0002.flac,32.10,48000,2,FLAC,en,approved,validation
AUD-0003,audio/AUD-0003.wav,9.75,16000,1,WAV_PCM,sw,approved,train
~~~

The example uses synthetic identifiers and values. Real projects should define controlled vocabularies for language codes, rights status, split names and audio formats.

### 10.1 Manifest validation

Check that:

- Every recording ID is unique.
- Every relative path exists inside the dataset package.
- No path escapes the intended package directory.
- Every file can be opened and decoded.
- Declared duration and audio properties match the file.
- The checksum matches the actual file.
- Rights or consent status is approved for the intended use.
- Split values belong to the approved set.
- No annotation references an unknown recording.
- Every required recording has an annotation or an explicit status explaining why it does not.

## 11. Preparing audio for annotation

Preparation should make data usable without silently changing its meaning.

### Step 1 — Receive and register

Record the source, collection reference, arrival date, rights or consent status and original filename. Assign a stable recording ID. Preserve the original file in the approved source area.

### Step 2 — Inspect media properties

Check that each file can be decoded. Record container, codec, sample rate, bit depth where applicable, channel count and duration. Identify corrupted, truncated or unsupported files.

### Step 3 — Check quality

Listen to a sample or the full recording according to the project policy. Identify clipping, severe noise, silence, channel problems, incomplete speech and other issues relevant to the task.

Do not automatically reject every noisy recording. The task may specifically require annotation of real-world noisy audio. Record quality issues and apply the project's inclusion rules.

### Step 4 — Apply approved transformations

Possible transformations include:
- Resampling to a required rate.
- Channel selection or downmixing.
- Format conversion.
- Trimming according to an explicit task boundary.
- Loudness normalisation, when approved.
- Splitting long files into manageable tasks.

Every transformation should have a documented reason, method, tool version and output identity. Retain the original source and do not overwrite it.

### Step 5 — Create tasks and metadata

Generate task IDs and annotation records. Attach the correct audio file, instructions, schema version, taxonomy and required metadata. Ensure that the annotator can identify the task without seeing unnecessary personal information.

### Step 6 — Pilot ingestion

Load a small representative sample first. Test playback, waveform display, labels, timing, overlap handling, save behaviour, export and review. Include edge cases, not only clean recordings.

### Step 7 — Release the batch

After the pilot passes, release the approved batch with a manifest, instructions, version information and access controls.

## 12. Splitting and chunking long recordings

Long recordings may be split into smaller annotation tasks. Chunking improves navigation and workload allocation, but it introduces boundary risks.

### 12.1 Chunking principles

- Define whether chunks are based on fixed duration, silence, speaker turns or task-specific boundaries.
- Preserve the original recording ID.
- Store each chunk's start offset in the original recording.
- Avoid cutting words or events where possible.
- If a cut is unavoidable, document the boundary and follow the partial-word policy.
- Provide sufficient context around boundaries when permitted.
- Ensure that annotations can be mapped back to original recording time.
- Avoid creating duplicate or missing time intervals.

### 12.2 Local time versus global time

If a chunk begins at 60 seconds in the original recording and a word begins 2.5 seconds into the chunk:

\\[
\\text{Global Start} = \\text{Chunk Offset} + \\text{Local Start}
\\]

\\[
60 + 2.5 = 62.5 \\text{ seconds}
\\]

The same conversion applies to the end time. The dataset must state whether timestamps are local to the chunk or global to the original recording. Never mix the two conventions in one field without an explicit marker.

### 12.3 Chunk metadata

A chunk record may include:
- Original recording ID.
- Chunk ID.
- Relative audio path.
- Original start offset.
- Original end offset.
- Chunk duration.
- Chunking method and version.
- Whether speech or an event is clipped at a boundary.
- Parent recording checksum.

## 13. Conversion and preprocessing risks

Preprocessing can make files easier to use, but it can also change evidence.

### 13.1 Resampling

Resampling changes the number of samples per second. A correct resampling process should preserve the intended time duration while producing a new sample sequence. Poor conversion can introduce artefacts or incorrect metadata.

### 13.2 Downmixing

Combining stereo channels into mono may make a file easier to process, but it can remove spatial information or make overlapping speakers harder to distinguish. Inspect channel content before applying this transformation.

### 13.3 Normalisation and noise reduction

Loudness normalisation and noise reduction can improve playback, but aggressive processing can distort speech or remove subtle sounds. Keep an unmodified source and document every derived file. Use processed audio only when approved for the task.

### 13.4 Trimming and silence removal

Automatic silence removal can cut quiet speech, breaths or event onsets. If trimming is required, record the exact offsets and verify the result.

### 13.5 Re-encoding

Repeated lossy re-encoding can degrade quality. Avoid unnecessary conversions and retain the highest-quality approved source.

## 14. Dataset versioning and reproducibility

A reliable dataset package should make it possible to identify exactly what was annotated and which rules were applied.

Record:
- Dataset version.
- Annotation schema version.
- Guideline and taxonomy versions.
- Source file checksums.
- Preprocessing pipeline version.
- Annotation tool and export version, where relevant.
- Batch and task identifiers.
- Review and adjudication status.
- Date of package creation.
- Known limitations.

When a guideline changes, do not silently mix old and new annotation conventions. Decide whether existing annotations need migration, re-review or a clear version boundary.

### 14.1 Reproducibility checklist

A second team should be able to answer:

1. Which source audio files were included?
2. Which transformations were applied?
3. Which annotation schema and guidelines were used?
4. Which files and records belong to the dataset version?
5. Which records passed review?
6. What known limitations remain?
7. How can the package be validated again?

## 15. Handoff and delivery package

A professional handoff is more than a folder of audio files.

A typical delivery includes:

- Audio files in the approved format.
- Annotation files in the agreed structure.
- Dataset manifest.
- Schema and taxonomy definitions.
- Annotation guidelines.
- Data dictionary.
- QA summary and unresolved-issue report.
- Adjudication records where appropriate.
- Conversion and preprocessing log.
- Checksums.
- README with package version, contents and instructions.

### 15.1 Handoff README template

~~~markdown
# Audio Dataset Package

## Package information
- Dataset name:
- Dataset version:
- Package date:
- Owner or project reference:
- Annotation schema version:
- Guideline version:

## Contents
- Audio directory:
- Annotation directory:
- Manifest:
- Schema and taxonomy:
- QA and adjudication records:

## Audio profile
- Accepted containers and codecs:
- Sample rates:
- Channel policy:
- Duration range:

## Annotation conventions
- Timestamp reference:
- Segment granularity:
- Speaker ID convention:
- Overlap policy:
- Uncertainty policy:

## Validation
- Validation tool and version:
- Checks performed:
- Validation result:
- Known exceptions:

## Rights and access
- Approved use:
- Access restrictions:
- Retention requirements:
- Contact or escalation route:

## Known limitations
- List documented limitations and unresolved issues.
~~~

Do not include secrets, personal contact details or sensitive source information in a public README.

## 16. Worked example: preparing a small dataset

A project receives three approved synthetic audio files for a speech transcription and diarization task.

**Initial inventory**

| ID | Source format | Duration | Channels | Initial observation |
|---|---|---:|---:|---|
| AUD-0001 | WAV PCM | 18.42 s | 1 | Clear speech |
| AUD-0002 | FLAC | 32.10 s | 2 | Two speakers, channel review needed |
| AUD-0003 | WAV PCM | 9.75 s | 1 | Short recording with clipped ending |

**Preparation decisions**

1. Preserve all original files and compute checksums.
2. Confirm that the FLAC file decodes in the target annotation platform.
3. Inspect both channels of AUD-0002 before deciding whether to retain stereo or create a documented mono derivative.
4. Mark the clipped ending in AUD-0003 as a source limitation; do not invent missing speech.
5. Create a manifest and stable recording IDs.
6. Configure the annotation schema for transcript segments, timestamps and anonymous speaker IDs.
7. Ingest the three files into a pilot project.
8. Test export and verify that segment times and speaker IDs survive the round trip.
9. Record pilot findings and resolve any tool or schema issues before batch release.

**Handoff decision**

The package is released only after the files decode, manifest entries match actual media properties, rights status is confirmed, annotation fields are supported and the pilot export passes validation. AUD-0003 carries a documented limitation so annotators know not to reconstruct missing audio.

This is a workflow example, not a claim that any actual files have been processed.

## 17. Practical labs

These labs are designed for future GeekHub Skills Lab delivery. Use synthetic audio or recordings for which you have appropriate rights and consent.

### Lab 1 — Evaluate annotation tools

Choose two tools or platforms that are available for legitimate evaluation. Compare them using the scorecard in this lesson. Test the same representative task in each, if permitted.

Evaluate playback, waveform navigation, labels, timestamps, speaker handling, review, export, accessibility and privacy controls.

**Deliverable:** A completed tool evaluation scorecard and a short recommendation with limitations.

### Lab 2 — Inspect audio file properties

Use an approved media-inspection tool to inspect a small set of sample audio files. Record container, codec, sample rate, channels, duration and bit depth where available.

Do not infer a property when the tool does not report it.

**Deliverable:** An audio inventory table.

### Lab 3 — Design an annotation output schema

Design a JSON schema or documented field specification for a task containing transcript segments, timestamps, speaker IDs and non-speech events.

Define required fields, data types, allowed values, null handling and overlap behaviour. Include at least two valid and two invalid examples.

**Deliverable:** A versioned schema specification and test examples.

### Lab 4 — Build a dataset manifest and directory layout

Create a synthetic dataset package with at least five recording records. Include stable IDs, relative paths, media properties, rights status and split assignment. Create a directory tree and a README.

**Deliverable:** A dataset manifest, directory structure and package README.

### Lab 5 — Validate and document a chunked recording

Create a synthetic 120-second recording plan divided into chunks. Give each chunk a local start and end time, original offset and duration. Convert one local annotation interval to global recording time.

Check for gaps, unintended overlaps and ambiguous timestamp conventions.

**Deliverable:** A chunk manifest and validation report.

### Lab 6 — Prepare a complete handoff package

Assemble a synthetic package containing audio placeholders or approved sample files, annotations, schema, taxonomy, manifest, QA summary, conversion log and checksums. Run a documented pre-handoff checklist.

**Deliverable:** A reproducible audio dataset handoff package.

## 18. Quality checklist

### Tools
- [ ] Does the selected tool support the required annotation tasks?
- [ ] Have playback, timing, overlap and export behaviours been tested?
- [ ] Are reviewer roles and audit history available where required?
- [ ] Have privacy, security, retention and vendor terms been reviewed?
- [ ] Can annotators use the tool with available devices and connectivity?

### Audio files
- [ ] Can every file be decoded?
- [ ] Are container, codec, sample rate, channels and duration recorded?
- [ ] Are originals preserved?
- [ ] Are conversions approved and documented?
- [ ] Have clipping, noise, truncation and channel issues been recorded?

### Dataset and schema
- [ ] Are recording and segment identifiers stable and unique?
- [ ] Does the manifest match the actual files?
- [ ] Are paths relative and contained within the package?
- [ ] Are schema and taxonomy versions recorded?
- [ ] Are timestamps and speaker references valid?
- [ ] Are chunk offsets and global/local time conventions explicit?

### Handoff
- [ ] Are annotations in the agreed format?
- [ ] Are required metadata and provenance included?
- [ ] Are QA findings and unresolved issues documented?
- [ ] Are checksums available where required?
- [ ] Are access restrictions and retention requirements stated?
- [ ] Can another team validate and understand the package?

## 19. Knowledge check

**1. What is the difference between an audio container and a codec?**

Suggested answer: A container organises the file's streams and metadata; a codec encodes or decodes the audio signal.

**2. Why does converting a lossy MP3 file to WAV not restore the original audio information?**

Suggested answer: WAV conversion changes the container or sample representation but cannot recover audio information already discarded by lossy compression.

**3. What is the raw PCM data size for 10 seconds of mono, 16 kHz, 16-bit audio, ignoring container overhead?**

Suggested answer: 10 × 16,000 × 1 × 2 = 320,000 bytes.

**4. At a sample rate of 16 kHz, what time corresponds to sample index 48,000?**

Suggested answer: 48,000 ÷ 16,000 = 3 seconds.

**5. Why should a team inspect stereo channels before downmixing to mono?**

Suggested answer: The channels may contain useful spatial or speaker-separation information that would be lost or reduced by downmixing.

**6. What is the purpose of a dataset manifest?**

Suggested answer: It connects stable recording identifiers to file paths and relevant metadata so files can be ingested, traced and validated consistently.

**7. A chunk begins 45 seconds into the original recording. A word starts 3.2 seconds into the chunk. What is its global start time?**

Suggested answer: 45 + 3.2 = 48.2 seconds.

**8. Why should the original audio file be preserved when creating a resampled or normalised derivative?**

Suggested answer: The original preserves the source evidence and allows the team to trace, verify or reproduce transformations without relying on a modified copy.

**9. Which is generally better suited to nested recording and segment structures: JSON or CSV? Why?**

Suggested answer: JSON is generally better suited because it naturally represents nested objects and arrays, while CSV is tabular and requires workarounds for nested data.

**10. Name three items that should be included in a professional audio handoff package.**

Suggested answer: Examples include audio files, annotation files, a manifest, schema, taxonomy, guidelines, QA summary, conversion log, checksums and README.

## 20. Completion criteria

A learner is ready to move forward when they can:

- Explain the roles of playback, waveform, annotation and validation tools.
- Compare annotation tools against documented requirements.
- Distinguish common audio containers and codecs.
- Interpret sample rate, bit depth, channels, duration and sample index.
- Select a suitable output format for a defined annotation task.
- Create a stable dataset directory structure and manifest.
- Explain provenance, checksums and dataset versioning.
- Identify the risks of resampling, downmixing, normalisation, trimming and re-encoding.
- Convert local chunk timestamps to original recording time.
- Prepare a handoff package another team can inspect and validate.

## 21. Further reading and reference points

Use current official documentation and project-specific specifications when implementing a real workflow:

- **EBU Tech 3285 (BWF):** Background on the Broadcast Wave Format and audio metadata practices.
- **WAVE file format documentation:** Technical references for RIFF/WAVE structure and supported audio encodings.
- **FLAC documentation:** Format and lossless compression information.
- **IETF RFC 6716:** Opus audio codec specification.
- **IETF RFC 7845:** Ogg Encapsulation for the Opus Audio Codec.
- **JSON Schema documentation:** Guidance for defining and validating structured JSON records.
- **W3C WebVTT specification:** Timed text tracks and caption-oriented formats.
- **NIST and research references for RTTM and diarization evaluation:** Background on speaker activity and diarization output conventions.
- **FFmpeg documentation:** Media inspection and conversion capabilities; use approved versions and documented commands.
- **The project's own annotation platform and schema documentation:** The authoritative source for supported features, exports, fields and task-specific conventions.

Tool versions, file support and specifications can change. Course maintainers should verify current documentation and approved software before cohort delivery.

## 22. Lesson summary

Professional audio annotation depends on more than careful listening. It requires a reliable toolchain, suitable audio formats, consistent metadata, stable identifiers, validated schemas and a reproducible handoff process.

The source recording is evidence. Every transformation should be justified and documented. Every annotation should remain connected to its recording, schema and guideline version. Every delivery should be structured so another team can understand what it contains and verify that it is fit for use.

The professional standard is not to force every project into one file format or one platform. It is to choose tools and formats deliberately, preserve source integrity, protect data and make the workflow traceable.

**Next lesson:** Module 05, Lesson 10 — Integrated Audio and Speech Annotation Project.
