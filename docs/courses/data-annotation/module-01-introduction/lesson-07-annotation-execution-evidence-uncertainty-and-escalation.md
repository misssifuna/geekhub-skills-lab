# Lesson 7: Annotation Execution — Evidence-Based Labelling, Uncertainty and Escalation

**Programme:** GeekHub Skills Lab — Professional Data Annotation & AI Data Operations  
**Module:** 01 — Introduction to Data Annotation  
**Lesson:** 07  
**Level:** Foundational  
**Practice data:** Synthetic examples only

## 1. Purpose

In Lesson 5, you learned to interpret an annotation schema and its rules. In Lesson 6, you designed an annotation task by choosing its unit, task type and output format. This lesson moves from design into execution: how an annotator should make each decision, record the evidence, handle uncertainty and escalate cases that the guidelines do not resolve.

Professional annotation is not simply choosing the label that feels most likely. It is a controlled decision process. An annotator must use the approved evidence, apply the current guidelines, preserve the source meaning and make uncertainty visible.

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Follow a repeatable workflow for annotating individual records.
2. Distinguish source evidence from assumptions and outside knowledge.
3. Apply a decision rule consistently across similar examples.
4. Record rationale and uncertainty without inventing facts.
5. Recognise when to annotate, abstain, flag or escalate.
6. Maintain traceability between a source record, its annotation and the guideline version.
7. Review an annotation before submitting it.

## 3. The annotator's decision workflow

Use this sequence for each record:

1. **Identify the record.** Confirm its ID, source and task assignment.
2. **Read the task instruction.** Confirm the objective, annotation unit and permitted labels.
3. **Inspect the source.** Read or view the complete relevant input; do not rely on a truncated preview.
4. **Locate evidence.** Identify the exact words, visual features or audio segment that support a decision.
5. **Apply the guideline.** Match the evidence to the rule, not to personal preference.
6. **Choose the outcome.** Assign the supported label, use an allowed uncertainty option, or flag the record.
7. **Record required fields.** Add the label, evidence/rationale, confidence or review flag only as required by the task.
8. **Self-check.** Confirm the label, evidence, record ID and output structure.
9. **Submit or escalate.** Submit completed work through the approved workflow; send unresolved cases to the designated reviewer.

This workflow is deliberately repeatable. A different annotator should be able to follow the same instructions and understand why a decision was made.

## 4. Evidence, inference and unsupported assumptions

An annotation should be grounded in the source.

- **Evidence:** information directly present in the source and relevant to the task.
- **Inference:** a conclusion drawn from evidence. Some tasks permit limited inference, but only where the guidelines say so.
- **Assumption:** an unsupported belief added by the annotator. Do not use assumptions as annotation evidence.

### Worked example

Synthetic source:

> “My parcel was marked delivered, but nothing arrived.”

Task: classify the primary support intent using the approved labels.

Evidence:
- The parcel is marked delivered.
- The customer says it did not arrive.

Supported label: `DELIVERY_PROBLEM`.

Unsupported assumptions:
- The courier stole the parcel.
- The customer entered the wrong address.
- The parcel was delivered to a neighbour.

Those explanations may be possible, but the source does not establish them. The annotator's job is to label the reported issue, not investigate or embellish it.

### Evidence-first rationale

A useful rationale is short, specific and traceable:

> “The customer reports that the tracking status says delivered, but the parcel was not received.”

Avoid rationales such as “This is obviously a courier problem” or “The customer probably made a mistake.” They introduce judgement without identifying source evidence.

## 5. Applying rules consistently

Consistency means applying the same approved rule to materially similar evidence. It does not mean forcing different records into the same label when their evidence differs.

Consider these synthetic messages:

| Record | Message | Likely label under the stated task |
|---|---|---|
| GH-SYN-1201 | “Where is my order?” | ORDER_STATUS |
| GH-SYN-1202 | “The tracking page says delivered, but I did not receive it.” | DELIVERY_PROBLEM |
| GH-SYN-1203 | “I was charged twice.” | PAYMENT_ISSUE |
| GH-SYN-1204 | “How do I change my account email?” | ACCOUNT_SUPPORT |

The annotator should not label every message containing the word “order” as ORDER_STATUS. The decision depends on the issue being reported, not a single keyword.

### A practical consistency test

Before finalising a label, ask:

1. What exact evidence supports this label?
2. Which guideline rule maps that evidence to the label?
3. Would I apply the same rule to another record with the same relevant evidence?
4. Am I using a keyword shortcut or an unsupported assumption?
5. Is there a rule conflict or missing definition that requires review?

## 6. Uncertainty: confidence, abstention and review

