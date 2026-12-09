# Module 02 · Lesson 04: Dataset Splitting, Sampling and Preparation for Annotation and Machine Learning

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 02 — Data Fundamentals and Preparation  
**Lesson:** 04  
**Estimated study time:** 90–120 minutes  
**Prerequisites:** Module 02, Lessons 01–03  
**Practice data:** Synthetic examples only

## 1. Purpose

A dataset can be clean, valid and well documented, yet still be unsuitable for its intended purpose if it is divided incorrectly.

Dataset splitting and sampling help us decide which records should be annotated, which should train a machine-learning model, which should be reserved for validation and final evaluation, and how to prevent information from one partition influencing another.

The central lesson is this: **a dataset split is a methodological decision, not merely a random division of rows.**

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Explain the difference between sampling and splitting.
2. Distinguish annotation pilot samples, production batches, QA samples and machine-learning partitions.
3. Explain the roles of training, validation and test datasets.
4. Select an appropriate splitting strategy for a given task.
5. Recognise and prevent common forms of data leakage.
6. Design sampling plans that account for rare classes and important subgroups.
7. Create a reproducible split manifest and document dataset lineage.
8. Define basic integrity checks for dataset partitions.

## 3. Sampling versus splitting

| Concept | What it does | Example |
|---|---|---|
| Sampling | Selects a subset from a larger population | Select 300 tickets for a pilot annotation exercise |
| Splitting | Divides a dataset into separate, defined partitions | Allocate records to training, validation and test sets |
| Batching | Organises records into manageable work units | Give an annotator a batch of 50 records |
| QA sampling | Selects completed work for review | Randomly inspect 10% of an annotation batch |

A sample may be selected before a dataset is split. A production annotation batch may be drawn from a larger pool. A QA sample may be drawn from completed annotations. Do not assume that all four activities use the same selection rules.

## 4. The three machine-learning partitions

| Partition | Main purpose | What happens there? |
|---|---|---|
| Training | Fit the model | The model learns patterns from examples |
| Validation | Guide model selection | Compare configurations, tune parameters and make development decisions |
| Test | Estimate final performance | Evaluate the selected model on data kept separate from development |

**Training data** is used for learning. **Validation data** is used during development to compare models and make decisions. Repeatedly using it can gradually overfit development choices to that set. **Test data** is held back until the model and evaluation approach have been finalised. It should not be used to tune the model or repeatedly select the best version.

A test score is only meaningful if the test set remains independent of the decisions being evaluated.

### Is an 80/10/10 split always correct?

No. It is one possible arrangement, not a universal rule. The right proportions depend on total records, class frequencies, independent groups, the task, expected deployment conditions and the precision required from evaluation.

A small dataset may not support a large test partition with enough examples of every important class. Cross-validation may be more appropriate. For grouped or time-dependent data, cross-validation must respect those structures too.

## 5. Sampling strategies

| Strategy | How it works | Useful when | Main caution |
|---|---|---|---|
| Simple random | Every eligible record has an equal chance of selection | The population is reasonably homogeneous | Rare groups may be missed |
| Stratified | Divide into defined groups, then sample within each group | Class or subgroup coverage matters | Requires reliable strata information |
| Systematic | Select every kth record after a starting point | Records are ordered and periodic patterns are understood | Hidden ordering patterns can bias the sample |
| Cluster | Select whole groups, such as schools or branches | Work is naturally grouped or access is costly | Selected clusters may not represent all groups |
| Purposive | Select records because they meet a defined criterion | Expert review, edge cases or targeted coverage | Not suitable for estimating population prevalence without qualification |
| Risk-based | Prioritise records with defined risk indicators | High-impact errors need focused review | Can overrepresent unusual cases |

**Sampling with replacement** means a selected unit can be selected again. **Sampling without replacement** means each selected unit is removed from the pool for that selection round.

For most annotation batches, sampling without replacement is common. The project should still specify how repeated review, adjudication and overlapping annotator assignments are handled.

### Example: rare classes

Imagine a dataset of 10,000 support tickets: 8,800 general enquiries, 900 delivery complaints, 250 payment disputes and 50 account-security reports.

