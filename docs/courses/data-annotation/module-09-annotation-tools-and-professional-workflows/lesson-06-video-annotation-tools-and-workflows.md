# Module 09 · Lesson 06: Video Annotation Tools and Workflows

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 09 — Annotation Tools and Professional Workflows  
**Lesson:** 06 — Video Annotation Tools and Workflows  
**Estimated study time:** 3–4 hours  
**Prerequisites:** Modules 01–08 and Module 09 Lessons 01–05.

## 1. Introduction

Video annotation turns moving visual information into structured, time-aware data. Unlike a still image, a video contains a sequence of frames and events that unfold over time. Objects enter and leave scenes, people perform actions, objects interact, camera viewpoints change and important events may occur between sampled frames.

A video annotation tool must therefore support more than drawing a box. It may need frame navigation, temporal segments, object tracks, identity management, keyframes, interpolation, event labels, spatial relationships, audio alignment and review across long sequences.

A box can be correct in one frame and wrong in the next. A track can look continuous while silently switching object identity. An action segment can have the right label but inaccurate boundaries. A video export can contain valid-looking coordinates that refer to the wrong frame rate or time base.

Professional video annotation depends on understanding the task unit, frame and time conventions, object identity, temporal continuity, scene context and export requirements.

**Inspect the sequence. Mark the right frame. Preserve identity over time. Validate every timeline.**

This lesson is vendor-neutral. Video platforms differ in supported codecs, frame navigation, interpolation, annotation geometry and export formats. Consult current documentation for the chosen tool and schema. Use only authorised video assets and follow privacy, consent and retention requirements.

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Identify the main components of a video annotation workspace.
2. Inspect video assets, frame rates, durations and metadata.
3. Navigate frames and timelines accurately.
4. Apply frame-level classification and object detection.
5. Create and maintain object tracks across frames.
6. Use keyframes and interpolation responsibly.
7. Annotate temporal segments, actions and events.
8. Represent object interactions and scene relationships.
9. Handle occlusion, camera motion, scene cuts and identity ambiguity.
10. Synchronise video annotations with audio when required.
11. Review annotations for spatial and temporal quality.
12. Validate video exports and preserve provenance.

## 3. Video annotation task landscape

Common video annotation tasks include:

- Video-level classification.
- Frame-level classification.
- Object detection on selected or all frames.
- Object tracking and track identity management.
- Semantic, instance and spatiotemporal segmentation.
- Human pose and keypoint tracking.
- Action and activity recognition.
- Temporal event segmentation.
- Object interactions and scene relationships.
- Scene changes and shot boundary annotation.
- Video captioning and event descriptions.
- Audio-video event alignment.
- Multimodal model evaluation.

A project may combine several task types. For example, an autonomous-driving dataset may require vehicle and pedestrian tracks, traffic-light states, lane boundaries, road events and temporal relationships. A human activity dataset may require person tracks, pose keypoints, action intervals and interaction labels.

Before starting, confirm the required output granularity: every frame, sampled frames, selected keyframes, object tracks, temporal intervals or a combination.

## 4. Anatomy of a video annotation workspace

### 4.1 Video queue and task metadata

The queue identifies videos, batches, assignments and workflow states. Confirm:
- Video ID and source asset.
- Project and batch.
- Duration and frame dimensions.
- Frame rate or time base where supplied.
- Task type and annotation unit.
- Active guideline, taxonomy and schema versions.
- Assignment and review status.

Do not assume two videos with similar thumbnails are the same asset.

### 4.2 Video player and frame viewer

The viewer displays the current frame and provides playback, pause, seek, step and zoom controls.

Important operations may include:
- Play and pause.
- Step one frame forward or backward.
- Jump to a timestamp.
- Jump to a frame number.
- Set playback speed.
- Zoom and pan.
- Select a temporal range.
- Navigate to the next keyframe or annotation.

Learn whether the displayed frame number is zero-based or one-based and whether timestamps refer to presentation time, decoding time or another platform-defined coordinate.

### 4.3 Timeline

The timeline represents the video's temporal structure. It may display:
- Frame positions.
- Object tracks.
- Keyframes.
- Temporal segments.
- Events.
- Speaker or audio tracks.
- Scene boundaries.
- Review markers.

The timeline helps identify gaps, overlaps, discontinuities and annotation coverage. A timeline view does not guarantee that all annotations are correct; inspect the underlying frames.

### 4.4 Object and track panel

The object panel lists instances and their labels, IDs, attributes and track intervals. Selecting a track may highlight its geometry across the video.

