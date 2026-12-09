# Module 04 · Lesson 10: Integrated Computer Vision Annotation Project

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 04 — Image Annotation and Computer Vision  
**Lesson:** 10  
**Estimated study time:** 180–240 minutes  
**Prerequisites:** Module 04, Lessons 01–09  
**Practice data:** Synthetic examples and properly licensed images only

## 1. Project purpose

Welcome to the capstone of Module 04. In the previous nine lessons, you learned how to inspect image data, define visual taxonomies, classify images, draw bounding boxes and polygons, create segmentation masks, annotate keypoints, describe visual relationships, perform quality assurance and work with annotation platforms and dataset formats.

Now you will combine those skills in one end-to-end project.

You are the annotation operations team for **Northstar Community Gardens**, a fictional organisation creating a computer-vision dataset to help analyse garden scenes. The project needs a reliable collection of image annotations that can support several computer-vision experiments.

You will plan the project, define its scope, prepare the dataset, configure annotation rules, annotate different visual elements, review the results, adjudicate disagreements, export the data and prepare a reproducible handoff.

This is an instructional project specification. It includes synthetic records and expected deliverables so that the complete curriculum can later be used in GeekHub Skills Lab. It does not require you to access real garden images or perform the practical labs now.

**Capstone principle:** a successful annotation project is not simply a folder full of labelled pictures. It is a documented, quality-controlled and reproducible data product.

## 2. Project brief

Northstar wants to develop a dataset of community-garden scenes. The images may contain:
- people working in garden spaces;
- watering cans and hand tools;
- plant beds and individual plants;
- pathways and garden structures;
- interactions between people and objects.

The organisation wants to explore several possible computer-vision tasks:
1. image-level scene classification;
2. object detection;
3. polygon annotation for selected objects;
4. semantic segmentation of selected scene regions;
5. instance segmentation for individual countable objects;
6. human keypoint annotation in a limited, explicitly approved subset;
7. visual attributes and relationships.

Not every image must receive every annotation type. The project specification determines which labels and layers apply to which image groups.

### 2.1 Project constraints

- The dataset is fictional for this lesson; all examples and identifiers are synthetic.
- Any real image used in future practice must be properly licensed or otherwise authorised.
- Do not use private images of identifiable people without an appropriate legal basis and project approval.
- Do not infer sensitive personal characteristics from images.
- Annotate visible evidence, not assumptions about ownership, identity, intention or background.
- Preserve original source assets and maintain an audit trail.
- Use one versioned taxonomy and guideline for each approved production batch.
- Keep training, validation and test splits separate and document the split logic.

## 3. Learning objectives

By the end of this capstone, you should be able to:

1. Translate a project brief into a scoped annotation specification.
2. Prepare a dataset inventory, manifest and annotation-ready package.
3. Design a controlled taxonomy and task-specific annotation schema.
4. Select suitable annotation types for different visual questions.
5. Apply classification, boxes, polygons, masks, keypoints, attributes and relationships coherently.
6. Maintain object identity and cross-layer consistency.
7. Conduct automated and human quality checks.
8. Resolve disagreements and document adjudication decisions.
9. Export task-specific datasets and validate their integrity.
10. Produce a professional dataset handoff and project report.

## 4. Define scope before annotation

A project should specify what it will and will not annotate. A vague brief leads to inconsistent outputs, unnecessary work and unreliable datasets.

### 4.1 In-scope content

For the Northstar pilot, the team will consider:
- visible garden scenes;
- visible people as generic person instances where approved;
- visible watering cans and hand tools;
- plant beds and selected individual plants;
- pathways and selected garden structures;
- defined visual attributes such as colour or visible condition;
- directly observable spatial and interaction relationships.

### 4.2 Out-of-scope content

The team will not annotate:
- a person's identity, ethnicity, religion, health or other sensitive traits;
- inferred ownership of tools or property;
- inferred intent, employment status or relationship between people;
- hidden object details that cannot be established visually;
- labels outside the approved taxonomy;
- unsupported claims about plant species;
- image content that is prohibited by the project's data-use rules.

When an image contains an out-of-scope or uncertain case, use the project's defined exclusion, unknown or escalation state. Do not invent a label to make a record look complete.

### 4.3 Define the unit of annotation

The project uses several units:

| Unit | Meaning | Example |
|---|---|---|
| Image | One complete image asset. | One garden photograph. |
| Scene | The overall visual context represented in an image. | Community garden. |
| Object instance | One individual visible entity. | One watering can. |
| Region | A defined area of pixels. | Plant-bed area. |
| Keypoint | A landmark on a defined entity. | Approved wrist or shoulder point. |
| Relationship | A defined connection between entities. | Person holding watering can. |

Do not confuse image-level labels with object-level labels. An image may contain several objects and multiple instances of the same class.

## 5. Project architecture and deliverables

The Northstar project will produce a collection of linked deliverables.

| Deliverable | Purpose |
|---|---|
| Project charter | Defines purpose, scope, users and constraints. |
| Dataset inventory | Describes assets, formats, dimensions and data quality. |
| Data manifest | Maps stable IDs to image paths and metadata. |
| Taxonomy | Defines classes, attributes and relationship vocabulary. |
| Annotation guidelines | Defines rules, examples and edge-case decisions. |
| Platform configuration | Defines project labels, controls and roles. |
| Annotation dataset | Stores the reviewed labels and geometry. |
| QA plan | Defines review methods, metrics and acceptance criteria. |
| Adjudication log | Records disagreements and final decisions. |
| Export package | Contains task-specific dataset formats. |
| Validation report | Records structural, semantic and visual checks. |
| Handoff README | Explains how to use and reproduce the dataset. |

The project should preserve the canonical source annotations separately from any simplified training export.

## 6. Dataset preparation

Before opening the annotation platform, establish what data exists and whether it can be used.

### 6.1 Dataset inventory

A dataset inventory should record:
- stable asset ID;
- source filename or approved storage reference;
- file format;
- width and height;
- colour channels where relevant;
- file size;
- checksum or content hash;
- source and licence/authorisation reference;
- capture group or collection batch where permitted;
- ingestion status;
- quality flags;
- intended split, once assigned.

Example synthetic inventory:

| Asset ID | Filename | Dimensions | Format | Initial status |
|---|---|---:|---|---|
| NSG-0001 | garden_001.jpg | 1280 × 720 | JPEG | Accepted |
| NSG-0002 | garden_002.jpg | 1920 × 1080 | JPEG | Accepted |
| NSG-0003 | garden_003.png | 1024 × 1024 | PNG | Review |
| NSG-0004 | garden_004.jpg | 640 × 480 | JPEG | Accepted |

The values are illustrative. The project must inspect actual files rather than relying on filenames or assumptions.

### 6.2 Initial data checks

Check:
- files open successfully;
- image dimensions are readable;
- files are not corrupt or truncated;
- duplicate files are identified;
- orientation is handled consistently;
- images are not unexpectedly blank;
- source permissions are recorded;
- image paths are stable and portable.

A checksum can help detect exact duplicate files, but visually similar images may have different checksums. Near-duplicate detection requires a separate method and should be used with care.

### 6.3 Dataset manifest

A simple manifest might include:

| Field | Example |
|---|---|
| asset_id | NSG-0001 |
| image_path | images/garden_001.jpg |
| width | 1280 |
| height | 720 |
| split | train |
| source_group | collection_A |
| guideline_version | 1.0 |
| status | ready_for_annotation |

Avoid including unnecessary personal or sensitive metadata. Use relative paths where possible so that the package can be moved without breaking references.

## 7. Design the taxonomy

A taxonomy gives every annotator a shared vocabulary.

### 7.1 Northstar object classes

The pilot taxonomy includes:

| Class ID | Class name | Definition | Example |
|---:|---|---|---|
| 1 | person | A visible human figure, labelled generically. | Person working near a bed. |
| 2 | watering_can | A visible watering can. | Can on a pathway. |
| 3 | hand_tool | A visible hand-operated garden tool in scope. | Trowel or hand fork. |
| 4 | plant_bed | A defined cultivated planting area. | Raised vegetable bed. |
| 5 | individual_plant | A separately identifiable plant when the task requires instance-level labels. | One potted plant. |
| 6 | pathway | A visible walkable path area. | Garden path. |
| 7 | garden_structure | A defined non-plant garden structure. | Raised-bed frame or trellis. |

The class list is intentionally limited. A production taxonomy should include detailed inclusion and exclusion rules, parent classes if needed, and examples of ambiguous cases.

### 7.2 Attributes

Selected object attributes include:

| Attribute | Allowed values | Applies to |
|---|---|---|
| visible_colour | black, white, red, blue, green, brown, yellow, other, unknown | Objects where colour is clearly visible. |
| visible_condition | intact, visibly_damaged, unknown | In-scope physical objects. |
| visibility | clear, partly_occluded, heavily_occluded | Object instances where the rule applies. |
| truncation | not_truncated, truncated_by_image_edge | Object instances. |
| orientation | front, side, rear, top, unclear, not_applicable | Classes for which orientation is meaningful. |

Only assign an attribute when the image and guideline support it. The value “unknown” is not a substitute for an annotator skipping a difficult decision; its use must follow a defined rule.

### 7.3 Relationship vocabulary

The pilot may use a small controlled set:
- holding;
- beside;
- on;
- inside;
- part_of;
- overlapping;
- watering.

Each relation needs a definition, directionality rule and valid subject/object class combinations. For example, “person holding watering_can” is directional. “Beside” may be treated as symmetric if the schema defines it that way.

## 8. Match annotation types to project questions

Different tasks require different representations.

| Project question | Annotation type | Output |
|---|---|---|
| Does this image show a garden scene? | Image classification | Image-level class. |
| Where is each watering can? | Object detection | Bounding box and class. |
| What is the outline of this plant bed? | Polygon annotation | Ordered boundary points. |
| Which pixels belong to plant beds or pathways? | Semantic segmentation | Class mask. |
| Which pixels belong to each individual watering can? | Instance segmentation | Per-instance mask or ID map. |
| Where are approved body landmarks? | Keypoints | Named points and visibility states. |
| What visible properties does an object have? | Attribute annotation | Controlled values. |
| How are two objects connected? | Relationship annotation | Subject-predicate-object record. |

Do not apply every annotation type to every image merely because the platform supports it. Annotation scope should follow the project question and the approved schema.

## 9. Annotation workflow

The project uses a controlled workflow:

1. Asset ingestion and validation.
2. Image-level classification.
3. Object detection and instance identification.
4. Polygon or mask annotation for selected classes.
5. Keypoint annotation for the approved subset.
6. Attributes and relationships.
7. Annotator self-review.
8. Automated validation.
9. Peer and expert review.
10. Adjudication and correction.
11. Export and dataset validation.
12. Handoff and release.

Each stage should record its status. A completed annotation is not automatically approved for release.

### 9.1 Image-level classification

For each image, assign the required scene label from the approved taxonomy. The project may allow more than one scene label if the schema explicitly supports multi-label classification.

Do not label an image “community garden” simply because it contains a plant. Apply the project definition of the scene category.

### 9.2 Object detection

For each eligible object instance:
- assign the correct class;
- draw a box according to the visible-object rule;
- use a unique instance identifier;
- apply visibility and truncation attributes where required;
- do not merge separate objects into one box;
- do not create duplicate boxes for the same instance.

For partly hidden objects, follow the guideline's rule for visible extent or estimated full extent. If the hidden extent is not reliably inferable, do not fabricate it.

### 9.3 Polygon annotation

Use polygons for objects or regions where a boundary is required. Place vertices along meaningful changes in contour. Avoid unnecessary points, self-intersections and accidental gaps.

For a plant bed, the guideline must clarify whether the polygon traces the frame, soil area, planting area or visible vegetation. Those are not necessarily the same region.

### 9.4 Semantic and instance segmentation

For semantic segmentation, assign each pixel to the defined class. For instance segmentation, preserve separate identities for countable objects.

Example:
- all pathway pixels may share one semantic class;
- two separate watering cans need distinct instance identities;
- plant-bed pixels may be one semantic region or multiple instances depending on the task.

Do not confuse a colour-coded preview with the underlying class or instance IDs. The export must include a documented mapping.

### 9.5 Keypoints

Keypoints are used only for a defined subset and only where project approval and data-use rules permit. Use the specified landmark names, topology and visibility states.

A keypoint that is hidden, outside the image or not reliably identifiable must receive the appropriate visibility state rather than an invented coordinate. Avoid unnecessary anatomical detail beyond the task's approved schema.

### 9.6 Attributes and relationships

Attributes describe one entity; relationships connect entities. A person being near a watering can does not prove that they are holding it. Use the interaction label only when the visual evidence supports the relationship.

## 10. Maintain consistency across annotation layers

Integrated projects create cross-layer dependencies. A single object may appear in a box layer, a polygon layer, an instance mask and an attribute record. These records must refer to the same object when they represent the same instance.

### 10.1 Identity rules

