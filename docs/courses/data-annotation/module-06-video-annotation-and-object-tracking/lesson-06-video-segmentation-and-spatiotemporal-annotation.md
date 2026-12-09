# Module 06 · Lesson 06: Video Segmentation and Spatiotemporal Annotation

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 06 — Video Annotation and Object Tracking  
**Lesson:** 06  
**Estimated study time:** 180–240 minutes  
**Prerequisites:** Module 06, Lessons 01–05; Module 04, Lessons 04–05 are recommended  
**Practice data:** Synthetic scenarios, purpose-created clips or properly licensed video only

## 1. Purpose

Video is both spatial and temporal. Objects occupy regions of individual frames, but those regions change as objects move, deform, become hidden, enter or leave the scene. A video annotation dataset may therefore need to describe not just which pixels belong to an object, but how that object's visible region changes through time.

This lesson brings together **video segmentation** and **spatiotemporal annotation**. You will learn how to represent objects and regions across multiple frames, distinguish frame-level masks from temporally linked masks, define segmentation units, handle occlusion and changing boundaries, and package annotations that preserve both spatial geometry and temporal context.

The key idea is that a video object is not a single static shape. Its visible shape can change from frame to frame, even when its identity remains the same.

This lesson builds on earlier work:
- Lesson 02 introduced frame annotation and object detection.
- Lesson 03 introduced object tracks and identity continuity.
- Lesson 04 introduced temporal segmentation and action intervals.
- Lesson 05 introduced relationships and events between entities.
- This lesson focuses on pixel- or region-level representation across time.
- Lesson 07 will examine motion, trajectories and behaviour in greater depth.

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Explain video segmentation and spatiotemporal annotation.
2. Distinguish semantic, instance and panoptic segmentation in video tasks.
3. Explain the difference between a frame mask, a track-linked mask and a spatiotemporal volume.
4. Select suitable spatial and temporal annotation units.
5. Annotate object boundaries consistently across sampled or dense frames.
6. Handle occlusion, truncation, motion blur, deformation and scene cuts.
7. Link segmentation masks to stable object and track identifiers.
8. Understand keyframe annotation, interpolation and mask propagation.
9. Validate mask geometry, frame references and temporal continuity.
10. Explain common segmentation quality measures, including IoU and temporal consistency measures.
11. Identify uncertainty and avoid fabricating invisible object boundaries.
12. Prepare a coherent spatiotemporal annotation package.

## 3. What is video segmentation?

Video segmentation assigns labels to pixels or regions in video frames. The label may identify a semantic class, an individual object instance or a broader scene region.

A single image mask describes a region in one frame. Video segmentation extends the task across a sequence of frames.

Imagine a synthetic clip of a cyclist crossing a street:
- In frame 10, the cyclist occupies one region.
- In frame 11, the bicycle and rider have moved.
- In frame 12, part of the cyclist is hidden behind a parked vehicle.
- In frame 13, the cyclist becomes visible again.

The segmentation task must describe the visible pixels at each relevant time while preserving the correct object identity where the task requires it.

### 3.1 Segmentation versus detection and tracking

| Task | Main question | Typical output |
|---|---|---|
| Object detection | Where is the object in this frame? | Bounding box and class |
| Object tracking | Which detections belong to the same object over time? | Track ID and frame observations |
| Image segmentation | Which pixels belong to each class or instance in one image? | Pixel mask |
| Video segmentation | Which pixels belong to classes or instances across video frames? | Frame masks linked through time |
| Temporal action annotation | What action occurs, and when? | Labelled time interval |

These tasks can support one another. A track ID can connect masks across frames, while a segmentation mask provides more precise spatial boundaries than a bounding box.

### 3.2 Why pixel-level boundaries matter

A bounding box includes background around an object. A segmentation mask attempts to represent the object's visible shape.

This is useful when:
- Object shape matters to a model.
- Objects overlap or have irregular boundaries.
- A system must distinguish foreground from background.
- The task requires precise region measurement.
- The model must understand object parts or scene regions.
- Motion and shape changes are important over time.

Segmentation is more detailed than detection and usually requires more annotation effort. The project should use the level of detail that its model and evaluation need.

