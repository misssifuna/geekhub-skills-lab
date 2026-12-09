# Module 03 · Lesson 01: Understanding Text Annotation Tasks and Text Structure

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 03 — Text Annotation and NLP  
**Lesson:** 01  
**Estimated study time:** 90–120 minutes  
**Prerequisites:** Module 01; Module 02, Lessons 01–06  
**Practice data:** Synthetic examples only

## 1. Purpose

We now move from preparing and operating annotation projects to annotating one of the most widely used forms of data: **text**.

Text annotation means adding structured information to text so that people and computer systems can interpret, organise, search, analyse or learn from it. The annotation might describe the topic of an entire document, the function of a sentence, or the meaning of a particular word or span.

The central idea is simple: **the annotation unit must match the question the task is trying to answer.**

If the task asks what a whole customer message is about, a document-level label may be appropriate. If it asks which sentence contains a complaint, sentence-level annotation is more useful. If it asks which words name people or places, token- or span-level annotation is needed.

This lesson establishes the foundations. Later lessons will develop specific tasks such as text classification, sentiment analysis, named entity recognition, relation extraction and more advanced NLP annotation.

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Explain what text annotation is and how it supports NLP and AI systems.
2. Distinguish documents, paragraphs, sentences, tokens and character spans.
3. Select an annotation unit that fits a task objective.
4. Distinguish document-level, sentence-level and token/span-level annotation.
5. Explain the difference between a label, an annotation, evidence and metadata.
6. Identify ambiguity, context dependence and boundary decisions in text.
7. Read a simple text annotation schema and apply it consistently.
8. Explain why annotation guidelines, stable IDs and provenance matter.
9. Recognise common text annotation errors.
10. Prepare a small, structured text annotation exercise.

## 3. What is text annotation?

Text annotation is the process of attaching labels, categories, spans, attributes or relationships to text according to a defined task and set of rules.

Examples include:

- Assigning a support ticket the category BILLING.
- Marking a sentence as expressing dissatisfaction.
- Highlighting a person's name in a paragraph.
- Identifying the organisation mentioned in a news report.
- Marking a sentence as a question, instruction or claim.
- Linking a product mention to a standard product identifier.

Text annotation is used in many applications:

| Application | Possible annotation task |
|---|---|
| Customer support | Classify incoming requests by issue |
| Search | Identify important terms and entities |
| Information extraction | Mark people, places, dates and organisations |
| Content moderation | Identify policy-relevant content |
| Market research | Categorise themes in customer feedback |
| Virtual assistants | Identify user intent and relevant entities |
| Machine learning | Create labelled examples for training and evaluation |

Text annotation is not simply highlighting interesting words. It is a controlled data-production activity. The task objective, unit of annotation, label definitions and output format must be clear enough that different annotators can apply them consistently.

## 4. Understand the structure of text

Before annotating text, understand what a piece of text can be divided into. These units are related, but they are not interchangeable.

| Unit | Meaning | Example |
|---|---|---|
| Document | A complete item being processed | One customer email |
| Paragraph | A group of related sentences | The opening paragraph of an email |
| Sentence | A grammatical or task-defined sentence | “My payment was deducted twice.” |
| Token | A unit produced by a tokenisation convention | A word or punctuation mark |
| Character | A single text character | The letter “p” |
| Span | A continuous range of text characters or tokens | “Nairobi office” |

### A worked text example

Consider this synthetic customer message:

> Hello, my name is Amina. I paid for the course yesterday, but the payment was deducted twice. Please help me get a refund.

We can look at it at different levels:

- **Document:** the entire message.
- **Paragraph:** the message may be stored as one paragraph.
- **Sentences:** greeting/identity, payment issue, request for help.
- **Tokens:** individual words and punctuation, according to the chosen tokenisation rules.
- **Spans:** “Amina”, “yesterday”, “deducted twice”, and “a refund”.

The same source text can support several annotation tasks. The correct choice depends on the question being asked.

### Important distinction: tokenisation is not annotation

Tokenisation divides text into units according to a convention. Annotation assigns meaning or labels to selected units.

For example, splitting “can't” into one token or two tokens is a tokenisation decision. Marking the phrase as expressing a negative sentiment is an annotation decision.

Different NLP tools may tokenise text differently. A project must state the tokenisation or span-boundary convention when exact offsets or token labels are required.

## 5. Three foundational levels of text annotation

For this course, begin with three broad levels.

### A. Document-level annotation

The annotation applies to the entire document or record.

Example task: assign one primary category to each support ticket.

