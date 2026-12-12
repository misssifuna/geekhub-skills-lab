# Module 06 · Lesson 09: Video Annotation Tools, Formats and Dataset Preparation

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 06 — Video Annotation and Object Tracking  
**Lesson:** 09  
**Estimated study time:** 180–240 minutes  
**Prerequisites:** Module 06, Lessons 01–08  
**Practice data:** Synthetic scenarios, purpose-created clips or properly licensed video only

## 1. Purpose

Video annotation projects depend on more than the skill of an annotator. They also depend on tools that can represent time, frames, object identities, spatial regions and relationships; formats that preserve those annotations; and dataset preparation processes that make the resulting data reliable and usable.

A tool may make drawing boxes easy but provide limited support for long-term tracking. Another may support segmentation and review workflows but require careful configuration before its exports can be used in a machine-learning pipeline. A dataset may contain excellent labels but still be unusable because frame numbering is inconsistent, source videos are missing, metadata is incomplete or train and test splits leak information.

This lesson explores the practical tool landscape, common video and annotation formats, dataset architecture, preprocessing, validation, versioning and handoff. The goal is not to memorise one platform or file extension. It is to understand how to choose, configure and evaluate a workflow that preserves the meaning of annotations from source video to final dataset.

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Identify the core capabilities required in a video annotation platform.
2. Compare annotation tools using task, workflow, collaboration, export and governance requirements.
3. Distinguish video containers, codecs, frame representations and annotation formats.
4. Explain common formats such as JSON, JSONL, CSV, COCO-style data, MOT-style tracking data, YOLO-style labels and platform-specific exports.
5. Design a directory structure and manifest for a video dataset.
6. Prepare videos, frame samples, metadata and annotation tasks consistently.
7. Preserve track IDs, timestamps, frame references and coordinate conventions during conversion.
8. Validate exports for structural, spatial and temporal consistency.
9. Create reproducible train, validation and test splits without temporal or source leakage.
10. Package, version and hand off a video annotation dataset with clear documentation.

## 3. The video annotation tool landscape

A video annotation tool is an environment for viewing source media, applying labels and managing the annotation workflow. Different projects require different capabilities. A simple clip-classification task may need only a video player and a structured form. Multi-object tracking requires frame navigation, identity management and temporal review. Video segmentation requires mask tools and a way to preserve instance identity across frames.

### 3.1 Core capabilities

Evaluate tools against the following capabilities:

| Capability | Why it matters | Example questions |
|---|---|---|
| Video playback | Annotators need to inspect the source accurately | Can playback speed and frame stepping be controlled? |
| Timeline navigation | Temporal labels need precise boundaries | Can users jump to a timestamp or frame? |
| Frame extraction | Frame-level labels require stable references | Are frame indices and timestamps visible? |
| Object detection | Boxes and class labels are common tasks | Are geometry tools precise and configurable? |
| Tracking | Object identity must persist across frames | Can tracks be created, edited and inspected over time? |
| Segmentation | Pixel-level labels require mask tools | Are polygons, brush masks and instance masks supported? |
| Temporal annotation | Actions and events have intervals | Can overlapping segments be represented? |
| Relations and attributes | Complex scenes need structured context | Can relations link entities and tracks? |
| Review and QA | Production requires inspection and adjudication | Are comments, review queues and audit history available? |
| Export and API | Data must move into downstream workflows | Are formats documented and exports reproducible? |
| Collaboration | Teams need roles and task assignment | Can access, assignment and reviewer roles be controlled? |
| Governance | Video may contain sensitive information | Where is media stored and who can access it? |

A feature checklist is only the beginning. Test the tool with a representative clip and a realistic annotation task before committing a project to it.

### 3.2 Examples of annotation platforms

The following are examples of tools commonly encountered in computer vision and data annotation workflows. They are not endorsements, and their feature sets, pricing, licensing and deployment options can change. Verify current documentation before selecting one.

- **CVAT:** an open-source computer vision annotation platform commonly considered for image and video annotation workflows.
- **Label Studio:** a configurable data-labeling platform that can be used for video and other data types, depending on project configuration.
- **Supervisely:** a computer vision platform with dataset and annotation workflows.
- **Roboflow:** a computer vision platform often used for dataset management, annotation and model-development workflows.

Other teams use custom internal tools, specialist vendors or a combination of media players, scripts and review systems. A platform name alone does not guarantee that the export format or workflow matches a project's needs.

