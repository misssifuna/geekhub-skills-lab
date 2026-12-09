# Module 06 · Lesson 03: Video Object Tracking and Track Identity Management

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 06 — Video Annotation and Object Tracking  
**Lesson:** 03  
**Estimated study time:** 180–240 minutes  
**Prerequisites:** Module 06, Lessons 01–02; Module 04, Lesson 03 is recommended  
**Practice data:** Synthetic sequences, purpose-created clips or properly licensed video only

## 1. Purpose

In Lesson 02, we learned how to detect objects in individual video frames: identify each target instance, assign a class and draw a bounding box. But a video is more than a collection of unrelated pictures. Objects move, stop, turn, become hidden, reappear and leave the scene.

This lesson introduces **object tracking**: associating observations of an object across multiple frames so that its identity remains consistent over time.

A detection tells us that an object appears at a particular location in one frame. A track connects detections believed to represent the same object across a sequence. The quality of that connection matters. A missed detection, an incorrect association or an unnecessary identity change can make a dataset unreliable even when individual boxes look accurate.

We will examine track identity, track lifecycle, association evidence, occlusion, re-identification, identity switches, track fragmentation, annotation schemas and quality assurance. We will also distinguish manual annotation decisions from automated tracking algorithms.

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Explain the difference between object detection and multi-object tracking.
2. Distinguish detection IDs, track IDs and real-world identities.
3. Apply a consistent track-ID assignment convention.
4. Associate detections across frames using spatial, temporal and appearance evidence.
5. Recognise track initiation, continuation, temporary absence, reappearance and termination.
6. Handle occlusion, scene exits, re-entry and ambiguous identity.
7. Identify identity switches, track fragmentation, false associations and missed associations.
8. Understand basic tracking metrics and their limitations.
9. Validate track records and temporal consistency.
10. Document uncertainty and escalate ambiguous identity decisions responsibly.

## 3. What is object tracking?

Object tracking is the process of following an object across successive frames and maintaining a representation of its identity and location over time.

In multi-object tracking (MOT), several objects are tracked simultaneously. A typical system receives frame-level detections and associates them into tracks.

### 3.1 Detection versus tracking

| Concept | Core question | Typical output |
|---|---|---|
| Object detection | What objects are visible in this frame, and where? | Class and bounding box |
| Single-object tracking | Where is this selected object in later frames? | A sequence of locations for one target |
| Multi-object tracking | Which detections belong to each object over time? | Multiple track identities |
| Re-identification | Does this new observation correspond to an earlier observed identity? | An identity association or match decision |
| Action recognition | What action is occurring? | Action label |
| Event localization | When does an event begin and end? | Temporal interval |

Detection is generally frame-local. Tracking introduces temporal relationships.

### 3.2 What makes a track?

A track is a time-ordered collection of observations believed to represent the same object instance.

A track may include:
- A track ID.
- A sequence of frame references.
- Timestamps.
- Detection references.
- Bounding boxes or other spatial observations.
- Class label.
- Visibility or occlusion attributes.
- Track state and review metadata.

A track does not have to contain a detection in every frame. The policy must specify how gaps and unobserved intervals are represented.

### 3.3 Tracking is not real-world identification

A track ID is normally an anonymous identity within a defined video or tracking task. It does not reveal who a person is in real life.

For example, **TRACK-004** means “the fourth track identity assigned under this project's convention.” It is not a person's name, account or permanent identity.

Do not infer or record real-world identity when a task only requires visual tracking.

## 4. Identity scopes and identifiers

One of the most important decisions in tracking is defining the scope and meaning of each identifier.

### 4.1 Detection ID

A detection ID identifies one annotation record, often one object observation in one frame.

Example:
- DET-00031: a car detection in frame 31.
- DET-00032: another detection record in frame 32.

Even if both detections refer to the same car, they are separate observation records.

### 4.2 Track ID

A track ID connects observations believed to belong to the same object within the defined tracking scope.

Example:
- TRACK-001 may connect DET-00031, DET-00032 and DET-00033.

### 4.3 Video-local versus dataset-global IDs

A project must define whether track IDs are unique:
- Within a single video.
- Across a collection of videos.
- Across an entire dataset version.

A common approach is to make track IDs unique within a video and use the video ID plus track ID as the combined key.

For example: **VID-0007 / TRACK-003**.

This avoids accidental collisions when different videos each contain a TRACK-003.

### 4.4 Track IDs are not class labels

