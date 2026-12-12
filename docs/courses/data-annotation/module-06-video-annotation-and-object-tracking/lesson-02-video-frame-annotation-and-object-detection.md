# Module 06 · Lesson 02: Video Frame Annotation and Object Detection

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 06 — Video Annotation and Object Tracking  
**Lesson:** 02  
**Estimated study time:** 150–210 minutes  
**Prerequisites:** Module 06, Lesson 01; Module 04, Lessons 01–03 are recommended  
**Practice data:** Synthetic frame descriptions and properly licensed video only

## 1. Purpose

In the previous lesson, we explored video as a time-ordered sequence of frames. We examined frame rates, timestamps, video structure, temporal continuity and the different kinds of annotation tasks that video can support.

Now we begin annotating what appears inside those frames.

**Object detection** is the task of identifying instances of target classes in an image or video frame and locating them spatially. A detection commonly contains a class label and a bounding box, with optional attributes such as visibility, truncation or an annotation confidence value.

In video, object detection is performed on selected frames or on every frame required by the task. Each frame is a separate observation. Linking detections of the same object across frames is a related but distinct task: multi-object tracking. We will build toward tracking later in this module.

This lesson focuses on making reliable frame-level detections, selecting the correct annotation unit, drawing accurate boxes, applying class taxonomies, handling difficult visual evidence and validating the results.

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Explain the relationship between video frame sampling and frame-level object detection.
2. Distinguish object detection from image classification, object tracking and action recognition.
3. Identify the target object classes defined by an annotation taxonomy.
4. Apply a consistent frame-selection and annotation policy.
5. Draw bounding boxes using a defined coordinate convention.
6. Handle partially visible, truncated, overlapping, small and blurred objects.
7. Distinguish an object instance from an object category.
8. Apply visibility, truncation and ignore-region rules where required.
9. Understand confidence scores and annotator uncertainty without confusing them.
10. Perform basic spatial, temporal and schema validation on frame detections.

## 3. Object detection in a video workflow

### 3.1 What is a detection?

A detection is a structured claim that a target object instance is present in a particular image or frame and occupies a defined region.

A basic detection contains:
- Frame or image reference.
- Object class.
- Bounding-box coordinates.
- Optional object instance or track reference.
- Optional attributes.
- Optional confidence or review metadata.

For example, a frame might contain two cars and one pedestrian. The annotation should represent each target instance separately if the task requires instance-level detection.

### 3.2 Detection is not classification

Image or frame classification assigns a label to an entire image or frame. Object detection identifies and locates individual objects within it.

| Task | Question | Typical output |
|---|---|---|
| Frame classification | What is present in this frame? | Frame-level label |
| Object detection | What objects are present, and where? | Class plus bounding box for each instance |
| Object tracking | Which detections belong to the same object over time? | Consistent track identities |
| Action recognition | What action is occurring? | Action label |
| Temporal localization | When does an event occur? | Start and end times |

A frame-level label such as **contains vehicle** does not tell a downstream system how many vehicles are present or where they are located.

### 3.3 Detection versus tracking

Detection answers: **What objects are visible here, and where are they?**

Tracking answers: **Which observations across different frames belong to the same object?**

A detection can be correct even when its track association is unknown. Do not invent track IDs if the task does not require them or if the evidence is insufficient.

### 3.4 Detection versus segmentation

A bounding box approximates an object's rectangular extent. A segmentation mask or polygon follows its visible boundary more closely.

Detection is often faster and more compact. Segmentation provides more detailed shape information but requires more annotation effort and a different schema.

## 4. Define the annotation unit before drawing

A video task must specify which frames are in scope.

Possible policies include:
- Every decoded frame.
- Every Nth frame.
- One frame per fixed time interval.
- Selected keyframes.
- Frames around specified events.
- Frames selected by a sampling or review algorithm.

### 4.1 Example: regular sampling

For a constant-frame-rate video at 30 fps, a task may require one frame every second. Under a zero-based frame index convention, the nominal sampled frames are:

