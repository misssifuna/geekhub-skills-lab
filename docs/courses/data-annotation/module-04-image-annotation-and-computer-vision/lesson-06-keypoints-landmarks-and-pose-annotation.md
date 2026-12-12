# Module 04 · Lesson 06: Keypoints, Landmarks and Pose Annotation

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 04 — Image Annotation and Computer Vision  
**Lesson:** 06  
**Estimated study time:** 110–140 minutes  
**Prerequisites:** Module 04, Lessons 01–05  
**Practice data:** Synthetic examples and properly licensed images only

## 1. Purpose

A bounding box tells us where an object is. A segmentation mask tells us which pixels belong to it. **Keypoint annotation** identifies specific meaningful locations on an object.

A keypoint is a labelled point with a coordinate, such as the centre of an eye, the tip of a nose, the centre of a shoulder joint or the endpoint of a mechanical lever. A collection of related keypoints is often called a landmark set. When keypoints describe the arrangement of body joints, the task is commonly called pose annotation or pose estimation labelling.

Keypoints allow computer vision systems to reason about structure, posture, orientation, alignment and movement. Applications include:
- human pose estimation for sports, ergonomics and movement analysis;
- facial landmark detection for expression-related research and image alignment;
- animal pose estimation for veterinary, wildlife and agricultural research;
- hand pose estimation for gesture recognition and interaction;
- industrial inspection of mechanical components and assembly alignment.

The central principle is: **a keypoint must represent the landmark defined by the annotation specification, not merely a nearby point that is easier to click.**

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Explain keypoints, landmarks, skeletons and pose annotation.
2. Distinguish object-level labels, bounding boxes, segmentation masks and keypoints.
3. Interpret a keypoint schema and its required landmark names.
4. Place keypoints consistently using image coordinate systems.
5. Apply visibility, occlusion and out-of-frame rules.
6. Distinguish anatomical left and right from the viewer's left and right.
7. Understand skeleton connections and landmark topology.
8. Identify common keypoint annotation errors.
9. Explain 2D and 3D pose annotation at a conceptual level.
10. Apply quality checks and interpret common pose evaluation metrics.

## 3. What is a keypoint?

A **keypoint** is a coordinate associated with a meaningful location in an image. It is usually represented by an x-coordinate and a y-coordinate, plus a label and sometimes a visibility or confidence attribute.

For example, a simplified human upper-body schema might include:
- left shoulder;
- right shoulder;
- left elbow;
- right elbow;
- left wrist;
- right wrist;
- neck or another project-defined reference point.

A keypoint is not necessarily the centre of a visible body part. It may represent a joint centre, anatomical landmark, feature tip, corner or another specifically defined reference location.

### 3.1 Keypoint versus bounding box versus mask

| Annotation type | Main question answered | Example |
|---|---|---|
| Classification | What category is present? | Person |
| Bounding box | Where is the object approximately? | Rectangle around a person |
| Segmentation mask | Which pixels belong to the object? | Person-shaped region |
| Keypoint | Where is a defined landmark? | Left wrist coordinate |
| Skeleton | How are selected landmarks connected? | Shoulder–elbow–wrist |

These annotation types can be combined. A person record may include a bounding box, segmentation mask and a set of pose keypoints.

## 4. Landmark schemas

A **keypoint schema** defines the landmarks an annotator must identify. It prevents different annotators from choosing different points for the same label.

A schema should specify:

- landmark name and stable identifier;
- anatomical or structural definition;
- placement rule;
- whether the landmark is mandatory or optional;
- visibility and occlusion rules;
- side convention for left/right landmarks;
- valid coordinate range;
- skeleton connections, if applicable;
- handling of unusual poses and truncated objects.

### 4.1 Example: simplified human pose schema

The following is an illustrative subset, not a universal standard:

| Keypoint ID | Name | Placement guidance |
|---:|---|---|
| 1 | Nose | Defined central nose landmark |
| 2 | Left shoulder | Centre of the left shoulder joint |
| 3 | Right shoulder | Centre of the right shoulder joint |
| 4 | Left elbow | Centre of the left elbow joint |
| 5 | Right elbow | Centre of the right elbow joint |
| 6 | Left wrist | Centre of the left wrist joint |
| 7 | Right wrist | Centre of the right wrist joint |
| 8 | Left hip | Centre of the left hip joint |
| 9 | Right hip | Centre of the right hip joint |
| 10 | Left knee | Centre of the left knee joint |
| 11 | Right knee | Centre of the right knee joint |
| 12 | Left ankle | Centre of the left ankle joint |
| 13 | Right ankle | Centre of the right ankle joint |

