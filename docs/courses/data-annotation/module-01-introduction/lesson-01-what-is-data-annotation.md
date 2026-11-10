# Module 01 · Lesson 01: What Is Data Annotation?

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** Introduction to Data Annotation  
**Lesson:** 01  
**Estimated study time:** 45–60 minutes  
**Prerequisites:** None

## 1. Learning objectives

By the end of this lesson, you should be able to:

1. Define data annotation in your own words.
2. Distinguish raw data, annotated data, metadata and labels.
3. Explain why organisations annotate data.
4. Identify common data types and annotation tasks.
5. Describe a basic annotation workflow.
6. Recognise why guidelines, consistency and quality control matter.

## 2. Start with a simple idea

Imagine that GeekHub receives 500 customer messages from a business. The messages include:

- “Your delivery arrived late.”
- “I love the new website.”
- “Please refund my payment.”
- “I cannot log in to my account.”

A computer can store these messages and search for words. But if the business wants to train or evaluate a system that recognises complaints, compliments, refund requests and technical problems, it needs examples labelled in a consistent way.

A human annotator reads each message and assigns a label according to an agreed set of rules.

| Raw message | Annotation |
|---|---|
| Your delivery arrived late. | Complaint |
| I love the new website. | Compliment |
| Please refund my payment. | Refund request |
| I cannot log in to my account. | Technical issue |

That act of adding meaningful, structured information to data is **data annotation**.

## 3. Definition

**Data annotation** is the process of attaching labels, tags, categories, boundaries, timestamps, descriptions or other structured information to raw data so that people or computer systems can interpret, organise, analyse or learn from it.

Annotation may be performed by humans, software, AI-assisted tools or a combination of these. Human review remains important, especially where the task is ambiguous, consequential or requires contextual judgement.

### Key vocabulary

- **Raw data:** original, not-yet-annotated material, such as a message, photograph or recording.
- **Label:** a category assigned to an item, such as “complaint”.
- **Tag:** a descriptive marker attached to data; depending on the schema, it may be broader or more flexible than a class label.
- **Annotation:** the complete added information and the act of adding it.
- **Dataset:** an organised collection of data records.
- **Schema:** the agreed structure, fields and permitted labels for annotation.
- **Annotation guideline:** instructions explaining how annotators should apply the schema.
- **Metadata:** information about a data item, such as source, date, format or annotator ID. Metadata is not necessarily a label.
- **Ground truth/reference label:** the target answer used for training or evaluation. In real projects it may be uncertain or subject to expert adjudication; it is not automatically infallible.

## 4. Why is data annotation important?

Many data-driven systems need examples that connect information to meaning.

### A. Machine learning

In supervised machine learning, a model is trained using examples paired with target labels. For example, emails labelled “spam” or “not spam” can help a classifier learn patterns associated with unwanted email.

### B. Search and information organisation

A document collection labelled by topic, date, language or document type can be easier to search and analyse.

### C. Customer service

Support messages annotated by intent and urgency can help teams route requests to the right department.

### D. Healthcare and scientific research

Qualified teams may annotate images, reports or observations for research and decision support. These tasks require domain expertise, strict privacy safeguards and appropriate validation. An annotator must not make clinical decisions outside their competence.

### E. Artificial intelligence

AI systems use annotated or human-evaluated examples in several stages: training, fine-tuning, safety testing, preference evaluation and performance measurement.

## 5. Common data types and annotation tasks

| Data type | Example task | Example annotation |
|---|---|---|
| Text | Sentiment classification | Positive / Neutral / Negative |
| Text | Named entity recognition | Person, organisation, location |
| Image | Image classification | Cat / Dog / Other |
| Image | Object detection | Bounding box around each car |
| Image | Segmentation | Pixel-level road boundary |
| Audio | Transcription | Words spoken in the recording |
| Audio | Speaker diarisation | Which speaker spoke when |
| Audio | Sound classification | Siren / applause / traffic |
| Video | Action recognition | Person running |
| Video | Object tracking | Same vehicle across frames |
| Structured data | Record classification | Valid / Invalid / Needs review |

