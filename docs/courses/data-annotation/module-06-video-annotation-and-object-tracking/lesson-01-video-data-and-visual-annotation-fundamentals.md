# Module 06 · Lesson 01: Video Data and Visual Annotation Fundamentals

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 06 — Video Annotation and Object Tracking  
**Lesson:** 01  
**Estimated study time:** 120–180 minutes  
**Prerequisites:** Module 02 data fundamentals; Module 04 image annotation is strongly recommended  
**Practice data:** Synthetic examples and properly licensed video only

## 1. Purpose

A still image captures a visual scene at one moment. A video captures a sequence of moments, often with objects, people, cameras and environments changing over time.

That difference changes the work of an annotator.

In image annotation, a person may draw a bounding box around a car in one image. In video annotation, the annotator may need to locate that car across hundreds of frames, maintain a consistent identity, describe when it enters or leaves the scene, record occlusion, distinguish it from similar cars and preserve the timing of its movement.

**Video annotation** is the process of attaching structured labels, spatial information, temporal information and relationships to video data according to a defined task, schema and set of guidelines.

This lesson establishes the foundations: how video is represented, how frames relate to time, how motion and continuity affect annotation, how video tasks differ from image tasks, and how to prepare for reliable annotation.

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Explain how digital video is represented as a time-ordered sequence of frames.
2. Distinguish frame rate, frame interval, resolution, aspect ratio, duration and timecode.
3. Explain the difference between a frame, a clip, a shot, a scene, an event and a track.
4. Identify common video annotation task types and their outputs.
5. Explain spatial annotation and temporal annotation and why both may be required.
6. Describe object identity, track continuity, occlusion, reappearance and object entry or exit.
7. Distinguish observed evidence from assumptions about motion, identity or intent.
8. Recognise common video quality and annotation challenges.
9. Describe a basic video annotation workflow and quality checks.
10. Prepare a video dataset responsibly for annotation and downstream use.

## 3. What makes video different from an image?

An image is a two-dimensional visual record. A video is a sequence of visual frames displayed over time. Many videos also contain audio, metadata, subtitles or other timed streams.

A video annotation task may ask:

- What objects appear?
- Where are they in each relevant frame?
- Which detections belong to the same object over time?
- When does an action begin and end?
- When does an object enter, leave or become occluded?
- What changes between frames?
- Which events occur at the same time?
- How does a scene or camera viewpoint change?

The annotator must consider not only what is visible, but also **when** it is visible and how evidence changes over the clip.

### 3.1 Spatial and temporal dimensions

Video annotation commonly combines two dimensions:

- **Spatial:** where something is located in a frame.
- **Temporal:** when something occurs and how it changes across time.

A bounding box is spatial. A start and end time is temporal. A track ID links spatial observations across multiple timestamps.

### 3.2 Why one-frame accuracy is not enough

Imagine a pedestrian crossing a road. A bounding box may be accurate in one frame but drift away from the pedestrian in later frames. Alternatively, an annotator may accidentally assign a new ID to the same pedestrian after a brief obstruction.

The result may contain individually plausible boxes but a broken track.

Video annotation therefore requires both local accuracy and temporal consistency.

## 4. How digital video is represented

### 4.1 Frames

A **frame** is one still image in a video sequence. Frames are displayed in an ordered sequence to create the appearance of movement.

A video file may contain thousands or millions of frames. Annotators do not always label every frame. The task specification may require dense frame-by-frame labels, selected keyframes, regular sampling or event-based segments.

### 4.2 Frame rate

Frame rate is the number of frames displayed or represented per second, commonly expressed as frames per second (fps).

Examples:

| Frame rate | Meaning |
|---:|---|
| 24 fps | 24 frames for each second of video |
| 25 fps | 25 frames for each second |
| 30 fps | 30 frames for each second |
| 60 fps | 60 frames for each second |

A higher frame rate can provide more temporal detail, but it does not automatically mean that the footage is sharper or easier to annotate.

### 4.3 Frame interval

For a constant frame rate, the nominal interval between adjacent frames is:

\[
\Delta t = \frac{1}{f}
\]

where \(f\) is the frame rate in frames per second.

At 25 fps:

\[
\Delta t = \frac{1}{25} = 0.04 \text{ seconds}
\]

At 30 fps:

\[
\Delta t \approx 0.0333 \text{ seconds}
\]