Define:
- the scope of instance IDs;
- whether IDs are unique per image, task or dataset;
- how IDs are maintained across exports;
- how IDs behave when an object is split, merged or corrected;
- whether object identity persists across video frames (not part of this image-only pilot unless separately specified).

Do not assume that a platform's internal identifier will be preserved in every export format. Maintain a mapping if required.

### 10.2 Cross-layer consistency checks

Examples:
- every object-level attribute references a valid object;
- a relationship's subject and object IDs exist;
- a box and mask representing the same object have compatible class labels;
- a keypoint set references the correct person instance;
- image-level labels do not contradict the project rules;
- instance IDs are not reused for different objects within the required scope.

Cross-layer consistency is one of the most important checks in an integrated dataset.

## 11. Platform setup and team roles

Choose a platform that supports the required annotation types and review workflow. CVAT, Label Studio and other suitable tools may be considered; confirm current feature support and export behaviour before choosing.

Configure:
- project name and description;
- taxonomy and attributes;
- annotation controls;
- task assignments;
- reviewer and adjudicator roles;
- guideline link and version;
- allowed import and export formats;
- access permissions;
- audit and backup practices.

Suggested responsibilities:

| Role | Responsibility |
|---|---|
| Project lead | Owns scope, schedule and acceptance criteria. |
| Data steward | Manages assets, manifest, provenance and access. |
| Guideline owner | Maintains taxonomy and annotation rules. |
| Annotator | Produces annotations and self-reviews work. |
| Reviewer | Checks quality and records defects. |
| Adjudicator | Resolves disputed cases and approves rule interpretations. |
| Export owner | Packages, converts and validates datasets. |

One person may hold multiple roles in a small team, but responsibilities should still be explicit.

## 12. Quality assurance plan

The Northstar project uses multiple quality controls.

### 12.1 Automated checks

- file existence and image decoding;
- unique asset and annotation IDs;
- valid category references;
- required attributes;
- coordinate ranges and positive box dimensions;
- valid polygon structure;
- permitted mask values;
- valid keypoint visibility states;
- relationship references to existing entities;
- cross-layer class and identity consistency.

### 12.2 Human review

Review a defined sample across:
- every class;
- different image conditions;
- crowded and simple scenes;
- small and large objects;
- occlusion and truncation cases;
- each annotator or production group;
- each guideline version.

Use random or stratified sampling for quality estimation and risk-based sampling to target difficult examples. Report the sampling method and do not present a targeted risk sample as an unbiased estimate of the whole dataset.

### 12.3 Defect severity

- **Critical:** dataset integrity, safety, privacy or core label meaning is compromised.
- **Major:** a material class, geometry, omission or identity error affects task performance.
- **Minor:** a limited defect within the project's defined tolerance.

Severity must be tied to impact and project criteria, not the identity or seniority of the annotator.

### 12.4 Acceptance and release

A batch may be:
- accepted;
- accepted with documented limitations;
- returned for rework;
- held for adjudication;
- rejected due to unresolved critical issues.

Define thresholds before production. Do not invent a universal acceptance percentage; different tasks and risk levels require different criteria.

## 13. Adjudication scenario

Two annotators review synthetic image NSG-0003.

- Annotator A labels a partly hidden object as a hand_tool and draws a box around the visible region.
- Annotator B labels it as a garden_structure and draws a larger estimated box.
- The object is partly covered by foliage.

The adjudicator:
1. preserves both independent annotations;
2. checks the class definitions and visible evidence;
3. determines whether the class can be identified confidently;
4. applies the project's box convention;
5. records the decision and guideline version;
6. marks the case unresolved if the evidence is insufficient;
7. checks whether similar cases exist elsewhere in the batch.

The adjudicator must not choose an answer simply because one annotator is more experienced. The decision must be supported by the task rules and evidence.

## 14. Export strategy

The canonical source project should retain the full annotation detail and review history where possible. Separate exports may be created for different tasks.

| Export | Intended use | Key checks |
|---|---|---|
| COCO-style JSON | Detection, segmentation or keypoint experiments | IDs, category mapping, image references, geometry and task fields. |
| YOLO detection | Detection training | Class order, normalised coordinates, image-label pairing. |
| Pascal VOC XML | Compatible detection workflows | Coordinate convention and object records. |
| Class masks | Semantic segmentation | Pixel-value mapping and lossless storage. |
| Instance masks | Instance segmentation | Unique instance IDs and class mapping. |
| Project-native export | Archival and review | Platform version, metadata and preserved fields. |