Uncertainty is a normal part of annotation. Hiding it creates misleading training and evaluation data.

These concepts are related but not interchangeable:

- **Confidence** describes how certain the annotator is about a decision.
- **Abstention** means the annotator deliberately does not assign a substantive label because the task permits an abstain/unclear outcome.
- **Review flag** indicates that another person or process should inspect the record.
- **Escalation** sends an unresolved question to the designated lead or adjudicator for a decision.

A project must define which options are available and what each one means. Do not invent a confidence scale or use `UNCLEAR` as a universal substitute for review.

### Example confidence policy

For practice in this lesson only:

- **High:** the source clearly supports one label under an explicit rule.
- **Medium:** the evidence supports a label, but some relevant detail is incomplete.
- **Low:** the evidence is weak or competing interpretations remain.

This illustrative scale is not a universal standard. A real project must define its own scale and whether confidence is self-reported, calibrated or omitted.

### Worked example: insufficient evidence

Synthetic source:

> “It still isn't working.”

The message does not identify what “it” refers to or what kind of failure occurred. Without preceding conversation context, the annotator cannot reliably choose a specific issue category.

Appropriate action depends on the approved schema:
- If `UNCLEAR` is an allowed label for insufficient context, use it and record the required reason.
- If the task requires context that is missing, flag or escalate the record.
- Do not guess that the issue concerns payment, delivery or an account.

## 7. Handling ambiguity and conflicting instructions

Ambiguity occurs when the source supports more than one interpretation, the required context is missing, or the guidelines do not explain how to handle a case.

A disciplined annotator should:

1. Re-read the source and the relevant instruction.
2. Check whether context is available and authorised for the task.
3. Search the approved guideline for an applicable rule or example.
4. Apply a documented precedence rule if one exists.
5. If no rule resolves the issue, use the approved review or escalation path.
6. Record the unresolved question clearly, without silently creating a new rule.

### Worked example: two reported issues

Synthetic source:

> “The parcel is late and the payment was charged twice.”

This message contains at least two distinct issues:
- A delivery problem.
- A payment issue.

If the task is single-label classification, the annotator must follow the approved precedence rule. If no precedence rule exists, do not arbitrarily choose the first phrase, the last phrase or the issue that seems more serious. Flag the record for review.

If the task is multi-label classification and both labels are permitted, apply both according to the schema. The correct outcome depends on the task design, not on an annotator's personal preference.

### Escalation note template

A useful escalation note contains:

- Record ID.
- Guideline/schema version.
- Relevant source evidence (quote only what is necessary).
- The rule or label definitions that appear to conflict.
- The decision needed from the reviewer.
- Any temporary handling instruction already authorised.

Do not include unrelated personal information or copy sensitive source material into an unapproved channel.

## 8. Traceability and annotation records

Traceability makes it possible to understand what happened to a record and why. Depending on the project, an annotation record may include:

| Field | Purpose |
|---|---|
| record_id | Links the annotation to its source record |
| annotation | Stores the selected label or structured output |
| rationale/evidence | Explains the source evidence when required |
| annotator_id | Identifies the authorised annotator in the project system |
| guideline_version | Identifies the rules used |
| schema_version | Identifies the output structure and allowed values |
| status | Tracks draft, submitted, review or adjudicated state |
| review_note | Records a relevant question or reviewer decision |

Use only fields approved for the project. Do not place personal identifiers in a public training repository. The synthetic examples in this course use fictional record IDs.

A correction should not silently erase the audit trail where the project requires version history. Follow the platform's correction and review procedure.

## 9. Worked example: annotate one record from start to finish

**Task:** single-label classification of the customer's primary reported support issue.

**Approved labels for this worked example:** ORDER_STATUS, DELIVERY_PROBLEM, PAYMENT_ISSUE, ACCOUNT_SUPPORT, PRODUCT_INFORMATION, OTHER, UNCLEAR.

**Synthetic record:**

- Record ID: GH-SYN-1205
- Message: “I paid for the order yesterday, but the payment page still says pending.”

**Step 1 — Identify the unit**

One complete message is one annotation unit.

**Step 2 — Identify the evidence**

- The customer says they paid.
- The payment page still displays pending.

**Step 3 — Apply the task objective**

The reported problem concerns the payment status, rather than a request for general order location.

**Step 4 — Assign the label**

`PAYMENT_ISSUE`.

**Step 5 — Record a concise rationale**

“The customer reports that the payment page remains pending after they say they paid.”

**Step 6 — Self-check**

- Is the label in the approved list? Yes.
- Does the rationale point to source evidence? Yes.
- Did the annotator assume the payment definitely settled? No.
- Is the record ID preserved? Yes.
- Is a review flag required by the task? No, based on the clear evidence and this example's rules.