| Time | Frame index |
|---:|---:|
| 0 s | 0 |
| 1 s | 30 |
| 2 s | 60 |
| 3 s | 90 |
| 4 s | 120 |

This calculation is valid as a nominal mapping for constant-frame-rate footage with the assumed time origin. For variable-frame-rate video, use actual presentation timestamps or the platform's specified frame-time mapping.

### 4.2 Sampling can miss objects

Suppose a bicycle crosses the scene in half a second, but the task samples one frame every two seconds. The bicycle may never appear in a sampled frame.

That does not necessarily mean the annotation is wrong. It may mean the sampling policy is unsuitable for the task.

The project owner must choose a sampling interval that matches the expected event duration and evaluation requirements.

### 4.3 Record the sampling policy

Document:
- Source video and version.
- Sampling method.
- Frame-index convention.
- Time reference.
- Selected frame IDs or reproducible selection rule.
- Whether unsampled frames are outside scope.
- How missing or corrupt frames are handled.

Never silently substitute a nearby frame because the requested frame is difficult to inspect.

## 5. Understand the object taxonomy

A taxonomy defines which categories annotators may use and how those categories relate.

### 5.1 Flat and hierarchical taxonomies

A flat taxonomy contains a list of labels, for example: car, bus, bicycle, pedestrian and traffic light.

A hierarchical taxonomy groups labels:

~~~text
vehicle
├── road_vehicle
│   ├── car
│   ├── bus
│   ├── truck
│   └── motorcycle
└── non_road_vehicle
    ├── train
    └── aircraft
~~~

The taxonomy should specify whether annotators select only leaf labels, parent labels, or both.

### 5.2 Class definitions

Each class needs a clear definition and boundary.

**Class:** bus

**Definition:** A road vehicle designed primarily to carry multiple passengers.

**Include:** Clearly visible buses, including school buses where the taxonomy groups them under bus.

**Exclude:** Vans, minibuses or other vehicles unless the project definition explicitly includes them.

**Ambiguous cases:** If the visible evidence is insufficient to distinguish a bus from a truck or another class, follow the uncertainty or review policy rather than guessing.

### 5.3 Similar classes

A taxonomy should address likely confusions:
- Car versus van.
- Bus versus truck.
- Bicycle versus motorcycle.
- Person versus mannequin or poster image.
- Animal versus toy or sculpture.
- Traffic sign versus advertising sign.

Annotators should use visible evidence and the class definitions. Context can help, but context should not override the actual visual evidence.

### 5.4 Unknown and ignore categories

A project may define:
- **unknown:** a target object is visible but cannot be confidently classified.
- **ignore:** a region should not contribute to training or evaluation.
- **other:** a valid object outside the listed specific classes, if explicitly allowed.

These labels are not interchangeable. Their meaning must be defined in the schema and evaluation policy.

## 6. Bounding boxes: geometry and coordinate conventions

A bounding box is a rectangle used to locate an object in a frame.

### 6.1 Common formats

Two common representations are:

**Corner coordinates:**

\[
(x_{\min}, y_{\min}, x_{\max}, y_{\max})
\]

**Origin, width and height:**

\[
(x, y, w, h)
\]

Both can represent the same rectangle, but a project must choose one convention and document it.

### 6.2 Coordinate origin

A common image coordinate convention places the origin at the top-left corner:
- x increases to the right.
- y increases downward.

However, tools and formats may use different conventions. Never assume without checking.

### 6.3 Bounding-box dimensions

For corner coordinates:

\[
w = x_{\max} - x_{\min}
\]

\[
h = y_{\max} - y_{\min}
\]

The box area is:

\[
A = w \times h
\]

A box must have positive width and height unless the format defines a special representation.

### 6.4 Pixel and normalised coordinates

Pixel coordinates refer to the frame's actual pixel dimensions.

Normalised coordinates commonly express positions as fractions of frame width and height, often between 0 and 1.

For a frame of width W and height H:

\[
x_n = \frac{x}{W}, \qquad y_n = \frac{y}{H}
\]

A project must specify whether normalised boxes use centre coordinates and width-height values or normalised corner coordinates.

