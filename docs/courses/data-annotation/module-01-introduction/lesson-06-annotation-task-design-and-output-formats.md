# Lesson 6: Annotation Task Design — Choosing the Unit, Task Type and Output Format

**Programme:** GeekHub Skills Lab — Professional Data Annotation & AI Data Operations  
**Module:** 01 — Introduction to Data Annotation  
**Lesson:** 06  
**Level:** Foundational  
**Practice data:** Synthetic examples only

## 1. Purpose

You now know how to prepare data and define a schema with clear annotation rules. The next step is to design the annotation task itself: decide exactly what is being labelled, what kind of decision the annotator must make, and how the result must be recorded.

A task can have a good schema and still fail if annotators do not know whether to label an entire message, a sentence, a word, an image object or a time segment. It can also fail if the output format cannot represent the annotations or is too inconsistent for software to validate.

This lesson connects the task brief, unit of annotation, task type and output format into one usable design.

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Identify the unit of annotation and distinguish it from the unit of input.
2. Recognise common annotation task types and the questions they answer.
3. Choose a task type that matches the intended use of the data.
4. Select a suitable output format such as CSV, JSONL or token-level tagging.
5. Explain why offsets, IDs, data types and controlled values must be documented.
6. Design a small task specification and validate sample output.

## 3. From task brief to annotation design

Before annotation begins, translate the project brief into a short task specification. At minimum, it should answer:

| Design question | What must be decided |
|---|---|
| Objective | What question should the annotation help answer? |
| Input | What source material will the annotator receive? |
| Unit of annotation | What exact item receives an annotation? |
| Task type | What kind of decision or marking is required? |
| Granularity | How precise must the annotation be? |
| Schema | Which labels and fields are permitted? |
| Output format | How must the result be represented? |
| Validation | What makes an output structurally and semantically valid? |
| Review | What should happen when the evidence is ambiguous? |

Do not assume that one source record always equals one annotation. A single document may contain many entities, a video may contain many annotated frames, and a conversation may contain several turns and relationships.

## 4. The unit of annotation and granularity

The **unit of input** is the source item supplied to the annotator. The **unit of annotation** is the item or span to which a label or other annotation is attached.

Examples:

| Input | Possible unit of annotation |
|---|---|
| Customer message | Whole message, sentence, phrase or entity span |
| Document | Whole document, section, field or extracted value |
| Image | Whole image, object, region, polygon or keypoint |
| Audio recording | Whole recording, speaker turn, word or time segment |
| Video clip | Clip, frame, object track or event interval |
| Chat conversation | Conversation, turn, message or response pair |

**Granularity** describes how fine-grained the annotation is. A whole-message label is coarser than a word-level entity tag. More detail is not automatically better: choose the level that serves the task and can be annotated reliably.

A task brief should make the unit explicit. For example, “classify customer feedback” is incomplete unless it says whether one label applies to each message, each sentence or each individual complaint.

## 5. Common annotation task types

### 5.1 Classification

Assign one category to an item.

Examples:
- Classify a customer message as a payment issue.
- Classify an image as containing a bicycle.
- Classify a support ticket by urgency.

Classification may be **single-label** (exactly one category) or **multi-label** (zero, one or several categories, according to the rules).

### 5.2 Sequence labelling and named entity recognition

Assign labels to tokens or spans within a sequence, often text.

Example sentence: “Mira ordered two laptops for Kitale.”

Possible entity types:
- PERSON: Mira
- QUANTITY: two
- PRODUCT: laptops
- LOCATION: Kitale

A common token-level convention is BIO:
- **B-** begins an entity.
- **I-** continues an entity.
- **O** marks a token outside an entity.

Example:

| Token | Tag |
|---|---|
| Mira | B-PER |
| ordered | O |
| two | B-QTY |
| laptops | B-PRODUCT |
| for | O |
| Kitale | B-LOC |

The project must specify tokenisation, punctuation handling and whether entity spans can overlap.

### 5.3 Span extraction

Mark the exact start and end of a relevant piece of text, such as a date, amount, address or product name.

A common convention uses zero-based character offsets with an inclusive start and exclusive end. Under that convention, the span “Mira” in “Mira ordered…” has start 0 and end 4. Other systems may use different conventions, so never assume one: document it and test it.

### 5.4 Relation extraction

Identify a relationship between two or more annotated items.

Example:
- Entity 1: “Mira” (PERSON)
- Entity 2: “laptops” (PRODUCT)
- Relation: ORDERED

The relation label and direction must be defined. For example, PERSON → ORDERED → PRODUCT is not necessarily equivalent to PRODUCT → ORDERED → PERSON.

### 5.5 Ranking and pairwise preference

Compare items and order them or select the preferred one according to stated criteria.

Examples:
- Rank search results by relevance to a query.
- Compare two assistant responses for helpfulness.
- Select which of two summaries is more faithful to a source.

The criteria must be explicit. “Choose the better response” is too vague unless “better” is defined.

### 5.6 Object localisation and visual annotation

