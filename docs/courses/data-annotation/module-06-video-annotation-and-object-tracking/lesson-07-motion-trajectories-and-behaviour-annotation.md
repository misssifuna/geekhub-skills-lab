# Module 06 · Lesson 07: Motion, Trajectories and Behaviour Annotation

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 06 — Video Annotation and Object Tracking  
**Lesson:** 07  
**Estimated study time:** 180–240 minutes  
**Prerequisites:** Module 06, Lessons 01–06; basic coordinate geometry is recommended  
**Practice data:** Synthetic scenarios, purpose-created clips or properly licensed video only

## 1. Purpose

Video records change. Objects move through space, people change direction, vehicles accelerate or stop, and animals follow paths through an environment. To train AI systems to understand these patterns, annotation may need to describe not only where an object appears in each frame, but **how it moves over time**.

This lesson introduces motion annotation, trajectory representation and behaviour annotation. You will learn how to describe an object's path, derive basic movement measurements, annotate motion phases and patterns, and distinguish observable movement from unsupported interpretations of intent or mental state.

A trajectory connects spatial observations across time. It can be represented by points, track observations, line segments or a smoothed path, depending on the project. Behaviour annotation adds a higher-level description of a sequence, such as approaching, turning, stopping, following or moving away.

The lesson builds on previous work:
- Lesson 03 established object tracking and identity continuity.
- Lesson 04 covered temporal action intervals.
- Lesson 05 covered interactions and events.
- Lesson 06 covered masks and spatiotemporal segmentation.
- This lesson focuses on movement patterns, trajectories and evidence-based behaviour labels.

A crucial distinction: motion is observable; intention is not automatically observable. A person moving toward a door can be annotated as approaching the door. The annotator should not automatically claim that the person intends to leave.

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Explain motion annotation and trajectory representation.
2. Distinguish object tracking, trajectories, actions and behaviour labels.
3. Represent a trajectory using timestamped spatial observations.
4. Interpret image-plane coordinates and their limitations.
5. Calculate basic displacement, distance, speed and direction.
6. Identify motion phases such as starting, moving, turning and stopping.
7. Annotate movement patterns using operational definitions.
8. Handle camera motion, perspective, occlusion and missing observations.
9. Distinguish object motion from apparent motion caused by camera movement.
10. Link behaviour annotations to tracks, events and temporal intervals.
11. Validate trajectory data and explain common motion-quality measures.
12. Avoid unsupported conclusions about intent, emotion or identity.

## 3. What is motion annotation?

Motion annotation describes how an object or entity changes position, orientation, speed or movement state over time.

Examples:
- A car moves from left to right.
- A person approaches a doorway.
- A ball rolls and then stops.
- A cyclist turns around a corner.
- A bird flies upward and changes direction.
- A vehicle reverses into a parking space.

Motion labels can be simple or detailed. One project may need only a direction label; another may require timestamped positions, velocity estimates, acceleration, heading and movement phases.

### 3.1 Motion versus tracking

Tracking asks: **Which observations belong to the same object?**

Motion annotation asks: **How does that object move?**

A tracker may provide a sequence of bounding boxes or object centres. Motion annotation interprets those observations as a path or movement pattern.

A stable track does not automatically guarantee a correct trajectory. The track may contain noisy positions, identity switches or missed detections. Trajectory quality depends on the underlying observations and the coordinate system.

### 3.2 Motion versus action

An action label describes an activity, such as walking, kicking or opening a door. Motion describes the spatial change associated with an entity.

For example:
- Action: walks.
- Motion: moves approximately 4 metres along a curved path.
- Behaviour pattern: approaches a doorway and stops.

These records may be linked, but they represent different annotation dimensions.

### 3.3 Motion versus behaviour

A behaviour label groups observations into a meaningful pattern under a defined taxonomy. Examples include:
- approaching
- departing
- following
- circling
- stopping
- waiting
- crossing
- reversing

Behaviour labels must have operational definitions. “Approaching” might mean that the distance to a defined target decreases over a minimum duration. “Waiting” may require low movement over a defined interval and should not be interpreted as a mental state.

## 4. Trajectories and coordinate systems

A trajectory is an ordered sequence of spatial observations associated with an entity over time.

A simple 2D trajectory can be represented as:

