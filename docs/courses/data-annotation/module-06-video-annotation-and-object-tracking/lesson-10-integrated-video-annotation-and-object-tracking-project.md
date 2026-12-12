# Module 06 · Lesson 10: Integrated Video Annotation and Object Tracking Project

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 06 — Video Annotation and Object Tracking  
**Lesson:** 10 — Module Capstone  
**Estimated study time:** 4–6 hours  
**Prerequisites:** Module 06, Lessons 01–09  
**Practice data:** Synthetic, purpose-created or properly licensed video only

## 1. Capstone overview

Welcome to the Module 06 capstone.

Throughout this module, we have examined video as a temporal visual medium and learned how to annotate frames, detect objects, maintain track identities, segment actions, represent interactions and events, create spatiotemporal masks, describe motion and behaviour, review annotation quality, and prepare datasets for downstream use.

This capstone brings those skills together in one end-to-end project.

You will act as part of a professional video annotation team receiving a small collection of authorised video clips. Your responsibility is to turn those clips into a structured, quality-controlled dataset that another team can understand and use.

The project is not simply about drawing accurate boxes. It tests whether you can preserve meaning across space and time, make defensible annotation decisions, document uncertainty, maintain identity consistency, validate exports and deliver a reproducible dataset.

### Project scenario

A fictional transport-safety research team has commissioned a dataset of short, synthetic road-scene videos. The team wants to study how vehicles and pedestrians move through a controlled scene and how selected interactions unfold.

The project requires:
- Video and frame metadata.
- Object detection for selected classes.
- Consistent object tracks across frames.
- Temporal segments for selected actions.
- Relationships and interaction events.
- Selected instance masks on designated frames.
- Motion and trajectory records for tracked objects.
- Quality assurance and adjudication records.
- A documented dataset package.

All IDs, labels and examples in this lesson are illustrative. Use synthetic clips or properly licensed media. Do not use identifiable personal footage without a lawful basis, appropriate authorisation and suitable safeguards.

## 2. Learning objectives

By completing this capstone, you should be able to:

1. Translate a project brief into annotation requirements and acceptance criteria.
2. Inspect and prepare a video collection with stable identifiers and provenance.
3. Apply a consistent taxonomy and annotation schema.
4. Annotate objects and bounding boxes on selected frames.
5. Maintain track identity across time, including occlusion and reappearance decisions.
6. Segment actions and events using defensible temporal boundaries.
7. Represent relationships between objects and link events to tracks.
8. Produce selected segmentation masks and motion records.
9. Validate spatial, temporal, identity and structural consistency.
10. Review disagreements, document adjudication and make a release decision.
11. Package the dataset with manifests, schemas, QA evidence and version history.
12. Explain limitations and communicate the handoff to a downstream team.

## 3. Project brief and scope

### 3.1 Dataset requirements

The fictional project contains 12 short clips from three synthetic recording sessions. Each clip is between 8 and 20 seconds long. The videos show a controlled crossing with a small number of vehicles and pedestrians.

The target annotation classes are:

| Class | Definition | Example |
|---|---|---|
| pedestrian | A visible human road user in the scene | A person walking across the crossing |
| car | A passenger vehicle | A sedan moving through the scene |
| bus | A passenger bus | A bus approaching the crossing |
| bicycle | A bicycle, with or without a visible rider | A bicycle moving along the road |
| traffic_signal | A visible traffic control signal | A pedestrian or vehicle signal |

The taxonomy is intentionally small. A production project would need additional definitions for difficult cases, including partially visible objects, reflections, toys or models, background signage and ambiguous objects.

### 3.2 Required annotation units

The project uses several annotation units:

- **Video-level:** source metadata, session group and clip-level notes.
- **Frame-level:** selected frame references and image-level properties.
- **Object-level:** category, bounding box, visibility and attributes.
- **Track-level:** persistent identity within one video.
- **Segment-level:** action or event interval.
- **Relationship-level:** a relation between two or more annotated entities.
- **Mask-level:** pixel-level instance region on selected frames.
- **QA-level:** validation result, reviewer finding and adjudication decision.

