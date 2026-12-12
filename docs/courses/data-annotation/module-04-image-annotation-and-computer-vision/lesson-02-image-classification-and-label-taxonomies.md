# Module 04 · Lesson 02: Image Classification and Label Taxonomies

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 04 — Image Annotation and Computer Vision  
**Lesson:** 02  
**Estimated study time:** 90–120 minutes  
**Prerequisites:** Module 04, Lesson 01  
**Practice data:** Synthetic descriptions and properly licensed images only

## 1. Purpose

Image classification is one of the most common computer vision tasks. It assigns one or more category labels to an image based on its visual content. The task may appear simple—look at an image and choose a label—but reliable classification requires carefully designed categories, clear decision rules and consistent treatment of ambiguous examples.

A classifier is only as useful as the labels and examples used to train and evaluate it. If annotators interpret categories differently, the dataset may contain contradictory labels. If the taxonomy is incomplete, annotators may force images into unsuitable categories. If labels overlap without clear rules, the model may learn inconsistent boundaries.

This lesson focuses on designing and applying image classification labels. It builds on the previous lesson's introduction to image data and visual evidence.

The central principle is: **classify according to the defined taxonomy and visible evidence—not personal preference, assumptions or what the image might contain outside the frame.**

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Explain image classification and distinguish it from object detection.
2. Distinguish single-label, multi-label, binary and hierarchical classification.
3. Explain the purpose and structure of a label taxonomy.
4. Apply mutually exclusive and non-exclusive label rules.
5. Distinguish an object class from an image-level scene or concept label.
6. Handle negative, unknown, uncertain and not-applicable cases correctly.
7. Apply class definitions, inclusion rules, exclusion rules and tie-breakers.
8. Recognise class imbalance, rare classes and ambiguous class boundaries.
9. Design a basic classification schema and annotation record.
10. Evaluate classification quality using appropriate metrics and review practices.

## 3. What is image classification?

**Image classification** is the task of assigning one or more predefined labels to an entire image.

Example:
- Image: a photograph showing a single orange.
- Label: **fruit**.

The output describes the image as a whole. It does not identify the precise location of the orange.

A classification task may ask:
- What is the main object?
- Which scene type is shown?
- Does the image contain a particular feature?
- Which condition applies to the item?
- Which categories are visibly represented?

The task brief determines what the label means. An image can support different valid labels under different tasks.

### Classification versus object detection

| Image classification | Object detection |
|---|---|
| Assigns labels to an entire image | Identifies and locates individual objects |
| Usually produces image-level labels | Produces object-level labels and geometry |
| Does not require object coordinates | Requires boxes or another location representation |
| Example: image contains a dog | Example: dog instance at a defined bounding box |

If the task asks whether an image contains a dog, classification may be sufficient. If it asks where every dog appears, object detection is required.

## 4. Classification task designs

### 4.1 Binary classification

Binary classification uses two defined outcomes.

Example: a quality inspection task asks whether a product image shows a visible defect.

- **DEFECT**
- **NO_DEFECT**

The guidelines must define what qualifies as a defect and what to do when the image is too unclear to decide. A third uncertainty state may be necessary; it should not be silently folded into either class.

### 4.2 Single-label classification

A single-label task requires exactly one class from a set for each eligible image.

Example: classify the dominant scene:

- **INDOOR**
- **OUTDOOR**
- **MIXED**

If exactly one label is required, the taxonomy must explain how to classify scenes containing both indoor and outdoor areas.

Single-label classification is appropriate when the categories are designed to be mutually exclusive for the task.

### 4.3 Multi-label classification

A multi-label task allows multiple labels to apply to the same image.

Example: a photograph of a kitchen may receive:
- **INDOOR**
- **KITCHEN**
- **TABLE**
- **CHAIR**
- **WINDOW**

The task must define whether labels describe scene type, objects, attributes or all of these. It may be clearer to maintain separate label groups rather than mix unrelated concepts in one flat list.

A multi-label dataset should distinguish:
- positive: the label is visibly supported;
- negative: the label is known not to apply under the task definition;
- unknown: the annotator cannot determine whether it applies;
- not applicable: the label field does not apply to this record.

These states are important when labels are incomplete or when only some classes have been reviewed.

### 4.4 Hierarchical classification

A hierarchical taxonomy organises labels from broad categories to more specific subcategories.

Example:

- **Vehicle**
  - Land vehicle
    - Car
    - Bus
    - Bicycle
  - Watercraft
    - Boat
    - Ship
  - Aircraft
    - Aeroplane
    - Helicopter

A hierarchy can make labels easier to navigate and support predictions at different levels of specificity.

