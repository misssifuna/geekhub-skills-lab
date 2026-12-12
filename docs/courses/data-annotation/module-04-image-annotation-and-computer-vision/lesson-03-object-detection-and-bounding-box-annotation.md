# Module 04 · Lesson 03: Object Detection and Bounding-Box Annotation

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 04 — Image Annotation and Computer Vision  
**Lesson:** 03  
**Estimated study time:** 100–130 minutes  
**Prerequisites:** Module 04, Lessons 01–02  
**Practice data:** Synthetic examples and properly licensed images only

## 1. Purpose

Image classification tells us what an image represents. Object detection goes further: it identifies individual objects and records where they appear.

A detection dataset usually contains images, object categories and geometric locations. A model trained on this data may later be expected to find cars in a road scene, identify products on a shelf, locate defects on a manufactured item or detect animals in wildlife photographs.

The annotator's responsibility is to create accurate, consistent object-level labels. A box that is too loose, too tight, attached to the wrong class or missing entirely can weaken the usefulness of the dataset.

**Object detection annotation** is the process of identifying eligible object instances in an image, assigning each instance a defined class and recording its location using a specified geometric representation—commonly an axis-aligned bounding box.

The central principle is: **every eligible visible instance must be represented according to the same class, visibility and boundary rules.**

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Explain object detection and distinguish it from image classification and segmentation.
2. Identify object instances and distinguish them from object categories.
3. Apply inclusion, exclusion, visibility and minimum-size rules.
4. Draw accurate axis-aligned bounding boxes.
5. Interpret common bounding-box coordinate formats.
6. Convert between corner coordinates, width-height coordinates and normalised centre coordinates.
7. Handle overlapping objects, occlusion, truncation, crowds and difficult boundaries.
8. Understand rotated bounding boxes and when they may be appropriate.
9. Design and validate a basic object-detection annotation record.
10. Apply quality review methods to detection annotations.

## 3. Object detection: concepts and vocabulary

### 3.1 Object class versus object instance

An **object class** is a category, such as car, person, bottle or chair.

An **object instance** is one specific occurrence of that class in an image.

If a photograph contains four chairs, there is:
- one class: CHAIR;
- four object instances: each chair is a separate instance.

Object detection normally records every eligible instance separately.

### 3.2 Detection versus classification

| Image classification | Object detection |
|---|---|
| Describes the image as a whole | Describes individual object instances |
| May assign one or more image-level labels | Assigns a class to each detected instance |
| Does not require object coordinates | Requires a location for each instance |
| Example: image contains three cars | Example: three car boxes, each with its own coordinates |

A photograph can be labelled **CAR_PRESENT** by classification even if the car is tiny in the background. A detection task may impose a minimum visible-size threshold or require all identifiable cars. The task brief determines the rule.

### 3.3 Detection versus segmentation

A bounding box marks a rectangular region around an object. Segmentation marks the object's visible pixels or boundary more precisely.

A box is efficient and widely used, but it includes background around irregular objects. A segmentation mask is more detailed and generally requires more annotation effort.

## 4. Define the detection task before drawing

Before annotation begins, the brief should answer:

- Which classes are in scope?
- What counts as an object instance?
- Should every visible instance be labelled?
- Are partly visible objects included?
- What is the minimum size or visibility threshold?
- Should difficult or uncertain objects receive an ignore label?
- Are reflections, pictures of objects or toy objects included?
- How should groups or crowds be represented?
- Should boxes follow visible boundaries or estimated full-object extents?
- Are axis-aligned or rotated boxes required?
- What coordinate format and export schema must be used?

A good annotator does not invent answers to these questions while working.

### Example task specification

**Project:** Northstar retail shelf detection (fictional)  
**Allowed classes:** BOTTLE, BOX, CAN, JAR  
**Unit:** Each distinct physical product instance visible in the image  
**Geometry:** Axis-aligned bounding box around the visible extent  
**Occlusion:** Label recognisable partially occluded products; box only the visible extent  
**Truncation:** Label recognisable objects cut by the image boundary; box the visible extent  
**Uncertain class:** Use REVIEW_REQUIRED; do not guess  
**Minimum size:** Objects shorter than 12 pixels in either dimension are excluded unless the project lead approves an exception  
**Out of scope:** Printed pictures of products on posters and product illustrations on packaging

These rules are illustrative. A real project must approve its own class and boundary definitions.