A simple random sample of 100 records may contain very few payment disputes and perhaps no account-security reports.

If the purpose is to assess annotation guidelines across all categories, a stratified sample may be more useful. But if the purpose is to estimate real-world category frequency, oversampling rare categories must be accounted for in the analysis. The sample composition is not automatically the population composition.

## 6. Choosing a splitting strategy

A random row-level split is appropriate only when records can reasonably be treated as independent and identically distributed for the task. Other structures require more careful methods.

### 6.1 Random splitting

Randomly assigns eligible records to partitions. Useful when records are independent, the data-generating process is stable and no important grouping or time dependency needs to be preserved.

### 6.2 Stratified splitting

Maintains approximate class proportions across partitions. Useful when class balance matters and reliable labels are available before splitting.

For a dataset that has not yet been annotated, do not pretend unknown labels are known. You may stratify using legitimate pre-existing metadata, or use a pilot annotation to understand class distribution, but document the limitations.

### 6.3 Grouped splitting

Keeps all records belonging to the same group in one partition. Groups may represent customers, patients, students, households, devices, documents from the same source, conversations, sessions, locations or institutions.

This prevents a model from seeing one record from a person in training and another closely related record from that same person in testing, when the intended evaluation is performance on unseen people.

### 6.4 Time-based splitting

Uses chronology to separate past and future records. For example, earlier records may be used for training, a later period for validation and the most recent period for testing.

This is useful when a model will predict future events using past information. Randomly mixing future and past observations can create an unrealistically easy evaluation.

### 6.5 Cluster and geographic splitting

When records come from schools, hospitals, branches or regions, the project may need to hold out entire locations. This tests whether a system generalises beyond the sites represented during training.

The split strategy must reflect the intended deployment question.

## 7. Data leakage: the problem that can invalidate evaluation

**Data leakage occurs when information that would not legitimately be available at prediction or evaluation time influences model development or evaluation.** It can produce impressive scores that do not reflect real-world performance.

Common examples:

1. **Duplicate leakage:** identical or near-identical records appear in both training and test partitions.
2. **Group leakage:** records from the same customer or source appear across partitions when evaluation is intended to measure generalisation to unseen groups.
3. **Temporal leakage:** future information enters training for a task that predicts the future.
4. **Target leakage:** a feature contains information that directly reveals the answer.
5. **Preprocessing leakage:** a transformation learns statistics from the full dataset before the split, then uses those statistics in the training pipeline.
6. **Human or annotation leakage:** test labels, gold answers or evaluation feedback are exposed to people or processes that use them to tune the model.
7. **Source leakage:** multiple versions or derivatives of the same original document are distributed across partitions.

### Example: preprocessing leakage

Suppose a team standardises numeric fields using the mean and standard deviation of the entire dataset, then splits the records. The test partition has already influenced the transformation parameters.

A safer approach is:

1. Split the data using the correct strategy.
2. Fit the transformation on training data only.
3. Apply the fitted transformation to validation and test data without refitting on them.
4. Keep the pipeline and configuration versioned.

Some transformations do not learn from data and can be safely applied consistently, but the team must distinguish those from transformations whose parameters are estimated from the dataset.

## 8. Worked example: the Northstar support-ticket dataset

A fictional company wants to build a model that classifies incoming support tickets. Its dataset contains multiple tickets from the same customers.

| Record ID | Customer group | Date | Message |
|---|---|---|---|
| NS-001 | CUST-A | 2026-09-02 | My parcel has not arrived |
| NS-002 | CUST-A | 2026-09-04 | The parcel is still missing |
| NS-003 | CUST-B | 2026-09-05 | Please reset my password |
| NS-004 | CUST-C | 2026-09-07 | I was charged twice |
| NS-005 | CUST-D | 2026-10-02 | My delivery is late |
| NS-006 | CUST-B | 2026-10-04 | I cannot access my account |
| NS-007 | CUST-E | 2026-10-09 | I need help updating my address |
| NS-008 | CUST-F | 2026-10-12 | I was charged for two orders |

The project owner wants to measure performance on **customers the model has never encountered during training**.