Guidelines must state whether annotators select:
- only the most specific supported leaf label;
- both parent and child labels;
- the deepest level they can confidently identify;
- a parent category when the subtype is uncertain.

Do not assume that every hierarchy requires parent and child labels to be emitted together.

### 4.5 Attribute classification

Some tasks classify a property of a particular image or target, such as:
- door state: open or closed;
- package condition: intact or damaged;
- traffic-light state: red, amber or green.

The attribute must be visually observable and defined. For example, “expensive”, “owned” or “safe” may not be reliably determined from an image alone.

## 5. Designing a label taxonomy

A **label taxonomy** is the organised set of categories available to annotators, including their definitions and relationships.

A good taxonomy is not merely a list of words. It is a controlled classification system.

### 5.1 Define the task before defining labels

Start by answering:
1. What question should the classification answer?
2. What is the unit being classified—the entire image, a crop, a scene or a target item?
3. What decisions will the labels support?
4. Is one label required or can several apply?
5. What should happen when the image is unclear or outside scope?

The task objective prevents a taxonomy from growing into a collection of unrelated labels.

### 5.2 Choose the right level of detail

A taxonomy that is too broad may not provide enough useful information.

A taxonomy that is too detailed may create:
- frequent disagreement;
- labels that annotators cannot reliably distinguish;
- many rare classes;
- higher training and review costs.

For example, a general inventory project may need **chair**, **table** and **lamp**. It may not need separate labels for every chair design, material and manufacturer.

Choose detail according to the use case and the visual evidence available.

### 5.3 Make class definitions operational

Each class should have a definition that an annotator can apply consistently.

A useful class definition includes:

| Element | Purpose |
|---|---|
| Label ID | Stable machine-readable identifier |
| Display name | Human-readable class name |
| Definition | What the class means |
| Inclusion rules | What should receive the label |
| Exclusion rules | What should not receive the label |
| Positive examples | Clear examples that qualify |
| Negative examples | Similar examples that do not qualify |
| Boundary rules | How to resolve borderline cases |
| Parent class | Position in a hierarchy, if applicable |
| Status | Active, deprecated or reserved |

### 5.4 Avoid overlapping classes

If two labels can apply to the same example, decide whether the overlap is intentional.

For a single-label task, classes should usually be mutually exclusive at the decision level.

For a multi-label task, overlap may be expected, but the meaning of each label must remain clear.

Example:
- **KITCHEN** describes a scene category.
- **INDOOR** describes a broad environment.
- **TABLE** describes an object.

These labels can all be true for one image, but they describe different dimensions. A schema should group them or clearly define their relationship.

### 5.5 Avoid unnecessary synonyms

Do not create separate labels for terms that mean the same thing in the task.

For example, if **sofa** and **couch** are treated as the same class, choose one canonical label and document the accepted wording. Otherwise, annotators may split identical examples across two labels.

### 5.6 Define the unknown and out-of-scope routes

A taxonomy should explain what to do when:
- no target class is present;
- the image is unreadable or corrupted;
- the image contains a class outside the taxonomy;
- the target is too small or obscured to classify;
- multiple classes compete under a single-label rule;
- the image is not relevant to the task.

Possible states include:

| State | Meaning | Example |
|---|---|---|
| NONE_PRESENT | No target class is visible | No vehicle in a scene |
| UNKNOWN | The label cannot be determined | Blurred object |
| OUT_OF_SCOPE | Content is outside the task's defined scope | An unlisted object category |
| UNREADABLE | Image cannot be reliably inspected | Corrupted or blank asset |
| NOT_APPLICABLE | The field does not apply | Attribute not relevant to this class |

These are example states. Use the exact states defined by the project. Do not create a new label without approval.

## 6. Applying a taxonomy consistently

### 6.1 Read the definition, not just the label name

A label called **vehicle** may include bicycles in one project and exclude them in another. A label called **damaged** may have a strict visual threshold.

The definition and decision rules are authoritative.

### 6.2 Use visible evidence

Classify only what can be supported by the image and the task's permitted context.

Do not infer:
- a product's brand from an indistinct logo;
- a person's occupation from clothing alone;
- a location from assumptions about architecture;
- an object's material when it cannot be visually distinguished;
- an item's ownership or value.

If context is permitted, the brief must say which context may be used.

### 6.3 Distinguish presence from prominence

A scene may contain many objects. If the task asks for the **dominant scene**, identify the scene category rather than labelling every visible object.

If the task asks whether a particular object is **present**, the object may count even if it is small or in the background, provided it meets the inclusion threshold.

Terms such as “dominant”, “main” and “present” must be defined.

### 6.4 Handle partially visible and ambiguous examples

