# Module 04 · Lesson 09: Image Annotation Tools and Dataset Formats

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 04 — Image Annotation and Computer Vision  
**Lesson:** 09  
**Estimated study time:** 150–180 minutes  
**Prerequisites:** Module 04, Lessons 01–08  
**Practice data:** Synthetic examples and properly licensed images only

## 1. Purpose

Annotation work happens inside tools, but the value of the work must survive beyond the tool. A project may be annotated in one platform, reviewed in another, exported to a training pipeline and later reused for evaluation. If image files, labels, coordinates, class IDs, instance identities or metadata are lost during that journey, the dataset can become unreliable even when the original annotations were correct.

This lesson introduces the practical tool landscape and the data formats used to store and exchange computer-vision annotations. You will learn how to select a tool for a task, configure a project, import assets, manage labels, export annotations, understand common formats and validate a dataset after conversion.

**Core principle:** a tool is a working environment; a dataset format is a representation of data. Neither guarantees quality. The schema, export rules, validation and documented workflow determine whether the result is usable.

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Explain the role of an annotation platform in a computer-vision workflow.
2. Compare common annotation tools by task support, collaboration, QA, export and governance needs.
3. Configure a project with a clear taxonomy, task definition and review process.
4. Distinguish image assets, annotations, metadata, schemas and dataset manifests.
5. Recognise common formats including COCO, YOLO, Pascal VOC, CVAT XML, Label Studio JSON and masks.
6. Explain how class IDs, coordinates, image dimensions and instance IDs are represented.
7. Identify risks in importing, exporting and converting datasets.
8. Design a reproducible dataset package and validate it after export.
9. Protect image data, credentials and project information during tool use.
10. Choose a suitable tool and format for a defined project requirement.

## 3. The annotation workflow and where tools fit

A typical image annotation workflow contains these stages:

1. **Prepare assets:** collect permitted images, verify provenance, check file integrity and create stable image identifiers.
2. **Define the task:** specify classes, attributes, geometry type, inclusion rules, edge cases and output requirements.
3. **Configure the project:** create the task or project, define labels and attributes, set roles and configure review.
4. **Import data:** upload or connect images and preserve the mapping between source assets and platform records.
5. **Annotate:** create classifications, boxes, polygons, masks, keypoints or relationships.
6. **Review:** run self-checks, automated validation, peer review and adjudication.
7. **Export:** choose a format and include the required assets, annotations and metadata.
8. **Validate:** inspect schema, image references, labels, geometry, counts and sample visualisations.
9. **Version and hand off:** document the export, guideline version, conversion steps and dataset split.

An annotation platform may support several of these stages, but no platform should be assumed to perform all of them automatically. Confirm which features are available in the selected product, edition and deployment.

## 4. Understanding the tool landscape

Different tools serve different needs. A team should evaluate them against the task rather than selecting a platform only because it is popular.

### 4.1 CVAT

CVAT (Computer Vision Annotation Tool) is an annotation platform designed for computer-vision tasks. It supports workflows involving image and video annotation, including boxes, polygons, masks and keypoints, with task, job and review concepts.

Commonly relevant capabilities include:
- visual annotation interfaces for multiple geometry types;
- task and job organisation;
- annotation review and quality workflows;
- import and export for supported dataset formats;
- user and project management features depending on deployment.

Use the official documentation to confirm the exact supported formats and feature availability for the version in use. A format being supported for import does not necessarily mean every feature can be exported identically.

### 4.2 Label Studio

Label Studio is a configurable data-labeling platform. Its project configuration defines the labeling interface and the kinds of controls presented to annotators. It can be used for image classification, object detection, segmentation and other data-labeling tasks.

Important concepts include:
- project configuration and labeling interface;
- tasks and data records;
- annotations and annotator submissions;
- predictions or pre-annotations where configured;
- export formats and storage connections.

A project configuration is part of the task specification. Preserve it with the dataset or record its version so that another team can understand how the labels were produced.