### 6.5 Example conversion

A 1920 × 1080 frame contains an object with pixel corner coordinates:

\[
(480, 270, 960, 810)
\]

The normalised corner coordinates are:

\[
(0.25, 0.25, 0.50, 0.75)
\]

because each x coordinate is divided by 1920 and each y coordinate by 1080.

Do not mix pixel and normalised values in the same dataset without an explicit field or format distinction.

### 6.6 Tightness and consistency

A good bounding box:
- Encloses the visible target according to the project rule.
- Avoids unnecessary background.
- Does not cut off visible object parts unless the object is actually truncated or the policy specifies otherwise.
- Uses consistent conventions across annotators.
- Is drawn on the correct frame.
- Respects image boundaries.

Some tasks require a box around the visible portion. Others require an estimate of the full object extent when partially occluded. The guideline must settle this before production.

## 7. Instance-level annotation

If two objects of the same class appear in one frame, annotate them as separate instances when the task requires instance-level detection.

Example:

| Detection ID | Class | Box | Instance |
|---|---|---|---|
| DET-001 | car | Box A | Instance A |
| DET-002 | car | Box B | Instance B |
| DET-003 | pedestrian | Box C | Instance C |

The detection ID identifies the annotation record. The instance or track ID may identify an entity across observations, depending on the schema.

Do not assume that DET-001 is a permanent identity across frames. Detection record IDs and track IDs serve different purposes.

### 7.1 Duplicate detections

A duplicate detection occurs when the same object instance is represented more than once in the same frame without a task-specific reason.

For example, one car may accidentally receive two overlapping car boxes.

Check for duplicates during review. However, overlapping boxes are not automatically duplicates: two different objects can overlap in the image.

### 7.2 Nested and overlapping objects

A person standing beside a bicycle may produce two overlapping boxes. A person sitting inside a car may produce a person box and a car box.

Annotate each target instance according to the taxonomy and task scope. Do not remove one merely because boxes overlap.

## 8. Difficult visual cases

### 8.1 Partial visibility

An object may be partly blocked by another object or extend beyond the frame.

The project should define:
- Whether to annotate visible objects at all sizes.
- Whether boxes cover visible pixels only.
- Whether an occlusion attribute is required.
- Whether a minimum visible proportion is required.
- Whether fully hidden objects should be represented.

### 8.2 Truncation

Truncation occurs when an object extends beyond the image boundary. For example, a vehicle may be only partly visible because it is entering the frame.

Truncation is different from occlusion:
- **Occlusion:** another object or scene element blocks the target.
- **Truncation:** the target extends outside the image boundary.

A project may use separate attributes for these conditions.

### 8.3 Small objects

Small objects can be difficult to classify and localise. Follow the minimum-size policy if one exists.

Do not enlarge a box to make an object appear more significant. Do not label a tiny ambiguous region as a specific class without sufficient evidence.

### 8.4 Motion blur

Fast movement can blur object boundaries. Annotate the best-supported extent under the project rules, and flag uncertainty when necessary.

A blurry shape should not be classified based solely on what the annotator expects to see in the scene.

### 8.5 Low light and compression

Poor illumination, noise and compression artefacts may hide object details or create false edges. Record limitations and use the project's review or ignore policy.

### 8.6 Overlapping objects

Two objects may overlap partially or almost completely. Annotate separately if both are visible and in scope. If one is fully hidden, follow the project's occlusion policy.

### 8.7 Reflections and screens

A mirror, shop window, television or vehicle display may show an apparent object. The task must clarify whether reflections and displayed imagery are target instances.

Do not automatically annotate a reflection as a separate real-world object.

### 8.8 Ambiguous class

If the object is clearly present but its exact class is uncertain:
1. Check the taxonomy definitions.
2. Review nearby frames if the task permits temporal context.
3. Use an approved parent, unknown or review label if available.
4. Record the uncertainty.
5. Escalate if the guideline does not resolve the case.

Do not use a more specific label simply to avoid an unknown state.

## 9. Visibility, occlusion and truncation attributes

Attributes provide additional information about a detection.