A partly visible object may still be classifiable. The annotator should consider whether the visible evidence is sufficient under the class definition.

If not, use the uncertainty route or escalate. Do not guess merely to complete the record.

### 6.5 Follow precedence rules

Some taxonomies need explicit tie-breakers.

Example: a scene contains both a garden and a patio, but the task requires one dominant scene label.

A guideline might specify that the class occupying the largest visible area takes precedence. Another project might use the primary subject. Either can be valid if clearly defined and consistently applied.

Never invent a precedence rule while annotating.

## 7. Worked example: Northstar image classification

Northstar is a fictional organisation classifying photographs for a visual inventory and scene-understanding pilot.

The brief defines two separate label groups:

**Scene type — choose exactly one**
- INDOOR
- OUTDOOR
- MIXED
- UNDETERMINED

**Visible inventory objects — choose zero or more**
- CHAIR
- TABLE
- LAMP
- SHELF

The guidelines say:
- Scene type describes the overall photographed environment.
- Inventory labels are multi-label and apply when an allowed object is visibly identifiable.
- Do not label objects that are merely suspected to be outside the frame.
- If the image is too unclear to determine the scene type, use UNDETERMINED.
- Objects outside the allowed inventory list are ignored for this task.

### Synthetic example A

Description: A clear photograph of a room containing a chair, a table and a lamp.

Scene type:
- INDOOR

Inventory objects:
- CHAIR
- TABLE
- LAMP

Reasoning: The scene is indoors. Three allowed object classes are clearly visible.

### Synthetic example B

Description: A photograph shows a patio connected to an indoor room through an open doorway. The main visible area includes both spaces.

Scene type:
- MIXED

Inventory objects:
- TABLE
- CHAIR

Reasoning: The image visibly includes indoor and outdoor areas. The inventory labels are independent of the scene label.

### Synthetic example C

Description: A very dark photograph contains an indistinct shape that might be a chair.

Scene type:
- UNDETERMINED, if the scene itself cannot be identified.

Inventory objects:
- Do not assign CHAIR based on a guess.
- Follow the project's uncertainty or review procedure.

Reasoning: A possible object is not sufficient evidence for a positive label.

### Step-by-step annotation decision

1. Confirm the image ID and that the file opens correctly.
2. Read the required label groups and allowed values.
3. Decide the scene label using the scene definition.
4. Inspect the image for each allowed inventory class.
5. Record all supported object labels.
6. Use uncertainty or escalation states only as defined.
7. Check that the output has exactly one scene label and zero or more inventory labels.
8. Save the guideline version used.

## 8. Classification schemas and records

A classification schema should make the allowed values and task structure explicit.

Example schema description:

| Field | Type | Rule |
|---|---|---|
| image_id | String | Required, unique |
| scene_type | Enum | Exactly one allowed value |
| inventory_objects | Array of enums | Zero or more allowed values |
| image_status | Enum | Valid, unreadable or review_required |
| annotator_id | String | Approved internal identifier |
| guideline_version | String | Required |
| review_status | Enum | Pending, accepted or rejected |

Example synthetic record:

    {
      "image_id": "NS-IMG-021",
      "scene_type": "INDOOR",
      "inventory_objects": [
        "CHAIR",
        "TABLE",
        "LAMP"
      ],
      "image_status": "VALID",
      "guideline_version": "1.0",
      "review_status": "PENDING"
    }

The record uses separate fields for scene type and inventory objects because they represent different classification dimensions.

### Schema validation rules

A validator could check that:
- image_id is present and unique;
- scene_type contains exactly one allowed value;
- inventory_objects is an array;
- every inventory label belongs to the approved set;
- duplicate labels are not repeated;
- image_status and review_status use approved values;
- guideline_version is recorded.

A structurally valid record may still be semantically wrong. Automated validation cannot reliably determine whether the image truly contains a chair. Human review remains important.

## 9. Common classification errors

| Error | Description | Prevention |
|---|---|---|
| Label drift | Different annotators interpret a class differently | Clear definitions and calibration |
| Over-labelling | Adding labels not supported by the image | Evidence-based decisions |
| Under-labelling | Missing visible classes | Systematic review of allowed classes |
| Forced classification | Choosing a class when evidence is insufficient | Defined uncertainty route |
| Taxonomy confusion | Mixing scene, object and attribute labels | Separate label groups |
| Synonym splitting | Same concept represented by multiple labels | Canonical names and aliases |
| Inconsistent granularity | Some items receive broad labels and others narrow labels | Defined hierarchy rules |
| Duplicate labels | Repeating the same multi-label value | Schema validation |
| Scope creep | Annotating classes outside the task | Explicit inclusion and exclusion rules |