A random row-level split could put NS-001 in training and NS-002 in testing. The model may benefit from customer-specific patterns or near-duplicate content. A grouped split keeps every record from one customer in the same partition.

For illustration only, a grouped allocation might look like this:

| Partition | Customer groups | Records |
|---|---|---|
| Training | CUST-A, CUST-B, CUST-C | NS-001, NS-002, NS-003, NS-004, NS-006 |
| Validation | CUST-D | NS-005 |
| Test | CUST-E, CUST-F | NS-007, NS-008 |

This tiny example is not large enough for reliable model evaluation. It demonstrates the principle: **the group, not the individual row, is the unit being allocated.**

If the goal were instead to predict future tickets from existing customers, a time-based strategy might be more appropriate. The correct choice depends on the deployment question.

## 9. Annotation sampling and batch design

Machine-learning partitions are not the same thing as annotation work batches.

| Sample or batch | Purpose | Handling |
|---|---|---|
| Pilot sample | Test guidelines and task design | Review carefully; revise instructions before production |
| Production batches | Complete the main annotation workload | Assign, track and version systematically |
| Overlap sample | Give the same records to multiple annotators | Measure agreement and identify ambiguous rules |
| Gold or benchmark items | Measure annotator performance against trusted answers | Restrict access to answers; do not expose labels unnecessarily |
| QA sample | Review completed work | Select using a documented review policy |
| Adjudication set | Resolve disagreements | Record the final decision and rationale |

A good batch design considers workload and task complexity, annotator skill and training, class and subgroup coverage, overlap requirements, deadlines and review capacity, record traceability, privacy and access permissions.

Do not put every gold item in a predictable position. If annotators can identify benchmark records, the benchmark may stop measuring ordinary annotation performance.

Do not use a pilot sample as an untouched final test set if its labels or findings influenced guideline development, model selection or workflow decisions.

## 10. The split manifest: making decisions reproducible

A split manifest records which record belongs to which partition and why.

| Field | Purpose |
|---|---|
| dataset_version | Identifies the source dataset version |
| record_id | Stable record identifier |
| split | training, validation, test or another approved partition |
| group_id | Group used to prevent cross-partition leakage |
| split_method | random, stratified, grouped, temporal, etc. |
| split_seed | Random seed, where applicable |
| split_version | Version of the allocation |
| created_at | Time the manifest was generated |
| exclusion_reason | Why a record was excluded, if applicable |

A manifest should not expose personal information. Use pseudonymous group identifiers where necessary and keep any re-identification key in an approved secure environment.

A reproducible process should also document the source dataset version, eligibility and exclusion rules, splitting code or procedure, random seed where applicable, group or time boundaries, label or schema version, final partition counts and integrity checks performed.

If source data changes, do not silently reuse an old manifest. Reassess the split and create a new version where required.

## 11. Split integrity checks

Before releasing partitions, verify:

1. Every eligible record is assigned exactly as intended.
2. No record ID appears in more than one mutually exclusive partition.
3. Group IDs do not cross partitions when grouped splitting is required.
4. Time boundaries are respected for temporal splitting.
5. Duplicate and near-duplicate checks have been considered.
6. Class and subgroup distributions are understood.
7. Exclusions are documented.
8. Training transformations have not been fitted using validation or test data.
9. Test labels and benchmark answers are protected.
10. Each record can be traced to its source version.

A useful high-level test is:

```python
# Illustrative Python: verify mutually exclusive record IDs
assert set(train_ids).isdisjoint(set(validation_ids))
assert set(train_ids).isdisjoint(set(test_ids))
assert set(validation_ids).isdisjoint(set(test_ids))
```

For grouped splitting:

```python
# Illustrative Python: no group appears in multiple partitions
assert set(train_groups).isdisjoint(set(validation_groups))
assert set(train_groups).isdisjoint(set(test_groups))
assert set(validation_groups).isdisjoint(set(test_groups))
```

These checks are examples, not a complete validation framework. Real workflows must also test eligibility, duplicates, time boundaries, class coverage and lineage.

## 12. Practical lab — Design the Northstar sampling and split plan

Use only synthetic records. You do not need to write code to complete this lesson.

### Part A — Define the evaluation question

