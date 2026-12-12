# Module 09 · Lesson 04: Image Annotation Tools and Workflows

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 09 — Annotation Tools and Professional Workflows  
**Lesson:** 04 — Image Annotation Tools and Workflows  
**Estimated study time:** 3–4 hours  
**Prerequisites:** Modules 01–08 and Module 09 Lessons 01–03.

## 1. Introduction

Image annotation tools turn visual evidence into structured labels that computer-vision systems can use. Depending on the project, an annotator may classify an entire image, draw a bounding box around an object, trace a polygon, paint a segmentation mask, mark keypoints, describe attributes or connect objects through relationships.

The interface is only one part of the work. Reliable image annotation depends on understanding the image, the task definition, the label taxonomy, geometric conventions, object boundaries, visibility, image transformations, quality controls and export requirements.

A box can have the right class and still be wrong because it is too loose. A polygon can look convincing but omit a boundary. A segmentation mask can be visually plausible while assigning pixels to the wrong instance. A keypoint can be attached to the right person but placed at the wrong anatomical landmark.

**The image is the evidence. The annotation is a structured representation of that evidence. Preserve the distinction.**

This lesson is vendor-neutral. Platform interfaces differ, so use the current documentation for the tool selected by a project. All examples are synthetic. Work only with images that are licensed, authorised and appropriate for the project.

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Identify the major components of an image annotation workspace.
2. Inspect image assets, metadata, orientation and quality before annotation.
3. Select an annotation method that matches the task.
4. Perform image classification and multi-label tagging.
5. Create accurate bounding boxes and polygons.
6. Produce semantic and instance segmentation annotations.
7. Place keypoints and landmarks consistently.
8. Annotate visual attributes, occlusion and object relationships.
9. Use zoom, pan, layers, snapping and editing tools safely.
10. Handle difficult scenes, small objects and image transformations.
11. Review annotations and use AI-assisted proposals responsibly.
12. Validate image annotation exports and preserve provenance.

## 3. Image annotation tool landscape

Image annotation platforms commonly support one or more of these task types:

- Image-level classification.
- Multi-label image tagging.
- Object detection using bounding boxes.
- Polygon and polyline annotation.
- Semantic segmentation.
- Instance segmentation.
- Keypoint and landmark annotation.
- Human pose annotation.
- Visual attribute annotation.
- Object relationships and scene graphs.
- Image captioning or visual description.
- Quality review and adjudication.

A general-purpose annotation platform may support several of these tasks through configurable interfaces. A specialised computer-vision tool may provide more advanced geometry editing, interpolation, tracking or export features.

### 3.1 Match the interface to the geometry

Before choosing a tool, confirm:
- Which annotation types are required.
- Whether boxes must be axis-aligned or may be rotated.
- Whether polygons may contain holes or multiple disconnected regions.
- Whether masks are required at pixel level.
- Whether overlapping objects must remain separate instances.
- Whether keypoints have visibility states.
- Whether relationships between objects are required.
- Which coordinate system and export format are expected.
- Whether image orientation and transformations are preserved.
- Whether the tool supports the project's image sizes and formats.

A platform that supports boxes may not support precise masks or complex polygons. A platform that displays keypoints may not export the required landmark identifiers. Test the actual workflow and export before production begins.

## 4. Anatomy of an image annotation workspace

### 4.1 Task queue and image viewer

The queue identifies available images and their workflow states. The viewer displays the image and supports navigation, zoom and pan.

Confirm the task ID, image ID, project, batch, assignment and status before editing. Make sure the displayed image is the intended asset and not a thumbnail, duplicate or alternate resolution.

### 4.2 Label panel

The label panel contains approved classes and attributes. Labels should have stable identifiers, definitions and compatibility rules.

Use the active taxonomy version. Do not create a convenient label or substitute a similar class without authorisation.

### 4.3 Geometry tools

Depending on the task, the toolbar may include:
- Rectangle or bounding-box tool.
- Rotated rectangle tool.
- Polygon tool.
- Polyline tool.
- Brush and eraser.
- Smart polygon or assisted mask tool.
- Keypoint or landmark tool.
- Selection, move, resize and vertex-edit tools.

Understand how each tool commits an annotation. Some interfaces save a shape when the drawing is closed; others require a separate confirmation.

### 4.4 Layers and object list

The object list may display each annotation with its class, instance ID, attributes, visibility and lock state. Layers help separate visual elements and manage overlapping annotations.

Use the object list to inspect hidden, selected, locked or duplicated shapes. A shape that is present but hidden may still be exported, depending on the platform.

### 4.5 Instructions, metadata and history

Keep the guideline and task-specific instructions available. Review image metadata and annotation history where provided. Confirm the active schema and taxonomy versions before beginning.