## 5. Identifying object instances

### 5.1 Count instances, not categories

If an image contains:
- two bottles;
- one box;
- three cans;

then the detection output contains six object instances, assuming all meet the task criteria.

Do not create one large box around all bottles unless the task specifically asks for group-level annotation.

### 5.2 Distinguish separate objects that touch

Two objects may touch or overlap. Determine whether they are separate instances using visible evidence and the project definition.

Examples:
- Two cans standing side by side: normally two instances.
- A stack of books: each book may be a separate instance if boundaries are distinguishable and the task requires individual books.
- A pile of indistinguishable small objects: may require a crowd/group rule or escalation.

### 5.3 Duplicate-looking objects and reflections

A mirror may show a reflection of an object. A poster may contain a photograph of a product. A screen may show a picture of a car.

The task must define whether depictions and reflections count. Do not automatically treat every visible representation as a physical object instance.

### 5.4 Minimum size and recognisability

Small objects can be difficult to label consistently. A minimum-size threshold can improve reliability, but it must be defined and applied consistently.

Size alone is not the same as recognisability. A small object may be clear; a large object may be blurred or heavily obscured.

Follow both the size rule and the class-confidence or uncertainty rule.

## 6. Drawing axis-aligned bounding boxes

An **axis-aligned bounding box (AABB)** is a rectangle whose sides are parallel to the image's horizontal and vertical axes.

The box is usually defined by two opposite corners.

### 6.1 Corner-coordinate format: xyxy

A common representation is:

- x_min: left edge;
- y_min: top edge;
- x_max: right edge;
- y_max: bottom edge.

Example:

- x_min = 120
- y_min = 80
- x_max = 420
- y_max = 380

Then:
- width = 420 − 120 = 300 pixels;
- height = 380 − 80 = 300 pixels.

The box is 300 × 300 pixels.

### 6.2 Top-left plus width and height: xywh

Another representation stores:
- x = left edge;
- y = top edge;
- width;
- height.

For the same box:

**[120, 80, 300, 300]**

Do not confuse xywh with xyxy. In xywh, the third and fourth values are dimensions, not the right and bottom edges.

### 6.3 Centre plus width and height

Some formats use:
- x_center;
- y_center;
- width;
- height.

For the same box:
- x_center = (120 + 420) / 2 = 270;
- y_center = (80 + 380) / 2 = 230;
- width = 300;
- height = 300.

The absolute centre representation is:

**[270, 230, 300, 300]**

### 6.4 Normalised centre coordinates

Some training formats divide the centre and dimensions by the image width and height.

Assume the image is 900 × 600 pixels.

- x_center_norm = 270 / 900 = 0.30
- y_center_norm = 230 / 600 ≈ 0.3833
- width_norm = 300 / 900 ≈ 0.3333
- height_norm = 300 / 600 = 0.50

The normalised record is approximately:

**[0.30, 0.3833, 0.3333, 0.50]**

A common YOLO-style detection row is:

**class_id x_center y_center width height**

The exact format, class-ID mapping and normalisation convention must be confirmed for the intended model or export format.

### 6.5 Coordinate conversion reference

| Format | Values | Interpretation |
|---|---|---|
| xyxy | [x_min, y_min, x_max, y_max] | Opposite corners |
| xywh | [x, y, width, height] | Top-left plus dimensions |
| cxcywh | [x_center, y_center, width, height] | Centre plus dimensions |
| Normalised cxcywh | [cx/W, cy/H, w/W, h/H] | Centre and dimensions as image proportions |

Always declare the format in the dataset documentation. Four numbers alone do not tell a consumer how to interpret a box.

## 7. How to draw a high-quality box

A practical box-drawing procedure:

1. Inspect the entire image before drawing.
2. Identify the target instance and confirm its class.
3. Locate the visible object's outermost extent.
4. Place the left and top boundaries at the first visible edge.
5. Place the right and bottom boundaries at the last visible edge.
6. Include the visible object, not a large amount of surrounding background.
7. Avoid cutting off visible parts of the object.
8. Check that the box does not unintentionally include a neighbouring object.
9. Review the box at a suitable zoom level.
10. Save the annotation with the correct class and required attributes.

### Tight does not mean artificially exact

Some object boundaries are soft, transparent, reflective or partially blended into the background. The guideline should state how to handle these cases.

