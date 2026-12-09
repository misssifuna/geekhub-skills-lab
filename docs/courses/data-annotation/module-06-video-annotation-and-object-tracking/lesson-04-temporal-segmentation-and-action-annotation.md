# Module 06 · Lesson 04: Temporal Segmentation and Action Annotation

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 06 — Video Annotation and Object Tracking  
**Lesson:** 04  
**Estimated study time:** 180–240 minutes  
**Prerequisites:** Module 06, Lessons 01–03; Module 03, Lesson 01 is recommended  
**Practice data:** Synthetic scenarios, purpose-created clips or properly licensed video only

## 1. Purpose

A video contains events that unfold over time. A person may open a door, a vehicle may stop, a machine may begin operating, or an animal may jump. To train and evaluate systems that understand video, we often need more than frame-level object labels: we need to identify **what happens** and **when it happens**.

This lesson introduces temporal segmentation and action annotation. Temporal segmentation divides a video into meaningful time intervals. Action annotation assigns labels to actions or activities occurring within those intervals.

The challenge is not simply to notice an action. Annotators must apply a consistent definition, locate defensible start and end boundaries, distinguish actions from states and events, handle overlapping activities, and avoid inferring intent that is not visible or audible.

We will build from the object detection and tracking skills in earlier lessons. Object tracks can provide useful context, but an action label and an object track describe different things: one represents an activity over time, while the other represents the continuity of an object instance.

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Explain temporal segmentation and action annotation.
2. Distinguish actions, activities, events, states and scene changes.
3. Select a suitable temporal unit for an annotation task.
4. Apply action taxonomies and operational definitions.
5. Identify action onset, offset and boundary uncertainty.
6. Annotate actions at clip, segment, instance and frame levels.
7. Handle overlapping, repeated, interrupted and ambiguous actions.
8. Link action segments to object tracks when the schema requires it.
9. Distinguish visible evidence from inferred intent or unsupported interpretation.
10. Validate temporal intervals, labels and references.
11. Explain common temporal action-recognition evaluation concepts.
12. Perform quality assurance and adjudication on action annotations.

## 3. What is temporal segmentation?

Temporal segmentation is the process of dividing a continuous video timeline into intervals that represent meaningful units for a defined task.

A segment may represent:
- A single action, such as opening a drawer.
- An activity, such as preparing food.
- An event, such as a ball entering a goal.
- A state, such as a door remaining open.
- A scene or shot boundary.
- A period during which a sound or visual condition is present.

The correct segmentation depends on the task definition. There is no universal rule that every action must be split at the same level of detail.

### 3.1 Temporal segmentation versus spatial annotation

Spatial annotation describes where something is in a frame. Temporal segmentation describes when a labelled interval occurs.

| Annotation type | Primary question | Example output |
|---|---|---|
| Image classification | What is in this image? | kitchen |
| Object detection | What objects appear and where? | cup with bounding box |
| Object tracking | Which observations belong to the same object? | TRACK-004 across frames |
| Temporal segmentation | Which time intervals form meaningful units? | 4.2–6.8 seconds |
| Action annotation | What action occurs during an interval? | opens_door |
| Action recognition | What action is represented by a clip or segment? | running |
| Temporal localization | When does a target action occur? | Start and end timestamps |

These tasks can be combined in one dataset, but their labels and identifiers should remain conceptually distinct.

### 3.2 A timeline example

Imagine a ten-second synthetic clip:

~~~text
Time (seconds)
0       2       4       6       8       10
|-------|-------|-------|-------|--------|
Person approaches table
        Picks up cup
                Drinks
                        Places cup down
                                Walks away
~~~

The exact boundaries depend on the project's operational definitions. For example, does picks_up_cup begin when the hand first contacts the cup, when the cup starts moving, or when it is fully lifted? A guideline must answer that question.

## 4. Actions, activities, events and states

These terms are related but should not be used interchangeably without a project definition.

### 4.1 Action

An action is a bounded behaviour or movement, often performed by an agent or object.