## 5. Image asset inspection and preparation

Annotation quality can be undermined before the annotator draws the first shape.

### 5.1 Confirm asset identity

Check:
- Image ID and source record.
- File type and successful decoding.
- Width, height and colour channels where relevant.
- Orientation and rotation.
- Whether the image is cropped or resized.
- Whether the image is corrupted, blank or duplicated.
- Whether the asset matches the expected batch.
- Whether required metadata is present.

Report missing, unreadable, unexpectedly cropped or incorrectly oriented images through the approved workflow.

### 5.2 Resolution and scale

Small images may make object boundaries difficult to inspect. Very large images may require zooming, tiling or specialised viewers.

Do not upscale an image and assume new detail has been recovered. Interpolation can make pixels look smoother without adding evidence.

If a project uses resized or tiled images, verify how annotations map back to the original dimensions. Record the transformation and ensure that the export uses the expected coordinate space.

### 5.3 Orientation and EXIF metadata

Some image files contain orientation metadata. A viewer may display a rotated image correctly while the underlying pixel array remains in a different orientation.

This can cause coordinate mismatches if annotations are exported against one orientation and interpreted against another.

Confirm:
1. Whether the tool applies orientation metadata.
2. Whether the displayed and exported dimensions match.
3. Whether coordinates reference the displayed or raw image.
4. Whether the transformation is recorded or normalised.
5. Whether a round-trip test preserves alignment.

Never manually compensate for orientation without a documented rule.

### 5.4 Colour and display conditions

Display brightness, contrast, scaling and colour management can affect visual interpretation. Do not alter the source image to make a class easier to see unless the project specifies an approved viewing transformation.

A viewing adjustment should not silently modify the asset used for coordinate calculations.

## 6. Image classification and multi-label tagging

Image classification assigns one or more labels to an entire image.

### 6.1 Workflow

1. Confirm the image and task unit.
2. Inspect the whole image.
3. Read the class definitions and inclusion/exclusion rules.
4. Identify evidence for each candidate class.
5. Apply the single-label or multi-label rule.
6. Use uncertainty or out-of-scope options where defined.
7. Review the selected labels.
8. Save and submit according to the workflow.

### 6.2 Single-label versus multi-label

A single-label task requires one category under a defined decision rule. A multi-label task permits several independent categories.

For example, a synthetic image of a street scene might contain a bus, pedestrians and bicycles. If the task is scene classification, the intended label may be “urban street”. If the task is multi-label content tagging, several object or scene labels may be appropriate.

Do not infer an image-level class from a tiny incidental object unless the guideline says that any visible occurrence is sufficient.

### 6.3 Presence, absence and uncertainty

Some projects distinguish:
- Present.
- Absent.
- Unclear or uncertain.
- Not applicable.
- Not assessed.

These states have different meanings. A blank field must not be treated as “absent” unless the schema explicitly defines it that way.

## 7. Bounding-box annotation

A bounding box encloses an object within a rectangular region. It is widely used for object detection.

### 7.1 Box creation workflow

1. Select the correct class.
2. Identify the complete visible object according to the project rule.
3. Draw a box around the object.
4. Adjust all four edges.
5. Check that unrelated objects are excluded.
6. Apply required attributes, such as occlusion or truncation.
7. Verify the box against the image at a useful zoom level.
8. Save and inspect the object list.

### 7.2 Tightness and consistency

A box should follow the defined enclosure rule. Many projects expect a tight box around the visible object, but some tasks use a different convention for partially occluded objects or object groups.

Common errors:
- Too much background inside the box.
- Cutting off a visible object part.
- Including a neighbouring object.
- Drawing boxes around shadows or reflections as if they were objects.
- Inconsistent treatment of partially visible objects.
- Duplicate boxes for the same instance.
- Incorrect class assignment.

### 7.3 Axis-aligned and rotated boxes

An axis-aligned box follows the image's horizontal and vertical axes. A rotated box can better fit objects at an angle.

Use rotated boxes only when the task schema supports them and the project defines their representation. Verify angle direction, units, centre point, width and height conventions.

### 7.4 Box coordinates

A box may be represented as:
- Top-left and bottom-right coordinates.
- Top-left coordinate plus width and height.
- Centre coordinate plus width and height.
- Normalised values between 0 and 1.

Example: for an image 1,000 pixels wide and 500 pixels high, a box from x=100 to x=300 and y=50 to y=200 can be represented as pixel coordinates or normalised coordinates. The exact representation must be stated in the schema.

Do not assume whether the right and bottom boundaries are inclusive or exclusive. Validate coordinate bounds and format conventions.

## 8. Polygon and polyline annotation

Polygons represent object boundaries using connected vertices. Polylines represent open paths, such as roads, cables or lane markings.