Real projects may use a larger or different landmark set. Follow the exact schema and definitions supplied by the project.

### 4.2 Why definitions matter

Consider the label “shoulder”. One annotator might click the outer shoulder contour; another might click the estimated centre of the shoulder joint; a third might click the visible sleeve seam.

All three points may look plausible, but they do not represent the same landmark. The schema must state the intended reference point and provide examples for difficult cases.

### 4.3 Left and right conventions

For human pose datasets, left and right commonly refer to the subject's own anatomical left and right, not the viewer's left and right. A person facing the camera may have their anatomical right side on the viewer's left.

The task specification must explicitly state the convention. Annotators should use the subject's orientation and body structure rather than guessing based on screen position alone.

## 5. Skeletons and landmark connections

A **skeleton** is a set of defined connections between keypoints. It represents structural relationships, not necessarily a filled shape.

For example:

    shoulder_left -- elbow_left -- wrist_left
    shoulder_right -- elbow_right -- wrist_right
    hip_left -- knee_left -- ankle_left
    hip_right -- knee_right -- ankle_right

A skeleton can help a model learn body structure and pose. The connections are determined by the schema; annotators should not invent extra links because two points happen to be close together.

### 5.1 Keypoint order

Many datasets require keypoints in a fixed order. If a schema expects [nose, left_shoulder, right_shoulder, ...], changing the order can make every coordinate appear to have the wrong meaning.

Use:
- stable keypoint IDs;
- a documented order;
- a versioned schema;
- validation that the expected number of points is present.

### 5.2 Topology

Topology describes which points connect to which other points. A valid skeleton should follow the project's specified structure.

For example, an elbow should connect to the appropriate shoulder and wrist landmarks, not to the opposite arm. Incorrect topology can make an otherwise accurate set of coordinates misleading.

## 6. Coordinate systems and placement

For an image of width W and height H, a common image coordinate convention is:
- origin (0, 0) at the top-left;
- x increases from left to right;
- y increases from top to bottom.

A keypoint is represented as (x, y). Some systems use floating-point coordinates; others use integer pixel positions.

### 6.1 Absolute coordinates

Absolute coordinates use image pixels.

For a 1280 × 720 image, a point might be:

    x = 640
    y = 280

The exact valid maximum depends on whether the system uses continuous image extents or zero-based pixel indices. Follow the platform's convention and do not mix coordinate definitions.

### 6.2 Normalised coordinates

Normalised coordinates express a point relative to image dimensions:

    x_normalised = x / W
    y_normalised = y / H

For x = 640 and W = 1280, the normalised x-coordinate is 0.5. For y = 280 and H = 720, the normalised y-coordinate is approximately 0.389.

Normalised coordinates are useful when images have different resolutions, but they still require a consistent origin and coordinate convention.

### 6.3 Placement precision

To place a point accurately:
1. inspect the full object and its orientation;
2. zoom in to the landmark;
3. identify the reference location defined by the schema;
4. place the point at the defined location;
5. check nearby landmarks and structural relationships;
6. zoom out to ensure the complete pose remains plausible;
7. verify the point is associated with the correct object instance.

Do not place a point at a convenient visible edge if the schema requires a joint centre. Do not infer a precise coordinate from a vague region when the task requires uncertainty handling.

## 7. Visibility, occlusion and missing landmarks

Not every landmark is clearly visible. A keypoint schema must distinguish a visible point from a point that is hidden or outside the image.

Common states include:

- **Visible:** the landmark can be located directly in the image.
- **Occluded:** the landmark is hidden by another object or body part but may be estimated under the project's rules.
- **Not visible / unavailable:** the point cannot be reliably identified.
- **Out of frame:** the relevant body part or landmark lies beyond the image boundary.

Different datasets encode these states differently. Some use a visibility flag, some use a special coordinate convention, and others use explicit null values or separate attributes. Never assume that a zero coordinate means “not visible” unless the schema says so.

### 7.1 Visible keypoints

When a landmark is visible, place it according to the defined anatomical or structural reference. Avoid placing it at the nearest high-contrast pixel if that pixel is not the landmark.

### 7.2 Occluded keypoints

If a wrist is hidden behind a box, the project may:
- ask annotators to estimate the wrist location from visible anatomy;
- require an occluded visibility state;
- require coordinates only when the point is visible;
- prohibit estimating hidden locations.

These are different policies. Follow the project instructions and do not silently substitute one policy for another.

### 7.3 Out-of-frame keypoints

If a person's foot is beyond the bottom edge of the image, do not place the ankle at the image boundary simply to fill the required field. Use the prescribed out-of-frame representation or status.

### 7.4 Uncertainty