Mark where objects or regions appear in visual data.

Common forms include:
- Image-level classification.
- Bounding boxes around objects.
- Polygons around object boundaries.
- Segmentation masks at pixel level.
- Keypoints for defined landmarks or body joints.

These tasks are explored in depth in the computer vision module. For now, remember that the output must preserve the geometry, image reference and coordinate convention.

### 5.7 Audio, speech and temporal annotation

Common tasks include:
- Transcribing spoken words.
- Identifying speakers or speaker turns.
- Adding timestamps to words or segments.
- Labelling sounds or acoustic events.
- Marking events over a video timeline.

The guidelines must define time units, timestamp precision, overlap handling and what to do when speech is unintelligible. These are developed in the audio and video modules.

## 6. Choosing the right output format

An output format is the agreed representation of annotations. It should be readable by people, processable by software and capable of representing all required fields.

### 6.1 CSV

CSV is useful for tabular data where each row has a consistent set of columns.

Example:

```csv
record_id,primary_intent,confidence,review_required
GH-SYN-1101,ORDER_STATUS,high,false
GH-SYN-1102,DELIVERY_PROBLEM,high,false
```

Advantages:
- Easy to inspect in spreadsheet software.
- Suitable for flat records and simple labels.
- Widely supported.

Limitations:
- Nested entities, multiple labels and relationships are awkward.
- Commas, quotation marks and line breaks require correct escaping.
- Every row should follow the same column structure.

### 6.2 JSON and JSON Lines (JSONL)

JSON represents structured objects and arrays. JSONL stores one valid JSON value per line, commonly one object per record.

Example JSONL records (one JSON object per line):

```jsonl
{"record_id":"GH-SYN-1101","primary_intent":"ORDER_STATUS","confidence":"high","review_required":false,"schema_version":"1.0"}
{"record_id":"GH-SYN-1102","primary_intent":"DELIVERY_PROBLEM","confidence":"high","review_required":false,"schema_version":"1.0"}
```

Advantages:
- Supports nested structures such as lists of entities and relationships.
- Makes field names and data types explicit.
- Works well for machine-learning and data-processing pipelines.

Limitations:
- Syntax must be valid.
- Field names and types must remain consistent.
- A valid JSON document is not automatically a semantically correct annotation.

### 6.3 Token-level formats

For sequence labelling, a token-per-line format may be more suitable:

```text
Mira B-PER
ordered O
two B-QTY
laptops B-PRODUCT
for O
Kitale B-LOC
```

A real project must define sentence boundaries, blank-line separators, encoding, tokenisation and any additional columns.

### 6.4 Format selection guide

| Need | Possible format | Important consideration |
|---|---|---|
| One flat label per record | CSV | Stable columns and controlled values |
| Nested entities and relationships | JSON or JSONL | Consistent object structure |
| Token-level labels | BIO-style token file | Tokenisation and sequence boundaries |
| Image boxes or polygons | Structured JSON or task-specific format | Image IDs, dimensions and coordinate conventions |
| Timed speech segments | JSON or a defined subtitle/transcription format | Timestamp units and speaker IDs |

There is no universally best format. Choose one that represents the annotation without losing meaning, then validate it against the task requirements.

## 7. Worked example: designing a customer-support annotation task

### 7.1 Task specification

**Objective:** Identify the primary reason a customer contacted support.

**Input unit:** One synthetic customer message.

**Annotation unit:** One complete message.

**Task type:** Single-label classification.

**Allowed labels:** ORDER_STATUS, DELIVERY_PROBLEM, PAYMENT_ISSUE, PRODUCT_INFORMATION, ACCOUNT_SUPPORT, OTHER, UNCLEAR.

**Output:** One JSONL object per source message.

**Required fields:** record_id, primary_intent, rationale, confidence, review_required and schema_version.

**Review rule:** If the message contains multiple equally important intents and the guidelines do not specify precedence, mark it for review rather than inventing a rule.

### 7.2 Example source and output

Source message:

“Mira ordered 2 laptops for Kitale, but the payment failed.”

If the task is primary-intent classification, the label is PAYMENT_ISSUE because the stated problem is a failed payment. The names and products are not needed for this classification task.

Example output:

```json
{
  "record_id": "GH-SYN-1103",
  "primary_intent": "PAYMENT_ISSUE",
  "rationale": "The message explicitly states that the payment failed.",
  "confidence": "high",
  "review_required": false,
  "schema_version": "1.0"
}
```

Now consider a different task using the same source: extract entities and character spans. The annotation would be different because the objective and unit of annotation have changed.

| Text span | Entity label | Start | End |
|---|---|---:|---:|
| Mira | PERSON | 0 | 4 |
| 2 | QUANTITY | 13 | 14 |
| laptops | PRODUCT | 15 | 22 |
| Kitale | LOCATION | 27 | 33 |

These offsets use zero-based indexing with an exclusive end. The task has not changed the source text; it has changed the question asked of that text. A project could legitimately produce both classification and entity annotations, but they should be separately specified and validated.