Examples:
- Opens a drawer.
- Kicks a ball.
- Turns a handle.
- Lifts a box.
- Waves a hand.

### 4.2 Activity

An activity may consist of several smaller actions or persist over a longer interval.

Examples:
- Cooking.
- Cleaning a room.
- Playing basketball.
- Assembling a device.

A task may label the broad activity, its component actions, or both.

### 4.3 Event

An event is a meaningful occurrence. It may be an action, a transition or an outcome.

Examples:
- A glass falls and breaks.
- A traffic light changes.
- A vehicle enters a marked area.
- A package is placed on a conveyor belt.

Events may involve several objects and may not have a single obvious actor.

### 4.4 State

A state describes a condition that persists over an interval rather than a discrete action.

Examples:
- Door is open.
- Light is on.
- Vehicle is stationary.
- Person is seated.

States can have temporal boundaries too. A door-open state begins when the door reaches the project's defined open condition and ends when that condition ceases.

### 4.5 Scene and shot

A shot is a continuous camera recording between edits or cuts. A scene is a higher-level semantic unit that may contain multiple shots.

Shot boundaries can be useful segmentation cues, but a shot boundary is not automatically an action boundary. An action can continue across a camera cut.

## 5. Defining the annotation unit

Before annotation begins, the project must define what one segment represents.

### 5.1 Clip-level labels

A single label describes the overall content of a clip.

Example:
- Clip: 12 seconds.
- Label: playing_guitar.

Clip-level labels are efficient but may hide when the action begins, pauses or ends.

### 5.2 Segment-level labels

A segment-level label applies to a specific time interval.

Example:
- opens_door: 1.4–2.7 seconds.
- walks_through_doorway: 2.8–4.1 seconds.

This supports temporal localization and sequence analysis.

### 5.3 Frame-level labels

A frame-level label assigns a class or state to an individual frame.

This can be useful for dense action-state annotation, but it may create large datasets and inconsistent boundaries if the policy is not clear.

### 5.4 Instance-level action labels

An action may be linked to a particular object track or actor instance.

Example:
- TRACK-003 performs pushes_cart.
- TRACK-008 performs opens_gate.

An actor reference should be included only when the task and schema require it and the association is supported by the video.

### 5.5 Hierarchical annotation

Some tasks require labels at multiple levels.

Example:

~~~text
ACTIVITY: preparing_food
  ACTION: picks_up_knife
  ACTION: cuts_vegetable
  ACTION: places_knife_down
~~~

Do not create hierarchical labels unless the taxonomy supports them. Otherwise annotators may produce inconsistent levels of detail.

## 6. Action taxonomies and operational definitions

A taxonomy defines the available labels and how they relate. An operational definition explains exactly when a label should be applied.

### 6.1 Why taxonomies matter

Without a controlled taxonomy, annotators may describe the same action in different ways:
- walk
- walking
- moves_on_foot
- person_walks

A controlled taxonomy reduces label variation and supports reliable training and evaluation.

### 6.2 Label hierarchy

A taxonomy may group specific actions under broader categories:

~~~text
movement
  locomotion
    walking
    running
    jumping
  object_interaction
    lifting
    pushing
    pulling
  manipulation
    opening
    closing
    rotating
~~~

The hierarchy is illustrative. Use the actual project taxonomy.

### 6.3 Operational definition template

Each action label should specify:

- Label name and stable ID.
- Plain-language definition.
- Inclusion criteria.
- Exclusion criteria.
- Start-boundary rule.
- End-boundary rule.
- Required actor or object references.
- Examples and difficult counterexamples.
- Permitted uncertainty labels.

Example:

**Label:** opens_door

**Definition:** A door transitions from a closed or substantially closed position toward an open position through visible movement.

**Include:** The interval during which the door is visibly moved open under the project's boundary convention.

**Exclude:** A door already open with no opening movement; a person merely touching the door without moving it.

**Boundary rule:** Start at the first visible movement that satisfies the policy; end when the opening movement stops. If the project defines a completion threshold, apply it consistently.

### 6.4 Mutually exclusive and overlapping labels

