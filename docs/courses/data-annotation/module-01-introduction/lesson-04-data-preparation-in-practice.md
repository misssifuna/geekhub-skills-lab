# Module 01 · Lesson 04: Data Preparation in Practice — Cleaning, Validation, Deduplication and Dataset Splitting

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** Introduction to Data Annotation  
**Lesson:** 04  
**Estimated study time:** 75–90 minutes  
**Prerequisites:** Lessons 01–03

## 1. Learning objectives

By the end of this lesson, you should be able to:

1. Explain why datasets must be prepared before annotation.
2. Distinguish data cleaning, validation, standardisation and transformation.
3. Identify exact and potential duplicates without deleting records blindly.
4. Apply simple validation rules to fields and records.
5. Describe safe handling of missing, inconsistent and invalid values.
6. Explain dataset splitting and the difference between training, validation and test sets.
7. Maintain a preparation log and preserve original source data.

## 2. Why prepare data before annotation?

Imagine receiving 5,000 customer messages to classify. Some are repeated, some are blank, some contain broken characters, and some have dates in different formats. If you start annotating immediately, you may waste time, create inconsistent labels or introduce errors into the final dataset.

**Data preparation** is the controlled process of inspecting and organising data so it is suitable for a particular task.

Preparation is task-dependent. A missing customer age may not matter when classifying the sentiment of a message. A missing image may make an image-classification record unusable. Never assume that every unusual value is an error.

A sound preparation workflow is:

1. Confirm the task, scope and permissions.
2. Preserve an untouched copy of the source.
3. Profile the data to understand its structure and condition.
4. Identify quality issues.
5. Apply only authorised cleaning or transformations.
6. Validate the prepared data.
7. Split the dataset when the project requires separate model-development sets.
8. Document decisions and package the prepared data.

## 3. Key terms

| Term | Meaning | Example |
|---|---|---|
| Data cleaning | Detecting and handling errors or unsuitable values | Flagging a blank message |
| Validation | Checking whether data follows defined rules | Confirming dates use an accepted format |
| Standardisation | Representing equivalent values consistently | Nairobi, nairobi, NAIROBI |
| Transformation | Converting data into a form needed for a task | Converting a date to ISO format |
| Deduplication | Identifying and resolving duplicate records under approved rules | Reviewing repeated message IDs |
| Data profiling | Summarising the structure and quality of a dataset | Counting missing values |
| Data leakage | Information from outside the permitted training data influencing model training or evaluation | A near-identical record appearing in both training and test sets |

Cleaning and transformation are not permission to rewrite history. Preserve source values and document any approved changes.

## 4. Start with a data inventory and profile

Before changing anything, establish what you have.

A basic data inventory can record:

- Dataset name and version.
- Source and collection date.
- File names and formats.
- Number of records and fields.
- Unique identifier field.
- Data owner and permitted purpose.
- Applicable consent, licence and access restrictions.
- Known limitations.

A simple profile can include:

- Total record count.
- Missing-value count by field.
- Number of unique identifiers.
- Duplicate identifier count.
- Distinct values in categorical fields.
- Minimum and maximum values for numeric or date fields.
- Files that fail to open or parse.

Do not expose confidential records in a report when aggregate counts will do.

## 5. Missing values: identify before deciding

A missing value may appear as an empty cell, NULL, N/A, Unknown, a dash or a field omitted from a JSON record. These representations are not always equivalent.

For each missing value, ask:

1. Is this field required for the annotation task?
2. Does the project define an approved missing-value representation?
3. Can the value be recovered from an authorised source?
4. Would filling it in introduce an unsupported assumption?
5. Should the record be retained, flagged, excluded or escalated?

**Never invent a missing value.** Do not replace a blank with a guess. If the project permits a placeholder such as UNKNOWN, apply it consistently and retain a record of the original state.

Example:

| ID | Message | Language |
|---|---|---|
| GH701 | I need help with my order. | English |
| GH702 | Je voudrais suivre mon colis. | French |
| GH703 | Please contact me. | *(blank)* |

If the task is message-intent classification, GH703 may still be usable. If the task requires language labels, the language field needs an approved review or detection process. The correct decision depends on the task instructions.

## 6. Duplicates: detect carefully

A duplicate is a record that repeats another record according to a defined identity rule. Two records that look similar are not necessarily duplicates.

### Common types