A class label describes the category of an object, such as car, pedestrian or bicycle.

A track ID distinguishes one instance from another.

Two cars can share the class car while having different track IDs.

### 4.5 Never recycle IDs casually

Once an ID has been assigned within its defined scope, do not reuse it for a different object later in the video merely because the first object leaves the scene.

ID reuse creates ambiguity and can make evaluation unreliable. Follow the project's explicit lifecycle and ID-reuse rules.

## 5. Track lifecycle

A track moves through a sequence of states. Exact state names differ between annotation systems, but the underlying concepts are widely useful.

### 5.1 Track initiation

A track begins when an object is first observed and the task policy allows a new identity to be created.

The first observation should receive a new track ID according to the project's convention.

### 5.2 Track continuation

A later detection is associated with an existing track when evidence supports the same object identity.

The track continues across frames while the object remains observable or within the permitted gap policy.

### 5.3 Temporary absence

An object may be temporarily undetected because of:
- Occlusion.
- Motion blur.
- Poor lighting.
- Detector failure.
- A frame extraction problem.
- An object moving outside the camera's visible region.

A temporary absence does not automatically mean the track has ended.

### 5.4 Reappearance

If the object becomes visible again, the annotator or tracking system must decide whether the observation belongs to the earlier track or a new one.

This decision depends on the project policy and available evidence. Do not reconnect tracks based only on a vague resemblance.

### 5.5 Track termination

A track may terminate when:
- The object permanently leaves the scene.
- The clip ends.
- The object is no longer in scope.
- The policy's maximum gap is exceeded.
- Identity cannot be maintained reliably.
- The annotation task defines another termination condition.

A terminated track should not be silently restarted with the same ID unless the project explicitly permits it.

### 5.6 Example lifecycle

~~~text
UNASSIGNED
    |
    v
  ACTIVE  <--------------------+
    |                          |
    | object temporarily lost  | object confidently re-associated
    v                          |
  LOST / OCCLUDED -------------+
    |
    | gap policy exceeded or track ends
    v
 TERMINATED
~~~

The labels above are illustrative. Use the states defined by the actual annotation platform and project schema.

## 6. Associating detections across frames

Association is the decision that a detection in a later frame belongs to an existing track.

There is no single cue that is always reliable. Strong association usually combines multiple kinds of evidence.

### 6.1 Spatial proximity

Objects usually move a limited distance between nearby frames, depending on frame rate, camera motion and object speed.

A later detection near the predicted or previous location may be a plausible match.

However, proximity alone can fail when:
- Objects move quickly.
- The camera moves.
- Several similar objects are close together.
- The frame sampling interval is large.
- The object changes direction.

### 6.2 Motion continuity

Motion direction and estimated speed can help distinguish candidate matches.

For example, a bicycle moving from left to right is more likely to continue along a compatible trajectory than to appear suddenly on the opposite side of the scene without explanation.

Motion is evidence, not proof. Abrupt movement may be caused by camera motion, missed frames or inaccurate detections.

### 6.3 Appearance consistency

Visual characteristics can help associate observations:
- Approximate shape.
- Colour or visible pattern.
- Relative size.
- Distinctive markings.
- Clothing or carried-object appearance where relevant and task-authorised.

Appearance can change due to lighting, viewpoint, blur, pose and occlusion. Do not over-rely on a single visual feature.

### 6.4 Class consistency

An object's class should normally remain stable within a track, subject to taxonomy rules and legitimate classification corrections.

A track that suddenly changes from car to pedestrian should be reviewed. The cause may be a wrong association, a bad detection or an inconsistent label.

### 6.5 Temporal context

Nearby frames can help explain:
- Direction of movement.
- Whether an object is entering or leaving the scene.
- Whether an apparent disappearance is caused by occlusion.
- Whether two similar objects cross paths.

Use only the context allowed by the annotation policy. If the task requires frame-only decisions, do not use information outside that scope.

### 6.6 Camera movement

A moving camera changes the apparent position of stationary objects. A camera pan may make the entire scene shift.

Annotators must distinguish object motion from camera motion where the task requires it. A tracker's predicted location may be less reliable when camera motion is not compensated for.

### 6.7 Association decision hierarchy

A practical review sequence is:

1. Confirm that both observations belong to the same video and temporal sequence.
2. Compare class compatibility.
3. Compare spatial position and plausible motion.
4. Compare visible appearance.
5. Inspect intermediate frames if permitted.
6. Check whether another track is a more plausible match.
7. Assign the existing ID only when evidence meets the policy.
8. Otherwise create a new track or send the case for review.

## 7. Track continuity and temporal gaps

A track can contain gaps when an object is not detected in every frame.

### 7.1 Why gaps occur

- The object is hidden behind another object.
- The object is too small in some frames.
- Motion blur makes the object hard to detect.
- The object briefly leaves the camera's field of view.
- The detector misses an observation.
- A frame is unavailable or corrupt.

### 7.2 Maximum gap policy

A project may define a maximum number of frames or seconds for maintaining a track through an absence.

For example, a policy might permit a short gap of up to 10 frames if the object reappears with sufficient association evidence.

This is only an example. A gap threshold must be selected for the dataset, frame rate, scene dynamics and evaluation requirements.

### 7.3 Do not invent observations

If an object is not visible in a frame, do not draw a box merely to make the track look continuous unless the task explicitly requires interpolated or predicted positions.

Keep these concepts distinct:
- **Observed detection:** supported by visible evidence in a frame.
- **Interpolated annotation:** a position estimated between annotated observations under an approved method.
- **Model prediction:** a position proposed by an algorithm.
- **Unobserved gap:** no supported location is recorded.

The schema should indicate which type of record is being stored.

## 8. Occlusion, reappearance and re-identification

### 8.1 Partial occlusion

An object may remain partly visible behind another object. The task may require a box around the visible portion, an estimated full extent or a separate visibility attribute.

Follow the established policy consistently.

### 8.2 Full occlusion

When an object becomes completely hidden, the annotator cannot directly observe its location or appearance in that frame.

The project may:
- Leave the frame without a detection.
- Mark the track as temporarily lost.
- Store an occlusion state without a box.
- Allow a predicted location in a separate field.

Never present an estimated position as an observed detection.

### 8.3 Re-identification after occlusion

Re-identification (ReID) is the process of determining whether a newly observed object corresponds to an identity seen earlier.

Evidence may include:
- Consistent appearance.
- Compatible motion and direction.
- Temporal continuity.
- Scene geometry.
- The absence of a more plausible competing identity.

A re-identification decision becomes especially difficult when several visually similar objects are present.

### 8.4 Leaving and re-entering the scene

An object may leave the camera's field of view and later return.

The policy must specify whether:
- The earlier track may be resumed.
- A new track must be created.
- Re-entry is allowed only within a time or spatial threshold.
- Human review is required.

Do not assume that two visually similar objects entering and leaving the scene are the same object.

### 8.5 Identity uncertainty

If the evidence cannot support a reliable association:
- Preserve the existing observations.
- Mark the association as uncertain or disputed if the schema allows it.
- Avoid forcing a match.
- Escalate to review.
- Record the reason for the decision.

A conservative new track or unresolved association is preferable to a false identity link when the policy does not support a confident match.

## 9. Common tracking errors

### 9.1 Identity switch

An identity switch occurs when a track ID is assigned to a different object than the one it previously represented.

Example: two pedestrians cross paths, and the annotation swaps their track IDs.

Identity switches corrupt temporal identity even if each frame's boxes are individually accurate.

### 9.2 Track fragmentation

A track is fragmented when one object is represented by multiple track IDs across a sequence even though the task expects continuity.

Example: a bus is assigned TRACK-001, disappears briefly behind a building, then receives TRACK-008 when it reappears despite sufficient evidence that it is the same bus.

### 9.3 False association

A false association connects detections that belong to different objects.

This can happen when two similar vehicles travel close together or cross paths.

### 9.4 Missed association

A missed association occurs when detections of the same object are not connected even though the policy and evidence support a match.

### 9.5 Duplicate tracks

A duplicate track occurs when the same object is represented by two active track identities in the same sequence without a valid reason.

### 9.6 Track drift

Track drift occurs when the annotation gradually follows the wrong object or loses accurate localisation over time.

### 9.7 Class inconsistency

A track may receive inconsistent class labels across observations. This can indicate taxonomy confusion, a detection problem or a wrong association.

### 9.8 Temporal misalignment

A box may be correct for an object but attached to the wrong frame or timestamp. This is a tracking data error because the object's recorded trajectory becomes inaccurate.

## 10. Worked example: tracking objects across frames

### 10.1 Scenario