A point may be technically visible but difficult to locate precisely. Projects may provide an uncertainty flag, confidence value or review queue. Confidence is not a substitute for a defined visibility status. Record uncertainty honestly rather than fabricating precision.

## 8. Pose annotation across different subjects

Human pose is only one application of keypoint annotation.

### 8.1 Human pose

Common landmarks include shoulders, elbows, wrists, hips, knees, ankles and facial reference points. The exact schema depends on the application.

### 8.2 Facial landmarks

Facial schemas may include eye corners, nose tip, mouth corners, chin and facial contour points. The definition of each point must be consistent, especially when the face is rotated, partially obscured or viewed from an unusual angle.

Facial landmarks should be annotated only for an authorised and appropriately governed task. Do not infer a person's identity or sensitive traits from landmark coordinates.

### 8.3 Hand pose

Hand schemas may define wrist position and landmarks along each finger. Fine-grained hand annotation is demanding because fingers overlap, bend, rotate and may be partially hidden.

### 8.4 Animal pose

Animal schemas vary by species. A horse, bird, dog and insect require different landmarks. Do not transfer a human skeleton schema to an animal dataset.

### 8.5 Object landmarks

Mechanical or manufactured objects may have task-specific reference points:
- corners of a component;
- centres of bolts or holes;
- endpoints of a lever;
- hinge points;
- alignment markers.

A keypoint is useful when a consistent structural point matters more than a full object outline.

## 9. 2D and 3D pose annotation

### 9.1 2D pose

2D pose annotation identifies landmarks in the image plane using x and y coordinates. It is the most common starting point for image-based pose datasets.

### 9.2 3D pose

3D pose represents landmarks in three-dimensional space, commonly using x, y and z coordinates in a defined coordinate frame. The z-axis represents depth, but the meaning and direction of the axes depend on the dataset or sensor.

3D pose may be obtained through specialised capture systems, depth sensors, calibrated multi-camera setups or estimation methods. A single ordinary image does not directly reveal exact 3D coordinates.

### 9.3 Coordinate frames

A 3D task should define:
- origin;
- axis directions;
- units;
- camera-relative or world-relative coordinates;
- camera calibration requirements;
- transformation conventions.

Do not combine 3D points from different coordinate frames without applying the correct transformation.

## 10. Worked example: Northstar movement study

Northstar is a fictional community sports programme. A synthetic photograph shows a participant performing a standing arm stretch.

The task requires a simplified 2D human pose:
- left and right shoulders;
- left and right elbows;
- left and right wrists;
- left and right hips;
- left and right knees;
- left and right ankles.

### 10.1 Annotation procedure

1. Confirm the participant's object ID.
2. Determine anatomical left and right.
3. Locate each shoulder joint centre according to the schema.
4. Trace the arm structure through elbow and wrist landmarks.
5. Locate hip, knee and ankle landmarks.
6. Apply visibility states to any hidden or out-of-frame points.
7. Verify the keypoint order.
8. Review skeleton connections for crossed or incorrect links.

### 10.2 Example record

The following is an illustrative record, not a universal schema:

    {
      "image_id": "northstar-pose-001",
      "object_id": "person-01",
      "task_type": "2d_pose",
      "keypoint_schema": "northstar-human-v1",
      "keypoints": [
        {
          "id": 2,
          "name": "left_shoulder",
          "x": 412.5,
          "y": 188.0,
          "visibility": "visible"
        },
        {
          "id": 3,
          "name": "right_shoulder",
          "x": 486.0,
          "y": 190.5,
          "visibility": "visible"
        },
        {
          "id": 4,
          "name": "left_elbow",
          "x": 360.0,
          "y": 142.0,
          "visibility": "visible"
        }
      ]
    }

A production record would include all required landmarks, their correct schema order, and the platform's prescribed visibility encoding.

## 11. Common keypoint annotation errors

| Error | What it looks like | Why it matters | Prevention |
|---|---|---|---|
| Wrong landmark definition | Clicking a sleeve edge instead of the joint centre | Inconsistent training target | Use written definitions and examples |
| Left/right swap | Subject's left labelled as right | Incorrect pose structure | Apply anatomical side convention |
| Poor point placement | Point is near but not on the landmark | Coordinate error | Zoom and use reference rules |
| Missing keypoint | Required point omitted | Incomplete record | Validate expected point count |
| False visibility | Hidden point marked visible | Misleading supervision | Apply visibility policy |
| Boundary substitution | Out-of-frame point placed on image edge | Fabricated coordinate | Use out-of-frame status |
| Wrong object association | Point belongs to a neighbouring person | Broken instance record | Confirm object identity |
| Incorrect skeleton link | Elbow connected to wrong wrist | Invalid topology | Validate connection schema |
| Keypoint order drift | Coordinates stored under wrong IDs | Labels become corrupted | Enforce fixed ordering |
| Inconsistent schema version | Different landmark sets mixed together | Dataset incompatibility | Version and record schemas |