\[
T = \{(x_1,y_1,t_1),(x_2,y_2,t_2),\ldots,(x_n,y_n,t_n)\}
\]

Where:
- x and y are spatial coordinates.
- t is the timestamp.
- observations are ordered by time.

The chosen point might be the object's centre, bottom-centre, a keypoint or another project-defined reference point. The convention must remain consistent.

### 4.1 Image-plane coordinates

In a standard video frame:
- x usually increases from left to right.
- y usually increases from top to bottom.
- coordinates are measured in pixels unless otherwise specified.

An object's image-plane path is not necessarily its real-world path. Perspective, camera angle and depth can make equal physical movements appear different in pixel space.

### 4.2 Normalised coordinates

Normalised coordinates express positions relative to frame dimensions:

\[
x_n = \frac{x}{W}, \qquad y_n = \frac{y}{H}
\]

Where W is frame width and H is frame height.

This can make positions comparable across different image sizes, but normalisation does not correct for perspective or camera calibration.

### 4.3 World coordinates

Some applications use calibrated coordinates in a real-world reference system, such as metres on a floor plane. This may require:
- Camera calibration.
- A known reference plane.
- Homography or another mapping.
- Sensor fusion or depth information.

Do not convert pixel movement into metres using an arbitrary scale. A valid mapping and its assumptions must be documented.

### 4.4 Reference points

The reference point should suit the object and task:
- Bounding-box centre for general position.
- Bottom-centre for objects resting on a ground plane.
- Wheel centre for a wheel-motion task.
- Head or torso keypoint for selected human movement tasks.
- Centroid of a segmentation mask for shape-based tracking.

Different reference points produce different trajectories. Do not mix them within a dataset without an explicit conversion or field distinction.

## 5. Basic movement measurements

The following calculations are useful when the coordinate system and timestamps are reliable.

### 5.1 Displacement

Displacement is the difference between final and initial position:

\[
\Delta x = x_2-x_1,\qquad \Delta y=y_2-y_1
\]

For 2D coordinates, displacement magnitude is:

\[
d = \sqrt{(\Delta x)^2+(\Delta y)^2}
\]

Displacement describes the net change in position, not the total path travelled.

### 5.2 Distance travelled

Distance travelled is the sum of distances between consecutive observations:

\[
D = \sum_{i=1}^{n-1}
\sqrt{(x_{i+1}-x_i)^2+(y_{i+1}-y_i)^2}
\]

For a curved path, total distance may be much larger than the displacement magnitude.

### 5.3 Average speed

Average speed is total distance divided by elapsed time:

\[
v_{\text{avg}} = \frac{D}{t_n-t_1}
\]

If pixel coordinates are used, the result is pixels per second, not metres per second.

### 5.4 Average velocity

Average velocity uses displacement rather than total distance:

\[
\vec{v}_{\text{avg}} =
\left(\frac{\Delta x}{\Delta t},
\frac{\Delta y}{\Delta t}\right)
\]

Velocity has both magnitude and direction. A person may walk around a table, covering a long distance while ending near the starting point; average velocity may therefore be small.

### 5.5 Acceleration

Acceleration describes the rate of change of velocity:

\[
\vec{a}_{\text{avg}} = \frac{\vec{v}_2-\vec{v}_1}{\Delta t}
\]

Differentiating noisy frame positions can amplify measurement noise. Smooth or estimate motion only under a documented procedure, and preserve raw observations where required.

### 5.6 Direction and heading

Direction describes the orientation of movement along a path. Heading may describe the orientation of the object itself.

They are not always the same:
- A car can reverse while its front points in the opposite direction of travel.
- A person can walk sideways.
- A ball can change direction after a collision.

Define whether a field represents path direction, object orientation or both.

## 6. Worked calculation

Consider a synthetic object with centre coordinates:
- At 0 seconds: (10, 20)
- At 1 second: (13, 24)
- At 2 seconds: (16, 28)

The distance between consecutive observations is:

\[
d_1 = \sqrt{(13-10)^2+(24-20)^2}=5
\]

\[
d_2 = \sqrt{(16-13)^2+(28-24)^2}=5
\]

Total distance is 10 pixels. Elapsed time is 2 seconds.

\[
v_{\text{avg}} = \frac{10}{2}=5 \text{ pixels/second}
\]