Some taxonomies require one label at a time. Others permit overlapping labels.

For example, walking and talking may occur simultaneously. If the project permits multi-label annotation, both may occupy the same time interval.

Do not force simultaneous activities into one label unless the taxonomy explicitly defines a combined class.

## 7. Finding action boundaries

Boundary placement is one of the most important and difficult parts of temporal annotation.

### 7.1 Start boundary (onset)

The start boundary marks the earliest point at which the action meets the project's definition.

Possible cues:
- First visible movement.
- First contact with an object.
- A change from a resting state.
- A clearly observable event trigger.
- The first frame that meets a defined action criterion.

The correct cue depends on the label definition.

### 7.2 End boundary (offset)

The end boundary marks the point at which the action no longer meets its definition.

Possible cues:
- Movement stops.
- The object reaches a defined final state.
- Contact ends.
- The action transitions into another action.
- The target condition ceases.

### 7.3 Boundary conventions

A project should specify:
- Whether intervals are inclusive or half-open.
- Whether timestamps refer to frame starts, frame centres or another convention.
- Whether boundaries are rounded to frames or stored at finer precision.
- The maximum permitted boundary deviation.
- How uncertain boundaries are recorded.

A common data convention is a half-open interval: start is included and end is excluded. This helps adjacent segments meet without double-counting a boundary. It is not universal; follow the project's format.

### 7.4 Frame-based boundaries

If video frame rate is constant, frame indices can be converted to approximate time.

For frame index \(f\) and frame rate \(r\):

\[
t = \frac{f}{r}
\]

For example, at 25 frames per second, frame 100 begins at approximately 4 seconds when indexing starts at zero.

Variable-frame-rate video requires care: frame index divided by a nominal frame rate may not produce the correct presentation timestamp. Use the media's actual timestamps when available.

### 7.5 Boundary uncertainty

Some actions have gradual or visually ambiguous beginnings and endings.

Do not invent precision. Use the project's uncertainty or review convention, and document the evidence that makes a boundary difficult.

## 8. Segmentation strategies

### 8.1 Continuous segmentation

The annotator reviews the entire clip and identifies all relevant intervals.

Useful when:
- Every target action must be labelled.
- The clip is short enough to review carefully.
- Temporal coverage is important.

### 8.2 Query-based temporal localization

The annotator searches for a specified action and records where it occurs.

Example: Find every interval in which a vehicle stops.

This may reduce unnecessary labels, but annotators must still inspect the full permitted time range to avoid missing instances.

### 8.3 Fixed-window segmentation

The clip is divided into fixed-duration windows, such as two-second intervals.

This can support clip classification or model input preparation. However, fixed windows may split actions at arbitrary points. A window boundary is not necessarily a natural action boundary.

### 8.4 Event-based segmentation

Segments are created around meaningful events or actions, with boundaries determined by the operational definition.

This is appropriate when the task needs interpretable action intervals.

### 8.5 Keyframe-assisted segmentation

An annotator may inspect selected frames, then review nearby frames to refine start and end boundaries.

Keyframes can accelerate navigation, but sparse inspection can miss short actions. Always follow the required review density.

## 9. Repeated, interrupted and overlapping actions

### 9.1 Repeated actions

A person may clap three times or a machine may complete several cycles.

The guideline must define whether to:
- Create one segment for the entire repeated sequence.
- Create a separate segment for each repetition.
- Annotate both a parent activity and child actions.

Example:

~~~text
clap: 1.0–1.3
clap: 1.6–1.9
clap: 2.2–2.5
~~~

A different project might label the entire sequence as clapping_sequence.

### 9.2 Interrupted actions

An action may stop and resume.

For example, a person begins sweeping, pauses to move an object, then resumes sweeping.

Depending on the task, this may be:
- One continuous activity with a pause.
- Two separate action segments.
- One parent activity containing several child actions.

Do not bridge a long interruption simply to create a visually tidy segment.

### 9.3 Overlapping actions

Several actions can occur at once:
- One person walks while talking.
- A machine rotates while a light flashes.
- One object falls while another object moves.