### 4.3 Supervisely

Supervisely provides a computer-vision data platform with annotation, dataset management and model-related workflows. Teams may use it for image and video projects, segmentation, object detection and related tasks.

Evaluate the platform's current features, supported integrations, deployment options, export behaviour and governance controls against project requirements.

### 4.4 Other workflows and tools

Teams may also use platform-specific or specialist tools, including:
- cloud labeling services;
- open-source annotation interfaces;
- custom internal annotation applications;
- model-assisted pre-labeling tools;
- image viewers and quality-control utilities;
- conversion and dataset-management libraries.

A spreadsheet can help manage a label inventory or audit log, but it is usually not a substitute for a visual annotation interface when accurate object geometry is required.

### 4.5 Tool selection matrix

| Requirement | Questions to ask |
|---|---|
| Task support | Does it support the required labels, geometry, attributes and relationships? |
| Usability | Can annotators work accurately and efficiently with the interface? |
| Collaboration | Are roles, assignments, review and comments supported? |
| Quality control | Can the team detect errors, compare work and manage adjudication? |
| Import/export | Does it support the required formats and preserve the needed fields? |
| Interoperability | Can the data be moved to the training stack without losing meaning? |
| Security | Are access controls, deployment choices and data handling appropriate? |
| Scale | Can it handle the expected number and size of assets? |
| Cost | What are the licensing, hosting, storage and operational costs? |
| Reproducibility | Can project configuration, guideline versions and export settings be recorded? |

A strong selection decision documents both the chosen tool and the reasons alternatives were not selected.

## 5. Project configuration before annotation

Do not upload thousands of images and improvise the rules afterwards. Configure the project from a reviewed specification.

### 5.1 Define the label taxonomy

For each label, define:
- stable class ID;
- display name;
- definition;
- inclusion and exclusion criteria;
- parent class, if hierarchical;
- required or optional attributes;
- example and counterexample;
- effective guideline version.

Avoid changing class IDs casually. A display name may be improved while the stable ID remains unchanged, but only if the mapping is documented and the target format supports it.

### 5.2 Define annotation controls

Specify:
- geometry types allowed;
- whether multiple labels can apply to one image or object;
- required attributes;
- visibility and occlusion states;
- instance identity rules;
- minimum size or confidence rules, if any;
- whether empty images are valid;
- how ambiguous cases are escalated.

### 5.3 Define roles and workflow

Typical roles include:
- project administrator;
- guideline or task owner;
- annotator;
- reviewer;
- adjudicator;
- data engineer or export owner.

The same person may hold multiple roles in a small project, but sensitive or high-impact decisions should have an appropriate review trail. Apply least-privilege access: users should receive only the permissions needed for their work.

## 6. Dataset components: more than a folder of images

A reusable image dataset usually contains several related components.

| Component | Purpose | Example |
|---|---|---|
| Image assets | Original or approved image files. | image_0001.jpg |
| Annotation records | Labels and geometry. | Box, polygon, mask or class record. |
| Taxonomy | Meaning and identity of classes. | class ID 3 = watering_can |
| Metadata | Context needed to interpret an asset. | Width, height, capture group. |
| Manifest | Maps assets to records and splits. | CSV or JSONL index. |
| Guidelines | Defines annotation rules. | Version 1.2. |
| Provenance | Records where data came from and how it was processed. | Source, licence, collection date. |
| Validation report | Records checks performed and outcomes. | Schema and geometry audit. |

The image file and its annotation record are related but distinct. A label file may contain only a filename reference; if the image is renamed or moved without updating that reference, the annotation can become orphaned.

Use stable identifiers rather than relying exclusively on filenames. Store the original filename as metadata if it is useful, but do not assume filenames are globally unique.

## 7. Common dataset formats

A format defines how information is represented. The same conceptual annotation can be encoded differently across formats.

### 7.1 COCO JSON

