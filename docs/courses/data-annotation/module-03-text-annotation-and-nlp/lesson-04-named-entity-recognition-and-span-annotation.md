# Module 03 · Lesson 04: Named Entity Recognition and Span Annotation

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 03 — Text Annotation and NLP  
**Lesson:** 04  
**Estimated study time:** 90–120 minutes  
**Prerequisites:** Module 03, Lessons 01–03  
**Practice data:** Synthetic examples only

## 1. Purpose

In the previous lessons, we learned how to understand text structure, classify messages, and annotate sentiment and emotion. We now move from assigning labels to complete messages or sentences to identifying precise pieces of text.

**Named Entity Recognition (NER)** identifies mentions of meaningful entities in text and assigns each mention an entity type. Examples include people, organisations, locations, dates, money amounts and products.

**Span annotation** means marking the exact start and end of the text that supports a label. It is not enough to recognise that a message mentions an organisation: an annotator must select the correct characters and preserve the source text.

Our central rule: **mark exactly what is present, label it according to the approved schema, and never invent missing information.**

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Explain named entity recognition and its practical uses.
2. Distinguish an entity mention from the real-world entity it may refer to.
3. Identify common entity categories and apply a project-specific taxonomy.
4. Mark exact span boundaries, including multiword names and punctuation.
5. Explain tokenisation and character offsets.
6. Apply a consistent character-index convention.
7. Understand BIO tagging and convert spans into token tags.
8. Handle ambiguous names, abbreviations, possessives, dates and overlapping candidates.
9. Explain nested entities and follow the project's overlap policy.
10. Produce a structured NER dataset and validate its spans.

## 3. What is Named Entity Recognition?

NER is an NLP task that finds entity mentions in text and classifies them into predefined types.

Consider this synthetic sentence:

“Grace visited GeekHub Solutions in Eldoret on 12 March 2026.”

| Text span | Entity type |
|---|---|
| Grace | PERSON |
| GeekHub Solutions | ORGANIZATION |
| Eldoret | LOCATION |
| 12 March 2026 | DATE |

NER answers two questions:

1. **Where is the mention?** Identify the exact text span.
2. **What type is it?** Assign the correct category from the approved schema.

NER does not automatically determine everything about an entity. It does not necessarily identify a person's unique identity, verify an organisation's legal status, or infer a location that the text does not state.

### Why NER matters

NER supports extracting names and organisations from documents, finding dates and deadlines in correspondence, identifying locations in reports, organising customer-support records, building searchable document collections, extracting fields from invoices and supporting information retrieval.

An incorrect boundary can be as damaging as an incorrect label. If a system extracts “12 March” from “12 March 2026” when the task expects the complete date, the output is incomplete even though the entity type is correct.

## 4. Common entity categories

The following categories are common starting points, not a universal standard. Every project must define its own label set and boundary rules.

| Entity type | Meaning | Example |
|---|---|---|
| PERSON | A named individual | Grace Wanjiku |
| ORGANIZATION | A company, institution, agency or group | GeekHub Solutions |
| LOCATION | A named geographical place | Eldoret |
| DATE | A calendar date or date expression | 12 March 2026 |
| TIME | A time of day or time expression | 10:45 p.m. |
| MONEY | A monetary amount | KSh 5,000 |
| PERCENT | A percentage expression | 15% |
| PRODUCT | A named product or product line | Pixel 10 |
| EVENT | A named event | Africa Tech Summit |
| FACILITY | A named building or infrastructure site, if separately defined | Moi Teaching and Referral Hospital |

### Important distinctions

- **ORGANIZATION versus PRODUCT:** A company name is not automatically a product name.
- **LOCATION versus FACILITY:** A city and a named hospital may need different labels if the schema distinguishes them.
- **DATE versus TIME:** “Friday” may be a DATE expression; “at 4 p.m.” is TIME.
- **MONEY versus NUMBER:** “KSh 5,000” is MONEY; “5,000 learners” is a quantity, not a monetary value.
- **PERCENT versus NUMBER:** “15%” is PERCENT; “15 learners” is not.
- **PERSON versus ROLE:** “the director” is a role description, not necessarily a named PERSON entity.