A synthetic five-frame clip contains:
- A red car travelling from left to right.
- A blue car travelling in the same direction.
- One pedestrian who briefly passes behind a parked vehicle.

The task requires separate detections and video-local track IDs.

### 10.2 Association table

| Frame | Detection | Class | Track ID | Observation |
|---:|---|---|---|---|
| 0 | DET-001 | car | TRACK-001 | Red car first appears |
| 0 | DET-002 | car | TRACK-002 | Blue car first appears |
| 1 | DET-003 | car | TRACK-001 | Red car moves right |
| 1 | DET-004 | car | TRACK-002 | Blue car moves right |
| 1 | DET-005 | pedestrian | TRACK-003 | Pedestrian visible |
| 2 | DET-006 | car | TRACK-001 | Red car continues |
| 2 | DET-007 | car | TRACK-002 | Blue car continues |
| 2 | — | pedestrian | TRACK-003 | Fully occluded; no observed box |
| 3 | DET-008 | car | TRACK-001 | Red car continues |
| 3 | DET-009 | car | TRACK-002 | Blue car continues |
| 3 | DET-010 | pedestrian | TRACK-003 | Pedestrian reappears; association supported |
| 4 | DET-011 | car | TRACK-001 | Red car continues |
| 4 | DET-012 | car | TRACK-002 | Blue car continues |
| 4 | DET-013 | pedestrian | TRACK-003 | Pedestrian continues |

The table is illustrative. In a real task, track continuity across the occlusion would require evidence and a policy that permits the association.

### 10.3 What the table demonstrates

- Detection IDs change because each observation is a separate record.
- Track IDs remain stable when observations belong to the same object.
- The pedestrian has no observed detection in frame 2.
- The track can remain temporarily lost during a short occlusion.
- Reappearance does not automatically prove identity; it must be supported.

### 10.4 Synthetic JSON representation

~~~json
{
  "video_id": "VID-SYN-0003",
  "track_id_scope": "video",
  "tracks": [
    {
      "track_id": "TRACK-001",
      "class": "car",
      "observations": [
        {"frame_index": 0, "detection_id": "DET-001"},
        {"frame_index": 1, "detection_id": "DET-003"},
        {"frame_index": 2, "detection_id": "DET-006"},
        {"frame_index": 3, "detection_id": "DET-008"},
        {"frame_index": 4, "detection_id": "DET-011"}
      ]
    },
    {
      "track_id": "TRACK-003",
      "class": "pedestrian",
      "observations": [
        {"frame_index": 1, "detection_id": "DET-005"},
        {"frame_index": 3, "detection_id": "DET-010"},
        {"frame_index": 4, "detection_id": "DET-013"}
      ],
      "gaps": [
        {
          "start_frame": 2,
          "end_frame": 2,
          "reason": "full_occlusion",
          "location_observed": false
        }
      ]
    }
  ]
}
~~~

This example omits TRACK-002 for brevity. The complete export would include all tracks and their observations. The gap record is not a fabricated detection; it documents an interval without an observed box.

## 11. Manual annotation and automated tracking

### 11.1 Manual tracking annotation

A human annotator reviews frames and assigns consistent track identities. This can be done frame by frame or with platform support for track interpolation and propagation.

Advantages:
- Human judgement can resolve difficult visual cases.
- Annotators can follow project-specific rules.
- Ambiguous associations can be escalated.

Limitations:
- Time-consuming for long videos.
- Susceptible to fatigue and inconsistent decisions.
- Requires calibration and quality review.

### 11.2 Automated tracking

Automated systems may use:
- Detection models.
- Motion estimation.
- Kalman filtering or related state estimation.
- Appearance embeddings.
- Assignment algorithms.
- Track management rules.

The system proposes detections and associations. Its output still requires evaluation and, depending on the task, human review.

### 11.3 Human-in-the-loop workflow

A practical workflow may be:

1. Extract or sample frames.
2. Generate candidate detections.
3. Run an object tracker.
4. Review track identities and boxes.
5. Correct identity switches and fragmentation.
6. Resolve occlusion and re-entry cases.
7. Validate the exported tracks.
8. Record review and adjudication outcomes.

Never assume an automated track is correct simply because it looks smooth.

## 12. Tracking evaluation concepts

Tracking evaluation measures both detection quality and the continuity of identity association.

The exact metric and matching rules depend on the benchmark or project.

### 12.1 Detection quality still matters

A tracker cannot reliably associate objects that are not detected. Missing or inaccurate boxes can lead to tracking failures.