## 4. Types of segmentation

### 4.1 Semantic segmentation

Semantic segmentation assigns a class label to each relevant pixel. Pixels belonging to the same class share a label, even when they represent different physical objects.

Example:
- All road pixels: road.
- All sky pixels: sky.
- All car pixels: car.

If two cars appear in the same frame, semantic segmentation may assign both the same class label without distinguishing their identities.

### 4.2 Instance segmentation

Instance segmentation distinguishes individual objects of the same class.

Example:
- Car instance 01.
- Car instance 02.
- Car instance 03.

Each instance has its own mask and identifier. In video, instance identifiers may be associated with track IDs so the same object can be followed across frames.

### 4.3 Panoptic segmentation

Panoptic segmentation combines:
- **Things:** countable object instances, such as people, bicycles and cars.
- **Stuff:** amorphous regions, such as road, sky, grass and water.

A panoptic output aims to assign a semantic class and, where appropriate, an instance identity to every pixel in the defined image area.

### 4.4 Video object segmentation

Video object segmentation focuses on identifying the pixels belonging to selected object instances throughout a video sequence. Depending on the task, the object may be specified in an initial frame, selected in several frames or discovered automatically.

The identity of the object must remain consistent even as its appearance and visible shape change.

### 4.5 Class-agnostic and class-specific masks

A class-specific task requires the annotator to assign a known semantic class. A class-agnostic task may focus on separating object instances without requiring a detailed class label.

Do not add a class label that the project has not requested. Conversely, do not omit required class information because the mask geometry appears sufficient.

## 5. Spatial annotation units

### 5.1 Pixel masks

A binary mask marks pixels belonging to one object or region:
- 1 or true: inside the annotated region.
- 0 or false: outside the annotated region.

The exact encoding may be a binary image, polygon, run-length encoding or another format.

### 5.2 Polygons

A polygon represents a region boundary using ordered points. Polygons can be compact and editable, but complex shapes may require many vertices. The project should define whether holes, disconnected components and self-intersections are allowed.

### 5.3 RLE masks

Run-length encoding represents consecutive runs of pixels rather than storing every pixel separately. It can reduce storage for some masks. The encoding convention, scan order and dimensions must be specified because incompatible conventions can produce incorrect masks.

### 5.4 Multiple components and holes

One object may have disconnected visible components in a frame, or its shape may contain holes. For example, the visible regions of a bicycle may include spaces between the frame components.

The annotation specification must state whether the mask can contain:
- Multiple disconnected components.
- Interior holes.
- Occluded gaps.
- Separate masks for visible object parts.

A mask representation should follow the actual task definition, not the annotator's preferred drawing style.

## 6. Temporal annotation units

Video segmentation can be annotated at different temporal densities.

### 6.1 Frame-by-frame masks

A mask is created for every frame in the target sequence. This gives dense temporal coverage but can be expensive.

### 6.2 Sampled-frame masks

Masks are created only for selected frames, such as every fifth frame or at a specified sampling rate. This reduces effort but may miss rapid shape changes.

The sampling policy must be explicit. “Every five frames” is not equivalent to “every five seconds” unless the frame rate and timing are considered.

### 6.3 Keyframe masks

A keyframe is a frame on which an annotator creates or corrects a mask. Other masks may be generated through interpolation or propagation.

Keyframes should be selected around:
- Entry and exit.
- Large shape changes.
- Occlusion onset and resolution.
- Direction changes.
- Object interactions.
- Camera cuts.
- Sudden motion or blur.

A keyframe schedule should be based on the object's visual changes, not merely a convenient fixed interval.

### 6.4 Track-linked mask sequences

A track-linked mask sequence associates frame masks with one stable object or instance identity.

For example:

| Frame | Track ID | Visible mask |
|---:|---|---|
| 100 | OBJ-017 | mask_100 |
| 101 | OBJ-017 | mask_101 |
| 102 | OBJ-017 | partial_mask_102 |
| 103 | OBJ-017 | mask_103 |

The mask changes, but the identity remains OBJ-017 if the evidence supports continuity.

### 6.5 Spatiotemporal volumes