The COCO-style JSON format is widely used for computer-vision datasets. A common structure contains top-level collections such as:
- **images:** image IDs, filenames and dimensions;
- **annotations:** annotation IDs, image references, category references and task-specific fields;
- **categories:** category IDs and names.

For object detection, an annotation commonly includes a bounding box represented as [x, y, width, height], an area value, an image ID and a category ID. Segmentation annotations may use polygon coordinate arrays or a run-length encoded representation. Keypoint annotations can include coordinate and visibility information together with a keypoint count and skeleton metadata in the category definition.

A simplified illustrative example:

    {
      "images": [
        {
          "id": 1,
          "file_name": "images/garden_001.jpg",
          "width": 1280,
          "height": 720
        }
      ],
      "categories": [
        {
          "id": 1,
          "name": "watering_can"
        }
      ],
      "annotations": [
        {
          "id": 101,
          "image_id": 1,
          "category_id": 1,
          "bbox": [120, 80, 240, 180],
          "area": 43200,
          "iscrowd": 0
        }
      ]
    }

This example is illustrative, not a complete universal COCO schema. Exact fields and requirements depend on the task and evaluator. COCO category IDs are identifiers, not necessarily the same as a model's training index. Do not assume category IDs begin at zero or are contiguous.

**Strengths:** one structured file can represent many images and annotations; supports common detection, segmentation and keypoint use cases.

**Risks:** incorrect IDs or references can break the dataset; optional fields may be interpreted differently by downstream tools; polygon and RLE details require care.

### 7.2 YOLO text format

YOLO is a family of object-detection model conventions. A common detection dataset uses one text file per image, with one line per object:

    class_id x_center y_center width height

In the common YOLO detection convention, the four geometric values are normalised relative to image width and height, typically between 0 and 1. The class ID refers to the ordered class list configured for the dataset.

For an image of width 1,000 and height 500, a box with pixel coordinates:
- x_min = 100;
- y_min = 50;
- x_max = 500;
- y_max = 250;

has:
- centre x = 300;
- centre y = 150;
- box width = 400;
- box height = 200.

Normalised values are:
- x_center = 0.30;
- y_center = 0.30;
- width = 0.40;
- height = 0.40.

The illustrative line for class 0 is:

    0 0.30 0.30 0.40 0.40

A common directory layout is:

    dataset/
      images/
        train/
        val/
      labels/
        train/
        val/
      data.yaml

The configuration file typically maps class names and dataset paths. Exact conventions vary across YOLO implementations and task types. Segmentation and pose models use task-specific label structures; do not treat the detection line format as a universal YOLO format.

**Strengths:** compact, simple and convenient for many model-training pipelines.

**Risks:** class-index order is critical; labels do not inherently carry rich metadata; filenames must match; format variants differ by task and implementation.

### 7.3 Pascal VOC XML

Pascal VOC-style detection annotations commonly use one XML file per image. Records describe the image and each object, including its class name and bounding-box coordinates.

A simplified conceptual structure:

    <annotation>
      <filename>garden_001.jpg</filename>
      <size>
        <width>1280</width>
        <height>720</height>
        <depth>3</depth>
      </size>
      <object>
        <name>watering_can</name>
        <bndbox>
          <xmin>120</xmin>
          <ymin>80</ymin>
          <xmax>360</xmax>
          <ymax>260</ymax>
        </bndbox>
      </object>
    </annotation>

VOC conventions commonly express boxes with minimum and maximum coordinates. Coordinate conventions, including whether endpoints are treated as inclusive and whether coordinates are one-based or zero-based in a particular implementation, must be checked before conversion. Never assume every XML exporter uses identical details.

**Strengths:** readable, one-image-at-a-time structure; widely recognised in classic detection workflows.

**Risks:** verbose; less suited to complex relationships and some modern segmentation or keypoint workflows without extensions.

### 7.4 CVAT formats