Displacement is from (10,20) to (16,28):

\[
d = \sqrt{6^2+8^2}=10 \text{ pixels}
\]

In this straight-line example, path distance equals displacement magnitude. If the object had turned or followed a curved path, total distance could be greater.

These calculations are valid only within the coordinate space used. They do not establish real-world speed unless the video has a valid spatial calibration.

## 7. Movement phases and states

A movement sequence can be divided into phases. The project must define how each phase begins and ends.

Common states include:

- **stationary:** position remains within a defined tolerance.
- **starting:** transition from stationary or near-stationary to movement.
- **moving:** displacement exceeds a threshold over a defined interval.
- **accelerating:** speed increases according to a defined measurement method.
- **decelerating:** speed decreases.
- **turning:** movement direction changes beyond a specified threshold.
- **stopping:** transition from movement to stationary.
- **reversing:** movement proceeds opposite to a defined forward orientation.
- **unknown:** evidence is insufficient to assign a reliable state.

Thresholds should account for object size, frame rate, camera resolution and tracking noise. A two-pixel change may be meaningful for a small, high-resolution object but insignificant for a large object in a noisy low-resolution recording.

### 7.1 Stationary versus not detected

An object with no position observation is not necessarily stationary. It may be occluded, outside the frame or missed by the detector.

Use distinct states for:
- stationary and visible;
- partially occluded;
- fully occluded;
- outside frame;
- not detected or unknown, where supported.

## 8. Motion patterns and behaviour taxonomy

A behaviour taxonomy should be specific enough to support consistent decisions but not so detailed that annotators must guess.

### 8.1 Approaching and departing

Approaching means the distance between an entity and a defined target decreases over the specified interval. Departing means it increases.

The target must be identified or defined. A person moving across the frame is not automatically approaching the camera.

### 8.2 Following

Following describes sustained movement by one entity in relation to another. A project may define:
- follower and followed entity;
- minimum duration;
- distance or proximity conditions;
- direction or path similarity;
- allowable interruptions.

Two people moving in the same direction are not necessarily following one another. The label should be supported by the task's operational criteria.

### 8.3 Crossing

Crossing may describe movement across a defined line, region or path. The reference geometry must be clear.

Examples:
- pedestrian crosses a marked road region;
- vehicle crosses a virtual boundary;
- object passes through a doorway.

### 8.4 Circling and looping

Circling describes movement around a reference point or entity. Looping may describe a repeated path. The taxonomy should define how much of a turn or path repetition is required.

### 8.5 Waiting and pausing

A pause is a measurable interruption in movement. Waiting is a higher-level label that may imply context. Prefer stationary or paused unless the project defines observable conditions for waiting.

### 8.6 Group movement

A group may move together, separate or converge. Annotate individual tracks and group-level behaviour separately if the schema supports both. Do not assume that proximity alone establishes group membership.

## 9. Object motion versus camera motion

A video records relative image motion. An object can appear to move because the camera moves, even when the object is stationary in the environment.

### 9.1 Common camera movements

- **pan:** camera rotates horizontally.
- **tilt:** camera rotates vertically.
- **zoom:** field of view changes.
- **dolly or translation:** camera position changes.
- **handheld movement:** unsteady camera motion.
- **static camera:** camera remains approximately fixed.

Camera movement can affect every object's image-plane trajectory.

### 9.2 Global and local motion

Global motion is movement shared across much of the frame, often caused by camera movement. Local motion is movement specific to an object relative to the surrounding scene.

A project may:
- annotate image-plane trajectories only;
- estimate and compensate for camera motion;
- use calibrated world coordinates;
- record camera motion as separate metadata.

Never silently subtract estimated camera motion from a trajectory. The coordinate system and transformation must be documented.

### 9.3 Parallax and perspective

When a camera translates, nearby and distant objects may appear to move by different amounts. A single global shift may not correctly compensate for all scene regions.

For this reason, camera-motion correction requires an appropriate model and quality checks.

## 10. Occlusion, missing observations and trajectory continuity

### 10.1 Short occlusions

An object may disappear behind another object for a few frames. A tracking system may preserve the track identity, but the exact hidden path is not directly observed.

If interpolation is permitted, mark the estimated observations as interpolated or predicted rather than measured. Do not present estimates as direct visual evidence.

### 10.2 Long occlusions

