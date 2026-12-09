# Module 03 · Lesson 02: Text Classification — Categories, Decisions and Consistency

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 03 — Text Annotation and NLP  
**Lesson:** 02  
**Estimated study time:** 90–120 minutes  
**Prerequisites:** Module 03, Lesson 01; Module 01 annotation schemas and guidelines  
**Practice data:** Synthetic examples only

## 1. Purpose

In Lesson 01, we learned that text can be annotated at document, sentence or token/span level. We now study one of the most common text annotation tasks: **text classification**.

Text classification assigns one or more predefined categories to a piece of text. It is used to route support requests, organise documents, identify topics, detect sentiment, recognise intent and support many other language-processing applications.

Classification sounds simple: read text, choose a label. In professional annotation, however, the difficult work lies in defining the categories, distinguishing similar labels, handling multiple topics, documenting uncertainty and applying the same rules consistently.

This lesson focuses on the human annotation decisions behind a reliable classification dataset. It does not assume that a model should make the decision for the annotator.

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Define text classification and describe common applications.
2. Distinguish binary, multiclass, multi-label and hierarchical classification.
3. Explain the difference between topic, intent, sentiment and outcome labels.
4. Interpret a classification taxonomy and label definitions.
5. Apply single-label and multi-label decision rules.
6. Handle ambiguous, mixed-topic, negated and context-dependent messages.
7. Record uncertainty and escalate taxonomy gaps rather than guessing.
8. Recognise class imbalance and its effect on dataset quality.
9. Use a simple confusion matrix to understand classification errors.
10. Produce a small, documented text-classification dataset.

## 3. What is text classification?

Text classification is the process of assigning predefined categories to a text unit according to a task objective and annotation guideline.

The text unit may be:
- A complete document, such as an email or support ticket.
- A sentence, such as one statement in a customer conversation.
- A short message, such as a chat turn or social media post.

Examples:

| Application | Classification question | Possible labels |
|---|---|---|
| Customer support | What issue is the customer reporting? | BILLING, DELIVERY, ACCOUNT |
| Email management | What kind of email is this? | INVOICE, COMPLAINT, ENQUIRY |
| Sentiment analysis | What sentiment is expressed? | POSITIVE, NEGATIVE, NEUTRAL |
| Intent detection | What does the user want to do? | RESET_PASSWORD, TRACK_ORDER |
| Content categorisation | What is the text mainly about? | HEALTH, EDUCATION, FINANCE |
| Moderation | Does the content match a defined policy category? | ALLOWED, REVIEW, DISALLOWED |

The label set must be designed for the task. Labels that sound similar in ordinary language may have different operational meanings.

## 4. Four common classification structures

### A. Binary classification

There are two possible classes.

Example: Does the message contain a refund request?

- REFUND_REQUEST
- NOT_REFUND_REQUEST

Binary classification is not automatically easy. A message such as “I would like my money back if the replacement cannot be delivered” may require a rule about conditional requests.

### B. Multiclass classification

There are more than two possible classes, but each record receives exactly one class.

Northstar's primary support category is a multiclass task:

- BILLING
- DELIVERY
- TECHNICAL
- ACCOUNT
- OTHER

The instruction “choose exactly one primary category” is essential. Without it, annotators may return different numbers of labels.

### C. Multi-label classification

A record may receive more than one label when multiple categories genuinely apply.

Example:

“I was charged twice and I cannot access the course.”

Possible labels:
- BILLING
- ACCOUNT_ACCESS

Multi-label classification is not the same as uncertainty. It means the task explicitly permits multiple valid labels for one record.

The guideline should state:
- Whether multiple labels are allowed.
- Whether every applicable label must be selected.
- Whether some combinations are prohibited.
- Whether a primary label is also required.
- How annotators should handle weak or incidental mentions.

### D. Hierarchical classification

Labels are arranged in parent-child levels, from broad categories to more specific ones.

Example:

```text
SUPPORT
├── BILLING
│   ├── DUPLICATE_CHARGE
│   └── REFUND_REQUEST
├── DELIVERY
│   ├── LATE_DELIVERY
│   └── MISSING_PARCEL
└── ACCOUNT
    ├── LOGIN
    └── PASSWORD_RESET
```