A spatiotemporal annotation can be understood as a region in three dimensions:
- x: horizontal image position.
- y: vertical image position.
- t: time.

A moving object traces a changing region through the x-y-t space. A collection of linked frame masks approximates this volume.

Some projects use explicit 3D mask representations or space-time tubes. Others store one mask per frame with shared track metadata. Both can express temporal segmentation, but they have different storage and processing requirements.

## 7. Spatial and temporal coordinate systems

A reliable dataset must define its coordinate conventions.

### 7.1 Frame coordinates

A frame mask may use:
- Pixel coordinates, such as x=120 and y=85.
- Normalised coordinates between 0 and 1.
- A polygon in image coordinates.
- A raster mask with the frame's width and height.

For normalised coordinates:

\[
x_n = \frac{x}{W}, \qquad y_n = \frac{y}{H}
\]

where W is frame width and H is frame height.

If pixel coordinates are zero-indexed, valid pixel positions are normally from 0 to W−1 and 0 to H−1. The schema must state whether polygon boundaries may lie on W or H as outer edges.

### 7.2 Frame index and timestamp

Each mask must identify the frame it belongs to. Common identifiers include:
- Integer frame index.
- Presentation timestamp (PTS).
- Timestamp in seconds.
- A stable frame identifier in a manifest.

Do not assume frame index multiplied by a nominal frame duration always produces the exact media timestamp. Variable-frame-rate video and timestamp irregularities can make that assumption wrong.

### 7.3 Source and transformed coordinates

Annotation tools may resize, crop or rotate frames. The output must specify whether coordinates refer to:
- The original source frame.
- The displayed annotation frame.
- A transformed image.

If a frame is resized, the mapping back to source coordinates must be recorded or applied correctly.

### 7.4 Consistent dimensions

All masks in a frame must use the expected frame dimensions or an explicitly documented transform. A mask that is one pixel too wide or too tall can shift, distort or fail during evaluation.

## 8. Identity continuity and mask consistency

A mask describes a region; a track ID describes an object's identity. They must not be confused.

A single object may have many different masks over time. A mask from one frame should not be copied unchanged into later frames if the object has moved or changed shape.

### 8.1 Identity versus visible region

When an object is partially hidden, the visible mask should represent the visible region according to the task policy. The object may retain its track ID even though only part of it is visible.

If the object is completely hidden:
- Some tasks require an explicit absent or fully occluded state.
- Some tasks omit a mask until the object becomes visible again.
- Some tasks preserve a track record with visibility metadata.

Follow the project's specification. Do not draw a guessed full silhouette behind an occluder unless amodal annotation is explicitly required.

### 8.2 Visible versus amodal segmentation

**Visible segmentation** labels the pixels that can actually be seen.

**Amodal segmentation** attempts to represent the full object extent, including parts hidden behind other objects.

These are different annotation tasks. Amodal masks require a clearly defined policy and should not be mixed with visible masks in the same field without an explicit representation.

### 8.3 Identity switches and fragmentation

A mask sequence may be spatially accurate but assigned to the wrong track. This can cause:
- Identity switches: an object receives another object's identity.
- Track fragmentation: one object's identity is split into multiple IDs.
- False merges: two objects are incorrectly treated as one.
- False splits: one object is incorrectly divided into multiple instances.

Review both geometry and identity continuity.

## 9. Occlusion, truncation and difficult boundaries

### 9.1 Occlusion

Occlusion occurs when one object blocks part or all of another object from view.

For visible masks:
- Annotate only visible pixels.
- Preserve the correct identity if continuity is supported.
- Mark occlusion or visibility state where required.
- Do not invent the hidden boundary.

### 9.2 Truncation

Truncation occurs when an object extends beyond the image boundary. The visible portion may be annotated up to the frame edge.

Do not extend a visible mask outside the image unless the format explicitly supports off-frame geometry and the task requests it.

### 9.3 Motion blur

Fast motion can make boundaries uncertain. Follow the project's blur policy:
- Annotate the best-supported visible region.
- Use an uncertainty or ignore label if available.
- Avoid treating blur trails as definite object extent unless the task explicitly defines them as part of the mask.

