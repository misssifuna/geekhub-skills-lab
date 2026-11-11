# Lesson 5: Annotation Schemas and Guidelines — Defining Labels, Rules and Edge Cases

**Programme:** GeekHub Skills Lab — Professional Data Annotation & AI Data Operations  
**Module:** 01 — Introduction to Data Annotation  
**Lesson:** 05  
**Level:** Foundational  
**Practice data:** Synthetic examples only

## 1. Purpose

A dataset is only useful when its labels mean something consistent. This lesson teaches you to turn an annotation task into a clear schema and a practical set of guidelines. You will define labels, write decision rules, handle edge cases, and document changes so that different annotators can produce comparable results.

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Explain the difference between an annotation schema and annotation guidelines.
2. Define labels with clear names, meanings and boundaries.
3. Write inclusion, exclusion and precedence rules.
4. Distinguish a genuinely ambiguous example from an example that is merely difficult.
5. Use an uncertainty or escalation process without inventing labels.
6. Version and test a schema before applying it to a full dataset.

## 3. Core concepts

### 3.1 What is an annotation schema?

An **annotation schema** is the formal structure that specifies what information annotators must record and the allowed values or labels. It answers questions such as:

- What are we labelling?
- Which labels are allowed?
- Can an item receive one label or several?
- Which fields are required?
- What values are valid for each field?

A schema may define categories, entity types, relationships, attributes, confidence fields, review flags and metadata.

### 3.2 What are annotation guidelines?

**Annotation guidelines** explain how to apply the schema. They translate the task into operational instructions. They should explain:

- The purpose and scope of the task.
- Definitions of every label.
- Inclusion and exclusion criteria.
- Decision rules and label precedence.
- How to treat missing, unclear or conflicting evidence.
- Examples and counterexamples.
- When to mark an item for review or escalate it.

A schema tells you which labels exist; guidelines tell you when and how to use them.

### 3.3 Schema versus guidelines

| Schema | Guidelines |
|---|---|
| Defines the permitted structure and values | Explains how to make decisions |
| Lists labels and fields | Defines label boundaries |
| Can specify data types and constraints | Gives examples, counterexamples and edge-case rules |
| Helps validate output format | Helps improve consistency of human judgement |

Both are necessary. A well-designed schema with vague guidelines still produces inconsistent annotations. Clear guidelines cannot rescue a schema that lacks a label or field needed by the task.

## 4. Anatomy of a useful label

Each label should have:

1. **Stable label ID:** a machine-friendly identifier, such as `DELIVERY_DELAY`.
2. **Display name:** a readable name, such as “Delivery delay”.
3. **Definition:** what the label means.
4. **Inclusion criteria:** evidence that qualifies.
5. **Exclusion criteria:** similar cases that do not qualify.
6. **Examples:** representative positive examples.
7. **Counterexamples:** examples that look similar but should receive another label.
8. **Precedence rule:** what to do if more than one label appears relevant.
9. **Notes:** limitations or known edge cases.

Avoid labels that overlap without an explicit rule. Avoid definitions such as “general complaint” unless the task gives that phrase a precise meaning.

## 5. Worked example: customer message intent

### 5.1 Task brief

Classify each synthetic customer message by its **primary intent**. Assign exactly one primary intent label. Do not infer facts that the customer did not state.

### 5.2 Schema

| Label ID | Display name | Definition |
|---|---|---|
| ORDER_STATUS | Order status | Customer asks where an order is or requests an update about its progress |
| DELIVERY_PROBLEM | Delivery problem | Customer reports a late, failed, missing or incorrectly delivered parcel |
| PAYMENT_ISSUE | Payment issue | Customer reports a failed, duplicate, missing or incorrect payment |
| PRODUCT_INFORMATION | Product information | Customer asks about product features, availability or suitability |
| ACCOUNT_SUPPORT | Account support | Customer needs help accessing or managing an account |
| OTHER | Other | Message has a clear intent that does not fit the defined labels |
| UNCLEAR | Unclear | Available message content is insufficient to determine the intent |

### 5.3 Operational rules

- Label the customer's expressed request or problem, not the emotion or tone.
- Use the most specific matching label.
- A question asking where a parcel is maps to ORDER_STATUS if it only requests an update.
- A report that a parcel is late, missing or delivered to the wrong place maps to DELIVERY_PROBLEM.
- If a message reports a payment failure, use PAYMENT_ISSUE even if it also expresses frustration.
- Use OTHER only when the intent is understandable but outside the listed categories.
- Use UNCLEAR only when the message does not provide enough information to determine intent.
- Do not use UNCLEAR merely because the message is unusual or difficult.
- If two intents are equally important and the task requires one label, follow the precedence rule in the task brief or flag for review. Do not silently choose one.