The schema should support overlapping intervals if the task requires them.

### 9.4 Simultaneous actors

Two actors may perform the same or different actions at the same time.

Use actor or track references to distinguish instances where required. Avoid assigning an action to an actor if the visual evidence does not support that attribution.

### 9.5 Background activity

A clip may contain incidental activity outside the main event. The task must say whether to annotate all visible actions, only target classes, or only the primary activity.

Annotators should not silently change the scope based on what seems interesting.

## 10. Action versus intent: evidence discipline

Video annotation should describe observable evidence, not speculate about an actor's thoughts or motives.

Compare:

| Observable label | Unsupported interpretation |
|---|---|
| person_runs | person_is_late |
| person_points_at_object | person_accuses_someone |
| vehicle_stops | driver_is_afraid |
| person_picks_up_bag | person_plans_to_leave |
| person_waves | person_is_happy |

A task may define a higher-level social or semantic label, but it must provide evidence criteria and appropriate safeguards. Annotators should not infer intention from a single movement.

## 11. Linking actions to object tracks

Lessons 02 and 03 introduced frame detections and track identities. Action annotations may reference those tracks when an action is attributable to a visible instance.

### 11.1 Separate identifiers

Use different identifiers for:
- Video.
- Action segment.
- Object detection.
- Object track.
- Actor or entity, if defined by the task.

For example, SEG-001 identifies an action interval, while TRACK-003 identifies an object track.

### 11.2 Actor references

A segment may include an actor reference:

~~~json
{
  "segment_id": "SEG-001",
  "video_id": "VID-SYN-001",
  "label": "opens_door",
  "start_seconds": 1.2,
  "end_seconds": 2.4,
  "actor_track_id": "TRACK-003"
}
~~~

This is a synthetic example. It assumes the task defines video-local track IDs and the action can be attributed to that track.

### 11.3 Object references

Some actions involve a separate object:
- Picks up a cup.
- Pushes a cart.
- Opens a drawer.

A richer schema may include target_track_id or an object reference. Do not confuse the actor with the object being acted upon.

### 11.4 Unknown or ambiguous actor

If an action is visible but the actor cannot be reliably attributed, use the project's unknown or null convention. Do not guess based on proximity alone.

## 12. Worked example: a synthetic action timeline

### 12.1 Scenario

A synthetic eight-second clip shows an anonymous figure and a cup on a table.

The project requires segment-level action labels. It permits overlapping labels and links the actor to a video-local track ID.

### 12.2 Annotation table

| Segment | Label | Start (s) | End (s) | Actor | Notes |
|---|---|---:|---:|---|---|
| SEG-001 | approaches_table | 0.8 | 2.0 | TRACK-001 | Moves toward table |
| SEG-002 | reaches_for_cup | 2.1 | 2.6 | TRACK-001 | Hand moves toward cup |
| SEG-003 | picks_up_cup | 2.6 | 3.1 | TRACK-001 | Cup leaves table surface |
| SEG-004 | drinks_from_cup | 3.2 | 4.5 | TRACK-001 | Cup held at mouth area |
| SEG-005 | places_cup_down | 4.7 | 5.2 | TRACK-001 | Cup contacts table |
| SEG-006 | walks_away | 5.5 | 7.2 | TRACK-001 | Moves away from table |

These intervals are illustrative rather than universal boundary instructions. The project's definitions determine whether reaches_for_cup and picks_up_cup are separate labels and exactly where their boundaries fall.

### 12.3 Example JSON

~~~json
{
  "video_id": "VID-SYN-001",
  "time_unit": "seconds",
  "interval_convention": "start_inclusive_end_exclusive",
  "segments": [
    {
      "segment_id": "SEG-003",
      "label": "picks_up_cup",
      "start": 2.6,
      "end": 3.1,
      "actor_track_id": "TRACK-001",
      "target_object": "cup",
      "boundary_confidence": "high"
    },
    {
      "segment_id": "SEG-004",
      "label": "drinks_from_cup",
      "start": 3.2,
      "end": 4.5,
      "actor_track_id": "TRACK-001",
      "target_object": "cup",
      "boundary_confidence": "medium"
    }
  ]
}
~~~