| Record ID | Text | Document label |
|---|---|---|
| T-001 | “I was charged twice for my subscription.” | BILLING |
| T-002 | “The application closes whenever I sign in.” | TECHNICAL |
| T-003 | “Please tell me when my parcel will arrive.” | DELIVERY |

The unit is the whole record. The label describes the record according to the task's definition.

Document-level annotation is useful when:
- One overall category is sufficient.
- The downstream system routes or groups complete records.
- The task does not require identifying the exact words that support the label.

A document can contain more than one topic. The task must specify whether annotators choose one primary label, multiple labels, or a separate label for each issue.

### B. Sentence-level annotation

The annotation applies to an individual sentence.

Example task: identify which sentences contain a request for action.

| Sentence ID | Sentence | Label |
|---|---|---|
| S-001 | “My account was charged twice.” | PROBLEM |
| S-002 | “Please reverse the extra charge.” | ACTION_REQUEST |
| S-003 | “Thank you for your help.” | COURTESY |

Sentence-level annotation is useful when:
- A document contains several functions or topics.
- The task needs to locate specific statements.
- Each sentence can be assessed separately under the guideline.

A sentence may depend on surrounding context. For example, “That is unacceptable” may express dissatisfaction, but the reason may appear in the preceding sentence. Guidelines should explain when annotators may use surrounding context.

### C. Token- or span-level annotation

The annotation applies to a word, token or continuous text span.

Example task: identify named entities in a message.

| Text span | Label |
|---|---|
| Amina | PERSON |
| Nairobi | LOCATION |
| 12 December 2026 | DATE |

A span-level annotation identifies the exact text boundaries as well as the label. In many tasks, the original text must remain unchanged and the annotation points to the relevant characters or tokens.

Span-level annotation is useful when:
- The system needs to extract specific information.
- Exact names, dates, locations or other expressions matter.
- The downstream application needs to highlight or link parts of the text.

The boundary is part of the annotation. If the source says “Nairobi County office”, should the LOCATION span include only “Nairobi County” or the full phrase? The project's entity definition and boundary rules must answer that question.

## 6. Match the annotation unit to the task objective

Choosing the wrong unit creates data that may be internally consistent but unsuitable for the intended use.

| Task question | Suitable starting unit | Example output |
|---|---|---|
| What is this ticket mainly about? | Document | BILLING |
| Which sentence asks for a refund? | Sentence | ACTION_REQUEST |
| Which words identify a person? | Token/span | Amina → PERSON |
| What does the user want the assistant to do? | Document or sentence, depending on task design | REQUEST_REFUND |
| Which date is mentioned? | Token/span | 12 December 2026 → DATE |

Use this decision sequence:

1. State the question the annotation must answer.
2. Identify the smallest unit that can answer it reliably.
3. Decide whether context from neighbouring text is permitted.
4. Define the labels and boundaries.
5. Specify how multiple valid labels are handled.
6. Define the output fields and validation rules.
7. Test the rules on examples that are easy, difficult and ambiguous.

Do not choose token-level annotation merely because a tool supports highlighting. Do not choose document-level annotation merely because it is easier. Choose the unit that serves the task.

## 7. Labels, annotations, evidence and metadata

These terms are related but mean different things.

- **Label:** the category or value assigned, such as BILLING or PERSON.
- **Annotation:** the structured record of the decision, often including the target text, label and location.
- **Evidence:** the source text or reasoning rule that supports the decision, where the task requires it.
- **Metadata:** information about the record or annotation process, such as record ID, annotator ID, guideline version and timestamp.

A simple document-level annotation might look like this:

```json
{
  "record_id": "T-001",
  "text": "I was charged twice for my subscription.",
  "label": "BILLING",
  "guideline_version": "1.0.0"
}
```

A span-level annotation might look like this:

```json
{
  "record_id": "T-004",
  "text": "Amina works in Nairobi.",
  "annotations": [
    {
      "start": 0,
      "end": 5,
      "text": "Amina",
      "label": "PERSON"
    },
    {
      "start": 15,
      "end": 22,
      "text": "Nairobi",
      "label": "LOCATION"
    }
  ],
  "guideline_version": "1.0.0"
}
```

In this example, offsets use a zero-based, half-open character convention: the start position is included and the end position is excluded. Projects must explicitly define their offset convention and text normalisation rules. Do not assume every platform or export uses the same convention.

## 8. Text annotation depends on context

Words and sentences do not always have a single meaning outside their context.

Consider:

- “The service is sick!” — could be praise in informal language.
- “I am not unhappy with the service.” — contains a negation and a nuanced sentiment.
- “Great, another delay.” — may be sarcastic rather than positive.
- “It stopped working.” — the meaning of “it” depends on earlier context.

A responsible annotator should:

1. Read enough context to understand the task.
2. Apply the project's definition, not personal preference.
3. Avoid inferring facts that the text does not support.
4. Use an approved uncertainty or escalation option when the evidence is insufficient.
5. Keep the original text unchanged unless the task explicitly includes transcription correction or normalisation.

### Ambiguity is a design issue as well as an annotator issue

If several careful annotators repeatedly disagree, investigate whether:
- A label is too broad.
- Two labels overlap.
- The guideline lacks an example.
- The task objective is unclear.
- The permitted context is undefined.
- The boundary convention is inconsistent.

This connects directly to Module 02's work on schemas, guidelines, QA and adjudication.

## 9. A first text annotation schema

A schema defines what can be recorded and how. Here is a small fictional schema for document-level support-ticket classification.

| Field | Type | Required? | Rule |
|---|---|---|---|
| record_id | String | Yes | Stable unique source identifier |
| text | String | Yes | Original message text |
| label | Enum | Yes | One approved primary category |
| annotator_id | String | Yes | Approved annotator identifier |
| guideline_version | String | Yes | Version used for the decision |
| uncertainty | Boolean | Yes | True only when the task's uncertainty rule applies |
| comment | String | No | Brief explanation when required by workflow |

Approved labels:
- BILLING
- DELIVERY
- TECHNICAL
- ACCOUNT
- OTHER

A schema is not a substitute for a guideline. The schema tells us which values and fields are allowed; the guideline explains how to decide which value is correct.

### Example guideline rule

**Rule:** Choose the primary category that best represents the main issue the customer wants resolved.

**Example:** “My payment went through, but I cannot access the course.”

This example may involve billing and account access. If the task is about the main issue preventing the customer from using the service, the guideline must explain how to choose between BILLING and ACCOUNT/TECHNICAL. Do not invent a tie-break rule during annotation. Ask the project owner to clarify and version the rule.

## 10. Common text annotation errors

| Error | Example | Prevention |
|---|---|---|
| Wrong annotation unit | Label an entire email when each sentence must be labelled | Read the task objective and unit definition |
| Label drift | Use ACCOUNT for cases defined as TECHNICAL | Follow the label definitions and examples |
| Over-interpretation | Infer anger from a short neutral message | Annotate only what the task permits |
| Missing context | Label “That failed again” without reading relevant context | Apply the context window rule |
| Inconsistent boundaries | Include “the” in one entity span but not another | Follow span-boundary conventions |
| Text alteration | Correct spelling in the source without permission | Preserve original text |
| Invalid label | Submit a label not in the approved taxonomy | Validate against the schema |
| Missing provenance | Omit guideline version | Capture required metadata |
| Guessing | Force a label when evidence is insufficient | Use uncertainty or escalation rules |

## 11. Worked example: Northstar text task

Northstar Support wants to route incoming customer messages to the correct team.

**Task objective:** assign one primary category to each complete message.

**Annotation unit:** one document/message.

**Allowed labels:** BILLING, DELIVERY, TECHNICAL, ACCOUNT, OTHER.

**Decision rule:** choose the main issue the customer wants resolved. Use OTHER only when none of the defined categories applies. If the message cannot be classified using the available evidence, follow the project's uncertainty procedure.

Synthetic records:

| Record ID | Message | Suggested label | Why |
|---|---|---|---|
| NS-101 | “I was charged twice for one order.” | BILLING | Duplicate charge is the central issue |
| NS-102 | “My parcel has not arrived.” | DELIVERY | The customer asks about a missing delivery |
| NS-103 | “The app freezes when I open my profile.” | TECHNICAL | Application malfunction |
| NS-104 | “I cannot reset my password.” | ACCOUNT | Account access problem |
| NS-105 | “Thank you for resolving my issue.” | OTHER | No current issue in the message |

Notice that the label is not chosen by spotting a single keyword. “Payment”, for example, may appear in a message about account access, a refund, or a technical checkout failure. Read the message and apply the decision rule.

### What if a message contains two issues?

“Your app charged me twice, and now I cannot log in.”

The task asks for one primary label, but the message contains at least two issues. The correct decision depends on the approved priority rule. If the guideline does not specify how to handle multiple issues, flag the ambiguity rather than making up a rule.

## 12. Practical lab — Build a text annotation mini-dataset