Use it to detect:
- Duplicate tracks.
- Missing IDs.
- Unexpected track termination.
- Identity switches.
- Hidden or locked annotations.
- Incorrect class assignments.

### 4.5 Geometry and event tools

Tools may include rectangles, rotated boxes, polygons, masks, keypoints, polylines, temporal segment markers and event labels.

Confirm whether geometry is frame-specific, keyframe-based or track-based. Understand how a tool commits, interpolates and exports annotations.

## 5. Video asset inspection and metadata

### 5.1 Core video metadata

Inspect relevant fields:
- File name and video ID.
- Duration.
- Frame width and height.
- Nominal frame rate.
- Actual frame timestamps or time base.
- Codec and container.
- Audio stream presence and channel count.
- Rotation metadata.
- Variable or constant frame rate.
- Source and transformation history.

Metadata may be incomplete or rounded. When precise timing matters, inspect actual frame timestamps or the project's canonical time base.

### 5.2 Frame rate

Frame rate describes the number of frames presented per second under a defined convention. Common nominal rates include 24, 25, 30 and 60 frames per second, but recordings may use other rates.

For constant frame rate material, a simplified relation is:

\[
t = \frac{f}{r}
\]

where \(t\) is time in seconds, \(f\) is the frame index under the chosen origin convention and \(r\) is frames per second.

This formula is not sufficient for every file. Variable frame rate videos and files with non-zero presentation timestamps require timestamp-aware handling.

### 5.3 Constant and variable frame rate

A constant frame rate video has regularly spaced frames under its timing model. A variable frame rate video may have irregular intervals.

Do not assume frame number multiplied by a nominal frame duration always gives the exact timestamp. Follow the platform's documented time-base handling.

### 5.4 Rotation and orientation

Video files may contain rotation metadata. The viewer may display a portrait clip upright while the encoded frame dimensions remain landscape.

Confirm whether annotation coordinates refer to the displayed orientation or encoded frame. Validate exported shapes against the same decoded and oriented frame representation expected by the receiving system.

### 5.5 Audio streams

A video may contain one or more audio streams. Confirm whether the task requires video-only annotation, audio annotation or synchronised multimodal annotation.

Do not remove or replace audio without authorisation.

### 5.6 Asset integrity

Check for:
- Corrupted or missing frames.
- Black or frozen sections.
- Unexpected duration.
- Missing audio.
- Incorrect orientation.
- Duplicate or mismatched files.
- Unusual frame-rate behaviour.
- Abrupt truncation.

Report asset problems through the approved process.

## 6. Frame navigation and temporal precision

### 6.1 Playback versus frame stepping

Playback gives context and reveals motion. Frame stepping supports precise placement and inspection.

Use both:
1. Watch the sequence at normal speed.
2. Identify the event or object of interest.
3. Navigate to the relevant region.
4. Step frame by frame where boundaries matter.
5. Review the result in motion.

### 6.2 Frame numbering

A frame index may begin at zero or one. Some tools show a frame count, while others show a presentation timestamp.

Record which convention the project uses. An off-by-one error can shift annotations throughout a clip.

### 6.3 Temporal tolerance

The task may specify accuracy in frames, milliseconds or seconds. Follow the defined tolerance.

Do not claim frame-level precision when the tool only samples frames at wider intervals.

### 6.4 Sparse frame sampling

Some tasks annotate selected frames rather than every frame. The sampling rule may be fixed-rate, event-based or adaptive.

Annotators must know whether an object absent from a sampled frame is genuinely absent, occluded, between sampled observations or simply not assessed. Do not invent intermediate labels unless interpolation is authorised.

## 7. Frame-level classification and object detection

### 7.1 Frame classification

A frame-level task assigns a class to a frame, such as scene type, road condition or visible activity.

Apply the class definition to the specified frame, not automatically to the whole clip.

### 7.2 Object detection

Frame-level object detection identifies in-scope objects and marks their locations using boxes or other permitted geometry.

Workflow:
1. Confirm the current frame and timestamp.
2. Inspect the complete frame.
3. Identify every in-scope object.
4. Apply the approved class.
5. Draw geometry according to the boundary rule.
6. Assign or select the correct track identity if tracking is required.
7. Apply occlusion, truncation or visibility attributes.
8. Review the frame and adjacent frames.

### 7.3 Repeated appearances

The same object may appear in many frames. If the task requires tracking, the object should retain its track identity across its visible interval, subject to the project's re-identification rules.

Do not create a new object instance for every frame when the schema expects one continuous track.

## 8. Object tracking and track identity

### 8.1 What a track represents

A track represents an object's identity across a temporal interval. It may contain a sequence of frame-specific shapes, keyframes or interpolated geometry.

