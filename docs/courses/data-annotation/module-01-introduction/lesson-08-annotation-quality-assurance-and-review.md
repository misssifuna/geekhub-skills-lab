# Lesson 8: Annotation Quality Assurance — Accuracy, Consistency and Review

**Programme:** GeekHub Skills Lab — Professional Data Annotation & AI Data Operations  
**Module:** 01 — Introduction to Data Annotation  
**Lesson:** 08  
**Level:** Foundational  
**Practice data:** Synthetic examples only

## 1. Purpose

Lessons 5–7 developed the foundations for applying annotation guidelines, designing annotation tasks and making evidence-based decisions. This lesson asks the next question: how does a team know whether the annotations it produces are good enough to use?

Annotation quality assurance (QA) is the set of checks and review practices used to assess whether labels are accurate, consistent, complete and fit for the intended purpose. Quality is not established simply because a file has been submitted, every row has a label or the annotator worked quickly.

This lesson introduces practical quality checks, independent review, gold-standard examples, sampling, disagreement analysis and adjudication. Later modules will explore data quality, validation, bias and ethics in greater depth.

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Explain why annotation quality must be measured and reviewed.
2. Distinguish accuracy, consistency, completeness and guideline compliance.
3. Perform basic row-level and dataset-level quality checks.
4. Explain gold-standard data, double annotation and adjudication.
5. Calculate simple agreement between annotators.
6. Recognise the limitations of raw agreement percentages.
7. Propose a basic QA plan for a small annotation task.

## 3. What does annotation quality mean?

A useful annotation dataset should satisfy several dimensions:

| Quality dimension | Key question | Example failure |
|---|---|---|
| Accuracy | Is the label correct according to the task rules and source? | A payment complaint is labelled as a delivery issue. |
| Consistency | Are similar cases treated using the same rules? | Two equivalent messages receive different labels without justification. |
| Completeness | Are all required records and fields present? | Some records have no label or required ID. |
| Guideline compliance | Did the annotator follow the approved instructions? | An annotator invents a new category. |
| Traceability | Can the decision be linked to its source and rule version? | No source ID or schema version is retained. |
| Timeliness | Was the work completed within the agreed workflow? | Review is delayed and blocks downstream work. |

Timeliness matters operationally, but it must not replace accuracy. A fast, incorrect dataset is not a successful deliverable.

Quality criteria should be agreed before annotation begins. Otherwise, reviewers may judge work using expectations that annotators were never given.

## 4. Quality assurance at two levels

### 4.1 Record-level checks

These checks examine an individual annotation.

Examples:
- Does the record ID match the source?
- Is the label permitted by the schema?
- Does the rationale reflect the source evidence?
- Are required fields populated?
- Are spans, timestamps or coordinates valid for the task?
- Was an uncertainty or review rule followed?

### 4.2 Dataset-level checks

These checks examine patterns across a batch or dataset.

Examples:
- Are any source records missing from the output?
- Are record IDs duplicated?
- Are some labels unexpectedly absent or unusually frequent?
- Do certain annotators have much higher disagreement rates?
- Are similar records treated differently?
- Are there repeated formatting or guideline errors?

A dataset can contain individually plausible rows and still have a batch-level problem, such as missing records or a systematic labelling bias.

## 5. Common QA methods

### 5.1 Self-review

The annotator checks their own work before submission using a defined checklist.

Self-review is useful for catching omissions, formatting mistakes and obvious misreadings. It is not fully independent: people may overlook their own repeated misunderstandings.

### 5.2 Peer review

Another annotator or reviewer inspects submitted work against the same guidelines.

Peer review can identify inconsistent interpretations and unclear instructions. Reviewers should not silently replace labels; corrections and reasons should follow the project's audit process.

### 5.3 Double annotation

Two annotators independently label the same records without seeing each other's answers before submitting.

The results can be compared to identify agreement and disagreement. Independent annotation is important: if the second annotator simply copies the first answer, the comparison provides no meaningful evidence of agreement.

Double annotation is especially useful when:
- A task is new.
- Guidelines have recently changed.
- Labels are difficult or subjective.
- A team is onboarding new annotators.
- A sample of production work needs monitoring.