## 10. Class balance and dataset representation

A classification dataset should be examined for how examples are distributed across classes.

**Class imbalance** occurs when some classes have many more examples than others.

Example:

| Class | Number of images |
|---|---:|
| Chair | 800 |
| Table | 760 |
| Lamp | 90 |
| Shelf | 40 |

A model trained on this dataset may learn the common classes more reliably than the rare ones. However, simply collecting more examples of rare classes is not always enough. Their visual variety, quality and representativeness also matter.

Annotators should not change labels to make the distribution look balanced. Dataset sampling and class-balancing decisions belong to the dataset design and machine-learning workflow.

### Sampling and coverage considerations

A useful dataset review asks:
- Are all intended classes represented?
- Are rare classes present in enough varied examples?
- Do examples cover different backgrounds, lighting, viewpoints and object sizes?
- Are some classes associated with only one environment or source?
- Are near-duplicate images overrepresented?
- Are there systematic gaps in the data?

A dataset can have equal numbers per class and still be unrepresentative.

### Annotation implications

- Follow the same class definition regardless of how common or rare a class is.
- Do not relabel uncertain examples to improve class counts.
- Flag classes that are difficult to distinguish.
- Record when a class appears underrepresented in the reviewed batch.
- Escalate possible taxonomy gaps to the project lead.

## 11. Measuring classification quality

Quality evaluation should match the task.

### 11.1 Accuracy

Accuracy is the proportion of predictions or reviewed labels that are correct:

**Accuracy = correct classifications ÷ total classifications**

Accuracy can be misleading when classes are imbalanced. A system that always predicts the majority class may achieve high accuracy while performing poorly on rare classes.

### 11.2 Precision

Precision asks: of the items labelled positive, how many are truly positive?

**Precision = TP ÷ (TP + FP)**

- TP: true positives.
- FP: false positives.

High precision means fewer incorrect positive labels.

### 11.3 Recall

Recall asks: of all truly positive items, how many were correctly labelled positive?

**Recall = TP ÷ (TP + FN)**

- FN: false negatives.

High recall means fewer missed positive examples.

### 11.4 F1 score

F1 combines precision and recall using their harmonic mean:

**F1 = 2 × (precision × recall) ÷ (precision + recall)**

It is useful when both false positives and false negatives matter. The appropriate metric depends on the project's objective and risk.

### 11.5 Confusion matrix

A confusion matrix compares actual classes with predicted classes. It helps reveal which classes are commonly mistaken for one another.

For example, a model may often confuse **bus** and **truck**. That pattern may point to insufficient examples, unclear taxonomy boundaries, or visual similarities that require careful treatment.

### 11.6 Human annotation agreement

When multiple annotators label the same images, compare their decisions to identify unclear rules and inconsistent interpretations.

Agreement is not automatically correctness: annotators can agree and still apply a flawed guideline. Disagreements should be reviewed against the task definition and evidence.

## 12. Practical lab: classification and taxonomies

These labs are included for later use in GeekHub Skills Lab. You do not need to complete them while reading this lesson.

### Lab A — Identify the classification design

For each task, decide whether it is binary, single-label, multi-label, hierarchical or attribute classification.

1. Decide whether a package image shows a visible defect.
2. Assign one dominant scene category: beach, forest, city or indoor.
3. Assign all visible objects from a defined list.
4. Classify a vehicle as vehicle → land vehicle → car.
5. Record whether a window is open or closed.

**Deliverable:** A task-design table with a short justification for each answer.

### Lab B — Build a taxonomy

Design a taxonomy for a small public-library image collection.

Possible top-level categories:
- BOOK
- FURNITURE
- PERSON
- SIGNAGE
- OTHER

Define suitable subcategories for BOOK and FURNITURE. Decide whether the task is single-label or multi-label and explain why.

**Deliverable:** A taxonomy tree with label IDs, names, definitions, inclusions and exclusions.

### Lab C — Write operational class definitions

Write definitions for:
- CHAIR
- STOOL
- BENCH

Include:
- positive examples;
- negative examples;
- boundary cases;
- rules for partially visible items;
- the uncertainty route.

**Deliverable:** A mini annotation guideline that another annotator could apply without asking you to explain the labels.

### Lab D — Classify synthetic examples

Use the Northstar schema from Section 7.

1. A room with a chair, table and lamp.
2. A garden patio with a table and chair.
3. A dark image where the scene is not identifiable.
4. A bright outdoor scene with a chair and a shelf.
5. A room containing a sofa and a desk, neither of which is in the inventory taxonomy.