Track identity is not the same as class identity. Several cars may share the class CAR while each car has its own track ID.

### 8.2 Track creation workflow

1. Identify an object at its first relevant observation.
2. Assign a unique track ID under the project rule.
3. Annotate its geometry and class.
4. Follow the same object across subsequent frames.
5. Update geometry as the object moves or changes appearance.
6. Record occlusion and visibility states.
7. End the track when the defined termination condition is met.
8. Review the entire track for continuity and identity consistency.

### 8.3 Identity persistence

A track ID should remain attached to the same object, not simply to the same screen location.

If two similar vehicles cross paths, follow distinguishing visual evidence and temporal continuity. Do not switch IDs because one object temporarily becomes harder to see.

### 8.4 Track start and end

The project should define whether a track begins at:
- First visible appearance.
- First frame inside a region of interest.
- First confidently identifiable observation.
- Another task-specific event.

Similarly, track termination may depend on leaving the scene, becoming fully occluded, reaching the clip boundary or another rule.

### 8.5 Re-identification after occlusion

An object may disappear behind another object and later reappear. Reuse the same track ID only when the evidence and project rule support identity continuity.

If identity is uncertain, use the approved uncertain or new-track procedure. Avoid confident but unsupported re-identification.

## 9. Keyframes and interpolation

### 9.1 Keyframes

A keyframe is an explicitly annotated frame used to define geometry or state at a particular time. The tool may interpolate between keyframes.

Keyframe placement should reflect motion, scale, rotation, deformation and visibility changes.

### 9.2 Interpolation

Interpolation estimates intermediate geometry between keyframes. It can save time when an object's movement is smooth and predictable.

It may fail when:
- The object changes direction abruptly.
- The camera moves.
- The object rotates or deforms.
- Occlusion begins or ends.
- The object changes scale rapidly.
- A scene cut occurs.
- Another object crosses or overlaps it.

### 9.3 Responsible workflow

1. Create accurate keyframes at meaningful points.
2. Apply interpolation only where supported.
3. Inspect intermediate frames.
4. Add keyframes where the motion or shape diverges.
5. Check occlusion transitions and scene cuts.
6. Verify the entire track in playback.

Never assume an interpolated shape is correct simply because the endpoints are correct.

## 10. Temporal segmentation, actions and events

### 10.1 Temporal segments

Temporal segmentation marks the start and end of an action, event or state.

Examples:
- Person walking.
- Vehicle turning.
- Door opening.
- Object falling.
- Traffic light changing.
- Machine starting.
- Crowd dispersing.

### 10.2 Boundary rules

The guideline should define what counts as the beginning and end of an event. Some actions have clear transitions; others develop gradually.

For a walking event, does the interval begin with the first step, the first visible body movement or the moment the person is classified as walking? The project must decide.

### 10.3 Event annotation workflow

1. Watch the relevant sequence in context.
2. Identify the event class.
3. Locate the beginning using the defined rule.
4. Locate the ending.
5. Apply the event label and attributes.
6. Link involved objects or actors if required.
7. Check overlapping events.
8. Replay the interval and its surrounding context.

### 10.4 Event nesting and overlap

An event may contain sub-events, and multiple events may occur simultaneously. A person can walk while carrying an object; a vehicle can turn while a pedestrian crosses.

Use the schema's hierarchy and overlap conventions. Do not force concurrent events into one exclusive label if the task allows multiple annotations.

## 11. Object interactions and scene relationships

Video provides temporal evidence for relationships that may not be clear in a single frame.

Examples:
- Person picks up a cup.
- Person enters a vehicle.
- Two vehicles collide.
- Dog follows a person.
- Worker places an object on a table.
- Vehicle overtakes another vehicle.

### 11.1 Interaction structure

An interaction may identify:
- Subject or actor.
- Action or relation.
- Object or target.
- Start and end time.
- Supporting tracks.
- Optional attributes or confidence.

### 11.2 Temporal evidence

A single frame may show a hand near a cup, but the video may reveal whether the person actually picks it up. Annotate the event only when the required evidence is present.

### 11.3 Direction and roles

Keep subject and object roles consistent. For example, “person opens door” and “door opens” may encode different task structures.

### 11.4 Avoid inference

Do not infer intention, identity or cause beyond what the video supports. If the relationship is ambiguous, use the defined uncertainty or escalation procedure.

## 12. Occlusion, camera motion and scene changes

### 12.1 Occlusion

Objects may be partially or fully hidden by other objects. Follow the project rule for:
- Visible geometry.
- Occlusion attributes.
- Temporary track continuation.
- Re-identification after reappearance.
- Track termination.