CVAT supports multiple import and export formats, including formats for detection, segmentation and other annotation types. Depending on the export option, data may be represented in XML, JSON, text files or image masks.

A CVAT project or task may contain information that a simpler target format cannot represent. For example, track identifiers, attributes, shapes, task metadata or interpolation details may not have direct equivalents in a target detection format.

Before export, identify:
- the exact CVAT export option;
- whether images are included;
- which annotation types are preserved;
- how labels and attributes are mapped;
- whether tracks or shapes are converted or omitted;
- how the target format represents occlusion and visibility.

Do not assume that exporting to a named format preserves every platform-specific field.

### 7.5 Label Studio JSON

Label Studio exports task records and annotation results as JSON. The structure reflects the project's labeling configuration and may include task data, annotation results, annotator information and other metadata.

The result structure depends on the labeling interface and task type. An image rectangle, polygon, brush mask or choice control will not necessarily have the same shape in the JSON. Store the labeling configuration alongside the export or record its exact version.

**Strengths:** flexible and closely connected to project configuration and task records.

**Risks:** custom configurations can produce different structures; downstream consumers need a defined schema and conversion logic.

### 7.6 Segmentation masks

A segmentation mask represents pixel-level labels. Common forms include:
- **binary mask:** target pixels versus background;
- **class-index mask:** each pixel stores a class ID;
- **instance mask:** pixels identify individual object instances;
- **colour-encoded visualisation:** colours are used to display labels, sometimes with a separate mapping table.

A visualisation colour is not automatically the class ID. RGB colours may be palette values or display choices. The mapping between pixel values and semantic labels must be explicitly documented.

Masks may be stored as PNG or another image format. Lossy compression is generally inappropriate for categorical mask values because it can introduce new pixel values and corrupt class boundaries. Use a lossless representation and validate the allowed value set.

### 7.7 Format comparison

| Format | Typical representation | Common use | Important consideration |
|---|---|---|---|
| COCO JSON | One structured JSON document | Detection, segmentation, keypoints | Validate IDs and references. |
| YOLO detection | Text file per image | Object detection training | Normalised coordinates and ordered class IDs. |
| Pascal VOC | XML file per image | Object detection | Coordinate convention must be confirmed. |
| CVAT export | Depends on selected export format | Annotation exchange | Export may not preserve all platform metadata. |
| Label Studio JSON | Task and result records | Flexible labeling workflows | Structure depends on project configuration. |
| PNG masks | Pixel values in image files | Semantic or instance segmentation | Maintain a precise pixel-value mapping. |

## 8. Coordinate systems and conversion

Coordinate conversion is a common source of silent dataset corruption.

### 8.1 Absolute and normalised coordinates

For an image of width W and height H, an absolute x-coordinate can be normalised by dividing by W; an absolute y-coordinate can be normalised by dividing by H.

For a box in corner form:
- x_min, y_min, x_max, y_max;

derive:
- box_width = x_max − x_min;
- box_height = y_max − y_min;
- centre_x = (x_min + x_max) / 2;
- centre_y = (y_min + y_max) / 2.

Then:
- normalised centre_x = centre_x / W;
- normalised centre_y = centre_y / H;
- normalised width = box_width / W;
- normalised height = box_height / H.

Check the coordinate origin, endpoint convention and clipping policy. For a zero-based pixel coordinate system, valid pixel indices usually run from 0 to W−1 and 0 to H−1, but box formats may describe continuous boundaries at image edges. The target format's convention takes precedence.

### 8.2 Resizing and image transformations

If an image is resized, cropped, rotated or letterboxed, annotations must undergo the corresponding transformation.

For simple resizing from W × H to W' × H':
- x' = x × W'/W;
- y' = y × H'/H.

For boxes, transform both corners and reconstruct the box. For polygons and keypoints, transform every point. For masks, use an appropriate resampling method: nearest-neighbour interpolation is generally required for categorical labels so that new class IDs are not invented.

