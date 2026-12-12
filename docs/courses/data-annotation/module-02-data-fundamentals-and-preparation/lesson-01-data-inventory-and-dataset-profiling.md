# Module 02 · Lesson 01: Data Inventory and Dataset Profiling — Understanding What You Have Before You Annotate

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 02 — Data Fundamentals and Preparation  
**Lesson:** 01  
**Estimated study time:** 75–90 minutes  
**Prerequisites:** Module 01, especially Lessons 03, 04 and 10  
**Practice data:** Synthetic examples only

## 1. Purpose

In Module 01, you learned what data is, how datasets are structured, and why preparation must happen before annotation. You also saw how a preparation log helps preserve decisions.

This module takes those ideas further. Before cleaning, transforming or annotating a dataset, a data professional should establish exactly what has been received, where it came from, what it contains, what restrictions apply, and whether it is suitable for the intended task.

This first lesson focuses on two connected activities:

- **Data inventory:** documenting the assets, files, sources, permissions and structure received.
- **Dataset profiling:** examining the dataset's characteristics and quality using counts, summaries and targeted inspection.

The objective is not to make the data look tidy at any cost. It is to understand the data well enough to make safe, evidence-based preparation decisions.

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Explain the difference between a data inventory and a dataset profile.
2. Create a basic inventory for a dataset received from a project owner.
3. Profile records, fields, formats, missing values and distinct values.
4. Distinguish an observed data issue from an assumption about what the data should contain.
5. Identify provenance, licensing, privacy and access questions that must be resolved.
6. Use sampling appropriately when a dataset is too large for complete manual inspection.
7. Write a concise dataset profile and readiness assessment before annotation begins.

## 3. Start with the project, not the spreadsheet

Imagine GeekHub receives a folder containing several thousand customer-support messages. The project owner says:

> "Please categorise these messages so we can understand why customers contact our support team."

That sentence tells us the broad purpose, but it does not establish whether the data is ready.

Before opening every record, ask:

- Who supplied the data, and who owns it?
- What system or process produced it?
- What period does it cover?
- What population or activity does it represent?
- What formats and modalities are included?
- What fields are present?
- Are there identifiers linking records to people, accounts or other systems?
- What uses are authorised?
- Are there licence, consent, privacy, retention or access restrictions?
- What does the project need the annotated dataset to support?

A dataset can be technically readable but unsuitable for the intended purpose. For example, a collection of support messages from one week may not represent seasonal issues across an entire year.

**Key principle:** establish the dataset's identity, origin, scope and permitted use before deciding how to prepare it.

## 4. Data inventory: what did we receive?

A **data inventory** is a structured record of the data assets available to a project. It describes what exists and where it came from.

A basic inventory should include:

| Inventory item | What to record |
|---|---|
| Dataset name | A clear project or collection name |
| Dataset identifier | A stable internal reference |
| Version | The supplied version or release |
| Source | System, organisation, repository or collection process |
| Owner/contact | Authorised data owner or project contact |
| Collection period | Dates covered by the data |
| File manifest | File names, formats and approximate sizes |
| Record count | Number of records or media items |
| Fields/features | Available columns, keys or attributes |
| Modality | Text, image, audio, video or structured data |
| Language/region | Where relevant and known |
| Licence/permission | Conditions governing access and use |
| Restrictions | Privacy, confidentiality, retention or redistribution limits |
| Intended use | The task the data is authorised to support |
| Known limitations | Gaps, exclusions or collection biases |

An inventory does not need to be complicated. A small project may use a spreadsheet or a README file. A large project may use a data catalogue or a dedicated data-management system.

### 4.1 Provenance: where did the data come from?

**Data provenance** is information about the origin and history of data. It helps answer:

- Who collected or created it?
- When and how was it collected?
- Has it been transformed?
- Which source or upstream dataset does it depend on?
- Which licence or permission applies?
- Which version is being used?

Provenance matters because a label or model result is only as trustworthy as the data and process behind it.

Do not write "public dataset" as if that automatically means "free for every use". Public accessibility, copyright permission, privacy permission and permission for commercial use are different questions.

### 4.2 File manifest

A file manifest lists the files that belong to a dataset release. It can record each file's name, format, size, role and checksum where appropriate.

Example:

| File | Format | Role | Expected handling |
|---|---|---|---|
| support_messages.csv | CSV | Source records | Preserve original |
| source_notes.md | Markdown | Collection notes | Review provenance |
| label_schema.json | JSON | Annotation structure | Version and validate |
| README.md | Markdown | Dataset description | Review limitations and permitted use |

The manifest helps detect missing files, unexpected additions and accidental mixing of dataset versions.

## 5. Dataset profiling: what does the data look like?