Do not draw hidden geometry unless the task explicitly requests amodal annotation.

### 12.2 Camera motion

The camera may pan, tilt, zoom, rotate or move with a vehicle. The scene can shift even when an object is stationary.

Distinguish object motion from camera motion. A fixed background point moving across the frame may indicate camera movement rather than movement of the background object.

### 12.3 Scene cuts

A cut may change the scene, viewpoint or time. Track identity should not automatically carry across a cut unless the task explicitly supports cross-shot identity linking and evidence is sufficient.

### 12.4 Motion blur and low visibility

Fast movement, poor lighting and compression can make object boundaries uncertain. Apply the project's visibility and uncertainty conventions rather than inventing precise geometry.

### 12.5 Crowded scenes

Crowded scenes create identity switches and duplicate tracks. Use track panels, adjacent-frame review and distinguishing visual evidence. Escalate cases where identity cannot be reliably resolved.

## 13. Video segmentation and spatiotemporal annotation

Some tasks require geometry across time rather than isolated frame shapes.

### 13.1 Spatiotemporal representation

A spatiotemporal annotation may combine:
- Spatial geometry on each frame.
- Track identity.
- Start and end timestamps.
- Class and attributes.
- Visibility and occlusion states.
- Event or relationship links.

### 13.2 Masks across frames

Video instance segmentation maintains a separate mask for each object instance over time. Boundaries may change as objects move, deform or become occluded.

Do not assume that a mask can be copied unchanged across frames.

### 13.3 Pose tracking

Pose tracking assigns keypoints to an individual across frames. Maintain keypoint ordering and track identity while accounting for changing pose and visibility.

### 13.4 Consistency checks

Review:
- Whether masks follow the same instance.
- Whether keypoints remain attached to the correct person.
- Whether geometry changes plausibly.
- Whether visibility states match the frames.
- Whether track intervals and event intervals align.

## 14. Audio-video synchronisation

Some projects require audio and visual events to be aligned.

### 14.1 Shared timeline

Confirm whether audio and video use a shared presentation timeline, separate streams or a known offset. Do not assume that the first audio sample and first displayed frame always begin at exactly the same timestamp.

### 14.2 Synchronisation workflow

1. Verify the audio and video asset identifiers.
2. Confirm the timeline origin and any stream offset.
3. Identify a clearly observable event with corresponding sound where possible.
4. Check alignment using the platform's approved method.
5. Annotate each modality using its own rules.
6. Link cross-modal events only when evidence supports the match.
7. Validate exported timestamps against the intended common timeline.

### 14.3 Avoid false associations

A sound occurring near a visual event is not necessarily caused by it. Use the task's evidence standard and uncertainty conventions.

## 15. Efficient use of video annotation tools

### 15.1 Timeline zoom

Use broad timeline views to understand the clip and detailed views to inspect event boundaries. Do not confuse a zoomed timeline with a change in source time.

### 15.2 Frame stepping and shortcuts

Learn shortcuts for frame navigation, playback, keyframe creation, track selection, undo and saving. Verify shortcut behaviour before production.

### 15.3 Track duplication and bulk operations

Bulk operations may copy labels, geometry or track attributes across frames. Confirm the selected range and object identity before applying them.

### 15.4 Autosave and locking

Understand how the tool saves frame edits, track changes and temporal segments. Confirm persistence before leaving a task.

### 15.5 Review in motion

Static frame inspection is essential but insufficient for many video tasks. Play the sequence to identify track jumps, identity switches, temporal gaps and implausible interpolation.

## 16. AI-assisted video annotation

Models may propose object detections, tracks, action labels, keypoints, masks, scene captions or event boundaries.

### 16.1 Human verification workflow

1. Verify the source video and task.
2. Review the model's proposed classes and tracks.
3. Check object identity across the full interval.
4. Inspect missed objects and false positives.
5. Review keyframes and interpolated frames.
6. Verify event boundaries and temporal labels.
7. Check scene cuts and occlusion.
8. Correct errors and record required review outcomes.

### 16.2 Common model errors

- Track identity switches.
- Missed objects during occlusion.
- False detections in reflections or shadows.
- Incorrect action labels.
- Temporal boundaries that start too early or end too late.
- Interpolation across scene cuts.
- Keypoints attached to the wrong person.
- Inconsistent masks.
- Incorrect audio-video associations.

### 16.3 Automation bias

A smooth-looking track may still follow the wrong object. A confident action label may be unsupported by the sequence. Human review must inspect both spatial and temporal evidence.

## 17. Video annotation quality assurance

### 17.1 Self-review