### 5.4 Example decisions

| Message | Label | Reason |
|---|---|---|
| “Can you tell me where my order is?” | ORDER_STATUS | Requests an order update |
| “My parcel was delivered to the wrong house.” | DELIVERY_PROBLEM | Reports incorrect delivery |
| “The card payment failed twice.” | PAYMENT_ISSUE | Reports payment failure |
| “Does this laptop support a second monitor?” | PRODUCT_INFORMATION | Asks about a product feature |
| “I cannot sign in to my account.” | ACCOUNT_SUPPORT | Requests account access help |
| “Your service is terrible.” | UNCLEAR | Negative sentiment is present, but no specific intent is stated under this schema |

The last example is deliberately conservative. If the project includes a sentiment task, sentiment should be captured in a separate field. Do not confuse sentiment with intent.

## 6. Single-label and multi-label tasks

A **single-label task** permits one label for each item. It is useful when the task requires one primary category.

A **multi-label task** permits multiple labels when several independent categories genuinely apply. For example, a message may contain both a delivery problem and a payment issue.

Do not switch between single-label and multi-label behaviour informally. The task brief must state which approach applies. If a single-label task requires a primary label, guidelines must explain how to choose it.

## 7. Edge cases and decision rules

An **edge case** is an example near the boundary between two or more possible decisions. Edge cases reveal weaknesses in a schema or guideline.

Common types include:

- **Overlapping labels:** one example appears to match two definitions.
- **Insufficient context:** the message lacks the information needed to decide.
- **Mixed intent:** one item contains multiple requests or problems.
- **Negation:** “I did not receive a refund” must not be read as “I received a refund”.
- **Sarcasm or figurative language:** literal words may not express the intended meaning.
- **Typos and informal language:** spelling errors should not automatically make an item unclear.
- **Out-of-scope content:** the message is understandable but outside the task.
- **Conflicting evidence:** different parts of the item appear to point to different labels.

### Edge-case handling procedure

1. Re-read the task brief and the exact source item.
2. Identify the relevant evidence; do not add assumptions.
3. Apply the label definitions and precedence rules.
4. If the schema provides a valid uncertainty or review option, use it as instructed.
5. If no rule resolves the case, flag it and ask the designated reviewer or adjudicator.
6. Record the decision and rationale so the guideline can be improved.
7. Apply any approved rule consistently to affected items.

An annotator must not create a new label independently. Schema changes require an authorised review and a version update.

## 8. Worked edge-case decisions

| Message | Issue | Recommended handling |
|---|---|---|
| “Where is my parcel? It was due yesterday.” | Status request plus lateness | DELIVERY_PROBLEM if the rule treats an explicitly late parcel as a problem; document this precedence |
| “I paid, but the order still says unpaid.” | Payment and order status conflict | PAYMENT_ISSUE if payment discrepancy is the primary reported problem; flag if the project has no precedence rule |
| “Great, another week with no delivery.” | Sarcasm and delivery delay | DELIVERY_PROBLEM; use the stated delivery evidence, not literal positive wording |
| “Help.” | Insufficient context | UNCLEAR |
| “Do you deliver to Kitale?” | Delivery coverage question | OTHER unless the schema includes delivery-area enquiries |

The “recommended handling” column is valid only for this lesson's illustrative task. A real project must confirm these rules in its own approved guidelines.

## 9. Schema design and validation checklist

Before releasing a schema, check that:

- Every label has a unique and stable ID.
- Label definitions are clear and non-overlapping, or overlap is resolved by explicit rules.
- Every required output field has a name, type and allowed values.
- Required and optional fields are distinguished.
- Single-label or multi-label behaviour is explicit.
- Missing, unclear and out-of-scope cases have defined handling.
- Examples include both positive examples and counterexamples.
- Rules are testable and do not depend on personal opinion.
- The schema has an owner, version and effective date.
- Annotators have tested the rules on a pilot set before full production.

### Example output structure

A structured annotation record might contain:

| Field | Example value | Purpose |
|---|---|---|
| record_id | GH-SYN-001 | Links the annotation to its source record |
| primary_intent | DELIVERY_PROBLEM | Stores the selected label ID |
| rationale | Customer says the parcel is late | Records concise evidence |
| confidence | high | Records annotator confidence if required |
| review_required | false | Signals whether review is needed |
| schema_version | 1.0 | Identifies the rules used |

