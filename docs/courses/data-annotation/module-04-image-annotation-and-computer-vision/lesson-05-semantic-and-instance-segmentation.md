# Module 04 · Lesson 05: Semantic and Instance Segmentation

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 04 — Image Annotation and Computer Vision  
**Lesson:** 05  
**Estimated study time:** 120–150 minutes  
**Prerequisites:** Module 04, Lessons 01–04  
**Practice data:** Synthetic examples and properly licensed images only

## 1. Purpose

In object detection, an annotator identifies objects and marks their approximate locations. In polygon annotation, the annotator traces an object's contour. **Image segmentation** goes further: it assigns image pixels to meaningful regions.

Segmentation is important when a system must understand not only that an object exists, but exactly which pixels belong to it. Examples include separating a pedestrian from a road scene, identifying crop leaves in an agricultural image, outlining a tumour region in appropriately governed medical datasets, distinguishing products on a shelf, or measuring the area covered by a damaged surface.

This lesson focuses on two foundational approaches:

- **Semantic segmentation:** assign a class to each relevant pixel. Pixels belonging to the same class share the same class label, even when they come from different physical objects.
- **Instance segmentation:** identify individual object instances and assign each instance its own identity or mask, even when multiple objects share the same class.

The central distinction is simple: **semantic segmentation answers “what class is this pixel?”; instance segmentation also answers “which individual object does this pixel belong to?”**

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Explain image segmentation and its role in computer vision.
2. Distinguish semantic, instance and panoptic segmentation.
3. Explain class IDs, instance IDs, pixel masks and background labels.
4. Read and interpret a simple segmentation mask.
5. Annotate adjacent, overlapping, occluded and disconnected objects according to a task specification.
6. Understand binary, multiclass and multilabel mask concepts.
7. Explain how polygons can be rasterised into masks and how masks can be encoded.
8. Recognise common mask errors, including leakage, holes, missing regions and incorrect class assignment.
9. Apply quality checks to segmentation annotations.
10. Interpret common segmentation evaluation metrics and their limitations.

## 3. What is an image mask?

A **mask** is a representation that identifies which pixels belong to a particular class, region or object. A mask usually has the same spatial dimensions as the source image, although some model pipelines use lower-resolution masks that are later resized.

Consider a 6 × 8 image. A simplified binary mask might use:

- 1 = foreground object
- 0 = background

The mask is not the original photograph. It is a structured label map aligned with that photograph.

### 3.1 A tiny binary-mask example

Imagine a small synthetic image containing one leaf:

    0 0 0 0 0 0 0 0
    0 0 0 1 1 0 0 0
    0 0 1 1 1 1 0 0
    0 1 1 1 1 1 1 0
    0 0 1 1 1 1 0 0
    0 0 0 1 1 0 0 0

The 1s represent pixels assigned to the leaf. The 0s represent background. This is an intentionally simplified illustration; real masks follow the actual visible object boundary and image resolution.

### 3.2 Pixel alignment

A mask must align with its source image. If an image is cropped, resized, rotated or otherwise transformed, the corresponding mask must receive the same spatial transformation using an appropriate label-preserving interpolation method.

For categorical masks, nearest-neighbour interpolation is commonly used because it preserves discrete label IDs. Ordinary image interpolation can create new intermediate values that do not correspond to valid classes.

Always preserve:
- source image identity;
- image width and height;
- orientation and coordinate convention;
- transformation history;
- mask dimensions and class mapping.

## 4. Semantic segmentation

Semantic segmentation assigns a class label to every pixel in the area covered by the annotation task.

Suppose an image contains three cars and two pedestrians. A semantic mask may label all car pixels as CAR and all pedestrian pixels as PERSON. It does not necessarily distinguish Car A from Car B or Person A from Person B.

### 4.1 Class-level labelling

A semantic segmentation dataset may define classes such as:

| Class ID | Class name | Example pixels |
|---:|---|---|
| 0 | Background | Unlabelled scene/background |
| 1 | Road | Road surface |
| 2 | Vehicle | Cars, buses and motorcycles if grouped by policy |
| 3 | Person | Pedestrians |
| 4 | Vegetation | Grass, shrubs and trees if grouped by policy |

The exact IDs and meanings are project-specific. Never assume that class 0 always means background or that a particular numeric value has a universal meaning.

