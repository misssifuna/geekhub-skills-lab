# Module 04 · Lesson 07: Visual Attributes, Relationships and Complex Scenes

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 04 — Image Annotation and Computer Vision  
**Lesson:** 07  
**Estimated study time:** 120–150 minutes  
**Prerequisites:** Module 04, Lessons 01–06  
**Practice data:** Synthetic examples and properly licensed images only

## 1. Purpose

So far, we have annotated objects, their boundaries, their pixels and their important landmarks. Real images, however, contain more than isolated objects. Objects have visual properties and relationships with other objects. They appear in scenes with context, interactions, spatial arrangements and sometimes ambiguity.

**Visual attribute annotation** records properties of an object or region, such as colour, material, condition, orientation, state or other task-defined characteristics.

**Visual relationship annotation** records how two or more entities relate to one another. Examples include a person holding a cup, a bicycle beside a car, a book resting on a table, or a vehicle behind another vehicle.

A **complex scene** may contain many objects, partial visibility, overlapping regions, interactions, clutter, reflections, shadows and ambiguous visual evidence. The annotator must apply consistent rules without inventing details that the image does not support.

The central principle is: **describe what is visually supported, distinguish observation from inference, and represent relationships using the project's defined vocabulary.**

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Explain visual attributes and visual relationships.
2. Distinguish object identity, attributes, actions, states and relationships.
3. Design a controlled attribute taxonomy.
4. Annotate colours, materials, conditions, orientations and other visible properties.
5. Represent spatial and interaction relationships between objects.
6. Understand subject-predicate-object relationship structures.
7. Handle ambiguity, occlusion, reflections, clutter and complex scenes.
8. Distinguish visible evidence from unsupported inference.
9. Build a scene graph from annotated entities and relationships.
10. Conduct quality assurance on attribute and relationship annotations.

## 3. Objects, attributes and relationships

An object annotation identifies an entity. An attribute describes a property of that entity. A relationship describes how entities are connected.

Consider a synthetic image of a person holding a red umbrella beside a parked bicycle.

- **Object:** person.
- **Object:** umbrella.
- **Object:** bicycle.
- **Attribute:** umbrella colour is red.
- **Attribute:** bicycle state is parked, if the task defines and the image supports that state.
- **Relationship:** person holds umbrella.
- **Relationship:** bicycle is beside person.

These are different annotation layers. The fact that a person is near a bicycle does not mean the person owns it. The fact that a car is on a road does not prove who is driving it.

### 3.1 Attribute versus relationship

| Annotation | Applies to | Example |
|---|---|---|
| Class | One entity | vehicle |
| Attribute | One entity | colour = blue |
| State | One entity | door = open |
| Action or activity | One or more entities over time or in a scene | person = running |
| Spatial relationship | Two entities | cup = on table |
| Interaction relationship | Two entities | person = holding cup |
| Scene-level label | Whole image or scene | indoor setting |

The taxonomy must define whether concepts such as “running” are attributes, actions, activity labels or temporal events.

## 4. Designing a visual attribute taxonomy

A controlled taxonomy prevents annotators from using inconsistent or subjective descriptions.

An attribute definition should include:
- attribute name and stable ID;
- allowed values;
- definition of each value;
- whether the attribute is mandatory or optional;
- evidence needed to assign a value;
- handling of ambiguity and missing visibility;
- whether multiple values are permitted;
- examples and counterexamples.

### 4.1 Example attribute taxonomy

For a fictional product inspection dataset:

| Attribute | Allowed values | Notes |
|---|---|---|
| Colour | red, blue, green, black, white, other, unknown | Use visible dominant colour policy |
| Material | metal, plastic, glass, fabric, wood, other, unknown | Do not infer material from brand |
| Condition | intact, scratched, cracked, dented, broken, unknown | Use only visible evidence |
| Orientation | front, rear, left-facing, right-facing, top, other, unknown | Define viewpoint convention |
| Door state | open, closed, partially open, not applicable, unknown | Only for relevant object types |

A taxonomy should avoid vague labels such as “nice”, “bad”, “old-looking” or “high quality” unless the project provides measurable definitions.

### 4.2 Single-value and multi-value attributes

Some attributes allow exactly one value. For example, a defined dominant-colour field may require one value.

Other attributes may allow several values. A product may contain both metal and plastic components. A scene may show multiple visible damage types.