This interval is useful for understanding temporal resolution. It does not remove the need to follow the source file's actual timestamps, particularly when dealing with variable-frame-rate footage.

### 4.4 Frame index and time

For a constant-frame-rate sequence with a known zero-based frame index:

\[
t \approx \frac{i}{f}
\]

where:
- \(t\) is time in seconds from the chosen origin.
- \(i\) is the zero-based frame index.
- \(f\) is the frame rate.

For example, frame index 150 at 30 fps corresponds nominally to:

\[
t = \frac{150}{30} = 5 \text{ seconds}
\]

Be careful: some tools display frames using one-based numbering, while programming libraries often use zero-based indices. Always confirm the convention.

For variable-frame-rate media, do not assume that frame index divided by a single nominal frame rate gives the exact presentation time. Use the decoded frame timestamps or the platform's defined timebase.

### 4.5 Resolution and aspect ratio

Resolution describes the pixel dimensions of a frame, such as 1920 × 1080.

Aspect ratio describes the relationship between width and height:

\[
\text{Aspect ratio} = \frac{\text{width}}{\text{height}}
\]

A 1920 × 1080 frame has a 16:9 aspect ratio.

Resolution affects the visible detail available for annotation. A small or distant object may be difficult to label reliably even if the video has a high frame rate.

### 4.6 Duration and timebase

Video duration is the elapsed presentation time of the clip. A timebase describes the units used to represent timestamps in a media stream or tool.

Do not confuse:
- Frame index.
- Presentation timestamp.
- Wall-clock recording time.
- Clip-relative time.
- Timecode display.

A project must define which time reference is authoritative.

## 5. Video containers, codecs and metadata

### 5.1 Container versus codec

A **container** packages media streams and metadata. A **codec** encodes or decodes the media content.

Common containers include MP4, MOV, MKV and WebM. Common video codecs include H.264/AVC, H.265/HEVC, VP9 and AV1.

The file extension alone does not guarantee that a file uses a particular codec or is compatible with an annotation platform.

### 5.2 Metadata to inspect

For each video, record relevant fields such as:

- Stable video ID.
- Original filename in an appropriately restricted record.
- Container and codec.
- Duration.
- Frame dimensions.
- Frame rate or frame-rate characteristics.
- Audio stream presence.
- Stream timestamps or timebase where relevant.
- File size.
- Checksum.
- Rotation or orientation metadata.
- Known corruption, missing sections or other limitations.

### 5.3 Preserve source media

Do not overwrite the original video when transcoding, resizing, cropping or extracting frames.

If a derivative is needed, record:
- Source video ID and checksum.
- Derivative ID and checksum.
- Transformation performed.
- Software and version.
- Relevant settings.
- Reason for transformation.
- Operator or pipeline reference.
- Date of processing.

Cropping, resizing, frame-rate conversion and stabilisation can change what is visible or how time is represented. They must be documented and approved for the task.

## 6. Video structure: frames, clips, shots, scenes and events

These terms describe different levels of visual organisation.

### 6.1 Frame

A single still image from a video stream.

### 6.2 Clip

A continuous or selected portion of a video, normally defined by a start and end time.

### 6.3 Shot

A continuous camera recording between edits or cuts. A shot may contain camera movement, object movement or both.

### 6.4 Scene

A larger narrative or contextual unit. A scene may contain multiple shots and is not always defined by a simple visual cut.

### 6.5 Event or action

An observable occurrence over time, such as a person opening a door, a vehicle stopping or a ball being thrown.

### 6.6 Track

A sequence of object observations associated with one object identity across time. A track may contain boxes or masks at multiple frames, as well as periods of occlusion or missed visibility depending on the annotation policy.

### 6.7 Why these distinctions matter

A task asking for shot boundaries is not the same as a task asking for object tracks. A scene label may cover many shots. An action interval may begin in one shot and continue into another, or the task may define cuts as boundaries.

Annotators must follow the unit specified by the project rather than treating all video labels as interchangeable.

## 7. Major video annotation task types

### 7.1 Video-level classification

Assign one or more labels to an entire clip.

Example:
- clip_id: VID-0001
- labels: outdoor, road_traffic

Use when the task concerns the overall content of a clip rather than precise locations or event times.

### 7.2 Frame-level classification

Assign labels to individual frames or sampled frames.

Example:
- frame 0: vehicle_present
- frame 15: vehicle_present
- frame 30: no_vehicle_visible