Not every export will preserve every attribute, relation or review field. Record all fields that are omitted, transformed or mapped. Keep the canonical source so future users can create a different task-specific export.

## 15. Dataset split and release design

The dataset split must reflect the intended evaluation. Related images from the same capture session or near-duplicate sequence should not be randomly scattered across training and test sets if that creates leakage.

The split plan should:
- identify the grouping unit;
- define the split method and random seed where applicable;
- preserve class and condition coverage where feasible;
- avoid leakage between related assets;
- document any class imbalance;
- retain a manifest of final split membership.

The test set should remain protected from repeated tuning. If it is used repeatedly to make modelling decisions, it is no longer an independent final test.

## 16. Project reporting

A final report should answer five questions:

1. What was the project intended to produce?
2. What data and annotation rules were used?
3. What work was completed and reviewed?
4. What quality evidence supports acceptance?
5. What limitations and next steps remain?

Suggested report structure:

### Executive summary
Briefly state the dataset purpose, scope, status and major findings.

### Dataset summary
Report asset counts, dimensions, formats, exclusions, split counts and provenance status.

### Annotation summary
Report counts by task type and class. Distinguish images, object instances, masks, keypoints and relationships.

### Quality summary
Report review sample size, sampling method, acceptance rate, defects by severity, adjudication count and relevant task-specific metrics.

### Limitations
Record uncertain cases, class imbalance, unsupported export fields, image quality limitations and any unreviewed portions.

### Release decision
State accepted, accepted with limitations, held or rejected, with the authorised decision-maker and date.

### Follow-up actions
List the corrective actions, owners, due dates and verification method.

## 17. Practical lab 1 — Write the project charter

Create a one-page charter for the Northstar project. Include:
- purpose;
- intended users;
- task scope;
- in-scope and out-of-scope labels;
- constraints;
- roles;
- deliverables;
- acceptance and release authority.

Make the scope precise enough that two independent teams would make similar decisions.

## 18. Practical lab 2 — Prepare the dataset and taxonomy

Create a synthetic inventory of at least 10 image records. Define a taxonomy with stable IDs, definitions, attributes and relationship predicates.

Include at least:
- one out-of-scope example;
- one ambiguous example;
- one partly occluded object;
- one image with multiple instances of the same class.

## 19. Practical lab 3 — Annotate a representative image set

Using properly licensed images or synthetic sample assets, design annotations for:
- image classification;
- bounding boxes;
- at least one polygon;
- a semantic region mask;
- separate instance identities;
- a limited keypoint example where approved;
- attributes and relationships.

The purpose is to demonstrate how the annotation layers work together, not to maximise the number of labels.

## 20. Practical lab 4 — Run integrated quality checks

Create a quality checklist and inspect the sample dataset. Check:
- schema validity;
- geometry;
- missing objects;
- duplicate instances;
- class and attribute consistency;
- relationship references;
- mask values;
- keypoint visibility;
- guideline compliance.

Record at least five synthetic defects and classify their severity.

## 21. Practical lab 5 — Adjudicate and correct

Create two deliberately different annotations for a difficult example. Preserve both original submissions. Apply the guideline, record the decision and identify whether the case reveals a rule gap.

Document any rework and verify the corrected result.

## 22. Practical lab 6 — Export, validate and hand off

Prepare a task-specific export and a handoff package containing:
- canonical annotation source or source reference;
- image manifest;
- taxonomy and class mapping;
- guideline version;
- dataset split manifest;
- converted export;
- validation report;
- adjudication log;
- README with intended use and limitations.

Run structural and visual checks. Confirm that a new team member could understand the package without relying on undocumented explanations.

## 23. Final capstone checklist

### Planning
- [ ] Project purpose and intended use are clear.
- [ ] Scope and exclusions are defined.
- [ ] Roles and responsibilities are assigned.
- [ ] Acceptance criteria are documented.

### Data preparation
- [ ] Asset provenance and usage permissions are recorded.
- [ ] Images are readable and inventoried.
- [ ] Stable identifiers and manifest are available.
- [ ] Duplicate and quality checks are documented.

### Annotation design
- [ ] Taxonomy and schema are versioned.
- [ ] Annotation types match the project questions.
- [ ] Guidelines contain examples and edge-case rules.
- [ ] Identity and cross-layer reference rules are clear.

