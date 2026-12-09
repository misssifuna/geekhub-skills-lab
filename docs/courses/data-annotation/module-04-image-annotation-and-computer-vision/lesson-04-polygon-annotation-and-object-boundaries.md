# Module 04 · Lesson 04: Polygon Annotation and Object Boundaries

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 04 — Image Annotation and Computer Vision  
**Lesson:** 04  
**Estimated study time:** 110–140 minutes  
**Prerequisites:** Module 04, Lessons 01–03  
**Practice data:** Synthetic examples and properly licensed images only

## 1. Purpose

A bounding box tells a model roughly where an object is. A polygon can describe the object's visible outline much more closely.

This distinction matters when the shape itself is important: a leaf among other leaves, a product with an irregular silhouette, a road surface, a damaged region or an animal whose outline must be separated from the background.

**Polygon annotation** is the process of representing a region or object's boundary as an ordered set of connected points that form a closed shape. Each point is a vertex; the line between two consecutive vertices is an edge. The final edge closes the contour.

A polygon is not automatically a perfect representation of every object. It is a practical geometric approximation. The annotator must follow the task's boundary policy, choose an appropriate level of detail and avoid inventing invisible geometry.

The central principle is: **trace the boundary that the annotation specification asks you to represent—not the boundary you imagine might exist.**

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Explain polygon annotation and identify tasks that require it.
2. Distinguish bounding boxes, polygons, polylines and raster masks.
3. Describe vertices, edges, contours, rings and polygon interiors.
4. Trace visible object boundaries consistently.
5. Select an appropriate number and placement of vertices.
6. Handle concave shapes, thin objects, holes, disconnected parts, occlusion and truncation.
7. Recognise common geometric errors, including self-intersections and out-of-bounds points.
8. Explain how polygon annotations relate to segmentation masks.
9. Interpret a basic polygon annotation record and understand format limitations.
10. Conduct a polygon quality review using visual and geometric checks.

## 3. Choosing the right geometry

The correct annotation shape depends on what the task needs to learn.

| Geometry | What it represents | Typical use |
|---|---|---|
| Bounding box | Rectangular extent around an object | Object detection and coarse localisation |
| Polygon | Closed outline enclosing a region | Irregular object boundaries and segmentation workflows |
| Polyline | Open sequence of connected points | Roads, cables, routes and other linear structures |
| Raster mask | Pixel-level membership in a region | Semantic or instance segmentation |
| Keypoints | Specific landmark locations | Pose, facial landmarks and object reference points |

A polygon is suitable when the outline of an object or region matters. A polyline is suitable when the path matters but the area enclosed by a closed contour does not. A mask directly records which pixels belong to a region.

### 3.1 Bounding box versus polygon

Imagine a leaf lying diagonally on a plain background.

- A bounding box encloses the leaf in a rectangle and includes background in the corners.
- A polygon follows the leaf's outer contour and excludes most of that background.
- A raster mask assigns foreground/background membership at pixel level.

A polygon generally gives a more shape-aware annotation than a box, but it also takes more time and can introduce more opportunities for inconsistent decisions.

### 3.2 Polygon versus mask

A polygon is a vector-like boundary representation. A raster mask is a pixel grid in which pixels are assigned to an object or class.

A polygon may be rasterised into a mask. A mask may sometimes be converted into one or more polygons, but conversion can simplify or alter boundaries. Fine details, holes and disconnected regions may not survive every conversion or export format.

Do not assume that every annotation platform or dataset format handles interior holes, multiple disconnected contours or overlapping regions in the same way. Check the target schema and export specification.

## 4. Anatomy of a polygon

A polygon annotation commonly contains:

- **Vertex:** a coordinate point on the boundary.
- **Edge:** a straight segment joining consecutive vertices.
- **Contour:** the ordered path around the object's boundary.
- **Interior:** the region enclosed by the contour.
- **Exterior:** the area outside the polygon.
- **Ring:** a closed sequence of vertices. Some data models support an exterior ring and additional interior rings for holes.
- **Instance identity:** the identifier linking the shape to one particular object occurrence.
- **Class label:** the category assigned to the region or object.

