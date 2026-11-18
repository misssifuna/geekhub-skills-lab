# Lesson 10: The Integrated Annotation Project — From Brief to Quality Review

**Programme:** GeekHub Skills Lab — Professional Data Annotation & AI Data Operations  
**Module:** 01 — Introduction to Data Annotation  
**Lesson:** 10  
**Level:** Foundational  
**Practice data:** Synthetic examples only

## 1. Purpose

This is the final lesson in Module 01. It brings together the knowledge and practical judgement developed across Lessons 1–9.

The programme's core practical output for this module is an **annotation brief and a labelled mini-dataset**. In this lesson, you will see how those artefacts fit into one small, controlled project.

You will work through the stages of defining a task, checking and preparing data, creating a schema and guidelines, annotating records, checking quality, documenting uncertainty and explaining how the resulting dataset could be used.

This is an integration lesson, not a test of how quickly you can label records. The aim is to demonstrate that you understand the whole workflow and can explain your decisions.

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Translate a project request into a clear annotation brief.
2. Define the annotation unit, task type, labels and output fields.
3. Identify basic data preparation and privacy requirements.
4. Apply annotation rules consistently to a small dataset.
5. Record evidence and handle unclear cases appropriately.
6. perform basic quality checks and document disagreements.
7. Describe how the resulting dataset could support an AI or non-AI use case.
8. Assemble a traceable mini-project suitable for a beginner portfolio.

## 3. The project scenario

A fictional online retailer receives customer messages through its support inbox. The retailer wants to understand the main reason customers contact support so that it can organise incoming requests and identify recurring service problems.

The project owner asks:

> “Can you review these customer messages and categorise them so we can understand what customers need help with?”

This request is not yet a complete annotation brief. It does not specify the labels, whether each message can receive more than one label, how to handle unclear messages, or what output is required.

Your job as an annotator or data operations assistant is not to guess those missing rules. You must turn the request into a defined task before annotation begins.

All messages in this lesson are fictional and created for learning.

## 4. Stage 1 — Write the annotation brief

An annotation brief explains what the project is trying to achieve and how the work will be carried out.

A useful brief answers the following questions:

| Element | Project decision |
|---|---|
| Project purpose | Understand the main reason for customer support messages. |
| Intended use | Organise support requests and analyse common contact reasons. |
| Source data | Synthetic customer-support messages for this exercise. |
| Annotation unit | One complete customer message per record. |
| Task type | Single-label text classification. |
| Annotator instruction | Assign the primary support intent using the approved schema. |
| Output | One structured annotation record per source message. |
| Uncertainty handling | Use UNCLEAR when the message does not provide enough information. |
| Quality process | Self-review and independent comparison against reference labels. |
| Data restrictions | Use only authorised data; do not upload confidential records to unapproved tools. |

### Why the brief matters

Without a brief, two annotators may interpret the same request differently. One may assign several labels to a message while another assigns only one. One may invent categories. Another may leave unclear messages blank.

A brief reduces these differences by making the task explicit.

## 5. Stage 2 — Define the annotation schema

For this project, use the following approved labels:

| Label | Definition | Example |
|---|---|---|
| PAYMENT_ISSUE | A problem or question about a charge, payment or payment status. | “I was charged twice.” |
| ORDER_STATUS | A request for information about an order's progress or status. | “Has my order shipped?” |
| DELIVERY_PROBLEM | A problem involving delivery, receipt, damage or a missing parcel. | “My parcel arrived broken.” |
| ACCOUNT_SUPPORT | Help with account access or account settings. | “I cannot reset my password.” |
| PRODUCT_INFORMATION | A question about product features, use or compatibility. | “Does this tablet support a stylus?” |
| OTHER | A message with a clear support purpose that does not fit the defined categories. | A general store-hours question, if in scope. |
| UNCLEAR | The available message does not provide enough information to determine the intent. | “It still isn't working.” |