These units are related but not interchangeable. A track is not an action segment. An action segment is not an object category. A bounding box does not replace a segmentation mask.

### 3.3 Project boundaries

The project does not attempt to:
- Identify real-world people.
- Infer a person's intentions, identity, health or other sensitive characteristics.
- Determine legal fault or responsibility for an incident.
- Predict future behaviour.
- Label events that are not supported by visible evidence.
- Treat the synthetic sample as representative of all real-world road conditions.

Annotators describe what is observable under the project guidelines. They do not turn visual annotation into speculation.

## 4. Project workflow

Use the following stages in order. A stage should not be considered complete merely because its files exist; it must satisfy its acceptance checks.

1. Intake and authorisation.
2. Media inspection and dataset inventory.
3. Taxonomy and guideline confirmation.
4. Annotation task setup and pilot.
5. Frame selection and object detection.
6. Track creation and identity review.
7. Temporal action and event annotation.
8. Relationships, masks and motion records.
9. Automated validation and visual QA.
10. Adjudication and correction.
11. Dataset export and packaging.
12. Release review and handoff.

A team may iterate between annotation and QA. If a guideline changes, affected annotations must be identified and reviewed rather than silently left under an outdated interpretation.

## 5. Stage 1 — Intake and media inventory

### 5.1 Confirm source authorisation

Before opening the media for annotation:
- Confirm the source and permitted use.
- Record any restrictions on storage, access, retention or redistribution.
- Assign a project owner and authorised roles.
- Ensure that annotators only access the media needed for their work.
- Record whether the media is synthetic, licensed, internally created or otherwise authorised.

### 5.2 Assign stable identifiers

Use a stable video identifier that does not depend on a changeable filename.

Example:
- Project: GH-VIDEO-01
- Video: GH-VIDEO-01-VID-0001
- Frame: GH-VIDEO-01-VID-0001-F000120
- Track: GH-VIDEO-01-VID-0001-TRK-0003
- Segment: GH-VIDEO-01-VID-0001-SEG-0002
- QA issue: GH-VIDEO-01-QA-0007

Track IDs are scoped to a video in this project. The same track ID string may appear in a different video only if the schema clearly scopes it by video ID. Never assume that two objects in separate clips are the same physical object.

### 5.3 Inventory the source media

For each clip, record:
- Video ID and source filename.
- Recording session group.
- Container and codec.
- Resolution and orientation.
- Frame rate and whether it is constant or variable.
- Duration and decoded frame count where available.
- Checksum and storage reference.
- Source authorisation status.
- Processing status.

Example synthetic inventory:

~~~csv
video_id,source_filename,session_group,duration_seconds,width,height,frame_rate,split
GH-VIDEO-01-VID-0001,synthetic_001.mp4,SESSION-A,12.0,1280,720,30,train
GH-VIDEO-01-VID-0002,synthetic_002.mp4,SESSION-A,15.5,1280,720,30,train
GH-VIDEO-01-VID-0003,synthetic_003.mp4,SESSION-B,10.2,1920,1080,25,validation
GH-VIDEO-01-VID-0004,synthetic_004.mp4,SESSION-C,18.0,1280,720,30,test
~~~

This is a small illustrative excerpt, not the complete 12-video inventory.

### 5.4 Intake acceptance checks

A clip is ready for annotation only when:
- It can be decoded and inspected.
- Its ID and manifest record are present.
- Its source authorisation is confirmed.
- Required metadata is recorded or explicitly marked unavailable.
- Any known corruption, timing or quality issue is documented.
- The project has assigned the correct split group.

## 6. Stage 2 — Taxonomy and annotation guidelines

A taxonomy defines the allowed labels. Guidelines explain how annotators should apply them.

### 6.1 Class definitions and decision rules

For every class, define:
- Name and stable class ID.
- Positive examples.
- Negative examples.
- Inclusion and exclusion rules.
- Treatment of partial visibility.
- Treatment of ambiguous cases.
- Whether the class is mutually exclusive with another label.
- Required attributes.

Example:

| Label | Include | Exclude or clarify |
|---|---|---|
| pedestrian | Visible person moving or present in the road scene | Printed image of a person on a sign |
| car | Passenger car with sufficient visual evidence | Unclear distant vehicle; use uncertainty policy |
| bus | Bus with sufficient visual evidence | Large truck; do not force into bus |
| bicycle | Visible bicycle | Unclear wheel-like shape without sufficient evidence |
| traffic_signal | Physical traffic-control signal | Decorative light or unrelated illuminated sign |

If a label cannot be assigned confidently, follow the project's uncertainty procedure. Do not invent a category simply to avoid leaving a field unresolved.

### 6.2 Annotation policy

The project guidelines should specify:
- Which frames must be labelled.
- Whether all visible target objects or only selected objects are in scope.
- Bounding-box conventions.
- Visibility and occlusion attributes.
- Track start and end rules.
- How to handle temporary disappearance.
- When a new track ID is justified.
- Action and event boundary rules.
- Relationship direction and participant roles.
- Which frames require masks.
- Motion and trajectory representation.
- Unknown, ambiguous and not-applicable values.
- Required reviewer evidence.

### 6.3 Calibration

Before full production:
1. Select a representative pilot clip.
2. Have multiple annotators label it independently.
3. Compare class decisions, boxes, track identities and temporal boundaries.
4. Record disagreements.
5. Resolve unclear guideline language.
6. Update the guideline version.
7. Re-annotate the pilot under the agreed rules.
8. Confirm that annotators can apply the revised policy consistently.

Calibration is a learning and consistency activity, not an opportunity to pressure annotators into unsupported certainty.

## 7. Stage 3 — Frame selection and object detection

### 7.1 Select frames

The project defines a frame-selection policy before annotation. For this synthetic capstone, use the designated sample frames supplied by the exercise or select frames at a documented interval.

Record:
- Source video ID.
- Original decoded frame index.
- Presentation timestamp.
- Extracted frame ID.
- Extraction method and version.
- Image dimensions.

If a task requires dense tracking or masks, sparse frame sampling may be insufficient. The sampling policy must match the task.

### 7.2 Annotate bounding boxes

For each visible target object on required frames:
1. Confirm the object belongs to the approved taxonomy.
2. Draw a tight box around the visible extent according to the guideline.
3. Assign the correct category.
4. Record the track ID if the object is part of a continuing track.
5. Record visibility, occlusion or truncation as required.
6. Flag uncertainty rather than guessing.

The project uses normalized xyxy coordinates:

\[
x_{min}, y_{min}, x_{max}, y_{max} \in [0,1]
\]

where x coordinates are normalized by frame width and y coordinates by frame height.

The schema must state whether coordinates describe pixel edges or centres. The same convention must be used throughout the dataset.

### 7.3 Object-level validation

For each box:
- \(x_{min} < x_{max}\)
- \(y_{min} < y_{max}\)
- All coordinates are within the permitted range.
- The box belongs to the correct frame.
- The category is in the approved taxonomy.
- The box represents one object instance.
- The track reference exists when required.

A box that is structurally valid may still be visually inaccurate. Review geometry against the source frame.

## 8. Stage 4 — Tracking and identity management

### 8.1 Track identity rules

A track represents one object instance over time within a video.

For each target object:
- Assign a new track ID when it first appears.
- Preserve that ID while the same object remains visually traceable.
- Record observations on the frames required by the sampling policy.
- Document temporary occlusion or out-of-view status according to the schema.
- Do not reuse an ID for a different object.
- Do not merge two tracks solely because their objects look similar.

### 8.2 Occlusion and reappearance

When an object becomes partly or fully hidden:
- Annotate only what is visible if the task requires visible boxes.
- Use the appropriate occlusion or visibility state.
- Preserve identity when continuity is sufficiently supported.
- If identity cannot be established after disappearance, use the uncertainty or new-track rule.
- Record a reviewer issue when the decision is consequential or ambiguous.

Re-identification is an evidence-based decision. Similar colour or object type alone may not be sufficient.

### 8.3 Track review

Review each track as a temporal sequence:
- Does it begin at the correct observation?
- Does it follow one object?
- Are there accidental ID switches?
- Are there duplicate tracks for one object?
- Are missing observations handled consistently?
- Does the track end according to the project policy?
- Are frame and timestamp references ordered correctly?