The schema must specify whether the attribute is:
- single-label;
- multi-label;
- hierarchical;
- numeric or continuous;
- free-text (usually restricted and governed);
- not applicable or unknown.

### 4.3 Unknown, not visible and not applicable

These labels represent different situations:

- **Unknown:** the annotator cannot determine the value from available evidence.
- **Not visible:** the relevant property or region is hidden or outside the image.
- **Not applicable:** the attribute does not apply to this entity.
- **Other:** a value is visible but not represented by the existing allowed categories.

Do not use these values interchangeably. Their meanings should be documented in the schema.

## 5. Common visual attributes

### 5.1 Colour

Colour annotation can be difficult because of lighting, shadows, white balance, reflections and image compression.

A project should define:
- whether to label dominant or component colours;
- whether colour names use a fixed palette;
- how to handle multicoloured objects;
- how to treat shadows and highlights;
- whether colour is judged from the source image or a calibrated reference.

Avoid inferring a material or product colour from a scene's lighting alone.

### 5.2 Material

Material labels may include metal, plastic, glass, wood, fabric, stone or other project-specific categories.

Visual appearance can be misleading. A reflective surface may look metallic but could be plastic. Use the level of certainty permitted by the task. If the material cannot be established visually, use unknown or the specified uncertainty state.

### 5.3 Condition and damage

Condition labels may describe visible defects:
- scratch;
- crack;
- dent;
- tear;
- corrosion;
- missing component;
- intact;
- unknown.

The taxonomy should define minimum visible evidence and whether multiple defects can be assigned to one object. Do not infer hidden structural damage from a superficial mark.

### 5.4 Orientation and pose

Orientation describes the direction an object faces or its visible viewpoint. A vehicle may be front-facing, rear-facing or side-facing. A person's body pose may be represented with keypoints or a defined pose category.

Do not confuse object orientation with the camera angle. The camera may view an object from above even when the object itself is facing forward.

### 5.5 State

State labels describe a condition at the moment captured:
- door open or closed;
- light on or off;
- container full, empty or partially filled if visually supported;
- machine operating or idle when the evidence and task permit.

A still image may not prove a dynamic state. A blurred propeller, for example, may suggest movement, but the task must define whether such inference is allowed.

## 6. Visual relationships

A relationship connects two or more annotated entities. A common representation is:

    subject -- predicate --> object

Example:

    person-01 -- holding --> umbrella-01

Here:
- subject = person-01;
- predicate = holding;
- object = umbrella-01.

A relationship record should usually include:
- subject entity ID;
- predicate or relationship type;
- object entity ID;
- optional direction, confidence or evidence metadata;
- any temporal scope if the task is video-based.

### 6.1 Spatial relationships

Spatial relationships describe relative positions:
- above;
- below;
- left of;
- right of;
- in front of;
- behind;
- inside;
- contains;
- overlaps;
- intersects;
- beside;
- near.

The project should define the reference frame. “Left of” may mean image-left rather than the subject's anatomical left. “In front of” may depend on depth evidence and should not be assigned solely from screen position.

### 6.2 Interaction relationships

Interaction relationships describe contact or an action involving entities:
- person holding cup;
- hand touching door;
- dog chasing ball;
- worker operating machine;
- vehicle towing trailer.

The relationship vocabulary should distinguish contact from proximity. A person standing next to a bicycle is not necessarily holding or riding it.

### 6.3 Part-whole relationships

Part-whole relationships connect a component to a larger entity:
- wheel part of bicycle;
- handle part of door;
- leaf part of plant;
- screen part of laptop.

These relationships can help models understand object composition. The project must clarify whether parts are separately annotated entities or only attributes of the whole object.

### 6.4 Relationship direction

Some relationships are directional:
- person holds cup is not the same record as cup holds person;
- car behind bus differs from bus behind car.

Other relationships may be symmetric:
- person beside bicycle;
- two objects overlap.

A schema should document directionality and whether symmetric relationships should be stored once or in both directions.

## 7. Scene graphs

A **scene graph** represents a scene as entities and the relationships between them.

It commonly contains:
- nodes representing objects or regions;
- node attributes describing properties;
- edges representing relationships.

### 7.1 Example scene graph

A synthetic desk scene contains a laptop, a cup and a notebook.

Nodes:
- laptop-01, class laptop, colour black;
- cup-01, class cup, colour white;
- notebook-01, class notebook, colour blue;
- desk-01, class desk, material wood.

Edges:
- laptop-01 on desk-01;
- cup-01 on desk-01;
- notebook-01 beside laptop-01;
- cup-01 beside laptop-01.

