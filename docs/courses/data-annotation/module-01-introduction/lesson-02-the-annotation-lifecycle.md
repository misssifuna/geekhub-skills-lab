# Module 01 · Lesson 02: The Annotation Lifecycle

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** Introduction to Data Annotation  
**Lesson:** 02  
**Estimated study time:** 60–75 minutes  
**Prerequisites:** Lesson 01 — What Is Data Annotation?

## 1. Learning objectives

By the end of this lesson, you should be able to:

1. Describe the major stages of a professional annotation project.
2. Distinguish data preparation from annotation.
3. Explain why annotation briefs, schemas and guidelines are necessary.
4. Describe the purpose of a pilot.
5. Explain quality assurance and adjudication.
6. Identify the records and documentation that accompany a professional dataset delivery.

## 2. What is an annotation lifecycle?

Data annotation is not simply adding labels to data. It is a controlled process that turns raw information into consistent, useful, quality-checked data.

Imagine GeekHub is hired by an online retailer to organise 2,000 customer-support messages. The retailer wants to explore an AI system that can identify complaints, questions, compliments and requests.

A professional project does not begin by asking annotators to label all 2,000 messages immediately. It follows a defined workflow, with checks and documented decisions.

## 3. The eight stages

1. **Define the task.** Agree on the business problem, intended use, scope and success criteria.
2. **Check data and permissions.** Confirm the source, authorisation, privacy requirements and permitted use.
3. **Prepare the dataset.** Inspect, organise, clean and assign unique IDs to records.
4. **Create the schema and guidelines.** Define labels, fields, decision rules, examples and uncertainty handling.
5. **Run a pilot.** Annotate a small sample, identify confusing rules and improve the guidelines.
6. **Annotate the full dataset.** Apply the approved guidelines and record decisions consistently.
7. **Perform quality assurance and adjudication.** Review work, measure errors, resolve disagreements and correct issues.
8. **Package and deliver.** Export the dataset, document limitations and preserve version history.

The lifecycle is not always strictly linear. If quality checks reveal a confusing instruction, the project may return to the schema or pilot stage. That is a normal part of responsible data work.

## 4. Understanding each stage

### Stage 1 — Define the task

Before touching the data, ask:

- What problem are we solving?
- What will the annotated data be used for?
- What exactly counts as one record?
- Which labels are required?
- What does a successful annotation look like?
- Who will use or review the finished dataset?

For our retailer, the task could be:

> Assign one primary intent label to each customer-support message so the retailer can analyse incoming requests and explore automated routing.

The phrase **one primary intent** matters. It prevents annotators from independently inventing different interpretations of the task.

**Output:** An annotation brief.

### Stage 2 — Check data and permissions

A project can have excellent labels and still be professionally unacceptable if the data was obtained or used improperly.

Check:

- Is the client authorised to provide the data?
- Are there names, phone numbers, email addresses or account details?
- Does the project require redaction or anonymisation?
- Who is allowed to access the data?
- Which tools are approved for processing it?
- How long may the data be retained?

For practice, use fictional or properly licensed datasets. Never paste confidential client records into an unapproved AI tool.

**Output:** A data-access and handling decision.

### Stage 3 — Prepare the dataset

Raw data may arrive in spreadsheets, CSV files, JSON exports, documents, image folders or audio recordings.

Preparation may include:

- Checking whether files open correctly.
- Identifying duplicate, missing or corrupted records.
- Standardising formats where appropriate.
- Assigning unique record IDs.
- Separating source data from annotation fields.
- Recording the dataset version and source.

**Cleaning is not annotation.** Cleaning prepares the data; annotation adds task-specific meaning.

Example:

| Record ID | Original message | Preparation observation |
|---|---|---|
| GH101 | My order has not arrived. | Complete |
| GH102 | Thank you for the help. | Complete |
| GH103 | [empty] | Empty record — review |
| GH104 | My order has not arrived. | Possible duplicate |

Do not silently delete or rewrite records. Apply the project's documented rules and retain an audit trail.

**Output:** A prepared dataset and a preparation log.

### Stage 4 — Create the schema and guidelines