### 9.4 Deformation and articulation

People, animals, cloth and flexible objects can change shape. Their masks should follow the visible boundary rather than preserving an idealised or rigid shape.

### 9.5 Low resolution and compression

Block artefacts, noise and poor resolution can make edges ambiguous. The guideline should specify acceptable boundary tolerance and when to use ignore regions.

## 10. Keyframes, interpolation and mask propagation

Many video annotation tools support drawing a mask on selected frames and propagating it to other frames.

### 10.1 Manual annotation

An annotator draws or edits a mask for each required frame. This offers direct control but can be slow.

### 10.2 Interpolation

Interpolation estimates intermediate annotations from two or more keyframes. It may be useful for smooth movement, but it can fail when:
- The object changes shape.
- The camera moves.
- An occlusion begins or ends.
- The object rotates significantly.
- The object splits into visible components.
- A scene cut occurs.

### 10.3 Model-assisted propagation

A model may predict masks in nearby frames using appearance, motion or learned features. These predictions are suggestions, not verified ground truth.

Annotators must inspect propagated masks, correct drift and check object identity. A mask that looks plausible in one frame may be wrong in the next.

### 10.4 Keyframe placement strategy

Use more keyframes around difficult transitions:
- Before and after occlusion.
- At entry and exit.
- During rapid deformation.
- At camera cuts.
- When objects overlap.
- When the mask changes abruptly.

Use fewer keyframes where the shape and motion are predictable and the propagation quality is verified.

### 10.5 Scene cuts

A camera cut may change viewpoint, scale and appearance abruptly. A track may or may not continue across the cut depending on the identity policy and evidence.

Never propagate a mask blindly across a cut. Reassess the object, frame geometry and track continuity.

## 11. Worked example: a moving parcel

Consider a synthetic 6-second clip at 10 frames per second. A parcel is carried from left to right:
- Frames 0–9: parcel rests on a table.
- Frames 10–19: a person lifts it.
- Frames 20–34: the parcel is carried.
- Frames 35–39: the parcel is partly hidden behind a box.
- Frames 40–59: the parcel becomes visible and is placed on a shelf.

Assume the project uses visible instance masks and track IDs.

### 11.1 Annotation plan

- Assign the parcel a stable track ID, such as OBJ-031.
- Create masks at the required frame density.
- Preserve OBJ-031 through the partial occlusion if identity remains supported.
- Mark the occlusion state where the schema requires it.
- Do not draw the hidden portion in a visible-mask field.
- Review the mask before and after the occlusion for boundary drift.
- Keep the action segments from Lesson 04 separate from the mask records.

### 11.2 Illustrative JSON structure

~~~json
{
  "video_id": "SYN-VID-031",
  "frame_width": 1280,
  "frame_height": 720,
  "coordinate_space": "source_pixels",
  "segmentation_type": "visible_instance",
  "instances": [
    {
      "track_id": "OBJ-031",
      "class": "parcel",
      "masks": [
        {
          "frame_index": 12,
          "timestamp_seconds": 1.2,
          "mask_id": "MASK-031-012",
          "encoding": "rle",
          "visibility": "visible"
        },
        {
          "frame_index": 36,
          "timestamp_seconds": 3.6,
          "mask_id": "MASK-031-036",
          "encoding": "rle",
          "visibility": "partially_occluded"
        },
        {
          "frame_index": 45,
          "timestamp_seconds": 4.5,
          "mask_id": "MASK-031-045",
          "encoding": "rle",
          "visibility": "visible"
        }
      ]
    }
  ]
}
~~~

The example omits the actual RLE payload to keep the structure readable. A production record must include the encoded mask data or a valid reference to it.

### 11.3 Why the schema separates fields

- video_id identifies the source video.
- frame dimensions define the spatial coordinate system.
- coordinate_space clarifies how positions are measured.
- segmentation_type distinguishes visible instance masks from other mask types.
- track_id links masks to one object identity.
- frame_index and timestamp identify the temporal location.
- visibility describes the visible state.
- mask_id identifies the individual mask record.

## 12. Mask quality and evaluation

### 12.1 Intersection over Union

