# Module 06 · Lesson 05: Object Interactions, Events and Scene Relationships

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 06 — Video Annotation and Object Tracking  
**Lesson:** 05  
**Estimated study time:** 180–240 minutes  
**Prerequisites:** Module 06, Lessons 01–04; Module 04, Lesson 07 is recommended  
**Practice data:** Synthetic scenarios, purpose-created clips or properly licensed video only

## 1. Purpose

A video scene is more than a collection of objects. Objects occupy positions, touch or contain one another, move together, exchange places, collide, support weight, and participate in events. A person may hand a cup to another person; a vehicle may collide with a barrier; a box may be placed on a table; a dog may follow a person through a doorway.

For AI systems to understand these scenes, annotation must describe not only **what objects exist** and **what actions occur**, but also **how entities relate** and **which events connect them**.

This lesson introduces object-interaction annotation, event annotation and scene graphs. You will learn to identify participants, define relationship direction, represent relationships over time, connect annotations to object tracks and action segments, and validate the resulting structures.

The distinction from the previous lesson is important:
- Lesson 04 focused on identifying actions and locating their temporal intervals.
- This lesson focuses on relationships between entities and events involving one or more participants.
- Lesson 07 will examine motion, trajectories and behaviour over time in greater depth.

Annotators must describe visible evidence rather than invent motives, intentions, emotions or causal explanations that the video does not establish.

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Explain object relationships, interactions, events and scene graphs.
2. Distinguish static spatial relationships from dynamic interactions.
3. Identify entities and assign actor, object, recipient or affected-participant roles where appropriate.
4. Apply a consistent, project-defined relationship taxonomy.
5. Represent directionality and participant roles accurately.
6. Distinguish an action label from an interaction or event record.
7. Annotate event participants, temporal boundaries and observable outcomes.
8. Link scene relationships to object track IDs and temporal action segments.
9. Represent multiple and overlapping relationships without collapsing them into one vague label.
10. Build and validate a simple scene graph.
11. Identify unsupported interpretations and avoid inferring intent.
12. Perform quality checks and adjudicate relationship and event disagreements.

## 3. Core concepts

### 3.1 Entity

An entity is an annotated object or participant that can take part in a relationship or event. Depending on the project, an entity may be:
- A person or animal.
- A vehicle or machine.
- A movable object such as a cup, bag or ball.
- A fixed object such as a table, door or wall.
- A region or scene element, if the schema explicitly supports it.

Entities should have stable identifiers within the defined annotation scope. In a video tracking task, these identifiers commonly refer to track IDs.

### 3.2 Relationship

A relationship describes how two or more entities are connected at a particular time or during an interval.

Examples:
- A cup is on a table.
- A person is holding a bag.
- A person hands a book to another person.
- A vehicle is behind another vehicle.
- A box is inside a container.

A relationship may be spatial, functional, physical, semantic or interaction-based. The taxonomy must define which relationship types are allowed.

### 3.3 Interaction

An interaction is a relationship involving an action or a meaningful change between participants.

Examples:
- Person A pushes a trolley.
- Person A hands an object to Person B.
- A dog follows a person.
- A ball collides with a wall.
- A person opens a door.

Interactions are often directional. In “A pushes B”, A is the source or actor and B is the affected entity. Reversing the subject and object changes the meaning.

### 3.4 Event

An event is a meaningful occurrence represented by its participants, event type and temporal extent. Some events are simple actions; others involve several actions, participants or state changes.

Examples:
- A package is transferred from one person to another.
- A vehicle collides with a barrier.
- A door opens and remains open.
- An object falls from a shelf and reaches the floor.

An event record may link to one or more action segments and object tracks. It should not duplicate every frame-level observation.

### 3.5 Scene graph

A scene graph is a structured representation of entities (nodes) and the relationships between them (edges). Nodes may contain labels and attributes; edges describe relationships and may include direction, confidence and temporal validity.

A scene graph can describe a single frame, a clip or a sequence of changing scene states. A temporal scene graph records when a relationship is valid and how it changes.

## 4. Relationship families

A project should publish a controlled vocabulary and operational definitions before annotation begins. The examples below are common concepts, not a universal mandatory taxonomy.

### 4.1 Spatial relationships

Spatial relationships describe relative position or geometry.

