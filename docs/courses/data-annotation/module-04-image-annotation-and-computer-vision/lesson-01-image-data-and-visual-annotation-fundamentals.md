# Module 04 · Lesson 01: Image Data and Visual Annotation Fundamentals

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 04 — Image Annotation and Computer Vision  
**Lesson:** 01  
**Estimated study time:** 90–120 minutes  
**Prerequisites:** Module 02 fundamentals; Module 03 text annotation concepts are helpful  
**Practice data:** Synthetic descriptions and properly licensed images only

## 1. Purpose

Images are among the most common forms of data used to train and evaluate artificial intelligence systems. A computer vision model may need to recognise what an image contains, locate individual objects, distinguish object boundaries, identify important points or understand relationships between visible items.

Those tasks depend on reliable human-labelled examples.

**Image annotation** is the process of attaching structured labels, locations, boundaries, points or attributes to visual data according to a defined schema and set of guidelines.

This lesson introduces the visual data an annotator works with, the main families of image annotation, the coordinate concepts behind spatial labels and the quality decisions that make annotations useful.

The central principle is: **label what the image supports, using the task's definitions—not what you assume is probably present.**

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Explain image annotation and its role in computer vision.
2. Distinguish image-level, object-level, pixel-level and point-level annotation.
3. Identify common image properties, formats and sources of visual distortion.
4. Explain the difference between classification, detection, segmentation, keypoints and visual attributes.
5. Interpret image coordinates and bounding-box representations.
6. Recognise how resizing, cropping and orientation affect annotation geometry.
7. Describe the essential fields in an image annotation record.
8. Handle occlusion, truncation, ambiguity and uncertain visual evidence consistently.
9. Apply basic quality checks to labels and spatial annotations.
10. Identify privacy, consent, licensing and safe-handling responsibilities.

## 3. What is image annotation?

A digital image is represented as visual data. An annotation adds information that helps a person or machine interpret that data.

For example, a road-safety dataset might need annotators to:
- classify an entire image as containing a road scene;
- draw a box around each visible vehicle;
- outline the exact pixels belonging to a pedestrian;
- mark the position of a traffic-light lens;
- record whether a vehicle is partially hidden.

Each instruction describes a different annotation task. The correct output depends on the task brief and schema.

### Why image annotation matters

Annotated images can support:
- **Object recognition:** identifying objects such as cars, books or fruit.
- **Autonomous and assisted navigation:** locating road users, signs and obstacles.
- **Medical imaging research:** marking defined structures under appropriate clinical governance.
- **Retail analytics:** identifying products, shelves or stock conditions.
- **Agriculture:** detecting crops, weeds, pests or visible plant conditions.
- **Manufacturing:** identifying defects or checking component placement.
- **Document understanding:** locating text regions, tables, signatures or page elements.

Annotation does not automatically make a dataset accurate or fair. Poor definitions, unrepresentative samples and inconsistent labels can transfer errors into the model.

## 4. The image as data

Before annotating, understand what the source image contains and how it is stored.

### 4.1 Pixels and dimensions

A raster image is made of **pixels** (picture elements). Each pixel stores a value or set of values describing its colour or intensity.

An image that is 1,920 pixels wide and 1,080 pixels high has dimensions of 1920 × 1080.

- **Width:** number of pixel columns.
- **Height:** number of pixel rows.
- **Resolution:** in annotation work, often refers to pixel dimensions; in print contexts it may also refer to pixel density such as DPI.
- **Aspect ratio:** the proportional relationship between width and height.

For example, 1920 × 1080 has a 16:9 aspect ratio. A square image has a 1:1 ratio.

A larger image may preserve more detail, but size alone does not guarantee quality. Blur, noise, poor lighting and compression can make an image difficult to interpret.

### 4.2 Colour channels and colour spaces

Common image representations include:

| Representation | Description | Typical use |
|---|---|---|
| Grayscale | One intensity value per pixel | Monochrome imagery and some scientific tasks |
| RGB | Red, green and blue channels | General colour images |
| RGBA | RGB plus an alpha/transparency channel | Images requiring transparency |
| HSV | Hue, saturation and value | Some colour-based processing workflows |

An annotator normally labels what is visually presented by the approved tool. Do not assume that channel values or colour-space conversions are meaningful to the task unless the instructions say so.

### 4.3 Common image formats

| Format | Characteristics | Annotation considerations |
|---|---|---|
| JPEG/JPG | Common compressed photographic format | Lossy compression may introduce artifacts around edges |
| PNG | Supports lossless compression and transparency | Often useful for graphics and masks |
| TIFF | Can preserve high-quality image data and multiple variants | May be large or contain multiple pages/layers depending on workflow |
| WebP | Modern format supporting lossy and lossless compression | Confirm that the annotation platform handles it correctly |

A format conversion can alter image dimensions, colour or compression. The source should be preserved and any conversion documented.

### 4.4 Visual quality issues

Watch for:
- blur or motion blur;
- low light, glare or overexposure;
- shadows that resemble object boundaries;
- reflections that resemble additional objects;
- compression blocks or ringing artifacts;
- noise and grain;
- very small or distant objects;
- unusual camera angles;
- partial obstruction.

An annotator must not invent detail that is not visible. If a class cannot be determined confidently, follow the task's uncertainty or escalation rule.

## 5. Main image annotation task types

Different tasks describe different levels of visual information.

### 5.1 Image classification

Assign one or more labels to the entire image.

Example:
- Image: a photograph of a bicycle leaning against a wall.
- Label: **bicycle**.

Classification answers: **What does this image contain or represent?**

Common forms:
- **Single-label classification:** one class is selected from the allowed set.
- **Multi-label classification:** multiple applicable labels may be assigned.
- **Hierarchical classification:** a label is selected within a taxonomy, such as vehicle → bicycle.

The task must define whether labels are mutually exclusive and whether multiple labels are allowed.

### 5.2 Object detection and bounding boxes

Object detection identifies individual object instances and marks each with a rectangular bounding box.

A box is commonly represented by:
- top-left x and y coordinates;
- width and height.

Another representation uses:
- minimum x (x_min);
- minimum y (y_min);
- maximum x (x_max);
- maximum y (y_max).

The box should tightly contain the visible object according to the task's boundary convention. Do not include large amounts of unrelated background.

### 5.3 Semantic segmentation

Semantic segmentation assigns a class to each relevant pixel.

For example, every pixel belonging to a road may be labelled **road**, and every pixel belonging to a building may be labelled **building**.

Pixels belonging to two objects of the same class may share the same class label. The output focuses on class regions rather than preserving each object's identity.

### 5.4 Instance segmentation

Instance segmentation identifies each object separately, even when multiple objects belong to the same class.

For example, three visible apples receive three separate instance masks, even though all have the class **apple**.

### 5.5 Polygon annotation

A polygon is a sequence of connected points used to outline an object's visible boundary.

Polygons can represent irregular shapes more closely than rectangles. Guidelines should explain how tightly to follow edges, how to handle holes and whether to trace only visible portions.

### 5.6 Keypoint and landmark annotation

Keypoints are specific points on an object, person or structure.

Examples include:
- corners of a document;
- the centre of a wheel;
- defined joints in a human-pose dataset;
- landmarks on an animal's face.

A keypoint schema must define the meaning and order of every point, plus how to represent points that are hidden or outside the image.

### 5.7 Attributes and relationships

Attributes describe properties of an annotated object, such as:
- colour, where colour is relevant and reliably visible;
- condition (for example, damaged or intact);
- state (open or closed);
- orientation;
- visibility.

Relationships describe how labelled objects relate, such as:
- person **holding** umbrella;
- cup **on** table;
- vehicle **behind** another vehicle.