Cropping may remove objects or truncate them. Rotation may change the image dimensions and the geometry. Letterboxing adds padding and therefore requires an offset as well as scaling. Record the transformation pipeline and validate the result visually.

### 8.3 Image orientation

Some image files contain orientation metadata. A viewer may display an image rotated even though the underlying pixel matrix has a different stored orientation. If image pixels are normalised during ingestion, ensure annotations use the same orientation. A mismatch can shift every annotation while leaving the numbers individually plausible.

## 9. Import and export: preserving meaning

An export is a transformation, not merely a download button.

Before importing:
- confirm file extensions and image decoding;
- check dimensions and colour channels;
- verify unique asset identifiers;
- confirm labels match the taxonomy;
- inspect a small sample in the target platform;
- preserve the source manifest and licence information.

Before exporting:
- choose the exact task format;
- confirm whether images are included or referenced;
- confirm class mapping and category IDs;
- inspect coordinate and segmentation conventions;
- include relevant metadata where supported;
- record platform, version, export settings and time;
- retain the original platform export before conversion.

After exporting:
- parse the output with a validator;
- verify all image references resolve;
- check annotation counts by class and image;
- check geometry ranges and mask values;
- render a sample overlay;
- compare before-and-after counts;
- record dropped or transformed fields;
- test the dataset in the intended downstream loader.

### 9.1 Lossless and lossy conversion

A conversion is **lossless with respect to the required schema** when all required information is preserved without changing its meaning. A conversion may be intentionally lossy if the target format cannot represent all source fields.

For example, converting a rich annotation project containing attributes, relationships and reviewer comments into a basic detection text format may preserve boxes and class IDs while dropping relationships, comments and provenance. This may be acceptable for a model-training export, but it is not a complete archival copy.

Maintain:
1. the source project or canonical export;
2. the converted training dataset;
3. a mapping or conversion report;
4. validation results.

Never call a conversion lossless simply because the exported file opens successfully.

## 10. Dataset splits and manifests

Many training pipelines organise images into training, validation and test splits. Splitting is not just moving files into folders; it is a controlled dataset decision.

- **Training split:** used to fit model parameters.
- **Validation split:** used for model selection and tuning.
- **Test split:** reserved for final evaluation and should not be repeatedly used to tune the model.

Avoid leakage. Near-duplicate images, frames from the same video, images from the same capture session or images of the same physical subject may need to remain in the same split. Otherwise, evaluation can overstate generalisation.

A dataset manifest can record:
- stable asset ID;
- relative image path;
- image width and height;
- split;
- class or annotation counts;
- source group or capture group where appropriate;
- content checksum;
- licence or usage basis;
- annotation and guideline version.

Do not expose sensitive capture metadata unnecessarily. Use only metadata needed for the project and apply the relevant privacy rules.

## 11. Dataset validation checklist

Validation should be automated where possible and supplemented by visual review.

### 11.1 Structural checks

- every referenced image exists;
- every image has a unique stable ID;
- annotation IDs are unique within the required scope;
- every category reference resolves to a defined category;
- required fields are present and correctly typed;
- file paths are relative and portable where possible;
- image dimensions match the actual image files.

### 11.2 Geometry checks

- coordinates are finite numbers;
- boxes have positive width and height;
- coordinates follow the target convention;
- boxes are within allowed image bounds or explicitly clipped;
- polygons have enough valid points and do not self-intersect where prohibited;
- masks use only permitted values;
- keypoints use the agreed coordinate and visibility conventions;
- transformed annotations remain aligned with the transformed images.

### 11.3 Semantic checks

- class IDs map to the intended names;
- no labels are silently remapped;
- annotation counts are plausible;
- empty images are represented according to the specification;
- instance IDs follow the project's identity rules;
- attributes and relationships remain attached to the correct entities;
- class balance and split distribution are reviewed.

### 11.4 Visual checks