Do not make an annotation appear more precise than the image permits. Apply the agreed boundary convention consistently.

### Box around visible extent or full object?

For occluded objects, two common policies exist:

- **Visible-extent box:** encloses only the part that can be seen.
- **Amodal/full-object box:** estimates the object's full extent, including hidden portions.

These are not interchangeable. Amodal boxes require inference about hidden geometry and should only be used when explicitly required and supported by a defined convention.

## 8. Difficult detection cases

### 8.1 Occlusion

Occlusion occurs when one object blocks part of another.

Example: one bottle partly hidden behind a box.

If the bottle remains identifiable and the task requires visible-extent boxes, draw around the visible portion and apply the required occlusion attribute.

Do not guess the hidden boundary.

### 8.2 Truncation

Truncation occurs when an object extends beyond the image boundary.

Example: a can is partly cut off by the left edge of the photograph.

If the class is recognisable and the task includes truncated objects, annotate the visible portion and record truncation as required.

### 8.3 Overlapping objects

Boxes can overlap even when they refer to different instances. This is not automatically an error.

For two bottles standing close together:
- draw one box for each bottle;
- keep each box aligned to its own object;
- do not merge them into a single box;
- accept geometric overlap only where the visible shapes genuinely overlap under the chosen convention.

### 8.4 Crowds and dense groups

A crowd may contain many objects whose individual boundaries are difficult to distinguish.

The project might require:
- individual boxes for every distinguishable instance;
- one group-level region;
- an ignore region;
- a crowd attribute;
- escalation for impossible cases.

Do not substitute one policy for another.

### 8.5 Transparent and reflective objects

Glass bottles, windows and reflective packaging can have boundaries that are difficult to locate.

Use visible object edges and the task's boundary rules. Avoid drawing a box around a reflection as if it were a separate physical object unless the task defines it as an instance.

### 8.6 Irregular or rotated objects

An axis-aligned box may include substantial background around a diagonal object.

A **rotated bounding box** includes an orientation angle or another representation of a rotated rectangle. It can fit elongated or tilted objects more tightly.

Use rotated boxes only when:
- the task requires them;
- the annotation tool supports them;
- the export format preserves their geometry;
- downstream users expect the same representation.

### 8.7 Very small and blurred objects

If an object is below the minimum-size threshold or cannot be identified, follow the defined exclusion, ignore or review rule.

Do not assign a class based on a guess.

## 9. Annotation attributes

A bounding box may be accompanied by attributes that describe the instance.

Possible attributes include:

| Attribute | Example values | Meaning |
|---|---|---|
| visibility | visible, partially_occluded | How much of the object is visible |
| truncated | true, false | Whether the object crosses the image boundary |
| condition | intact, damaged | Visible physical condition, if in scope |
| orientation | upright, tilted | Defined visual orientation |
| difficult | true, false | Whether the instance is unusually hard to annotate |
| review_status | pending, accepted, rejected | QA state |

Only include attributes that have been defined and approved. Attribute values should be controlled, not free-form guesses.

## 10. Object-detection annotation schema

A production dataset usually needs a stable connection between images, categories and object instances.

### Core entities

**Image record**
- image_id;
- filename or asset reference;
- width and height;
- source or provenance reference;
- checksum or immutable version identifier, where required.

**Category record**
- category_id;
- category name;
- parent category, if applicable;
- definition or taxonomy version.

**Annotation record**
- annotation_id;
- image_id;
- category_id;
- bounding box;
- coordinate format;
- visibility and other approved attributes;
- annotator and guideline version;
- review state.

### Synthetic example

The following JSON illustrates a simple project-specific structure. It is not a universal export standard.

    {
      "image": {
        "image_id": "NS-IMG-031",
        "file_name": "shelf-031.jpg",
        "width": 900,
        "height": 600
      },
      "annotations": [
        {
          "annotation_id": "NS-ANN-001",
          "category_id": 1,
          "category": "BOTTLE",
          "bbox": [120, 80, 420, 380],
          "bbox_format": "xyxy_absolute",
          "visibility": "visible",
          "truncated": false
        },
        {
          "annotation_id": "NS-ANN-002",
          "category_id": 2,
          "category": "BOX",
          "bbox": [500, 150, 760, 430],
          "bbox_format": "xyxy_absolute",
          "visibility": "partially_occluded",
          "truncated": false
        }
      ],
      "guideline_version": "1.0",
      "review_status": "pending"
    }