### 3.3 Open-source, hosted and custom tools

**Open-source or self-hosted tools** may offer control over deployment and data location, but the team is responsible for installation, updates, access management, backups and operational support.

**Hosted platforms** may reduce infrastructure work and provide managed collaboration, but the project must assess data residency, retention, access controls, export restrictions and commercial terms.

**Custom tools** can match a specialised schema or workflow closely, but require engineering, maintenance, testing and documentation.

The appropriate choice depends on the project context, not on whether a platform is popular.

## 4. Selecting a tool for a real project

Use a weighted evaluation rather than choosing solely by interface appearance.

### 4.1 Define the task first

Write down the annotation requirements:

- Data type and source video characteristics.
- Required labels: classification, boxes, polygons, masks, tracks, actions, events or relations.
- Frame sampling rate and timeline precision.
- Whether simultaneous or overlapping events occur.
- Expected volume and clip duration.
- Number of annotators, reviewers and administrators.
- Required output format and downstream model pipeline.
- Privacy, security, access and retention requirements.
- Budget, deployment and support constraints.

### 4.2 Build a practical scorecard

An example scorecard:

| Criterion | Suggested importance | Evidence to collect |
|---|---:|---|
| Task coverage | Very high | Complete a representative annotation |
| Temporal precision | Very high | Test frame stepping and interval boundaries |
| Tracking continuity | Very high for tracking tasks | Create, split, merge or correct tracks |
| Segmentation quality | High when masks are required | Inspect mask editing and export |
| Export fidelity | Very high | Compare export with the source annotations |
| Review workflow | High for team projects | Test comments, review and adjudication |
| Security and governance | Mandatory | Review policies and deployment configuration |
| Usability | Medium to high | Observe annotators completing the same task |
| Integration | Project-dependent | Test APIs, storage and downstream ingestion |
| Total cost | Project-dependent | Include setup, licences and operational support |

Weights should reflect project priorities. A task that only requires clip-level classification should not overvalue polygon-editing features.

### 4.3 Run a pilot before scaling

A pilot should use a small but representative set of clips, including difficult examples:

- Short and long clips.
- Different frame rates and resolutions.
- Crowded scenes.
- Occlusion and fast movement.
- Scene transitions.
- Low-light or motion-blurred footage.
- Rare classes and overlapping actions.

Have annotators complete the same task in the candidate tool. Inspect annotation time, error patterns, export quality, reviewer effort and workflow friction. A tool that looks fast in a demonstration may be slow when the task involves identity correction across hundreds of frames.

## 5. Understanding video files and media properties

Before annotation, understand the source video. A video file is not simply a sequence of images stored under a filename.

### 5.1 Containers and codecs

A **container** packages media streams and metadata. Examples include MP4, MOV, MKV and WebM.

A **codec** encodes and decodes the video stream. Examples include H.264/AVC, H.265/HEVC, VP9 and AV1. Audio streams may use codecs such as AAC or Opus.

The container and codec are different concepts. An MP4 file may contain H.264 video and AAC audio, but the file extension alone does not guarantee the exact streams or properties.

### 5.2 Properties to record

Record at least:

- Source filename and stable video ID.
- Container and video codec.
- Width and height in pixels.
- Frame rate and whether it is constant or variable.
- Duration.
- Total decoded frame count where available.
- Pixel aspect ratio and display orientation when relevant.
- Audio stream presence and properties if audio is part of the task.
- File size and checksum.
- Source provenance and licence or authorisation status.

Frame rate, frame count and duration need careful handling. Variable-frame-rate media does not always behave like a simple constant-rate sequence. Use decoded presentation timestamps where precise timing matters.

### 5.3 Frames, timestamps and time bases

A frame index is an ordinal reference to a decoded frame. A timestamp represents a time position in the media timeline. They are related but not interchangeable.

For a constant frame rate f, a simple approximation is:

\[
t \approx \frac{i}{f}
\]

where i is a zero-based frame index and t is time in seconds. This approximation should not replace presentation timestamps when the source uses variable frame rate or when the media pipeline applies frame transformations.

Always document:
- Whether frame numbering begins at zero or one.
- Whether timestamps refer to presentation time or another clock.
- Whether interval end frames are inclusive or exclusive.
- Whether time is measured from the original media or a processed clip.
- How extracted frames are mapped back to the source.