## 12. Quality assurance and evaluation

Keypoint QA checks both coordinate accuracy and semantic correctness.

### 12.1 Coordinate error

A simple Euclidean distance between an annotated point and a reference point is:

    d = sqrt((x_annotated - x_reference)^2
             + (y_annotated - y_reference)^2)

This distance is measured in pixels when absolute coordinates are used. It can be normalised by image size or object scale for comparisons across images.

### 12.2 Percentage of Correct Keypoints (PCK)

PCK measures the proportion of predicted keypoints that fall within a defined distance threshold of the reference point. The threshold is often scaled by a reference body or object size.

The exact normalisation and threshold must be specified. PCK values from different projects are not necessarily comparable if their definitions differ.

### 12.3 Object Keypoint Similarity (OKS)

Object Keypoint Similarity is used in common human pose evaluation settings. It considers the distance between predicted and reference keypoints, with normalisation based on object scale and keypoint-specific tolerances.

OKS is not simply raw pixel accuracy. Consult the dataset's evaluation specification for the exact formula and parameters.

### 12.4 Inter-annotator agreement

Two annotators may select slightly different coordinates for the same landmark. A review process can measure coordinate distance, compare visibility decisions and identify systematic differences.

Agreement should be assessed relative to the task's tolerance and the landmark definition. A small coordinate difference may be acceptable for a broad landmark but unacceptable for a tiny mechanical feature.

### 12.5 Practical QA dimensions

Review:
- landmark identity and definition;
- coordinate placement;
- left/right consistency;
- visibility and occlusion status;
- object association;
- keypoint order and count;
- skeleton topology;
- coordinate bounds and coordinate frame;
- schema version and export integrity.

## 13. Annotation formats and tooling

Keypoints are represented differently across annotation tools and dataset formats. A project may store:
- a fixed ordered array of coordinate pairs;
- coordinates with visibility values;
- named landmark objects;
- a skeleton definition and connection list;
- object-level keypoint records alongside bounding boxes and masks.

COCO keypoint annotations are a widely used example. They associate keypoint coordinates and visibility information with an object annotation and define category-level keypoint names and skeleton connections. The exact encoding must be read from the relevant COCO specification and API implementation.

Annotation platforms such as CVAT and Label Studio support various point, skeleton or keypoint workflows depending on the task configuration and version. Check the current platform documentation before designing a production export.

A reliable schema should document:
1. keypoint names and IDs;
2. keypoint order;
3. coordinate convention;
4. visibility encoding;
5. skeleton edges;
6. object association;
7. missing and out-of-frame representation;
8. schema version;
9. accepted value ranges;
10. export mapping.

## 14. Practical labs

These labs are included for the completed GeekHub Skills Lab curriculum. They can be attempted later using synthetic or properly licensed images.

### Lab 1 — Design a landmark schema

Design a 10–15 point schema for a fictional human pose task.

Tasks:
1. List each keypoint and assign a stable ID.
2. Write a precise placement definition for every point.
3. State the anatomical left/right convention.
4. Define required and optional landmarks.
5. Draw the skeleton connections.

Deliverable: a versioned schema document.

### Lab 2 — Coordinate placement

Use a synthetic 640 × 480 image with five known landmark locations.

Tasks:
1. Record each point in absolute pixel coordinates.
2. Convert each point to normalised coordinates.
3. Verify all coordinates are within the permitted range.
4. Explain how resizing the image affects absolute and normalised coordinates.

Deliverable: a coordinate table and calculation notes.

### Lab 3 — Visibility decisions

Create five scene descriptions with landmarks that are:
- fully visible;
- partially occluded;
- fully occluded;
- outside the image frame;
- visible but difficult to locate.

Tasks:
1. Assign the correct status under a clearly stated policy.
2. Explain whether coordinates should be recorded.
3. Identify cases that require escalation.

Deliverable: a visibility decision matrix.

### Lab 4 — Left/right and object association

Use a synthetic image description showing two people facing different directions.

Tasks:
1. Identify anatomical left and right for each person.
2. Assign separate object IDs.
3. Explain how you would prevent keypoints from being attached to the wrong person.
4. Check the skeleton connections.

Deliverable: an annotated decision sheet.

### Lab 5 — Keypoint QA audit