Do not create extra categories because a phrase seems important. Use only categories approved for the project.

## 5. Entity mentions are not entity identities

NER annotates **mentions in text**. Entity linking or resolution is a separate task that attempts to determine which real-world entity a mention refers to.

Example:

“Jordan called the office. Jordan requested a new appointment.”

The text contains two mentions. Both may be labelled PERSON if context establishes that Jordan is being used as a person's name. Whether both mentions refer to the same individual is a separate identity-resolution question.

Another example:

“Apple announced a new product.”

Depending on context, Apple may refer to an organisation. In “She ate an apple,” the word is an ordinary noun, not an ORGANIZATION entity.

A repeated name is not proof of a shared identity. Two people may have the same name. Do not merge mentions or assign unique identities unless the task explicitly requires entity resolution and provides rules or evidence.

## 6. Span boundaries: where does an entity begin and end?

A **span** is a continuous portion of the original text selected for annotation.

For each entity, identify:
- Start boundary: the first character belonging to the entity.
- End boundary: the position immediately after the final character belonging to the entity.
- Entity type: the approved label.
- Exact text: the selected source substring.

### Boundary examples

| Source text | Correct span | Why |
|---|---|---|
| “I spoke to Grace Wanjiku.” | Grace Wanjiku | Complete person name |
| “Visit GeekHub Solutions today.” | GeekHub Solutions | Complete organisation name |
| “We travelled to Eldoret.” | Eldoret | Named location |
| “The meeting is on 12 March 2026.” | 12 March 2026 | Complete date expression |
| “Pay KSh 5,000 today.” | KSh 5,000 | Currency and amount form one MONEY span |

### Punctuation and surrounding words

Usually, punctuation that merely surrounds an entity is excluded.

- Source: “Grace” called.
- Span: Grace, not the quotation marks.

Possessive markers require a consistent project rule:

- Source: Grace's report arrived.
- Typical PERSON span: Grace.
- The possessive suffix is not part of the name.

Articles and prepositions are usually excluded:

- Source: I visited the University of Nairobi.
- Typical ORGANIZATION span: University of Nairobi.
- Do not include “the”.

If punctuation is an official part of a name, or a project defines a special convention, follow that guideline. Consistency and the approved task specification take priority over personal preference.

### Multiword entities

Do not select only the most recognisable word when the complete entity name is present.

- University of Nairobi — not just Nairobi.
- Moi Teaching and Referral Hospital — not just Hospital.
- Grace Wanjiku — not just Grace, if the full name is the mention.

Do not extend a span to include descriptive words that are not part of the name:

- Source: the Eldoret office
- LOCATION span: Eldoret
- office is not part of the location name in this example.

## 7. Character offsets and indexing conventions

Annotation tools often store spans as character offsets rather than highlighted text. An offset is a numerical position in the original string.

For this course, we use **zero-based, half-open character offsets**:

- The first character has index 0.
- start points to the first character of the span.
- end points immediately after the last character of the span.
- The span includes start but excludes end.
- Therefore, text[start:end] must equal the annotated text.

Consider the sentence:

    Grace visited Eldoret.

Character positions:

| Character | G | r | a | c | e | space | v | i | s | i | t | e | d | space | E | l | d | o | r | e | t | . |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Index | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 | 16 | 17 | 18 | 19 | 20 | 21 |

The span for Eldoret is:
- start = 14
- end = 21
- text = Eldoret

The substring from index 14 up to, but not including, index 21 is exactly Eldoret.

### Why half-open offsets?

Half-open offsets make span length straightforward:

\[
\text{span length} = \text{end} - \text{start}
\]

For Eldoret, the length is 21 − 14 = 7.

### Offset rules

1. Calculate offsets against the exact original text field.
2. Do not trim, reformat or normalise source text before calculating offsets.
3. Do not count from one unless the task explicitly uses one-based indexing.
4. Do not confuse character offsets with token positions.
5. Confirm whether the platform counts Unicode code points, UTF-16 code units or bytes. These can differ for some characters.
6. Use the exact convention specified by the project and annotation tool.