### 5.4 Inspect media before annotation

A media inspection stage should detect:
- Corrupt or unreadable files.
- Unexpected duration or resolution.
- Missing or duplicated frames.
- Incorrect orientation.
- Variable frame rate where the workflow assumes constant frame rate.
- Audio/video synchronization issues when audio matters.
- Unexpected black frames or abrupt truncation.
- Files that do not match the manifest.

Do not silently transcode or resample media without recording the transformation. Preprocessing can change frame indices, timestamps, image dimensions and visual quality.

## 6. Common annotation formats

An annotation format determines how labels, coordinates, identities, timestamps and relationships are represented. There is no single universal format for every video task.

### 6.1 JSON and JSONL

JSON represents structured objects and arrays. It is useful for nested annotations such as videos, frames, tracks, masks, actions and relationships.

JSON Lines (JSONL) stores one JSON object per line. It is useful for large collections that can be processed record by record.

Example project-specific JSON structure:

~~~json
{
  "video_id": "SYNTH-VIDEO-001",
  "source": {
    "file": "video-001.mp4",
    "width": 1920,
    "height": 1080,
    "frame_rate": 30,
    "duration_seconds": 12.0
  },
  "frame_convention": {
    "index_base": 0,
    "end_frame_inclusive": true
  },
  "tracks": [
    {
      "track_id": "track-01",
      "category": "vehicle",
      "observations": [
        {
          "frame_index": 0,
          "timestamp_seconds": 0.0,
          "bbox_xyxy_normalized": [0.12, 0.24, 0.36, 0.61],
          "occluded": false
        },
        {
          "frame_index": 1,
          "timestamp_seconds": 0.033333,
          "bbox_xyxy_normalized": [0.13, 0.24, 0.37, 0.61],
          "occluded": false
        }
      ]
    }
  ],
  "segments": [
    {
      "segment_id": "action-01",
      "label": "moving",
      "start_frame": 0,
      "end_frame": 35,
      "track_ids": ["track-01"]
    }
  ]
}
~~~

This is an illustrative schema, not a standard specification. Its coordinate order, units, frame convention and field names must be documented.

### 6.2 CSV and TSV

CSV and TSV are convenient for tabular records such as:
- Video metadata.
- Clip-level labels.
- Frame-level classifications.
- Track summaries.
- Segment intervals.
- Review findings.

They are less convenient for deeply nested structures such as per-frame masks or complex scene graphs. A common pattern is to store one row per annotation unit and use stable IDs to link related records.

### 6.3 COCO-style formats

COCO-style annotation structures are widely used for image object detection and segmentation. They represent images, categories and annotations, commonly including bounding boxes, segmentation and category IDs.

For video tasks, teams may extend image-oriented structures with video IDs, frame indices, timestamps and track identifiers. Such extensions must be explicitly documented; do not assume that every COCO-compatible reader understands a project's video-specific fields.

### 6.4 YOLO-style formats

YOLO-style text labels are often compact, with a class identifier and normalized box coordinates for an image. Video datasets may use extracted frames as images, with a corresponding label file for each frame.

A frame-based layout can be useful for object detection training, but it may not preserve the full temporal structure of tracks, events or action intervals. Keep a separate mapping or richer source annotation when temporal information matters.

### 6.5 MOT-style tracking formats

MOT challenge-style data commonly represents frame number, object identity, bounding-box coordinates and additional fields in a row-oriented format. It is useful for multi-object tracking benchmarks and evaluation workflows.

Check the exact benchmark or tool specification before generating files. Column meaning, frame numbering, coordinate conventions and ignored/distractor regions can differ between datasets and evaluation protocols.

### 6.6 Platform-specific formats

Annotation platforms may provide native formats such as XML, JSON or project archives. Native exports can preserve interface-specific metadata that a generic interchange format may not capture.

Keep an untouched export of the original annotation project when permitted. Convert a copy into the downstream training format, and verify that the conversion preserves required information.

### 6.7 Format selection by task

| Task | Commonly useful representation | Important information to preserve |
|---|---|---|
| Clip classification | CSV or JSON | Video ID, label, taxonomy version |
| Frame classification | CSV, JSON or image labels | Frame ID, timestamp, class |
| Object detection | COCO-style or YOLO-style | Frame mapping, category, geometry |
| Multi-object tracking | MOT-style or structured JSON | Track ID, frame, box, visibility |
| Action recognition | JSON, CSV or benchmark-specific | Segment boundaries, action labels |
| Temporal events | JSON or JSONL | Start/end times, participants, event type |
| Video segmentation | Platform-native or structured mask format | Frame, instance, mask encoding, track |
| Scene relationships | Nested JSON or graph representation | Nodes, directed edges, temporal validity |