Intersection over Union (IoU) compares a predicted region with a reference region:

\[
IoU = \frac{|A \cap B|}{|A \cup B|}
\]

Where A is the predicted mask and B is the reference mask.

An IoU of 1 means the masks match exactly. An IoU of 0 means they do not overlap.

### 12.2 Dice coefficient

The Dice coefficient is another overlap measure:

\[
Dice = \frac{2|A \cap B|}{|A|+|B|}
\]

It ranges from 0 to 1, with higher values indicating greater overlap.

### 12.3 Boundary quality

A mask can have a good area overlap while still having inaccurate boundaries in important regions. Boundary-oriented measures may therefore be used, such as boundary F-score or contour distance, depending on the task.

### 12.4 Temporal consistency

Frame-level mask quality does not guarantee temporal quality. A sequence may have good individual masks but flicker, drift or switch identity across frames.

Temporal review can assess:
- Mask stability under smooth motion.
- Consistency of object identity.
- Abrupt unexplained shape changes.
- Boundary drift.
- Correct handling of occlusion and reappearance.
- Alignment between masks and frame timestamps.

Some benchmarks use video-specific metrics or combine region overlap with temporal consistency. Always follow the benchmark or project specification rather than assuming one metric is universal.

### 12.5 Identity-aware evaluation

When masks are associated with tracked objects, evaluation may also consider whether the correct object identity is maintained. A geometrically accurate mask assigned to the wrong track is not fully correct.

## 13. Schema validation and data integrity

A segmentation dataset must be valid both geometrically and temporally.

### 13.1 Spatial checks

- Mask dimensions match the referenced frame.
- Polygon points are within permitted bounds.
- Polygon winding and closure follow the format convention.
- RLE data decodes to the expected dimensions.
- Required masks are non-empty.
- Invalid self-intersections or holes are handled according to policy.
- Overlap between masks is permitted or rejected according to the task.

### 13.2 Temporal checks

- Frame indices exist in the video.
- Timestamps are valid and consistent with the frame manifest.
- Frames are ordered according to the specified convention.
- No mask is assigned to an impossible or missing frame.
- Track references exist.
- Visibility states agree with the mask policy.
- Masks do not propagate across scene cuts without review.

### 13.3 Cross-record checks

- Every mask belongs to a known video and track.
- Track IDs remain stable within the defined scope.
- Class labels match the approved taxonomy.
- Any action or event links refer to existing records.
- Source and transformed coordinate spaces are not mixed.
- Version and provenance information are present.

## 14. Annotation workflow

1. **Read the specification.** Confirm segmentation type, object classes, frame sampling, mask format and coordinate conventions.
2. **Inspect the video.** Review the clip, frame rate, dimensions, scene cuts and difficult regions.
3. **Confirm object identities.** Use existing tracks or create IDs under the project policy.
4. **Choose temporal coverage.** Determine whether masks are dense, sampled or keyframe-based.
5. **Create masks.** Annotate visible boundaries at required frames.
6. **Link masks to tracks.** Preserve identity where evidence supports continuity.
7. **Handle difficult visibility.** Apply occlusion, truncation, blur and ignore-region policies.
8. **Propagate cautiously.** Use interpolation or model assistance only where permitted, then inspect every required output frame.
9. **Review transitions.** Pay special attention to entry, exit, overlap, occlusion and scene cuts.
10. **Validate records.** Check geometry, frame references, timestamps, identity and schema.
11. **Export and document.** Include manifests, coordinate conventions, mask encoding and dataset version.

## 15. Common errors

### 15.1 Copying one mask across moving frames

The object moves, but the mask remains fixed. This creates incorrect spatial labels even when the track ID is correct.

### 15.2 Treating a bounding box as a segmentation mask

A box includes background pixels. Use the required mask representation.

### 15.3 Drawing hidden object regions in visible masks

This mixes visible and amodal annotation. Follow the chosen segmentation type.

### 15.4 Losing identity after occlusion

A reappearing object may be assigned a new ID without sufficient reason. Review continuity evidence and tracking policy.

### 15.5 Blindly accepting propagated masks

Model predictions can drift, leak into background or switch to another object. Review propagated output.