Frame-level detection review remains an important part of tracking quality assurance.

### 12.2 Identity switches (IDSW)

An identity switch is counted when an object's assigned identity changes to another identity under the evaluation protocol.

Fewer identity switches generally indicate better identity continuity, but the exact counting rules vary.

### 12.3 Fragmentation (Frag)

Fragmentation measures interruptions in a trajectory's matched tracking coverage under a specified evaluation protocol.

A track may be broken into multiple matched segments even if the object is visible throughout.

### 12.4 Multiple Object Tracking Accuracy (MOTA)

MOTA combines false negatives, false positives and identity switches into one score under a defined matching procedure.

A commonly used form is:

\[
MOTA = 1 - \frac{FN + FP + IDSW}{GT}
\]

Where:
- FN = false negatives.
- FP = false positives.
- IDSW = identity switches.
- GT = number of ground-truth object observations.

The exact evaluation implementation and matching procedure matter. MOTA can be strongly influenced by detection errors and does not describe every aspect of identity quality.

### 12.5 ID precision, ID recall and IDF1

ID precision and ID recall evaluate identity-consistent matching between predicted and reference trajectories. IDF1 combines them using the harmonic mean:

\[
IDF1 = \frac{2 \times IDP \times IDR}{IDP + IDR}
\]

Where IDP is identity precision and IDR is identity recall.

IDF1 is useful for examining identity association quality, but it must be interpreted with the dataset's matching protocol.

### 12.6 HOTA

Higher Order Tracking Accuracy (HOTA) is designed to balance detection and association aspects of tracking performance. It evaluates how well objects are detected and how consistently their identities are associated.

Different tracking metrics emphasise different error types. Report the metric name, version and evaluation protocol rather than presenting a score without context.

## 13. Quality assurance and adjudication

A tracking QA process should review both individual observations and whole trajectories.

### 13.1 Frame-level checks

- Correct frame and timestamp.
- Correct object class.
- Accurate box.
- Valid detection reference.
- Correct visibility and occlusion attributes.

### 13.2 Track-level checks

- Track IDs are unique within their declared scope.
- Same-object observations use consistent IDs.
- Different objects do not accidentally share IDs.
- Gaps and reappearances follow the policy.
- Track start and end states are valid.
- No unexplained identity switches.
- No unnecessary fragmentation.
- Class labels remain consistent or corrections are documented.

### 13.3 Sequence-level checks

- All required frames are represented.
- Video and frame references are valid.
- Timestamps are ordered as expected.
- Track observations fall within video duration.
- The sampling policy is followed.
- No fabricated detections have been introduced.
- Exported records match the approved schema.

### 13.4 Adjudication record

When annotators disagree about identity, record:
- Video and frame references.
- Candidate track IDs.
- Evidence considered.
- Relevant policy section.
- Final decision.
- Reviewer or adjudicator role.
- Date and guideline version.
- Whether the guideline needs clarification.

The goal is not merely to settle one disagreement. It is to make future decisions more consistent.

## 14. Practical schema and validation rules

A production tracking dataset should define:
- Video ID and source version.
- Frame index and timestamp.
- Detection ID and its uniqueness scope.
- Track ID and its uniqueness scope.
- Class taxonomy version.
- Bounding-box coordinate format.
- Track lifecycle states.
- Maximum gap or re-identification policy.
- Occlusion and visibility attributes.
- Interpolation or prediction status.
- Unknown and disputed association conventions.
- Review status and provenance.

### 14.1 Example validation rules

1. Every detection references an existing video and valid frame.
2. Every detection ID is unique within the defined scope.
3. Every track ID is valid within its declared scope.
4. Every track observation references an existing detection.
5. A detection is not assigned to two incompatible tracks unless the schema explicitly supports multi-label associations.
6. Track observations are ordered by frame or timestamp.
7. Track gaps are represented according to the project policy.
8. Predicted or interpolated positions are not labelled as observed detections.
9. Class labels follow the taxonomy and track consistency policy.
10. Track start and termination metadata are internally consistent.

### 14.2 Example logical checks

For a video-local track ID, the combined key may be:

**video_id + track_id**

For a track's ordered observations:

\[
t_1 \le t_2 \le \cdots \le t_n
\]

If the project requires one observation per track per frame, enforce that constraint. If the task allows multiple boxes for a complex entity, define the exception explicitly.

### 14.3 Structural validation versus identity validation