Before submission:
- Confirm the correct source and frame convention.
- Check all required frames and temporal intervals.
- Review track IDs across the complete sequence.
- Inspect object geometry in motion.
- Verify keyframes and interpolated frames.
- Check occlusion and re-identification.
- Review action and event boundaries.
- Confirm audio-video offsets if applicable.
- Verify save and submission status.

### 17.2 Reviewer checks

A reviewer should evaluate:
- Spatial accuracy.
- Temporal accuracy.
- Track identity consistency.
- Completeness of in-scope objects.
- Event and action correctness.
- Overlap and hierarchy.
- Occlusion and visibility states.
- Frame and time conventions.
- Export and schema integrity.

### 17.3 Error taxonomy

Useful error categories include:
- Detection omission.
- False-positive detection.
- Geometry error.
- Class error.
- Track fragmentation.
- Identity switch.
- Incorrect track start or end.
- Interpolation drift.
- Temporal boundary error.
- Event-label error.
- Synchronisation error.
- Export or metadata error.

### 17.4 Adjudication

Resolve disagreements using the video evidence and the exact guideline rule. Review enough surrounding context to understand motion and identity. Record the decision and clarify recurring ambiguities.

Do not decide identity solely by which track is closest in screen position.

## 18. Video formats, exports and validation

### 18.1 Common formats and representations

- **JSON/JSONL:** flexible structures for frames, timestamps, tracks, events, geometry and attributes.
- **COCO-style video extensions:** dataset-specific representations for video frames, tracks and object annotations; implementation details vary.
- **MOT-style text formats:** commonly used for multi-object tracking results, with conventions for frame indices, IDs and bounding boxes.
- **CVAT video annotation exports:** platform-specific formats and integrations for tracks, shapes and tasks.
- **WebVTT/SRT:** subtitle and caption formats for time-aligned text, not complete video object-annotation schemas.
- **MP4, MOV and other containers:** video assets, not annotation formats by themselves.

Confirm the exact format version, field definitions, frame numbering and time conventions.

### 18.2 Example: simplified track representation

~~~json
{
  "video_id": "VID-0024",
  "frame_width": 1920,
  "frame_height": 1080,
  "time_base": "seconds",
  "tracks": [
    {
      "track_id": "TRACK_01",
      "category": "vehicle",
      "observations": [
        {
          "frame_index": 0,
          "timestamp": 0.0,
          "bbox_xywh": [420, 310, 180, 95],
          "visibility": "visible"
        },
        {
          "frame_index": 1,
          "timestamp": 0.04,
          "bbox_xywh": [428, 311, 181, 95],
          "visibility": "visible"
        }
      ]
    }
  ],
  "guideline_version": "1.0.0",
  "schema_version": "1.0.0"
}
~~~

This is an illustrative structure, not a universal standard. A production schema must define frame origin, timestamp source, coordinate convention, visibility states, track lifecycle and all required fields.

### 18.3 Export validation

Check:
1. Video ID and source asset resolve.
2. Frame dimensions and orientation are correct.
3. Frame indices follow the declared origin.
4. Timestamps use the correct time base.
5. Geometry is within frame bounds.
6. Track IDs are unique and consistent.
7. Track intervals and observations are valid.
8. Event boundaries are within video duration.
9. Overlapping events and tracks are represented correctly.
10. Audio-video offsets are preserved where required.
11. The export parses in the target system.
12. An overlay or playback review confirms alignment.

### 18.4 Provenance

Preserve source video identifiers, versions, frame/timestamp conventions, taxonomy and guideline versions, tool/export version, transformation history, review state and required annotator references.

Do not include credentials or unnecessary personal information.

## 19. Worked example: pedestrian crossing sequence

Project: fictional street-scene video.

Task requirements:
- Annotate pedestrians and vehicles.
- Maintain object track IDs.
- Use tight bounding boxes.
- Label pedestrian crossing intervals.
- Mark occlusion and truncation.
- Preserve source timestamps.
- Do not infer intent beyond visible evidence.

### Step 1 — Verify the video

Confirm video ID, duration, dimensions, frame rate or time base, orientation and playback integrity.

### Step 2 — Watch the complete sequence

Understand the scene, camera movement, object flow and any scene changes. Identify candidate pedestrians and vehicles.

### Step 3 — Create tracks

Assign a track ID to each in-scope object according to first appearance. Draw boxes and follow each object through the sequence.

### Step 4 — Handle occlusion

If a pedestrian passes behind a vehicle, apply the project's visibility convention. Reuse the same ID after reappearance only when identity is sufficiently supported.

### Step 5 — Annotate the event