A scene graph is more structured than a caption. A caption might say “A laptop, cup and notebook are on a desk.” The graph identifies each entity and records individual relationships.

### 7.2 Why scene graphs are useful

They support:
- visual question answering;
- image retrieval;
- robotics and navigation;
- assistive technology;
- scene understanding;
- object interaction analysis;
- structured descriptions of images.

The quality of a scene graph depends on accurate object identification, attribute definitions and relationship rules.

## 8. Complex scenes and ambiguity

Real-world scenes are not always clean or easy to interpret.

### 8.1 Occlusion

One object may hide another. Annotators should not assign attributes to hidden regions unless the task explicitly permits inference. Relationship decisions should use visible evidence and the project's rules.

### 8.2 Reflections and mirrors

A reflection can resemble another object. The specification should state whether reflections are annotated as separate visible entities, ignored, or linked to the reflected object. Avoid counting a reflection as a second physical object when the task is physical object counting.

### 8.3 Shadows

Shadows may resemble dark objects or damage. Annotators should use scene context and the task definition to distinguish shadows from object regions.

### 8.4 Clutter and overlapping objects

When many objects are close together:
- identify each object independently;
- preserve instance IDs;
- distinguish touching from interaction;
- record only relationships supported by evidence;
- escalate cases where the correct entity or relationship cannot be determined.

### 8.5 Small and distant objects

Attributes may be impossible to identify at low resolution. A distant object may be classifiable as a vehicle but not its exact colour or model. Use the permitted unknown or coarse category rather than guessing.

### 8.6 Ambiguous action

A still image may show a hand near a cup, but it may not establish that the person is holding it. If contact is unclear, use the task's uncertain or ambiguous relationship state. Do not turn proximity into interaction.

## 9. Observation versus inference

This distinction is essential for trustworthy annotation.

**Observation** is directly supported by visible evidence:
- the bag is red;
- the door appears open;
- the person is holding a visible umbrella;
- the bicycle is to the left of the car in the image.

**Inference** goes beyond what the image establishes:
- the person owns the umbrella;
- the bag contains a laptop;
- the driver is the vehicle owner;
- the person is late for work;
- the object is expensive.

Unless the task explicitly requests a permitted inference, do not annotate inferred facts as if they were visible.

### 9.1 Evidence-based annotation rule

For every attribute and relationship, ask:
1. What visible evidence supports this label?
2. Does the taxonomy define the label?
3. Is the relationship direct or merely assumed?
4. Is the image sufficiently clear?
5. Should the value be unknown, ambiguous or escalated?

This discipline improves consistency and reduces unsupported labels.

## 10. Worked example: Northstar community workshop

Northstar is a fictional community workshop. A synthetic image shows:
- one worker;
- a red toolbox;
- a metal workbench;
- a handheld drill;
- a safety helmet.

### 10.1 Object records

| Entity ID | Class | Visible attributes |
|---|---|---|
| worker-01 | person | wearing helmet |
| toolbox-01 | toolbox | colour = red |
| bench-01 | workbench | material = metal |
| drill-01 | drill | state = handheld / in use only if evidence supports it |
| helmet-01 | helmet | colour = yellow |

### 10.2 Relationship records

| Subject | Relationship | Object |
|---|---|---|
| worker-01 | wearing | helmet-01 |
| toolbox-01 | on | bench-01 |
| drill-01 | held by | worker-01 |
| drill-01 | near | toolbox-01 |

The task must define whether “held by” is stored from the drill's perspective or the worker's perspective. Choose one direction convention and apply it consistently.

### 10.3 Example structured record

This simplified record illustrates one possible schema:

    {
      "image_id": "northstar-workshop-001",
      "entities": [
        {
          "id": "worker-01",
          "class": "person",
          "attributes": {
            "helmet_worn": true
          }
        },
        {
          "id": "toolbox-01",
          "class": "toolbox",
          "attributes": {
            "colour": "red"
          }
        },
        {
          "id": "bench-01",
          "class": "workbench",
          "attributes": {
            "material": "metal"
          }
        }
      ],
      "relationships": [
        {
          "subject_id": "worker-01",
          "predicate": "wearing",
          "object_id": "helmet-01"
        },
        {
          "subject_id": "toolbox-01",
          "predicate": "on",
          "object_id": "bench-01"
        }
      ]
    }