| Relationship | Meaning | Example |
|---|---|---|
| left_of | Entity A is to the left of B under the project’s coordinate convention | Bag left_of chair |
| right_of | Entity A is to the right of B | Chair right_of bag |
| above | A is vertically above B | Sign above doorway |
| below | A is vertically below B | Shelf below sign |
| in_front_of | A is nearer the camera or defined reference direction than B | Person in_front_of vehicle |
| behind | A is farther from the camera or reference direction than B | Bicycle behind car |
| inside | A is contained within B | Book inside bag |
| around | A surrounds or is distributed around B | Chairs around table |
| overlapping | Their annotated spatial regions intersect | Two boxes overlapping |

Perspective matters. “Left” and “right” may refer to image coordinates, the subject’s perspective or a world coordinate system. The project must specify which convention applies.

### 4.2 Contact and physical relationships

These describe physical configuration or contact.

- **touching:** the entities visibly make contact.
- **attached_to:** one entity is physically connected to another.
- **supported_by:** one entity rests on or is held up by another.
- **held_by:** an entity is visibly grasped or held by another.
- **inside:** an entity is contained by another.
- **on:** an entity rests on a surface or object.
- **connected_to:** a visible physical connection exists, where the taxonomy permits this broader relation.

Do not assume contact from proximity. A hand near a cup is not automatically holding the cup. A box close to a wall is not necessarily touching it.

### 4.3 Dynamic interaction relationships

These describe actions between participants.

| Interaction | Typical direction | Evidence to look for |
|---|---|---|
| pushes | actor → affected object | Contact and movement consistent with a push |
| pulls | actor → affected object | Pulling movement and corresponding object motion |
| hands_over | giver → recipient, with transferred object | Object transfer between participants |
| receives | recipient ← giver, with transferred object | Object comes under recipient’s control |
| carries | carrier → carried object | Object moves while supported or held |
| opens | actor → door/container | Visible transition from closed or less open to open |
| closes | actor → door/container | Visible transition toward closed |
| places | actor → placed object and destination | Object is deliberately positioned, as defined by policy |
| collides_with | entity ↔ entity | Observable impact or contact event |
| follows | follower → followed entity | Sustained movement in relation to another entity |
| passes | moving entity → reference entity or recipient | A defined passing event, with direction specified |

Some labels are naturally symmetric, such as collides_with. Others are directional, such as pushes and follows. The schema should state whether a relation is directed, undirected or represented through explicit participant roles.

### 4.4 Semantic or functional relationships

Some datasets include relationships such as:
- person_operating_machine
- person_using_tool
- vehicle_transporting_person
- person_wearing_item

These labels can be useful but may involve interpretation. Define observable criteria. For example, “wearing” should be based on visible attachment or placement on the body, not a guess about ownership.

## 5. Static relationships versus dynamic interactions

A static relationship describes a configuration that is true at a moment or over an interval. A dynamic interaction describes an action or change involving entities.

Consider a synthetic clip:
1. A cup is on a table.
2. A person picks up the cup.
3. The person carries it.
4. The person hands it to another person.
5. The second person holds the cup.

Possible annotations:
- Static: cup on table, valid before pickup.
- Interaction: person A picks_up cup.
- Interaction: person A carries cup.
- Event: person A hands_over cup to person B.
- Static: cup held_by person B, valid after transfer.

The relation changes over time. It would be incorrect to label the cup as simultaneously on the table and held by Person B throughout the entire clip.

### 5.1 Relationship validity intervals

A temporal relationship should have a start and end boundary when its validity changes over time.

Example:
- cup on table: 0.0–2.4 seconds
- person A holds cup: 2.4–5.8 seconds
- person B holds cup: 5.8–9.0 seconds

Boundary policy must define whether the transition instant belongs to the earlier interval, the later interval or both. For frame-based data, a frame index convention may be more reliable than rounded timestamps.

## 6. Participants and role assignment

Events often involve multiple entities. Use explicit participant roles rather than relying on the order in which IDs appear.

Common roles include:
- **actor / agent:** entity performing an action.
- **object / patient:** entity acted upon.
- **recipient:** entity receiving an object or transfer.
- **source:** where an object or movement originates.
- **destination / target:** where an object or movement is directed.
- **instrument:** object used to perform an action, if the schema includes it.
- **affected participant:** entity whose state changes as part of the event.

Not every event has all roles. A collision may have two participants without a clear agent. A door opening may have an actor and a door, while a spontaneous door movement may not have an identifiable actor.

### 6.1 Avoid unsupported agency

Do not assign an actor merely because one entity appears near the event. If the clip shows a door opening but does not show what caused it, annotate the observable event and use an unknown or unspecified cause field if the schema provides one.

