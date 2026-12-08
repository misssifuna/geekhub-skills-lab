# Module 02 · Lesson 03: Data Cleaning, Transformation and Standardisation — Preparing Data Without Losing Meaning

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 02 — Data Fundamentals and Preparation  
**Lesson:** 03  
**Estimated study time:** 75–90 minutes  
**Prerequisites:** Module 02, Lessons 01–02  
**Practice data:** Synthetic examples only

## 1. Purpose

Profiling helps us understand a dataset; validation checks it against agreed requirements. This lesson addresses what happens when a dataset needs changes before annotation or analysis.

Data cleaning identifies and handles quality problems. Transformation changes data into a form suitable for a defined task. Standardisation applies consistent representations and conventions.

These activities can improve usability, but careless cleaning can destroy evidence, introduce bias or change meaning. A professional workflow preserves the original, documents every approved transformation and makes the prepared output reproducible.

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Distinguish cleaning, transformation and standardisation.
2. Preserve raw source data while creating a controlled working copy.
3. Handle missing, duplicated, inconsistent and malformed values according to documented rules.
4. Apply safe text, date, category and numeric transformations.
5. Distinguish harmless formatting differences from meaningful differences.
6. Record transformations, exceptions and exclusions in a cleaning log.
7. Revalidate the prepared dataset and explain its limitations.

## 3. Three related activities

| Activity | Meaning | Example |
|---|---|---|
| Cleaning | Detecting and addressing data-quality problems | Flagging a blank message |
| Transformation | Changing representation or structure for a task | Splitting a timestamp into date and time fields |
| Standardisation | Applying one agreed convention consistently | Representing dates as YYYY-MM-DD |

The same operation may be described differently depending on its purpose. Converting all dates to ISO format is a transformation that also standardises representation.

**The governing rule:** change data only when the requirement and intended meaning are understood.

## 4. Protect the source before changing anything

A safe preparation workflow separates at least three assets:

1. **Raw source:** the received data, preserved unchanged and access-controlled.
2. **Working copy:** the environment where approved cleaning and transformations occur.
3. **Prepared output:** the version that passes the relevant release checks and is supplied for annotation or analysis.

Never overwrite the only copy of the source. Preserve source identifiers and retain a link between every prepared record and its source record.

A simple lineage structure might include:

| Field | Purpose |
|---|---|
| source_record_id | Identifier from the received data |
| prepared_record_id | Identifier in the prepared dataset |
| source_version | Version of the original dataset |
| preparation_version | Version of the preparation process |
| transformation_run_id | Identifies the run that produced the output |

For sensitive datasets, store lineage metadata in an approved secure system. Do not expose personal data in public logs or repositories.

## 5. Common cleaning decisions

### 5.1 Missing values

A missing value may be represented as an empty cell, NULL, an empty string, whitespace, or a special marker such as N/A. These representations are not always equivalent.

First determine whether the field is required for the intended task.

Possible actions include:
- Leave the value missing and record it.
- Recover it from an authorised source.
- Mark the record for review.
- Exclude the record if the approved policy permits it.
- Use an explicit missing-value category only when the schema defines one.

Do not replace a missing message with invented text. Do not replace every missing numeric value with zero: zero is a real value and may have a different meaning from “unknown”.

### 5.2 Duplicate records

Distinguish:
- **Exact duplicate rows:** every relevant field is identical.
- **Duplicate identifiers:** two records share an ID that should be unique.
- **Repeated content:** different records contain the same text.
- **Near-duplicates:** records are similar but not identical.

These require different investigations. Two customers can send the same message. Removing one because its text repeats could erase a genuine event.

Do not deduplicate automatically until the project defines the duplicate key, scope and disposition rule. Preserve a record of any approved merge or exclusion.

### 5.3 Whitespace and text normalisation

Common safe operations may include trimming leading/trailing whitespace or normalising line endings. But even seemingly simple text operations can change meaning.