This is a teaching example, not a universal export schema. Production projects must define entity references, allowed attributes, predicate direction and validation rules.

## 11. Common annotation errors

| Error | What it looks like | Why it matters | Prevention |
|---|---|---|---|
| Unsupported attribute | Assigning a material from appearance alone | Introduces unreliable labels | Use unknown when evidence is insufficient |
| Subjective label | Using “beautiful” or “poor quality” without definition | Annotators disagree | Use measurable categories |
| Relationship assumption | Person near object labelled as holding it | False interaction | Require direct evidence |
| Direction reversal | Reversing subject and object | Changes meaning | Define predicate direction |
| Entity mismatch | Relationship points to wrong object ID | Broken graph | Validate entity references |
| Reflection duplication | Mirror image counted as a second object | Inflated counts | Follow reflection policy |
| Shadow confusion | Shadow labelled as an object | False positive | Inspect context and boundaries |
| Attribute inconsistency | Similar objects receive different labels | Noisy training data | Use controlled taxonomy |
| Unknown misuse | Unknown used instead of not applicable | Confusing semantics | Define missing-value states |
| Missing relationship | Visible interaction omitted | Incomplete scene understanding | Review entity pairs systematically |

## 12. Quality assurance

A robust QA workflow reviews attributes and relationships separately, then checks their consistency with object annotations.

### 12.1 Attribute QA

Check:
- attribute belongs to the correct entity;
- value exists in the allowed taxonomy;
- single-value and multi-value rules are respected;
- visible evidence supports the assigned value;
- unknown, not visible and not applicable are used correctly;
- required attributes are present.

### 12.2 Relationship QA

Check:
- subject and object IDs exist;
- predicate is in the approved vocabulary;
- direction is correct;
- relationship is visually supported;
- symmetric and directional rules are respected;
- no contradictory relationships are introduced;
- duplicate edges are handled consistently.

### 12.3 Scene graph QA

Check:
- every node refers to a valid entity;
- every edge references valid nodes;
- attribute records use valid values;
- entity IDs are unique within their defined scope;
- graph structure does not contain accidental duplicates;
- relationships are consistent with the image and object labels.

### 12.4 Inter-annotator agreement

Agreement can be measured differently for attributes and relationships:
- categorical agreement for colour or condition;
- agreement on whether a relationship exists;
- agreement on predicate type and direction;
- agreement on entity pairing.

A single score may hide disagreements on rare but important labels. Review confusion patterns and disagreement examples, not just the overall percentage.

## 13. Annotation formats and tooling

Attribute and relationship data may be stored in:
- object-level JSON attributes;
- tabular records linked to image and entity IDs;
- graph-style node and edge records;
- platform-specific annotation exports;
- combined object, mask, keypoint and relationship schemas.

Before selecting a format, establish:
1. how entities are identified;
2. how attributes are attached to entities;
3. whether values are single-label or multi-label;
4. how relationships are represented;
5. how directionality is encoded;
6. how missing and uncertain values are handled;
7. whether graph references are validated;
8. how the output maps to the target model pipeline.

A platform may support object attributes but require a custom workflow for relationships or scene graphs. Verify capabilities and export behaviour before committing to a production schema.

## 14. Practical labs

These labs are included for the completed GeekHub Skills Lab curriculum. They can be attempted later using synthetic or properly licensed images.

### Lab 1 — Build an attribute taxonomy

Design an attribute taxonomy for a fictional retail product dataset.

Tasks:
1. Define at least five attributes.
2. Specify allowed values for each.
3. Mark each as single-value or multi-value.
4. Define unknown, not visible and not applicable.
5. Write one example and one counterexample for each attribute.

Deliverable: a versioned attribute dictionary.

### Lab 2 — Observation or inference?

Review these statements about a synthetic image:
- the bag is blue;
- the person owns the bag;
- the door is open;
- the person is a shop employee;
- a cup is on the table;
- the cup contains coffee.

Tasks:
1. Classify each as direct observation, permitted inference only if policy allows, or unsupported inference.
2. Explain what visual evidence would be required.
3. Decide when to use unknown.

Deliverable: an evidence decision table.

### Lab 3 — Relationship annotation

Create a scene with four synthetic entities.

Tasks:
1. Assign unique entity IDs.
2. Create at least five spatial or interaction relationships.
3. Identify which relationships are directional.
4. Identify any symmetric relationships.
5. Check that every relationship is visually supported.

Deliverable: a subject-predicate-object table.

### Lab 4 — Create a scene graph