### 15.6 Ignoring scene cuts

A mask from one camera view may not fit the next. Reassess geometry and identity at cuts.

### 15.7 Mixing coordinate spaces

Coordinates created on a resized preview may be exported as though they refer to the original frame. Record and apply the transform.

### 15.8 Using inconsistent temporal sampling

Some objects are annotated densely while others are sampled irregularly without a documented reason. Follow the sampling plan.

### 15.9 Omitting visibility metadata

A partially occluded mask may be interpreted as a complete object mask if visibility state is not recorded where required.

### 15.10 Overfitting boundaries to noise

Do not trace compression artefacts or blur as if they were stable object edges. Follow the project's boundary tolerance.

## 16. Quality assurance and adjudication

### 16.1 Review dimensions

Reviewers should assess:
- Class correctness.
- Instance identity.
- Mask boundary accuracy.
- Spatial coordinate validity.
- Frame and timestamp alignment.
- Visibility and occlusion state.
- Temporal consistency.
- Propagation and interpolation quality.
- Cross-reference integrity.

### 16.2 Error severity

A project may classify defects as:
- **Critical:** wrong object identity, missing required object, invalid or corrupted mask data.
- **Major:** substantial boundary error, incorrect visibility state, wrong frame association.
- **Minor:** small boundary deviations within a defined tolerance, non-critical metadata omissions.
- **Advisory:** stylistic or documentation improvements that do not change the target label.

The project must define its own acceptance thresholds.

### 16.3 Adjudication

When annotators disagree:
1. Identify whether the disagreement concerns class, identity, boundary, visibility or time.
2. Inspect the original source frame and adjacent frames.
3. Consult the segmentation and occlusion policy.
4. Compare the disputed mask against the visible evidence.
5. Record the resolution and any uncertainty.
6. Update examples or guidelines when the policy was unclear.

A reviewer should not reward a visually smooth mask if it is not faithful to the source. Accuracy takes priority over aesthetic neatness.

## 17. Ethics and responsible handling

Video may contain identifiable people, private spaces, vehicle details or sensitive activities. Use authorised footage and follow access, retention and sharing rules.

- Do not attempt to identify people from masks or appearance.
- Do not infer sensitive traits.
- Avoid retaining unnecessary identifying details in annotation notes.
- Do not fabricate hidden object boundaries.
- Preserve uncertainty in low-quality or ambiguous frames.
- Ensure model-assisted masks receive human review when the task requires verified ground truth.
- Respect the licence and permitted use of all source videos.

## 18. Practical labs

All exercises should use synthetic examples, purpose-created footage or properly licensed clips. These labs are intended for later completion in the GeekHub Skills Lab environment.

### Lab 1 — Compare segmentation types

Create a synthetic frame with two cars, a road and a sky region. Design:
- A semantic segmentation description.
- An instance segmentation description.
- A panoptic segmentation description.

Explain which information is preserved or lost in each representation.

**Deliverable:** Three concise annotation plans and a comparison table.

### Lab 2 — Create a track-linked mask plan

Use a storyboard of a ball moving across five frames. Assign one track ID and describe the mask required in each frame. Include one frame where the ball is partly occluded.

**Deliverable:** A frame-to-mask plan with stable identity and visibility states.

### Lab 3 — Choose keyframes

Review a synthetic sequence with a moving person, a camera cut and an occlusion. Select keyframes for manual mask annotation and explain why each frame is important.

**Deliverable:** A keyframe schedule with reasons for selection.

### Lab 4 — Audit visible versus amodal masks

Review a fictional frame where a suitcase is partly hidden behind a chair. Describe the correct visible mask and explain how an amodal mask would differ. Identify which output is required under two different task specifications.

**Deliverable:** A comparison of visible and amodal annotation policies.

### Lab 5 — Validate spatiotemporal records

Inspect a synthetic dataset with:
- A mask whose dimensions do not match the frame.
- A frame index outside the video.
- A timestamp inconsistent with the frame manifest.
- A mask referencing a missing track.
- A propagated mask crossing a scene cut without review.

Identify each issue and propose a validation rule.

**Deliverable:** A structured validation report.