A hierarchical task may require only the most specific applicable label, or it may require both parent and child labels. The project must say which.

Do not invent a child label because it seems more precise. Use only the approved taxonomy.

### Comparison

| Structure | Number of labels per record | Example |
|---|---|---|
| Binary | Exactly one of two | SPAM / NOT_SPAM |
| Multiclass | Exactly one of several | BILLING / DELIVERY / ACCOUNT |
| Multi-label | Zero, one or several, as defined | BILLING + ACCOUNT_ACCESS |
| Hierarchical | One or more labels along a taxonomy | SUPPORT → BILLING → REFUND_REQUEST |

A dataset's classification structure is a task-design decision, not something an annotator should decide independently.

## 5. Know what you are classifying: topic, intent, sentiment or outcome

One message can be described in different ways depending on the question.

Consider:

“Please refund the extra amount charged to my card.”

| Classification dimension | Question | Possible label |
|---|---|---|
| Topic | What is the message about? | BILLING |
| Intent | What does the sender want to do? | REQUEST_REFUND |
| Sentiment | What feeling is expressed? | Possibly NEGATIVE or NEUTRAL, depending on evidence and rules |
| Outcome | What happened after support handled it? | Not determinable from this message alone |

These dimensions must not be mixed.

A refund request is an intent, not necessarily a sentiment. A message about billing is a topic, not necessarily a complaint. A customer may discuss a late delivery in a calm or angry tone.

**Annotator rule:** answer the question specified in the task brief, not every question the text could potentially answer.

## 6. Build and interpret a classification taxonomy

A taxonomy is the organised set of labels available to a classification task. A useful taxonomy should be:

- **Relevant:** categories serve the project objective.
- **Understandable:** annotators can interpret labels consistently.
- **Distinct:** unnecessary overlap is avoided.
- **Sufficient:** common cases have an appropriate label.
- **Bounded:** the task explains what is outside scope.
- **Maintainable:** changes are versioned and communicated.

### Northstar taxonomy, version 1.0

Task: classify the main issue in one customer message for support routing.

| Label | Definition | Include | Do not use when |
|---|---|---|---|
| BILLING | A payment, charge, invoice or refund issue | Duplicate charge; incorrect amount; refund status | The only issue is a technical failure with no billing issue |
| DELIVERY | A parcel, shipment or delivery issue | Late, missing or misrouted parcel | The message only asks about account access |
| TECHNICAL | A product or system malfunction | App crash; error message; failed upload | The problem is solely a forgotten password |
| ACCOUNT | Access or account-management issue | Login; password reset; account details | The central issue is an application defect unrelated to account access |
| OTHER | A current issue outside the defined categories, or a non-issue message if the task explicitly includes it | General enquiry outside taxonomy; thanks-only message | A defined category clearly applies |

A real project would need more detailed boundary rules. The definitions above are training examples, not universal classifications.

### The OTHER label needs special care

Annotators sometimes use OTHER whenever a message is difficult. That makes the category a hiding place for unresolved ambiguity.

Use OTHER only when the guideline says the message genuinely falls outside the defined categories. If two existing categories compete and the rule does not resolve them, flag the case for clarification.

A separate UNRESOLVED or NEEDS_REVIEW status may be useful, but it should be included in the schema deliberately. Do not add it on your own.

## 7. A repeatable classification decision process

Use this sequence for each record:

1. **Confirm the unit.** Is this one document, one sentence or another defined unit?
2. **Read the complete permitted context.** Do not classify from a single keyword.
3. **Identify the task question.** Topic, intent, sentiment or another defined dimension?
4. **Find the relevant evidence.** Which part of the text supports a category?
5. **Compare candidate labels.** Apply their definitions and exclusion rules.
6. **Apply the selection rule.** One label, multiple labels, or a hierarchical path?
7. **Check uncertainty.** Is there enough evidence to make a decision?
8. **Record the output.** Use approved labels and required metadata.
9. **Escalate gaps.** Do not invent a category or tie-break rule.

### Worked example: a message with two issues

Message:

“My payment was taken twice, and the app now refuses to open.”

Possible interpretations:
- BILLING: duplicate payment.
- TECHNICAL: application malfunction.

If the task is multiclass with one primary label, the project needs a primary-issue rule. If it is multi-label, both labels may be appropriate if both are independently relevant.