A production schema should use a controlled confidence vocabulary or numeric definition, and should define whether target_object is a class label, track reference or other entity. Do not mix these meanings.

## 13. Temporal annotation formats

### 13.1 Common representations

Action annotations may be stored in:
- JSON or JSONL.
- CSV or TSV.
- Platform-specific task exports.
- Video annotation formats with frame or timestamp references.
- Model-specific temporal action datasets.

The format should preserve the action label, interval, video reference, optional actor/object references and provenance.

### 13.2 Seconds versus frame indices

Seconds are convenient for human interpretation and cross-frame-rate use. Frame indices are useful for frame-accurate annotation.

A robust schema may store both, provided they are consistent with the media timestamps.

### 13.3 Interval validation

For a segment with start s, end e and video duration D, common checks include:

\[
0 \le s < e \le D
\]

Other project-specific checks may include:
- Segment IDs are unique.
- Labels exist in the taxonomy.
- Referenced videos and tracks exist.
- Intervals use the declared time unit.
- Overlaps follow the task policy.
- Segments are sorted or sortable by start time.
- Frame references map to valid media frames.
- Confidence and uncertainty fields use approved values.

### 13.4 Boundary precision and tolerance

A boundary may be accepted within a defined tolerance, such as a specified number of frames or milliseconds. The tolerance should reflect the task's difficulty and purpose.

Do not claim millisecond accuracy when the source video or annotation workflow only supports frame-level precision.

## 14. Quality assurance and adjudication

Temporal QA examines both the label and the interval.

### 14.1 Label checks

- Does the action match the taxonomy?
- Does it satisfy the operational definition?
- Is the label too broad or too specific?
- Is it an action, state or event?
- Is the actor attribution supported?
- Has intent been inferred without evidence?

### 14.2 Boundary checks

- Is the start boundary consistent with the onset rule?
- Is the end boundary consistent with the offset rule?
- Are short actions missed?
- Are pauses and interruptions handled consistently?
- Are overlapping intervals allowed?
- Is the timestamp precision justified?

### 14.3 Coverage checks

- Were all in-scope actions reviewed?
- Were repeated events counted consistently?
- Were relevant background actions included or excluded according to policy?
- Did the annotator review enough frames to locate brief events?
- Are scene cuts being confused with action boundaries?

### 14.4 Adjudication

When annotators disagree, record:
- Video and segment reference.
- Candidate labels and boundaries.
- Relevant operational definition.
- Evidence at and around the disputed boundary.
- Final decision and rationale.
- Guideline version.
- Whether the guideline requires clarification.

A disagreement that recurs across annotators is often a sign that the guideline needs improvement.

## 15. Evaluation concepts

Evaluation depends on whether a task measures classification, temporal localization or both.

### 15.1 Classification accuracy

For clip-level action classification, accuracy may measure the proportion of clips assigned the correct label. Other metrics such as precision, recall and F1 may be more informative for imbalanced classes.

### 15.2 Temporal Intersection over Union

Temporal Intersection over Union (tIoU) compares a predicted interval with a reference interval:

\[
tIoU = \frac{\text{duration of temporal intersection}}{\text{duration of temporal union}}
\]

For example, a prediction that overlaps most of the reference interval receives a higher tIoU than one that overlaps only a small portion.

A benchmark may accept a prediction only if tIoU exceeds a specified threshold.

### 15.3 Boundary error

Start-boundary error and end-boundary error can be measured separately:

\[
E_{start} = |s_p - s_g|
\]

\[
E_{end} = |e_p - e_g|
\]

Where p denotes the prediction and g the ground truth.

The unit may be seconds, milliseconds or frames. Always state it.

### 15.4 Segment-level precision and recall

These measure whether predicted action segments match reference segments under the benchmark's label and temporal matching rules.

False positive segments, missed segments and incorrect labels affect results.

### 15.5 Mean Average Precision (mAP)