Automated structural validation can check IDs, references, ordering and required fields.

Identity validation often requires visual evidence and human judgement. A perfectly valid JSON file can still contain an identity switch.

## 15. Responsible tracking and privacy

Tracking can create privacy risks, particularly when videos contain people or sensitive environments.

Annotators should:
- Use only approved video sources and authorised annotation systems.
- Use anonymous project-local track IDs.
- Avoid identifying real people unless the task is explicitly authorised and lawful.
- Avoid inferring sensitive traits, relationships, intentions or personal histories from movement.
- Avoid combining track records with external personal data.
- Restrict exports and screenshots to approved workflows.
- Follow retention, access and deletion policies.
- Escalate unexpected sensitive material or unclear permissions.

A track is a technical representation of visual continuity within a defined task. It should not be treated as proof of a person's identity, intent or behaviour outside the evidence and scope of the project.

## 16. Common errors and prevention

| Error | Consequence | Prevention |
|---|---|---|
| Reusing an ID for a different object | Identity collision | Define ID scope and never recycle casually |
| Creating a new ID after every missed frame | Track fragmentation | Apply the gap and re-association policy |
| Connecting similar objects without evidence | False association | Combine motion, appearance and temporal cues |
| Switching IDs when objects cross | Identity switch | Review intermediate frames and trajectories |
| Drawing boxes during full occlusion | Fabricated observations | Separate observed and predicted states |
| Treating a detection ID as a track ID | Broken data model | Keep record IDs and identity IDs distinct |
| Using inconsistent class labels | Track inconsistency | Apply taxonomy and review rules |
| Ignoring camera movement | Poor association | Consider scene and camera motion |
| Assuming re-entry means same identity | Incorrect track merge | Follow re-identification policy |
| Failing to record uncertainty | Hidden annotation risk | Use review or disputed states |
| Trusting model tracks without review | Propagated errors | Perform trajectory-level QA |

## 17. Practical labs

These activities are intended for future GeekHub Skills Lab practice. Use synthetic sequences, purpose-created clips or properly licensed media.

### Lab 1 — Distinguish identifiers

Create a five-frame synthetic sequence containing two cars and one pedestrian.

For every visible object observation, assign a unique detection ID. Then assign stable video-local track IDs.

**Deliverable:** A table explaining the difference between each detection ID and its track ID.

### Lab 2 — Track lifecycle

Design a sequence in which an object:
- First appears.
- Moves across the scene.
- Becomes partially occluded.
- Becomes fully occluded.
- Reappears.
- Leaves the scene.

Record the track state at each stage and explain when a new track ID would be justified.

**Deliverable:** A track lifecycle diagram and decision log.

### Lab 3 — Association decisions

Create three synthetic association cases:
1. One object moves smoothly between nearby frames.
2. Two similar objects cross paths.
3. An object disappears behind an obstruction and reappears.

For each case, list spatial, motion, appearance and temporal evidence. Decide whether the association is supported, uncertain or rejected.

**Deliverable:** An association review table.

### Lab 4 — Detect identity errors

Inspect a synthetic track table containing:
- One identity switch.
- One fragmented trajectory.
- One duplicate active track.
- One track ID reused for a different object.
- One valid temporary occlusion gap.

Identify each error and propose a correction that preserves the evidence.

**Deliverable:** A tracking QA report.

### Lab 5 — Validate a tracking export

Create or inspect a synthetic JSON export containing:
- An observation referencing a missing detection.
- An invalid video-local track ID.
- Unordered timestamps.
- A duplicate detection reference.
- A predicted position incorrectly labelled as observed.
- A valid track with a documented gap.

Write validation rules and classify each issue as structural, temporal or identity-related.

**Deliverable:** A validation checklist and report.

### Lab 6 — Mini multi-object tracking project

Build a synthetic sequence of at least eight frames with three moving objects. Include one object that becomes occluded and later reappears.

Produce:
- Frame-level detections.
- Track IDs.
- Track observation lists.
- A gap or occlusion record.
- A short association rationale.
- A QA report identifying possible identity risks.

**Deliverable:** A compact tracking dataset and project handoff note.

## 18. Knowledge check

**1. What is the main difference between object detection and object tracking?**

Suggested answer: Detection identifies and locates objects in individual frames. Tracking associates observations across frames so the same object retains a consistent track identity.

**2. What does a detection ID identify?**