The sampling policy must be clear. A frame-level label does not automatically describe the whole interval between sampled frames.

### 7.3 Object detection in video

Locate objects using spatial annotations such as bounding boxes or polygons on specified frames.

The same object may be annotated repeatedly as it moves.

### 7.4 Multi-object tracking

Associate detections across time so that each object retains a consistent track identity according to the project rules.

Example:
- TRACK_001: a red car observed across a sequence.
- TRACK_002: a pedestrian observed across the same sequence.

The IDs are annotation identifiers, not real-world identities.

### 7.5 Action and activity recognition

Label observable actions or activities over time.

Examples:
- person_walking
- vehicle_turning
- door_opening
- object_falling

Action boundaries must follow the task's definition. Some actions have clear start and end points; others are continuous or ambiguous.

### 7.6 Temporal event localization

Identify when an event occurs within a clip.

Example:
- event: vehicle_stops
- start: 4.2 seconds
- end: 5.7 seconds

This is different from simply saying that the clip contains a vehicle.

### 7.7 Video segmentation

Assign labels to spatial regions or objects across frames. This may involve semantic segmentation, instance segmentation or other mask-based annotation adapted to video.

### 7.8 Keypoint and pose tracking

Mark keypoints or landmarks on entities across time, such as body joints or articulated object points, where the task and privacy rules permit.

### 7.9 Shot boundary and scene transition detection

Mark cuts, fades or other transitions between shots or scenes. A camera cut is not necessarily an object event.

### 7.10 Audio-visual annotation

Some tasks combine video and audio. Examples include aligning visible speakers with speech, annotating an audible event and its visible source, or synchronising captions with video.

Use the relevant audio annotation principles from Module 05, while respecting the video task's timebase and evidence rules.

## 8. Spatial annotation in video

Video often reuses the spatial annotation methods introduced in Module 04.

### 8.1 Bounding boxes

A bounding box identifies an object's location in a frame, commonly using coordinates such as x, y, width and height or two corners.

The coordinate system must specify:
- Origin location.
- Pixel or normalised units.
- Whether coordinates refer to pixel edges or centres.
- Frame dimensions.
- Rounding and clipping rules.

### 8.2 Polygons and masks

Polygons or masks describe object boundaries more precisely than boxes. They may be needed for segmentation or shape-sensitive tasks.

A mask can change across frames as the object's visible shape changes.

### 8.3 Keypoints

Keypoints identify defined points on an object or person. The project must specify the keypoint schema, visibility states and rules for partially visible or occluded points.

### 8.4 Coordinate consistency

A box that is valid for one frame may be invalid for another if the video was resized, rotated or cropped between processing stages.

Store the frame dimensions and transformation history needed to interpret coordinates correctly.

## 9. Temporal annotation and object continuity

### 9.1 Start and end times

Temporal labels should use the time reference and boundary policy defined by the project.

A project must clarify:
- Whether intervals are closed or half-open.
- Whether timestamps refer to frame presentation time or another clock.
- Required decimal precision.
- Permitted boundary tolerance.
- How events spanning a cut are handled.
- How missing or duplicated frames are handled.

Do not invent precision that the source or annotation tool cannot support.

### 9.2 Object identity

A track ID links observations that the project considers to belong to the same object across time.

A track ID should not be changed merely because:
- The object moves to a new location.
- Its appearance changes with lighting.
- It is briefly partly hidden.
- The camera moves.

However, identity should not be maintained when the evidence and project policy indicate that a different object is present.

### 9.3 Occlusion

Occlusion occurs when an object is partly or fully blocked from view by another object or scene element.

Possible states include:
- Fully visible.
- Partially occluded.
- Fully occluded but track continuity is supported.
- Not visible and continuity is uncertain.
- Out of frame.
- Track terminated under the project policy.

A fully occluded object may have no visible box in a frame. Whether the track is maintained through that interval depends on the task definition and evidence.

### 9.4 Entry and exit

An object may enter or leave the camera's field of view. This is not necessarily the same as beginning or ending its real-world existence.

Record observable entry and exit events only when required. Do not infer where the object came from or where it went beyond the visible evidence.

### 9.5 Re-identification

Re-identification is the process of deciding whether an object observed again after a gap is the same object as an earlier observation.

Use visible evidence and project rules. Similar colour or shape alone may not be enough, especially in crowded scenes with similar objects.