Only record attributes and relationships included in the task schema. Avoid assumptions about identity, intent, ownership or other facts that cannot be established visually.

### Comparing annotation levels

| Level | What is labelled? | Example output |
|---|---|---|
| Image-level | Entire image | image class = kitchen |
| Object-level | Individual object | box around each cup |
| Pixel-level | Regions of pixels | mask for road surface |
| Point-level | Defined locations | centre point of each wheel |
| Relationship-level | Connections between entities | cup on table |

## 6. Coordinate systems and bounding boxes

Spatial annotation requires a consistent coordinate convention.

### 6.1 Image origin and axes

A common image coordinate system uses:
- origin (0, 0) at the top-left corner;
- x increasing from left to right;
- y increasing from top to bottom.

This differs from the Cartesian coordinate system often taught in mathematics, where y usually increases upwards.

Always follow the annotation tool's displayed convention and the dataset specification.

### 6.2 Absolute coordinates

Absolute coordinates use pixel positions.

Suppose an image is 1000 pixels wide and 600 pixels high. A bounding box is recorded as:

- x_min = 100
- y_min = 80
- x_max = 400
- y_max = 300

Then:
- box width = 400 − 100 = 300 pixels;
- box height = 300 − 80 = 220 pixels.

The box is measured from the top-left corner of the image.

### 6.3 Normalised coordinates

Normalised coordinates express positions as proportions of image dimensions, commonly between 0 and 1.

For the same box:
- x_center = (100 + 400) / 2 = 250
- y_center = (80 + 300) / 2 = 190
- width = 300
- height = 220

For an image 1000 × 600:

- x_center_norm = 250 / 1000 = 0.25
- y_center_norm = 190 / 600 ≈ 0.3167
- width_norm = 300 / 1000 = 0.30
- height_norm = 220 / 600 ≈ 0.3667

A common normalised centre format is:

**class_id, x_center, y_center, width, height**

The exact order and whether values are normalised must be confirmed from the target format. Never assume that two tools use the same convention.

### 6.4 Geometry validation

For a box using x_min, y_min, x_max and y_max, basic validity checks include:

- x_min is less than x_max;
- y_min is less than y_max;
- coordinates fall within the permitted image bounds;
- width and height are positive;
- the box corresponds to the correct object;
- the box follows the guideline's boundary convention.

A mathematically valid box can still be a poor annotation if it encloses the wrong object or misses a substantial visible part.

## 7. Image transformations and annotation consistency

Image transformations can change where an object appears and therefore affect its annotation coordinates.

### 7.1 Resizing

Resizing changes image width and height. If an image is resized proportionally, coordinates scale by the same factor.

Example:
- Original image width: 1000 px.
- Resized width: 500 px.
- Scale factor: 0.5.
- An original x coordinate of 300 px maps to 150 px.

If width and height are resized by different factors, x and y coordinates must be scaled separately. Non-proportional resizing may distort the image.

### 7.2 Cropping

Cropping removes part of an image. Coordinates must be shifted relative to the new crop origin.

If a crop begins at (left = 100, top = 50), an original point at (300, 200) becomes:
- new x = 300 − 100 = 200;
- new y = 200 − 50 = 150.

Objects may become truncated or disappear entirely after cropping. The task must specify whether partially visible objects should still be labelled.

### 7.3 Rotation and orientation

Images may contain orientation metadata, such as EXIF orientation, that tells software how the image should be displayed.

If a platform displays a rotated image but the annotation data refers to the unrotated pixel array—or vice versa—coordinates can be wrong.

Before annotating:
1. Confirm the displayed orientation is correct.
2. Check whether the platform applies orientation automatically.
3. Ensure the annotation export uses the same orientation as the image asset.
4. Do not independently rotate or overwrite source files unless instructed.

### 7.4 Preserve source-to-annotation traceability

A robust workflow records the exact image version used for annotation. If an image is replaced, resized or recompressed, confirm whether previous annotations remain valid.