A span may look correct when highlighted manually but still have invalid offsets. Always validate the extracted substring.

## 8. Tokenisation versus entity spans

Tokenisation divides text into units called tokens. NER identifies which words or token sequences represent entities.

Example:

“Grace Wanjiku joined GeekHub Solutions.”

Possible whitespace/punctuation-aware tokens:
1. Grace
2. Wanjiku
3. joined
4. GeekHub
5. Solutions
6. .

Possible entity spans:
- Grace Wanjiku → PERSON
- GeekHub Solutions → ORGANIZATION

An entity can contain multiple tokens. A token can also be part of a larger multiword entity.

Tokenisation conventions differ across tools. Some tools split punctuation into separate tokens; others use different segmentation rules. Do not assume token indices and character offsets are interchangeable.

## 9. BIO tagging: representing entity spans with token labels

BIO is a common sequence-labelling scheme used to represent entity spans at token level.

- **B-TYPE:** Beginning of an entity of the specified type.
- **I-TYPE:** Inside an entity, after its first token.
- **O:** Outside any annotated entity.

Example:

“Grace Wanjiku visited Eldoret.”

| Token | BIO tag |
|---|---|
| Grace | B-PERSON |
| Wanjiku | I-PERSON |
| visited | O |
| Eldoret | B-LOCATION |
| . | O |

A second example:

“GeekHub Solutions opened in Eldoret.”

| Token | BIO tag |
|---|---|
| GeekHub | B-ORGANIZATION |
| Solutions | I-ORGANIZATION |
| opened | O |
| in | O |
| Eldoret | B-LOCATION |
| . | O |

### BIO rules

- A one-token entity receives a B tag.
- The first token of a multi-token entity receives B.
- Subsequent tokens in the same entity receive I.
- Tokens outside entity spans receive O.
- A new entity begins with B, even if it follows another entity immediately.

Example:

Grace Wanjiku met Peter Otieno.

- Grace → B-PERSON
- Wanjiku → I-PERSON
- met → O
- Peter → B-PERSON
- Otieno → I-PERSON

BIO is useful for model training and sequence labelling. It does not replace the need for accurate span boundaries. A malformed BIO sequence can produce invalid entity spans.

Some projects use BILOU or BIOES to represent beginning, inside, last/end, unit/single-token and outside positions more explicitly. We focus on BIO here; follow the format required by the platform or project.

## 10. Nested and overlapping entities

Sometimes one entity mention appears inside another, or two plausible entity spans overlap.

Example:

“University of Nairobi”

A project might treat the complete phrase as one ORGANIZATION entity. It might also have a separate nested LOCATION annotation for Nairobi. Whether both are permitted depends on the schema and task design.

A project must specify one of these approaches:

1. **Flat annotation:** spans cannot overlap; choose the single permitted entity span.
2. **Nested annotation:** an entity may contain another entity span.
3. **Overlapping annotation:** two spans may share characters where the schema explicitly allows it.
4. **Layered annotation:** different annotation layers represent different entity types or tasks.

If the platform or task schema does not support overlap, do not force nested spans into an invalid structure. Escalate unclear cases and document the approved policy.

## 11. Ambiguous and difficult cases

### A. Names that are also ordinary words

“Rose called the office.”

Rose could be a PERSON name. In “A red rose was on the desk,” rose is an ordinary noun.

Use context and the task definition. Do not label every occurrence of a familiar name-like word as PERSON.

### B. Titles and honorifics

“Dr Grace Wanjiku attended the meeting.”

A typical span may be Grace Wanjiku as PERSON, with Dr excluded. Some projects may include titles. Follow the boundary convention.

### C. Abbreviations

“WHO issued a statement.”

If the schema recognises WHO as an organisation mention, annotate the abbreviation as ORGANIZATION. Do not expand it to a longer name that is not present in the source unless the task separately requests normalisation or entity linking.

### D. Possessives

“GeekHub Solutions' new programme begins today.”

Typical ORGANIZATION span: GeekHub Solutions.

The possessive marker is excluded unless a project rule says otherwise.

### E. Dates and relative time expressions