Render overlays for a sample from every important class and image condition. Include difficult examples: small objects, crowded scenes, occlusion, unusual aspect ratios and images near the edge of the dataset's quality limits.

A dataset can pass structural validation and still contain wrong labels. Programmatic checks and visual inspection are complementary.

## 12. Worked example: Northstar export pipeline

Northstar is a fictional community-garden project. Annotators label watering cans, hand tools, people and plant beds in a visual platform. The team needs:
- rich project records for review and traceability;
- COCO-style annotations for detection and segmentation experiments;
- a YOLO detection export for a model-training experiment.

The project follows this process:

**Step 1 — Canonical source**
Keep the reviewed platform project and a versioned source export. Record the platform version, project configuration, label taxonomy and guideline version.

**Step 2 — Define mappings**
Map stable internal class IDs to COCO category IDs and to the ordered YOLO class list. Keep a mapping table. Do not assume the numeric IDs are identical.

**Step 3 — Export COCO**
Export image records, categories and supported annotation types. Validate image IDs, annotation IDs, category references, dimensions, boxes and segmentation representation.

**Step 4 — Convert detection labels**
For each target box, derive centre coordinates and normalise by the corresponding image dimensions. Write one label file per image and ensure the class index matches the YOLO configuration.

**Step 5 — Handle unsupported fields**
The YOLO detection export does not preserve all project attributes, reviewer comments or scene relationships. Record these omissions in a conversion report. Keep the canonical source export for complete traceability.

**Step 6 — Validate**
Compare image counts and class counts, parse all output files, check coordinate ranges, and render overlays for a stratified sample. Load the dataset with the intended training library before declaring it ready.

**Step 7 — Release**
Package the export with a README, manifest, class mapping, guideline reference, validation report and version identifier.

This process creates two task-specific datasets from one reviewed source without pretending they contain identical information.

## 13. Practical lab 1 — Compare annotation tools

Choose a hypothetical project that needs bounding boxes, polygons, review and export. Compare at least three tools using the matrix in Section 4.5.

Document:
- task support;
- collaboration and QA;
- import/export formats;
- security and deployment considerations;
- cost and scale;
- one recommended option and the trade-offs.

Use official documentation for current feature claims.

## 14. Practical lab 2 — Design a project configuration

Create a synthetic taxonomy for a small garden dataset with at least five object classes. Define stable IDs, names, descriptions, inclusion rules and any required attributes.

Then write the project configuration requirements:
- geometry types;
- annotator and reviewer roles;
- visibility states;
- empty-image handling;
- guideline version;
- adjudication route.

## 15. Practical lab 3 — Read and inspect dataset formats

Create a tiny synthetic dataset with two images and a few objects. Represent the same detection annotations in:
- a COCO-style JSON structure;
- YOLO detection text files;
- Pascal VOC-style XML.

For each representation, identify image references, class mapping, coordinates and annotation identity. State what information is missing or represented differently.

## 16. Practical lab 4 — Convert coordinates

Use a synthetic image with known dimensions. Convert at least three boxes from corner coordinates to centre-based normalised coordinates. Convert them back and verify that the reconstructed boxes match the originals within the defined precision.

Include a boundary case and explain how your coordinate convention treats the image edges.

## 17. Practical lab 5 — Validate an export

Design a validator checklist or simple validation script for:
- missing image files;
- duplicate IDs;
- unknown class IDs;
- negative or zero box dimensions;
- out-of-range normalised coordinates;
- invalid mask values;
- missing annotation references.

Create synthetic faulty records and show which validation rule catches each one. Do not use real client images or private data.

## 18. Practical lab 6 — Prepare a reproducible handoff

Package a synthetic dataset with:
- images or clearly documented image references;
- annotation export;
- taxonomy and class mapping;
- manifest and split definitions;
- guideline version;
- conversion notes;
- validation report;
- README with intended use and limitations.

A new team member should be able to understand the package without asking the original annotator to explain undocumented assumptions.

## 19. Dataset handoff checklist