A track should not jump between objects because their positions become close or their appearance is similar.

## 9. Stage 5 — Temporal actions and events

### 9.1 Action taxonomy

The capstone uses a small set of observable actions:
- walking
- standing
- moving
- stopping
- turning
- crossing

These labels need operational definitions. For example, “crossing” should specify the visible spatial evidence required, such as movement through a defined crossing region. It should not be assigned based on a presumed destination or intention.

### 9.2 Segment boundaries

For each action or event:
- Record the start and end time.
- Record start and end frame references where required.
- Identify participating track IDs.
- Use the project’s inclusive or exclusive endpoint convention.
- Avoid adding unsupported time before the action becomes observable.
- Avoid truncating the interval while the action remains observable.

If an action pauses and resumes, determine whether the guideline requires one interval or separate intervals. Apply the same policy consistently.

### 9.3 Example segment

~~~json
{
  "segment_id": "GH-VIDEO-01-VID-0001-SEG-0002",
  "video_id": "GH-VIDEO-01-VID-0001",
  "label": "crossing",
  "start_time_seconds": 4.2,
  "end_time_seconds": 6.8,
  "start_frame": 126,
  "end_frame": 203,
  "end_frame_inclusive": true,
  "participant_track_ids": ["GH-VIDEO-01-VID-0001-TRK-0003"]
}
~~~

The values are synthetic. The frame and timestamp relationship must be checked against the actual source media and its time base.

## 10. Stage 6 — Relationships and interaction events

Relationships describe how entities relate to one another. Events describe meaningful occurrences over time.

### 10.1 Relationship examples

The project may use:
- pedestrian near vehicle
- vehicle behind vehicle
- object inside crossing zone
- pedestrian crossing in front of vehicle

Each relation needs a direction policy. For example, “A is behind B” is not the same as “B is behind A”.

### 10.2 Interaction event record

A synthetic event record:

~~~json
{
  "event_id": "GH-VIDEO-01-VID-0001-EVT-0001",
  "video_id": "GH-VIDEO-01-VID-0001",
  "event_type": "shared_crossing_area",
  "start_time_seconds": 4.2,
  "end_time_seconds": 6.8,
  "participant_track_ids": [
    "GH-VIDEO-01-VID-0001-TRK-0003",
    "GH-VIDEO-01-VID-0001-TRK-0004"
  ],
  "evidence_note": "Both tracked objects are visibly within the marked crossing area during the interval."
}
~~~

The event name is project-specific. It describes an observable scene condition and does not imply fault, intent or legal responsibility.

### 10.3 Relationship and event validation

Check:
- Every referenced track exists.
- Participants belong to the same video unless cross-video relations are explicitly supported.
- Direction is consistent with the relation definition.
- Event boundaries are valid.
- The evidence supports the assigned label.
- Overlapping events are represented according to policy.
- No unsupported causal or intentional claim has been added.

## 11. Stage 7 — Segmentation masks

The capstone requires instance masks on selected frames, not necessarily every frame.

### 11.1 Mask requirements

For each designated object:
- The mask corresponds to the correct frame.
- The mask represents the required visible region.
- The mask has the correct dimensions or documented encoding.
- The category and track ID match the corresponding object.
- Occlusion is handled according to the visible-mask policy.
- Empty, missing or invalid masks are explicitly represented.

### 11.2 Mask and box consistency

A bounding box can be derived from a mask's visible extent, depending on the project convention. If both are stored independently, validate that they are compatible.

Do not assume that a box and mask must have identical boundaries: a box is rectangular, while a mask follows the object region. But the box should generally enclose the mask under a visible-instance convention.

### 11.3 Temporal consistency

When masks are provided on multiple frames:
- Confirm that the same track identity is preserved.
- Inspect boundaries during movement and deformation.
- Check occlusion and reappearance.
- Review propagated masks rather than trusting automatic interpolation blindly.
- Record frames where mask quality is uncertain.

## 12. Stage 8 — Motion and trajectory records

A trajectory is an ordered set of observations associated with a tracked object.

### 12.1 Required motion information