The downstream consumer determines the final format. The richest annotation representation should be retained as the source of truth, with task-specific exports generated from it.

## 7. Dataset architecture and directory structure

A consistent directory structure makes a dataset easier to inspect, validate, version and hand off.

Example:

~~~text
video-dataset/
├── README.md
├── dataset-card.md
├── manifest/
│   ├── videos.csv
│   ├── splits.csv
│   └── checksums.txt
├── media/
│   ├── train/
│   ├── validation/
│   └── test/
├── annotations/
│   ├── source/
│   ├── normalized/
│   └── exports/
├── frames/
│   ├── train/
│   ├── validation/
│   └── test/
├── schemas/
│   ├── annotation-schema.json
│   └── taxonomy.json
├── qa/
│   ├── sampling-plan.md
│   ├── validation-report.json
│   └── adjudication-log.jsonl
└── docs/
    ├── annotation-guidelines.md
    ├── preprocessing.md
    └── changelog.md
~~~

This is one possible structure. Large datasets may store media in object storage and keep only manifests and references in the project repository. Do not commit large or restricted source videos to a public code repository.

### 7.1 Stable identifiers

Use stable IDs that do not depend on a filename that may later change.

Examples:
- Video ID: VID-000123
- Frame ID: VID-000123-F000045
- Track ID: VID-000123-TRK-0007
- Segment ID: VID-000123-SEG-0012

Track IDs are often scoped to a video. If the project requires globally unique IDs, define how global identity is assigned and avoid accidental reuse.

### 7.2 The video manifest

A manifest records one row per source video or clip. Useful fields include:

| Field | Description |
|---|---|
| video_id | Stable dataset identifier |
| source_filename | Original or controlled storage filename |
| source_uri | Approved storage reference |
| duration_seconds | Media duration |
| width, height | Decoded frame dimensions |
| frame_rate | Nominal or measured frame rate |
| frame_count | Decoded frame count, when established |
| codec, container | Media encoding details |
| checksum | File integrity identifier |
| source_group_id | Original source or recording group |
| split | Train, validation or test |
| licence_status | Permission or rights status |
| annotation_status | Not started, in progress, reviewed or accepted |
| schema_version | Annotation schema version |
| guideline_version | Guideline version used |

Do not place passwords, access tokens or private personal details in manifests. Use controlled references for restricted storage locations.

## 8. Preparing video for annotation

Preparation should preserve the original source and record every transformation.

### 8.1 Intake and source verification

At intake:
1. Confirm that the project is authorised to use the media.
2. Assign a stable video ID.
3. Preserve the original file in approved storage.
4. Compute a checksum.
5. Inspect media metadata.
6. Check readability and duration.
7. Record provenance and restrictions.
8. Compare the media against the expected manifest.

A checksum such as SHA-256 can help verify that a file has not changed. It does not prove that the source is authentic or that the project has permission to use it.

### 8.2 Transcoding and normalization

Transcoding may be necessary when the source format is unsupported or inconsistent. Define:
- Target container and codec.
- Resolution and scaling policy.
- Frame-rate handling.
- Audio handling.
- Colour-space handling where relevant.
- Quality settings.
- Output naming and provenance.

Avoid unnecessary lossy transcoding. Re-encoding can introduce blur, compression artefacts and timing differences that affect small objects or precise boundaries.

Retain the original source and record the derivative file's relationship to it.

### 8.3 Frame extraction and sampling

Not every task requires every frame.

Common strategies include:
- **All-frame annotation:** every decoded frame is labelled; appropriate when temporal continuity and dense masks are required.
- **Fixed-rate sampling:** select frames at a defined interval.
- **Keyframe annotation:** label selected frames and use a documented interpolation or propagation process.
- **Event-centred sampling:** select intervals around events of interest.
- **Adaptive sampling:** vary sampling density based on motion, scene changes or task requirements.

Sampling policy must be consistent and recorded. A model trained on sparse frames should not be assumed to have dense temporal ground truth.

### 8.4 Extracted frame naming