Use only the synthetic messages below. Do not use real customer records or personal information.

**Task A — Identify the annotation unit**

For each question, state whether document-level, sentence-level or token/span-level annotation is most suitable:

1. Which support team should receive this complete message?
2. Which sentence contains the refund request?
3. Which words identify the date of a scheduled appointment?
4. Which sentences express a complaint?

**Task B — Apply document-level labels**

Use the Northstar labels: BILLING, DELIVERY, TECHNICAL, ACCOUNT, OTHER.

| ID | Synthetic message |
|---|---|
| LAB-001 | “My card was charged, but the order page says payment failed.” |
| LAB-002 | “The tracking page has not updated for five days.” |
| LAB-003 | “I keep getting an error when I upload my profile photo.” |
| LAB-004 | “Please help me change the email address on my account.” |
| LAB-005 | “The support team solved the issue. Thank you.” |
| LAB-006 | “I paid for the course but the lessons are still locked.” |
| LAB-007 | “My parcel arrived at the wrong address.” |
| LAB-008 | “I cannot receive the password reset code.” |

For each record, provide:
- Record ID.
- One primary label.
- A short evidence-based explanation.
- Whether the case is straightforward or needs clarification under the current rules.

**Task C — Identify sentence-level units**

Annotate the function of each sentence using these temporary labels:
- PROBLEM
- ACTION_REQUEST
- CONTEXT
- COURTESY

Text: “I paid yesterday. The course is still locked. Please activate my access. Thank you.”

Create one row per sentence and assign one label.

**Task D — Identify spans**

In the sentence below, identify the exact spans for PERSON, LOCATION and DATE.

“Amina will visit the Nairobi office on 12 December 2026.”

Record the exact text and character start/end offsets using zero-based, half-open indexing. Check your offsets carefully.

**Task E — Reflection**

Answer:
1. Which examples were ambiguous?
2. What additional guideline rule would resolve each ambiguity?
3. What could go wrong if two annotators used different annotation units?
4. Why should the original text be preserved?

## 13. Quality checklist

Before submitting a text annotation batch, check:

- [ ] The task objective is clear.
- [ ] The annotation unit matches the objective.
- [ ] The correct source text and record ID are used.
- [ ] The current schema and guideline versions are known.
- [ ] Only approved labels have been used.
- [ ] Label definitions and decision rules have been followed.
- [ ] Context has been considered only as permitted.
- [ ] Original text has not been silently altered.
- [ ] Span boundaries and offset conventions are correct where applicable.
- [ ] Ambiguous cases have been flagged or escalated.
- [ ] Required metadata is present.
- [ ] No private or unauthorised data has entered the exercise.

## 14. Knowledge check

1. What is text annotation?
2. Explain the difference between a document, sentence, token and span.
3. Give one example of a document-level annotation task.
4. When is sentence-level annotation more useful than document-level annotation?
5. What additional information does a span-level annotation need?
6. Explain why tokenisation and annotation are different operations.
7. What is the difference between a label and an annotation?
8. Why can context change the interpretation of a sentence?
9. What should an annotator do when two labels appear equally plausible but the guideline gives no tie-break rule?
10. Why must a project define its character-offset convention?
11. How does a schema differ from an annotation guideline?
12. Why is preserving the original text important?

## 15. Completion criteria

You complete this lesson when you can explain the main text units; distinguish document-, sentence- and token/span-level annotation; select an appropriate unit for a task objective; apply a simple label schema; identify ambiguity and boundary issues; and explain the role of guidelines, metadata and validation.

**Lesson deliverable:** a completed text annotation mini-dataset containing document-level labels, sentence-level labels, span annotations and a short ambiguity/reflection log.

## 16. Looking ahead

In Lesson 02, we will focus on **text classification**: how to design and apply categories to documents and sentences, including single-label and multi-label classification, decision rules, edge cases and consistency checks.

## 17. Further reading

- [spaCy — Linguistic Features](https://spacy.io/usage/linguistic-features): an introduction to tokens, sentences, entities and linguistic annotations.
- [Hugging Face NLP Course](https://huggingface.co/learn/nlp-course/chapter1/1): foundational concepts and practical NLP workflows.
- [W3C Web Annotation Data Model](https://www.w3.org/TR/annotation-model/): a standard model for representing annotations and their targets.
- [Unicode Standard Annex #29 — Unicode Text Segmentation](https://www.unicode.org/reports/tr29/): background on text segmentation and boundaries.

These resources provide technical context. For production annotation, always follow the task's approved schema, guideline and platform conventions.