Consider the original message: “I did NOT receive the parcel.” A careless process that removes or alters the negation could communicate the opposite meaning.

For annotation tasks, preserve the original text. If normalised text is useful for search or a model pipeline, store it as a separate derived field.

Do not automatically remove punctuation, emojis, accents, repeated characters, casing or stop words. These may carry sentiment, emphasis, identity or task-relevant information.

### 5.4 Dates and times

Date conversion requires a known source convention, timezone and intended granularity.

For example, 03/04/2026 could mean 3 April or 4 March. It must not be converted by guessing.

A robust process:
1. Confirm the source date convention.
2. Confirm timezone where timestamps are involved.
3. Parse values using an explicit format.
4. Validate that parsed values fall within expected bounds.
5. Store the standardised value.
6. Preserve the original value and conversion rule.

Example:

| Original | Confirmed convention | Standardised |
|---|---|---|
| 2026-10-01 | ISO date | 2026-10-01 |
| 01/10/2026 | DD/MM/YYYY | 2026-10-01 |
| 10/01/2026 | MM/DD/YYYY | 2026-10-01 |

The second and third examples happen to resolve to the same date under their respective confirmed conventions; without that confirmation, conversion would be unsafe.

### 5.5 Categories and spelling variants

A controlled mapping can standardise equivalent category values, but only after the data owner approves it.

| Source value | Standard value |
|---|---|
| WhatsApp | whatsapp |
| WHATSAPP | whatsapp |
| whats app | whatsapp |

Do not map values merely because they look similar. “web chat” and “website form” may represent different channels. Keep the original category in a source field and record the mapping version.

### 5.6 Numeric values and units

Before changing numeric data, establish:
- expected type;
- allowed range;
- unit;
- decimal convention;
- whether rounding is permitted;
- treatment of missing or sentinel values.

For example, 1.5 kilograms and 1500 grams represent the same quantity, but the values are not interchangeable unless units are known. Do not remove a currency symbol and assume all amounts use the same currency.

## 6. Standardisation without erasing meaning

Standardisation is useful when multiple representations are intended to mean the same thing. It is dangerous when distinct meanings are collapsed.

Potentially safe, subject to the project contract:
- consistent date representation;
- agreed category codes;
- consistent line endings;
- consistent units after unit verification;
- canonical field names in a prepared export.

Operations requiring caution:
- lowercasing all text;
- stripping punctuation;
- translating messages;
- removing emojis;
- merging similar categories;
- rounding measurements;
- replacing missing values with a default.

For natural-language annotation, original wording is often the evidence annotators need. Keep source text immutable and create a separate derived field if a transformation is approved.

## 7. Worked example: prepare a synthetic support dataset

A fictional project owner has approved these rules:
- preserve the original message;
- trim leading and trailing whitespace in a separate message_clean field;
- standardise channel values using an approved mapping;
- convert dates only where the source format is confirmed;
- do not infer missing message content;
- investigate duplicate IDs; do not delete records automatically.

### 7.1 Source sample

| ID | Message | Channel | Date |
|---|---|---|---|
| GH-CLEAN-001 |  Where is my order?  | Chat | 2026-10-01 |
| GH-CLEAN-002 | I was charged twice. | EMAIL | 2026-10-01 |
| GH-CLEAN-003 | My parcel is late 😟 | whats app | 01/10/2026 |
| GH-CLEAN-004 | *(blank)* | web | 2026-10-02 |
| GH-CLEAN-005 | I did NOT receive it. | chat | 2026-10-02 |
| GH-CLEAN-005 | Can I update my address? | web | 2026-10-03 |

Assume the owner confirms that the slash date uses DD/MM/YYYY and approves the channel mapping Chat → chat, EMAIL → email, whats app → whatsapp.

### 7.2 Proposed prepared fields