### 8.1 Polygon workflow

1. Select the intended object class.
2. Choose the polygon tool.
3. Start at a clear boundary point.
4. Place vertices around the visible outline.
5. Add more vertices where the boundary changes direction.
6. Avoid unnecessary vertices on smooth edges.
7. Close the polygon as required by the tool.
8. Inspect the entire boundary at multiple zoom levels.
9. Correct gaps, self-intersections or overshoots.
10. Confirm the annotation is attached to the correct object instance.

### 8.2 Vertex placement

Too few vertices can produce a coarse shape. Too many can create noisy boundaries, slow review and increase inconsistency.

Place vertices where they meaningfully represent changes in the contour. Follow the project's tolerance for boundary deviation.

### 8.3 Holes and disconnected regions

Some objects contain holes or have disconnected visible parts. A tool may represent these as:
- A polygon with interior rings.
- Multiple polygons grouped under one instance.
- A mask with zero-valued holes.
- Separate instances, if the taxonomy requires them.

Do not guess how to represent holes or disconnected regions. Confirm the schema and platform behaviour.

### 8.4 Polygon quality issues

Watch for:
- Self-intersecting shapes.
- Unclosed polygons.
- Duplicate vertices.
- Gaps between adjacent regions.
- Excessive simplification.
- Background included inside the shape.
- Object parts omitted.
- Boundary drift caused by zoom or panning.

## 9. Semantic and instance segmentation

Segmentation assigns labels to image pixels or regions.

### 9.1 Semantic segmentation

Semantic segmentation assigns a class to each relevant pixel. All objects of the same class may share one class mask.

For example, every road pixel may receive the class ROAD, even if several separate road sections appear in the image.

### 9.2 Instance segmentation

Instance segmentation distinguishes individual objects, even when they belong to the same class.

For example, three visible cars receive the same semantic class but have three distinct instance identities.

### 9.3 Tool workflow

1. Select the correct class and, where relevant, instance.
2. Use the approved brush, polygon or assisted-mask tool.
3. Paint or trace the visible region.
4. Zoom in to inspect boundaries.
5. Correct accidental foreground and background pixels.
6. Check overlap with neighbouring objects.
7. Confirm instance identity and mask separation.
8. Inspect the final overlay and object list.
9. Save and validate the mask.

### 9.4 Brush size and edge control

Use a brush size appropriate to the feature. Large brushes are efficient for broad regions but risky near boundaries. Smaller brushes improve precision but may increase time and inconsistency.

Use undo, erase and boundary tools carefully. Confirm whether the eraser removes pixels from the current instance, all classes or the underlying source layer.

### 9.5 Occlusion and hidden regions

Annotate visible evidence according to the project definition. Do not invent hidden object boundaries or fill occluded regions unless the task explicitly requests amodal annotation or inferred complete shapes.

Distinguish:
- Visible object area.
- Occluded area.
- Truncated area at image boundaries.
- Uncertain boundary.
- Unlabelled or ignored region.

These categories must be defined in the schema.

## 10. Keypoints, landmarks and pose annotation

Keypoint annotation identifies specific points on an object, body or structure.

Examples include:
- Human joints and body landmarks.
- Facial landmarks.
- Animal pose points.
- Corners or control points of manufactured objects.
- Road or scene landmarks.

### 10.1 Keypoint workflow

1. Confirm the object or person instance.
2. Select the correct keypoint definition.
3. Place the point at the operationally defined landmark.
4. Set the required visibility or confidence state.
5. Check left/right identity and ordering.
6. Review all required points as a set.
7. Save and inspect the exported keypoint structure.

### 10.2 Visibility states

A project may distinguish:
- Visible and confidently localised.
- Occluded but location inferable under the rule.
- Not visible or not labelled.
- Outside the image boundary.
- Uncertain.

Do not use a single null value for all these cases if the schema distinguishes them.

### 10.3 Left and right consistency

For pose tasks, left and right may refer to the subject's anatomical sides rather than the viewer's screen position. Follow the project's convention and verify it using examples.

### 10.4 Keypoint quality

Common errors include:
- Placing a point on the edge instead of the defined joint centre.
- Swapping left and right.
- Marking an invisible point as visible.
- Assigning a keypoint to the wrong instance.
- Omitting required points.
- Using inconsistent anatomical definitions.

## 11. Visual attributes and object relationships

Some projects require more than geometry.

### 11.1 Attributes

Attributes may describe:
- Colour.
- Material.
- State or condition.
- Orientation.
- Activity.
- Occlusion.
- Truncation.
- Damage.
- Text or signage.
- Safety equipment.
- Image quality or visibility.

Attribute labels need clear definitions. For example, “red” should specify whether it describes the dominant visible colour, any visible red region or a particular object component.