The annotator should not silently switch between these approaches.

## 8. Difficult classification cases

### A. Multiple topics

“I cannot log in, and I need to update my billing details.”

The message contains account access and billing information. The task must explain whether to choose the main issue, assign all applicable labels, or classify separate sentences.

### B. Negation

“I do not want a refund.”

The word “refund” appears, but the sender explicitly rejects one. Keyword matching would be misleading.

### C. Conditional or hypothetical language

“If the parcel does not arrive tomorrow, I will request a refund.”

This is not necessarily a current refund request. The guideline should distinguish an actual request from a conditional future intention.

### D. Quoted or reported speech

“My colleague said, ‘I want to cancel my subscription,’ but I only need help changing my email.”

The quoted statement belongs to someone else. The sender's current intent is to change an email address.

### E. Sarcasm and figurative language

“Wonderful, another brilliant error message.”

The literal words appear positive, but the sentence may be sarcastic. Sentiment annotation needs clear rules for sarcasm and insufficient context.

### F. Out-of-scope text

“Can you recommend a good place to visit this weekend?”

If Northstar only classifies support issues, the message may be outside the task scope. Follow the approved OTHER or out-of-scope procedure.

### G. Insufficient information

“It still does not work.”

If the permitted context does not explain what “it” refers to, the annotator may not have enough evidence. Use the approved uncertainty or escalation process.

## 9. Single-label and multi-label annotation examples

### Single-label example

Task instruction: choose exactly one primary support category.

| Message | Label |
|---|---|
| “My parcel is missing.” | DELIVERY |
| “I forgot my password.” | ACCOUNT |
| “The app crashes at checkout.” | TECHNICAL |

### Multi-label example

Task instruction: assign every applicable issue label. Select more than one only when the text supports distinct issues.

| Message | Labels |
|---|---|
| “My parcel is missing.” | DELIVERY |
| “I forgot my password and was charged twice.” | ACCOUNT, BILLING |
| “The app crashes when I try to pay.” | TECHNICAL, subject to the project's rule for checkout/payment failures |

Notice that the last example may be ambiguous. The presence of the word “pay” does not automatically establish a billing issue. The taxonomy must define whether a failed payment caused by a system malfunction is TECHNICAL, BILLING, or both.

## 10. Class imbalance and representative datasets

Class imbalance occurs when some labels appear much more frequently than others.

Example dataset:

| Label | Number of records |
|---|---:|
| BILLING | 600 |
| DELIVERY | 250 |
| TECHNICAL | 100 |
| ACCOUNT | 40 |
| OTHER | 10 |
| **Total** | **1,000** |

<Chart content={{"chartType":"bar","meta":{"description":"Illustrative distribution of 1,000 synthetic support messages."},"xKey":"label","series":[{"dataKey":"count","label":"Records","valueFormat":"integer"}],"data":[{"label":"BILLING","count":600},{"label":"DELIVERY","count":250},{"label":"TECHNICAL","count":100},{"label":"ACCOUNT","count":40},{"label":"OTHER","count":10}]}}/>

Why does this matter?

- A model may appear accurate by predicting the most common class frequently.
- Rare categories may have too few examples for meaningful evaluation.
- Annotators may misunderstand a rare label if guidelines contain few examples.
- Random sampling may produce too few examples of uncommon categories.

What should an annotation team do?

1. Profile the label distribution.
2. Check whether the distribution reflects the real population.
3. Review rare categories for unclear definitions or inconsistent use.
4. Use a documented sampling strategy when building a balanced evaluation set.
5. Preserve the original distribution information.
6. Do not fabricate or relabel examples simply to make counts look balanced.

A balanced sample can be useful for testing, but it should not be confused with the natural distribution of incoming data.

## 11. How classification errors are measured

Annotation quality and model performance are related but not identical. This section introduces a basic evaluation idea because classification labels are often used to evaluate machine-learning systems.

For a binary task, a confusion matrix compares actual labels with predicted labels.

| | Predicted positive | Predicted negative |
|---|---:|---:|
| Actual positive | True positive (TP) | False negative (FN) |
| Actual negative | False positive (FP) | True negative (TN) |