Likewise, do not label a person as “helping”, “attacking”, “stealing” or “intentionally damaging” unless the project definition and observable evidence support that label. Prefer neutral descriptions of visible action.

## 7. Event structure and temporal boundaries

An event record should answer:
- What happened?
- Which entities participated?
- What role did each participant play?
- When did the event begin and end?
- What observable state change or outcome occurred?
- Which action segments or tracks support the annotation?

### 7.1 Event onset and offset

Use the project's operational definitions for boundaries.

For a handover event, a policy might define:
- onset: the giver begins the transfer action, such as extending the object toward the recipient;
- offset: the recipient has control of the object and the giver has released it.

Another project may define the interval more narrowly around the transfer itself. Neither convention is universal. Consistency and clear guidelines matter more than personal preference.

For a collision:
- onset may be first visible contact;
- offset may be the end of the contact interaction or the end of the resulting event, depending on the task.

Do not silently mix these definitions in one dataset.

### 7.2 Events with multiple phases

A complex event may contain phases:
- approach,
- contact,
- transfer or impact,
- separation,
- resulting state.

The event can be represented as one parent record with linked child action segments. This preserves both the overall event and its component actions without confusing their purposes.

### 7.3 Overlapping events

Several events may occur at the same time. For example, a person may place a box on a table while another person opens a nearby drawer. Do not force unrelated events into a single interval or choose only one because the timeline appears crowded.

Each event should have its own participants and temporal interval. Overlap is valid when supported by the footage.

## 8. Scene graphs: nodes, edges and attributes

### 8.1 Nodes

A node represents an entity. A useful node record may include:
- entity_id or track_id;
- class label;
- optional attributes;
- first and last visible timestamps;
- visibility or tracking status.

### 8.2 Edges

An edge represents a relationship between nodes. It may include:
- source entity;
- target entity;
- relationship label;
- directionality;
- start and end time;
- confidence;
- evidence or annotation note, if permitted.

For an undirected relationship, the schema should explicitly identify it as undirected or use a canonical ordering rule. Do not duplicate A–B and B–A unless the format requires it.

### 8.3 Attributes

Attributes describe a node or edge, such as:
- object colour where visually clear;
- open/closed state;
- relationship confidence;
- visibility status;
- whether a relation is inferred from a project-defined geometric rule.

Attributes should remain separate from relationship labels. For example, “red” is an object attribute, while “inside” is a relationship.

### 8.4 Temporal scene graphs

A temporal scene graph changes as objects move or interact. Edges can begin, end or change label over time.

A graph snapshot for one frame may show a cup on a table. A later snapshot may show the cup held by a person. A temporal graph stores both states with valid intervals.

## 9. Worked example: a visible handover

Consider a purpose-created, synthetic 8-second clip:
- Track P01: person on the left.
- Track P02: person on the right.
- Track O01: a small parcel.
- P01 holds O01, extends it toward P02, and releases it.
- P02 takes O01 and holds it.

A possible annotation plan:

**Entities**
- P01: person
- P02: person
- O01: parcel

**Relationships**
- P01 holds O01 before transfer.
- P01 hands_over O01 to P02 during transfer.
- P02 holds O01 after transfer.

**Event**
- type: parcel_handover
- participants: P01 as giver, P02 as recipient, O01 as transferred_object
- interval: project-defined handover interval
- outcome: O01 is held by P02

The annotator should not infer why the parcel was transferred or what it contains.

### 9.1 Example scene graph JSON

~~~json
{
  "video_id": "SYN-VIDEO-014",
  "entities": [
    {"entity_id": "P01", "track_id": "P01", "class": "person"},
    {"entity_id": "P02", "track_id": "P02", "class": "person"},
    {"entity_id": "O01", "track_id": "O01", "class": "parcel"}
  ],
  "relationships": [
    {
      "source": "P01",
      "target": "O01",
      "label": "holds",
      "directed": true,
      "start": 0.0,
      "end": 3.1
    },
    {
      "source": "P01",
      "target": "P02",
      "label": "hands_over_to",
      "directed": true,
      "object_id": "O01",
      "start": 3.1,
      "end": 4.8
    },
    {
      "source": "P02",
      "target": "O01",
      "label": "holds",
      "directed": true,
      "start": 4.8,
      "end": 8.0
    }
  ]
}
~~~

This is an illustrative schema, not a universal standard. A production project must publish its own field names, timestamp convention, role model and relation vocabulary.