Do not infer attributes that cannot be observed. A person's occupation, identity, intention or other sensitive characteristic must not be guessed from appearance.

### 11.2 Object relationships

A relationship links objects or regions, such as:
- Person riding bicycle.
- Cup on table.
- Vehicle behind another vehicle.
- Person holding an object.

The relationship taxonomy must define direction, allowed object pairs and evidence requirements.

A spatial relationship such as “left of” may depend on image orientation and coordinate convention. A semantic relationship such as “holding” requires visible evidence and should not be inferred from proximity alone.

## 12. Difficult image conditions

### 12.1 Occlusion

An object may be partly hidden by another object. Follow the rule for visible extent, estimated full extent or separate occlusion attributes.

Do not switch between visible-only and full-object boxes within one dataset.

### 12.2 Truncation

An object may extend beyond the image boundary. Annotate the visible part and apply the required truncation state. Do not extend coordinates outside the image unless the schema explicitly permits it.

### 12.3 Small and crowded objects

Use zoom and pan to inspect small objects. Check for duplicate annotations and class confusion in crowded scenes. Follow minimum-size rules, if any.

### 12.4 Motion blur, low light and poor image quality

Do not turn uncertainty into false precision. Use the approved ignore, unclear or escalation mechanism. If the project requires every object to be annotated, clarify how unresolvable cases should be handled.

### 12.5 Reflections, shadows and images within images

A reflection, shadow, poster or screen image may resemble an object. The task definition must clarify whether these are in scope.

### 12.6 Difficult boundaries

Hair, foliage, transparent objects, glass, smoke and thin structures can be difficult to segment. Follow the project's boundary convention and use review for uncertain cases.

## 13. Image transformations and coordinate integrity

Annotation tools may resize, rotate, crop, tile or otherwise transform images for display or processing.

### 13.1 Coordinate spaces

An annotation can refer to:
- Original image coordinates.
- Resized image coordinates.
- Cropped-region coordinates.
- Tile-local coordinates.
- Normalised coordinates.

The project must identify the coordinate space used in storage and export.

### 13.2 Scaling

If an image is resized, coordinates may need to be transformed by the same scale factor. For non-uniform scaling, horizontal and vertical factors may differ.

Do not manually scale coordinates unless the transformation is known and validated. Prefer the platform's documented transformation handling.

### 13.3 Cropping and tiling

Tiling divides a large image into smaller regions. An object may cross a tile boundary and appear in more than one tile.

The workflow must define:
- How tile coordinates map to the parent image.
- Whether partial objects are annotated in each tile.
- How duplicate instances are reconciled.
- How tile overlap is handled.
- Which image ID and transformation metadata are retained.

### 13.4 Round-trip verification

Export a small sample and render the annotations back onto the exact source image. Check whether boxes, polygons, masks and keypoints align. This is one of the most effective ways to detect coordinate and orientation errors.

## 14. Efficient use of image annotation tools

### 14.1 Zoom and pan

Zoom to inspect boundaries and small objects; zoom out to check scene context and completeness. Pan without losing track of the selected instance.

### 14.2 Undo, redo and vertex editing

Understand whether undo applies to the last point, the last shape or the last operation. Use vertex editing to correct geometry rather than drawing duplicate shapes over mistakes.

### 14.3 Copy, duplicate and bulk operations

Copying an annotation can save time in repeated layouts, but each copied shape must be checked against the new object. Never assume two visually similar objects have identical geometry or attributes.

Before bulk actions, confirm the selected image set and affected annotation types.

### 14.4 Snapping and assisted tools

Snapping can align boundaries or points. Smart selection and model-assisted tools may propose regions.

Check whether snapping changes geometry beyond the allowed tolerance. Assisted tools are suggestions, not proof of correctness.

### 14.5 Autosave and task state

Understand the platform's save behaviour, task locking, submission and reopening rules. Confirm that annotations persist after navigation or reload. Do not assume that a visible shape has been committed.

## 15. AI-assisted image annotation

Some platforms propose boxes, masks, classes, keypoints or object suggestions using computer-vision models.

### 15.1 Human verification workflow

1. Inspect the source image independently.
2. Confirm the task scope and active taxonomy.
3. Review each proposed annotation.
4. Correct boundaries, labels and attributes.
5. Look for missed objects and false positives.
6. Check crowded and partially occluded areas.
7. Record required correction metadata.
8. Submit only after human verification.

### 15.2 Automation-bias risks

- Accepting every proposed box.
- Missing objects the model did not detect.
- Trusting a mask that leaks into the background.
- Accepting a wrong class because the shape looks accurate.
- Failing to inspect small or unusual objects.
- Allowing model proposals to influence blind independent annotation.
- Treating model confidence as a substitute for visual evidence.