After a long disappearance, re-identification may be uncertain. Follow the track identity policy. If continuity cannot be established, use an unknown or new identity according to the specification.

### 10.3 Out-of-frame movement

An object leaving the image has an observable exit boundary. Its path beyond the image is not visible. Do not extend the trajectory beyond the frame unless the dataset explicitly includes sensor-based or inferred positions.

### 10.4 Noisy detections

Bounding-box centres may jitter even when the object moves smoothly. Review raw observations and distinguish measurement noise from actual motion. If smoothing is used, record the method and preserve raw data when required.

### 10.5 Identity switches

A trajectory that suddenly jumps to another object may indicate an identity switch. A smooth line is not proof of correct identity; verify against frames and track evidence.

## 11. Linking trajectories to tracks, actions and events

Different annotation records answer different questions:
- Track: which observations belong to one object?
- Trajectory: where did that object move over time?
- Action segment: what action occurred during an interval?
- Interaction: how did two or more entities relate?
- Event: what meaningful occurrence involved the participants?
- Behaviour: what defined movement pattern occurred?

A behaviour record can link to one or more track IDs and a time interval. An event may link to several behaviour or action segments. A trajectory can support a behaviour label, but it does not automatically prove the label.

For example, a vehicle's trajectory may show that it slows and stops near a barrier. This supports a motion description. It does not, by itself, establish why the driver stopped.

## 12. Worked example: a vehicle approaches and stops

Consider a synthetic fixed-camera clip. A vehicle is visible for five seconds. Its reference point is the centre of the bounding box.

| Time (s) | x (pixels) | y (pixels) |
|---:|---:|---:|
| 0 | 100 | 300 |
| 1 | 140 | 300 |
| 2 | 180 | 300 |
| 3 | 205 | 300 |
| 4 | 205 | 300 |

The trajectory shows movement to the right followed by no measured position change during the final interval. The project may label:
- moving: 0–3 seconds;
- decelerating: only if the intermediate measurements and policy support it;
- stationary: 3–4 seconds, if the position tolerance and duration threshold are met.

If the target is a marked stop line at x=220, the vehicle's distance to that target decreases. The label approaching_stop_line may be permitted if the taxonomy defines it.

Do not conclude that the driver intended to park or obey a signal unless the annotation task explicitly supports such a label.

### 12.1 Illustrative trajectory JSON

~~~json
{
  "video_id": "SYN-MOTION-022",
  "track_id": "VEH-022",
  "reference_point": "bbox_center",
  "coordinate_space": "source_pixels",
  "observations": [
    {"timestamp": 0.0, "x": 100, "y": 300, "status": "observed"},
    {"timestamp": 1.0, "x": 140, "y": 300, "status": "observed"},
    {"timestamp": 2.0, "x": 180, "y": 300, "status": "observed"},
    {"timestamp": 3.0, "x": 205, "y": 300, "status": "observed"},
    {"timestamp": 4.0, "x": 205, "y": 300, "status": "observed"}
  ],
  "behaviours": [
    {
      "label": "moving",
      "start": 0.0,
      "end": 3.0,
      "track_id": "VEH-022"
    },
    {
      "label": "stationary",
      "start": 3.0,
      "end": 4.0,
      "track_id": "VEH-022"
    }
  ]
}
~~~

This is an illustrative structure. A production schema should specify units, sampling frequency, missing-observation codes, uncertainty fields and whether derived values are stored or calculated.

## 13. Quality assurance and evaluation

Motion annotation quality has several dimensions.

### 13.1 Track and trajectory validity

Check:
- timestamps are ordered;
- coordinates are valid;
- reference points are consistent;
- track IDs exist;
- frame references are valid;
- missing observations are represented correctly;
- interpolated points are distinguished from observed points.

### 13.2 Geometric accuracy

Where reference trajectories are available, common measures include:
- **Average displacement error (ADE):** average distance between predicted and reference positions over a sequence.
- **Final displacement error (FDE):** distance between predicted and reference positions at the final evaluation time.
- **Root mean squared error (RMSE):** penalises larger coordinate errors more strongly.
- **Endpoint error:** distance between predicted and reference endpoint positions.

These metrics require compatible coordinate systems and time alignment.

### 13.3 Behaviour classification