Record transformation details where the workflow requires them. Never silently substitute a modified image for the source asset.

## 8. Designing an image annotation schema

A schema defines the structure of the annotation output.

A simple object-detection record might contain:

| Field | Purpose | Example |
|---|---|---|
| image_id | Stable image identifier | IMG-0007 |
| file_name | Source filename | sample-0007.jpg |
| width | Image width in pixels | 1000 |
| height | Image height in pixels | 600 |
| annotation_id | Unique annotation identifier | ANN-001 |
| class | Object class | bicycle |
| bbox | Box coordinates in declared format | [100, 80, 400, 300] |
| bbox_format | Coordinate convention | xyxy_absolute |
| attributes | Approved object properties | {condition: intact} |
| annotator_id | Approved internal annotator reference | worker-014 |
| guideline_version | Rules applied | 1.2 |
| review_status | QA state | pending |

A production schema may also need:
- dataset and batch identifiers;
- source provenance and licensing status;
- timestamps;
- image checksum or immutable asset identifier;
- instance identifiers;
- polygon or mask references;
- keypoint names, order and visibility;
- reviewer and adjudication records;
- reason codes for rejected or unlabelled images.

Do not put personal data into annotation fields unless it is strictly necessary, authorised and governed by the relevant policy.

### Example: synthetic annotation record

The following JSON illustrates a single bounding-box annotation. It is an educational example, not a universal standard.

    {
      "image_id": "IMG-0007",
      "file_name": "sample-0007.jpg",
      "image_width": 1000,
      "image_height": 600,
      "annotations": [
        {
          "annotation_id": "ANN-001",
          "class": "bicycle",
          "bbox": [100, 80, 400, 300],
          "bbox_format": "xyxy_absolute",
          "attributes": {},
          "visibility": "visible"
        }
      ],
      "guideline_version": "1.2"
    }

The record is only interpretable because it declares the image dimensions and coordinate format. Without those definitions, a consumer might mistake the coordinates for x/y/width/height or normalised values.

## 9. Difficult visual cases and annotation judgement

### 9.1 Occlusion

An object is **occluded** when another object blocks part of it.

Example: a person standing behind a counter with only the upper body visible.

The task may require:
- a box around the visible portion;
- an estimated box around the full object;
- an occlusion attribute;
- a mask of visible pixels only.

These are different policies. Never estimate hidden geometry unless the instructions explicitly require it.

### 9.2 Truncation

An object is **truncated** when part of it extends beyond the image boundary.

Example: a vehicle is partly outside the right edge of the photograph.

Follow the specified rule for visible-region boxes and truncation flags.

### 9.3 Small or distant objects

A tiny object may be difficult to identify or outline precisely.

Guidelines should define:
- minimum size thresholds;
- whether the object should be labelled if recognisable;
- whether a difficult object receives an ignore or uncertain label;
- when to escalate.

Do not enlarge or sharpen an image in a way that changes the evidence without an approved workflow.

### 9.4 Reflections and shadows

A reflection in a mirror or glass surface may resemble a second object. A shadow may resemble an object or boundary.

Annotate the real object or the reflection only if the schema explicitly defines the relevant class. Do not label a shadow as an object simply because it has a similar outline.

### 9.5 Overlapping and touching objects

When two objects touch or overlap, determine whether the task expects:
- separate boxes;
- separate instance masks;
- one combined region;
- an occlusion or overlap attribute.

For instance segmentation, each object instance should remain distinguishable where the visible evidence permits.

### 9.6 Ambiguous class boundaries

A task might define separate classes such as **mug** and **cup**, or **van** and **truck**. If the image does not provide enough evidence to distinguish them, use the prescribed fallback or escalation process.

The annotation guideline—not personal preference—must define the class boundary.

### 9.7 Unknown versus absent