### 9.2 Example event record

~~~json
{
  "event_id": "EVT-014-01",
  "video_id": "SYN-VIDEO-014",
  "event_type": "parcel_handover",
  "start": 3.1,
  "end": 4.8,
  "participants": [
    {"entity_id": "P01", "role": "giver"},
    {"entity_id": "P02", "role": "recipient"},
    {"entity_id": "O01", "role": "transferred_object"}
  ],
  "outcome": "parcel_held_by_P02",
  "linked_action_ids": ["ACT-014-03"],
  "confidence": 0.94
}
~~~

### 9.3 Example interaction record

~~~json
{
  "interaction_id": "INT-014-02",
  "video_id": "SYN-VIDEO-014",
  "subject_id": "P01",
  "predicate": "hands_over",
  "object_id": "O01",
  "recipient_id": "P02",
  "start": 3.1,
  "end": 4.8,
  "evidence": "Visible transfer of parcel from P01 to P02",
  "confidence": 0.94
}
~~~

Notice that the examples use stable entity references, explicit participants and time intervals. The evidence note describes what is visible rather than why the participants acted.

## 10. Connecting relationships to tracks and action segments

The earlier lessons introduced object tracks and temporal action segments. This lesson connects those structures.

- A **track ID** identifies an object instance across frames.
- An **action segment ID** identifies an action and its time interval.
- An **interaction ID** describes a relationship or action between entities.
- An **event ID** groups the participants and phases of a meaningful occurrence.

These IDs should not be interchangeable.

A relationship may reference two tracks and a time interval. An event may reference several tracks and several action segments. A track may participate in many events across a clip.

### 10.1 Referential integrity

Every referenced entity, track, action or event must exist in the appropriate collection. If a relationship points to TRACK-099 but the video contains no such track, the annotation is structurally invalid.

When tracks are fragmented, the project must define whether an event can reference multiple track fragments that are believed to represent the same entity. Do not silently merge identities; follow the tracking policy and preserve uncertainty.

## 11. Annotation workflow

A reliable workflow separates observation, classification and validation.

1. **Review the task specification.** Confirm the permitted entity classes, relationship vocabulary, role definitions and temporal convention.
2. **Inspect the clip.** Understand the scene before assigning interaction labels.
3. **Confirm entity tracks.** Identify which visible objects are already tracked and flag uncertain identities.
4. **Identify candidate relationships.** Note spatial, contact and dynamic relationships supported by the footage.
5. **Determine direction and roles.** Establish subject, target, recipient and other participant roles.
6. **Locate temporal validity.** Apply the documented onset and offset policy.
7. **Create event records.** Group related interactions when they form one defined event.
8. **Link supporting annotations.** Connect the event to track IDs and action segment IDs.
9. **Record uncertainty.** Use the approved unknown, ambiguous or confidence mechanism.
10. **Validate the graph and records.** Check references, labels, directionality, time intervals and consistency.
11. **Review the complete scene.** Ensure no relationship was invented, omitted or carried beyond its valid interval.

## 12. Common annotation errors

### 12.1 Reversing relationship direction

“Person pushes trolley” is not equivalent to “trolley pushes person.” Use explicit subject and target roles.

### 12.2 Confusing proximity with interaction

Two people standing close together are not necessarily interacting. Require the visual evidence specified by the relation definition.

### 12.3 Treating every contact as a handover

A person touching an object does not establish that the object has been transferred. A handover requires the defined evidence of transfer and recipient control.

### 12.4 Overgeneralising labels

A broad label such as interacts_with may conceal useful distinctions. Use a specific class when the evidence and taxonomy support it. Do not invent detail where evidence is weak.

### 12.5 Assigning unsupported intent

Do not infer that a person is stealing, helping, threatening or deliberately damaging something based solely on ambiguous movement. Describe the observable action.

### 12.6 Extending relationships beyond their valid interval

A cup should not remain labelled on_table after it has been lifted. Review transitions and temporal boundaries.

### 12.7 Creating dangling graph edges

Every edge must reference existing nodes. Validate IDs before export.

### 12.8 Confusing events with outcomes

A collision is an event; a damaged vehicle may be an observable resulting state. Record them separately when the schema requires it.

### 12.9 Duplicating symmetric relationships

If a relation is undirected, do not create redundant reverse edges unless required by the data format.

### 12.10 Mixing incompatible taxonomies

Do not combine labels such as touching, holding and carrying without definitions that distinguish them. A taxonomy should be mutually understandable and operationally testable.