Depending on project scope, record:
- Track ID.
- Frame index and timestamp.
- Object centre or reference point.
- Coordinate system and units.
- Displacement between observations.
- Speed or velocity only when the required scale and timing are known.
- Missing observations and confidence or uncertainty.

Pixel movement is not automatically real-world distance. To report metres per second, the project needs an appropriate calibration or known spatial mapping.

### 12.2 Example trajectory

~~~json
{
  "track_id": "GH-VIDEO-01-VID-0001-TRK-0003",
  "coordinate_system": "normalized_frame_xy",
  "observations": [
    {"frame_index": 126, "timestamp_seconds": 4.2, "center": [0.42, 0.61]},
    {"frame_index": 156, "timestamp_seconds": 5.2, "center": [0.47, 0.60]},
    {"frame_index": 186, "timestamp_seconds": 6.2, "center": [0.52, 0.59]}
  ]
}
~~~

These points are illustrative. They show image-plane positions, not calibrated world coordinates.

### 12.3 Behaviour evidence

If the project labels a behaviour such as stopping or turning, the label must be supported by the observed sequence and operational definition. Do not infer motivation, awareness, emotion or intention from a trajectory.

## 13. Unified annotation package

The project retains a rich source representation and produces task-specific exports as needed.

A recommended structure:

~~~text
GH-VIDEO-01/
├── README.md
├── dataset-card.md
├── manifest/
│   ├── videos.csv
│   ├── frames.csv
│   └── splits.csv
├── media/
│   └── controlled-storage-references.md
├── annotations/
│   ├── source/
│   ├── normalized/
│   │   ├── videos.json
│   │   ├── tracks.json
│   │   ├── segments.json
│   │   ├── relations.json
│   │   ├── masks.json
│   │   └── trajectories.json
│   └── exports/
├── schemas/
│   ├── annotation-schema.json
│   └── taxonomy.json
├── qa/
│   ├── validation-report.json
│   ├── review-findings.jsonl
│   └── adjudication-log.jsonl
└── docs/
    ├── annotation-guidelines.md
    ├── preprocessing.md
    └── changelog.md
~~~

Large or restricted source videos should remain in approved storage. The package may contain controlled references rather than copies of the media.

### 13.1 Example unified object observation

~~~json
{
  "video_id": "GH-VIDEO-01-VID-0001",
  "frame_index": 126,
  "timestamp_seconds": 4.2,
  "objects": [
    {
      "track_id": "GH-VIDEO-01-VID-0001-TRK-0003",
      "category": "pedestrian",
      "bbox_xyxy_normalized": [0.36, 0.31, 0.48, 0.82],
      "visibility": "visible",
      "occluded": false,
      "attributes": {
        "truncated": false
      }
    }
  ]
}
~~~

A production schema should define required fields, allowed values, null handling and validation rules. This example is a teaching representation rather than a universal standard.

## 14. Stage 9 — Quality assurance and adjudication

### 14.1 Automated checks

Run automated validation for:
- Required fields and types.
- Valid taxonomy IDs.
- Unique IDs within their defined scope.
- Existing video, frame and track references.
- Valid timestamps and frame indices.
- Positive and in-range bounding boxes.
- Mask dimensions and encoding.
- Ordered track observations.
- Valid segment boundaries.
- Valid relation participants.
- Consistency between source manifest and annotations.

Automated checks detect structural and rule-based errors. They cannot reliably decide every visual ambiguity.

### 14.2 Human review

Use risk-based sampling. Prioritise:
- Rare categories.
- Long or fragmented tracks.
- Occlusion and re-identification.
- Crowded scenes.
- Overlapping actions and events.
- Low-quality or ambiguous frames.
- Converted exports.
- Annotations changed after guideline updates.

Review both individual labels and complete temporal sequences. A frame can look correct in isolation while its track identity is wrong across the clip.

### 14.3 Error severity

| Severity | Example | Typical response |
|---|---|---|
| Critical | Wrong source/video association, widespread ID corruption, unauthorised media | Quarantine affected data and escalate |
| Major | Incorrect class, ID switch, invalid event interval, materially wrong mask | Correct and review related annotations |
| Minor | Small boundary deviation within project tolerance | Correct or record according to policy |
| Advisory | Optional note or non-blocking metadata improvement | Record for future refinement |