These are not the same:
- **Absent:** the target object is not present in the image.
- **Unknown/uncertain:** the annotator cannot determine whether the object is present or which class applies.
- **Not applicable:** the field does not apply to this item.

A schema should not collapse these states into one label unless that is an intentional design choice.

## 10. Worked example: Northstar visual inventory

Northstar is a fictional organisation preparing a small image dataset for a visual inventory pilot.

The task brief states:

- Identify visible reusable items in each image.
- Allowed classes: **chair**, **table**, **lamp**.
- Draw one tight rectangular box around each clearly visible instance.
- Label only visible evidence.
- If an item is partly hidden but still recognisable, annotate its visible extent and set visibility to **partially_occluded**.
- If the class cannot be determined, use **uncertain** and add a review note.
- Do not infer the material, brand, owner or value of an item.

### Synthetic image description

Image ID: NS-IMG-014  
Dimensions: 1000 × 600 pixels

The image description says:
- one chair is fully visible;
- one table is fully visible;
- a lamp is partly hidden behind the table;
- a framed picture is visible in the background but is not an allowed class.

### Step 1: Interpret the brief

The target classes are chair, table and lamp. The framed picture is not a target class and should not receive an object annotation.

### Step 2: Identify instances

There are three target instances:
1. Chair — visible.
2. Table — visible.
3. Lamp — partially occluded.

### Step 3: Record geometry

For this worked example, assume a reviewer has measured the following boxes from the displayed image:

| Instance | Class | x_min | y_min | x_max | y_max | Visibility |
|---|---|---:|---:|---:|---:|---|
| 1 | chair | 100 | 180 | 280 | 520 | visible |
| 2 | table | 350 | 260 | 760 | 500 | visible |
| 3 | lamp | 690 | 100 | 820 | 280 | partially_occluded |

These coordinates are synthetic teaching values. In a real task, boxes must be drawn against the actual source image, not inferred from a written description.

### Step 4: Review the decisions

- Is every allowed visible instance included?
- Was the non-target framed picture excluded?
- Does each box enclose the correct visible object?
- Was the lamp's visibility state recorded?
- Did the annotator avoid guessing hidden portions?

### Step 5: Document uncertainty

If the partly hidden object could be either a lamp or another object, the annotator should not force a lamp label. They should use the defined uncertainty route and request review.

## 11. Image annotation workflow

A disciplined workflow reduces avoidable errors.

1. **Receive the task brief.** Confirm objective, target classes, exclusions, geometry rules and output format.
2. **Verify the image batch.** Check filenames, image IDs, dimensions, orientation, readability and duplicates.
3. **Review the schema and guidelines.** Confirm class definitions, coordinate conventions, visibility rules and escalation codes.
4. **Annotate the image.** Apply only the required labels and spatial marks.
5. **Check completeness.** Ensure all eligible objects or regions have been handled.
6. **Validate geometry.** Check coordinate bounds, positive dimensions and polygon/keypoint validity.
7. **Review difficult cases.** Flag ambiguity, occlusion, truncation and poor image quality.
8. **Submit for quality assurance.** Follow the required sampling, review and adjudication process.
9. **Export and verify.** Confirm that the output format, image references and schema version are correct.
10. **Preserve traceability.** Record approved versions, reviewer decisions and any changes.

## 12. Image annotation quality assurance

Quality is more than whether a label looks plausible.

### 12.1 Label correctness

Does the assigned class match the guideline and visible evidence?

### 12.2 Completeness

Were all eligible objects or regions annotated? Were excluded objects correctly left out?

### 12.3 Geometric accuracy

Do boxes, polygons, masks or keypoints correspond to the correct visible object and boundaries?

### 12.4 Consistency

Would another trained annotator apply the same rule to a similar image?

### 12.5 Structural validity

Does the output:
- reference an existing image;
- use valid class identifiers;
- use the declared coordinate format;
- keep coordinates within allowed bounds;
- contain required fields;
- use valid polygon or keypoint structures?