Mark the pedestrian-crossing interval according to the project's event boundary rule. Link the event to the correct pedestrian track if required.

### Step 6 — Review in motion

Play the clip and check for track switches, geometry jumps, missed frames and incorrect event boundaries.

### Step 7 — Export and validate

Export tracks and events. Confirm frame indices, timestamps, geometry, IDs and source alignment. Render annotations over the original video for a final review.

## 20. Practical labs

These labs are designed for later practice in GeekHub Skills Lab. Use synthetic, openly licensed or otherwise authorised video. Avoid private or identifiable recordings unless the project has the necessary permissions.

### Lab 1 — Video workspace and asset inspection

**Objective:** Understand the video annotation environment and inspect source assets.

**Tasks:**
1. Open a training project containing at least five authorised clips.
2. Identify the queue, player, frame viewer, timeline, track panel and geometry tools.
3. Record video IDs, duration, dimensions and frame-rate metadata.
4. Inspect rotation, audio presence and playback integrity.
5. Test frame stepping, seeking, zoom and save behaviour.
6. Record any metadata or decoding issues.

**Deliverable:** Video asset inspection sheet and workspace checklist.  
**Acceptance criteria:** Assets are correctly identified and timing or integrity issues are reported.

### Lab 2 — Frame-level classification and detection

**Objective:** Annotate selected frames consistently.

**Tasks:**
1. Select five short clips with clear scenes.
2. Apply a defined frame-level classification taxonomy.
3. Annotate all required object classes on the specified frames.
4. Include small, occluded and truncated objects.
5. Review adjacent frames for context.
6. Export and inspect frame-level annotations.

**Deliverable:** Frame-level annotation set and QA notes.  
**Acceptance criteria:** Classes and geometry follow the task rules and use the correct frame references.

### Lab 3 — Object tracking and identity management

**Objective:** Maintain object identities through time.

**Tasks:**
1. Select clips containing multiple moving objects.
2. Assign track IDs using the project convention.
3. Follow objects through movement and partial occlusion.
4. Include an object that leaves and re-enters the visible area.
5. Review track starts, ends and re-identification decisions.
6. Inspect tracks in playback.

**Deliverable:** Multi-object tracking annotations and identity decision log.  
**Acceptance criteria:** IDs remain consistent and uncertain identity decisions are handled transparently.

### Lab 4 — Keyframes and interpolation

**Objective:** Use interpolation without sacrificing spatial accuracy.

**Tasks:**
1. Select clips with smooth object movement.
2. Create keyframes at meaningful points.
3. Apply the platform's supported interpolation.
4. Inspect intermediate frames.
5. Add keyframes around turns, scale changes or occlusion.
6. Include a scene cut or abrupt motion example and verify interpolation is not carried across it incorrectly.

**Deliverable:** Keyframe-based tracks and interpolation review report.  
**Acceptance criteria:** Intermediate geometry is inspected and corrected where needed.

### Lab 5 — Temporal action and event annotation

**Objective:** Define and annotate event intervals.

**Tasks:**
1. Select clips containing clear actions or events.
2. Review the start and end boundary definitions.
3. Annotate temporal intervals.
4. Include overlapping events where appropriate.
5. Link events to object tracks if required.
6. Replay the interval and surrounding context.

**Deliverable:** Event timeline and boundary decision log.  
**Acceptance criteria:** Labels and intervals are supported by the video and follow the boundary rule.

### Lab 6 — Occlusion, camera movement and scene changes

**Objective:** Handle difficult temporal continuity cases.

**Tasks:**
1. Select clips with camera motion, occlusion or scene cuts.
2. Track objects through the sequence.
3. Distinguish object movement from camera movement.
4. Apply visibility and occlusion states.
5. Decide whether identity persists across an occlusion or cut.
6. Record uncertain cases for review.

**Deliverable:** Difficult-case annotation sample and adjudication notes.  
**Acceptance criteria:** Identity and visibility decisions are consistent with the evidence and guideline.

### Lab 7 — AI-assisted tracking and event review

**Objective:** Evaluate automated video proposals critically.

**Tasks:**
1. Prepare a small authorised clip set with reference annotations.
2. Review proposed detections and tracks.
3. Record omissions, false positives and identity switches.
4. Inspect interpolation and event boundaries.
5. Correct model errors.
6. Compare assisted results with reference annotations.

**Deliverable:** AI-assisted video annotation evaluation report.  
**Acceptance criteria:** Model proposals are independently verified across the full temporal interval.

### Lab 8 — Export and playback validation

**Objective:** Validate spatial and temporal information after export.