### 4.2 When semantic segmentation is useful

Semantic segmentation is appropriate when the task cares about the location and extent of categories rather than the identity of each object.

Examples:
- mapping road, pavement, buildings and vegetation in aerial imagery;
- identifying crop, soil and weed regions;
- separating water, land and clouds in satellite imagery;
- identifying broad tissue or anatomical regions in governed medical imaging projects;
- segmenting foreground materials in manufacturing inspection.

### 4.3 Semantic segmentation example

A synthetic street scene contains:
- one road;
- two cars;
- three pedestrians;
- trees along the pavement.

A semantic label map may assign every road pixel to ROAD, every car pixel to VEHICLE, every pedestrian pixel to PERSON and every tree pixel to VEGETATION.

If two cars touch visually, their pixels can still receive the same VEHICLE class. Semantic segmentation does not require a boundary between the two cars unless the task specification separately requires instance separation.

## 5. Instance segmentation

Instance segmentation identifies individual object occurrences. Objects can share a class while remaining separate instances.

In the street-scene example, the two cars both have class VEHICLE, but they receive different instance identities:

| Object | Class ID | Instance ID |
|---|---:|---:|
| Car A | 2 | 101 |
| Car B | 2 | 102 |
| Pedestrian A | 3 | 201 |
| Pedestrian B | 3 | 202 |
| Pedestrian C | 3 | 203 |

The IDs above are illustrative. Real projects may use other identifiers or encode each instance as a separate mask.

### 5.1 Why instance identity matters

Instance identity enables systems to:
- count objects reliably;
- track individual objects across video frames when combined with tracking labels;
- measure each object's area or shape;
- distinguish neighbouring objects of the same class;
- reason about object-level interactions;
- detect separate products, people, vehicles or defects.

### 5.2 Touching and overlapping objects

Two objects may touch, overlap in the image plane, or partially obscure one another.

Annotators must follow the project policy:
- If two visible objects touch, preserve their separate instance identities.
- If a boundary is visible, place the boundary between the correct instances.
- If one object occludes another, annotate the visible region unless the task explicitly requests amodal segmentation.
- Do not assign the same visible pixel to two mutually exclusive visible instances unless the schema explicitly supports overlapping masks.
- Do not invent hidden boundaries from assumptions.

### 5.3 Instance masks and IDs

An instance segmentation record usually needs a class label and a way to distinguish the object occurrence. Depending on the platform, an instance may be represented by:
- a separate binary mask;
- a polygon or set of polygons;
- a raster label map with instance IDs;
- an object record containing a mask reference and metadata.

A class ID and an instance ID are not interchangeable. The class says what kind of thing it is; the instance ID says which occurrence it is.

## 6. Panoptic segmentation: connecting the two approaches

**Panoptic segmentation** combines semantic and instance-level understanding in one representation.

It generally distinguishes:
- **Things:** countable object instances, such as people, cars, bicycles and animals.
- **Stuff:** amorphous or background-like regions, such as road, sky, grass, water and wall.

A panoptic annotation gives each pixel a semantic category and, for thing classes, an instance identity. Stuff regions are typically represented as category regions rather than separately counted object instances.

| Task | Pixel class? | Separate identity for same-class objects? | Typical target |
|---|---|---|---|
| Semantic segmentation | Yes | No | Class regions |
| Instance segmentation | Yes, as part of object labels | Yes | Individual object masks |
| Panoptic segmentation | Yes | Yes for thing instances | Unified scene understanding |

Do not use these terms interchangeably. A project specification should state which output is required.

## 7. Mask types and representation

### 7.1 Binary masks

A binary mask represents one foreground region against everything else. It is useful for one object or one target class at a time.

Example:
- 1 = leaf;
- 0 = not leaf.

A dataset may store one binary mask per object, or combine multiple masks in a structured container.

### 7.2 Multiclass masks

A multiclass mask stores a class ID at each pixel.

Example:
- 0 = background;
- 1 = road;
- 2 = vehicle;
- 3 = person.

Each pixel typically receives one class value in a mutually exclusive label map. The project must define how ambiguous or overlapping regions are resolved.

### 7.3 Instance-ID maps

An instance-ID map assigns an identifier to each object occurrence. A separate lookup table can map each instance ID to its class.