A simple polygon can be written as an ordered list of coordinate pairs:

    [(x1, y1), (x2, y2), (x3, y3), ..., (xn, yn)]

The final point is connected back to the first point to close the contour. Some tools close the polygon automatically when the annotator finishes drawing; some data formats represent closure implicitly rather than repeating the first coordinate.

### 4.1 Coordinate system

For a raster image with width W and height H, the origin is commonly at the top-left:

- x increases from left to right.
- y increases from top to bottom.
- A point is represented as (x, y).
- Valid pixel locations depend on the coordinate convention used by the tool or schema.

For a continuous image coordinate convention, the image extent may be described from 0 to W horizontally and 0 to H vertically. For integer pixel indices, the final pixel index is W−1 and H−1. Do not mix these conventions. Follow the platform's documented rules.

### 4.2 Example: a simple leaf contour

For a synthetic 100 × 80 image, a simplified leaf outline might use:

    [(48, 8), (62, 18), (76, 35), (63, 54), (49, 70), (34, 55), (20, 36), (34, 18)]

These coordinates illustrate an ordered contour only. They are not a universal template for leaf annotation.

## 5. The polygon drawing workflow

Use a consistent workflow rather than drawing by instinct.

### Step 1: Read the annotation specification

Confirm:

- Which classes are in scope?
- Are annotators tracing visible pixels, estimated full objects or another defined boundary?
- Are shadows, reflections, transparent areas and attached accessories included?
- How should occlusion and truncation be handled?
- Are holes and disconnected parts supported?
- Is there a minimum object size or confidence threshold?
- Which geometry and export format are required?

Never silently invent a rule when the specification is unclear. Record the ambiguity and request clarification through the agreed escalation process.

### Step 2: Inspect the whole image

Before drawing, identify the object, its visible extent, nearby objects and possible occluders. Check whether the object is one instance or several.

### Step 3: Select the correct label and instance

Choose the exact class from the approved taxonomy. Create a separate instance record for each distinct object where the task requires instance-level annotation.

### Step 4: Zoom to a useful level

Zoom in enough to inspect edges without losing awareness of the object's overall shape. Very high zoom can make the annotator focus on tiny texture changes that are not part of the required boundary.

### Step 5: Place vertices strategically

Place vertices at meaningful changes in direction:

- corners and tips;
- extrema such as the topmost or leftmost point;
- concave indentations;
- sharp turns;
- transitions between straight and curved sections.

On a smooth curve, distribute points to approximate the contour without creating unnecessary vertices.

### Step 6: Close and inspect the polygon

Check that the polygon is closed, follows the intended boundary and encloses the correct region. Inspect the full image again, not only the zoomed-in segment.

### Step 7: Validate and save

Check geometry, class, instance identity, image bounds and any required attributes. Save the annotation and confirm that it appears correctly in the platform.

CVAT's polygon workflow, for example, supports manual point placement and polygon editing. Exact controls vary by tool and version. Consult the tool's current instructions rather than assuming keyboard shortcuts are universal.

## 6. Boundary tracing principles

### 6.1 Follow the specified visible boundary

Trace the visible object contour when the task specifies visible-region annotation. Do not draw through an occluding object simply because you believe the hidden part continues behind it.

Some projects instead require amodal annotation—the estimated complete shape, including hidden portions. This is a different task and must be explicitly specified.

### 6.2 Avoid including background

A polygon that extends beyond the object can contaminate the target region. At the same time, an overly tight polygon can cut off real object pixels.

The goal is not to make the polygon as small as possible. It is to represent the intended boundary accurately under the project rules.

### 6.3 Use enough vertices, not the maximum number

Too few vertices create crude, angular outlines. Too many vertices can trace image noise, increase file size and make annotations inconsistent.

A practical rule:

- Add a vertex where the boundary changes direction materially.
- Avoid adding vertices along a straight edge unless needed.
- Use more vertices around complex contours.
- Keep smooth sections smooth.
- Apply any project-specific point-count or simplification rules.

### 6.4 Distinguish object boundary from visual texture