- [ ] The selected tool supports the required task types.
- [ ] Project configuration and label taxonomy are versioned.
- [ ] Source assets have stable identifiers and provenance.
- [ ] The canonical export is retained.
- [ ] The target format and its exact convention are documented.
- [ ] Class mappings are explicit and stable.
- [ ] Image dimensions and coordinate systems are verified.
- [ ] Image transformations are reflected in annotation geometry.
- [ ] Unsupported fields and conversion losses are documented.
- [ ] All image and category references resolve.
- [ ] Structural and geometry checks pass.
- [ ] Visual overlays have been inspected.
- [ ] Dataset splits avoid relevant leakage risks.
- [ ] The manifest, README and validation report are included.
- [ ] Access permissions and data handling meet project requirements.

## 20. Knowledge check

### Questions

1. Why is an annotation platform not the same thing as a dataset format?
2. What are the common top-level components of a COCO-style detection dataset?
3. In the common YOLO detection convention, what do the four numeric geometry values represent?
4. Why is class ordering important when exporting to YOLO text labels?
5. What should be checked before assuming Pascal VOC box coordinates match another format?
6. Why should categorical segmentation masks generally use lossless storage and nearest-neighbour resampling?
7. What is a canonical source export, and why retain it?
8. Give an example of information that may be lost when converting a rich platform project to a simple detection format.
9. Why can a dataset pass structural validation but still be unsuitable for training?
10. What is data leakage in dataset splitting, and how can grouped images cause it?

### Answer guide

1. The platform is the environment used to create and manage annotations; the format is how annotations and related data are encoded for storage or exchange.
2. Images, annotations and categories, with task-specific fields and optional metadata.
3. Normalised centre x, centre y, width and height, relative to image dimensions.
4. Each numeric class index is interpreted using the ordered class list; a different order changes the meaning of labels.
5. Coordinate origin, endpoint inclusion and indexing convention, as well as image dimensions.
6. Lossy compression or interpolated pixel values can introduce invalid class values and corrupt boundaries.
7. It is the retained source representation from the reviewed project; it allows traceability and future conversions without depending on a lossy training export.
8. Reviewer comments, relationships, rich attributes, track information or provenance metadata may be dropped.
9. Structural validation checks file and schema integrity, not necessarily semantic correctness or visual alignment.
10. Leakage occurs when closely related examples appear across splits, allowing evaluation to benefit from information too similar to training data. Group related frames or capture sessions into the same split where appropriate.

## 21. Completion criteria

You are ready to move on when you can:

- compare annotation tools against a project requirement;
- describe the components of a reusable image dataset;
- recognise the structure and limitations of COCO, YOLO and Pascal VOC;
- explain how segmentation masks and platform-specific exports represent labels;
- convert box coordinates using a defined convention;
- identify likely losses during format conversion;
- design structural, geometric and visual validation checks;
- prepare a reproducible dataset handoff with provenance and version information.

## 22. Further reading

Use current official documentation and check the version relevant to your workflow:

- [CVAT documentation](https://docs.cvat.ai/) — annotation projects, supported formats, import and export workflows.
- [COCO dataset](https://cocodataset.org/) — dataset structure and evaluation conventions.
- [Ultralytics dataset documentation](https://docs.ultralytics.com/datasets/) — dataset organisation and task-specific YOLO formats.
- [Label Studio documentation](https://labelstud.io/guide/) — project configuration, annotation results and exports.
- [Supervisely documentation](https://docs.supervisely.com/) — computer-vision data and annotation workflows.
- [Datumaro documentation](https://datumaro.com/docs/) — dataset formats, conversion and dataset management.

**Remember:** the export is only as trustworthy as the mapping, conventions and validation behind it. Preserve the source, document transformations and test the dataset in the system that will consume it.

---

**End of Module 04, Lesson 09.**  
**Next lesson:** Module 04, Lesson 10 — Integrated Computer Vision Annotation Project.