Examples:
- 12 March 2026 → DATE
- next Tuesday → DATE, if relative dates are in scope
- at 10:45 p.m. → TIME
- three weeks ago → DATE or DURATION, depending on the taxonomy

Do not silently convert a relative date into a calendar date. Normalisation is a separate field or task and may require a reference date.

### F. Numbers and quantities

- KSh 5,000 → MONEY
- 15% → PERCENT
- 20 learners → quantity; label only if the project defines a suitable entity type.
- Room 12 → may be a facility/room identifier if the schema includes it.

Do not label every number as MONEY or DATE.

### G. Incomplete or uncertain names

“Please send it to the Nairobi branch.”

Nairobi is a LOCATION. branch is a generic noun, not automatically an organisation or facility entity.

If the source says only “the company”, do not invent the company's name.

## 12. Span annotation output schema

A simple structured representation might look like this:

~~~json
{
  "record_id": "NS-NER-001",
  "text": "Grace visited Eldoret.",
  "entities": [
    {
      "text": "Grace",
      "label": "PERSON",
      "start": 0,
      "end": 5
    },
    {
      "text": "Eldoret",
      "label": "LOCATION",
      "start": 14,
      "end": 21
    }
  ],
  "offset_convention": "zero-based-half-open",
  "schema_version": "1.0.0"
}
~~~

This example uses JSON for illustration. A production project may require JSONL, CSV, a platform-native export or another format.

### Recommended fields

| Field | Purpose |
|---|---|
| record_id | Stable identifier for the source record |
| text | Exact original text |
| entities | Collection of annotated entity mentions |
| entity.text | Exact selected substring |
| entity.label | Approved entity type |
| entity.start | Inclusive character offset |
| entity.end | Exclusive character offset |
| offset_convention | Declares how offsets are counted |
| schema_version | Identifies the approved label schema |
| guideline_version | Identifies the annotation instructions |

Keep record-level and entity-level fields in their correct objects. Some projects also include annotator ID, review status, confidence or evidence notes where permitted.

### Validation rules

For each entity:

1. start and end must be integers.
2. start must be zero or greater.
3. end must be greater than start.
4. end must not exceed the source text length under the project's indexing convention.
5. text[start:end] must exactly equal the entity's text.
6. label must belong to the approved taxonomy.
7. The span must follow the project's punctuation and boundary rules.
8. Overlaps must comply with the project's overlap policy.
9. Record IDs must be stable and unique.
10. Source text must remain unchanged.

### Simple Python validation example

~~~python
def validate_entity(text, entity, allowed_labels):
    start = entity["start"]
    end = entity["end"]
    label = entity["label"]
    surface = entity["text"]

    assert isinstance(start, int)
    assert isinstance(end, int)
    assert 0 <= start < end <= len(text)
    assert label in allowed_labels
    assert text[start:end] == surface

    return True


allowed_labels = {"PERSON", "ORGANIZATION", "LOCATION", "DATE", "TIME"}

source = "Grace visited Eldoret."
entity = {
    "text": "Eldoret",
    "label": "LOCATION",
    "start": 14,
    "end": 21
}

assert validate_entity(source, entity, allowed_labels)
~~~

This is a small teaching example. Production validation should also check schema structure, offset conventions, duplicate spans, overlap policy, record lineage and tool-specific character indexing.

## 13. Worked example: Northstar NER protocol

**Project:** Northstar Customer Correspondence  
**Task ID:** NS-NER-01  
**Unit:** Entity mention within one complete message  
**Offset convention:** Zero-based, half-open character offsets  
**Overlap policy:** Flat spans; no overlapping or nested spans  
**Entity taxonomy version:** 1.0.0  
**Guideline version:** 1.0.0

### Approved entity labels

PERSON, ORGANIZATION, LOCATION, DATE, TIME, MONEY, PERCENT, PRODUCT, EVENT.

### Annotation rules

1. Annotate only entity mentions explicitly present in the source text.
2. Use the complete name or expression when it is present.
3. Exclude surrounding punctuation and generic descriptive words.
4. Apply the approved label definitions.
5. Do not infer a person's identity from a name mention.
6. Do not expand abbreviations unless the expanded name appears in the text or the task explicitly requests normalisation.
7. Do not create nested or overlapping spans in this flat task.
8. Preserve the original text exactly.
9. Calculate offsets using the stated convention.
10. Flag unresolved ambiguity for review.