Measure assisted annotation against a defensible reference set. Compare quality, correction effort, time and error categories.

## 16. Image annotation quality assurance

### 16.1 Self-review

Before submission:
- Confirm the correct image and task.
- Check every required object or region.
- Verify class labels and attributes.
- Inspect box tightness and polygon boundaries.
- Check mask completeness and instance separation.
- Verify keypoint identity, ordering and visibility.
- Review object relationships.
- Check image-edge and occlusion cases.
- Confirm save status.

### 16.2 Reviewer checks

A reviewer should evaluate:
- Completeness: are all in-scope objects annotated?
- Correctness: are classes and attributes supported?
- Geometry: do shapes follow the boundary rule?
- Consistency: are similar cases treated alike?
- Identity: are instances kept distinct?
- Visibility: are occlusion and truncation represented correctly?
- Integrity: do coordinates match the source?
- Schema: are required fields and identifiers valid?

### 16.3 Sampling and escalation

Review effort should reflect project risk, annotator experience, task complexity and observed error rates. A high-risk dataset may require more extensive review than a routine low-risk batch.

Escalate:
- Missing or conflicting instructions.
- Unclear class boundaries.
- Tool limitations.
- Repeated disagreement.
- Suspected source corruption.
- Coordinate mismatch.
- Unusual content requiring policy guidance.

### 16.4 Actionable feedback

Weak feedback: “Bad polygon.”

Better feedback: “The polygon excludes the visible rear wheel. Under the current vehicle boundary rule, include the full visible object contour. Please correct the mask and check similar vehicle annotations in this batch.”

## 17. Image annotation formats and export

The target format affects what the annotation tool must preserve.

### 17.1 Common formats

- **COCO-style JSON:** commonly used for image datasets, including object instances, categories, segmentation and keypoints.
- **Pascal VOC-style XML:** commonly used for image-level metadata and bounding-box annotations.
- **YOLO-style text files:** commonly used for normalised object-detection coordinates and class identifiers, with variations for segmentation and pose tasks.
- **PNG masks:** commonly used for raster segmentation labels.
- **JSON or JSONL:** flexible structures for custom annotations, attributes and provenance.
- **Platform-specific exports:** may require conversion and independent validation.

Formats evolve and variants differ. Confirm the exact schema version and project profile rather than assuming every implementation is identical.

### 17.2 Export validation

Validate:
1. Image IDs and file references resolve.
2. Image dimensions match the referenced source.
3. Category IDs map to the correct taxonomy version.
4. Box coordinates are within valid bounds.
5. Polygon coordinates are well-formed.
6. Masks have expected dimensions and class/instance values.
7. Keypoint order and visibility values match the schema.
8. Attributes and relationships are preserved.
9. No unintended duplicates or missing annotations exist.
10. The exported annotations render correctly over the source image.

### 17.3 Example: simple bounding-box record

~~~json
{
  "image_id": "IMG-0042",
  "image_width": 1280,
  "image_height": 720,
  "annotations": [
    {
      "annotation_id": "ANN-0091",
      "category_id": 3,
      "bbox": [120, 85, 260, 190],
      "bbox_format": "x_min_y_min_width_height",
      "coordinate_space": "original_image_pixels"
    }
  ],
  "taxonomy_version": "1.0.0",
  "guideline_version": "1.0.0"
}
~~~

This is an illustrative structure, not a universal standard. A production schema must define coordinate origin, units, boundary conventions, category mappings and all required fields.

### 17.4 Provenance

Preserve:
- Original image ID and source version.
- Annotation and instance IDs.
- Annotator and reviewer identifiers according to access policy.
- Taxonomy, guideline and schema versions.
- Tool and export version where required.
- Transformation metadata.
- Review and adjudication status.
- Export timestamp and batch identifier.

Do not place credentials or unnecessary personal information in annotation records.

## 18. Worked example: urban street image annotation

Project: fictional object-detection and visual-scene dataset.

Task requirements:
- Annotate visible cars, buses, bicycles and pedestrians.
- Use tight axis-aligned boxes around visible objects.
- Do not annotate reflections or images on posters.
- Mark truncation when an object crosses the image boundary.
- Mark occlusion using the approved attribute.
- Preserve original image coordinates.

### Step 1 — Confirm the asset

Verify the image ID, dimensions, orientation and batch. Confirm that the image opens at the expected resolution.

### Step 2 — Inspect the whole scene

Identify the in-scope object categories. Note crowded areas, partially hidden objects and image-edge cases.

### Step 3 — Annotate instances

Create one box per visible object instance. Assign the approved category and a unique instance or annotation ID where required.

### Step 4 — Apply attributes

For a pedestrian partly hidden behind a bus, draw the box according to the visible-object convention and apply the defined occlusion attribute. For a bicycle cut off by the image edge, apply truncation according to the project rule.