Review a deliberately flawed keypoint record containing:
- a left/right swap;
- one missing landmark;
- one coordinate outside the image;
- one incorrect skeleton edge;
- one hidden point marked visible.

Tasks:
1. Identify each error.
2. Explain its effect on training.
3. Propose a correction or escalation.
4. Create a short QA report.

Deliverable: an error log and corrected record.

### Lab 6 — Metric interpretation

A reference point is at (100, 120) and an annotated point is at (103, 124).

Tasks:
1. Calculate the Euclidean distance.
2. Explain how a PCK threshold would determine whether the point is correct.
3. Explain why a distance of four or five pixels may have different significance for different object sizes.
4. Describe one limitation of using a single average coordinate error.

Expected calculation:

    d = sqrt((103 - 100)^2 + (124 - 120)^2)
      = sqrt(9 + 16)
      = 5 pixels

Deliverable: calculations and a short interpretation.

## 15. Keypoint annotation checklist

Before submitting a keypoint task, confirm:

- [ ] I used the correct keypoint schema and version.
- [ ] Every required landmark has the correct name and ID.
- [ ] I followed the defined landmark placement rules.
- [ ] Anatomical left and right are consistent.
- [ ] Keypoints are associated with the correct object instance.
- [ ] Visibility, occlusion and out-of-frame states follow policy.
- [ ] Coordinates use the correct origin and units.
- [ ] Coordinates fall within the permitted range or use the approved missing-value representation.
- [ ] Keypoint order and count are correct.
- [ ] Skeleton connections match the approved topology.
- [ ] Any uncertainty has been documented or escalated.
- [ ] The exported record preserves the schema and coordinate values.

## 16. Knowledge check

### Questions

1. What is a keypoint?
2. How does a skeleton differ from a set of independent keypoints?
3. Why must a project define the meaning of a label such as “shoulder”?
4. What is the difference between anatomical left and viewer's left?
5. Why should an out-of-frame landmark not automatically be placed at the image boundary?
6. What is the difference between visible and occluded keypoints?
7. What additional information is represented in a 3D pose compared with a 2D pose?
8. What does PCK measure?
9. Why is a fixed keypoint order important?
10. Name three dimensions that should be checked during keypoint QA.

### Answer guide

1. A labelled coordinate representing a defined meaningful location on an object.
2. A skeleton defines connections or topology between keypoints; independent points do not necessarily define those relationships.
3. Different annotators may otherwise choose different physical locations, creating inconsistent labels.
4. Anatomical left/right refer to the subject's own sides; viewer's left/right refer to the screen observer's perspective.
5. Doing so fabricates a location and may misrepresent a point that lies outside the image.
6. A visible point can be located directly; an occluded point is hidden and must be handled according to the project policy.
7. 3D pose includes depth and uses a defined three-dimensional coordinate frame.
8. PCK measures the proportion of keypoints within a specified distance threshold of the reference, often normalised by object scale.
9. A coordinate in the wrong array position can be interpreted as a different landmark.
10. Any three of landmark identity, coordinate placement, left/right consistency, visibility, object association, keypoint order, topology and schema validity.

## 17. Completion criteria

A learner is ready to proceed when they can:

- explain keypoints, landmarks, skeletons and pose annotation;
- design a small, unambiguous keypoint schema;
- place and convert image coordinates correctly;
- distinguish anatomical left/right from viewer perspective;
- apply visibility and out-of-frame rules;
- explain 2D and 3D coordinate frames;
- identify common annotation errors;
- interpret basic coordinate error and PCK;
- produce a concise keypoint QA report.

## 18. Key takeaways

1. Keypoints represent meaningful, specifically defined locations.
2. A landmark schema makes placement consistent across annotators.
3. Skeletons define structural connections between points.
4. Anatomical side conventions must be explicit.
5. Visibility and occlusion policies must be followed rather than guessed.
6. Coordinate systems and keypoint order are part of the dataset contract.
7. 2D and 3D pose require different coordinate information.
8. Quality review must check both point placement and semantic meaning.

## 19. Further reading

Use official documentation and specifications when implementing real annotation workflows:

- COCO dataset and keypoint format: https://cocodataset.org/
- COCO API: https://github.com/cocodataset/cocoapi
- CVAT documentation: https://docs.cvat.ai/
- CVAT dataset formats: https://docs.cvat.ai/docs/dataset_management/formats/
- Label Studio documentation: https://labelstud.io/guide/
- Detectron2 keypoint and pose documentation: https://detectron2.readthedocs.io/

Check the current documentation for the exact version, schema and export behaviour used by your project.

---

**Next lesson:** Module 04, Lesson 07 — Visual Attributes, Relationships and Complex Scenes.