A frame naming convention should preserve the source video ID and frame index.

Example:

~~~text
VID-000123/
├── frame_000000.jpg
├── frame_000001.jpg
├── frame_000002.jpg
└── frame_000003.jpg
~~~

Keep a frame manifest linking each extracted frame to:
- Source video ID.
- Original frame index.
- Presentation timestamp.
- Extraction timestamp or process version.
- Image dimensions.
- Frame checksum if required.

Do not infer a frame's original timestamp from the filename alone unless the naming convention and extraction method guarantee that relationship.

## 9. Dataset splitting without leakage

Train, validation and test splits should support honest evaluation. Video datasets have special leakage risks because adjacent frames and clips from the same recording are highly correlated.

### 9.1 Why random frame splitting is dangerous

Suppose a ten-minute recording is split frame by frame, with some frames in training and nearby frames in testing. The test set may contain nearly identical scenes, objects, backgrounds and camera conditions to those in training. A model can appear to generalise when it has effectively seen the same recording.

This is temporal leakage.

### 9.2 Split at the correct grouping level

Depending on the dataset, split by:
- Original recording.
- Camera or capture session.
- Person or object identity when relevant and permitted.
- Location or environment.
- Collection date or source group.
- Event or sequence.

The grouping choice should match the intended generalisation question. If the model is expected to work on unseen cameras, the test set should include cameras not present in training.

### 9.3 Preserve class coverage without leakage

A stratified split can help preserve rare classes, but do not split correlated frames across sets simply to balance counts. Use group-aware splitting and inspect the distribution afterward.

Document:
- Split proportions.
- Grouping key.
- Random seed where relevant.
- Class distribution.
- Excluded or quarantined data.
- Any manual assignment decisions.

## 10. Annotation conversion and interoperability

Converting annotations from a platform export to a model-training format is a data transformation. It must be tested like software.

### 10.1 Preserve meaning during conversion

Check that the conversion preserves:
- Video and frame identifiers.
- Frame index base.
- Timestamp units and precision.
- Inclusive or exclusive interval boundaries.
- Coordinate origin and units.
- Bounding-box coordinate order.
- Class IDs and taxonomy mapping.
- Track identities.
- Occlusion and visibility attributes.
- Mask encoding and dimensions.
- Event participants and relationship direction.
- Confidence, uncertainty and provenance fields where required.

A conversion can produce valid JSON while silently changing the meaning of every box or timestamp.

### 10.2 Coordinate conversion

A box may be represented as:
- x_min, y_min, x_max, y_max
- x, y, width, height
- Normalized coordinates between 0 and 1.
- Pixel coordinates in the original frame.

For a frame of width W and height H, a pixel coordinate can be normalized as:

\[
x_{norm} = \frac{x_{pixel}}{W}, \qquad
y_{norm} = \frac{y_{pixel}}{H}
\]

The inverse conversion is:

\[
x_{pixel} = x_{norm} W, \qquad
y_{pixel} = y_{norm} H
\]

Confirm whether coordinates refer to pixel edges or pixel centres and whether the maximum coordinate is inclusive. Apply one convention consistently.

### 10.3 Track and temporal conversion

When converting tracks:
- Preserve stable track IDs.
- Preserve frame order.
- Keep observations linked to the correct video.
- Represent missing observations according to the schema.
- Do not interpolate missing positions unless the project explicitly requires it.
- Preserve the original source timeline when clips are trimmed.
- Store a mapping from derivative clip timestamps to original timestamps.

If a clip begins at source time 30 seconds, a local clip timestamp of 2 seconds may correspond to source time 32 seconds. Losing that offset can make annotations impossible to reconcile with the original video.

## 11. Validation before release

Validation should combine automated checks and visual inspection. It should cover the media, manifest, annotation structure and their relationships.

### 11.1 Media validation

- Every manifest entry resolves to the intended media.
- Checksums match the expected source or derivative.
- Duration, dimensions and frame-rate metadata are plausible.
- Frame extraction is reproducible.
- No unexpected corrupt files or missing media remain.

### 11.2 Annotation validation

- Required fields are present.
- Labels belong to the approved taxonomy.
- Frame and timestamp references are valid.
- Boxes have positive dimensions and valid coordinates.
- Masks match the intended frame dimensions.
- Track IDs are valid and scoped correctly.
- Segments have valid start and end boundaries.
- Relations point to existing entities.
- Duplicate records are handled according to policy.
- Uncertainty and occlusion fields follow the schema.