This structure explicitly identifies the coordinate format and image dimensions. A production schema should also define category-ID mappings and required metadata.

## 11. Common object-detection dataset formats

Different tools and model frameworks use different formats. Conversion must preserve meaning, not merely produce a file that parses.

### 11.1 COCO-style format

COCO-style datasets commonly organise data into:
- images;
- annotations;
- categories.

An annotation links to an image and category and can include a bounding box and other fields.

A common COCO bounding-box convention is:

**[x_min, y_min, width, height]**

This is an absolute pixel format, not the normalised centre format used by many YOLO workflows.

### 11.2 YOLO-style detection format

A common YOLO detection label row contains:

**class_id x_center y_center width height**

The four geometric values are commonly normalised relative to image dimensions. Class IDs refer to a dataset-specific ordered class list.

The category mapping must remain stable between training, validation and test datasets.

### 11.3 CVAT native format

CVAT supports multiple annotation geometries and attributes. Its image format represents boxes using top-left and bottom-right coordinates and stores image dimensions in the image record.

The supported export formats depend on the task and the desired downstream use.

### Format comparison

| Format or convention | Typical box representation | Important caution |
|---|---|---|
| Project-specific xyxy | x_min, y_min, x_max, y_max | Confirm absolute versus normalised |
| COCO | x, y, width, height | Absolute pixel values in common COCO use |
| YOLO detection | class, centre x, centre y, width, height | Commonly normalised |
| CVAT image XML | xtl, ytl, xbr, ybr | Confirm image dimensions and export version |

Never copy coordinate values from one format to another without conversion.

## 12. Bounding-box validation and quality assurance

### 12.1 Structural validation

For every box:
- all required values are present;
- values are numeric and finite;
- width and height are positive;
- the box lies within the permitted image bounds;
- the class ID exists;
- the referenced image exists;
- the annotation ID is unique;
- the coordinate format is declared.

For xyxy:
- x_min < x_max;
- y_min < y_max;
- x_min and y_min are not below zero;
- x_max does not exceed image width;
- y_max does not exceed image height.

### 12.2 Completeness validation

Check:
- all eligible target instances were considered;
- no required object was missed;
- no out-of-scope item was incorrectly labelled;
- duplicate annotations are not present;
- group and crowd rules were applied consistently.

### 12.3 Geometric review

Reviewers should ask:
- Does the box enclose the intended instance?
- Is it reasonably tight under the guideline?
- Does it include visible object parts?
- Does it include too much background?
- Does it overlap another box for a defensible reason?
- Is the box consistent with similar examples?

### 12.4 Inter-annotator review

A project may assign the same images to multiple annotators to measure consistency.

Disagreements may concern:
- whether an object is present;
- which class applies;
- whether two visible regions are one object or two;
- whether a box is sufficiently tight;
- whether an occlusion or truncation attribute is required.

Review the guideline and evidence before deciding which annotation to accept. If the rule is unclear, adjudication should clarify it for future work.

### 12.5 Intersection over Union (IoU)

Intersection over Union (IoU) is a common measure of overlap between two boxes.

**IoU = area of intersection ÷ area of union**

- Intersection: the area shared by both boxes.
- Union: the total area covered by either box.

IoU ranges from 0 to 1:
- 0 means no overlap;
- 1 means the boxes match exactly.

Example:
- Area of box A = 100 × 100 = 10,000.
- Area of box B = 100 × 100 = 10,000.
- Intersection = 60 × 100 = 6,000.
- Union = 10,000 + 10,000 − 6,000 = 14,000.
- IoU = 6,000 ÷ 14,000 ≈ 0.4286.

IoU can help compare a predicted box with a reference box. A project may set an IoU threshold for evaluation, but the threshold depends on the application. It is not a universal rule for deciding whether every human annotation is acceptable.

### 12.6 Detection metrics

Object-detection evaluation commonly combines:
- class correctness;
- overlap between predicted and reference boxes;
- confidence scores;
- precision and recall;
- average precision (AP);
- mean average precision (mAP).

The evaluation protocol must define the IoU thresholds, class averaging and handling of ignored or crowd regions. A metric value is meaningful only in the context of its evaluation protocol.

## 13. Worked example: Northstar shelf detection

Northstar is a fictional retail dataset project. Its task is to detect bottles and boxes on shelves.