### 9.6 Track fragmentation and identity switches

- **Track fragmentation:** one object's observations are split into multiple track IDs.
- **Identity switch:** a track ID is incorrectly transferred from one object to another.
- **False continuation:** an ID is maintained despite insufficient evidence that the object is the same.
- **Missed detection:** an object that should have been annotated is not represented at a required frame.

These errors can materially affect downstream tracking systems.

## 10. Keyframes, sampling and interpolation

### 10.1 Dense annotation

Dense annotation labels every frame or every frame required by the task. It can provide detailed temporal coverage but is resource-intensive.

### 10.2 Keyframe annotation

Annotators label selected frames, often where object appearance or position changes significantly. A tool may interpolate between keyframes.

Interpolation can save time, but it is not a substitute for review. Fast motion, occlusion, camera movement and object interactions can cause interpolated labels to drift.

### 10.3 Regular sampling

A task may require a frame every fixed interval, such as one frame per second. This is useful for some classification and review tasks but may miss short events between sampled frames.

### 10.4 Event-driven sampling

Frames are selected around meaningful events, such as an object entering the scene or an action beginning.

The selection rule should be explicit and reproducible.

### 10.5 Sampling policy must be documented

Record:
- Sampling method.
- Sampling interval or event criteria.
- Frame indexing convention.
- Time reference.
- Whether omitted frames are considered unlabelled or outside scope.
- How interpolated labels are reviewed.

## 11. Video annotation workflow

A reliable workflow separates intake, preparation, annotation, review and delivery.

### Step 1: Confirm task scope

Identify the annotation unit, target classes, spatial format, temporal rules, track policy, quality thresholds and output schema.

### Step 2: Register and inspect the media

Check file integrity, duration, resolution, frame rate, orientation, streams and known limitations.

### Step 3: Prepare the video

Create approved derivatives or frame extracts if needed. Preserve originals and record transformations.

### Step 4: Review the complete clip

Watch the clip before detailed annotation. Understand the broad scene, camera behaviour, object types and likely difficult intervals.

### Step 5: Identify relevant entities and events

Determine which visible objects or actions are within scope. Apply the taxonomy and avoid unsupported inferences.

### Step 6: Annotate frames and time intervals

Create boxes, polygons, masks, keypoints or event intervals as required.

### Step 7: Maintain tracks

Assign and preserve object IDs consistently. Review entry, exit, occlusion, reappearance and possible identity switches.

### Step 8: Review temporal continuity

Play the clip while inspecting the annotations. Look for drift, flicker, gaps, jumps and incorrect associations.

### Step 9: Validate and submit

Run structural checks and confirm that all references, timestamps, coordinates and labels meet the schema.

### Step 10: Review and adjudicate

A reviewer checks the source video, records disagreements and applies the approved decision process.

## 12. Worked example: tracking a moving object

### 12.1 Scenario

A synthetic 10-second clip shows a delivery van moving from left to right along a road. A tree briefly blocks part of the van. The van becomes fully visible again and later exits the frame.

The task requires a bounding box on selected frames and one stable track ID.

### 12.2 Example observations

| Time | Observation | Track decision |
|---:|---|---|
| 0.0 s | Van not visible | No track yet |
| 1.0 s | Van enters from left | Create TRACK_001 |
| 2.0 s | Van fully visible | Continue TRACK_001 |
| 3.0 s | Van partly behind tree | Continue if identity is supported; mark occlusion |
| 4.0 s | Van visible again | Continue TRACK_001 |
| 7.0 s | Van near right edge | Continue TRACK_001 |
| 8.0 s | Van exits frame | Mark exit/end according to policy |
| 9.0 s | Van not visible | No new track |

### 12.3 Illustrative annotation records

~~~json
{
  "video_id": "VID-SYN-0001",
  "frame_annotations": [
    {
      "frame_index": 30,
      "timestamp_seconds": 1.0,
      "objects": [
        {
          "track_id": "TRACK_001",
          "label": "delivery_van",
          "bbox": [120, 240, 360, 430],
          "visibility": "visible"
        }
      ]
    },
    {
      "frame_index": 90,
      "timestamp_seconds": 3.0,
      "objects": [
        {
          "track_id": "TRACK_001",
          "label": "delivery_van",
          "bbox": [250, 245, 420, 425],
          "visibility": "partially_occluded"
        }
      ]
    },
    {
      "frame_index": 120,
      "timestamp_seconds": 4.0,
      "objects": [
        {
          "track_id": "TRACK_001",
          "label": "delivery_van",
          "bbox": [300, 240, 520, 430],
          "visibility": "visible"
        }
      ]
    }
  ]
}
~~~