Acceptance thresholds must be defined by the project. Do not invent a universal percentage that guarantees quality.

### 14.4 Adjudication record

~~~json
{
  "issue_id": "GH-VIDEO-01-QA-0007",
  "video_id": "GH-VIDEO-01-VID-0001",
  "annotation_unit": "track",
  "affected_track_ids": [
    "GH-VIDEO-01-VID-0001-TRK-0003"
  ],
  "issue_type": "identity_continuity",
  "severity": "major",
  "description": "Two annotators disagreed about whether the reappearing object was the same instance.",
  "evidence": "The object is fully occluded for several sampled frames and its reappearance does not provide enough distinctive visual evidence under the current guideline.",
  "decision": "Apply the project unknown-identity policy and create a new track where continuity cannot be supported.",
  "guideline_version": "1.0",
  "status": "resolved"
}
~~~

An adjudication record should preserve the disagreement, evidence, decision and applicable guideline version. It should not simply overwrite one annotator's work without trace.

## 15. Stage 10 — Dataset release and handoff

### 15.1 Release gates

A release candidate should satisfy all required gates:

**Media gate**
- Source authorisation confirmed.
- Manifest complete.
- Media readable and correctly referenced.
- Checksums and derivatives documented.

**Annotation gate**
- Required annotation tasks completed.
- Taxonomy and schema applied consistently.
- Track identities and temporal intervals reviewed.
- Required masks, relationships and trajectories present.

**Quality gate**
- Automated validation passed or exceptions documented.
- Human review completed.
- Major and critical issues resolved or release-blocked.
- Adjudication records retained.
- Acceptance criteria met.

**Packaging gate**
- Dataset card and README complete.
- Schema and taxonomy included.
- Split definitions documented.
- Version and changelog assigned.
- Known limitations stated.
- Access and storage permissions checked.

### 15.2 Release decision

A release decision should be one of:
- **Accepted:** all required gates pass.
- **Accepted with documented limitations:** only explicitly permitted exceptions remain.
- **Rejected / return for correction:** required gates fail.
- **Quarantined:** a critical issue or rights/security concern prevents use.

The person approving release should have the authority and evidence needed to make that decision.

### 15.3 Handoff summary

A professional handoff should answer:
- What is this dataset?
- What tasks does it support?
- What source material was used?
- What labels and annotation units are included?
- Which schema and taxonomy versions apply?
- How are frames, timestamps and coordinates represented?
- How were train, validation and test splits assigned?
- What QA was performed?
- What issues or limitations remain?
- Where are the approved files stored?
- Who owns the dataset and its future updates?

## 16. Capstone deliverables

The completed project package should contain the following evidence:

| Deliverable | Minimum expected content |
|---|---|
| Project brief | Scope, purpose, constraints and acceptance criteria |
| Media inventory | Stable IDs, metadata, provenance and checksums |
| Taxonomy | Class IDs, definitions and decision rules |
| Annotation guidelines | Spatial, temporal, identity and uncertainty policies |
| Frame annotations | Required object boxes and attributes |
| Track annotations | Stable identities and ordered observations |
| Temporal annotations | Action and event segments with boundaries |
| Relationship annotations | Entities, directed relations and evidence |
| Segmentation annotations | Required masks and identity links |
| Motion annotations | Trajectory observations and coordinate system |
| QA report | Automated checks, human review and error summary |
| Adjudication log | Disagreements, evidence and decisions |
| Dataset package | Manifest, schema, taxonomy, exports and dataset card |
| Release note | Version, acceptance decision and known limitations |

A project is not complete merely because every deliverable has a filename. Each item must contain meaningful, internally consistent evidence.

## 17. Practical capstone labs

These labs are intended for later practice in GeekHub Skills Lab. You can read through the project first and return to the exercises when the platform and practice materials are ready.

### Lab 1 — Project intake and annotation plan

Using a small synthetic video collection:
1. Create stable video IDs.
2. Inspect and record media metadata.
3. Record source group and authorisation status.
4. Define the task scope and exclusions.
5. Write measurable acceptance criteria.