A leaf vein, fabric pattern, printed design or shadow may appear as a line inside or beside an object. It is not necessarily an outer boundary.

Annotate the target class as defined, not every visually prominent feature.

## 7. Difficult shapes and special cases

### 7.1 Concave objects

A concave object has one or more inward indentations. A polygon must follow these indentations when they are part of the required outer boundary.

Do not replace a concave outline with a convex hull unless the task specifically requests a convex hull. A convex hull fills inward gaps and can include background.

### 7.2 Thin and elongated objects

Examples include cables, stems, narrow tools and branches. A polygon can represent their area, but it may be inefficient or unstable for extremely thin structures.

Check whether the task calls for a polygon, polyline, centreline or mask. Use the specified geometry.

### 7.3 Holes and interior regions

Some objects have genuine holes, such as a handle opening or the centre of a ring. Whether a hole should be represented depends on the annotation objective and format.

Possible approaches include:
- an exterior ring plus one or more interior rings, if supported;
- a raster mask with background pixels in the hole;
- separate component annotations, if the specification requires them.

Never assume that a list of polygon coordinates can represent holes without additional schema rules.

### 7.4 Disconnected components

One semantic class may appear in multiple disconnected regions. One physical object can also have separated visible components because another object blocks the middle.

Determine whether the dataset expects:
- one instance with multiple polygon components;
- multiple shapes linked to one instance;
- separate instances;
- a raster mask.

This is a schema and task-definition decision, not something each annotator should decide independently.

### 7.5 Overlapping objects

When two objects overlap, annotate each instance according to the project's visibility policy. Their polygons may overlap if the task allows full-object or independent visible-region representations. Some segmentation workflows require non-overlapping ownership of pixels.

Do not resolve overlaps by deleting valid parts of one object unless the specification says how overlapping pixels must be assigned.

### 7.6 Occlusion and truncation

- **Occlusion:** another object hides part of the target.
- **Truncation:** the target extends beyond the image boundary.

For visible-region annotation, trace only the visible portion. For amodal annotation, estimate the full boundary only under explicit instructions. If the visible evidence is insufficient, use the project's uncertainty or escalation label.

## 8. Geometry errors and validation

A polygon can look plausible at a glance and still be invalid or unusable.

| Error | What happens | Review action |
|---|---|---|
| Open contour | Boundary is not closed | Close the polygon |
| Self-intersection | Edges cross each other | Reorder or reposition vertices |
| Zero-area polygon | Points form a line or collapse to one location | Redraw with valid area |
| Out-of-bounds point | A vertex lies outside the permitted image extent | Correct coordinates |
| Wrong class | Geometry is attached to the wrong label | Correct the taxonomy label |
| Wrong instance | Shape is linked to the wrong object identity | Correct instance association |
| Missing region | Part of the required visible object is omitted | Add or repair geometry |
| Excess background | Polygon includes unrelated pixels | Tighten the contour |
| Over-tracing | Excessive points follow noise or texture | Simplify while preserving shape |
| Invalid hole representation | Target format cannot interpret the rings | Convert using the supported schema |

### 8.1 Geometric checks

A validation process may test:

1. The polygon has enough distinct points.
2. Its area is greater than zero.
3. Its coordinates follow the expected convention.
4. All points lie within allowed image bounds.
5. The contour is closed according to the format.
6. Edges do not self-intersect, unless the geometry model explicitly permits the relevant structure.
7. Ring orientation and hole conventions meet the target schema, if required.
8. Class and instance identifiers exist and are valid.

Automated checks can catch structural errors. They cannot reliably decide whether an annotator followed the correct visual boundary policy. Human review remains important.

## 9. Polygon simplification and resolution

### 9.1 Why simplification matters

A contour may contain many points that contribute little useful information. Simplification reduces redundant vertices while attempting to preserve the overall shape.

Over-simplification removes important corners and narrow features. Under-simplification can preserve noise and make the annotation difficult to manage.

Simplify only within the project's accepted tolerance. Never alter geometry merely to make the file smaller if doing so damages the target boundary.

### 9.2 Image resolution