**Tasks:**
1. Export a sample containing tracks and temporal events.
2. Check video IDs, frame dimensions and time conventions.
3. Validate frame indices, timestamps and geometry bounds.
4. Check track IDs, start/end intervals and overlap.
5. Render an overlay or reload the export in a compatible viewer.
6. Document alignment, parsing or metadata problems.

**Deliverable:** Validated video annotation export and QA report.  
**Acceptance criteria:** Exported annotations align with the correct frames and preserve required temporal and identity information.

## 21. Knowledge check

### Questions

**1. What makes video annotation different from still-image annotation?**

A. Video contains temporal continuity, motion and events across frames.  
B. Video does not contain objects.  
C. Every video task is audio-only.  
D. Video annotation never uses geometry.

**2. Why is nominal frame rate not always enough to calculate exact timestamps?**

A. Variable frame rate and presentation timestamps can require timestamp-aware handling.  
B. Frame rate determines the object class.  
C. Every video has exactly one frame per second.  
D. Frame numbers are always timestamps in milliseconds.

**3. What does a track ID represent?**

A. A consistent object identity across the defined temporal interval.  
B. A class shared by every object.  
C. A video file name.  
D. The camera's position.

**4. When should a track ID be reused after occlusion?**

A. Whenever an object appears in roughly the same location.  
B. When identity continuity is supported by evidence and the project rule.  
C. Never, regardless of the guideline.  
D. Whenever two objects have the same class.

**5. What is a keyframe?**

A. An explicitly annotated frame that can anchor geometry or state over time.  
B. A subtitle.  
C. A video codec.  
D. A speaker identity.

**6. Why must interpolated frames be reviewed?**

A. Interpolation can fail during abrupt motion, occlusion, deformation or scene cuts.  
B. Interpolation always changes the source video.  
C. Keyframes eliminate all tracking errors.  
D. Interpolation is a form of audio transcription.

**7. How should simultaneous events be represented?**

A. Force them into one exclusive label.  
B. Preserve overlap or hierarchy according to the schema.  
C. Delete the less visible event.  
D. Move one event to a different time.

**8. What is an identity switch?**

A. A track incorrectly changes from one object to another.  
B. A video changes resolution.  
C. A speaker changes volume.  
D. A frame is rotated.

**9. How should a scene cut affect track continuity?**

A. Automatically carry all identities across the cut.  
B. Follow the project rule; do not assume cross-shot identity without sufficient evidence.  
C. Delete all annotations before the cut.  
D. Merge every track into one.

**10. Why should camera motion be considered during tracking?**

A. It can move the scene in the frame even when an object is stationary.  
B. It changes the taxonomy.  
C. It removes object identity.  
D. It makes timestamps unnecessary.

**11. What is the best evidence for annotating an interaction such as picking up an object?**

A. A single frame showing a hand near the object in every case.  
B. The temporal sequence demonstrating the action under the project's evidence rule.  
C. The annotator's assumption about intention.  
D. The object class alone.

**12. What should be checked when synchronising audio and video?**

A. Timeline origins, stream offsets and the shared time convention.  
B. Only the video file name.  
C. The colour of the waveform.  
D. Whether all timestamps are integers.

**13. Which is a common AI-assisted video annotation error?**

A. Track identity switches or interpolation across scene cuts.  
B. Correctly preserving every identity in all conditions.  
C. Eliminating the need for review.  
D. Changing the guideline version automatically.

**14. What is essential when validating a video export?**

A. Check frame indices, timestamps, geometry, track IDs and alignment with the source.  
B. Check only that a file exists.  
C. Remove the time base.  
D. Rename all track IDs randomly.

**15. When should a video annotation issue be escalated?**

A. When identity is unresolved, timing metadata is unreliable or the tool cannot represent the required annotation.  
B. Whenever an object moves.  
C. Only after the final export.  
D. Never; guess the missing information.

### Answer key and explanations

1. **A** — Video requires spatial annotation to remain consistent over time and often includes events and interactions.
2. **A** — Variable frame rate and non-zero or irregular presentation timestamps can invalidate simple frame-rate calculations.
3. **A** — Track IDs preserve the identity of an individual object across observations.
4. **B** — Re-identification must be evidence-based and follow the task's identity rules.
5. **A** — Keyframes provide explicit temporal anchors for geometry or state.
6. **A** — Interpolation estimates intermediate values and can drift when motion or visibility changes.
7. **B** — Concurrent events should be represented using the schema's overlap and hierarchy capabilities.
8. **A** — An identity switch assigns a track to the wrong object.
9. **B** — A cut may change scene and viewpoint; identity continuity requires explicit support.
10. **A** — Camera movement changes image coordinates independently of object movement.
11. **B** — Temporal evidence can establish an action that a single still frame cannot.
12. **A** — Stream offsets and timeline origins are necessary for correct cross-modal alignment.
13. **A** — Models may lose identity or interpolate through events that invalidate continuity.
14. **A** — Spatial and temporal references must be valid and aligned to the source.
15. **A** — Unreliable timing, unresolved identity or tool limitations require transparent escalation.