### 5.4 Gold-standard or reference examples

A gold-standard item is a record with a reference annotation established through an approved process, often by experienced annotators and adjudication.

Gold examples can be used to:
- Train annotators.
- Check whether instructions are understood.
- Monitor annotation performance.
- Identify recurring error patterns.

Gold data is not automatically perfect. It must be reviewed, documented and updated when the schema or guidelines change. Annotators should not be judged against a disputed reference answer without a way to challenge it.

### 5.5 Adjudication

Adjudication is the process of resolving disagreements or disputed cases through an authorised reviewer or decision process.

A sound adjudication process:
1. Preserves the original independent annotations.
2. Identifies the disagreement.
3. Checks the source and applicable guideline.
4. Records the resolution and rationale.
5. Escalates a guideline gap when the rules are insufficient.
6. Updates guidance or examples when an approved clarification is needed.

Adjudication is not simply choosing the most senior person's favourite label. The resolution should be grounded in the task rules and recorded for future consistency.

## 6. Measuring agreement

Agreement measures how often annotators assign the same label to the same records. It can help reveal whether instructions are clear and whether a task is being applied consistently.

### 6.1 Simple percentage agreement

For a small set of records:

```
Percentage agreement =
(number of matching decisions / total comparisons) × 100
```

Example: two annotators independently label 10 records. They agree on 8.

```
(8 / 10) × 100 = 80%
```

The observed agreement is 80%.

This is easy to calculate, but it does not account for agreement that might occur by chance. It also does not tell us whether the agreed labels are actually correct.

### 6.2 Cohen's kappa: an introduction

Cohen's kappa is a statistic used to measure agreement between two annotators on categorical decisions while accounting for expected chance agreement.

```
κ = (Po − Pe) / (1 − Pe)
```

Where:
- **Po** is the observed proportion of agreement.
- **Pe** is the expected proportion of agreement by chance, calculated from the annotators' label distributions.

For example, if observed agreement is 0.80 and expected chance agreement is 0.50:

```
κ = (0.80 − 0.50) / (1 − 0.50)
κ = 0.30 / 0.50
κ = 0.60
```

The kappa value is 0.60.

Interpretation depends on the task, label distribution, sampling and field conventions. Do not treat a single universal threshold as proof that a dataset is good or bad. Kappa can also be affected by highly imbalanced labels and other properties of the data.

For this foundational lesson, understand what the statistic measures. You are not expected to calculate a full kappa score by hand.

### 6.3 Agreement is not the same as accuracy

Two annotators can agree and both be wrong. For example, both may misunderstand an instruction in the same way.

Conversely, two annotators can disagree because a guideline is ambiguous, even when both are working carefully.

Therefore, QA should combine:
- Agreement checks.
- Gold/reference examples where appropriate.
- Evidence-based review.
- Structural validation.
- Disagreement analysis.
- Adjudication and guideline improvement.

## 7. Worked example: reviewing a small annotation batch

The following is a synthetic exercise dataset. The reference labels are assumed to have been approved for this worked example.

| Record | Source summary | Reference label | Annotator A | Annotator B |
|---|---|---|---|---|
| QA-01 | Customer asks where an order is | ORDER_STATUS | ORDER_STATUS | ORDER_STATUS |
| QA-02 | Customer says parcel arrived broken | DELIVERY_PROBLEM | DELIVERY_PROBLEM | DELIVERY_PROBLEM |
| QA-03 | Customer reports a duplicate charge | PAYMENT_ISSUE | PAYMENT_ISSUE | ORDER_STATUS |
| QA-04 | Customer asks to change account email | ACCOUNT_SUPPORT | ACCOUNT_SUPPORT | ACCOUNT_SUPPORT |
| QA-05 | Customer asks whether a tablet supports a projector | PRODUCT_INFORMATION | OTHER | PRODUCT_INFORMATION |
| QA-06 | Customer reports a payment page still says pending | PAYMENT_ISSUE | PAYMENT_ISSUE | PAYMENT_ISSUE |

### Step 1 — Compare annotators