A **dataset profile** is a summary of a dataset's structure, contents and observable quality characteristics.

Profiling can be automated, manual or a combination of both. It should happen before major cleaning or transformation.

A useful profile examines several dimensions.

### 5.1 Structural profile

Check:

- Number of files.
- Number of records.
- Number of fields or features.
- Field names and data types.
- Nested structures, if present.
- Whether the expected identifier field exists.
- Whether the files can be opened and parsed.

### 5.2 Completeness profile

Check how much information is missing.

A simple missing-value rate is:

\[
\text{Missing rate} = \frac{\text{Missing values}}{\text{Expected values}} \times 100
\]

If 8 records should each have a message and one message is blank:

\[
\frac{1}{8} \times 100 = 12.5\%
\]

A missing value is not automatically an error. Its importance depends on the task. A missing language field may not prevent intent classification if the message is understandable; a missing image may prevent image classification.

### 5.3 Uniqueness profile

Check:

- Whether identifiers are present.
- Whether identifiers are unique when they are supposed to be.
- Whether exact duplicate rows exist.
- Whether repeated content may represent legitimate separate events.
- Whether near-duplicates require review.

A repeated message is not necessarily a duplicate record. Two people can independently write "Where is my order?" Preserve the distinction between repeated content and duplicated identity.

### 5.4 Validity and consistency profile

Check whether values follow known rules and whether equivalent values are represented consistently.

Examples:

- A rating expected to be between 1 and 5 contains 6.
- A date field contains several formats.
- A category contains an unexpected value.
- A required text field is blank.
- A media path points to a file that is not present.

Do not call a value invalid merely because it is unfamiliar. First establish the field definition and permitted values. If the project has not supplied a channel dictionary, for example, WhatsApp may be an unmapped value rather than an invalid value.

### 5.5 Distribution profile

Summarise how values are distributed.

Examples:

- Number of records per source channel.
- Number of messages per language.
- Number of records per month.
- Frequency of each category after annotation.
- Image counts by file type or resolution.

Distribution checks can reveal imbalance. If 95% of a dataset comes from one channel, the dataset may not represent other channels well.

A distribution is a description of the data received; it is not automatically evidence of the wider population's true distribution.

### 5.6 Representativeness and coverage

Ask whether the dataset covers the population, period, locations, languages, devices or situations relevant to the intended use.

For example:

- Does a customer-support dataset include only email, while the intended system must also handle chat?
- Does an audio dataset contain only one accent when the intended service must support many?
- Does an image dataset contain daylight photographs but no night-time conditions?
- Were records collected during a promotional period that may distort normal demand?

A dataset can contain thousands of records and still have poor coverage.

## 6. Worked example: inventory and profile a synthetic dataset

A fictional retailer, **Northstar Learning Store**, supplies eight records for a customer-support intent project. The data below is synthetic and created only for this lesson.

### 6.1 Source sample

| Record ID | Message | Channel | Created date | Language |
|---|---|---|---|---|
| GH-PROF-001 | Where is my order? | chat | 2026-10-01 | en |
| GH-PROF-002 | I was charged twice. | email | 2026-10-01 | en |
| GH-PROF-003 | Can I pay by M-Pesa? | web | 2026-10-02 | en |
| GH-PROF-004 | My parcel arrived damaged. | chat | 2026-10-02 | en |
| GH-PROF-005 | I cannot sign in. | web | 2026-10-03 | *(blank)* |
| GH-PROF-006 | Thank you for the quick help. | email | 2026-10-03 | en |
| GH-PROF-007 | Where is my order? | chat | 01/10/2026 | en |
| GH-PROF-008 | *(blank)* | WhatsApp | 2026-10-04 | en |

Assume the project owner has supplied this CSV as a pilot sample. The owner has not yet supplied a data dictionary, date-format convention or formal channel list.

### 6.2 A compact inventory

| Inventory field | Observed information |
|---|---|
| Dataset name | Northstar support-message pilot |
| Dataset ID | NS-SUPPORT-SYN-01 |
| Version | 0.1 |
| Source | Supplied by fictional project owner |
| Format | CSV |
| Records | 8 |
| Fields | 5 |
| Modality | Text with record metadata |
| Collection period | Dates shown in the sample; date convention needs confirmation |
| Permission | Must be confirmed in a real project |
| Known limitations | Small sample; missing values; date-format and channel questions |

Notice the distinction between an observation and a confirmation. We know the file has eight rows in this exercise. We do not know the actual collection system, licence or permission merely from looking at the rows.

### 6.3 Profile findings