Suggested answer: An individual annotation record or observation, usually tied to a particular frame.

**3. What does a track ID identify?**

Suggested answer: A tracked object instance within the project's defined identity scope, linking observations believed to represent the same object.

**4. Does a track ID identify a real-world person?**

Suggested answer: No. It is normally an anonymous, task-local identity and must not be treated as a person's real-world identity.

**5. Name three kinds of evidence that can support a detection association.**

Suggested answer: Spatial proximity, motion continuity, appearance consistency, class compatibility and temporal context are valid examples.

**6. Does a temporary absence always mean a track has ended?**

Suggested answer: No. The object may be occluded, missed by the detector or temporarily outside the visible region. Apply the project's gap and lifecycle policy.

**7. What is an identity switch?**

Suggested answer: A track ID is incorrectly transferred from one object to another.

**8. What is track fragmentation?**

Suggested answer: One object's trajectory is split into multiple track IDs or disconnected segments when continuity should have been maintained.

**9. Should an annotator draw an observed bounding box for a fully occluded object?**

Suggested answer: No, not unless the task explicitly requires an estimated or predicted position in a separately identified field. An unobserved position must not be presented as a visible detection.

**10. Why can appearance alone be insufficient for re-identification?**

Suggested answer: Different objects may look similar, and the same object can look different because of viewpoint, lighting, blur or occlusion.

**11. What does IDF1 evaluate at a high level?**

Suggested answer: Identity-consistent matching between predicted and reference trajectories, combining identity precision and identity recall.

**12. Why is a structurally valid tracking export not necessarily a correct tracking dataset?**

Suggested answer: The file may pass schema and reference checks while containing visual association errors such as identity switches, false matches or fragmented tracks.

## 19. Completion checklist

- [ ] I can explain detection versus tracking.
- [ ] I understand detection IDs, track IDs and identity scope.
- [ ] I can describe a track lifecycle.
- [ ] I can explain how spatial, motion, appearance and temporal evidence support association.
- [ ] I can distinguish observed detections from interpolated or predicted positions.
- [ ] I understand occlusion, temporary absence and re-identification.
- [ ] I can recognise identity switches and track fragmentation.
- [ ] I understand the purpose and limitations of MOTA, IDF1 and HOTA.
- [ ] I can identify structural, temporal and identity-related validation issues.
- [ ] I can document ambiguous association decisions.
- [ ] I understand privacy requirements for anonymous visual tracking.
- [ ] I can describe a trajectory-level QA workflow.

## 20. Completion criteria

The learner has completed this lesson when they can:
- Assign unique detection records and consistent track identities.
- Define the scope of track IDs.
- Associate observations using documented evidence.
- Maintain track continuity under the project's gap policy.
- Handle occlusion and reappearance without inventing observations.
- Identify and correct common tracking errors.
- Explain basic tracking evaluation concepts.
- Validate references, ordering and track lifecycle fields.
- Record uncertainty and adjudication decisions.
- Follow responsible video handling and privacy practices.

## 21. Further reading and reference points

Consult current official documentation and the exact evaluation protocol used by a project:

- **MOTChallenge:** Benchmark resources and evaluation context for multi-object tracking.
- **HOTA research and documentation:** Background on detection and association evaluation.
- **TrackEval:** Reference implementation used for several multi-object tracking metrics; check the version and configuration.
- **ByteTrack research and documentation:** Example of a tracking-by-detection approach.
- **Deep SORT research and documentation:** Example of combining motion and appearance information for tracking.
- **Ultralytics tracking documentation:** Practical tracking workflows and output conventions; check current version-specific details.
- **OpenCV documentation:** Video processing and object tracking utilities.
- **Your annotation platform documentation:** Current track creation, interpolation, identity correction, review and export features.
- **Your project's tracking guideline:** The authoritative source for ID scope, gap policy, occlusion handling and re-identification decisions.

Research papers, benchmark implementations and annotation platforms may use different definitions and evaluation settings. Confirm the exact protocol before comparing reported metrics.

## 22. Looking ahead

We have now moved from individual frame detections to temporal identity. We can describe not only where an object appears, but how its observations connect across a video.

The next lesson will explore **motion, trajectories and temporal consistency**: how movement is represented, how paths are reviewed, and how camera movement, speed changes and unusual motion affect annotation quality.

Remember:

**A detection is an observation. A track is a sequence of observations associated with one object identity under a defined policy.**

**End of Module 06, Lesson 03.**