A project may define:

| Attribute | Example values | Meaning |
|---|---|---|
| Visibility | visible, partially_occluded, heavily_occluded | How much of the object can be seen |
| Truncation | none, left, right, top, bottom, multiple_edges | Whether the object extends beyond the frame |
| Size | small, medium, large | Project-defined size category |
| Blur | none, moderate, severe | Project-defined image clarity |
| Crowd status | isolated, crowded | Context if required by task |
| Review status | pending, accepted, disputed | Workflow state, not an object property |

Only use attributes included in the approved schema. Define categories with measurable or observable criteria where possible.

Do not treat annotator confidence as a property of the object. Confidence describes the annotation decision or model output, not the object's inherent quality.

## 10. Confidence and uncertainty

### 10.1 Model confidence

An object detection model may output a confidence score. It is a model-specific score associated with a predicted detection. Its interpretation depends on the model, training, calibration and implementation.

A score of 0.90 does not automatically mean that there is a 90% real-world probability that the detection is correct.

### 10.2 Annotator confidence

An annotation platform may allow a human annotator to record confidence or uncertainty. This is a separate concept from model confidence.

If used, define what each confidence level means and how it affects review.

### 10.3 Uncertainty is not failure

An honest unknown or review flag can be more useful than a confident but incorrect label.

Record uncertainty when:
- The object is too small.
- The class is visually ambiguous.
- Motion blur prevents reliable localisation.
- Occlusion hides decisive features.
- The frame is corrupt or incomplete.
- The taxonomy does not cover the visible object.

## 11. A frame annotation workflow

### Step 1: Confirm the video and frame

Check video ID, source version, frame index, timestamp, frame dimensions and sampling policy.

### Step 2: Review the frame in context

Where permitted, inspect nearby frames to understand movement or clarify an object. Do not let context override the target frame when the task requires frame-only evidence.

### Step 3: Identify target instances

List each visible object that falls within the task scope. Distinguish separate instances of the same class.

### Step 4: Select the correct class

Use the approved taxonomy. Apply unknown or review conventions where evidence is insufficient.

### Step 5: Draw the box

Use the project's coordinate format and visible-object policy. Check boundaries against the frame.

### Step 6: Apply attributes

Add visibility, truncation or other attributes only when required and supported.

### Step 7: Check duplicates and omissions

Look for missed objects and accidental duplicate detections. Consider small objects and objects near image boundaries.

### Step 8: Save the record

Ensure the detection references the correct video, frame and schema version.

### Step 9: Validate

Run structural checks and visual review. Submit according to the platform's workflow.

## 12. Worked example: detecting objects in a frame

### 12.1 Scenario

A synthetic 1280 × 720 road-scene frame contains:
- One car.
- One bus.
- One pedestrian.
- A second car partly cut off by the right edge.

The task requires vehicle and pedestrian detection, separate instances, pixel corner coordinates and a truncation attribute.

### 12.2 Example annotation table

| Detection | Class | x_min | y_min | x_max | y_max | Truncation |
|---|---|---:|---:|---:|---:|---|
| DET-001 | car | 120 | 340 | 420 | 560 | none |
| DET-002 | bus | 510 | 210 | 1050 | 590 | none |
| DET-003 | pedestrian | 720 | 300 | 790 | 570 | none |
| DET-004 | car | 1190 | 360 | 1280 | 560 | right |

The coordinates are illustrative. They are not measurements from a real frame.

### 12.3 Synthetic JSON

~~~json
{
  "video_id": "VID-SYN-0002",
  "frame_index": 45,
  "timestamp_seconds": 1.5,
  "frame_width": 1280,
  "frame_height": 720,
  "coordinate_format": "xyxy_pixels",
  "detections": [
    {
      "detection_id": "DET-001",
      "class": "car",
      "bbox": [120, 340, 420, 560],
      "truncation": "none"
    },
    {
      "detection_id": "DET-002",
      "class": "bus",
      "bbox": [510, 210, 1050, 590],
      "truncation": "none"
    },
    {
      "detection_id": "DET-003",
      "class": "pedestrian",
      "bbox": [720, 300, 790, 570],
      "truncation": "none"
    },
    {
      "detection_id": "DET-004",
      "class": "car",
      "bbox": [1190, 360, 1280, 560],
      "truncation": "right"
    }
  ]
}
~~~