### Step 5 — Self-review

Check that every in-scope object is represented once, no poster image or reflection has been labelled, and boxes do not include unrelated objects.

### Step 6 — Reviewer inspection

The reviewer checks completeness, class accuracy, box tightness, occlusion and truncation consistency.

### Step 7 — Export and overlay test

Export the annotations and render them over the original image. Confirm that every box aligns with its intended object and all coordinates remain within the image bounds.

## 19. Practical labs

These labs are designed for later practice in GeekHub Skills Lab. Use synthetic or properly licensed images only.

### Lab 1 — Image workspace orientation and asset inspection

**Objective:** Understand the image annotation environment and detect asset problems.

**Tasks:**
1. Open a training project containing at least 10 authorised images.
2. Identify the queue, viewer, label panel, geometry toolbar, object list and history panel.
3. Record image IDs and dimensions.
4. Inspect orientation, resolution and image integrity.
5. Test zoom, pan, save and navigation.
6. Record any display or metadata mismatch.

**Deliverable:** Asset inspection sheet and workspace checklist.  
**Acceptance criteria:** Every inspected image is correctly identified and any asset issue is reported rather than silently repaired.

### Lab 2 — Image classification and multi-label tagging

**Objective:** Apply image-level categories consistently.

**Tasks:**
1. Select 20 synthetic or licensed images.
2. Define a small image classification taxonomy.
3. Identify single-label and multi-label cases.
4. Include ambiguous, out-of-scope and uncertain examples.
5. Annotate the images.
6. Record the visual evidence and any guideline question.

**Deliverable:** Image-level labelled dataset and decision log.  
**Acceptance criteria:** Labels follow the taxonomy and uncertainty is not confused with absence.

### Lab 3 — Bounding-box annotation

**Objective:** Create accurate object-detection boxes.

**Tasks:**
1. Use a set of 15 images containing several object classes.
2. Annotate all in-scope objects.
3. Include small, crowded, occluded and truncated objects.
4. Apply required attributes.
5. Review box tightness and duplicate instances.
6. Export and render boxes over the source images.

**Deliverable:** Bounding-box dataset and overlay QA report.  
**Acceptance criteria:** Boxes follow the project's enclosure rule, have valid coordinates and identify the correct instances.

### Lab 4 — Polygon and segmentation annotation

**Objective:** Create precise object boundaries.

**Tasks:**
1. Select 10 images with clear object contours.
2. Annotate selected objects using polygons.
3. Create masks for a subset.
4. Include at least two difficult boundaries, such as foliage or transparent surfaces.
5. Inspect vertices, holes, gaps and overlaps.
6. Compare polygon and mask representations where both are required.

**Deliverable:** Polygon and mask annotations with boundary review notes.  
**Acceptance criteria:** Shapes follow the defined boundary rule and preserve object identity.

### Lab 5 — Keypoints and pose

**Objective:** Annotate landmarks consistently.

**Tasks:**
1. Use authorised synthetic or licensed images with clearly visible subjects.
2. Review the project's keypoint order and anatomical definitions.
3. Place the required landmarks.
4. Include visible, occluded and out-of-frame examples.
5. Verify left/right identity.
6. Export and validate keypoint arrays and visibility states.

**Deliverable:** Keypoint annotation sample and validation report.  
**Acceptance criteria:** Landmark identities, positions and visibility values follow the specification.

### Lab 6 — Visual attributes and relationships

**Objective:** Describe observable properties and object relationships.

**Tasks:**
1. Select 10 synthetic scene images.
2. Annotate the required objects.
3. Apply approved colour, state or visibility attributes.
4. Add relationships only when supported by visual evidence.
5. Include examples where proximity does not prove a relationship.
6. Review direction and argument roles.

**Deliverable:** Attribute and relationship annotation set.  
**Acceptance criteria:** Every attribute and relation follows an operational definition and is visually supported.

### Lab 7 — AI-assisted annotation review

**Objective:** Evaluate model proposals without automation bias.

**Tasks:**
1. Prepare a small image set with trusted reference annotations.
2. Annotate one sample independently.
3. Review model-proposed boxes or masks on a comparable sample.
4. Record accepted, corrected and rejected proposals.
5. Check missed objects and false positives.
6. Compare quality and time, documenting limitations.

**Deliverable:** Assisted annotation evaluation report.  
**Acceptance criteria:** Model proposals are independently checked and measured against a defensible reference.

### Lab 8 — Export, rendering and round-trip validation

**Objective:** Verify that geometry survives export.

**Tasks:**
1. Export a sample with boxes, polygons or masks.
2. Validate image references, dimensions and category IDs.
3. Check coordinate bounds and geometry structure.
4. Render annotations over the exact source images.
5. Test image orientation and any resize or crop transformation.
6. Document any lost fields or alignment problems.