For example:

    Pixel value 0   -> background
    Pixel value 101 -> vehicle instance A
    Pixel value 102 -> vehicle instance B
    Pixel value 201 -> person instance A

A separate metadata table can map 101 and 102 to class VEHICLE, and 201 to class PERSON.

### 7.4 Multi-channel or overlapping masks

Some tasks allow a pixel to belong to more than one label channel. For example, one channel may represent a broad region while another marks a specific attribute or overlapping concept.

This differs from a single-channel mutually exclusive class map. Never force a multilabel task into a mutually exclusive representation unless the specification says to do so.

### 7.5 Polygon-to-mask conversion

Polygons can be rasterised into pixel masks. The conversion process must define:
- image dimensions;
- coordinate convention;
- polygon fill rule;
- treatment of holes and multiple rings;
- clipping at image boundaries;
- rounding and rasterisation behaviour.

The same polygon may produce slightly different edge pixels under different rasterisation rules. For consistent datasets, use the same tool and conversion settings or document the approved process.

## 8. Annotation workflow

A disciplined workflow helps prevent mask drift, inconsistent class assignment and accidental merging of instances.

1. **Read the specification.** Confirm classes, definitions, instance policy, background handling, occlusion rules and required output format.
2. **Open the correct source image.** Confirm image ID, orientation, dimensions and version.
3. **Inspect the full scene.** Identify all target classes and object instances before drawing.
4. **Choose the correct task mode.** Semantic, instance or panoptic segmentation must be explicit.
5. **Create regions or masks.** Use brush, polygon, smart segmentation or another approved tool.
6. **Assign class labels.** Select from the approved taxonomy; do not create informal labels.
7. **Assign instance identity where required.** Give each distinct object its own stable identity within the image or project scope.
8. **Refine boundaries.** Zoom in around edges, narrow structures, holes and contact points.
9. **Resolve occlusion according to policy.** Label visible pixels or follow the documented amodal rule.
10. **Review the overlay.** Toggle the mask over the source image and inspect for leakage, gaps and misalignment.
11. **Validate geometry and schema.** Check dimensions, IDs, allowed values and export compatibility.
12. **Save and conduct QA.** Record uncertainty and escalate unresolved ambiguity.

## 9. Boundary decisions and difficult scenes

### 9.1 Adjacent objects

Two objects of the same class may be adjacent. In semantic segmentation, a continuous class region may be acceptable if the specification does not require instance separation. In instance segmentation, each object needs its own mask or instance identity.

### 9.2 Occlusion

Occlusion occurs when one object hides part of another.

For visible-region segmentation:
- annotate only the visible pixels of the object;
- do not paint through the occluding object;
- preserve separate instance identities where the object remains identifiable;
- use an occlusion attribute if the schema requires one.

For amodal segmentation, the task may request the estimated full object extent, including hidden portions. This is a different annotation objective and must be explicitly specified. Annotators must not silently switch between visible and amodal policies.

### 9.3 Truncation

An object is truncated when it extends beyond the image boundary. Follow the project policy on whether to annotate the visible portion, mark truncation, or exclude the object. Never fabricate pixels outside the image.

### 9.4 Holes and internal regions

Some objects contain holes or openings, such as a handle, ring or frame. The annotation specification must say whether the hole is excluded from the object mask or included as part of a simplified region.

Some polygon formats support interior rings; others require separate polygons, raster masks or a different representation. Validate the export format rather than assuming holes will be preserved.

### 9.5 Thin and small structures

Examples include bicycle spokes, plant stems, cables, wires and narrow handles. These can disappear when zoomed out or when the mask is downsampled.

Use adequate zoom and follow minimum-width or minimum-area rules if provided. Do not exaggerate a structure simply to make it easier to annotate.

### 9.6 Disconnected components

A single semantic class can appear in many disconnected regions. A single object can also have disconnected visible components in some cases. The schema must clarify whether disconnected components share one instance identity or are represented separately.

## 10. Worked example: Northstar community garden

Northstar is a fictional community garden used throughout this course. A synthetic overhead image contains:
- three individual tomato plants;
- two patches of exposed soil;
- one irrigation pipe;
- a paved walkway.

### 10.1 Semantic segmentation specification