The record ID and example data are synthetic. In a real workflow, follow the project's approved field names and privacy controls.

## 10. Pilot testing and schema versioning

Do not release a new schema directly into a large production task without testing it.

A practical pilot process:

1. Select a small, representative sample, including likely edge cases.
2. Ask at least two annotators to label the same sample independently where feasible.
3. Compare disagreements and identify unclear definitions.
4. Revise the schema or guidelines through an authorised review.
5. Re-annotate the pilot using the revised version.
6. Approve and publish the version before scaling up.

Use a version identifier such as `1.0` for an initial approved release and `1.1` for a compatible clarification or minor revision. Use `2.0` when a major change alters label meanings, task structure or annotation decisions. The exact versioning policy should be defined by the project.

Maintain a change log containing the version, date, author or approver, change description, reason, and whether earlier annotations must be reviewed again. Never silently change a rule halfway through a dataset.

## 11. Practical lab: build a mini annotation guideline

### Task

Create a compact annotation schema and guideline for classifying the primary intent of the six synthetic messages below. Use the seven labels from the worked example in Section 5.

| ID | Message |
|---|---|
| GH1001 | “Please check whether my order has left the warehouse.” |
| GH1002 | “The courier says delivered, but nothing reached my address.” |
| GH1003 | “I was charged twice for one order.” |
| GH1004 | “Can I use this phone with wireless headphones?” |
| GH1005 | “I forgot my password and cannot log in.” |
| GH1006 | “This is the third time I have contacted you. The refund is still missing and the parcel never arrived.” |

### Part A — Apply the schema

For each record, provide:

- Primary label ID.
- Evidence-based rationale.
- Confidence: high, medium or low.
- Review required: yes or no.

For GH1006, identify the competing intents and explain how you selected a primary label or why it needs review. Do not invent a precedence rule that is absent from the guidelines.

### Part B — Write two guideline rules

Write:
1. One inclusion rule for DELIVERY_PROBLEM.
2. One exclusion rule that prevents a similar but different message from being labelled DELIVERY_PROBLEM.

### Part C — Design an edge-case procedure

In three to five steps, explain what an annotator should do when a message matches two labels and the guideline does not specify which takes priority.

### Part D — Schema review

Identify two possible weaknesses in the example schema or guidelines. Suggest one improvement for each weakness.

### Part E — Version control

Propose a version number and a short change-log entry for one improvement you would make. Explain whether that change could affect annotations already completed.

## 12. Knowledge check

Answer in your own words:

1. What is the difference between an annotation schema and annotation guidelines?
2. Why should every label have both inclusion and exclusion criteria?
3. What is an edge case? Give one example.
4. When should an annotator use UNCLEAR rather than OTHER?
5. Why should annotators not create new labels independently?
6. What is the purpose of pilot testing?
7. Why is schema versioning important?
8. Why is annotator agreement not enough to prove that a schema is correct?

## 13. Quality checklist

Before submitting your work, confirm:

- [ ] I used only labels allowed by the schema.
- [ ] I distinguished expressed intent from sentiment or tone.
- [ ] My rationales refer to evidence in the message.
- [ ] I did not invent missing context or precedence rules.
- [ ] I flagged unresolved ambiguity for review.
- [ ] My inclusion and exclusion rules are specific enough for another annotator to apply.
- [ ] I identified weaknesses and proposed practical improvements.
- [ ] I recorded a version and explained the impact of the change.

## 14. Completion criteria

A successful submission should demonstrate that you can apply an existing schema consistently and improve guidelines responsibly. Your work will be reviewed for label choice, evidence-based reasoning, treatment of ambiguity, clarity of rules and understanding of version control.

Do not move to a production dataset until unresolved schema questions have been reviewed and approved.

## 15. Further reading

- [Google Machine Learning — Classification](https://developers.google.com/machine-learning/crash-course/classification): foundational concepts for classification tasks.
- [W3C — Data on the Web Best Practices](https://www.w3.org/TR/dwbp/): useful principles for data documentation, quality and provenance.
- [Schema.org](https://schema.org/): examples of structured vocabularies and defined properties.
- [JSON Schema](https://json-schema.org/): a standard for describing and validating JSON data structures.

These references provide background on classification, structured data and validation. They do not replace task-specific annotation guidelines.