### 11.3 Cross-file validation

Check consistency across:
- Manifest and media files.
- Frame manifest and extracted frames.
- Annotation files and schema.
- Taxonomy and class IDs.
- Track observations and video IDs.
- Split assignments and source groups.
- QA reports and accepted annotation versions.

### 11.4 Visual spot checks

Render a sample of exported annotations back onto the original frames or clips. This catches conversion errors that structural validation may miss, such as swapped coordinate order, incorrect scaling, wrong frame offsets or track colours linked to the wrong IDs.

## 12. Versioning, provenance and reproducibility

A dataset should be reproducible: a future user should be able to identify which source media, guidelines, schema, tool configuration and transformation steps produced it.

Record:
- Dataset name and version.
- Source media version or checksum.
- Annotation guideline version.
- Taxonomy version.
- Schema version.
- Tool name and version.
- Preprocessing code or configuration version.
- Annotation and review dates.
- Adjudication decisions.
- Split definitions.
- Export format and conversion version.
- Known limitations and exclusions.

### 12.1 Versioning strategy

A simple semantic-style version can be used:

- **Major version:** a breaking change to schema, taxonomy or interpretation.
- **Minor version:** new data or backward-compatible annotation additions.
- **Patch version:** corrections that do not change the overall structure or task meaning.

This is a suggested convention, not a universal requirement. The team must define how versions are assigned and how old versions remain accessible.

Never silently replace a released dataset. Publish a new version and record what changed.

### 12.2 Change log

A useful change log answers:
- What changed?
- Why did it change?
- Which videos or annotations were affected?
- Was the schema changed?
- Were old annotations migrated?
- Who approved the change?
- Which downstream datasets or models may be affected?

## 13. Packaging and handoff

A handoff package should allow another team to understand and use the dataset without relying on undocumented knowledge from the original annotators.

Include:

1. Dataset overview and intended use.
2. Source and licensing information.
3. Directory structure.
4. Manifest and stable identifier definitions.
5. Annotation guidelines and taxonomy.
6. Schema and format specification.
7. Coordinate, frame and timestamp conventions.
8. Split definitions and leakage precautions.
9. QA summary and acceptance status.
10. Known limitations and uncertainty policy.
11. Preprocessing and conversion instructions.
12. Version and change log.
13. Contact or ownership route appropriate to the organisation.

### 13.1 Example dataset card

~~~markdown
# Dataset Card: Synthetic Road Scene Video Dataset

## Overview
A synthetic teaching dataset for practising video object detection,
tracking and temporal annotation.

## Intended use
Educational exercises and workflow demonstrations.

## Data sources
Purpose-created synthetic clips. No real personal footage.

## Annotation tasks
- Vehicle and pedestrian detection
- Track identity
- Motion intervals
- Selected interaction events

## Media properties
- Video container: MP4
- Target decoded resolution: 1280 x 720
- Frame convention: zero-based
- Timestamp unit: seconds

## Annotation conventions
- Bounding boxes use normalized xyxy coordinates.
- Track IDs are scoped to a video.
- Segment end frames are inclusive.
- Unknown identity is recorded according to the schema.

## Splits
Videos are assigned by source sequence, not by individual frame.

## Quality assurance
Automated schema validation and temporal visual review.

## Limitations
Synthetic scenes do not represent the full diversity of real-world
road conditions.

## Version
1.0.0
~~~

A dataset card should be truthful about what the data contains and what it does not. Do not describe synthetic data as real-world evidence or claim that a dataset is representative without supporting analysis.

## 14. Worked example: preparing a tracking dataset

A team receives 40 authorised short clips for a multi-object tracking project. The task requires vehicle and pedestrian boxes, stable track IDs and selected action intervals.

The preparation workflow is:

1. Assign each clip a stable video ID.
2. Preserve original media and compute checksums.
3. Inspect codec, dimensions, frame rate and duration.
4. Record source groups so related clips can be split together.
5. Confirm the project frame-index and timestamp conventions.
6. Import a representative sample into the chosen annotation tool.
7. Annotate boxes and tracks using the approved taxonomy.
8. Export the native project format.
9. Convert a copy into the agreed tracking format.
10. Validate IDs, coordinates, frame references and intervals.
11. Render exported annotations for visual spot checks.
12. Split by source recording group into train, validation and test.
13. Produce a manifest, dataset card, QA report and version record.
14. Obtain release approval before downstream use.