The **schema** defines the structure of the annotation. The **guidelines** explain how to use that structure.

For our retailer:

| Field | Type | Permitted values |
|---|---|---|
| record_id | Text | Unique identifier |
| message | Text | Original message |
| primary_intent | Category | COMPLAINT, COMPLIMENT, QUESTION, REQUEST, OTHER |
| confidence | Category | HIGH, MEDIUM, LOW |
| review_required | Boolean | TRUE, FALSE |
| annotator_id | Text | Approved annotator identifier |

The schema tells us what fields exist. The guidelines tell us how to make decisions.

For example:

- “Please refund my money” → REQUEST.
- “Why has my refund not arrived?” → apply the agreed primary-intent rule; it may be a QUESTION or COMPLAINT depending on the wording and project definition.
- “I love the service, but your app is broken” → apply the agreed primary-intent rule and flag it if necessary.

If two trained annotators interpret the same rule differently, the guideline may need improvement.

**Output:** A documented, versioned schema and annotation guideline.

### Stage 5 — Run a pilot

A pilot is a small trial before full production.

Suppose the retailer supplies 2,000 messages. The project lead selects a representative sample of 50 messages for the pilot.

The team checks:

- Are the labels understandable?
- Are the rules specific enough?
- Are some records impossible to classify?
- Are annotators interpreting examples consistently?
- Are important categories missing?

A pilot is not just a speed test. Its main purpose is to expose problems before they affect the entire dataset.

If complaints and questions overlap frequently, clarify the decision rules before proceeding.

**Output:** A pilot report and revised guidelines, if needed.

### Stage 6 — Annotate the full dataset

Once the pilot has been reviewed and the rules approved, annotators process the remaining records.

A professional workflow includes:

1. Read the entire record.
2. Apply the documented rules.
3. Select a permitted label.
4. Record confidence if required.
5. Flag uncertain or exceptional cases.
6. Save the annotation.
7. Avoid changing the original source data.

Annotation platforms, spreadsheets and AI-assisted tools can help. Tools may suggest labels, but the project rules and required human review still govern the final decision.

### Stage 7 — Quality assurance and adjudication

Quality assurance (QA) checks whether the annotation meets the required standard.

Common checks include:

- **Completeness:** Are required fields filled?
- **Validity:** Are labels permitted by the schema?
- **Consistency:** Are similar records treated similarly?
- **Accuracy:** Do labels agree with an accepted reference or expert decision?
- **Traceability:** Can the team identify who annotated and reviewed a record?

**Adjudication** is the process of resolving disagreements. A designated reviewer examines disputed records, applies the agreed rules and records the final decision.

| Record | Annotator A | Annotator B | Reviewer decision |
|---|---|---|---|
| GH201 | COMPLAINT | QUESTION | Pending review |
| GH202 | COMPLIMENT | COMPLIMENT | Agreed |
| GH203 | REQUEST | REQUEST | Agreed |

Do not assume that the majority is automatically correct. The reviewer must use the task guidelines and evidence.

### Stage 8 — Package and deliver

A professional delivery may contain:

- The annotated dataset.
- The schema and annotation guidelines.
- A dataset preparation log.
- A quality assurance report.
- An unresolved-issues or limitations note.
- Version information and delivery date.

The client should not receive a spreadsheet full of labels without knowing what those labels mean or how they were produced.

## 5. How do we measure annotation quality?

### Accuracy

Accuracy measures how many annotations match an accepted reference answer.

\[
\text{Accuracy}=\frac{\text{Correct annotations}}{\text{Total annotations}}\times100
\]

If 90 out of 100 reviewed annotations are correct, accuracy is 90%.

### Completeness

Completeness checks whether all required records and fields have been handled. A dataset can have high accuracy on the records that were labelled but still be incomplete because many records were skipped.

### Inter-annotator agreement

This measures how often two or more annotators assign the same labels to the same items.

Suppose two annotators independently label 100 messages and agree on 85. Their simple observed agreement is 85%.

Agreement is useful, but it is not the same as accuracy. Two annotators can agree and both be wrong. More advanced measures, such as Cohen's kappa, account for agreement that could occur by chance. We will study these measures in the quality assurance module.