Classes:
- 0 = background / other;
- 1 = plant;
- 2 = soil;
- 3 = irrigation pipe;
- 4 = walkway.

Every pixel in the target region receives the appropriate class ID. All three plants share class ID 1. The semantic mask does not distinguish Plant A, Plant B and Plant C.

### 10.2 Instance segmentation specification

For the plant class, assign separate instance IDs:

| Plant | Class ID | Instance ID |
|---|---:|---:|
| Plant A | 1 | 11 |
| Plant B | 1 | 12 |
| Plant C | 1 | 13 |

The two soil patches may be treated as semantic regions if the task does not require individual soil-patch identity. The irrigation pipe may be represented as an instance if the project defines it as a countable object.

### 10.3 Annotation decision

Plant B partly overlaps Plant C in the camera view. The annotator checks whether the visible boundaries can be separated. If the specification is visible-region instance segmentation, only visible pixels are assigned to each plant. If the boundary cannot be determined confidently, the annotator records uncertainty and follows the escalation procedure instead of guessing.

### 10.4 Example structured record

A simplified illustrative record could look like this:

    {
      "image_id": "northstar-garden-001",
      "task_type": "instance_segmentation",
      "image_width": 1280,
      "image_height": 720,
      "annotations": [
        {
          "class_id": 1,
          "class_name": "plant",
          "instance_id": 11,
          "mask_ref": "mask-001",
          "visibility": "visible_region"
        },
        {
          "class_id": 1,
          "class_name": "plant",
          "instance_id": 12,
          "mask_ref": "mask-002",
          "visibility": "visible_region"
        },
        {
          "class_id": 1,
          "class_name": "plant",
          "instance_id": 13,
          "mask_ref": "mask-003",
          "visibility": "visible_region"
        }
      ]
    }

This is a teaching example, not a universal export schema. A production project must use its actual platform and dataset specification.

## 11. Common annotation errors

| Error | What it looks like | Why it matters | Prevention |
|---|---|---|---|
| Mask leakage | Label extends into background | False-positive pixels | Inspect edges at useful zoom |
| Under-segmentation | Part of object is missing | False-negative pixels | Trace the complete visible region |
| Over-segmentation | Neighbouring object included | Incorrect region and instance | Check boundaries and class rules |
| Merged instances | Two objects share one instance | Object count and identity become wrong | Review touching objects |
| Split instance | One object is assigned multiple IDs | Inflated instance count | Check object continuity and policy |
| Class confusion | Correct region, wrong class | Misleading training labels | Use taxonomy definitions |
| Misalignment | Mask shifted from image | Pixel labels become unreliable | Verify transforms and dimensions |
| Lost holes | Openings filled incorrectly | Shape and area become inaccurate | Follow hole policy and inspect export |
| Invalid ID | Unknown or duplicated instance ID | Broken dataset structure | Validate ID uniqueness and mapping |
| Interpolation artefacts | New label values appear | Corrupt categorical mask | Use label-preserving resampling |

## 12. Segmentation quality assurance and metrics

Segmentation quality must be reviewed visually and, where possible, quantitatively. No single metric captures every type of annotation error.

### 12.1 Intersection over Union

Intersection over Union (IoU), also called the Jaccard index, compares a predicted region with a reference region:

    IoU = Area of Intersection / Area of Union

An IoU of 1.0 means the two regions overlap perfectly. An IoU of 0 means they do not overlap.

IoU is widely used for semantic regions, instance masks and object detection boxes. The exact evaluation procedure depends on the task, class and matching rules.

### 12.2 Dice coefficient

The Dice coefficient measures overlap:

    Dice = 2 × Intersection / (Area of A + Area of B)

Dice and IoU are related but not identical. They are especially common in image segmentation evaluation. A high score does not guarantee that every boundary detail is correct, particularly for small or thin structures.

### 12.3 Pixel accuracy

Pixel accuracy is the proportion of evaluated pixels whose predicted class matches the reference class.

It can be misleading when classes are imbalanced. For example, if most pixels are background, a model can achieve high pixel accuracy while performing poorly on a small but important object class.

### 12.4 Precision and recall at pixel level

For a selected class:
- **Pixel precision:** of the pixels predicted as that class, how many are correct?
- **Pixel recall:** of the reference pixels for that class, how many were found?