### 14.1 Example manifest record

~~~csv
video_id,source_filename,duration_seconds,width,height,frame_rate,source_group_id,split,annotation_status,schema_version
VID-0001,clip_0001.mp4,18.4,1280,720,30,SESSION-A,train,accepted,1.0
VID-0002,clip_0002.mp4,21.2,1280,720,30,SESSION-A,train,accepted,1.0
VID-0003,clip_0003.mp4,15.8,1920,1080,25,SESSION-B,test,accepted,1.0
~~~

These are synthetic records. In a real manifest, frame rate may need a rational or decimal representation, and variable-frame-rate media should be described accurately rather than forced into a misleading constant value.

## 15. Practical labs

Use synthetic clips, purpose-created recordings or properly licensed video. The labs are included for later practice in GeekHub Skills Lab; you do not need to complete them while reading this course.

### Lab 1 — Evaluate annotation platforms

Choose two candidate video annotation tools. Use the same short synthetic clip and a small task requiring boxes, track IDs and one temporal segment.

Compare:
- Playback and frame navigation.
- Annotation speed and usability.
- Track identity management.
- Temporal boundary controls.
- Review and collaboration features.
- Export completeness.
- Security and deployment considerations.

**Deliverable:** A scored tool-selection matrix with a recommendation and limitations.

### Lab 2 — Inspect media metadata

Use a media inspection utility or a provided synthetic metadata record.

Record:
- Container and codec.
- Resolution.
- Frame rate and whether it is constant or variable.
- Duration and decoded frame count.
- Audio stream properties if relevant.
- Checksum and source identifier.

Explain any discrepancy between duration, frame count and nominal frame rate.

**Deliverable:** A media inventory and intake report.

### Lab 3 — Design a video annotation schema

Create a schema for a video with two tracked objects and one action segment.

Include:
- Video ID and source metadata.
- Frame index and timestamp.
- Track ID and category.
- Bounding box with explicit coordinate convention.
- Action label and interval.
- Schema version.

**Deliverable:** A JSON example and a written field specification.

### Lab 4 — Convert and validate coordinates

Use a synthetic frame with known dimensions and a pixel-coordinate bounding box. Convert it to normalized coordinates and back.

Check:
- Coordinate order.
- Normalization by width and height.
- Positive box dimensions.
- Rounding error.
- Whether the converted box renders in the same location.

**Deliverable:** A conversion table and validation notes.

### Lab 5 — Design leakage-safe dataset splits

Use a synthetic dataset with multiple clips from the same recording sessions.

Create train, validation and test assignments grouped by source session. Compare the result with a naive random frame split and explain why the latter is unsafe.

**Deliverable:** A split manifest, grouping policy and leakage assessment.

### Lab 6 — Package a dataset handoff

Create a miniature dataset package with:
- Directory structure.
- Video manifest.
- Annotation schema.
- Taxonomy.
- Dataset card.
- QA summary.
- Version and change log.
- Known limitations.

**Deliverable:** A handoff checklist and a sample package structure.

## 16. Common mistakes and how to avoid them

| Mistake | Why it is harmful | Better practice |
|---|---|---|
| Choosing a tool before defining the task | Essential features may be missing | Write requirements and run a pilot |
| Assuming a file extension defines the codec | Media properties may be misread | Inspect streams and metadata |
| Treating frame index as timestamp | Timing can drift or become invalid | Preserve both and document the mapping |
| Exporting only extracted image labels | Track and temporal information may be lost | Retain a richer source annotation |
| Converting formats without a test | Coordinates and IDs can change silently | Validate with round-trip and visual checks |
| Splitting adjacent frames across sets | Causes temporal leakage | Split by recording or source group |
| Overwriting original media | Removes provenance and makes reproduction difficult | Preserve originals and record derivatives |
| Omitting taxonomy and schema versions | Labels become difficult to interpret | Version definitions with the dataset |
| Sharing large or restricted media in public repositories | Creates security and rights risks | Use approved controlled storage |
| Handing off files without documentation | Downstream users must guess conventions | Include a dataset card and manifest |

## 17. Practical labs: expected evidence and submission standards