### Lab 6 — Review temporal mask quality

Compare a sequence of masks with one reference sequence. Identify boundary drift, flicker, identity switches and missing occlusion states. Explain why frame-level IoU alone may not capture every defect.

**Deliverable:** A temporal quality review with corrective actions.

## 19. Knowledge check

Answer these questions before consulting the answer key.

1. What is the main difference between object detection and video segmentation?
2. How does instance segmentation differ from semantic segmentation?
3. What does panoptic segmentation combine?
4. Why is a track ID not the same thing as a mask ID?
5. What is the difference between visible and amodal segmentation?
6. Why can interpolation fail around occlusion or scene cuts?
7. What should an annotator do when an object is fully hidden in a visible-mask task?
8. Why must the coordinate space be recorded?
9. What does IoU measure?
10. Why is frame-level mask accuracy insufficient to guarantee temporal consistency?
11. Name two structural checks for a video segmentation dataset.
12. Why should model-propagated masks be reviewed?

### Answer key

1. Detection locates objects, usually with boxes; video segmentation assigns pixel or region labels across frames.
2. Semantic segmentation labels pixels by class, while instance segmentation distinguishes individual objects of the same class.
3. It combines countable object instances (“things”) and amorphous regions (“stuff”).
4. A track ID identifies an object across time; a mask ID identifies a particular mask record, often for one frame.
5. Visible segmentation labels only visible pixels; amodal segmentation represents the full object extent including hidden portions.
6. Shape, viewpoint or visibility may change abruptly, so simple propagation may produce incorrect masks or identities.
7. Follow the project policy: omit the mask or preserve a track record with an occlusion state as specified; do not invent hidden pixels.
8. Coordinates may refer to original, resized, cropped or transformed frames; the coordinate space determines how geometry is interpreted.
9. IoU measures the overlap between predicted and reference regions divided by their union.
10. A sequence can contain individually plausible masks that flicker, drift or switch identity over time.
11. Examples include checking mask dimensions against frame dimensions, validating frame indices, checking timestamp consistency and verifying track references.
12. Propagation can drift, leak into background or switch identity; predictions are not automatically verified ground truth.

## 20. Completion checklist

Before marking this lesson complete, confirm that you can:

- [ ] Explain semantic, instance and panoptic segmentation.
- [ ] Distinguish frame masks from track-linked mask sequences.
- [ ] Explain temporal sampling and keyframe selection.
- [ ] Apply a consistent coordinate convention.
- [ ] Handle occlusion, truncation and motion blur.
- [ ] Distinguish visible and amodal masks.
- [ ] Link masks to stable object identities.
- [ ] Review interpolation and model-assisted propagation.
- [ ] Validate spatial geometry and temporal references.
- [ ] Explain IoU and temporal consistency.
- [ ] Identify common mask and identity errors.
- [ ] Prepare a documented spatiotemporal annotation export.

## 21. Completion criteria

The lesson is complete when the learner can design and validate a small video segmentation package for a synthetic clip, including:
- A documented segmentation type and class taxonomy.
- At least one object with a stable track ID.
- Masks linked to multiple frame indices or timestamps.
- A stated coordinate space and frame dimension convention.
- At least one visibility or occlusion state.
- A keyframe or sampling plan.
- Valid mask and track references.
- A QA report identifying at least two temporal or spatial risks.
- No invented hidden regions in visible-mask annotations.

## 22. Further reading and reference topics

Consult current official documentation and research literature for:
- Semantic, instance and panoptic segmentation.
- Video object segmentation and video instance segmentation.
- Spatiotemporal representation and space-time volumes.
- Mask formats, polygon geometry and run-length encoding.
- Intersection over Union, Dice and boundary metrics.
- Temporal consistency and identity-aware video evaluation.
- Object tracking and mask propagation.
- Dataset versioning, annotation provenance and responsible video data handling.

Always verify the exact coordinate convention, encoding specification, benchmark protocol and licence before adopting a tool or format. Similar field names do not guarantee compatible mask representations.

---

**End of Module 06, Lesson 06.**

**Next lesson:** Module 06, Lesson 07 — Motion, Trajectories and Behaviour Annotation.