**Deliverable:** Project brief, media manifest and intake checklist.

### Lab 2 — Detection and track identity

Select a short clip:
1. Annotate the target objects on the required frames.
2. Assign track IDs.
3. Review identity continuity.
4. Record occlusion and missing observations.
5. Flag uncertain re-identification decisions.

**Deliverable:** Frame annotations, track records and a short identity-review note.

### Lab 3 — Temporal actions and interactions

Using the same clip:
1. Annotate selected actions.
2. Set start and end boundaries.
3. Link action segments to track IDs.
4. Add one observable relationship or event.
5. Provide evidence notes for ambiguous decisions.

**Deliverable:** Segment and relation records with boundary validation.

### Lab 4 — Masks and motion

On designated frames:
1. Create instance masks for selected objects.
2. Confirm mask-to-track identity.
3. Record object centre positions over time.
4. State the coordinate system and units.
5. Identify where real-world speed cannot be calculated.

**Deliverable:** Mask records and a trajectory file with documented limitations.

### Lab 5 — QA, disagreement and adjudication

Review a sample of annotations containing seeded synthetic errors:
1. Identify invalid boxes and timestamps.
2. Detect a track ID switch or duplicate track.
3. Check segment and relation references.
4. Classify issues by severity.
5. Write an evidence-based adjudication decision.

**Deliverable:** Validation report, review findings and adjudication log.

### Lab 6 — Dataset packaging and release

Prepare the final package:
1. Organise manifests, schemas and annotations.
2. Validate cross-file references.
3. Confirm group-aware splits.
4. Write a dataset card and changelog.
5. Summarise QA results and limitations.
6. Make a release recommendation.

**Deliverable:** Versioned dataset handoff package and release note.

## 18. Knowledge check

1. Why does the capstone begin with source authorisation and media inventory?
2. What is the difference between a video-level record, a track and a temporal segment?
3. Why must a taxonomy include operational definitions and exclusion rules?
4. When should an annotator preserve a track ID through occlusion, and when should uncertainty be recorded?
5. Why are frame-level correctness and track-level correctness different?
6. What makes a temporal action boundary defensible?
7. Why must relationship direction and participant references be validated?
8. What is the difference between a bounding box and an instance mask?
9. Why can pixel displacement not automatically be reported as metres per second?
10. What can automated validation detect, and what still requires human review?
11. What information should an adjudication record preserve?
12. Why should dataset splits be grouped by recording session or source where appropriate?
13. What are the release gates for a dataset handoff?
14. Why should limitations and uncertainty remain visible in the released package?

### Answer key

1. Authorisation establishes whether the data may be used, while inventory establishes what the project actually received and creates traceable source records.
2. A video-level record describes the clip; a track links observations of one object instance across time; a temporal segment describes an action or event over an interval.
3. Operational definitions reduce inconsistent interpretation. Exclusion rules help annotators distinguish target labels from similar but out-of-scope content.
4. Preserve identity when visual continuity and project rules support it. Record uncertainty or use the defined new/unknown identity policy when evidence is insufficient.
5. A frame can have an accurate box while the same track ID is incorrectly assigned across frames. Tracking requires temporal identity consistency.
6. It is based on observable evidence, uses the project's boundary convention and is applied consistently.
7. Incorrect direction or invalid participant references can change the meaning of the scene graph or create impossible events.
8. A box is a rectangular spatial enclosure; a mask labels the object region at pixel level.
9. Pixel movement is image-plane displacement. Real-world distance requires calibration or a known spatial mapping and reliable timing.
10. Automated checks can validate structure, ranges, references and schema rules. Human reviewers must assess visual correctness, ambiguous identity and contextual evidence.
11. The issue, affected records, disagreement, evidence, decision, guideline version and resolution status.
12. Related frames and clips are highly correlated. Grouping related sources prevents temporal or source leakage into evaluation splits.
13. Media, annotation, quality and packaging gates must pass or have explicitly permitted limitations documented.
14. Users need to understand where labels are uncertain, what the data does not represent and what conclusions should not be drawn.

## 19. Final project quality checklist