## 6. Worked example: a miniature project

**Project brief:** Assign one primary intent label to each message.

**Approved labels:** COMPLAINT, COMPLIMENT, QUESTION, REQUEST, OTHER.

| ID | Message | Proposed label | Confidence | Review |
|---|---|---|---|---|
| GH301 | My parcel arrived damaged. | COMPLAINT | High | No |
| GH302 | Your team was very helpful. | COMPLIMENT | High | No |
| GH303 | When will my parcel arrive? | QUESTION | High | No |
| GH304 | Please change my delivery address. | REQUEST | High | No |
| GH305 | The service is great, but my parcel is late. | COMPLAINT | Medium | Yes |

GH305 contains both praise and dissatisfaction. The proposed primary label is COMPLAINT, but the record should be reviewed against the project's primary-intent rule. The confidence and review flag make uncertainty visible instead of hiding it.

A good annotation is not merely a label. It is a label produced under an agreed rule, with uncertainty and review needs handled transparently.

## 7. Practical lab — Build your own annotation workflow

You are a junior data annotator at GeekHub. A fictional online shop has supplied six messages for a pilot.

| ID | Message |
|---|---|
| GH401 | I paid yesterday, but I have not received a receipt. |
| GH402 | Excellent customer service. Thank you! |
| GH403 | Can I pay using M-Pesa? |
| GH404 | Kindly update my delivery location. |
| GH405 | The checkout page keeps rejecting my payment. |
| GH406 | I like the website, although it is difficult to navigate. |

### Part A — Annotate the records

Use the five-label schema. For each message, provide a label, evidence-based reason, confidence and review decision.

| ID | Label | Reason | Confidence | Review needed? |
|---|---|---|---|---|
| GH401 |  |  |  |  |
| GH402 |  |  |  |  |
| GH403 |  |  |  |  |
| GH404 |  |  |  |  |
| GH405 |  |  |  |  |
| GH406 |  |  |  |  |

### Part B — Document the lifecycle

Write a short project note answering:

1. What is the purpose of this annotation project?
2. What checks would you perform before accepting the data?
3. What would you do if you found duplicate messages?
4. Why should we pilot the guidelines before labelling thousands of messages?
5. What would you do if two annotators disagreed about GH406?
6. What documents would you deliver with the finished dataset?

## 8. Quality checklist

- [ ] I understand the project objective.
- [ ] I used only the approved labels.
- [ ] I did not alter the original messages.
- [ ] I recorded a reason for each decision.
- [ ] I flagged ambiguous records rather than guessing.
- [ ] I considered data quality and permission checks.
- [ ] I can explain the purpose of a pilot and a QA review.
- [ ] I know what should accompany the final dataset.

## 9. Knowledge check

1. Why is data preparation a separate stage from annotation?
2. What is the purpose of a pilot?
3. What is the difference between a schema and annotation guidelines?
4. Can two annotators agree and still be wrong? Explain.
5. What is adjudication?
6. Name four things that should accompany a professional dataset delivery.
7. Why should uncertainty be recorded?

## 10. Key terms

| Term | Meaning |
|---|---|
| Annotation brief | Description of the task and its objectives |
| Data preparation | Organising and checking source data before annotation |
| Schema | Structure and permitted annotation fields or labels |
| Pilot | Small trial used to test the process |
| QA | Quality assurance; checking annotation quality |
| Adjudication | Resolving annotation disagreements |
| Audit trail | Record of actions, decisions and changes |
| Dataset version | Identifiable release of a dataset at a particular point in time |

## 11. Assignment and completion criteria

Submit two artefacts:

1. **Annotated pilot:** Six labelled records with reasons, confidence and review flags.
2. **Lifecycle note:** Answers to the six project workflow questions.

You complete this lesson when you can describe the eight lifecycle stages in order, distinguish preparation from annotation, explain the purpose of a pilot, and describe how a disagreement reaches a documented resolution.

**Next lesson:** Module 01 · Lesson 03 — Data Fundamentals: Types, Formats, Records, Fields and Metadata.