**Image:** NS-IMG-041  
**Dimensions:** 1000 × 700 pixels  
**Allowed classes:** BOTTLE, BOX  
**Rule:** Label every recognisable instance. Use visible-extent boxes for occluded items.

### Synthetic scene description

The image contains:
- Bottle A, fully visible.
- Bottle B, partly hidden behind Bottle A.
- Box C, fully visible.
- A printed photograph of a bottle on a poster.

### Step 1: Identify eligible instances

- Bottle A: eligible physical object.
- Bottle B: eligible physical object if recognisable.
- Box C: eligible physical object.
- Poster image: excluded under this task's physical-object rule.

### Step 2: Create separate annotations

| ID | Class | x_min | y_min | x_max | y_max | Visibility |
|---|---|---:|---:|---:|---:|---|
| ANN-01 | BOTTLE | 100 | 150 | 220 | 480 | visible |
| ANN-02 | BOTTLE | 195 | 190 | 280 | 470 | partially_occluded |
| ANN-03 | BOX | 400 | 250 | 760 | 560 | visible |

These are synthetic coordinates for teaching. In a real project, they must be measured from the actual image.

### Step 3: Review overlapping boxes

The two bottle boxes overlap. That is not automatically a mistake because the bottles overlap visually.

The annotator should check that:
- each box refers to a distinct bottle;
- neither box has been drawn around both bottles;
- the visible boundaries are represented according to the guideline;
- the poster image has not been incorrectly labelled.

### Step 4: Validate geometry

For each box:
- x_min is smaller than x_max;
- y_min is smaller than y_max;
- coordinates fit within 1000 × 700;
- class and visibility values are approved.

### Step 5: Record uncertainty if needed

If Bottle B is too obscured to identify confidently, follow the project's review or uncertainty rule rather than forcing a BOTTLE label.

## 14. Practical lab: object detection and bounding boxes

These labs are part of the finished GeekHub Skills Lab curriculum. You do not need to complete them while reading the notes.

### Lab A — Instance counting

A synthetic image description contains:
- three bottles;
- two boxes;
- one can;
- one printed image of a bottle on a poster.

The task labels physical products only.

Determine:
1. How many eligible instances exist?
2. How many instances belong to each class?
3. Why is the poster image excluded?
4. What additional rule would be needed if a mirror reflected one of the bottles?

**Deliverable:** An instance inventory with inclusion decisions and reasons.

### Lab B — Coordinate conversion

An image is 1200 × 800 pixels. A box is represented in xyxy as:

- x_min = 240;
- y_min = 160;
- x_max = 600;
- y_max = 520.

Calculate:
1. width and height;
2. centre x and centre y;
3. xywh representation;
4. normalised centre x and y;
5. normalised width and height.

**Deliverable:** A calculation sheet showing each formula and the declared coordinate convention.

### Lab C — Draw boxes from an image

Using a properly licensed practice image with at least five clearly visible objects:
1. identify the allowed classes;
2. assign a unique instance ID to each eligible object;
3. draw one axis-aligned box per instance;
4. record any occlusion or truncation;
5. review boxes at both normal and enlarged zoom.

**Deliverable:** An annotated image and a table of instance labels and coordinates.

### Lab D — Difficult cases decision log

For each case, determine the appropriate action under a clearly stated policy:

1. A bottle is partly hidden behind a box.
2. A can is cut off by the image edge.
3. Two similar bottles touch.
4. A poster contains a photograph of a bottle.
5. A distant object may be a bottle but is only 7 pixels high.
6. A mirror shows a second apparent bottle.

**Deliverable:** A decision log stating evidence, inclusion decision, geometry rule and escalation need.

### Lab E — Schema and format conversion

Create three synthetic object annotations and represent them in:
- xyxy absolute coordinates;
- xywh absolute coordinates;
- normalised centre coordinates.

Ensure that each representation describes the same boxes.

**Deliverable:** A conversion table and a note describing the intended target format.

### Lab F — Quality assurance report

Review this hypothetical batch:
- one box has x_min greater than x_max;
- one box extends beyond the image width;
- one object has the wrong class;
- one visible eligible instance is missing;
- two separate objects have been merged into one box;
- a record uses normalised values but declares absolute coordinates.

For each issue, identify:
- the validation or guideline rule;
- the likely impact;
- severity;
- corrective action;
- whether the guideline needs clarification.