### Production
- [ ] Annotators use the approved project configuration.
- [ ] Self-review and status tracking are completed.
- [ ] Uncertain cases are escalated.
- [ ] Original submissions are preserved.

### Quality
- [ ] Automated checks pass or have documented exceptions.
- [ ] Human review sample and method are recorded.
- [ ] Defects are classified and resolved.
- [ ] Adjudication decisions are traceable.
- [ ] Corrective actions are verified.

### Export and handoff
- [ ] Canonical source is retained.
- [ ] Export format and conventions are documented.
- [ ] Class and coordinate mappings are validated.
- [ ] Images and annotations resolve correctly.
- [ ] Dataset splits are documented and checked for leakage.
- [ ] Validation report and README are included.
- [ ] Limitations and release decision are explicit.

## 24. Knowledge check

### Questions

1. Why should a project charter and scope be defined before annotation begins?
2. What is the difference between an image-level label and an object-instance label?
3. Why should not every annotation type be applied to every image?
4. What is the purpose of stable instance identifiers across annotation layers?
5. Give two examples of cross-layer consistency checks.
6. Why should original independent annotations be preserved during adjudication?
7. What is the difference between random sampling and risk-based sampling?
8. Why should a canonical source export be retained when creating task-specific exports?
9. How can near-duplicate images create dataset leakage?
10. What evidence should a final release report contain?

### Answer guide

1. It defines the problem, boundaries, responsibilities and acceptance conditions so the team can work consistently.
2. An image-level label describes the whole image; an instance label identifies one individual object within it.
3. Each task should serve a defined question. Unnecessary layers add cost and can introduce unsupported or inconsistent labels.
4. They allow boxes, masks, attributes, keypoints and relationships to refer to the same object reliably.
5. An attribute must reference an existing instance; a relationship must reference valid subject and object IDs; a box and mask for the same instance should have compatible class labels.
6. It preserves the audit trail and makes the disagreement and decision process reviewable.
7. Random sampling supports an unbiased sample estimate under its design; risk-based sampling deliberately targets likely or high-impact defects.
8. Simpler exports may omit attributes, relations, review history or provenance fields needed for future work.
9. Similar images in both training and test sets can make evaluation appear better than true generalisation.
10. Dataset scope and counts, sampling method, review findings, task-specific metrics, defects, adjudication, limitations and the authorised release decision.

## 25. Completion criteria

The capstone is complete when you can:

- translate a brief into a clear project specification;
- prepare a manifest and annotation-ready dataset package;
- define and apply a controlled visual taxonomy;
- explain how multiple annotation types work together;
- preserve object identity and cross-layer consistency;
- plan and conduct quality checks;
- resolve or escalate disagreements with traceable decisions;
- export and validate task-specific dataset representations;
- prepare a professional handoff and release report.

## 26. Further reading

Use current official documentation and confirm the versions relevant to your project:

- [CVAT documentation](https://docs.cvat.ai/) — annotation, review, project organisation and dataset formats.
- [COCO dataset](https://cocodataset.org/) — object detection, segmentation, keypoints and evaluation resources.
- [Ultralytics dataset documentation](https://docs.ultralytics.com/datasets/) — dataset structures for supported YOLO tasks.
- [Label Studio documentation](https://labelstud.io/guide/) — project configuration, annotation and export workflows.
- [Datumaro documentation](https://datumaro.com/docs/) — dataset conversion, validation and management.
- [NIST AI Risk Management Framework](https://www.nist.gov/itl/ai-risk-management-framework) — risk-aware development and governance principles.

---

## Module 04 completion

Congratulations! You have reached the end of **Module 04 — Image Annotation and Computer Vision**.

Across these ten lessons, you have studied the full visual annotation lifecycle:

1. Image data and visual annotation fundamentals.
2. Image classification and label taxonomies.
3. Object detection and bounding-box annotation.
4. Polygon annotation and object boundaries.
5. Semantic and instance segmentation.
6. Keypoints, landmarks and pose annotation.
7. Visual attributes, relationships and complex scenes.
8. Image annotation quality assurance and adjudication.
9. Image annotation tools and dataset formats.
10. Integrated computer vision annotation project.

The central professional lesson is that annotation is not just drawing shapes around objects. It is a disciplined data operation involving clear specifications, visual judgement, consistent schemas, quality control, ethical data handling, traceability and reproducible delivery.

**Module 04 status: complete.**

**Next module:** Module 05 — Audio and Speech Annotation.