Precision and recall help distinguish leakage from missing regions. They should be interpreted alongside class frequency and the task's risk profile.

### 12.5 Mean IoU

Mean IoU calculates IoU per class and averages the class scores according to the evaluation protocol. It reduces the dominance of large classes compared with overall pixel accuracy, but the exact treatment of absent classes and background must be documented.

### 12.6 Boundary quality

Two masks can have similar IoU but differ substantially along a thin or critical boundary. Boundary-focused metrics or visual boundary review may therefore be useful for applications where contour precision matters.

### 12.7 Human QA dimensions

A practical QA review should include:
- class correctness;
- completeness of the visible region;
- boundary accuracy;
- instance separation and identity;
- occlusion and truncation policy;
- mask-image alignment;
- schema validity;
- uncertainty and escalation records.

Use the metric specified by the project. Do not invent a universal acceptance threshold.

## 13. Data formats and platform considerations

Segmentation annotations can be stored in different ways:
- indexed PNG masks;
- one binary mask per class or instance;
- polygon or RLE representations;
- COCO-style annotation records;
- platform-specific formats such as CVAT exports;
- custom JSON records referencing mask files.

**COCO-style segmentation** commonly represents segmentation using polygon coordinates or run-length encoding (RLE), depending on the annotation and export. RLE can represent raster masks compactly. Format details and supported variants should be checked against the official specification and the platform's implementation.

Before selecting an export format, confirm:
1. whether it supports semantic, instance or panoptic segmentation;
2. how class IDs and category metadata are represented;
3. how instance IDs are represented;
4. whether masks use polygons, RLE or image files;
5. how holes and disconnected components are encoded;
6. how image dimensions and coordinate conventions are stored;
7. whether crowd or ignored regions are supported;
8. whether the receiving model pipeline can read the format without losing information.

A successful export is not necessarily a correct export. Re-import a sample and compare the rendered masks with the original annotations.

## 14. Practical labs

These labs are included for the completed GeekHub Skills Lab curriculum. They can be attempted later using synthetic or properly licensed images.

### Lab 1 — Read a binary mask

Create a small synthetic 10 × 10 grid containing one irregular foreground region. Mark foreground pixels as 1 and background pixels as 0.

Tasks:
1. Identify the foreground region.
2. Calculate the number of foreground pixels.
3. Describe where the boundary lies.
4. Explain how a one-pixel shift could affect a small object more than a large object.

Deliverable: a binary mask and a short explanation.

### Lab 2 — Semantic or instance?

Prepare five synthetic scene descriptions:
- three cars on a road;
- several leaves in a plant bed;
- one continuous road surface;
- two separate damaged patches on a wall;
- a crowd of pedestrians.

For each, decide whether semantic or instance segmentation is required. Explain what information would be lost if the other approach were used.

Deliverable: a decision table.

### Lab 3 — Build a class and instance mapping

Use the Northstar garden example.

Tasks:
1. Define class IDs for plants, soil, irrigation pipe and walkway.
2. Assign unique instance IDs to the three plants.
3. Decide whether soil patches need instance IDs.
4. Write down the rule for visible pixels when plants overlap.
5. Document background and ignored-region handling.

Deliverable: a short annotation specification.

### Lab 4 — Boundary review

Use a synthetic or properly licensed image containing an irregular object.

Tasks:
1. Create or inspect a mask.
2. Identify leakage, missing pixels, holes and boundary drift.
3. Review the object at both full-image and zoomed-in scales.
4. Record each issue with location, severity and proposed correction.

Deliverable: a segmentation QA report.

### Lab 5 — Occlusion and difficult cases

Create or select a scene with two partially overlapping objects of the same class.

Tasks:
1. Mark visible regions for each instance.
2. Identify the occluded area.
3. State whether the project is visible-region or amodal.
4. Explain what you would do if the hidden boundary could not be determined.
5. Record any uncertainty.

Deliverable: two instance masks and an uncertainty note.

### Lab 6 — Metric interpretation

Use the following illustrative pixel counts for one target class:

- True-positive pixels: 72
- False-positive pixels: 18
- False-negative pixels: 10

Tasks:
1. Calculate IoU.
2. Calculate Dice.
3. Calculate pixel precision.
4. Calculate pixel recall.
5. Explain why these values do not replace visual review.