### Scope and governance
- [ ] Source media is authorised for the intended use.
- [ ] Access and retention controls are documented.
- [ ] Project scope and exclusions are clear.
- [ ] No real-world identity or unsupported sensitive inference is included.

### Media and preparation
- [ ] Every clip has a stable video ID.
- [ ] Media metadata and provenance are recorded.
- [ ] Original media and derivatives are traceable.
- [ ] Frame and timestamp conventions are explicit.
- [ ] Sampling policy matches the task.

### Annotation
- [ ] Taxonomy and guidelines are versioned.
- [ ] Required boxes and object attributes are present.
- [ ] Track identities are consistent.
- [ ] Occlusion and uncertainty are handled according to policy.
- [ ] Action and event boundaries are valid.
- [ ] Relationships point to valid participants.
- [ ] Required masks are correctly linked.
- [ ] Trajectories have documented coordinate systems and units.

### Quality and release
- [ ] Automated validation has been run.
- [ ] Human review covers high-risk examples.
- [ ] Critical and major issues are resolved or block release.
- [ ] Adjudication decisions are traceable.
- [ ] Dataset splits avoid source leakage.
- [ ] Exports have been visually and structurally checked.
- [ ] Dataset card, manifest, schema and taxonomy are included.
- [ ] Version, changelog and limitations are documented.
- [ ] Release decision is recorded by an authorised reviewer.

## 20. Completion criteria

The capstone is complete when a learner can take an authorised video collection from intake through annotation, QA and documented release.

The learner should demonstrate:
- Correct application of the taxonomy.
- Spatially valid object annotations.
- Consistent track identity over time.
- Defensible action and event intervals.
- Valid relationships and participant references.
- Correctly linked masks and motion observations.
- Evidence-based QA and adjudication.
- A reproducible, leakage-aware dataset package.
- Clear communication of limitations and release status.

The standard is not perfection or the absence of uncertainty. The standard is disciplined, evidence-based annotation with transparent decisions, measurable quality controls and a dataset that another team can interpret.

## 21. Module 06 review — What you can now do

You have completed the ten lessons in Video Annotation and Object Tracking:

1. **Video Data and Visual Annotation Fundamentals** — understand frames, timelines, media properties and video annotation tasks.
2. **Video Frame Annotation and Object Detection** — classify frames and locate objects using bounding boxes.
3. **Video Object Tracking and Track Identity Management** — maintain object identities across frames.
4. **Temporal Segmentation and Action Annotation** — define action and event intervals.
5. **Object Interactions, Events and Scene Relationships** — represent how entities relate and interact.
6. **Video Segmentation and Spatiotemporal Annotation** — annotate pixel-level regions over time.
7. **Motion, Trajectories and Behaviour Annotation** — describe observable movement and trajectory evidence.
8. **Video Annotation Quality Assurance and Adjudication** — inspect, measure, resolve and document quality issues.
9. **Video Annotation Tools, Formats and Dataset Preparation** — select tools, preserve formats and prepare reproducible datasets.
10. **Integrated Video Annotation and Object Tracking Project** — combine the complete workflow into a professional dataset handoff.

The central lesson of this module is that video annotation is not a collection of isolated labels. It is a structured representation of entities, space, time, identity, motion and events. Every decision must remain traceable to visual evidence and consistent with the project specification.

## 22. Further reading and reference topics

For deeper study, consult current official documentation and specifications for:
- Video annotation and tracking platforms such as CVAT and Label Studio.
- Media inspection and processing with FFmpeg.
- COCO-style object detection and segmentation data.
- MOTChallenge tracking formats and evaluation.
- JSON Schema for structured annotation validation.
- Object tracking metrics such as IDF1 and HOTA.
- Temporal localization and segment-overlap evaluation.
- Dataset cards, data provenance and reproducible dataset versioning.
- Data protection, licensing and secure media-handling requirements.

Always use the exact format and metric definitions required by the project or benchmark. Similar names do not guarantee identical evaluation protocols.

---

**End of Module 06 — Video Annotation and Object Tracking.**

**Module status:** 10 of 10 lessons complete.

**Next module:** Module 07 — AI and LLM Data Annotation.