**Deliverable:** Validated image annotation export and round-trip report.  
**Acceptance criteria:** Exported geometry aligns with the source and all required labels, IDs and provenance fields are preserved.

## 20. Knowledge check

### Questions

**1. What determines the correct image annotation method?**

A. Which tool is fastest to click.  
B. The project objective, annotation unit, geometry requirements and output schema.  
C. The annotator's favourite shape.  
D. The number of colours in the image.

**2. Why should image orientation metadata be checked?**

A. It changes the taxonomy name.  
B. Displayed orientation and stored pixel coordinates may differ, causing alignment errors.  
C. It removes the need for image IDs.  
D. It affects only audio files.

**3. What is the difference between semantic and instance segmentation?**

A. Semantic segmentation labels classes; instance segmentation also distinguishes individual object instances.  
B. Semantic segmentation uses audio; instance segmentation uses text.  
C. They are identical in every respect.  
D. Instance segmentation does not use object classes.

**4. What is the main purpose of a bounding box?**

A. To describe the image's colour palette.  
B. To enclose an object using a defined rectangular geometry.  
C. To identify every pixel's class.  
D. To replace the source image.

**5. When should a polygon have more vertices?**

A. At meaningful changes in the object contour, according to the project's tolerance.  
B. At every pixel regardless of task.  
C. Whenever the annotator is uncertain.  
D. Only at the centre of the object.

**6. How should an annotator treat an occluded object?**

A. Invent the hidden boundary in every task.  
B. Follow the project's visible-area, inferred-area and occlusion rules.  
C. Delete the object.  
D. Label the occluding object twice.

**7. What is an important keypoint quality check?**

A. Confirm left/right identity, landmark definition and visibility state.  
B. Place all points at the centre of the image.  
C. Use the same coordinate for every joint.  
D. Ignore the instance identity.

**8. What is the correct way to handle an image that has been tiled?**

A. Ignore the parent image.  
B. Follow a documented mapping between tile-local and parent-image coordinates.  
C. Add tile offsets by guessing.  
D. Treat every tile as an unrelated source without metadata.

**9. Which statement about shadows and reflections is correct?**

A. They are always separate objects.  
B. Their inclusion depends on the project's explicit scope and definitions.  
C. They must always be labelled as the object casting them.  
D. They should be removed from the source image.

**10. What is automation bias in image annotation?**

A. A tendency to accept model-proposed shapes or labels without adequate verification.  
B. A method of image compression.  
C. A polygon export format.  
D. A way to rotate an image.

**11. Which is the best reviewer feedback?**

A. “Fix this.”  
B. “The box cuts off the visible front wheel; adjust the boundary according to the vehicle enclosure rule.”  
C. “This is bad.”  
D. “Use a different colour.”

**12. Why render exported annotations over the original image?**

A. To make the dataset look attractive.  
B. To detect coordinate, orientation, scaling and geometry alignment problems.  
C. To change the original image.  
D. To avoid schema validation.

**13. What should happen if a keypoint is outside the image boundary?**

A. Place it at a random visible location.  
B. Use the project's defined out-of-frame or visibility representation.  
C. Delete the entire person.  
D. Mark it as visible.

**14. Which export validation is essential?**

A. Confirm that coordinates are valid for the declared image dimensions and coordinate space.  
B. Confirm that every file has the same file size.  
C. Remove category identifiers.  
D. Rename all images after annotation.

**15. When should an image annotation issue be escalated?**

A. When the tool cannot represent required geometry, instructions conflict or source integrity is questionable.  
B. Only when the annotator has finished the entire project.  
C. Never; all cases can be guessed.  
D. Whenever an image contains more than one object.

### Answer key and explanations

1. **B** — The task specification and required representation determine the suitable tool and geometry.
2. **B** — Orientation handling can create a mismatch between visible shapes and stored coordinates.
3. **A** — Semantic masks identify classes, while instance masks distinguish separate objects of the same class.
4. **B** — A box represents an object's extent under a defined enclosure convention.
5. **A** — Vertices should represent meaningful contour changes, not arbitrary density.
6. **B** — Occlusion conventions vary; annotators must apply one consistent documented rule.
7. **A** — Keypoint identity, placement and visibility are all part of the annotation.
8. **B** — Tile coordinates must map to the parent image through a known transformation.
9. **B** — Scope is project-defined; visual resemblance alone does not decide inclusion.
10. **A** — Model proposals can anchor decisions and conceal missed or incorrect annotations.
11. **B** — Specific feedback identifies the issue and the rule needed to correct it.
12. **B** — Overlay testing reveals errors that may not be obvious from the raw coordinate file.
13. **B** — Out-of-frame states should follow an explicit schema rather than fabricated coordinates.
14. **A** — Coordinates must be meaningful and valid in the declared image coordinate system.
15. **A** — Unresolved tool, instruction or source issues require escalation rather than silent workarounds.