| Source ID | message_original | message_clean | channel_clean | date_clean | Preparation note |
|---|---|---|---|---|---|
| GH-CLEAN-001 | Original retained | Where is my order? | chat | 2026-10-01 | Trimmed outer whitespace |
| GH-CLEAN-002 | Original retained | I was charged twice. | email | 2026-10-01 | Channel standardised |
| GH-CLEAN-003 | Original retained | My parcel is late 😟 | whatsapp | 2026-10-01 | Confirmed date conversion; emoji preserved |
| GH-CLEAN-004 | Blank retained | Blank | web | 2026-10-02 | Held for missing message |
| GH-CLEAN-005 | Original retained | I did NOT receive it. | chat | 2026-10-02 | Duplicate ID investigation required |
| GH-CLEAN-005 | Original retained | Can I update my address? | web | 2026-10-03 | Duplicate ID investigation required |

This illustrates a critical principle: cleaning does not automatically resolve every issue. The blank message remains blank, and both duplicate-ID records remain available for investigation. The source is not silently overwritten.

### 7.3 Cleaning log

| Log ID | Record | Operation | Reason | Result |
|---|---|---|---|---|
| CL-001 | GH-CLEAN-001 | Trim outer whitespace in derived field | Approved text rule | Complete |
| CL-002 | GH-CLEAN-002 | Map EMAIL to email | Approved channel mapping v1 | Complete |
| CL-003 | GH-CLEAN-003 | Map whats app to whatsapp | Approved channel mapping v1 | Complete |
| CL-004 | GH-CLEAN-003 | Parse DD/MM/YYYY date | Owner confirmed source convention | Complete |
| CL-005 | GH-CLEAN-004 | No imputation | Message content unavailable | Held |
| CL-006 | Both GH-CLEAN-005 rows | Investigate duplicate ID | Uniqueness rule | Open |

### 7.4 Revalidate the output

After transformations, rerun relevant checks:
- Are all required fields still present?
- Did any transformation create a duplicate or invalid value?
- Are all channel values in the approved vocabulary?
- Are standardised dates valid and within range?
- Does each prepared record retain source lineage?
- Is the original message preserved?
- Are held records clearly separated from release-ready records?

A transformation is not complete merely because the output looks neat. It is complete when its result is verified against the requirements.

## 8. Transformation functions and reproducibility

A transformation should be described so another authorised team member can reproduce it.

A useful transformation specification records:
- input field;
- output field;
- operation;
- conditions;
- reference mapping or configuration version;
- treatment of exceptions;
- expected output type;
- test examples.

Example:

| Item | Specification |
|---|---|
| Input | channel |
| Output | channel_clean |
| Operation | Trim outer whitespace, apply approved case and mapping rules |
| Mapping version | channel-map-v1 |
| Unknown value | Flag; do not guess |
| Source preservation | Keep channel unchanged |
| Test | “ EMAIL ” becomes “email” only if whitespace/case normalisation is approved |

For repeatable work, scripts and configuration should be version-controlled. Keep credentials and private data out of source control. Test transformation logic on synthetic examples before applying it to production data.

## 9. Common mistakes to avoid

1. **Over-cleaning:** removing punctuation, emojis or casing that matter to annotation.
2. **Silent imputation:** filling missing values without an approved method.
3. **Destructive editing:** overwriting the raw source.
4. **Unjustified deduplication:** deleting repeated content that represents separate events.
5. **Guessing dates or units:** converting ambiguous values without confirmation.
6. **Untracked mappings:** changing categories without a versioned reference table.
7. **Ignoring exceptions:** forcing every record through a transformation even when it does not fit.
8. **Skipping revalidation:** assuming a successful script guarantees a valid output.
9. **Losing lineage:** making it impossible to trace prepared records back to source records.
10. **Leaking data:** placing sensitive examples in logs, notebooks or public repositories.

## 10. Practical lab — Prepare the Northstar dataset

Use the synthetic records from Module 02, Lesson 02 and the data contract defined there. Do not use real customer information.

### Part A — Define the preparation policy

Write a short policy that specifies:
- which fields must remain unchanged;
- which transformations are approved;
- which values may be mapped;
- which issues require human review;
- what must be held or escalated;
- how source lineage will be preserved.