### 12.4 Validation observations

- All boxes have positive width and height.
- All coordinates are within the 1280 × 720 frame.
- The fourth box reaches the right image boundary and is marked truncated.
- The two cars have separate detection IDs because they are separate instances.
- No track IDs are assigned because this example is frame-level detection only.

## 13. Bounding-box quality and evaluation

### 13.1 Intersection over Union

Intersection over Union (IoU) measures overlap between a predicted or annotated box and a reference box.

\[
IoU = \frac{\text{Area of Intersection}}{\text{Area of Union}}
\]

IoU ranges from 0 to 1:
- 0 means no overlap.
- 1 means perfect overlap.

### 13.2 Why IoU matters

Two boxes may identify the same object but differ in tightness or location. IoU provides a quantitative way to compare their spatial overlap.

A project's acceptance threshold must be defined by its task and evaluation protocol. There is no single threshold that is correct for every dataset.

### 13.3 Precision and recall

For detection evaluation:
- **True positive:** A detection that matches a reference object under the defined class and overlap rules.
- **False positive:** A detection that does not correspond to a valid reference object.
- **False negative:** A reference object that was not detected.

\[
Precision = \frac{TP}{TP + FP}
\]

\[
Recall = \frac{TP}{TP + FN}
\]

Precision measures how many submitted detections are correct under the evaluation rule. Recall measures how many reference objects were found.

### 13.4 Average Precision

Average Precision (AP) summarises a precision-recall relationship under a specified evaluation protocol. Mean Average Precision (mAP) averages AP across classes or evaluation settings according to the chosen benchmark.

Always state the protocol, class set, IoU thresholds and averaging method when reporting AP or mAP. Results from different protocols may not be directly comparable.

### 13.5 Human annotation review

Metrics do not replace visual review. A reviewer should inspect:
- Class correctness.
- Box tightness.
- Missed objects.
- Duplicate objects.
- Frame alignment.
- Attribute correctness.
- Consistency across annotators.

## 14. Common annotation errors

| Error | Why it matters | Prevention |
|---|---|---|
| Wrong frame reference | Labels are attached to the wrong moment | Verify frame index and timestamp |
| Wrong class | Introduces category noise | Follow taxonomy definitions |
| Loose bounding box | Adds unnecessary background | Apply box-boundary rules |
| Tight box cutting off visible object | Loses object evidence | Inspect visible boundaries |
| Duplicate detection | Inflates object counts | Review overlapping boxes |
| Missed small object | Reduces recall | Use a systematic frame scan |
| Ignored truncation | Misrepresents object extent | Apply frame-edge policy |
| Confusing occlusion and truncation | Creates inconsistent attributes | Use separate definitions |
| Invented track ID | Creates false temporal identity | Keep detection and tracking IDs distinct |
| Mixing coordinate formats | Corrupts spatial data | Validate schema and units |
| Overconfident class guess | Creates false labels | Use uncertainty policy |
| Unreviewed model proposal | Propagates model errors | Human review against source |

## 15. Ethics and responsible visual annotation

Video frames may include identifiable people, private property, vehicle registration plates, screens, addresses or other sensitive information.

Annotators should:
- Use only approved source media.
- Follow rights, consent and access requirements.
- Avoid copying or sharing frames outside approved systems.
- Use neutral IDs rather than personal names.
- Follow redaction and retention policies.
- Avoid identifying people unless explicitly authorised and lawful.
- Avoid inferring sensitive traits, intent or personal characteristics from appearance.
- Escalate unexpected sensitive content or unauthorised access.

A detection label should describe the target category defined by the task. It should not become an unsupported judgement about a person.

## 16. Practical schema and validation rules