## 13. Quality assurance and adjudication

Quality assurance checks both semantic correctness and structural validity.

### 13.1 Semantic review

Reviewers should ask:
- Is the relationship supported by visible evidence?
- Is the selected label the most specific defensible label?
- Are the subject, target and participant roles correct?
- Is the relation direction correct?
- Are all participants included?
- Does the event describe an observable occurrence?
- Are start and end boundaries consistent with policy?
- Has the annotator avoided unsupported intent or causal claims?

### 13.2 Structural review

Validate:
- Every entity and track reference exists.
- Every action and event reference exists.
- Start and end values are numeric and valid.
- Start is earlier than end.
- Timestamps fall within the video duration.
- Required participant roles are present.
- Relationship labels belong to the approved taxonomy.
- Directionality matches the relation definition.
- Duplicate edges are handled according to policy.
- Temporal intervals do not contradict required state constraints.

### 13.3 Useful quality measures

No single metric captures every aspect of relationship and event annotation.

- **Relation precision:** proportion of predicted relationships that are correct.
- **Relation recall:** proportion of reference relationships successfully captured.
- **Relation F1:** harmonic mean of relation precision and recall.
- **Event detection precision and recall:** assess whether relevant events were identified.
- **Temporal intersection over union (tIoU):** compares predicted and reference event intervals.
- **Role accuracy:** checks whether participant roles are assigned correctly.
- **Graph consistency rate:** measures whether structural and logical graph constraints are satisfied.
- **Inter-annotator agreement:** measures consistency between annotators under a defined comparison method.

A relation may have the correct label but wrong participants. An event may have the correct participants but poor temporal boundaries. Evaluate these dimensions separately where possible.

### 13.4 Adjudication

When annotators disagree:
1. Identify whether the disagreement concerns entity identity, relation type, participant role, direction or temporal boundary.
2. Revisit the relevant frames or clip segment.
3. Consult the operational definition and examples.
4. Record the evidence and the selected resolution.
5. Update the guideline if the disagreement exposes an unclear rule.
6. Apply the clarified rule consistently to similar cases.

Do not resolve ambiguity by choosing whichever annotator sounds more confident. The evidence and policy must govern the decision.

## 14. Ethics, privacy and responsible interpretation

Video may reveal faces, workplaces, homes, vehicle identifiers and other personal information. Use only authorised data, minimise access, follow retention requirements and avoid including identifying details in free-text notes unless explicitly required and permitted.

Additional principles:
- Do not infer identity from appearance.
- Do not infer sensitive traits or personal relationships.
- Do not label intent, guilt, aggression or emotional state without an explicit, defensible annotation policy and adequate evidence.
- Use neutral, observable descriptions.
- Preserve uncertainty rather than forcing a confident label.
- Do not use scene relationships to make unsupported claims about people.

The purpose of annotation is to represent the video faithfully, not to tell a story that the footage cannot establish.

## 15. Practical labs

All labs use synthetic examples or properly licensed media. They are designed for later practice in the GeekHub Skills Lab environment.

### Lab 1 — Build a relationship vocabulary

Create a small taxonomy for a synthetic classroom scene. Include at least:
- Five spatial relationships.
- Four contact or physical relationships.
- Five dynamic interactions.

For each label, define:
- Meaning.
- Directionality.
- Required visual evidence.
- One positive example.
- One difficult negative example.

**Deliverable:** A relationship taxonomy table with operational definitions.

### Lab 2 — Assign participant roles

Review a synthetic clip or storyboard showing:
- A person placing a book on a desk.
- A second person picking up the book.
- The second person passing it to a third person.

Identify the actor, object, recipient and destination roles for each interaction. Explain when a role is not applicable.

**Deliverable:** A participant-role annotation table.

### Lab 3 — Annotate a handover event

Use a purpose-created clip or storyboard of an object transfer. Create:
- Entity and track references.
- The pre-transfer and post-transfer relationships.
- One event record.
- One interaction record.
- Start and end timestamps under a stated boundary policy.

**Deliverable:** Valid structured records with explicit participants and temporal boundaries.

### Lab 4 — Construct a temporal scene graph

Create at least three graph snapshots for a synthetic scene in which:
1. A bag is beside a chair.
2. A person picks up the bag.
3. The person carries the bag away.

Show how the edges change and identify the intervals during which each relation is valid.

**Deliverable:** A temporal scene graph with nodes, edges and validity intervals.