Annotators A and B agree on QA-01, QA-02, QA-04 and QA-06.

They disagree on QA-03 and QA-05.

```
Agreement = 4 / 6 × 100
          = 66.7% (approximately)
```

### Step 2 — Compare against the reference

Annotator A matches the reference on all six records except QA-05: 5/6, or approximately 83.3%.

Annotator B matches the reference on all six records except QA-03: 5/6, or approximately 83.3%.

The example shows why agreement and accuracy are different:
- A and B agree on four records.
- Each has one disagreement with the reference.
- The two annotators have the same reference-match rate in this small example, but their errors occur on different records.

### Step 3 — Investigate the disagreements

For QA-03, inspect the guideline definition of PAYMENT_ISSUE and ORDER_STATUS. A duplicate charge is evidence of a payment issue under the assumed task rules.

For QA-05, inspect the definition of PRODUCT_INFORMATION. A question about device compatibility is a product-information request under the assumed rules.

### Step 4 — Record the outcome

The reviewer should document:
- Which records disagreed.
- The relevant guideline rule.
- The adjudicated label.
- Whether the instructions need clarification.
- Whether other records should be checked for the same error pattern.

Do not merely report a percentage and discard the disagreement details. The disagreements often contain the most useful information for improving the task.

## 8. Designing a basic QA plan

A QA plan states how the project will monitor and improve annotation quality.

A small project plan should define:

| QA element | Example decision |
|---|---|
| Quality criteria | Accuracy, completeness, consistency and guideline compliance |
| Review method | Self-review plus independent review of a sample |
| Reference data | Approved synthetic or project-authorised gold examples |
| Sampling | A defined random or risk-based sample from each batch |
| Disagreement handling | Record disagreements and send unresolved cases to adjudication |
| Error tracking | Categorise errors by label, guideline rule and error type |
| Feedback | Share approved clarifications with all annotators |
| Re-check | Review affected records after a material guideline change |

The sample size and review frequency should be chosen based on project risk, volume, cost and observed error rates. Do not claim that a small sample proves every record is correct.

### Random and risk-based sampling

- **Random sampling:** select records without choosing them based on their labels or annotators. This helps estimate general batch quality when the sampling method is appropriate.
- **Risk-based sampling:** focus additional review on records likely to contain errors, such as ambiguous examples, rare labels, new annotators or recently changed instructions.

These methods serve different purposes. A risk-based sample is useful for finding problems but should not be treated as an unbiased estimate of overall error rate.

## 9. Practical lab: the QA review desk

All records and labels below are synthetic. Use the reference labels supplied in the exercise; they are authoritative for this lab only.

### Part A — Calculate agreement

Review the table:

| Record | Annotator A | Annotator B |
|---|---|---|
| GH-QA-01 | PAYMENT_ISSUE | PAYMENT_ISSUE |
| GH-QA-02 | DELIVERY_PROBLEM | DELIVERY_PROBLEM |
| GH-QA-03 | ORDER_STATUS | PAYMENT_ISSUE |
| GH-QA-04 | ACCOUNT_SUPPORT | ACCOUNT_SUPPORT |
| GH-QA-05 | PRODUCT_INFORMATION | OTHER |
| GH-QA-06 | DELIVERY_PROBLEM | DELIVERY_PROBLEM |
| GH-QA-07 | PAYMENT_ISSUE | PAYMENT_ISSUE |
| GH-QA-08 | OTHER | OTHER |
| GH-QA-09 | ORDER_STATUS | ORDER_STATUS |
| GH-QA-10 | PAYMENT_ISSUE | ORDER_STATUS |

Tasks:
1. Count matching decisions.
2. Calculate percentage agreement.
3. List the records where annotators disagree.
4. Explain why the agreement percentage does not prove the labels are correct.

### Part B — Compare against a reference set

Use these approved reference labels:

| Record | Reference label |
|---|---|
| GH-QA-01 | PAYMENT_ISSUE |
| GH-QA-02 | DELIVERY_PROBLEM |
| GH-QA-03 | PAYMENT_ISSUE |
| GH-QA-04 | ACCOUNT_SUPPORT |
| GH-QA-05 | PRODUCT_INFORMATION |
| GH-QA-06 | DELIVERY_PROBLEM |
| GH-QA-07 | PAYMENT_ISSUE |
| GH-QA-08 | OTHER |
| GH-QA-09 | ORDER_STATUS |
| GH-QA-10 | ORDER_STATUS |

Tasks:
1. Count Annotator A's matches against the reference.
2. Count Annotator B's matches against the reference.
3. Calculate each annotator's reference-match percentage.
4. Identify which errors appear to be repeated or systematic.
5. Explain what additional evidence you would inspect before deciding whether the issue is an individual mistake or a guideline problem.

### Part C — Review the quality failures

For each situation, identify the quality dimension affected and propose a corrective action.

1. A record ID appears twice in the output.
2. An annotator uses a label that is not in the approved schema.
3. Two annotators repeatedly interpret the same guideline differently.
4. A required rationale field is blank.
5. An annotator labels every message containing “order” as ORDER_STATUS.
6. A batch has a high agreement score, but review reveals that both annotators misunderstood the same instruction.

### Part D — Design a mini QA plan

Create a one-page QA plan for a synthetic customer-support annotation project. Include:
- At least four quality criteria.
- A self-review method.
- An independent review method.
- How you will select records for review.
- How disagreements will be resolved.
- How corrections and guideline changes will be recorded.

### Part E — Write an adjudication note

Choose one disagreement from Part A or Part B. Write a short adjudication note containing:
- Record ID.
- Original annotations.
- Applicable reference label.
- Guideline-based reason for the resolution.
- Whether the guideline needs clarification.

## 10. Quality checklist

Before submitting the lab, confirm:

- [ ] I understand the difference between record-level and dataset-level QA.
- [ ] I calculated percentage agreement correctly.
- [ ] I distinguished agreement from accuracy.
- [ ] I compared annotations against the supplied reference labels.
- [ ] I identified the records that need further review.
- [ ] I proposed corrective actions rather than only reporting errors.
- [ ] My QA plan defines who reviews, what is checked and how often.
- [ ] I distinguished random sampling from risk-based sampling.
- [ ] I included a process for adjudication and recording decisions.
- [ ] I used only the synthetic exercise data.

## 11. Knowledge check

Answer in your own words:

1. What is annotation quality assurance, and why is it necessary?
2. Explain four dimensions of annotation quality.
3. What is the difference between self-review and independent double annotation?
4. What is a gold-standard example, and why must it be maintained?
5. What is adjudication?
6. Two annotators agree on 95% of records. Does that prove 95% of the dataset is correct? Explain.
7. What does percentage agreement measure?
8. What additional factor does Cohen's kappa account for?
9. How does random sampling differ from risk-based sampling?
10. Why should a reviewer record the reason for an annotation correction?

## 12. Completion criteria

You have completed this lesson when you can:

- Explain the purpose of annotation QA.
- Distinguish accuracy, consistency, completeness and guideline compliance.
- Calculate simple percentage agreement.
- Compare annotations with a supplied reference set.
- Identify disagreement patterns and likely quality failures.
- Propose a proportionate review and sampling plan.
- Explain how adjudication and feedback improve future annotation work.

**Submission standard:** your QA report should show not only how many records matched, but also where errors occurred, what evidence supports the review decision and what action should prevent recurrence.

## 13. Further reading

- [Cohen (1960), A Coefficient of Agreement for Nominal Scales](https://doi.org/10.1177/001316446002000104) — original paper introducing Cohen's kappa.
- [scikit-learn: Cohen's kappa](https://scikit-learn.org/stable/modules/generated/sklearn.metrics.cohen_kappa_score.html) — practical reference for computing kappa.
- [NIST AI Risk Management Framework](https://www.nist.gov/itl/ai-risk-management-framework) — context for measurement, monitoring and risk management in AI systems.
- [W3C Web Annotation Data Model](https://www.w3.org/TR/annotation-model/) — a model for representing annotations and their targets.

These resources provide additional context. The project-specific quality plan, approved reference labels and annotation guidelines remain authoritative for a particular annotation task.