| Check | Finding | Interpretation |
|---|---|---|
| Record count | 8 | Small pilot sample |
| Identifier completeness | 8 of 8 | All IDs are present |
| Identifier uniqueness | 8 unique IDs | No duplicate IDs observed |
| Message completeness | 7 of 8 | GH-PROF-008 has a blank message |
| Language completeness | 7 of 8 | GH-PROF-005 has no language value |
| Message repetition | Two identical message texts | GH-PROF-001 and GH-PROF-007 need context review |
| Date representation | Two formats | Confirm the slash-date convention |
| Channel values | chat, email, web, WhatsApp | Confirm that all values are recognised |
| Label distribution | No labels yet | Expected before annotation |

### 6.4 Interpret without overclaiming

**Finding 1 — GH-PROF-008 has no message.**

This is a confirmed completeness issue for a text-intent task. We should flag the record and ask whether the source message can be recovered. We must not invent a message.

**Finding 2 — GH-PROF-001 and GH-PROF-007 have identical message text.**

This is a repeated-content observation, not proof of a duplicate record. The different IDs could represent two genuine customer contacts. Compare source references and timestamps if authorised.

**Finding 3 — GH-PROF-007 uses 01/10/2026.**

This is a date-format ambiguity. It could mean 1 October or 10 January depending on the convention. Do not convert it until the source convention is confirmed.

**Finding 4 — GH-PROF-005 has a missing language value.**

If the task is to classify the message's intent and the message is understandable, this missing metadata may not prevent annotation. If the project also requires language classification, it needs a defined process.

**Finding 5 — WhatsApp appears as a channel.**

We cannot call it invalid because no permitted channel list was supplied. Record it as an observed value and ask the owner to confirm the channel dictionary.

### 6.5 Readiness assessment

A readiness assessment summarises whether the dataset can proceed, and under what conditions.

For this sample:

- **Ready for controlled inspection:** yes.
- **Ready for unrestricted full annotation:** not yet.
- **Issues to resolve or document:** blank message, date convention, repeated-message investigation, channel vocabulary and permission/provenance confirmation.
- **Potentially usable records:** records with complete messages may be usable for a pilot once the project rules and permissions are approved.

A readiness decision should be proportionate. One blank record does not automatically make every other record unusable.

## 7. Sampling when a dataset is large

Profiling a small dataset may allow you to inspect every record. A dataset with millions of records requires a more deliberate approach.

Common sampling approaches include:

| Method | How it works | Useful when |
|---|---|---|
| Random sample | Select records randomly from the dataset | You need a broad snapshot without choosing records by appearance |
| Stratified sample | Sample separately from defined groups | You need to inspect languages, channels or known categories |
| Time-based sample | Select records from different time periods | You need to understand changes over time |
| Risk-based sample | Focus on records likely to contain problems | You need to investigate high-risk formats or known failure areas |
| Convenience sample | Use records that are easiest to access | Only suitable for limited exploratory work; often biased |

### Important sampling cautions

- State how the sample was selected.
- Do not describe a convenience sample as representative.
- Include rare or important groups deliberately when the task requires coverage.
- Keep the full dataset's counts separate from sample counts.
- Do not use a small sample to make unsupported claims about the entire population.
- For a pilot, include difficult and unusual cases, not only easy examples.

A pilot sample is designed to test the workflow and expose problems. It does not necessarily estimate the final dataset's label distribution.

## 8. Dataset cards and public dataset repositories

A dataset card is a human-readable description of a dataset. It commonly documents the dataset's purpose, contents, source, collection process, intended uses, limitations and other relevant information.

This is particularly useful when exploring public datasets on platforms such as **Hugging Face**.

When you inspect a public dataset repository, do not start by downloading everything or trying to run a model. First inspect its documentation and ask:

1. Who published the dataset?
2. What task was it designed for?
3. Where did the data originate?
4. What licence or terms apply?
5. What languages, populations or domains are represented?
6. What fields or features are available?
7. Are training, validation and test splits provided?
8. Are known biases or limitations disclosed?
9. Are there restrictions on commercial use, redistribution or sensitive data?
10. Is the dataset suitable for the task you intend to practise?

**Practical Hugging Face connection:** public dataset metadata and dataset cards can be inspected without treating your read token as an AI-credit balance. A token should only be used when access actually requires authentication. Never put a token in a notebook shared publicly, a frontend application or a GitHub commit.

For this lesson, metadata inspection is sufficient. You do not need paid inference, model hosting or a paid subscription.

## 9. Practical lab — Create a data inventory and profile

You are a junior data operations assistant at GeekHub. A fictional project owner supplies the eight Northstar records in Section 6.

Your task is to produce a short **Dataset Intake and Profiling Report**.

### Part A — Build the inventory

Record:

- Dataset name and ID.
- Version.
- Source and owner/contact (use a clearly marked placeholder if unknown).
- File format.
- Record and field counts.
- Modality.
- Collection period.
- Permission/licence status.
- Intended use.
- Known limitations.

Do not invent missing source or permission details. Write NOT PROVIDED or PENDING CONFIRMATION where appropriate.

### Part B — Produce a profile

Create a table with at least these checks:

1. Total records.
2. Unique identifier count.
3. Missing message count and rate.
4. Missing language count and rate.
5. Repeated message text.
6. Date formats observed.
7. Distinct channel values and counts.
8. Any other structural or validity issue you identify.

For each finding, distinguish **observed fact**, **possible explanation** and **action required**.

### Part C — Make a readiness decision

Choose one:

- READY
- READY WITH CONDITIONS
- NOT READY

Explain your decision. Identify which records or fields need attention and which parts of the dataset may still be usable.

### Part D — Write five questions for the data owner

Your questions should cover:

- Source and provenance.
- Permission or licence.
- Date convention.
- Channel values.
- Repeated records or missing content.

Avoid asking the owner to confirm something that is already directly observable in the file.

### Part E — Explore one public dataset card (optional extension)

If you have access to Hugging Face, choose a public dataset suitable for a learning exercise. Inspect its dataset card and record:

- Repository or dataset name.
- Publisher.
- Intended task.
- Licence or stated usage terms.
- Available splits and fields.
- One disclosed limitation or one question that remains unanswered.

Do not use private, gated or sensitive data for this exercise. Do not upload learner or client information. If the licence is unclear, do not assume permission to reuse the data.

### Part F — Portfolio reflection

In 100–150 words, explain why a data inventory and profile should exist before annotation begins. Include one example of how profiling can prevent a downstream annotation or AI evaluation error.

## 10. Quality checklist

Before submitting your report, confirm:

- [ ] I identified the dataset and version.
- [ ] I recorded the source and separated known facts from missing information.
- [ ] I documented the files, formats, records and fields.
- [ ] I considered provenance, permission, licence and restrictions.
- [ ] I checked structural completeness and identifier uniqueness.
- [ ] I examined missing values without inventing replacements.
- [ ] I distinguished repeated content from confirmed duplicate records.
- [ ] I checked formats, distinct values and basic distributions.
- [ ] I considered whether the sample represents the intended use.
- [ ] I described issues with evidence and proposed proportionate actions.
- [ ] I made a readiness decision with explicit conditions.
- [ ] I avoided exposing personal or confidential data.

## 11. Knowledge check

Answer in your own words:

1. What is the difference between a data inventory and a dataset profile?
2. What is data provenance, and why does it matter?
3. Why does a public dataset not automatically mean unrestricted reuse?
4. Give three dimensions that a dataset profile can examine.
5. How is a missing-value rate calculated?
6. Why is repeated message text not sufficient proof of a duplicate record?
7. What should you do when a date format is ambiguous?
8. What is the difference between a random sample and a stratified sample?
9. Why can a large dataset still be unrepresentative?
10. What information should you inspect in a dataset card before using a public dataset?
11. Why is a readiness decision more useful when it identifies conditions rather than only saying yes or no?
12. Why should you not put an access token in a public notebook or repository?

## 12. Completion criteria

You complete this lesson when you can:

- Produce a basic data inventory.
- Profile a dataset's structure, completeness, uniqueness, validity and distribution.
- Separate observed facts from assumptions.
- Identify provenance, licensing and permission questions.
- Explain a suitable sampling approach.
- Make and defend a dataset readiness decision.
- Document the findings in a report another authorised team member can understand.

**Lesson deliverable:** a Dataset Intake and Profiling Report, including an inventory, profile findings, owner questions and readiness decision.

## 13. Looking ahead

The next lesson will move from understanding and profiling the dataset to **data quality rules and validation design**. You will learn how to translate project requirements into explicit checks, distinguish errors from warnings, and design validation that can be repeated consistently.

## 14. Further reading

- [Hugging Face Hub — Dataset Cards](https://huggingface.co/docs/hub/datasets-cards) — documenting dataset purpose, contents, use and limitations.
- [Datasheets for Datasets](https://arxiv.org/abs/1803.09010) — a research framework for documenting dataset motivation, composition, collection and recommended uses.
- [W3C Data on the Web Best Practices](https://www.w3.org/TR/dwbp/) — data quality, metadata, provenance and reuse.
- [W3C PROV Overview](https://www.w3.org/TR/prov-overview/) — concepts for representing data provenance.
- [NIST Privacy Framework](https://www.nist.gov/privacy-framework) — a risk-based approach to managing privacy.

These references provide supporting context. The project brief, data-owner instructions, applicable licence and approved data-handling rules remain authoritative for a specific dataset.