A strong submission should include:
- Tool and version information.
- Source video identifiers and provenance.
- Media properties and checksum where required.
- Explicit frame, timestamp and coordinate conventions.
- Schema and taxonomy versions.
- Conversion steps and validation evidence.
- Split grouping policy.
- QA status and known limitations.
- Reproducible file and directory references.

A file that opens successfully is not necessarily a correct dataset. The handoff must preserve the meaning of the annotation and make its limitations visible.

## 18. Knowledge check

1. Why should a video annotation tool be evaluated using a representative pilot?
2. What is the difference between a video container and a codec?
3. Why are frame indices and timestamps not interchangeable?
4. When might JSONL be more useful than one large JSON document?
5. Why might a YOLO-style frame label be insufficient for a multi-object tracking task?
6. What information should a video manifest preserve?
7. Why should the original source video be retained after transcoding?
8. What is temporal leakage, and how can group-aware splitting reduce it?
9. What information must be preserved when converting bounding boxes between coordinate systems?
10. Why should exported annotations be rendered back onto sample frames?
11. What is the purpose of dataset and schema versioning?
12. What should a responsible dataset handoff include?

### Answer key

1. A pilot reveals whether the tool supports the real task, difficult edge cases, export requirements and reviewer workflow before the project scales.
2. A container packages streams and metadata; a codec encodes and decodes the media stream.
3. Frame index is an ordinal frame reference, while timestamp represents a media time. Variable frame rates and processing changes can make a simple conversion inaccurate.
4. JSONL supports record-by-record processing and can be convenient for large datasets or streaming pipelines.
5. A simple frame label may not preserve persistent track IDs, temporal continuity, events or segment boundaries.
6. Stable ID, source reference, duration, dimensions, frame rate, frame count where known, codec, checksum, source group, split, rights status and annotation versions.
7. The original is needed for provenance, reproducibility and comparison with processed derivatives.
8. Temporal leakage occurs when highly correlated frames or clips from the same recording appear in different splits. Group-aware splitting keeps related source material together.
9. Coordinate order, origin, units, frame dimensions, normalization rule, pixel-edge or centre convention, and rounding behaviour.
10. Visual rendering catches conversion mistakes such as coordinate swaps, scaling errors, frame offsets and incorrect identity links.
11. Versioning identifies which data, guidelines, schema and transformations produced a release and makes changes traceable.
12. Dataset overview, provenance, manifest, guidelines, taxonomy, schema, coordinate and time conventions, split definitions, QA report, limitations, preprocessing instructions and version history.

## 19. Completion checklist

- [ ] Identify the core capabilities needed in a video annotation platform.
- [ ] Evaluate tools using a representative pilot.
- [ ] Distinguish containers, codecs, frames and timestamps.
- [ ] Explain the strengths and limitations of common annotation formats.
- [ ] Design a stable video manifest and directory structure.
- [ ] Preserve original media and document preprocessing.
- [ ] Choose an appropriate frame-sampling strategy.
- [ ] Convert annotations without losing identities or temporal meaning.
- [ ] Validate media, annotations and cross-file references.
- [ ] Design leakage-safe train, validation and test splits.
- [ ] Version the dataset, schema, taxonomy and conversion process.
- [ ] Prepare a complete, documented handoff package.

## 20. Completion criteria

A learner is ready to progress when they can evaluate a video annotation tool against project requirements, explain a source video's technical properties, design a schema and manifest, convert sample annotations without changing their meaning, validate the resulting dataset, create group-aware splits and prepare a reproducible handoff.

The learner should understand that the annotation platform is only one part of the data pipeline. Media provenance, time and coordinate conventions, export fidelity, validation and documentation are equally important.

## 21. Further reading and reference topics

Consult current official documentation for:
- CVAT, Label Studio, Supervisely and Roboflow, where relevant to a project.
- FFmpeg and media probing tools for inspecting and transforming video.
- COCO dataset formats and evaluation conventions.
- MOTChallenge data formats and tracking evaluation.
- YOLO dataset conventions for frame-based object detection.
- JSON Schema for validating structured annotation records.
- Dataset documentation and data-card practices.
- Data protection, licensing and secure media-handling requirements applicable to the source material.

Tool capabilities and format specifications evolve. Always check the current official documentation and the exact version used by the project.

---

**End of Module 06, Lesson 09.**

**Next lesson:** Module 06, Lesson 10 — Integrated Video Annotation and Object Tracking Project.