- **True positive:** the system predicts the positive class and the reference label is positive.
- **False positive:** the system predicts positive when the reference label is negative.
- **False negative:** the system misses a positive example.
- **True negative:** the system correctly predicts the negative class.

Common metrics:

`Precision = TP / (TP + FP)`

`Recall = TP / (TP + FN)`

`Accuracy = (TP + TN) / (TP + TN + FP + FN)`

Example: A refund-request detector produces:
- TP = 40
- FP = 10
- FN = 5
- TN = 45

Then:
- Precision = 40 / 50 = 80%.
- Recall = 40 / 45 ≈ 88.9%.
- Accuracy = 85 / 100 = 85%.

Precision answers: of the examples predicted positive, how many were correct?

Recall answers: of the actual positive examples, how many were found?

Accuracy answers: what proportion of all predictions were correct?

When classes are imbalanced, accuracy alone can hide poor performance on rare classes. For multi-class tasks, teams commonly inspect per-class precision and recall, a confusion matrix and a suitable aggregate metric.

**Important:** These metrics evaluate predictions against reference labels. They do not prove that the reference labels themselves are correct. The quality of the human-annotated reference dataset still matters.

## 12. Worked example: Northstar classification protocol

**Project:** Northstar Support Routing  
**Task ID:** NS-CLASSIFY-01  
**Unit:** One complete customer message  
**Mode:** Multiclass, single-label  
**Taxonomy version:** 1.0.0  
**Guideline version:** 1.0.0

### Instructions

1. Read the complete message.
2. Identify the main issue the customer wants resolved.
3. Choose exactly one approved label.
4. Do not infer details absent from the text.
5. If two categories genuinely compete and the priority rule does not resolve them, flag the record for review.
6. Do not use OTHER merely because a case is difficult.
7. Preserve the source message and record ID.

### Example decisions

| ID | Message | Decision | Annotation note |
|---|---|---|---|
| NS-201 | “I was charged twice for my order.” | BILLING | Duplicate charge is explicit |
| NS-202 | “The parcel is still at the dispatch centre.” | DELIVERY | Shipment status issue |
| NS-203 | “The app closes every time I open it.” | TECHNICAL | Application malfunction |
| NS-204 | “I cannot reset my password.” | ACCOUNT | Account access |
| NS-205 | “I have a question about your opening hours.” | OTHER | Outside the defined issue categories |
| NS-206 | “I was charged twice and cannot sign in.” | REVIEW | Competing issues; one-label priority rule needed |

For NS-206, REVIEW is shown as an operational disposition in this teaching example, not as a sixth taxonomy label. A production schema should keep the classification label and review status in separate fields if both are required.

## 13. Practical lab — Classify a synthetic support dataset

Use the Northstar taxonomy:
- BILLING
- DELIVERY
- TECHNICAL
- ACCOUNT
- OTHER

**Task mode:** multiclass, one primary label per record.

For this lab, use the following provisional primary-issue rule:
- Select the issue explicitly described as preventing the customer from completing their immediate goal.
- If two issues remain equally central, mark NEEDS_REVIEW in a separate review-status field; do not treat it as a category.
- Use OTHER only when no defined support issue applies.

### Part A — Classify the records

| ID | Synthetic message |
|---|---|
| LAB-201 | “I was charged twice for the same subscription.” |
| LAB-202 | “My parcel has not moved from the sorting centre.” |
| LAB-203 | “The app crashes whenever I open the payment page.” |
| LAB-204 | “I cannot remember my password and the reset link does not arrive.” |
| LAB-205 | “Thank you. The issue has been resolved.” |
| LAB-206 | “I want a refund because the parcel never arrived.” |
| LAB-207 | “I do not want to cancel my subscription.” |
| LAB-208 | “If the delivery fails tomorrow, I may ask for a refund.” |
| LAB-209 | “My account is locked after several failed login attempts.” |
| LAB-210 | “The website says payment failed, but my bank shows a debit.” |
| LAB-211 | “Can you tell me whether your office is open on Saturday?” |
| LAB-212 | “The app will not open, and I was charged twice.” |

For each record, submit:
- Record ID.
- One primary label.
- Review status: CLEAR or NEEDS_REVIEW.
- One-sentence evidence-based explanation.

### Part B — Identify the classification structure

For each task, identify whether it is binary, multiclass, multi-label or hierarchical:

1. Mark each message as SPAM or NOT_SPAM.
2. Assign one of five support categories.
3. Assign every applicable topic to a message.
4. Choose a path from SUPPORT to BILLING to REFUND_REQUEST.

### Part C — Separate classification dimensions

For the message:

“I am frustrated because my parcel is late. Please tell me when it will arrive.”

Identify:
- Topic.
- Intent.
- Sentiment, if the evidence supports a label.

Explain why the three labels answer different questions.

### Part D — Review a class distribution

A sample contains:
- 70 BILLING records.
- 20 DELIVERY records.
- 7 TECHNICAL records.
- 2 ACCOUNT records.
- 1 OTHER record.

Answer:
1. Which class is most common?
2. Which class is least common?
3. Why might overall accuracy be misleading if a model mostly predicts BILLING?
4. Suggest two responsible ways to investigate the rare categories.

### Part E — Reflection

1. Which records were hardest to classify?
2. Which guideline rule helped most?
3. Did any message contain a keyword that could have misled you?
4. What is the difference between NEEDS_REVIEW and OTHER?
5. What new rule would you ask the project owner to clarify?

## 14. Quality checklist

Before submitting a classification batch:

- [ ] The classification objective and unit are clear.
- [ ] The task dimension is known: topic, intent, sentiment or another defined target.
- [ ] The taxonomy and guideline versions are recorded.
- [ ] The classification structure is clear: binary, multiclass, multi-label or hierarchical.
- [ ] The correct number of labels has been assigned.
- [ ] Each label is supported by the text and task rules.
- [ ] Negation, conditional statements and quoted speech have been considered.
- [ ] OTHER is used only according to its definition.
- [ ] Ambiguous cases are flagged rather than guessed.
- [ ] Review status is kept separate from the class label where appropriate.
- [ ] Required record IDs and metadata are present.
- [ ] Class distribution is monitored without distorting the source population.
- [ ] Changes to taxonomy or guidelines are documented and versioned.

## 15. Knowledge check

1. Define text classification.
2. What is the difference between binary and multiclass classification?
3. When is multi-label classification appropriate?
4. What does a hierarchical taxonomy represent?
5. Explain the difference between topic and intent.
6. Why is a refund request not automatically a negative sentiment label?
7. What is the purpose of label definitions and exclusion rules?
8. Why should OTHER not become a general-purpose label for difficult cases?
9. How should an annotator handle negation?
10. What is class imbalance?
11. Why can accuracy be misleading on an imbalanced dataset?
12. What is the difference between precision and recall?
13. Why does a good model evaluation still depend on reliable reference annotations?
14. Why should review status and classification label be separate fields when they represent different things?

## 16. Completion criteria

You complete this lesson when you can:
- Explain the four classification structures.
- Distinguish topic, intent, sentiment and outcome.
- Apply a defined taxonomy and selection rule.
- Handle multiple issues, negation and conditional language.
- Identify cases requiring clarification.
- Explain class imbalance and basic classification metrics.
- Produce a labelled dataset with evidence-based notes and review status.

**Lesson deliverable:** a synthetic text-classification dataset, a short decision log, a class-distribution summary and a list of taxonomy questions requiring clarification.

## 17. Looking ahead

In Lesson 03, we will study **sentiment analysis and emotion annotation**. We will distinguish sentiment polarity from specific emotions, examine mixed and neutral expressions, and learn why annotators must not infer feelings that the text does not support.

## 18. Further reading

- [scikit-learn — Classification](https://scikit-learn.org/stable/supervised_learning.html#supervised-learning): an overview of supervised learning and classification methods.
- [scikit-learn — Classification metrics](https://scikit-learn.org/stable/modules/model_evaluation.html#classification-metrics): precision, recall, accuracy and related evaluation measures.
- [Hugging Face — Text classification](https://huggingface.co/tasks/text-classification): examples of text-classification tasks and model applications.
- [Hugging Face Transformers — Text classification](https://huggingface.co/docs/transformers/tasks/sequence_classification): a practical introduction to sequence classification workflows.
- [spaCy — Text categorizer](https://spacy.io/api/textcategorizer): an example of a text categorisation component.

These resources explain common technical approaches. For annotation work, the approved project brief, taxonomy and guidelines remain authoritative.