Use a synthetic kitchen or workshop scene.

Tasks:
1. Create a node for every target entity.
2. Attach at least two attributes to selected nodes.
3. Add relationships between relevant entities.
4. Draw or describe the graph.
5. Validate every edge and node reference.

Deliverable: a structured scene graph.

### Lab 5 — Ambiguous scene adjudication

Prepare examples involving:
- a reflection;
- a shadow;
- a partially hidden object;
- a hand close to an object;
- a distant object with unclear colour.

Tasks:
1. Identify the ambiguity.
2. State what can safely be labelled.
3. Identify unsupported conclusions.
4. Apply unknown or escalation rules.

Deliverable: an adjudication log.

### Lab 6 — Quality audit

Inspect a deliberately flawed scene graph containing:
- one invalid entity reference;
- one reversed relationship;
- one unsupported attribute;
- one duplicate edge;
- one missing required attribute.

Tasks:
1. Identify each issue.
2. Explain its effect on downstream training.
3. Propose corrections.
4. Write a concise QA summary.

Deliverable: a scene graph QA report.

## 15. Visual attribute and relationship checklist

Before submitting, confirm:

- [ ] Every attribute uses the approved taxonomy.
- [ ] Attribute values are supported by visible evidence.
- [ ] Unknown, not visible and not applicable are distinct.
- [ ] Attributes are attached to the correct entity.
- [ ] Relationships use approved predicates.
- [ ] Subject and object direction is correct.
- [ ] Relationships are supported by the image.
- [ ] Proximity has not been confused with interaction.
- [ ] Reflections and shadows follow the project policy.
- [ ] Every relationship references valid entity IDs.
- [ ] Duplicate or contradictory edges have been reviewed.
- [ ] Uncertainty and difficult cases have been documented.

## 16. Knowledge check

### Questions

1. What is the difference between an object class and an object attribute?
2. How does a relationship differ from an attribute?
3. What is a subject-predicate-object record?
4. Why should a taxonomy distinguish unknown from not applicable?
5. Give one example of a directional relationship.
6. Why is a person standing beside a bicycle not necessarily riding it?
7. What is a scene graph?
8. How should an annotator handle a reflection that resembles a second object?
9. Why is it important to distinguish observation from inference?
10. Name three checks required for relationship QA.

### Answer guide

1. A class identifies the type of entity; an attribute describes a property of that entity.
2. An attribute applies to an entity, while a relationship connects entities.
3. A structured record identifying a subject entity, a predicate and an object entity.
4. Unknown means the value cannot be determined; not applicable means the attribute does not apply.
5. Person holds cup; reversing the subject and object changes the meaning.
6. Proximity alone does not establish an interaction or action.
7. A graph of entities as nodes and relationships as edges, often with node attributes.
8. Follow the project policy and avoid counting the reflection as another physical object unless the task explicitly requires it.
9. It prevents unsupported claims from becoming training labels.
10. Valid entity references, correct predicate, correct direction, visual evidence and duplicate/contradiction checks.

## 17. Completion criteria

A learner is ready to proceed when they can:

- define a controlled visual attribute taxonomy;
- distinguish attributes, states, actions and relationships;
- represent a relationship as subject, predicate and object;
- identify directional and symmetric relationships;
- construct a simple scene graph;
- handle ambiguity without unsupported inference;
- validate entity and relationship references;
- produce a concise attribute and relationship QA report.

## 18. Key takeaways

1. Objects, attributes and relationships are distinct annotation layers.
2. A controlled taxonomy improves consistency and makes labels measurable.
3. Relationships connect entities and often require direction.
4. Scene graphs represent objects and their relationships in a structured form.
5. Complex scenes require careful handling of occlusion, reflections, shadows and ambiguity.
6. Annotators must distinguish visible evidence from assumptions.
7. QA should validate both individual labels and the graph as a whole.

## 19. Further reading

Use official documentation and specifications when implementing real annotation workflows:

- Visual Genome dataset and scene graph resources: https://visualgenome.org/
- COCO dataset and annotation format: https://cocodataset.org/
- CVAT documentation: https://docs.cvat.ai/
- Label Studio documentation: https://labelstud.io/guide/
- Open Images dataset: https://storage.googleapis.com/openimages/web/index.html

Check the current documentation and dataset terms before using any external images or annotations in a project.

---

**Next lesson:** Module 04, Lesson 08 — Image Annotation Quality Assurance and Adjudication.