### Annotation rules

1. Assign exactly one primary label to each message.
2. Use the label definitions, not isolated keyword matching.
3. Base the decision on the information present in the message.
4. Do not invent facts or assume missing context.
5. Use UNCLEAR when the message does not provide enough information to identify an intent.
6. Use OTHER only when the message has a discernible purpose that does not fit another label.
7. If a message contains multiple issues and no rule establishes which one takes priority, flag it for review rather than inventing a precedence rule.
8. Keep the original source message unchanged.

These rules are specific to this exercise. A real project may require a different schema or multi-label classification.

## 6. Stage 3 — Inspect and prepare the data

Before annotation, inspect the source records.

A small data inventory might include:

- Number of records received.
- Required fields and their formats.
- Missing or blank messages.
- Duplicate record IDs.
- Duplicate or repeated messages.
- Whether the records contain personal or confidential information.
- Whether the project has permission to use the data for this purpose.

For this synthetic exercise, the source data has two fields: `record_id` and `message`.

| Record ID | Message |
|---|---|
| GH-MINI-001 | “I was charged twice for the same order.” |
| GH-MINI-002 | “Can you tell me whether my order has shipped?” |
| GH-MINI-003 | “The parcel arrived with a broken screen.” |
| GH-MINI-004 | “I cannot access my account after resetting my password.” |
| GH-MINI-005 | “Does this laptop support an external monitor?” |
| GH-MINI-006 | “It still isn't working.” |
| GH-MINI-007 | “What time does your shop close?” |
| GH-MINI-008 | “My payment page says pending, but I completed the payment.” |
| GH-MINI-009 | “The parcel is late and I was charged twice.” |
| GH-MINI-010 | “Where is my order?” |

For this exercise, assume all ten records have unique IDs, are complete, and are authorised synthetic examples. In a real project, those assumptions must be verified rather than taken for granted.

## 7. Stage 4 — Annotate the records

Use the schema and guidelines to assign one primary label to each record.

### Worked decisions

**GH-MINI-001:** “I was charged twice for the same order.”

- Evidence: the customer reports two charges for one order.
- Rule: a problem involving a charge is PAYMENT_ISSUE.
- Label: `PAYMENT_ISSUE`.

**GH-MINI-006:** “It still isn't working.”

- Evidence: the message reports a failure but does not identify what is failing.
- Rule: use UNCLEAR when there is insufficient information to determine intent.
- Label: `UNCLEAR`.
- Review: if surrounding conversation context is required but unavailable, flag the record according to project procedure.

**GH-MINI-009:** “The parcel is late and I was charged twice.”

- Evidence: the message reports a delivery delay and a duplicate charge.
- Problem: the message contains two distinct issues.
- Rule: the exercise has no precedence rule for selecting one primary label when both are present.
- Action: flag for review. Do not silently choose one issue.

### Example output format

A structured annotation record could look like this:

```json
{
  "record_id": "GH-MINI-001",
  "primary_intent": "PAYMENT_ISSUE",
  "rationale": "The customer reports two charges for the same order.",
  "review_required": false,
  "schema_version": "1.0"
}
```

The field names are illustrative. Always follow the schema agreed for the project.

## 8. Stage 5 — Review and quality assurance

After annotation, check the output at two levels.

### Record-level review

For every record, ask:

- Does the record ID match the source?
- Is the label an approved value?
- Does the rationale point to evidence in the source?
- Was the single-label instruction followed?
- Was uncertainty or a review flag handled correctly?
- Are all required output fields present?

### Dataset-level review

Across the batch, ask:

- Are all ten source records represented?
- Are any IDs missing or duplicated?
- Are any labels outside the schema?
- Are required fields blank?
- Are unclear or multi-issue records handled consistently?
- Are there patterns that suggest a guideline needs clarification?

### Reference labels for the worked example

For this lesson, the following reference decisions are supplied for comparison:

| Record ID | Reference outcome | Reason |
|---|---|---|
| GH-MINI-001 | PAYMENT_ISSUE | Duplicate charge. |
| GH-MINI-002 | ORDER_STATUS | Asks whether the order has shipped. |
| GH-MINI-003 | DELIVERY_PROBLEM | Item arrived damaged. |
| GH-MINI-004 | ACCOUNT_SUPPORT | Cannot access account. |
| GH-MINI-005 | PRODUCT_INFORMATION | Asks about product compatibility. |
| GH-MINI-006 | UNCLEAR | The object and nature of the problem are not stated. |
| GH-MINI-007 | OTHER | Clear question about shop closing time, outside the other categories. |
| GH-MINI-008 | PAYMENT_ISSUE | Payment status remains pending after reported payment. |
| GH-MINI-009 | REVIEW_REQUIRED | Two issues; no primary-label precedence rule. |
| GH-MINI-010 | ORDER_STATUS | Asks where the order is. |

The reference outcomes are authoritative for this synthetic exercise only. GH-MINI-009 is deliberately not given a substantive label because the task rules do not resolve the competing issues.

### Disagreement and adjudication

If an annotator labels GH-MINI-009 as PAYMENT_ISSUE while another labels it DELIVERY_PROBLEM, do not simply count one person as correct and the other as wrong.

The reviewer should identify the missing precedence rule, preserve the original annotations, record the unresolved question and request an authorised decision. If the project owner approves a new rule, document its version and apply it consistently to affected records.

## 9. Stage 6 — Document the project

A professional annotation project should leave behind more than a spreadsheet of labels.

A compact project package should contain:

| Artefact | What it records |
|---|---|
| Annotation brief | Purpose, scope, unit, task and intended use. |
| Source inventory | What data was received and what checks were performed. |
| Schema and guidelines | Approved labels, definitions and decision rules. |
| Annotated dataset | Source IDs and completed annotation fields. |
| QA report | Completeness, errors, agreement and review findings. |
| Disagreement log | Cases requiring clarification or adjudication. |
| Version information | Schema and guideline versions used. |

This documentation makes the work understandable and reproducible. Another authorised person should be able to follow the decisions without relying on the original annotator's memory.

## 10. Stage 7 — Explain how the dataset could be used

The labelled mini-dataset could support a simple customer-support classification system.

For example:

1. The annotated records could be reviewed and expanded into a larger, representative dataset.
2. Approved examples could be used to train a supervised text-classification model.
3. Separate training, validation and test datasets could be prepared using an appropriate splitting strategy.
4. The model could be evaluated against reference labels.
5. Human reviewers could inspect errors and identify weaknesses in the data or guidelines.

The ten records in this lesson are far too few to train a reliable production model. They are a learning sample, not a production dataset.

The same annotations could also be used without machine learning, for example to organise a manual support dashboard or count common categories. Annotation is useful beyond AI.

## 11. Practical lab: your Module 01 mini-project

This is the main integration exercise for the module. You may read it now and return to complete it after reviewing the earlier lessons.

### Part A — Prepare the brief

Write a short annotation brief for the retailer scenario. Include:

- Project purpose.
- Intended use.
- Source and scope.
- Annotation unit.
- Task type.
- Output format.
- Uncertainty and escalation procedure.
- Quality review method.
- Data protection restrictions.

### Part B — Apply the schema

Annotate all ten records in Section 6.

For each record, provide:

- `record_id`
- `primary_intent` or an approved review outcome
- A concise evidence-based rationale
- `review_required`
- `schema_version`

Do not copy the reference table in Section 8 before making your own decisions. Try the task independently first, then compare your work with the reference outcomes.

### Part C — Perform quality checks

Create a small QA report showing:

1. Total source records.
2. Total records annotated.
3. Missing or duplicate IDs, if any.
4. Labels outside the approved schema, if any.
5. Records requiring review.
6. Any disagreement with the reference outcomes.
7. Corrective action or clarification needed.