This example uses a fictional coordinate convention of [x_min, y_min, x_max, y_max] in pixels. The frame dimensions, origin and coordinate convention must be defined in a real schema.

The values are illustrative and are not measurements from an actual video.

### 12.4 What this example teaches

- The same object can move substantially while retaining its track ID.
- Partial occlusion does not automatically create a new object.
- A track should be supported by evidence, not merely by a desire to keep IDs continuous.
- The task's sampling and visibility rules determine which frames need records.
- A track ID is a dataset identifier, not a person's or object's real-world identity.

## 13. Common challenges in video annotation

### 13.1 Motion blur

Fast movement may make object boundaries unclear. Follow the project policy for approximate boxes, uncertain labels or skipped frames. Do not fabricate precision.

### 13.2 Low resolution

Small objects may be difficult to distinguish. Record uncertainty and follow minimum-size or ignore-region rules.

### 13.3 Occlusion

Objects may disappear behind other objects. Maintain identity only when supported by evidence and the tracking policy.

### 13.4 Camera movement

Panning, tilting, zooming or camera shake can make stationary objects appear to move. Distinguish camera motion from object motion where the task requires it.

### 13.5 Similar-looking objects

Multiple vehicles, people or products may look alike. Use temporal context and permitted visual cues; do not merge identities based only on category similarity.

### 13.6 Scene cuts

A cut changes the shot and may change camera viewpoint. It does not automatically mean every object has a new identity. Apply the project's cross-shot tracking rule.

### 13.7 Variable frame rate

Some media has non-uniform timing between frames. Use actual timestamps or the platform's defined time reference rather than assuming a constant interval.

### 13.8 Compression artefacts

Compression may blur edges, create block patterns or distort small details. Annotate what the source supports and record relevant quality limitations.

### 13.9 Crowded scenes

Overlapping entities and frequent occlusion make identity continuity difficult. Use a consistent uncertainty and review process.

### 13.10 Annotation fatigue

Long videos require sustained attention. Use manageable work units, breaks, calibration and review sampling to reduce omissions and inconsistency.

## 14. Ethics, privacy and responsible video handling

Video may reveal more than the visible task requires. It can contain faces, licence plates, home interiors, screens, location clues, bystanders and other personal information.

Professional practice includes:

- Confirming rights, consent and intended use before annotation.
- Using approved storage and access controls.
- Avoiding unnecessary copying or public sharing.
- Using neutral stable IDs rather than names or personal identifiers.
- Following approved redaction or blurring policies.
- Avoiding identity recognition unless explicitly authorised and lawful within the task.
- Not inferring sensitive traits or personal characteristics from appearance.
- Not describing a person's intent, character or identity without evidence and task authority.
- Retaining data only for the approved period.
- Escalating accidental exposure or unauthorised access.

When annotating people, describe only the task-relevant visible evidence. A dataset label should not turn an uncertain visual impression into a claim about a real person.

## 15. Quality assurance foundations

Video quality assurance must consider individual annotations and their continuity over time.

### 15.1 Spatial checks

- Boxes or polygons lie within the correct frame dimensions unless the schema explicitly allows clipping.
- Coordinates use the defined origin and units.
- Labels match the visible object.
- Boundaries are sufficiently tight and consistent with the guideline.
- Keypoints follow the approved schema.

### 15.2 Temporal checks

- Timestamps are valid and within clip duration.
- Frame indices match the specified indexing convention.
- Event intervals follow boundary rules.
- Track IDs remain consistent.
- Entry, exit and occlusion states are used correctly.
- Interpolated annotations are reviewed.

### 15.3 Continuity checks

Review for:
- Track fragmentation.
- Identity switches.
- Sudden unexplained box jumps.
- Box drift.
- Missing required frames.
- Incorrect object re-identification.
- Inconsistent labels across a track.

### 15.4 Useful measures