For behaviour labels, common measures include:
- precision;
- recall;
- F1 score;
- confusion matrix;
- class-specific agreement.

A model may correctly classify “moving” but fail to identify the correct interval. Evaluate classification and temporal localization separately where needed.

### 13.4 Temporal boundary quality

Compare predicted and reference start/end times using:
- boundary deviation;
- temporal intersection over union;
- interval precision and recall.

### 13.5 Physical plausibility

Some datasets check whether trajectories contain implausible jumps or impossible accelerations. Such checks are useful flags, not automatic proof of annotation error. A collision, sudden camera cut or unusual movement may create a genuine discontinuity.

Do not reject a trajectory solely because it looks unusual. Inspect the source evidence.

## 14. Common annotation errors

### 14.1 Confusing image movement with real-world movement

A camera pan can make stationary objects appear to move. State the coordinate system and whether camera motion is compensated.

### 14.2 Mixing reference points

Switching from bounding-box centre to bottom-centre changes the trajectory. Use one declared reference point per field.

### 14.3 Treating pixel speed as physical speed

Pixels per second are not metres per second. Physical units require calibration.

### 14.4 Treating missing detections as stops

An absent observation may indicate occlusion, exit or detector failure. Do not label it stationary without evidence.

### 14.5 Over-smoothing

A filter may erase a real turn, stop or collision. Keep raw observations and validate derived trajectories.

### 14.6 Inferring intent

“Moves toward the door” is an observable spatial description. “Plans to leave” is an inference. Use only the labels permitted by the evidence and taxonomy.

### 14.7 Overly broad behaviour labels

“Moving” may be too broad when the task requires turning, crossing or following. Use the most specific supported label.

### 14.8 Inconsistent thresholds

Annotators may disagree about when an object is stationary or turning. The project should define tolerances, durations and examples.

### 14.9 Failing to distinguish heading from direction of travel

A reversing vehicle can travel backward while facing forward. Keep the fields distinct.

### 14.10 Ignoring uncertainty

When coordinates are noisy or the object is partially hidden, preserve uncertainty rather than creating false precision.

## 15. Annotation workflow

1. **Read the specification.** Confirm coordinate space, reference point, sampling rate, behaviour taxonomy and thresholds.
2. **Inspect the video.** Review frame rate, camera movement, scene cuts and visibility.
3. **Confirm track identity.** Ensure the trajectory is associated with the correct object.
4. **Extract or record positions.** Use the required reference point and frame/time convention.
5. **Review observation quality.** Identify noise, gaps, occlusion and identity uncertainty.
6. **Determine camera context.** Record or compensate for camera motion only as specified.
7. **Calculate derived motion.** Compute displacement, distance or speed where required.
8. **Identify motion phases.** Apply operational thresholds consistently.
9. **Assign behaviour labels.** Use visible evidence and the controlled taxonomy.
10. **Link related records.** Connect behaviour intervals to tracks, actions and events.
11. **Validate.** Check time ordering, units, coordinates, IDs and uncertainty.
12. **Review the sequence.** Ensure the labels describe the whole relevant interval without unsupported interpretation.

## 16. Practical labs

All labs should use synthetic scenarios, purpose-created clips or properly licensed video. They are designed for later completion in the GeekHub Skills Lab environment.

### Lab 1 — Build a trajectory

Use a five-frame synthetic sequence showing an object moving diagonally. Record a consistent reference point, frame index and timestamp for each observation. Plot or describe the resulting path.

**Deliverable:** A timestamped trajectory table and a short explanation of the coordinate convention.

### Lab 2 — Calculate movement measurements

Given a sequence of at least five 2D points with timestamps:
- calculate consecutive distances;
- calculate total distance;
- calculate displacement;
- calculate average speed;
- explain why pixel speed is not physical speed.

**Deliverable:** A calculation sheet with units and assumptions.

### Lab 3 — Identify movement phases

Review a synthetic clip or storyboard showing an object starting, moving, turning and stopping. Mark the boundaries for each phase under a stated threshold policy.

**Deliverable:** A motion-state timeline with operational definitions.

### Lab 4 — Separate camera and object motion

Review a synthetic scene where the camera pans while one object moves independently. Identify global visual movement and local object movement. Explain what additional information would be required to estimate world motion.

**Deliverable:** A camera-motion review and a coordinate-system statement.