Temporal action detection benchmarks may use average precision across classes and one or more temporal overlap thresholds. The exact calculation depends on the benchmark protocol.

Do not compare mAP values from different datasets or evaluation settings without checking their definitions.

### 15.6 Human agreement

Annotator agreement can be evaluated through:
- Label agreement.
- Boundary deviation.
- Segment matching.
- Agreement on actor attribution.
- Adjudication rate.

A single agreement score may hide whether disagreement comes from label interpretation or boundary placement. Track these error types separately where possible.

## 16. Common errors and prevention

| Error | Consequence | Prevention |
|---|---|---|
| Using a label without an operational definition | Inconsistent classes | Maintain a controlled taxonomy |
| Starting an action too early | Incorrect temporal extent | Apply the onset rule |
| Ending an action too late | Inflated duration | Apply the offset rule |
| Treating a state as an action | Semantic confusion | Separate action and state labels |
| Splitting every frame into a new segment | Fragmented annotations | Follow the unit and continuity policy |
| Merging repeated actions incorrectly | Lost event boundaries | Define repetition handling |
| Ignoring overlapping actions | Incomplete representation | Use a multi-label schema where required |
| Confusing shot cuts with action boundaries | False segmentation | Review semantic continuity |
| Guessing actor identity | Incorrect attribution | Use track evidence or unknown |
| Inferring intent | Unsupported labels | Describe observable behaviour |
| Using frame/rate conversion on variable-frame-rate media | Timestamp drift | Use actual presentation timestamps |
| Reporting unjustified precision | Misleading data | Match precision to source and policy |

## 17. Practical labs

These activities are intended for future GeekHub Skills Lab practice. Use synthetic scenarios, purpose-created clips or properly licensed video.

### Lab 1 — Build an action taxonomy

Create a small taxonomy with at least three parent categories and nine specific action labels.

For each label, write:
- Definition.
- Inclusion criteria.
- Exclusion criteria.
- One positive example.
- One difficult counterexample.

**Deliverable:** A versioned action taxonomy and annotation guideline.

### Lab 2 — Locate action boundaries

Create or use a short synthetic sequence containing three visible actions.

Annotate start and end times using the project's stated convention. Record the visual cue used for each boundary.

**Deliverable:** A segment table with boundary rationales.

### Lab 3 — Repeated and interrupted actions

Design a sequence with repeated claps or taps and another action interrupted by a pause.

Produce two alternative segmentations:
1. One segment per repetition/action.
2. A parent activity with child action segments.

Explain which representation is correct for each hypothetical task definition.

**Deliverable:** Two segmentation outputs and a comparison note.

### Lab 4 — Overlapping actions and actors

Create a synthetic timeline in which two anonymous actors perform overlapping actions.

Use distinct segment IDs and actor track references. Include an example where attribution is uncertain and should remain unknown.

**Deliverable:** An overlapping action timeline and structured records.

### Lab 5 — Validate temporal annotations

Create a synthetic JSON file containing:
- A negative start time.
- An end time earlier than its start.
- A segment beyond video duration.
- An unknown action label.
- A missing track reference.
- Two overlapping segments where overlap is prohibited by the hypothetical policy.
- One valid overlapping pair where overlap is permitted.

Write validation checks and classify each issue.

**Deliverable:** A validation report separating structural, temporal and semantic errors.

### Lab 6 — Integrated action annotation mini-project

Create a synthetic clip description or use a properly licensed short clip. Annotate at least six action segments, including:
- One repeated action.
- One action linked to an object.
- One overlapping activity.
- One ambiguous boundary.
- One actor-track reference.
- One uncertainty or review case.

Produce a taxonomy reference, segment JSON, boundary rationale and QA summary.

**Deliverable:** A compact temporal action dataset and handoff note.

## 18. Knowledge check

**1. What is temporal segmentation?**

Suggested answer: Dividing a video timeline into meaningful intervals according to the requirements of a defined task.

**2. How does action annotation differ from object tracking?**

Suggested answer: Action annotation describes what happens during an interval. Object tracking links observations of the same object instance across frames.