Depending on the task, quality evaluation may include:
- Intersection over Union (IoU) for spatial overlap.
- Average Precision (AP) for detection tasks.
- Multiple Object Tracking Accuracy (MOTA).
- IDF1 for identity consistency.
- Higher Order Tracking Accuracy (HOTA).
- Track fragmentation and identity-switch counts.
- Temporal boundary deviation for event intervals.
- Inter-annotator agreement.

Metrics must be interpreted according to the evaluation protocol. No single score captures every aspect of video annotation quality.

## 16. Basic annotation schema concepts

A video dataset commonly separates video-level metadata, frame-level observations, tracks and temporal events.

### 16.1 Video record

~~~json
{
  "video_id": "VID-0001",
  "file": "videos/VID-0001.mp4",
  "duration_seconds": 12.5,
  "width": 1920,
  "height": 1080,
  "nominal_fps": 30,
  "time_reference": "presentation_timestamp_seconds"
}
~~~

### 16.2 Track record

~~~json
{
  "track_id": "TRACK_001",
  "video_id": "VID-0001",
  "category": "vehicle",
  "class_label": "car",
  "observations": [
    {
      "frame_index": 15,
      "timestamp_seconds": 0.5,
      "bbox_xyxy": [100, 200, 280, 340],
      "visibility": "visible"
    },
    {
      "frame_index": 30,
      "timestamp_seconds": 1.0,
      "bbox_xyxy": [125, 202, 305, 342],
      "visibility": "visible"
    }
  ]
}
~~~

### 16.3 Event record

~~~json
{
  "event_id": "EVENT_001",
  "video_id": "VID-0001",
  "label": "vehicle_enters_frame",
  "start_seconds": 0.4,
  "end_seconds": 0.8,
  "track_id": "TRACK_001"
}
~~~

These are conceptual examples, not a universal standard. A production schema must define required fields, allowed labels, null handling, coordinate conventions, time references, track scope and validation rules.

## 17. Practical labs

These introductory labs are designed for future use in GeekHub Skills Lab. They can be completed with synthetic frame sequences, properly licensed clips or purpose-created training footage.

### Lab 1 — Understand a video file

Choose an approved short video or a synthetic media record. Record:
- Video ID.
- Duration.
- Resolution.
- Aspect ratio.
- Frame rate characteristics.
- Container and codec if available.
- Audio stream presence.
- Any visible quality limitations.

**Deliverable:** A video inventory record and a short media inspection note.

### Lab 2 — Build a frame timeline

For a constant-frame-rate example at 25 fps, calculate the nominal times for frame indices 0, 25, 50, 100 and 250.

Explain the difference between a zero-based frame index and a one-based frame number. State why actual timestamps are needed for variable-frame-rate footage.

**Deliverable:** A frame-to-time table and a short explanation.

### Lab 3 — Distinguish annotation units

Given a fictional clip showing a person entering a room, sitting down and opening a laptop, identify:
- One clip-level label.
- Two possible event intervals.
- One shot boundary if the camera cuts.
- One object track.
- The relevant frame-level spatial annotation.

Explain why these are different annotation units.

**Deliverable:** A task decomposition table.

### Lab 4 — Follow an object across frames

Create a synthetic sequence of at least six frames showing one object moving. Assign a stable track ID and record its bounding box in each required frame.

Include one frame where the object is partially occluded.

**Deliverable:** A frame annotation table and a short note explaining the continuity decision.

### Lab 5 — Identify temporal and spatial errors

Review a fictional annotation sequence containing:
- A bounding box outside frame dimensions.
- A timestamp beyond video duration.
- A track ID that changes without evidence.
- A missed object in a required frame.
- An incorrectly maintained identity after an ambiguous gap.

Identify each issue and propose a correction or escalation.

**Deliverable:** An error log with severity and recommended action.

### Lab 6 — Write a mini annotation guideline

Write a short guideline for a simple video task, such as tracking vehicles in a fixed-camera road clip.

Define:
- Target classes.
- Coordinate format.
- Frame sampling policy.
- Track ID assignment.
- Occlusion handling.
- Entry and exit rules.
- Uncertainty policy.
- Review requirements.

**Deliverable:** A versioned one-page guideline and a small synthetic example.

## 18. Knowledge check

**1. What is the main difference between image annotation and video annotation?**

Suggested answer: Image annotation describes visual content in a still image. Video annotation must also account for time, changes between frames and often object identity or event continuity.

**2. What does fps measure?**

Suggested answer: The number of frames represented or displayed per second.