The apparent accuracy of a polygon depends on image resolution and display quality. A boundary that is clear at full resolution may become ambiguous in a compressed preview.

Use the original approved image where possible. Do not sharpen, resize or otherwise alter source imagery unless the workflow permits it. If a resized image is used, coordinate transformations must be handled consistently.

## 10. Polygon annotation and segmentation

Polygon annotation is often used to create segmentation labels, but the terms are not identical.

- **Semantic segmentation** assigns a class to each relevant pixel. It does not necessarily distinguish two separate objects of the same class.
- **Instance segmentation** assigns pixels to individual object instances.
- **Panoptic segmentation** combines semantic and instance-level representation under a defined class and instance convention.

Polygons may be used as one representation for segmentation regions. A platform may rasterise polygons into masks for model training. A mask-based workflow may instead use brush tools and pixel-level editing.

A dataset's task definition determines whether the polygon represents an object instance, a semantic region or another target.

## 11. Data formats and annotation records

### 11.1 Conceptual polygon record

The following is an illustrative record, not a complete universal export schema:

    {
      "image_id": "synthetic-image-001",
      "annotation_id": "ann-0007",
      "instance_id": "instance-0002",
      "category": "leaf",
      "geometry_type": "polygon",
      "coordinates": [
        [48, 8],
        [62, 18],
        [76, 35],
        [63, 54],
        [49, 70],
        [34, 55],
        [20, 36],
        [34, 18]
      ],
      "visibility": "visible_region",
      "review_status": "pending"
    }

A production schema may use different field names, coordinate ordering, numeric types, category identifiers and segmentation conventions.

### 11.2 COCO and tool interoperability

COCO is widely used for object detection and instance segmentation. Its annotation structure supports segmentation representations such as polygons and run-length encoded masks. The exact structure depends on the annotation type and export settings.

CVAT supports polygon annotation and COCO import/export workflows. However, tool support does not mean every feature is preserved identically across every format. Validate exported files and inspect representative annotations after conversion.

Before delivering a dataset, confirm:
- the expected format and version;
- whether polygon or mask geometry is required;
- how multiple components and holes are represented;
- whether category IDs map correctly;
- whether image dimensions and coordinates match the source images;
- whether attributes and instance identifiers survive export.

## 12. Quality assurance and evaluation

### 12.1 Intersection over Union (IoU)

Intersection over Union compares the overlap between a predicted region and a reference region:

    IoU = Area(Intersection) / Area(Union)

IoU ranges from 0 to 1:
- 0 means no overlap;
- 1 means identical regions.

For polygon annotation, the shapes can be rasterised or compared using suitable geometric operations. The exact calculation depends on the evaluation implementation.

IoU is useful but incomplete. Two polygons can have a similar IoU while differing in a narrow boundary that matters to the application. Some projects therefore use boundary-sensitive measures or visual review in addition to region overlap.

### 12.2 Boundary quality

Reviewers should inspect:
- whether the contour follows the visible edge;
- whether corners and narrow structures are preserved;
- whether holes or disconnected regions are handled correctly;
- whether background leakage is present;
- whether the annotation is consistent with similar examples.

### 12.3 Inter-annotator agreement

When multiple annotators label the same image, compare their results using the project's chosen overlap or boundary metric. Investigate systematic differences.

Disagreement may indicate:
- unclear boundary rules;
- ambiguous images;
- different interpretations of occlusion;
- inconsistent class definitions;
- insufficient training.

Do not treat every disagreement as individual carelessness. First determine whether the instructions are clear and operational.

## 13. Worked examples

### Example A: Leaf on a plain background

**Task:** Create an instance polygon for each visible leaf.

**Decision process:**
1. Identify each separate leaf.
2. Select the LEAF class.
3. Trace the visible outer contour.
4. Place vertices at the tip, base and major changes in curvature.
5. Avoid following internal veins.
6. Inspect for background included between lobes or around the stem.

**Common mistake:** Drawing a rough oval that ignores the leaf's pointed tip and indentation.

### Example B: Product with a handle opening

**Task:** Annotate the outer silhouette of a synthetic kitchen mug.