Example output:

```json
{
  "record_id": "GH-SYN-1205",
  "primary_intent": "PAYMENT_ISSUE",
  "rationale": "The customer reports that the payment page remains pending after they say they paid.",
  "confidence": "high",
  "review_required": false,
  "schema_version": "1.0"
}
```

The output is illustrative. A live project must use its approved field names, confidence policy and schema version.

## 10. Practical exercise: the annotator's decision desk

Use only the rules and labels stated in this lesson. All records below are synthetic.

### Part A — Evidence before label

For each message, write:
1. The exact evidence.
2. The most appropriate label from the approved list.
3. A one-sentence rationale.
4. Confidence: high, medium or low, using this lesson's illustrative scale.

| ID | Message |
|---|---|
| GH-SYN-1211 | “The tracking says delivered, but I have not received anything.” |
| GH-SYN-1212 | “I was charged twice for one order.” |
| GH-SYN-1213 | “How can I change the email linked to my account?” |
| GH-SYN-1214 | “It is not working.” |
| GH-SYN-1215 | “Can this laptop run the software?” |

### Part B — Spot the unsupported assumption

Source:

> “My parcel has not arrived.”

An annotator writes:

> “The courier lost the parcel because the driver probably went to the wrong estate.”

Identify at least two unsupported assumptions. Rewrite the rationale so it uses only source evidence.

### Part C — Resolve or escalate?

For each case, state whether you would annotate, use an allowed uncertainty label, or escalate. Explain your reasoning.

1. A message contains two equally important issues, but the single-label task has no precedence rule.
2. A message clearly describes one issue and the guideline provides an exact matching example.
3. A source record is missing the text required for annotation.
4. A label is not in the approved schema, but you think it would be useful.

### Part D — Produce structured output

Choose one record from Part A and write a JSON object with:
- `record_id`
- `primary_intent`
- `rationale`
- `confidence`
- `review_required`
- `schema_version`

Your JSON must parse and use an approved label.

### Part E — Write an escalation note

Use this synthetic case:

> “The customer says the parcel is late and that the same order was charged twice.”

Assume the task is single-label and no precedence rule is documented. Write a short escalation note containing the record ID, evidence, unresolved decision and the question for the reviewer.

## 11. Quality checklist

Before submitting annotation work, confirm:

- [ ] I used the correct record and annotation unit.
- [ ] I read the applicable task instruction and guideline version.
- [ ] My label is an approved value.
- [ ] My decision is supported by source evidence.
- [ ] I did not add unsupported assumptions or outside facts.
- [ ] I applied the same rule consistently.
- [ ] I used confidence, abstention and review fields according to the project policy.
- [ ] I escalated unresolved ambiguity instead of inventing a rule.
- [ ] The record ID and required traceability fields are preserved.
- [ ] My output passes the required structural checks.
- [ ] I have not copied private or client information into an unapproved location.

## 12. Knowledge check

Answer in your own words:

1. Why is annotation not simply choosing the label that feels most likely?
2. What is the difference between evidence and an assumption?
3. Why should an annotator avoid using a keyword shortcut?
4. How are confidence, abstention, review and escalation different?
5. What should you do when two labels appear applicable but the task has no precedence rule?
6. Why does guideline version information matter?
7. Give an example of a rationale that is evidence-based.
8. Can two annotators disagree even when both follow the same written guideline? What should the project do about recurring disagreements?

## 13. Completion criteria

You have completed this lesson when you can:

- Annotate the practice records using the approved label set.
- Provide rationales grounded in the source rather than assumptions.
- Identify uncertainty and distinguish it from a clear decision.
- Escalate unresolved cases with a useful, concise note.
- Produce a structurally valid annotation record.
- Explain how traceability supports review and correction.

**Submission standard:** another reviewer should be able to trace each decision to its source evidence and the applicable rule. A confident guess is not a quality annotation.

## 14. Further reading

- [W3C Web Annotation Data Model](https://www.w3.org/TR/annotation-model/) — concepts for representing annotations and their targets.
- [NIST AI Risk Management Framework](https://www.nist.gov/itl/ai-risk-management-framework) — context for documenting, measuring and managing AI-related risks.
- [ISO/IEC 202кар-1:2023 — AI concepts and terminology](https://www.iso.org/standard/74296.html) — terminology for artificial intelligence systems.
- [JSON Schema](https://json-schema.org/) — structural validation of JSON outputs.

These resources provide broader context. The approved project brief, schema and annotation guidelines remain authoritative for each annotation task.