### 12.6 Image integrity

Does the annotation correspond to the correct source image and version? Has the image been accidentally rotated, cropped or replaced?

### 12.7 Disagreement and adjudication

When annotators disagree:
1. identify the exact disputed decision;
2. compare each decision with the written guideline;
3. check whether the guideline is incomplete or ambiguous;
4. ask an authorised reviewer to adjudicate;
5. record the resolution;
6. update the guideline if the issue is likely to recur.

Do not resolve recurring disagreements by silently changing labels without documenting the rule.

### Basic quality checklist

- [ ] Correct image and version used.
- [ ] Image orientation checked.
- [ ] Only allowed classes used.
- [ ] Every eligible target instance considered.
- [ ] No unsupported assumptions added.
- [ ] Boxes and polygons follow the boundary convention.
- [ ] Keypoints follow the required order and visibility rules.
- [ ] Coordinates are valid and use the declared format.
- [ ] Occlusion, truncation and uncertainty are represented correctly.
- [ ] Required metadata and guideline version are present.
- [ ] Difficult cases are escalated or documented.
- [ ] Output can be traced to its source image.

## 13. Ethics, privacy, copyright and safe handling

Images can reveal more than the intended object. They may contain faces, vehicle registration plates, addresses, screens, documents, children, medical details or other sensitive information.

Professional annotators must:
- use only data they are authorised to access;
- follow the dataset's consent, licensing and permitted-use conditions;
- avoid downloading or sharing images outside approved systems;
- avoid attempting to identify people unless the task is explicitly authorised and lawful;
- follow policies for sensitive or distressing imagery;
- report accidental exposure of confidential information;
- avoid placing client images in public repositories, personal cloud storage or unapproved AI tools;
- retain only the data required by the approved workflow.

For teaching and portfolio work, use synthetic examples, public-domain material or images with a licence that permits the intended reuse. Attribution may still be required. A publicly viewable image is not automatically free to reuse.

## 14. Practical lab: visual annotation foundations

These labs are included in the finished curriculum for later use in GeekHub Skills Lab. You do not need to complete them while reading this lesson.

### Lab A — Identify the annotation task

For each task, identify whether it is image classification, object detection, semantic segmentation, instance segmentation, keypoint annotation or attribute annotation.

1. Assign the whole photograph the label **beach**.
2. Draw a separate rectangle around each visible dog.
3. Mark every pixel belonging to a river.
4. Give each of four visible oranges its own mask.
5. Mark the centre of each wheel on a bicycle.
6. Record whether each door is open or closed.

**Deliverable:** A table containing task description, annotation type and a one-sentence justification.

### Lab B — Coordinate calculation

An image is 800 × 400 pixels. A box has:
- x_min = 120;
- y_min = 40;
- x_max = 360;
- y_max = 240.

Calculate:
1. width and height in pixels;
2. centre x and centre y;
3. normalised centre x and y;
4. normalised width and height.

**Deliverable:** A calculation sheet that states the coordinate convention.

### Lab C — Schema design

Design a small schema for a dataset containing images of chairs, tables and lamps.

Your schema must identify:
- image ID and filename;
- image dimensions;
- annotation ID;
- class;
- bounding box;
- coordinate format;
- visibility;
- guideline version;
- review status.

**Deliverable:** A documented schema and two synthetic sample records.

### Lab D — Ambiguity and visibility

For each case, decide whether to annotate, mark uncertain, use a visibility attribute or escalate. Explain the guideline rule you would need.

1. A lamp is mostly hidden behind a chair.
2. A dark shadow resembles a second chair.
3. A small object at the edge of the image may be a lamp or a plant.
4. A table extends beyond the bottom edge of the image.
5. A reflection in a glass wall resembles a chair.

**Deliverable:** A decision log with evidence, action and rationale.

### Lab E — Quality review