**Deliverable:** Five records with scene_type, inventory_objects and a short evidence note. Do not force unlisted objects into existing classes.

### Lab E — Diagnose class imbalance

Use the distribution below:

| Class | Images |
|---|---:|
| Chair | 900 |
| Table | 850 |
| Lamp | 100 |
| Shelf | 50 |

Explain:
1. Which classes are underrepresented?
2. Why might overall accuracy hide poor performance?
3. What additional data coverage would be useful?
4. Why should annotators never change a label simply to balance the dataset?

**Deliverable:** A short dataset coverage and risk note.

### Lab F — Quality review

A reviewer finds:
- one image has two mutually exclusive scene labels;
- one image has no scene label;
- a multi-label record repeats CHAIR twice;
- an annotator used SOFA even though it is not an allowed class;
- a blurry image was forced into TABLE.

For each issue, identify the schema or guideline rule, likely impact and corrective action.

**Deliverable:** A classification QA report.

## 13. Knowledge check

1. What is image classification?
2. How does image classification differ from object detection?
3. What makes a single-label task different from a multi-label task?
4. What is a label taxonomy?
5. Why should class definitions include both inclusion and exclusion rules?
6. What is the difference between UNKNOWN and NONE_PRESENT?
7. Why should scene labels and object labels often be stored separately?
8. What is class imbalance?
9. Why can accuracy be misleading on an imbalanced dataset?
10. What do precision and recall measure?
11. Why is annotator agreement not proof that the labels are correct?
12. What should an annotator do when an image does not fit the approved taxonomy?

### Suggested answers

1. Assigning one or more predefined labels to an entire image.
2. Classification labels the image; detection identifies individual object instances and their locations.
3. A single-label task requires one class; a multi-label task permits multiple applicable classes.
4. An organised set of categories, definitions and relationships used for classification.
5. They help annotators understand both what qualifies and what must be excluded.
6. NONE_PRESENT means the target is absent; UNKNOWN means the annotator cannot determine the answer.
7. They describe different dimensions and should not be confused in one undifferentiated label set.
8. Some classes have substantially more examples than others.
9. A majority-class prediction can score well while missing rare classes.
10. Precision measures the correctness of positive labels; recall measures how many true positives were found.
11. Everyone may be applying the same incomplete or incorrect rule.
12. Follow the defined out-of-scope or escalation process; do not invent a new label.

## 14. Completion criteria

A learner is ready to progress when they can:

- distinguish major image classification designs;
- explain and build a simple label taxonomy;
- write operational class definitions;
- apply inclusion, exclusion and tie-breaker rules;
- distinguish negative, unknown, out-of-scope and not-applicable states;
- identify class imbalance and dataset coverage risks;
- explain accuracy, precision, recall and F1;
- produce a valid classification record;
- document uncertainty without guessing.

## 15. Key terms

| Term | Meaning |
|---|---|
| Image classification | Assigning one or more labels to an entire image |
| Binary classification | Classification with two defined outcomes |
| Single-label classification | Exactly one class is assigned |
| Multi-label classification | Multiple classes may be assigned |
| Hierarchical classification | Labels are organised into parent and child categories |
| Taxonomy | Structured system of categories and their relationships |
| Mutually exclusive | Categories cannot both apply under the task's decision rules |
| Class imbalance | Uneven distribution of examples across classes |
| Precision | Proportion of predicted positives that are correct |
| Recall | Proportion of actual positives that are found |
| Confusion matrix | Table comparing actual and predicted categories |
| Label drift | Gradual inconsistency in how labels are interpreted |

## 16. Further reading

Consult current official documentation and technical references when designing a production workflow.

- **Google Machine Learning — Classification:** https://developers.google.com/machine-learning/crash-course/classification — introductory concepts and evaluation metrics.
- **scikit-learn — Classification metrics:** https://scikit-learn.org/stable/modules/model_evaluation.html — precision, recall, F1, confusion matrices and related evaluation tools.
- **Label Studio documentation:** https://labelstud.io/guide/ — configurable classification interfaces and task templates.
- **COCO dataset format:** https://cocodataset.org/#format-data — an example of structured image datasets and category definitions.

## 17. Looking ahead

This lesson focused on image-level decisions: defining categories, structuring taxonomies and applying classification rules consistently.

The next lesson moves from deciding **what an image contains** to identifying **where each object is located**.

**Module 04 · Lesson 03: Object Detection and Bounding-Box Annotation** will examine object instances, box geometry, class assignment, overlapping objects, difficult boundaries, annotation formats and quality review.

---

**GeekHub Skills Lab — Professional Data Annotation & AI Data Operations**  
**Module 04 · Lesson 02 complete**