### Part B — Create a transformation specification

Define at least five operations. Include:
- trimming outer whitespace in a derived text field;
- standardising approved channel variants;
- handling confirmed date formats;
- preserving missing messages;
- handling duplicate identifiers without automatic deletion.

For each operation, provide an input, output, rule, exception behaviour and test example.

### Part C — Prepare a sample

Create a prepared version of at least six synthetic records. Keep original values alongside derived values. Include at least:
- one normalised text field;
- one category mapping;
- one missing-value case;
- one ambiguous or unresolved case;
- one duplicate-ID investigation.

### Part D — Write the cleaning log

Record every change or decision. Include a reason and outcome. “Cleaned data” is not a sufficient description.

### Part E — Revalidate

Apply the relevant Module 02 Lesson 02 rules to your prepared output. Report checks passed, warnings, failures, records held and remaining limitations.

### Part F — Reflection

In 100–150 words, explain how preserving raw data and lineage protects annotation quality and makes the work auditable.

## 11. Quality checklist

- [ ] The original source is preserved unchanged.
- [ ] A separate working copy and prepared output are identifiable.
- [ ] Every transformation has an approved purpose.
- [ ] Original and derived values are distinguishable.
- [ ] Missing values are not silently invented or replaced.
- [ ] Duplicate content is distinguished from duplicate identity.
- [ ] Dates, times, units and numeric formats are interpreted using confirmed rules.
- [ ] Text transformations preserve meaning and annotation evidence.
- [ ] Category mappings are approved and versioned.
- [ ] Exceptions are held or escalated rather than forced through.
- [ ] Cleaning actions are recorded in a log.
- [ ] Prepared records retain source lineage.
- [ ] Validation is rerun after transformation.
- [ ] Sensitive data and credentials are kept out of public artefacts.

## 12. Knowledge check

1. How do cleaning, transformation and standardisation differ?
2. Why should raw source data be preserved?
3. Why is replacing a missing numeric value with zero potentially misleading?
4. What is the difference between repeated content and a duplicate identifier?
5. Why should original and normalised text be stored separately for annotation?
6. What must be known before converting an ambiguous date?
7. Why must units be confirmed before numeric conversion?
8. What is a transformation log, and what should it contain?
9. Why should unknown category values be flagged rather than guessed?
10. What is data lineage?
11. Why should validation be rerun after transformations?
12. Give an example of a transformation that could accidentally change the meaning of a message.

## 13. Completion criteria

You complete this lesson when you can:
- explain the difference between cleaning, transformation and standardisation;
- preserve raw data and create a traceable prepared copy;
- define safe handling for missing, duplicate and inconsistent values;
- specify text, date, category and numeric transformations;
- document operations and exceptions in a cleaning log;
- revalidate the prepared dataset;
- explain how careless cleaning can introduce data loss or bias.

**Lesson deliverable:** a preparation policy, transformation specification, prepared synthetic sample, cleaning log and post-transformation validation report.

## 14. Looking ahead

The next lesson will examine **dataset splitting, sampling and preparation for annotation and machine learning**. We will explore how to create useful subsets, avoid leakage, preserve coverage and understand why training, validation and test data must be separated carefully.

## 15. Further reading

- [Pandas — Working with missing data](https://pandas.pydata.org/docs/user_guide/missing_data.html) — missing-value representations and operations.
- [Pandas — Duplicate labels](https://pandas.pydata.org/docs/user_guide/duplicates.html) — identifying and handling duplicate labels.
- [OpenRefine documentation](https://openrefine.org/docs) — reproducible data cleaning and transformation workflows.
- [W3C PROV Overview](https://www.w3.org/TR/prov-overview/) — provenance concepts for tracing data and transformations.
- [Great Expectations documentation](https://docs.greatexpectations.io/) — validating data after preparation.

The project brief, approved data contract, privacy requirements and source-owner decisions remain authoritative for any real dataset.