Review a hypothetical batch in which:
- one box has negative width;
- one annotation uses an unknown class;
- one image has been rotated after annotation;
- one visible target object is missing;
- one record has no guideline version.

For each issue, identify the validation rule, likely impact and corrective action.

**Deliverable:** A concise QA report with severity and resolution.

## 15. Knowledge check

1. What is the difference between image classification and object detection?
2. How does instance segmentation differ from semantic segmentation?
3. In the common image coordinate system, where is the origin and which direction does y increase?
4. Why must a bounding-box record declare its coordinate format?
5. What happens to absolute coordinates when an image is resized?
6. How does cropping affect coordinate positions?
7. What is the difference between occlusion and truncation?
8. Why should an annotator avoid estimating hidden object boundaries unless instructed?
9. Name three quality checks for a bounding-box dataset.
10. Why is a publicly viewable image not automatically free to reuse?

### Suggested answers

1. Classification labels the image as a whole; detection identifies individual object instances and their locations.
2. Semantic segmentation labels pixels by class; instance segmentation also distinguishes separate objects of the same class.
3. The origin is at the top-left; y increases downward.
4. Because the same numbers can represent different geometries and scales under different conventions.
5. Coordinates must be scaled to the new image dimensions.
6. The crop's top-left offset must be subtracted from the original coordinates; objects may also become truncated or disappear.
7. Occlusion is obstruction by another object; truncation occurs when an object extends beyond the image boundary.
8. Hidden geometry is not visible evidence and may create invented labels.
9. Examples: coordinate bounds, positive box dimensions, correct class IDs, completeness, source-image matching and schema validation.
10. Copyright and licence terms still apply even when an image can be viewed online.

## 16. Completion criteria

A learner is ready to progress when they can:

- explain the major image annotation task types;
- distinguish image-level, object-level, pixel-level and point-level labels;
- calculate and interpret absolute and normalised bounding boxes;
- explain the effect of resizing, cropping and orientation changes;
- identify common difficult visual cases;
- design a basic image annotation record;
- apply the quality checklist;
- explain the privacy and licensing responsibilities of an image annotator.

## 17. Key terms

| Term | Meaning |
|---|---|
| Pixel | Smallest addressable element in a raster image |
| Image classification | Assigning one or more labels to an entire image |
| Object detection | Identifying object instances and their locations |
| Bounding box | Rectangular region enclosing an object |
| Semantic segmentation | Assigning classes to image pixels |
| Instance segmentation | Assigning pixel regions to individual object instances |
| Polygon | Connected points outlining a region |
| Keypoint | A defined point of interest on an object |
| Occlusion | An object is partly hidden by another object |
| Truncation | An object extends beyond the image boundary |
| Normalised coordinates | Coordinates expressed relative to image dimensions |
| Annotation schema | Structured definition of annotation fields and allowed values |

## 18. Further reading

Use the official documentation and specifications as technical references. Tool interfaces and supported formats may change, so consult the current documentation before using them in production.

- **COCO dataset format:** https://cocodataset.org/#format-data — widely used dataset structure for images, categories, bounding boxes and segmentation.
- **CVAT documentation:** https://docs.cvat.ai/ — annotation workflows for images and video, including shapes, tracks and export formats.
- **Label Studio documentation:** https://labelstud.io/guide/ — configurable image labelling interfaces and annotation templates.
- **Ultralytics dataset formats:** https://docs.ultralytics.com/datasets/ — practical examples of computer-vision dataset organisation and label formats.

## 19. Looking ahead

This lesson established the foundations: image data, annotation task families, coordinate systems, schemas, difficult visual cases and quality controls.

The next lessons will examine individual visual annotation tasks in greater depth, beginning with **image classification and label taxonomies**. You will learn how to design class labels, distinguish single-label from multi-label tasks, handle hierarchical categories and make consistent classification decisions.

---

**GeekHub Skills Lab — Professional Data Annotation & AI Data Operations**  
**Module 04 · Lesson 01 complete**