**Decision process:**
1. Confirm whether the handle is part of the product instance.
2. Trace the external silhouette.
3. Check whether the handle opening must be represented as a hole.
4. Use the schema's supported hole or mask representation.
5. Do not fill the opening simply because the chosen polygon export cannot express it.

**Common mistake:** Treating the handle and cup as unrelated objects when the task defines them as one product.

### Example C: Partially hidden bicycle

**Task:** Annotate visible bicycle regions in a street image.

**Decision process:**
1. Identify the bicycle instance.
2. Determine whether the task is visible-region or amodal.
3. For visible-region annotation, trace visible bicycle components according to the project's connected-component policy.
4. Do not invent the hidden frame behind a parked car.
5. Mark occlusion if the schema includes that attribute.

**Common mistake:** Drawing an imagined complete bicycle outline through the occluder without an amodal instruction.

### Example D: Northstar distribution centre

**Scenario:** A synthetic training image shows a cardboard parcel on a sorting table. The project asks annotators to segment each parcel.

**Decision process:**
1. Select PARCEL.
2. Trace the visible outer boundary of each parcel.
3. Keep tape markings and printed labels inside the parcel region; they are not separate parcel boundaries.
4. If one parcel hides another, follow the visible-region policy.
5. Review the polygon at both normal and zoomed views.
6. Confirm instance IDs are unique within the image.

**Common mistake:** Including the parcel's cast shadow as part of its polygon.

## 14. Practical labs

These labs are included for the complete course curriculum. Use synthetic or properly licensed images. Follow the platform's task instructions and do not upload private client or learner data.

### Lab 1 — Trace a simple contour

**Objective:** Practise vertex placement and contour closure.

1. Use a synthetic image containing a simple leaf or irregular geometric shape.
2. Create one polygon.
3. Place vertices at tips and major direction changes.
4. Close the polygon.
5. Review the result at full-image and zoomed views.

**Deliverable:** One polygon record and a short note explaining why the vertices were placed where they were.

### Lab 2 — Compare a box and a polygon

**Objective:** Understand the difference between coarse localisation and boundary tracing.

1. Annotate one irregular object with a bounding box.
2. Annotate the same object with a polygon.
3. Compare the amount of background included.
4. Identify which task would benefit from each geometry.

**Deliverable:** A comparison note with one use case for each representation.

### Lab 3 — Handle difficult boundaries

**Objective:** Apply consistent rules to complex shapes.

Use synthetic examples of:
- a concave leaf;
- a thin cable;
- a mug with a handle opening;
- a partially occluded parcel.

For each image, record the boundary policy, geometry choice and any ambiguity requiring escalation.

**Deliverable:** Four short annotation decision records.

### Lab 4 — Detect geometry errors

**Objective:** Identify invalid polygon structures.

Review a prepared set containing:
- a self-intersecting polygon;
- an open contour;
- a polygon with an out-of-bounds vertex;
- a polygon with redundant points;
- a polygon attached to the wrong class.

For each, state the error and corrective action.

**Deliverable:** A geometry validation report.

### Lab 5 — Design a polygon schema

**Objective:** Translate annotation requirements into a consistent record.

Define fields for:
- image identifier;
- annotation identifier;
- instance identifier;
- category identifier;
- geometry type;
- coordinates;
- visibility or occlusion state;
- review status.

Document the coordinate convention and how the schema handles multiple components and holes.

**Deliverable:** A schema specification and one synthetic example record.

### Lab 6 — Conduct a quality review

**Objective:** Review polygon quality systematically.

Select five synthetic or properly licensed images. Review:
1. Class correctness.
2. Instance identity.
3. Boundary accuracy.
4. Geometry validity.
5. Occlusion and truncation policy.
6. Export compatibility.

**Deliverable:** A short QA report listing accepted annotations, corrections and unresolved policy questions.

## 15. Polygon annotation checklist

Before submitting an annotation, confirm:

- [ ] I used the correct class from the approved taxonomy.
- [ ] I identified the correct object instance.
- [ ] I followed the project's visible-region or amodal policy.
- [ ] The polygon follows the intended object boundary.
- [ ] Important corners, tips and indentations are represented.
- [ ] I did not include unrelated background, shadows or nearby objects.
- [ ] The contour is closed.
- [ ] The polygon has valid area and does not self-intersect.
- [ ] Coordinates follow the required convention and remain within image bounds.
- [ ] Holes and disconnected regions follow the target schema.
- [ ] I checked the annotation at both normal and zoomed views.
- [ ] The annotation can be exported in the required format.

## 16. Knowledge check

**1. What is the main difference between a polygon and a polyline?**  
A. A polygon is always rectangular.  
B. A polygon forms a closed region; a polyline is an open path.  
C. A polyline always contains more points.  
D. They are interchangeable.

**2. When should an annotator draw an object's hidden boundary?**  
A. Whenever the annotator can guess the object's shape.  
B. In every image with occlusion.  
C. Only when the task explicitly requires amodal annotation or another defined estimation policy.  
D. Never, under any circumstances.

**3. What is a vertex?**  
A. A class label.  
B. A point on the polygon boundary.  
C. A raster pixel value.  
D. An image identifier.

**4. Why can too many polygon vertices be harmful?**  
A. They always change the class label.  
B. They can trace noise, create inconsistency and increase complexity.  
C. They automatically convert a polygon into a box.  
D. They remove occlusion.

**5. What does a self-intersection mean?**  
A. The polygon overlaps a different object.  
B. One or more polygon edges cross each other.  
C. The image is out of focus.  
D. The polygon has a hole.

**6. Does every polygon format represent holes and disconnected components in the same way?**  
A. Yes.  
B. No; support and representation depend on the schema and tool.  
C. Only when the image is square.  
D. Only for bounding boxes.

**7. What does IoU measure?**  
A. Image brightness.  
B. Number of polygon vertices.  
C. Overlap between two regions relative to their union.  
D. The distance between image files.

**8. A product casts a shadow on the table. What should the annotator do?**  
A. Include the shadow by default.  
B. Follow the project's object-boundary definition; do not assume the shadow belongs to the object.  
C. Create a second product instance for the shadow.  
D. Replace the polygon with a polyline.

### Answer key

1. B — A polygon closes to enclose a region; a polyline represents an open path.
2. C — Hidden geometry must follow an explicit amodal or estimation policy.
3. B — A vertex is a coordinate point on the contour.
4. B — Redundant vertices can capture noise and make annotation inconsistent.
5. B — Self-intersection occurs when polygon edges cross.
6. B — Schema and tool capabilities differ.
7. C — IoU is intersection area divided by union area.
8. B — The task's object-boundary rules determine whether any visual effect is included.

## 17. Completion criteria

A learner completing this lesson should be able to:

1. Select polygon geometry when the task requires a closed object or region boundary.
2. Explain when a box, polygon, polyline or mask is more appropriate.
3. Create a valid polygon with a consistent coordinate convention.
4. Trace visible boundaries without inventing hidden geometry.
5. Identify common geometry and schema errors.
6. Explain how polygon annotations can support segmentation.
7. Complete a basic polygon QA review and document uncertainty.

## 18. Further reading

- [CVAT — Annotation with polygons](https://docs.cvat.ai/docs/annotation/tools/annotation-with-polygons/)
- [CVAT — Manual polygon drawing](https://docs.cvat.ai/docs/annotation/manual-annotation/shapes/annotation-with-polygons/manual-drawing/)
- [CVAT — Editing polygons](https://docs.cvat.ai/docs/annotation/manual-annotation/shapes/annotation-with-polygons/edit-polygon/)
- [CVAT — COCO format](https://docs.cvat.ai/docs/dataset_management/formats/format-coco/)
- [CVAT — Annotation with brush tools and masks](https://docs.cvat.ai/docs/manual/advanced/annotation-with-brush-tool/)

Documentation and tool interfaces may change. Confirm the current instructions and target export specification before applying a workflow to production data.

---

**Next lesson:** Module 04, Lesson 05 — Semantic and Instance Segmentation.