Write one paragraph explaining what the proposed model should generalise to: unseen customers, future tickets from existing customers, unseen branches or locations, or another clearly defined population. Explain why the answer affects the split strategy.

### Part B — Choose a sampling strategy

Design a sample for a pilot annotation exercise. Specify the population, sample size and rationale, sampling strategy, important subgroups or rare cases, and how you will avoid presenting the pilot as representative if it is not.

### Part C — Choose the partition strategy

Choose random, stratified, grouped, time-based or cluster-based splitting. Explain why at least one alternative would be less appropriate.

### Part D — Create a split manifest

Create a synthetic manifest with at least 12 records. Include record ID, group ID, split, split method and dataset version.

### Part E — Plan annotation batches

Design one pilot batch, two production batches, an overlap sample, a QA sample and a protected benchmark or gold-item procedure. Explain who can access benchmark answers and how disagreements will be resolved.

### Part F — Leakage review

Identify at least four possible leakage risks in your proposed workflow. For each risk, document a prevention or detection measure.

### Part G — Reflection

In 100–150 words, explain why a high model score is not trustworthy if the test data has leaked into model development.

## 13. Quality checklist

- [ ] Sampling and splitting have distinct, documented purposes.
- [ ] The evaluation question is clearly defined.
- [ ] The split strategy matches the data structure and intended deployment.
- [ ] Rare classes and important subgroups are considered.
- [ ] Group or time boundaries are respected where necessary.
- [ ] Duplicate and near-duplicate leakage risks are considered.
- [ ] Preprocessing is fitted only on the appropriate development data.
- [ ] Test data is kept separate from tuning and model selection.
- [ ] Pilot, production, overlap, QA and gold samples are distinguished.
- [ ] Benchmark answers are protected.
- [ ] The split manifest records dataset version and allocation method.
- [ ] Partition integrity checks are completed.
- [ ] Exclusions and limitations are documented.
- [ ] No private or sensitive data is placed in public learning artefacts.

## 14. Knowledge check

1. What is the difference between sampling and splitting?
2. What is the purpose of a validation dataset?
3. Why should the test dataset be held back?
4. When is stratified sampling useful?
5. Why might grouped splitting be necessary when a dataset contains multiple records per customer?
6. When is time-based splitting more appropriate than random splitting?
7. Explain data leakage in your own words.
8. Give an example of target leakage.
9. Why can fitting a preprocessing transformation on the full dataset cause leakage?
10. How does a pilot annotation sample differ from a final model test set?
11. What is the purpose of a split manifest?
12. Name three checks you would perform before releasing dataset partitions.

## 15. Completion criteria

You complete this lesson when you can distinguish sampling, splitting, batching and QA sampling; explain training, validation and test roles; select and justify a splitting strategy; identify common leakage risks; design a pilot and production annotation sampling plan; create a traceable split manifest; define partition integrity checks; and explain why evaluation design must reflect intended deployment.

**Lesson deliverable:** an evaluation statement, sampling plan, split strategy, synthetic split manifest, annotation batch plan and leakage review.

## 16. Looking ahead

The next lesson will examine **annotation-ready dataset packaging and handoff**: how prepared records, schemas, instructions, metadata and task batches are organised so annotators can work consistently and downstream teams can use the results.

## 17. Further reading

- [Scikit-learn — Cross-validation](https://scikit-learn.org/stable/modules/cross_validation.html): validation strategies and cross-validation.
- [Scikit-learn — Data leakage](https://scikit-learn.org/stable/common_pitfalls.html#data-leakage): common leakage pitfalls and safer workflows.
- [Scikit-learn — Stratified sampling](https://scikit-learn.org/stable/modules/generated/sklearn.model_selection.StratifiedShuffleSplit.html): stratified splitting reference.
- [Scikit-learn — Grouped cross-validation](https://scikit-learn.org/stable/modules/cross_validation.html#cross-validation-iterators-for-grouped-data): keeping related groups together.
- [Google Machine Learning — Dataset splitting](https://developers.google.com/machine-learning/crash-course/overfitting/dividing-datasets): training, validation and test concepts.

The task brief, evaluation question, data contract and privacy requirements remain authoritative for any real project.