A production schema should specify:
- Video ID and source version.
- Frame index and timestamp.
- Frame dimensions.
- Coordinate format and units.
- Class taxonomy version.
- Detection ID scope.
- Optional track ID scope.
- Attribute vocabulary.
- Null and unknown conventions.
- Review status and provenance fields.

### 16.1 Example validation rules

For a frame of width W and height H, a corner-coordinate box should normally satisfy:

\[
0 \le x_{\min} < x_{\max} \le W
\]

\[
0 \le y_{\min} < y_{\max} \le H
\]

Additional checks:
- Frame index is valid for the source or approved frame extract.
- Timestamp is within the clip duration.
- Class label belongs to the declared taxonomy.
- Detection ID is unique within its required scope.
- Required attributes use allowed values.
- The referenced video and frame exist.
- The record uses the correct coordinate format.
- Track IDs, if present, resolve to valid track records.

### 16.2 Automated checks and human checks

Automated validation can detect invalid coordinates, missing fields, unknown labels and broken references. It cannot reliably determine whether a box accurately encloses the intended object in every difficult frame.

Human review remains necessary for visual correctness and ambiguous cases.

## 17. Practical labs

These activities are designed for future GeekHub Skills Lab practice. Use synthetic frame descriptions, purpose-created clips or properly licensed video. Do not use private or unauthorised recordings.

### Lab 1 — Frame sampling and frame references

For a constant-frame-rate video at 25 fps, identify the nominal frame indices for 0, 2, 4, 6 and 8 seconds using a zero-based convention.

Then explain why this mapping may not be exact for variable-frame-rate media.

**Deliverable:** A sampling table with frame indices, nominal times and stated assumptions.

### Lab 2 — Build a small object taxonomy

Create a taxonomy for a fictional road-scene detection task with at least six classes. Include:
- Label name.
- Definition.
- Inclusion criteria.
- Exclusion criteria.
- One ambiguous example.

**Deliverable:** A versioned taxonomy table.

### Lab 3 — Draw and convert bounding boxes

Use a synthetic 1000 × 500 frame. Create three example boxes using pixel corner coordinates. Convert each to normalised corner coordinates.

Check that all coordinates are within the frame and that each box has positive width and height.

**Deliverable:** A coordinate table showing both formats and the conversion method.

### Lab 4 — Handle difficult objects

Review a fictional frame description containing:
- A partly hidden pedestrian.
- A car cut off by the left image edge.
- A very small distant bicycle.
- Two overlapping vehicles.
- A reflection of a vehicle in a shop window.

For each, decide whether to annotate, which attributes apply and whether uncertainty or review is needed. Explain your reasoning using the task policy.

**Deliverable:** A decision log.

### Lab 5 — Audit a detection export

Inspect a synthetic detection file containing:
- One box with negative coordinates.
- One box with x_min greater than x_max.
- One unknown class label.
- One timestamp beyond video duration.
- One duplicated detection ID.
- One valid overlapping pair of boxes.

Identify which records fail structural checks and explain why overlapping boxes are not automatically duplicates.

**Deliverable:** A validation report with error category and recommended correction.

### Lab 6 — Frame-level detection review

Create a small synthetic sequence of at least five frames. Annotate the target objects in each required frame, keeping detection IDs unique and recording frame references.

Do not assign track IDs unless your task explicitly requires them. Add a short note describing how a later tracking task could associate detections across frames.

**Deliverable:** A structured detection export and review checklist.

## 18. Knowledge check

**1. What is the difference between frame classification and object detection?**

Suggested answer: Frame classification assigns labels to the frame as a whole. Object detection identifies and locates individual target instances within the frame.

**2. Why must a video task define a frame-sampling policy?**

Suggested answer: It determines which frames are in scope and whether short-lived objects or events can be missed. It also makes the dataset reproducible.

**3. What does a bounding box represent?**

Suggested answer: A rectangular spatial region used to locate an object in a frame according to a defined coordinate convention.

**4. What is the difference between occlusion and truncation?**

Suggested answer: Occlusion occurs when another object or scene element blocks the target. Truncation occurs when the target extends beyond the image boundary.

**5. Two cars appear in one frame. Should they receive separate detections?**