### Worked records

**Record NS-NER-001**

Source: Grace visited Eldoret on 12 March 2026.

| Mention | Label | Start | End |
|---|---|---:|---:|
| Grace | PERSON | 0 | 5 |
| Eldoret | LOCATION | 14 | 21 |
| 12 March 2026 | DATE | 25 | 38 |

**Record NS-NER-002**

Source: GeekHub Solutions received KSh 5,000 on Monday.

| Mention | Label | Start | End |
|---|---|---:|---:|
| GeekHub Solutions | ORGANIZATION | 0 | 17 |
| KSh 5,000 | MONEY | 27 | 36 |
| Monday | DATE | 40 | 46 |

**Record NS-NER-003**

Source: The Africa Tech Summit starts at 10:45 a.m.

| Mention | Label | Start | End |
|---|---|---:|---:|
| Africa Tech Summit | EVENT | 4 | 22 |
| 10:45 a.m. | TIME | 33 | 43 |

These examples use the exact source strings shown. In production, offsets should be generated or independently checked against the exact stored text, not copied from a reformatted display.

## 14. Practical lab — Identify entities and mark exact spans

Use the Northstar protocol in Section 13. All records below are synthetic.

For each record, provide:
- Record ID.
- Exact entity text.
- Entity label.
- Start offset.
- End offset.
- A brief note for any ambiguous decision.

Use zero-based, half-open offsets. Check every span by confirming that the source substring from start to end matches the entity text exactly.

### Part A — Entity identification

Identify all in-scope entity mentions.

| ID | Synthetic source text |
|---|---|
| LAB-401 | Grace Wanjiku emailed GeekHub Solutions from Eldoret on 12 March 2026. |
| LAB-402 | The Africa Tech Summit begins at 9:30 a.m. on Friday. |
| LAB-403 | Peter Otieno purchased a Pixel 10 for KSh 85,000. |
| LAB-404 | The team received a 15% discount in Nairobi. |
| LAB-405 | WHO published an update on Monday. |
| LAB-406 | Rose delivered the report to the office. |
| LAB-407 | The red rose was placed beside the window. |
| LAB-408 | Dr Grace Wanjiku will attend the meeting at 2 p.m. |

For LAB-406 and LAB-407, explain why Rose/rose should not receive the same label automatically.

### Part B — Exact span boundaries

For each source, write the exact entity substring and its start/end offsets.

1. GeekHub Solutions opened an office in Eldoret.
2. Grace's appointment is on 12 March 2026.
3. Pay KSh 5,000 before 10:45 p.m.
4. The Africa Tech Summit welcomed Peter Otieno.

Check:
- Did you include punctuation?
- Did you include possessive suffixes?
- Did you select the full multiword name?
- Did you accidentally include a nearby generic noun?

### Part C — BIO tagging

Tokenise the following sentences according to the whitespace-separated tokens shown. Assign BIO tags.

1. Grace Wanjiku visited Eldoret .
2. GeekHub Solutions met Peter Otieno .
3. Africa Tech Summit begins Monday .

Remember that punctuation is shown as a separate token in these examples. Your tags must follow the entity spans and approved taxonomy.

### Part D — Ambiguity and policy

For each case, state what you would annotate and what you would escalate.

1. Jordan emailed Jordan. Is this enough to establish that both mentions refer to the same person?
2. University of Nairobi. May Nairobi be annotated as a nested LOCATION in this project?
3. The meeting is next Friday. Can you convert this into a calendar date without a reference date?
4. The company announced a new service. Can you identify the organisation from this sentence alone?
5. Apple released an update. What context would help determine whether Apple is an ORGANIZATION mention?

### Part E — Quality review

A colleague submits these annotations:

- Labels every occurrence of Rose as PERSON.
- Selects Dr Grace Wanjiku as PERSON even though the project excludes titles.
- Uses one-based offsets in a zero-based project.
- Includes the full stop in the span for Eldoret.
- Changes KSh 5,000 to KES 5000 in the source text before calculating offsets.
- Treats two mentions of Jordan as the same individual without evidence.