**3. What is an operational definition?**

Suggested answer: A precise rule describing what a label means, when to include or exclude it, and how to determine its boundaries.

**4. What is the difference between an action and a state?**

Suggested answer: An action describes a behaviour or change, while a state describes a condition that persists over time, such as a door being open.

**5. Why must onset and offset rules be documented?**

Suggested answer: They reduce inconsistent boundary placement and make annotations reproducible and evaluable.

**6. Does every camera cut create a new action segment?**

Suggested answer: No. An action may continue across a cut. Shot boundaries and semantic action boundaries are different concepts.

**7. How should simultaneous actions be represented when both are in scope?**

Suggested answer: As separate overlapping segments or another representation explicitly supported by the schema and policy.

**8. Should an annotator label a person as intending to leave because they pick up a bag?**

Suggested answer: No. Picking up a bag is observable; intention to leave is an inference unless a task provides explicit evidence criteria.

**9. What is temporal IoU?**

Suggested answer: The duration of overlap between predicted and reference intervals divided by the duration of their union.

**10. Why is frame index divided by nominal frame rate sometimes inaccurate?**

Suggested answer: Variable-frame-rate video may have non-uniform presentation timestamps. Actual media timestamps should be used.

**11. Why should action segment IDs be separate from track IDs?**

Suggested answer: They identify different entities: a segment is a temporal annotation record, while a track represents an object's identity across observations.

**12. What should an annotator do when an action is visible but its actor cannot be reliably identified?**

Suggested answer: Use the project's unknown or null convention and document or escalate the uncertainty rather than guessing.

## 19. Completion checklist

- [ ] I can explain temporal segmentation and action annotation.
- [ ] I can distinguish actions, activities, events, states, shots and scenes.
- [ ] I understand clip-, segment-, frame- and instance-level annotation.
- [ ] I can use a controlled taxonomy and operational definitions.
- [ ] I can apply onset and offset rules.
- [ ] I can annotate repeated, interrupted and overlapping actions.
- [ ] I can distinguish observable behaviour from inferred intent.
- [ ] I can link an action segment to a track when evidence and schema support it.
- [ ] I can validate timestamps, intervals, labels and references.
- [ ] I understand tIoU, boundary error and segment-level evaluation.
- [ ] I can perform temporal QA and document adjudication.
- [ ] I can prepare a structured action annotation handoff.

## 20. Completion criteria

The learner has completed this lesson when they can:
- Create or apply a versioned action taxonomy.
- Explain the annotation unit required by a task.
- Locate action boundaries using explicit operational rules.
- Represent overlapping and repeated actions consistently.
- Avoid unsupported interpretation of intent.
- Link actions to object tracks only when justified.
- Validate temporal intervals and references.
- Explain basic temporal localization metrics.
- Identify semantic, boundary and coverage errors.
- Produce a reviewable action annotation dataset.

## 21. Further reading and reference points

Consult current official documentation and the exact dataset or benchmark protocol:

- **ActivityNet:** Research and benchmark resources for activity understanding and temporal action localization.
- **THUMOS:** Research resources on action recognition and temporal localization.
- **Charades:** A video activity dataset with multi-label activity annotations.
- **AVA:** Resources for spatiotemporal action detection and person-centric action labels.
- **Temporal action localization research:** Methods for locating action intervals within untrimmed video.
- **Your annotation platform documentation:** Current timeline, segment, overlap, actor-reference and export features.
- **Your project's action guideline:** The authoritative source for label definitions, boundary conventions and permitted overlaps.

Dataset taxonomies and evaluation protocols differ. Review the original documentation before adapting labels or comparing results.

## 22. Looking ahead

We have now connected object tracking with temporal action understanding. We can describe not only which object appears across frames, but also which observable actions occur and when.

The next lesson will explore **Object Interactions, Events and Scene Relationships**: how to annotate relationships between entities, interactions that unfold over time, and events involving multiple objects.

Remember:

**A useful action annotation says what happened, where it belongs on the timeline, and what visible evidence supports the label.**

**End of Module 06, Lesson 04.**