Suggested answer: Yes, if the task requires instance-level detection and both cars are in scope. Each object instance needs its own detection record.

**6. Does a detection ID necessarily identify the same object across multiple frames?**

Suggested answer: No. A detection ID identifies an annotation record. A track ID is used to associate observations across time under a tracking policy.

**7. What does an IoU score measure?**

Suggested answer: The area of overlap between two boxes divided by the area of their union.

**8. What should an annotator do when an object is visible but its exact class is uncertain?**

Suggested answer: Follow the taxonomy's unknown, parent-class or review policy and record uncertainty rather than guessing.

**9. Why is a high model confidence score not proof that a detection is correct?**

Suggested answer: Confidence is model-specific and depends on calibration and implementation. It is not a guarantee of correctness.

**10. Why can overlapping bounding boxes both be valid?**

Suggested answer: Different objects may overlap in the image, such as a person beside a bicycle or a person inside a vehicle.

**11. Name two automated validation checks for bounding boxes.**

Suggested answer: Coordinates must lie within frame dimensions, and x_min must be less than x_max while y_min must be less than y_max. Other valid answers include unique IDs and valid class labels.

**12. Why should annotators not identify a person from a frame when the task only requires object detection?**

Suggested answer: Identity recognition is outside the task scope and may be sensitive or unauthorised. Annotators should record only task-relevant visual evidence.

## 19. Completion checklist

- [ ] I can distinguish object detection from classification, tracking and action recognition.
- [ ] I understand how frame sampling determines annotation scope.
- [ ] I can interpret a class taxonomy and its definitions.
- [ ] I can distinguish object categories from individual instances.
- [ ] I understand bounding-box coordinate formats and units.
- [ ] I can explain pixel and normalised coordinates.
- [ ] I can distinguish occlusion from truncation.
- [ ] I understand how to handle small, blurred and overlapping objects.
- [ ] I can explain model confidence and annotator uncertainty.
- [ ] I understand IoU, precision, recall and AP at a basic level.
- [ ] I can identify structural and visual quality problems.
- [ ] I can describe a responsible frame-level annotation workflow.

## 20. Completion criteria

The learner has completed this lesson when they can:
- Select frames according to an explicit sampling rule.
- Apply a defined object taxonomy.
- Annotate separate instances correctly.
- Draw bounding boxes using the specified coordinate convention.
- Apply visibility and truncation attributes where required.
- Represent uncertain classifications honestly.
- Validate coordinates, timestamps, IDs and class labels.
- Explain the limits of automated detection metrics.
- Distinguish frame-level detections from cross-frame tracks.
- Handle video evidence responsibly and within task scope.

## 21. Further reading and reference points

Use current official documentation and the project's own schema when implementing real annotation work:

- **COCO dataset and annotation format:** Background on object detection, instance annotations and evaluation conventions.
- **Open Images dataset documentation:** Examples of large-scale image labels, boxes and relationships.
- **Ultralytics documentation:** Object detection tasks, prediction outputs and tracking concepts; verify version and output schema.
- **OpenCV documentation:** Video frame access, image dimensions and image-processing operations.
- **FFmpeg documentation:** Frame extraction, media inspection and stream handling.
- **PASCAL VOC benchmark references:** Historical object detection and bounding-box evaluation conventions.
- **Your approved annotation platform documentation:** Current frame navigation, box tools, taxonomy configuration, review and export.
- **Your project's annotation guideline:** The authoritative source for sampling, class definitions, box rules and uncertainty handling.

Check the current licence, version, evaluation protocol and format compatibility before using any dataset or tool in a production project.

## 22. Looking ahead

This lesson introduced frame-level object detection: finding target objects, assigning the correct classes and locating each instance with consistent spatial annotations.

The next lessons will build on these detections. We will explore how object observations are associated across frames, how tracks are maintained, how motion and occlusion are handled, and how temporal events and more complex video structures are annotated.

Remember the distinction:

**Detection tells us what is present and where it appears in a frame. Tracking tells us which detections belong to the same object over time.**

**End of Module 06, Lesson 02.**