## 8. Structural and semantic validation

**Structural validation** checks whether an annotation follows the required format.

Examples:
- Required fields are present.
- Values use the expected data types.
- JSON parses successfully.
- IDs are unique where required.
- Start and end offsets are valid.
- Labels belong to the approved list.

**Semantic validation** checks whether the annotation makes sense for the task.

Examples:
- The label is supported by the source evidence.
- A span points to the intended text.
- A relationship connects valid entities.
- A timestamp falls within the media duration.
- A bounding box uses the correct image dimensions and coordinate convention.

A file can pass structural validation and still contain incorrect labels. Quality assurance must consider both.

### Example validation rules

| Field or condition | Validation rule |
|---|---|
| record_id | Required, non-empty and unique in the output batch |
| primary_intent | Must match an approved label ID |
| confidence | Must be one of high, medium or low |
| review_required | Must be a Boolean value |
| schema_version | Must match the version approved for the task |
| entity start/end | Start must be non-negative; end must be greater than start and within the text length |

Do not use a technical validation rule to pretend that a judgement question has been solved. A validator can check that a label is permitted; it cannot always determine whether that label is correct.

## 9. Practical lab: design and represent an annotation task

Use the synthetic messages below. For Parts A–C, work with the primary-intent schema from Lesson 5.

| ID | Message |
|---|---|
| GH1101 | “Where is order 7812?” |
| GH1102 | “My parcel arrived broken.” |
| GH1103 | “Please update my email address.” |
| GH1104 | “Can this tablet connect to a projector?” |
| GH1105 | “I paid twice for order 7812.” |
| GH1106 | “The parcel is late and the payment was charged twice.” |

### Part A — Specify the task

Write a short task specification that states:
1. The objective.
2. The input unit.
3. The unit of annotation.
4. The task type.
5. Whether it is single-label or multi-label.
6. The output format.
7. One review or escalation rule.

### Part B — Choose and justify labels

For GH1101–GH1106, provide:
- Primary label ID.
- One-sentence evidence-based rationale.
- Confidence.
- Review required: yes or no.

For GH1106, identify the two intents. Apply only the precedence rules actually supplied in the guidelines. If the task does not resolve the conflict, mark it for review and explain why.

### Part C — Represent one record

Choose one record from GH1101–GH1105 and write a valid JSON object with:
- record_id
- primary_intent
- rationale
- confidence
- review_required
- schema_version

Do not add fields that your task specification does not require.

### Part D — Entity span design

Use this synthetic sentence:

“Mira ordered 2 laptops for Kitale, but the payment failed.”

Identify the spans for PERSON, QUANTITY, PRODUCT and LOCATION. Use zero-based character offsets with an exclusive end. Explain how you checked that each offset points to the correct text.

### Part E — Validation design

Write at least four validation rules for your chosen output. Include:
- At least two structural checks.
- At least one semantic check.
- At least one check for uncertainty or review handling.

## 10. Quality checklist

Before submitting, confirm:

- [ ] I defined the input unit and annotation unit separately.
- [ ] I chose a task type that answers the stated objective.
- [ ] I specified single-label or multi-label behaviour.
- [ ] My output format can represent every required annotation.
- [ ] Field names, data types and allowed values are documented.
- [ ] I documented offset or coordinate conventions where relevant.
- [ ] I distinguished structural validation from semantic validation.
- [ ] I did not invent a precedence rule for GH1106.
- [ ] My examples contain no real customer or personal data.

## 11. Knowledge check

Answer in your own words:

1. What is the difference between the unit of input and the unit of annotation?
2. Why must a task brief define annotation granularity?
3. When might multi-label classification be more appropriate than single-label classification?
4. What is the difference between classification and sequence labelling?
5. What is the purpose of BIO tags?
6. Why must a project document its character-offset convention?
7. Give one situation where JSONL is more suitable than CSV.
8. How can an output pass structural validation but fail semantic validation?

## 12. Completion criteria

A successful submission demonstrates that you can turn an annotation objective into an operational task specification. Your work will be reviewed for:

- A clearly defined unit of annotation and appropriate granularity.
- A task type that matches the objective.
- Correct application of the existing schema.
- A suitable and valid output representation.
- Clear offset conventions and validation rules.
- Responsible handling of ambiguity and review cases.

You are ready to proceed when another annotator could read your task specification and understand what to label, at what level, and how to submit the result without relying on guesswork.

## 13. Further reading

- [JSON Schema](https://json-schema.org/): describe and validate the structure of JSON data.
- [JSON Lines](https://jsonlines.org/): guidance on the JSON Lines text format.
- [W3C Web Annotation Data Model](https://www.w3.org/TR/annotation-model/): a model for representing annotations and their targets.
- [Universal Dependencies — CoNLL-U Format](https://universaldependencies.org/format.html): an example of a defined token-level linguistic data format.

These resources explain data representation and annotation structures. A project-specific task brief and approved schema remain authoritative for each annotation job.