**3. At a constant 30 fps, what is the nominal time of zero-based frame index 90?**

Suggested answer: 90 divided by 30 equals 3 seconds from the defined origin.

**4. Why should frame index divided by nominal fps not be treated as exact for every video?**

Suggested answer: Variable-frame-rate media and non-zero or irregular timestamps may make the actual presentation time differ from that simple calculation.

**5. What is a track ID?**

Suggested answer: An annotation identifier used to associate observations believed to belong to the same object across time within the defined scope.

**6. Does partial occlusion automatically require a new track ID?**

Suggested answer: No. If identity continuity is supported and the policy permits it, the same track may continue with an appropriate visibility state.

**7. What is track fragmentation?**

Suggested answer: When observations of one object are incorrectly split across multiple track IDs.

**8. What is the difference between a shot and a scene?**

Suggested answer: A shot is a continuous camera recording between edits; a scene is a larger contextual or narrative unit that may contain multiple shots.

**9. Why must interpolation be reviewed?**

Suggested answer: Motion, occlusion, camera movement and interactions can make interpolated boxes or masks drift or become inaccurate.

**10. Name two quality checks that are specific to temporal consistency.**

Suggested answer: Track ID continuity and detection of unexplained box jumps; other valid answers include fragmentation, identity switches, missing required frames and invalid event intervals.

**11. Why should original video files be preserved when derivatives are generated?**

Suggested answer: To retain source evidence, support reproducibility and allow transformations to be traced and reviewed.

**12. Why should annotators avoid inferring a person's identity or intent from a video?**

Suggested answer: Such claims may be unsupported, sensitive or outside the task's authority. Annotation should remain grounded in task-relevant visible evidence.

## 19. Completion checklist

- [ ] I can explain how video is represented as frames over time.
- [ ] I understand fps, frame interval, frame index, timestamps and timebase.
- [ ] I can distinguish a frame, clip, shot, scene, event and track.
- [ ] I understand common video annotation task types.
- [ ] I can explain spatial and temporal annotation.
- [ ] I understand object identity, occlusion, entry, exit and re-identification.
- [ ] I can describe keyframe annotation, dense annotation and sampling.
- [ ] I understand why interpolation requires review.
- [ ] I can identify common video quality challenges.
- [ ] I understand privacy and responsible media handling.
- [ ] I can describe spatial, temporal and continuity checks.
- [ ] I can read and explain a basic video annotation record.

## 20. Completion criteria

The learner has completed this lesson when they can:
- Explain the basic structure and metadata of digital video.
- Calculate nominal frame times for constant-frame-rate examples.
- Explain why actual timestamps matter.
- Select an appropriate annotation unit for a stated task.
- Describe how spatial annotations are connected across time.
- Explain how track continuity is maintained and when uncertainty should be recorded.
- Identify common temporal and spatial annotation errors.
- Propose a basic workflow for inspecting, annotating and reviewing a short video.
- Apply privacy-conscious and evidence-based annotation practices.

## 21. Further reading and reference points

Use current official documentation and task specifications when working with real media:

- **FFmpeg documentation:** Media inspection, stream metadata, decoding, frame extraction and transformation.
- **Matroska specifications:** Container and timing concepts for Matroska media.
- **ISO Base Media File Format references:** Container structure used by many MP4-family files.
- **OpenCV documentation:** Video capture, frame processing and computer vision workflows.
- **COCO dataset and format documentation:** Useful background on object detection and segmentation annotation structures.
- **MOTChallenge:** Multi-object tracking benchmark conventions and evaluation context.
- **Ultralytics documentation:** Examples of object detection and tracking workflows; verify task and format suitability before use.
- **Your approved annotation platform documentation:** Current frame navigation, interpolation, track management, review and export behaviour.
- **Your project's own guideline and schema:** The authoritative source for task-specific annotation conventions.

Tools and formats evolve. Verify current versions, licences and suitability before adopting them for production.

## 22. Looking ahead

This lesson established the foundations of video as time-ordered visual data. The next lessons will move from understanding the medium to performing specific annotation tasks.

We will build progressively toward frame-level annotation, object detection, tracking, temporal event labelling, video segmentation, action recognition, quality assurance and an integrated project.

The central principle remains the same as in every previous module: **annotate what the evidence supports, follow explicit rules, preserve uncertainty and produce data that another team can trust.**

**End of Module 06, Lesson 01.**