**Deliverable:** A concise QA report.

## 15. Knowledge check

1. What is the difference between an object class and an object instance?
2. Why does object detection need more information than image classification?
3. What does an axis-aligned bounding box represent?
4. How does xyxy differ from xywh?
5. How do you convert an absolute box into normalised centre coordinates?
6. What is the difference between occlusion and truncation?
7. When can two valid object boxes overlap?
8. Why should annotators not estimate hidden object geometry unless instructed?
9. What is IoU and what does it measure?
10. Why must the coordinate format be declared?
11. What is the difference between COCO-style xywh and common YOLO-style normalised centre coordinates?
12. What should happen when a target object is too small or unclear to classify?

### Suggested answers

1. A class is a category; an instance is one specific occurrence of that category in an image.
2. Detection must identify each instance and record its location.
3. A rectangle aligned to the image axes that encloses an object according to the task rule.
4. xyxy uses opposite corner coordinates; xywh uses a top-left point plus width and height.
5. Calculate the centre, divide centre x and width by image width, and centre y and height by image height.
6. Occlusion is obstruction by another object; truncation occurs when an object extends beyond the image boundary.
7. When distinct objects genuinely overlap in the image or their boxes overlap because of the defined visible geometry.
8. Hidden geometry is not directly visible evidence and estimates may be inconsistent.
9. IoU is intersection area divided by union area; it measures overlap between two regions.
10. The same sequence of numbers can mean different geometric quantities under different conventions.
11. COCO commonly stores absolute top-left x/y plus width/height; common YOLO detection rows store class ID and normalised centre x/y plus width/height.
12. Follow the defined ignore, uncertainty or review route; do not guess.

## 16. Completion criteria

A learner is ready to progress when they can:

- distinguish classes from instances;
- identify eligible objects under a written task brief;
- draw consistent axis-aligned boxes;
- calculate and convert common coordinate formats;
- recognise and handle occlusion and truncation;
- distinguish valid overlap from accidental merging;
- explain the purpose of IoU;
- validate geometry and annotation structure;
- document uncertainty and difficult cases;
- produce a basic object-detection annotation record.

## 17. Key terms

| Term | Meaning |
|---|---|
| Object detection | Identifying object instances and their locations |
| Object class | Category assigned to an object |
| Object instance | One specific occurrence of a class |
| Bounding box | Rectangular region enclosing an object |
| Axis-aligned box | Box whose sides are parallel to image axes |
| Rotated box | Box that includes an orientation |
| xyxy | Coordinates of two opposite box corners |
| xywh | Top-left coordinate plus width and height |
| cxcywh | Centre coordinate plus width and height |
| Normalised coordinates | Coordinates scaled relative to image dimensions |
| Occlusion | Part of an object is hidden by another object |
| Truncation | Part of an object lies beyond the image boundary |
| IoU | Intersection area divided by union area |
| AP | Average precision under a defined evaluation protocol |
| mAP | Mean average precision across classes or thresholds, as defined by the protocol |

## 18. Further reading

Use current official documentation when configuring annotation tools or converting datasets. Export conventions can vary by format version and tool.

- **CVAT — Manual annotation and shapes:** https://docs.cvat.ai/docs/ — annotation modes and geometric tools, including rectangles, polygons, points and masks.
- **CVAT — COCO format:** https://docs.cvat.ai/docs/manual/advanced/formats/format-coco/ — COCO import/export support and annotation structure.
- **CVAT — Dataset formats:** https://docs.cvat.ai/docs/dataset_management/formats/ — comparison of supported export formats and annotation geometries.
- **COCO dataset:** https://cocodataset.org/#format-data — a widely used dataset format for object detection and instance segmentation.
- **Ultralytics detection datasets:** https://docs.ultralytics.com/datasets/detect/ — dataset organisation and detection label conventions.

## 19. Looking ahead

This lesson focused on rectangular object localisation. Boxes are useful, efficient and widely supported, but they do not always describe an object's shape precisely.

The next lesson moves from rectangles to more flexible boundaries.

**Module 04 · Lesson 04: Polygon Annotation and Object Boundaries** will examine polygon vertices, contour tracing, boundary conventions, complex shapes, holes, overlapping regions and polygon quality checks.

---

**GeekHub Skills Lab — Professional Data Annotation & AI Data Operations**  
**Module 04 · Lesson 03 complete**