- **Exact duplicate:** all relevant field values are identical.
- **Duplicate identifier:** two records share an ID that should be unique.
- **Near duplicate:** records differ slightly, perhaps due to punctuation, spelling or formatting.
- **Legitimate repeated event:** the same customer performs the same action more than once; these may be separate valid records.

### A safe review process

1. Identify the field or combination of fields that defines record identity.
2. Find repeated identifiers or matching content.
3. Compare timestamps, source references and other context.
4. Mark suspected duplicates for review.
5. Follow the project owner's retention and deduplication rules.
6. Record which records were retained, linked, excluded or merged and why.

Do not delete records solely because their text is identical. Two customers may independently send the same common phrase. In event data, two identical-looking events may have occurred at different times.

## 7. Validation: define rules and test them

Validation checks whether data meets requirements. Rules should be written down before being applied.

Examples:

| Field | Example validation rule |
|---|---|
| record_id | Must be present and unique |
| message | Must not be blank for a text-classification task |
| registration_date | Must be a valid date in an accepted format |
| rating | Must be a whole number from 1 to 5 |
| service_category | Must match one of the approved schema labels |
| image_path | Referenced file must exist and open |

Validation outcomes can be:

- **Pass:** record satisfies the rule.
- **Warning:** unusual value that may be valid but needs attention.
- **Fail:** record violates a required rule.
- **Not applicable:** rule does not apply to this record.

A validation failure does not automatically mean delete the record. It means investigate and apply the documented policy.

## 8. Standardisation and transformation

Standardisation makes equivalent representations consistent. It should preserve meaning.

Examples:

| Original values | Possible standard form |
|---|---|
| Nairobi, nairobi, NAIROBI | Nairobi |
| 15/10/2026, 2026-10-15 | 2026-10-15 |
| M-Pesa, Mpesa, M Pesa | A project-approved spelling |

Before standardising:

- Confirm that the values mean the same thing.
- Check the project's conventions.
- Preserve the original value in a raw/source field when appropriate.
- Record the transformation and its rule.
- Avoid changing a value where the distinction could matter.

For example, US could mean the United States, but it might also be an internal code. Do not expand it without context.

## 9. A worked preparation example

Use this fictional dataset:

| ID | Customer | Service | Location | Registration date |
|---|---|---|---|---|
| GH801 | Mary | Web design | Kitale | 2026-10-01 |
| GH802 | Peter | SEO | Eldoret | 2026-10-03 |
| GH803 | Jane | Data research | Nairobi | 2026-10-04 |
| GH804 | David | SEO | Eldoret | 2026-10-03 |
| GH805 | Mary | Web design | Kitale | 2026-10-01 |
| GH806 | Ann | Social media | *(blank)* | 01/10/2026 |

### Step 1 — Profile

- Six records.
- Five fields including the ID.
- One blank location.
- Two date representations.
- GH801 and GH805 have identical visible values apart from their IDs.

### Step 2 — Investigate

GH801 and GH805 are possible duplicates, but the IDs differ. We do not know whether they represent a repeated registration or an accidental duplicate. Flag them for investigation rather than deleting one.

GH806 has a missing location. The record may still be useful for service classification.

The date 01/10/2026 is ambiguous across date conventions. It may mean 1 October or 10 January. Do not convert it until the source convention is confirmed.

### Step 3 — Propose controlled actions

| Record/field | Observation | Proposed action |
|---|---|---|
| GH801 and GH805 | Matching visible details | Flag as possible duplicate; check source |
| GH806 location | Missing | Retain and flag if location is not essential |
| GH806 registration date | Ambiguous format | Check source convention before conversion |

### Step 4 — Validate again

After authorised changes, rerun the same profile and validation checks. Confirm that the number of records changed only where documented, required fields meet the rules, and no source information has been silently lost.

## 10. Dataset splitting: training, validation and test sets

Some annotation projects prepare data that will be used to train and evaluate machine-learning models. In those cases, the dataset may be divided into separate subsets.

- **Training set:** used to teach the model patterns from examples.
- **Validation set:** used during model development to compare approaches and tune settings.
- **Test set:** held back to provide a final evaluation on data not used for training or tuning.

A common illustrative split is 70% training, 15% validation and 15% test. This is not a universal rule. The appropriate proportions depend on dataset size, task, class balance and project design.

### Important safeguards