We will study each modality in its own module. Do not assume one set of annotation rules works for all data types.

## 6. The basic annotation workflow

1. **Understand the objective.** What question should the annotated dataset help answer?
2. **Inspect the data.** Identify format, source, quality, scope and restrictions.
3. **Read the schema and guidelines.** Understand every permitted label and decision rule.
4. **Annotate.** Apply the rules to each item and record uncertainty where permitted.
5. **Review.** Check completeness, consistency and guideline compliance.
6. **Resolve disagreements.** Escalate unclear cases or use an agreed adjudication process.
7. **Export and document.** Preserve the schema version, dataset version and relevant quality notes.

A professional annotator does not simply guess what a record means. The annotator applies the task definition.

## 7. Worked example: classify customer feedback

Suppose the task is to classify each message into exactly one of these categories:

- COMPLAINT
- COMPLIMENT
- QUESTION
- REQUEST
- OTHER

Guidelines:

1. Use the main communicative purpose of the message.
2. A direct request for an action is REQUEST.
3. A message asking for information is QUESTION.
4. A statement expressing dissatisfaction is COMPLAINT.
5. A statement expressing praise is COMPLIMENT.
6. If no category fits, use OTHER.
7. If the message genuinely has multiple equally important intents, flag it for review rather than inventing a new label.

Examples:

| Message | Label | Reason |
|---|---|---|
| The app keeps crashing. | COMPLAINT | Reports a problem |
| Can you explain the subscription? | QUESTION | Seeks information |
| Please call me tomorrow. | REQUEST | Asks for an action |
| Your support team was excellent. | COMPLIMENT | Expresses praise |
| My reference number is 12345. | OTHER | No clear intent in isolation |

Notice the last example. A number alone does not tell us what the customer wants. Context may be missing. Good annotators recognise that limitation.

## 8. Practical lab: your first annotation task

Annotate the following fictional messages using the five-label schema above.

| ID | Message |
|---|---|
| GH001 | I have been waiting for my order for two weeks. |
| GH002 | Thank you for resolving my issue so quickly. |
| GH003 | What time does your office close? |
| GH004 | Kindly send me the invoice. |
| GH005 | My account reference is GH-9081. |
| GH006 | The website is excellent, but the payment page keeps failing. |

For each record, write:
- ID
- Label
- Short evidence-based reason
- Confidence: High / Medium / Low

**Important:** GH006 contains both praise and a complaint. Do not hide the ambiguity. Explain how you would apply the one-label rule and whether you would flag it for review.

### Learner submission template

| ID | Label | Reason | Confidence | Review needed? |
|---|---|---|---|---|
| GH001 |  |  |  |  |
| GH002 |  |  |  |  |
| GH003 |  |  |  |  |
| GH004 |  |  |  |  |
| GH005 |  |  |  |  |
| GH006 |  |  |  |  |

## 9. Knowledge check

Answer without looking back at the lesson if possible.

1. What is data annotation?
2. What is the difference between raw data and annotated data?
3. What is a schema?
4. Why should annotators follow the same guidelines?
5. Give two examples of image annotation tasks.
6. Why is it sometimes better to flag an item than guess?
7. Does annotation always require a human, or can tools assist?

## 10. Professional practice and ethics

- Annotate only data you are authorised to access.
- Do not copy real customer or personal information into practice exercises.
- Never fabricate labels to meet a productivity target.
- Do not treat an AI-generated label as correct without the required checks.
- Record uncertainty and escalate unclear examples.
- Respect source licences, consent and confidentiality.

## 11. Lesson completion criteria

A learner completes this lesson when they can define annotation, explain its purpose, distinguish the key vocabulary, classify the six practice records with defensible reasoning, and identify at least one ambiguous case.

**Next lesson:** Module 01 · Lesson 02 — The Annotation Lifecycle: From Raw Data to Quality-Checked Dataset.