## 21. Image annotation quality checklist

### Asset and task
- [ ] Correct image and task identifiers are confirmed.
- [ ] Image dimensions, orientation and integrity are checked.
- [ ] Active taxonomy, schema and guideline versions are known.
- [ ] Annotation scope and unit are clear.
- [ ] Source images are authorised for the project.

### Labels and geometry
- [ ] Image-level labels follow the classification rules.
- [ ] Every in-scope object is considered.
- [ ] Boxes follow the enclosure convention.
- [ ] Polygons and masks follow boundary rules.
- [ ] Instances remain distinct where required.
- [ ] Keypoint order, identity and visibility are correct.
- [ ] Attributes and relationships are visually supported.
- [ ] Occlusion and truncation are treated consistently.

### Tool operation and review
- [ ] Zoom, pan, undo and save behaviour are understood.
- [ ] Bulk operations affect only the intended selection.
- [ ] Assisted annotations are independently verified.
- [ ] Difficult cases are documented or escalated.
- [ ] Reviewer feedback is resolved and traceable.

### Export and provenance
- [ ] Image references and dimensions are correct.
- [ ] Coordinates use the declared space and convention.
- [ ] Category and instance IDs are valid.
- [ ] Masks and polygons are well-formed.
- [ ] Keypoint arrays and visibility states are valid.
- [ ] Exported shapes align when rendered over source images.
- [ ] Required versions and provenance metadata are retained.

## 22. Common image annotation tool mistakes

1. Starting work without checking image identity and orientation.
2. Selecting a geometry type that does not match the task.
3. Drawing loose or inconsistent bounding boxes.
4. Omitting small objects in crowded scenes.
5. Treating shadows or reflections as in-scope objects without checking.
6. Creating polygons with gaps, self-intersections or unnecessary vertices.
7. Confusing semantic classes with instance identities.
8. Painting masks across occluded or hidden regions without authorisation.
9. Swapping left and right keypoints.
10. Ignoring image resizing, cropping or tiling transformations.
11. Accepting model-proposed geometry without checking it.
12. Using bulk operations without checking selection scope.
13. Failing to inspect the exported annotation overlay.
14. Losing image, taxonomy or guideline provenance.
15. Treating a successful export as proof of geometric correctness.

## 23. Further reading and reference points

Consult current official documentation and verify the exact format or tool version used by your project.

- **COCO dataset format and annotations:** Reference material for image instances, categories, segmentation and keypoints.
- **Pascal VOC dataset format:** Reference for image metadata and object-detection annotations.
- **Ultralytics YOLO dataset format documentation:** Examples of detection, segmentation and pose label structures; formats may vary by version.
- **OpenCV documentation:** Image loading, dimensions, transformations, colour spaces and geometric operations.
- **CVAT documentation:** Example workflows for image annotation, shapes, masks, tracks and dataset export.
- **Label Studio documentation:** Example of configurable image annotation interfaces and task templates.
- **FiftyOne documentation:** Tools and workflows for visual dataset inspection and evaluation.
- **W3C Web Annotation Data Model:** General concepts for structured annotation representation.

These references are not endorsements. Check current capabilities, licence terms, privacy and security controls, supported export variants and project fit before selecting a tool.

## 24. Completion criteria

You have completed this lesson when you can:

1. Inspect an image asset and verify its identity and orientation.
2. Explain the major components of an image annotation workspace.
3. Apply image classification rules.
4. Create accurate bounding boxes.
5. Trace polygons and segmentation masks.
6. Distinguish semantic from instance segmentation.
7. Place keypoints and apply visibility states.
8. Annotate visual attributes and relationships using evidence.
9. Handle occlusion, truncation and difficult boundaries.
10. Preserve coordinate integrity across image transformations.
11. Review AI-assisted proposals critically.
12. Validate exports by checking geometry against source images.

## 25. Lesson summary

Image annotation tools provide the geometry and workflow controls needed to turn visual evidence into structured computer-vision data. Reliable annotation requires more than drawing shapes: the annotator must understand the task, inspect the asset, choose the correct representation, follow consistent boundary and visibility rules, preserve instance identity and validate coordinate integrity.

Boxes, polygons, masks and keypoints represent different kinds of information. They should not be treated as interchangeable. AI-assisted proposals can improve efficiency, but human verification remains essential. Finally, every exported annotation must be checked against the exact source image and the project's schema.

**Inspect the image. Choose the right geometry. Follow the boundary rule. Review every instance. Validate the overlay.**