Identify each error and write a correction or preventive rule.

### Part F — Reflection

1. Which entity type was easiest to recognise? Why?
2. Which boundary decision required the most care?
3. How did character offsets differ from token positions?
4. Which ambiguity would you escalate to a project lead?
5. What additional examples would make the annotation guideline clearer?

## 15. Quality checklist

Before submitting a NER batch:

- [ ] The annotation unit and task objective are clear.
- [ ] Only approved entity labels are used.
- [ ] Every entity mention is supported by the source text.
- [ ] Multiword entity spans are complete.
- [ ] Surrounding punctuation is handled consistently.
- [ ] Titles, articles and possessives follow the project boundary rules.
- [ ] Ordinary words are not automatically labelled as names.
- [ ] Mentions are not confused with real-world entity identities.
- [ ] Nested and overlapping spans follow the approved policy.
- [ ] Source text has not been changed.
- [ ] The offset convention is known and consistently applied.
- [ ] Every offset pair extracts the exact entity text.
- [ ] Offsets are within the source text boundaries.
- [ ] BIO tags correctly represent the spans, where required.
- [ ] Ambiguous cases are flagged rather than guessed.
- [ ] Record IDs, schema versions and guideline versions are preserved.

## 16. Knowledge check

1. What is Named Entity Recognition?
2. What two decisions are required for every NER mention?
3. Why is an entity mention different from entity identity?
4. Name five common NER categories.
5. What is a span?
6. Under zero-based, half-open indexing, what do start and end represent?
7. Why should source text remain unchanged when calculating offsets?
8. How does tokenisation differ from span annotation?
9. What do B, I and O represent in BIO tagging?
10. How should a single-token entity be tagged in BIO?
11. What is the difference between flat and nested annotation?
12. Why should a title such as Dr be treated according to a project rule?
13. Why is KSh 5,000 different from the number 5,000 in a generic quantity?
14. Why should an annotator not expand an abbreviation without instruction?
15. What validation check confirms that an offset pair selects the intended entity?
16. Why can two mentions with the same name not automatically be assumed to identify the same person?

## 17. Completion criteria

You complete this lesson when you can:

- Explain NER and distinguish it from entity linking.
- Apply a defined entity taxonomy.
- Select exact spans for single- and multiword entities.
- Calculate zero-based, half-open character offsets accurately.
- Explain the relationship between tokenisation and entity spans.
- Convert simple entity spans into BIO tags.
- Follow a defined policy for nested and overlapping spans.
- Identify ambiguous cases and escalate them appropriately.
- Validate structured entity annotations against the original text.

**Lesson deliverable:** a synthetic NER dataset containing entity mentions, labels, character offsets, BIO examples, a validation record and a short ambiguity log.

## 18. Looking ahead

In Lesson 05, we will study **Part-of-Speech Tagging and Grammatical Annotation**. We will examine how words function in context, distinguish nouns, verbs, adjectives and other grammatical categories, and understand why grammatical annotation depends on sentence context rather than isolated keywords.

## 19. Further reading

- [spaCy — Linguistic features](https://spacy.io/usage/linguistic-features): practical background on tokenisation, part-of-speech tags, dependencies and named entities.
- [spaCy — EntityRecognizer API](https://spacy.io/api/entityrecognizer): technical details about entity spans and entity recognition.
- [Hugging Face — Token classification](https://huggingface.co/tasks/token-classification): an overview of token-level tasks including NER.
- [Hugging Face Transformers — Token classification](https://huggingface.co/docs/transformers/tasks/token_classification): practical guidance on preparing and training token-classification models.
- [Universal Dependencies](https://universaldependencies.org/): a cross-linguistic framework for grammatical annotation, useful background for later lessons.
- [W3C Web Annotation Data Model](https://www.w3.org/TR/annotation-model/): a broader model for representing annotations and their targets.

These resources provide technical context. The approved project schema, annotation guidelines and platform conventions remain authoritative for any production task.