For this exercise, distinguish a record correctly marked for review from an incorrectly assigned substantive label.

### Part D — Write a disagreement note

Write a short reviewer note for GH-MINI-009. Explain:

- The two issues present.
- Why the current single-label rules do not resolve the case.
- What decision is needed from the project owner.
- What should happen to similar records until the rule is clarified.

### Part E — Reflect on AI use

In one short paragraph, explain how this dataset might be used in an AI workflow and identify at least two risks that should be managed before doing so.

### Part F — Portfolio reflection

Write a short reflection answering:

1. Which part of the annotation workflow required the most judgement?
2. Which rule was most important for consistency?
3. What would you improve before scaling this project to 1,000 records?
4. What did you learn about the relationship between data annotation and AI?

## 12. Quality checklist

- [ ] I can explain the purpose and scope of the project.
- [ ] I defined the annotation unit and task type.
- [ ] I used a controlled label schema with clear definitions.
- [ ] I checked the source records before annotation.
- [ ] I preserved source IDs and original text.
- [ ] I based labels on evidence rather than assumptions.
- [ ] I used the uncertainty and review procedure correctly.
- [ ] I checked record-level and dataset-level quality.
- [ ] I documented disagreements rather than silently changing labels.
- [ ] I recorded schema and guideline versions.
- [ ] I explained a possible use of the dataset without overstating what ten records can achieve.
- [ ] I respected privacy, authorisation and data-handling requirements.

## 13. Knowledge check

Answer in your own words:

1. Why should a project request be converted into an annotation brief before work begins?
2. What is the difference between an annotation schema and annotation guidelines?
3. Why must the annotation unit be defined?
4. What is the difference between UNCLEAR and OTHER in this exercise?
5. Why should GH-MINI-009 be flagged rather than assigned an arbitrary label?
6. Give two examples of record-level QA checks.
7. Give two examples of dataset-level QA checks.
8. Why should a reviewer preserve original annotations during adjudication?
9. How could the mini-dataset be used without machine learning?
10. Why would ten records be insufficient for a reliable production classifier?

## 14. Module 01 completion criteria

You are ready to move on when you can:

- Explain the purpose and lifecycle of data annotation.
- Identify common data structures and formats.
- Describe basic data preparation and validation.
- Interpret and apply an annotation schema and guidelines.
- Design a task with a defined unit and output format.
- Make evidence-based decisions and handle uncertainty.
- Explain basic QA, agreement and adjudication.
- Describe how annotated data can support AI training and evaluation.
- Produce a documented annotation brief and labelled mini-dataset.

**Module 01 core deliverable:** an annotation brief and a labelled mini-dataset, supported by a basic QA report and a record of unresolved cases.

You do not need to complete every exercise before reading ahead. You may review all lessons first, then return to the practical work and assemble the module deliverable.

## 15. Looking ahead: Module 02

Module 02 is **Data Fundamentals and Preparation** in the programme curriculum map. It will deepen the practical data-handling skills introduced in this module, including data inventories, cleaning, validation, transformations, dataset structure and preparation decisions.

Module 01 has introduced the complete annotation workflow. The next module gives you a stronger foundation for working with real datasets before annotation begins.

## 16. Further reading

- [W3C Web Annotation Data Model](https://www.w3.org/TR/annotation-model/) — a standard model for representing annotations and their targets.
- [JSON Schema](https://json-schema.org/) — defining and validating structured JSON outputs.
- [Google Machine Learning Crash Course](https://developers.google.com/machine-learning/crash-course) — foundational machine-learning concepts.
- [NIST AI Risk Management Framework](https://www.nist.gov/itl/ai-risk-management-framework) — risk management and responsible AI.

These references provide additional context. The approved project brief, schema, guidelines and QA plan remain authoritative for a specific annotation project.