Expected calculations:
- IoU = 72 / (72 + 18 + 10) = 0.72
- Dice = 144 / (144 + 18 + 10) = 0.80
- Precision = 72 / (72 + 18) = 0.80
- Recall = 72 / (72 + 10) ≈ 0.878

Deliverable: calculations with a brief interpretation.

## 15. Segmentation annotation checklist

Before submitting a segmentation task, confirm:

- [ ] I used the segmentation type required by the project.
- [ ] I followed the approved class taxonomy.
- [ ] Every required visible region is represented.
- [ ] I did not include unrelated background pixels.
- [ ] Touching objects have been handled according to instance policy.
- [ ] Occlusion and truncation follow the specification.
- [ ] Holes and disconnected components are represented correctly.
- [ ] Mask dimensions and image alignment are correct.
- [ ] Class IDs and instance IDs are valid.
- [ ] No unintended label values or interpolation artefacts exist.
- [ ] The exported format preserves required information.
- [ ] Uncertain cases have been documented or escalated.

## 16. Knowledge check

### Questions

1. What is the key difference between semantic and instance segmentation?
2. In a semantic mask, how are two cars of the same class normally labelled?
3. What does an instance ID identify?
4. What is panoptic segmentation intended to combine?
5. Why is nearest-neighbour interpolation commonly used for categorical masks?
6. What is the difference between visible-region and amodal segmentation?
7. Name two common mask errors and explain their effect.
8. What does IoU measure?
9. Why can pixel accuracy be misleading in an imbalanced dataset?
10. Why must an annotator inspect the export format rather than assume holes and disconnected regions will be preserved?

### Answer guide

1. Semantic segmentation assigns class labels to pixels; instance segmentation also distinguishes individual object occurrences.
2. Both cars normally receive the same semantic class ID, such as VEHICLE.
3. It identifies one particular object occurrence within the dataset's defined scope.
4. It combines semantic class labelling with instance identities for countable things, while also representing stuff regions.
5. It preserves discrete class IDs instead of creating blended values between labels.
6. Visible-region segmentation labels visible pixels; amodal segmentation attempts to represent the full object, including hidden portions, when explicitly required.
7. Mask leakage adds incorrect background pixels; under-segmentation omits object pixels. Other examples include merged instances and misalignment.
8. IoU measures the intersection area divided by the union area of two regions.
9. A dominant background class can produce a high overall accuracy even when smaller object classes are poorly segmented.
10. Different formats and tools support holes and disconnected regions differently; export conversion can lose information.

## 17. Completion criteria

A learner is ready to proceed when they can:

- explain semantic, instance and panoptic segmentation accurately;
- interpret binary, multiclass and instance-ID masks;
- distinguish class identity from instance identity;
- describe how to handle touching, overlapping and occluded objects;
- identify common mask and geometry errors;
- calculate and interpret basic IoU, Dice, precision and recall;
- explain why export-format validation is necessary;
- produce a concise segmentation QA report.

## 18. Key takeaways

1. Segmentation assigns labels to pixels, not merely rectangles or points.
2. Semantic segmentation identifies what class each pixel belongs to.
3. Instance segmentation additionally distinguishes individual object occurrences.
4. Panoptic segmentation unifies semantic regions and object instances.
5. Class IDs and instance IDs represent different kinds of information.
6. Annotation policy determines how to handle occlusion, holes, overlaps and disconnected components.
7. Visual inspection and schema validation are both essential.
8. Metrics are useful evidence, not substitutes for a clear specification and careful QA.

## 19. Further reading

Use official documentation and specifications when implementing real annotation workflows:

- COCO dataset and annotation format: https://cocodataset.org/
- COCO API and mask utilities: https://github.com/cocodataset/cocoapi
- CVAT documentation: https://docs.cvat.ai/
- CVAT dataset formats: https://docs.cvat.ai/docs/dataset_management/formats/
- Label Studio documentation: https://labelstud.io/guide/
- PyTorch semantic segmentation tutorial: https://pytorch.org/tutorials/intermediate/torchvision_tutorial.html

Check the current documentation for the exact version and export behaviour used by your project.

---

**Next lesson:** Module 04, Lesson 06 — Keypoints, Landmarks and Pose Annotation.