### Lab 5 — Detect unsupported interpretations

Review these statements against a fictional clip:
- “The person steals the parcel.”
- “The person picks up the parcel.”
- “The driver deliberately hits the barrier.”
- “The vehicle collides with the barrier.”
- “The two people are friends.”
- “One person hands an object to another.”

Classify each as observable, potentially supportable under a defined policy, or unsupported. Rewrite unsupported statements as neutral observations.

**Deliverable:** An evidence-based annotation review.

### Lab 6 — Quality audit and adjudication

Inspect a synthetic JSON scene graph containing:
- A relationship that references a missing track.
- A reversed directed edge.
- An interval ending before it starts.
- A relationship that continues after the object changes hands.
- A duplicate undirected edge.

Identify each defect, explain its impact and propose a correction consistent with the supplied policy.

**Deliverable:** A QA report and corrected graph.

## 16. Knowledge check

Answer each question before consulting the answer key.

1. What is the difference between an entity and a relationship?
2. How does a dynamic interaction differ from a static spatial relationship?
3. Why does relationship direction matter?
4. What participant roles might appear in a handover event?
5. What is a scene graph, and what do its nodes and edges represent?
6. Why should a temporal relationship have a validity interval?
7. Is proximity alone sufficient evidence that two people are interacting?
8. What is a dangling edge in a scene graph?
9. How should an annotator represent a visible event when its cause is unknown?
10. Name two quality measures that assess different aspects of event or relationship annotation.
11. Why should an annotator avoid describing an ambiguous action as stealing or helping?
12. How should overlapping events be represented?

### Answer key

1. An entity is an annotated participant or object; a relationship describes how entities are connected.
2. A static relationship describes a configuration, while a dynamic interaction describes an action or change involving participants.
3. Direction identifies who acts and which entity is affected or targeted; reversing it changes the meaning.
4. A giver, recipient and transferred object are common roles; additional roles depend on the event and schema.
5. A scene graph represents entities as nodes and relationships as edges, optionally with attributes and temporal validity.
6. Relationships can begin or end as a scene changes; intervals prevent a relation from being applied outside the time it is true.
7. No. Proximity does not establish interaction without the evidence required by the project definition.
8. It is an edge that references an entity or node that does not exist in the graph.
9. Annotate the observable event and use an unknown or unspecified cause field if the schema supports it.
10. Relation F1 and temporal intersection over union are examples; one evaluates relation classification while the other evaluates interval overlap.
11. These labels imply intent or interpretation that may not be visible. Neutral, evidence-based descriptions are more reliable.
12. Represent each event separately with its own participants and time interval; overlapping intervals are valid when supported by the footage.

## 17. Completion checklist

Before marking this lesson complete, confirm that you can:

- [ ] Explain entities, relationships, interactions and events.
- [ ] Distinguish static relations from dynamic interactions.
- [ ] Identify relationship direction and participant roles.
- [ ] Apply a controlled relationship vocabulary.
- [ ] Define temporal validity and event boundaries.
- [ ] Explain scene graph nodes, edges and attributes.
- [ ] Link events and relationships to track and action IDs.
- [ ] Detect dangling references and invalid intervals.
- [ ] Distinguish observable evidence from inferred intent.
- [ ] Explain relation and event quality measures.
- [ ] Review disagreements using evidence and policy.

## 18. Completion criteria

The lesson is complete when the learner can produce a small, internally consistent temporal scene graph for a synthetic video scenario, including:
- At least three entities with stable IDs.
- At least four correctly labelled relationships.
- At least one dynamic interaction with explicit direction.
- At least one event with participant roles and temporal boundaries.
- Valid references to tracks or action segments where applicable.
- No dangling references, invalid timestamps or unsupported interpretations.
- A short QA note explaining one potential ambiguity and how it was handled.

## 19. Further reading and reference topics

Consult current official documentation and research literature for:
- Scene graph generation and visual relationship detection.
- Video understanding and spatiotemporal scene graphs.
- Event detection and temporal event localization.
- Object tracking and identity association.
- Graph data modelling and referential integrity.
- Annotation guidelines, inter-annotator agreement and adjudication.
- Responsible data practices for video and visual datasets.

When selecting tools or papers, verify the version, task definition and dataset licence. A schema or metric designed for one benchmark should not be assumed to apply unchanged to every annotation project.

---

**End of Module 06, Lesson 05.**

**Next lesson:** Module 06, Lesson 06 — Video Segmentation and Spatiotemporal Annotation.