### Lab 5 — Annotate behaviour without inferring intent

Review examples of approaching, departing, following, crossing, pausing and circling. Assign labels only when the defined criteria are met. Rewrite unsupported intent statements as observable descriptions.

**Deliverable:** A behaviour annotation table with evidence notes.

### Lab 6 — Trajectory quality audit

Inspect a synthetic trajectory containing:
- out-of-order timestamps;
- a coordinate outside frame bounds;
- a missing track reference;
- an unmarked interpolated point;
- a sudden jump caused by an identity switch;
- an unsupported “waiting” label.

Identify each defect and propose a correction or uncertainty flag.

**Deliverable:** A trajectory QA report.

## 17. Knowledge check

Answer these questions before consulting the answer key.

1. What is a trajectory?
2. How does tracking differ from motion annotation?
3. What is the difference between distance travelled and displacement?
4. Why is pixel speed not automatically real-world speed?
5. Why should a reference point be consistent?
6. How can camera motion affect an object's image-plane trajectory?
7. Is an object with no detection necessarily stationary?
8. What is the difference between heading and direction of travel?
9. What evidence might support an approaching label?
10. Why should interpolated positions be distinguished from observed positions?
11. Name two metrics that can evaluate trajectory prediction.
12. Why should unusual movement not be automatically rejected as impossible?

### Answer key

1. A trajectory is an ordered sequence of spatial observations associated with an entity over time.
2. Tracking associates observations with an object identity; motion annotation describes how that object changes position or movement state.
3. Distance is the total path length; displacement is the net change from initial to final position.
4. Pixel units depend on image scale, perspective and camera geometry; physical units require valid calibration.
5. Different reference points produce different coordinate paths and cannot be mixed without an explicit conversion.
6. Camera movement can shift many objects in the frame, creating apparent motion unrelated to their movement in the environment.
7. No. It may be occluded, outside the frame or missed by the detector.
8. Heading is the object's orientation; direction of travel is the direction its position changes.
9. A decreasing distance to a defined target over the policy's required interval may support approaching.
10. Interpolated values are estimates, not direct visual observations, and should not be represented as measured evidence.
11. Average displacement error and final displacement error are examples; RMSE is another.
12. A genuine collision, camera cut or unusual event may produce abrupt movement; source evidence must be inspected.

## 18. Completion checklist

Before marking this lesson complete, confirm that you can:

- [ ] Explain tracking, trajectory, motion, action and behaviour.
- [ ] Create a timestamped trajectory with a consistent reference point.
- [ ] Distinguish image-plane and world coordinates.
- [ ] Calculate displacement, distance and average speed.
- [ ] Explain heading versus direction of travel.
- [ ] Identify movement phases under a defined policy.
- [ ] Apply behaviour labels using observable criteria.
- [ ] Distinguish camera motion from local object motion.
- [ ] Handle occlusion, missing observations and identity uncertainty.
- [ ] Validate units, timestamps, coordinates and track references.
- [ ] Explain basic trajectory and behaviour evaluation metrics.
- [ ] Avoid unsupported claims about intent or mental state.

## 19. Completion criteria

The lesson is complete when the learner can produce a small motion-annotation package for a synthetic video, including:
- One stable track ID.
- At least five ordered, timestamped position observations.
- A declared coordinate space and reference point.
- Correct displacement and distance calculations.
- At least two movement phases or behaviour intervals.
- A documented treatment of one missing or uncertain observation.
- A QA report identifying at least two possible trajectory defects.
- No unsupported interpretation of intent.

## 20. Further reading and reference topics

Consult current official documentation and research literature for:
- Multi-object tracking and trajectory estimation.
- Motion models and state estimation.
- Optical flow and camera-motion estimation.
- Coordinate geometry and camera calibration.
- Trajectory prediction and evaluation.
- Behaviour recognition and temporal localization.
- Average displacement error, final displacement error and RMSE.
- Annotation uncertainty, provenance and responsible video data practices.

Verify units, coordinate conventions, calibration assumptions and metric definitions before comparing trajectory datasets. A metric calculated in pixels cannot be compared directly with one calculated in metres.

---

**End of Module 06, Lesson 07.**

**Next lesson:** Module 06, Lesson 08 — Video Annotation Quality Assurance and Adjudication.