## 22. Video annotation quality checklist

### Asset and timing
- [ ] Correct video ID and source are confirmed.
- [ ] Duration, dimensions, orientation and timing metadata are checked.
- [ ] Frame numbering and time-base conventions are known.
- [ ] Audio stream requirements are understood.
- [ ] Source integrity and playback are acceptable.

### Spatial and identity annotation
- [ ] All in-scope objects are considered.
- [ ] Geometry follows the boundary rule.
- [ ] Track IDs remain attached to the correct objects.
- [ ] Track starts and ends follow the project convention.
- [ ] Occlusion and visibility are represented consistently.
- [ ] Keyframes and interpolated frames are reviewed.
- [ ] Scene cuts and camera movement are handled correctly.

### Temporal and event annotation
- [ ] Event labels follow operational definitions.
- [ ] Start and end boundaries use the correct time convention.
- [ ] Overlapping events are preserved where required.
- [ ] Object relationships are supported by temporal evidence.
- [ ] Audio-video offsets are validated when applicable.

### Review and export
- [ ] Tracks are reviewed in motion.
- [ ] Identity switches and fragmentation are checked.
- [ ] Frame indices and timestamps are valid.
- [ ] Geometry falls within frame bounds.
- [ ] Export parses in the target system.
- [ ] Overlay or playback validation confirms alignment.
- [ ] Provenance and version metadata are preserved.

## 23. Common video annotation tool mistakes

1. Assuming nominal frame rate gives exact timestamps for every file.
2. Confusing frame indices with presentation timestamps.
3. Annotating only isolated frames when the task requires temporal continuity.
4. Creating a new track for the same object in every frame.
5. Reusing a track ID based only on screen position.
6. Allowing identity switches during occlusion or crossings.
7. Trusting interpolation without reviewing intermediate frames.
8. Carrying tracks across scene cuts without evidence.
9. Confusing camera motion with object motion.
10. Forcing simultaneous events into one label.
11. Using unclear action boundaries.
12. Ignoring audio-video stream offsets.
13. Accepting automated tracks without checking the full sequence.
14. Exporting without validating frame numbering and time units.
15. Failing to review the annotations in motion.

## 24. Further reading and reference points

Consult current official documentation and verify the exact version and profile used by your project.

- **CVAT documentation:** Video annotation, tracks, shapes, interpolation and supported export formats.
- **COCO and video dataset conventions:** Reference points for frame, instance and video annotation structures; implementations vary.
- **MOTChallenge data format:** Common conventions for multi-object tracking outputs and evaluation.
- **FFmpeg documentation:** Video streams, frame rates, timestamps, codecs and media inspection.
- **OpenCV documentation:** Frame extraction, video properties and image processing.
- **WebVTT specification:** Time-aligned captions and subtitle cues.
- **W3C Web Annotation Data Model:** General structured annotation concepts.

These are reference points, not endorsements. Check licensing, privacy, security, codec support, time-base handling and project compatibility before adopting a tool or format.

## 25. Completion criteria

You have completed this lesson when you can:

1. Inspect a video and verify its metadata and timing conventions.
2. Navigate frames and timelines accurately.
3. Annotate frame-level classes and objects.
4. Create and maintain object tracks.
5. Use keyframes and interpolation with review.
6. Annotate temporal actions and events.
7. Represent interactions and overlapping events.
8. Handle occlusion, camera motion and scene cuts.
9. Synchronise audio and video when required.
10. Review spatial and temporal quality.
11. Validate exported frame, track and event data.
12. Preserve source and annotation provenance.

## 26. Lesson summary

Video annotation tools combine frame navigation, spatial geometry, object identity and temporal timelines. Reliable work requires more than accurate boxes on individual frames: objects must retain identity, actions must have defensible boundaries, overlapping events must be represented correctly and annotations must remain aligned to the source video's timing model.

Keyframes and interpolation can improve efficiency, but every important transition and intermediate result must be reviewed. Camera movement, occlusion and scene cuts require particular care. Automated detections and tracks are proposals, not ground truth. Finally, export validation must check both spatial coordinates and temporal references.

**Inspect the sequence. Navigate precisely. Preserve object identity. Review motion. Validate time and geometry.**