- Keep the test set separate until final evaluation.
- Avoid placing duplicates or near-duplicates across different splits.
- Where records belong to the same person, customer, device or conversation, consider grouping them so related records stay in one split.
- Use stratified splitting when appropriate to preserve the distribution of important classes.
- For time-dependent prediction tasks, a chronological split may be more appropriate than random splitting.
- Do not use test-set labels to tune the model.
- Document the split method, random seed where relevant, date and dataset version.

**Why does this matter?** If nearly identical records appear in both training and test sets, the evaluation can look better than the model's real ability to generalise. This is one form of data leakage.

For annotation-only projects that do not train or evaluate a model, a train/validation/test split may not be needed. Follow the brief rather than splitting data automatically.

## 11. Preparation log and audit trail

A preparation log records what was checked and what happened. A simple format is:

| Date | Dataset version | Record/field | Issue | Action | Reason | Reviewer |
|---|---|---|---|---|---|---|
| 2026-10-20 | v1 | GH806/location | Missing value | Flagged | Location not required for current task | Reviewer 01 |

For a real project, use the actual date, authorised staff identifiers and approved storage location. The example above is fictional.

A good audit trail should make it possible for another authorised person to understand:

- What the source data looked like.
- Which rules were applied.
- What changed and what did not.
- Who performed and reviewed the work.
- Which dataset version was used downstream.

## 12. Practical lab — Prepare a mini dataset

Use this fictional dataset:

| ID | Message | Date | Rating |
|---|---|---|---|
| GH901 | My parcel has not arrived. | 2026-10-12 | 1 |
| GH902 | Excellent support, thank you. | 2026-10-13 | 5 |
| GH903 | My parcel has not arrived. | 2026-10-12 | 1 |
| GH904 | Please call me about my order. | *(blank)* | 4 |
| GH905 | The app keeps closing. | 13/10/2026 | 6 |
| GH906 | *(blank)* | 2026-10-14 | 3 |

Assume the task is to classify the intent of each customer message. The accepted rating range is 1–5. The project has not yet supplied a date convention for slash-formatted dates.

### Part A — Profile the dataset

1. How many records and fields are present?
2. Which fields contain missing values?
3. Which records may be duplicates?
4. Which values may fail validation?
5. What information would you want from the project owner before cleaning?

### Part B — Write preparation decisions

For each issue you identify, state:

- Record and field.
- Issue type.
- Proposed action: retain, standardise, flag, exclude or escalate.
- Reason for your decision.

Do not actually delete or invent data. This is a decision exercise.

### Part C — Validation rules

Write at least four validation rules for this dataset. Include a rule for the ID, message, date and rating fields.

### Part D — Dataset splitting

Imagine the prepared dataset will later be used to train and evaluate a model.

1. Explain the purpose of training, validation and test sets.
2. Why should GH901 and GH903 be investigated before splitting?
3. What could go wrong if near-duplicate messages appear in both training and test sets?
4. Would you automatically use a 70/15/15 split for every project? Explain.

## 13. Knowledge check

1. What is the difference between data cleaning and validation?
2. Why should a suspected duplicate be reviewed before deletion?
3. Give two examples of validation rules.
4. Why should the original source data be preserved?
5. What is standardisation?
6. When can a missing value be acceptable?
7. What is the purpose of a validation set?
8. What is data leakage, and how can duplicate records contribute to it?
9. Why might a chronological split be preferable for some tasks?
10. Does every annotation project need a train/validation/test split? Explain.

## 14. Professional preparation checklist

- [ ] I understand the annotation task and its required fields.
- [ ] I have confirmed data permissions and handling requirements.
- [ ] The original source data is preserved.
- [ ] I have profiled the dataset before changing it.
- [ ] Missing values are identified and handled according to the brief.
- [ ] Suspected duplicates are reviewed using an explicit identity rule.
- [ ] Validation rules are documented and tested.
- [ ] Standardisation preserves meaning and is traceable.
- [ ] Any exclusions or transformations are recorded.
- [ ] Dataset splits, if required, prevent leakage.
- [ ] The prepared dataset has been checked again.
- [ ] The dataset version and preparation log are retained.

## 15. Lesson completion criteria

You complete this lesson when you can:

- Profile a small dataset and identify quality issues.
- Propose safe actions for missing, duplicate, inconsistent and invalid values.
- Write basic validation rules.
- Explain training, validation and test sets.
- Identify a potential data-leakage risk.
- Document preparation decisions in a clear log.

**Next lesson:** Module 01 · Lesson 05 — Annotation Schemas and Guidelines: Defining Labels, Rules and Edge Cases.
