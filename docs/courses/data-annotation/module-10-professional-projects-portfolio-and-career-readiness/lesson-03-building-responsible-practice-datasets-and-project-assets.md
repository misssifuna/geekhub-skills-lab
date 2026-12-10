# Module 10, Lesson 03 — Building Responsible Practice Datasets and Project Assets

## Lesson purpose

A professional annotation project needs more than a collection of records. It needs data that can be used responsibly, a defensible explanation of where that data came from, clear permissions, a consistent structure, suitable project assets and a package another person can inspect.

This lesson explains how to create or select practice data, assess source suitability, document provenance and licence conditions, reduce privacy and safety risks, prepare annotation-ready files, manage dataset versions and assemble a reproducible project package.

We continue the **Synthetic Service Feedback Annotation** project from Lessons 01 and 02. Its 60 fictional feedback comments are a teaching example, not real customer records. The principles also apply to text, image, audio, video and multimodal projects.

For now, read the material and templates. The labs are for later practice in GeekHub Skills Lab.

## Learning objectives

By the end of this lesson, you should be able to:

1. Choose between synthetic, public-domain, openly licensed and explicitly authorised data.
2. Evaluate whether a dataset is suitable for its intended annotation task.
3. Record source provenance, licence terms, permissions and restrictions.
4. Recognise privacy, confidentiality, copyright, safety and representational risks.
5. Design synthetic data without presenting it as authentic evidence.
6. Create a dataset inventory, source manifest and data statement.
7. Profile, clean, deduplicate and structure source records.
8. Preserve source integrity and maintain stable identifiers.
9. Prepare annotation assets, guidelines, taxonomies, schemas and split files.
10. Manage dataset versions, transformations, exclusions and lineage.
11. Validate an annotation-ready dataset before handoff.
12. Package project assets for safe, reproducible review and portfolio presentation.

## 1. What is a practice dataset?

A practice dataset is a collection of records assembled for learning, demonstration, evaluation or controlled experimentation. It should be fit for the stated purpose and supported by evidence about its origin, structure and limitations.

A dataset is not automatically suitable because it is downloadable, visible on a website or labelled “open”. Suitability depends on:
- The intended task and use.
- The source and its provenance.
- The rights and permissions that apply.
- Privacy and confidentiality conditions.
- Data quality and representativeness.
- Technical structure and completeness.
- Safety and potential harm.
- The terms under which the resulting annotations may be shared.

A small dataset with clear rights and limitations is often more professionally useful than a large dataset with uncertain provenance.

### 1.1 Data is not the same as a project asset

A project asset is any controlled item needed to create, understand, validate or deliver the work.

Examples:
- Source dataset.
- Source manifest and provenance notes.
- Data inventory and data profile.
- Inclusion and exclusion rules.
- Taxonomy and label definitions.
- Annotation guidelines.
- Schema and validation rules.
- Annotation files and review records.
- Scripts or transformation instructions.
- QA report, limitations register and release checklist.
- README, data dictionary and delivery manifest.

The source records are only one part of the project. Without supporting assets, another practitioner may be unable to understand how labels were produced.

## 2. Choose an appropriate data source

There are four common source categories for practice work. They are not interchangeable, and none should be treated as automatically risk-free.

### 2.1 Synthetic data

Synthetic data is deliberately created rather than collected from real-world people or events. It can be written manually, generated with a script or produced with an AI system and then reviewed.

Advantages:
- You can design examples around specific labels and edge cases.
- You can avoid collecting real personal information.
- You can publish a portfolio sample more safely when it is genuinely fictional.
- You can control dataset size and complexity.
- You can create balanced examples for testing a schema or workflow.

Limitations:
- Synthetic records may sound artificial or lack real-world variation.
- They may reproduce stereotypes or common patterns from the material used to create them.
- They may not represent actual user behaviour.
- A generated record can accidentally resemble a real person's information.
- AI-generated data may contain factual errors, repetitive phrasing or hidden bias.
- Synthetic examples cannot establish real-world prevalence or model performance.

Synthetic data should be labelled honestly. Never describe fictional examples as actual customer feedback, field research or production data.

### 2.2 Public-domain material

Public-domain material is not restricted by copyright in the relevant jurisdiction or because the rights have expired, been waived or never applied. Public-domain status can vary by country, work type and legal context.

Do not assume that:
- Everything on a government website is public domain.
- A publicly accessible photograph can be reused freely.
- A work is public domain merely because no copyright notice is visible.
- A licence in one jurisdiction settles all rights in another.

Record the basis for the public-domain conclusion and the jurisdiction or source guidance used.

### 2.3 Openly licensed material

An open licence grants specified permissions subject to conditions. Conditions may include:
- Attribution.
- Share-alike distribution.
- Non-commercial use only.
- No-derivatives restrictions.
- Notice of changes.
- Preservation of copyright or licence notices.

The label “open” does not mean “no conditions”. Read the exact licence and confirm that the planned activity is permitted.

A licence permitting adaptation may still require attribution and share-alike distribution. A non-commercial restriction may be incompatible with a commercial portfolio or client project. A no-derivatives condition may restrict certain transformations or adaptations. Assess the actual terms rather than relying on a badge or search snippet.

### 2.4 Explicitly authorised data

A person or organisation may provide data under a contract, consent process, data-sharing agreement or other documented authorisation.

Confirm:
- Who has authority to provide it.
- Which purposes are permitted.
- Which people or systems may access it.
- Whether annotation, storage, transformation and model-related use are permitted.
- Whether subcontractors or external tools may process it.
- How long it may be retained.
- Whether it may be exported or shown in a portfolio.
- How deletion, return and incident reporting must work.

Permission to inspect data does not automatically include permission to publish it, use it for model training or upload it to an external platform.

### 2.5 Source-selection comparison

| Source type | Main advantage | Main concern | Portfolio suitability |
|---|---|---|---|
| Synthetic | Designed for the task; can avoid real personal records | Artificiality, bias, accidental resemblance | Often suitable after review and clear disclosure |
| Public domain | May permit broad reuse | Status can be jurisdiction-specific; other rights may remain | Often suitable after rights and privacy review |
| Openly licensed | Reuse permissions are documented | Licence conditions and compatibility | Depends on exact licence and compliance |
| Explicitly authorised | Can reflect a real task or context | Permission scope, confidentiality and security | Only if portfolio publication is explicitly permitted |

## 3. Define the intended use before collecting data

The intended use determines what data is necessary and what should be excluded.

Ask:
1. What annotation task will be performed?
2. What is the unit of analysis?
3. Which labels and edge cases must be represented?
4. What languages, modalities and formats are needed?
5. Who will inspect or use the output?
6. Is the work for learning, a public demonstration, research or a client?
7. Will the dataset be published, retained privately or transferred?
8. What are the consequences of an incorrect label?
9. What information is unnecessary and should not be collected?
10. What permissions are required for every planned use?

A portfolio demonstration of text classification does not need a real customer database. A synthetic dataset can demonstrate the same annotation decisions without introducing avoidable privacy and confidentiality risks.

### 3.1 Data minimisation

Data minimisation means collecting and retaining only what is necessary for the stated purpose.

For a feedback classification project, useful fields might include:
- A stable project record ID.
- The synthetic or authorised text.
- A source category.
- A creation or collection date where needed.
- A provenance reference.
- A data version.

Unnecessary fields might include:
- A real customer's name.
- Personal phone number or email.
- Home address.
- Account or payment identifier.
- Unneeded location history.
- Sensitive personal details unrelated to the task.

Do not retain a field merely because it happens to be available.

### 3.2 Purpose limitation

Use data only for purposes that are compatible with the permissions and expectations under which it was obtained.

A dataset made available for a classroom exercise may not be suitable for commercial use. A dataset authorised for annotation may not be authorised for public display. Record the purpose and restrictions before work begins.

## 4. Assess source suitability

A source assessment should be documented, not left as an informal impression.

### 4.1 Suitability dimensions

| Dimension | Questions |
|---|---|
| Task fit | Does the data contain the evidence needed for the annotation task? |
| Provenance | Can the source and acquisition route be explained? |
| Rights | Is the planned use permitted? |
| Privacy | Does the data contain personal or sensitive information? |
| Quality | Is the content readable, complete and sufficiently consistent? |
| Coverage | Does it include the necessary range of labels, cases or modalities? |
| Safety | Could the content expose annotators or audiences to harmful material? |
| Technical readiness | Can it be processed and exported reliably? |
| Reproducibility | Can the source version and preparation steps be identified? |
| Cost and access | Are there usage limits, fees or access restrictions? |

### 4.2 Source suitability decision

Use a simple decision:
- **Accept:** evidence supports the intended use and all required checks pass.
- **Accept with conditions:** use is permitted only with documented safeguards or restrictions.
- **Hold for clarification:** important rights, provenance or quality questions remain unresolved.
- **Reject:** the source is unsuitable or the intended use is not permitted.

Do not proceed with uncertain rights simply because the dataset is convenient.

### 4.3 Source assessment example

A public webpage contains short service reviews. It is visible without logging in, but there is no clear reuse licence and reviews may contain personal information.

A responsible decision is not “public means free”. The project should hold or reject the source until rights and privacy questions are resolved. For a portfolio exercise, use synthetic comments instead.

## 5. Provenance: know where every record came from

Data provenance is the record of a dataset's origin, history and transformations. It allows another practitioner to understand how the data was obtained and what happened to it.

A provenance record may include:
- Source name or description.
- Source owner or publisher.
- Source URL or internal reference, where appropriate.
- Acquisition date.
- Source version or release identifier.
- Licence or permission basis.
- Access conditions.
- Collection method.
- Transformation steps.
- Exclusions and reasons.
- Responsible role.
- Related files and hashes, if used.
- Known limitations.

### 5.1 Provenance is more than a URL

A URL can disappear, change or point to a moving dataset. Capture enough information to identify the exact source version and the route by which it entered the project.

For a synthetic dataset, provenance should say:
- That records are synthetic.
- Who or what generated them.
- Whether an AI system or script assisted.
- The prompt or generation method if it is safe and appropriate to retain.
- The human review and editing process.
- The date and version.
- Any known limitations.

Do not claim a synthetic dataset was collected from real people.

### 5.2 Source manifest

A source manifest lists the files or records included in a dataset and their origin.

| Source ID | File or record group | Origin | Rights basis | Version | Status |
|---|---|---|---|---|---|
| SRC-001 | synthetic_feedback_v1.jsonl | Created for this learning project | Original synthetic content; reviewed for publication | 1.0 | Accepted |
| SRC-002 | taxonomy_v1.yaml | Created for this learning project | Original project asset | 1.0 | Accepted |
| SRC-003 | sample_reviews.csv | External website | Licence unclear | Unknown | Rejected |

The rejected source remains in the decision record so a later contributor does not unknowingly reintroduce it.

### 5.3 Chain of custody

For sensitive or controlled data, document who accessed or transferred it and when. Chain-of-custody controls are especially important in regulated, investigative or high-assurance contexts.

For a small synthetic portfolio project, a simple source manifest and version history may be proportionate. Do not claim forensic chain-of-custody controls when none exist.

## 6. Understand licences and permissions

Licensing is a project requirement. It is not enough to paste a source link into the README.

### 6.1 Questions to ask

- Who owns or controls the material?
- What licence applies to the exact version?
- Does the licence allow copying?
- Does it allow modification or transformation?
- Does it allow commercial use?
- Does it impose attribution requirements?
- Does it require derivatives to use the same or a compatible licence?
- Are there restrictions on redistribution?
- Are there separate rights in images, music, voices, trademarks or personal likenesses?
- Do platform terms impose additional restrictions?
- Does the planned use require permission beyond copyright?

A dataset may contain material governed by more than one rights regime. A licence for a dataset does not necessarily clear privacy, confidentiality, database, trademark or personality rights.

### 6.2 Attribution

When attribution is required, preserve the information needed to provide it:
- Creator or rights holder.
- Title or dataset name.
- Source location.
- Licence name and link.
- Whether changes were made.
- Any required notices.

Follow the licence's attribution instructions. Do not invent a creator or imply endorsement.

### 6.3 Share-alike and derivative conditions

Some licences require adaptations to be distributed under the same or a compatible licence. Before publishing a combined package, assess whether the different components can legally and practically be distributed together.

If compatibility is uncertain, seek clarification or choose a different source. Do not assume that placing files in separate folders solves every licensing issue.

### 6.4 No-derivatives and non-commercial conditions

A no-derivatives condition may restrict adapted versions. A non-commercial condition may restrict uses connected to commercial advantage or monetary compensation. The meaning depends on the licence and context.

Annotation may involve copying, transforming, extracting or redistributing data. Do not assume all these actions are permitted by a licence that allows viewing.

### 6.5 Keep a rights decision record

For every source, record:
- The exact licence or permission.
- The source of the licence information.
- The date checked.
- The intended uses assessed.
- Any restrictions.
- The decision and responsible reviewer.

When uncertain, do not treat the uncertainty as approval. Obtain appropriate advice or use a clearly permitted alternative.

## 7. Privacy, confidentiality and sensitive content

A dataset can be legally accessible and still contain information that should not be collected, exposed or published.

### 7.1 Personal data and sensitive information

Personal data is information relating to an identified or identifiable person. Sensitive or special-category data may receive additional protection under applicable law.

Examples of potentially identifying or sensitive content include:
- Names and contact details.
- Precise location information.
- Government or account identifiers.
- Financial or health information.
- Biometric identifiers.
- Information about children.
- Private communications.
- Information that becomes identifying when combined with other records.

This is not a complete legal definition. Applicable laws and definitions vary by jurisdiction.

### 7.2 De-identification is not a magic guarantee

Removing names does not always make data anonymous. A person may still be identified through:
- Unique events.
- Rare occupations or locations.
- Dates and combinations of attributes.
- Quoted text searchable elsewhere.
- Links to other datasets.

Pseudonymised data remains personal data when re-identification is reasonably possible using additional information. Do not describe pseudonymisation as anonymisation.

### 7.3 Safer handling principles

- Prefer synthetic data for public portfolio examples.
- Minimise the fields collected.
- Restrict access to authorised roles.
- Avoid copying personal data into notes, screenshots or issue trackers.
- Use approved storage and transfer channels.
- Do not paste confidential content into public AI tools.
- Do not upload data to external annotation services without approval.
- Define retention and deletion requirements.
- Review all exports and screenshots before publication.
- Have a process for reporting accidental exposure.

If sensitive or personal data appears unexpectedly, pause processing, restrict access and follow the relevant incident and escalation process. Do not independently circulate the material to ask for help.

### 7.4 Consent and lawful basis

Consent is not the only possible legal basis for processing personal data, and the appropriate basis depends on the context and jurisdiction. Do not assume that a person posting content publicly has consented to every subsequent use.

For a real project, follow the organisation's privacy process and applicable legal requirements. This lesson is educational, not legal advice.

## 8. Responsible synthetic dataset design

Synthetic data is especially useful for portfolio work, but it still requires design and review.

### 8.1 Design from task requirements

Start with the taxonomy and intended annotation decisions. Then design records that exercise the label set.

For the 60-record feedback example, plan coverage for:
- Delivery.
- Product or service quality.
- Billing.
- Customer support.
- Website or application experience.
- Positive, negative, neutral and mixed sentiment where supported.
- Multiple aspects in one comment.
- No clearly identifiable aspect.
- Insufficient evidence.
- Typographical errors and informal language.
- Ambiguous cases that should be escalated.

The distribution should be deliberate and documented. It should not be presented as the prevalence of real customer experiences.

### 8.2 Coverage matrix

A coverage matrix maps planned examples to labels or conditions.

| Scenario | Intended coverage | Example design note |
|---|---|---|
| Clear positive delivery | Delivery + positive | Package arrives earlier than expected |
| Clear negative delivery | Delivery + negative | Package arrives substantially late |
| Mixed experience | Multiple aspects with different sentiment | Helpful support but delayed delivery |
| Neutral statement | Neutral or factual | Comment reports a delivery date without evaluation |
| Insufficient evidence | Abstain or insufficient-evidence handling | “It was not what I expected” without context |
| Multiple topics | Primary topic rule plus aspect handling | Billing issue and support interaction |
| Informal language | Robustness to spelling and shorthand | Deliberate but readable typos |
| Ambiguous phrase | Review or adjudication | A phrase with multiple plausible meanings |

### 8.3 Avoid artificial balance that misleads

A balanced dataset can be useful for testing whether a schema supports every category. But a balanced synthetic dataset does not represent natural prevalence.

If you create 10 examples for each of six categories, say that the distribution was designed for coverage. Do not report “customer sentiment was evenly distributed” as if the records were a survey.

### 8.4 Avoid stereotypes

Do not associate a label with a protected group, nationality, gender, disability or other sensitive trait unless the task has a legitimate, carefully governed reason to examine that dimension.

Use varied fictional names only when names are needed. Often they are not needed at all. Avoid caricatures of accents, communities or social groups.

### 8.5 Human review of generated records

AI-generated synthetic content should be reviewed for:
- Accidental real personal information.
- Repetition and template-like wording.
- Unsupported factual claims.
- Stereotypes and offensive content.
- Label ambiguity.
- Contradictions.
- Copyright or style imitation concerns.
- Unintended disclosure of prompt or tool details.

Record the generation method and human review. Do not claim that AI-generated content is automatically private, original or unbiased.

### 8.6 Synthetic does not mean risk-free

A synthetic record may accidentally resemble a real person's information or reproduce a distinctive passage from source material. Review and remove questionable content. Avoid using real private messages as prompts for synthetic generation unless that use is authorised and appropriately protected.

## 9. Dataset inventory and data profile

A dataset inventory describes what exists. A data profile describes the dataset's characteristics and quality.

### 9.1 Dataset inventory

Typical fields:
- Dataset ID and name.
- Version.
- Description and intended use.
- Record count.
- Modality and format.
- Language.
- Source and rights basis.
- Owner or steward.
- Creation or acquisition date.
- Storage location.
- Sensitivity classification.
- Retention period.
- Current status.

### 9.2 Data profiling

Profile the dataset before annotation.

For text:
- Record count.
- Empty or whitespace-only records.
- Character and token-length distribution.
- Duplicate and near-duplicate records.
- Language distribution.
- Encoding issues.
- Malformed or corrupted text.
- Unexpected markup.
- Missing identifiers.
- Potential personal information.

For images:
- File count and formats.
- Dimensions and aspect ratios.
- Colour mode.
- Corrupt or unreadable files.
- Duplicate images or near-duplicates.
- Metadata and embedded location information.
- Rights and release status.

For audio:
- File count and formats.
- Duration distribution.
- Sample rate and channels.
- Clipping, silence and corruption.
- Speech and non-speech coverage.
- Speaker consent or licence conditions where relevant.
- Embedded metadata.

For video:
- Duration, frame rate and dimensions.
- Codec and container.
- Missing or duplicate frames.
- Audio track presence.
- Timestamp integrity.
- Embedded metadata.
- Privacy and location risks.

For multimodal data, profile each modality and the links between them. Confirm that record IDs and timestamps align.

### 9.3 Profile results should drive decisions

A profile is not decoration. It should lead to documented decisions:
- Remove corrupt files.
- Investigate duplicates.
- Standardise encoding.
- Hold records with uncertain rights.
- Exclude unnecessary personal information.
- Add examples for underrepresented edge cases.
- Revise the schedule if the data is more complex than expected.

## 10. Prepare and transform data carefully

Preparation converts selected source material into a consistent annotation-ready form.

### 10.1 Preserve the source

Keep an immutable or controlled copy of the original source where retention is permitted. Create a separate working copy for transformations.

Record:
- Original file or source ID.
- Transformation performed.
- Tool or script version.
- Date and responsible role.
- Output file and version.
- Reason for the transformation.
- Validation performed.

Do not overwrite the only source copy with a cleaned version.

### 10.2 Common preparation operations

- Decode files using the correct character encoding.
- Normalise line endings where necessary.
- Standardise field names and data types.
- Assign stable record identifiers.
- Remove exact duplicates according to a documented rule.
- Flag near-duplicates for review.
- Convert files to an agreed format.
- Remove unnecessary metadata.
- Separate records that should not be used.
- Check that text spans or timestamps remain valid after transformations.

### 10.3 Do not over-clean

Cleaning can destroy evidence needed for annotation.

Examples:
- Removing punctuation can change sentiment or intent.
- Lowercasing may erase meaningful case distinctions.
- Correcting spelling can remove evidence of a transcription or language phenomenon.
- Removing repeated words can erase emphasis or disfluency.
- Stripping timestamps can break temporal alignment.
- Cropping images can remove context or object boundaries.
- Resampling audio can affect signal characteristics.

Only transform what the task requires. If both raw and normalised forms are needed, preserve both and link them clearly.

### 10.4 Normalisation policy

A normalisation policy should define:
- Which transformations are permitted.
- Which original fields are preserved.
- Whether text is case-sensitive.
- How whitespace and punctuation are treated.
- How Unicode is handled.
- Whether HTML or markup is retained.
- How timestamps and offsets are maintained.
- How corrections are recorded.

The annotation team should not independently invent transformations.

## 11. Stable identifiers and record integrity

Every record should have a stable identifier that does not depend on its current row number or file position.

Good identifiers:
- Are unique within the project.
- Do not expose personal information.
- Remain stable across exports and versions where the underlying record is unchanged.
- Can be used in review and adjudication logs.
- Do not encode sensitive attributes.

Example: SFB-001, SFB-002, SFB-003.

Avoid using a person's email address or telephone number as an ID.

### 11.1 Duplicate handling

Distinguish:
- Exact duplicate: identical content under the defined comparison rule.
- Near duplicate: highly similar content that may be repeated, paraphrased or copied.
- Legitimate repeated event: different records that happen to contain the same wording.

Do not automatically delete every repeated text. In some tasks, repeated examples are meaningful. Define the comparison rule and record exclusions.

### 11.2 Referential integrity

If an annotation references a source record, the source record must exist. If a multimodal annotation references a frame, segment or timestamp, that target must be valid.

Checks include:
- Every annotation record ID exists in the source manifest.
- Every source ID is unique.
- Every referenced file exists.
- Every timestamp is within the media duration.
- Every text span maps to the correct source version.
- Every label ID exists in the taxonomy version used.

## 12. Build the annotation asset set

A professional annotation project should have a controlled set of assets that work together.

### 12.1 Core assets

1. **Source dataset:** the approved records.
2. **Source manifest:** origin, rights and version information.
3. **Dataset inventory:** contents, counts and metadata.
4. **Data profile:** quality and structural characteristics.
5. **Taxonomy:** approved labels and relationships.
6. **Annotation guideline:** definitions, rules, examples.
7. **Schema:** fields, types, allowed values and constraints.
8. **Pilot pack:** representative records and review notes.
9. **Annotation files:** completed labels and evidence.
10. **QA assets:** validation scripts, review forms and adjudication log.
11. **Documentation:** README, data dictionary and limitations.
12. **Release manifest:** exact files and versions included in delivery.

### 12.2 Keep assets consistent

The dataset, guideline and schema must refer to compatible versions.

For example, if the guideline uses label **billing_issue** but the schema only permits **billing**, annotators and validators will disagree. Maintain a single source of truth for label IDs where possible.

A release should record:
- Dataset version.
- Taxonomy version.
- Guideline version.
- Schema version.
- Validation tool or script version.
- Annotation export version.

### 12.3 Data dictionary

A data dictionary describes every field.

| Field | Type | Required? | Description | Example / allowed values |
|---|---|---|---|---|
| record_id | string | Yes | Stable project record ID | SFB-001 |
| text | string | Yes | Source feedback text | Synthetic comment |
| primary_topic | string | Yes | Main topic label | delivery, billing |
| aspects | array | Yes | Aspect-level annotations; may be empty | Array of aspect objects |
| review_status | string | Yes | Review state | pending, approved, escalated |
| source_id | string | Yes | Provenance reference | SRC-001 |
| dataset_version | string | Yes | Source dataset version | 1.0 |

The data dictionary should also specify null handling, allowed values, units, offsets, timestamp conventions and any field dependencies.

## 13. Dataset splits and sampling

Some projects divide data into subsets for different purposes. Splitting must be justified by the intended task.

### 13.1 Common splits

- **Training set:** data used to fit a model.
- **Validation set:** data used to tune or select models and settings.
- **Test set:** held-out data used for final evaluation.
- **Pilot set:** records used to test annotation instructions and workflow.
- **Calibration set:** records used to align annotator interpretation.
- **Review sample:** records selected for quality inspection.

These roles are not interchangeable. A pilot set is not automatically a model test set.

### 13.2 Avoid leakage

Data leakage occurs when information from one split improperly influences another, making evaluation misleading.

Potential causes:
- Near-duplicate records across splits.
- The same person or source appearing in multiple splits when independence is required.
- Related frames from one video split across training and test.
- Audio segments from the same recording split across subsets.
- Annotation corrections informed by test labels.
- Repeated examples or derived copies crossing boundaries.

Split at the appropriate grouping level. For example, if multiple comments come from one synthetic conversation, keeping related records together may be more appropriate than random row-level splitting.

### 13.3 Annotation projects versus model datasets

Not every annotation project needs training, validation and test sets. If the purpose is to demonstrate annotation skills, a pilot set and a review sample may be enough.

Do not create a model split merely because it appears in a template. Document the reason for each partition.

### 13.4 Sampling strategy

Sampling may be:
- Random.
- Stratified by known categories.
- Grouped by source or subject.
- Time-based.
- Risk-based.
- Purposefully selected to test edge cases.

A deliberately selected edge-case sample is useful for testing a guideline, but it should not be presented as a representative estimate of the full population.

## 14. Dataset versioning and lineage

A dataset changes as records are added, removed, corrected or transformed. Versioning makes those changes inspectable.

### 14.1 Versioning approach

A simple scheme:
- 0.1 — initial working draft.
- 0.2 — preparation corrections.
- 0.9 — candidate for pilot.
- 1.0 — approved initial release.
- 1.1 — compatible additions or corrections.
- 2.0 — material structural or semantic change.

The numbering convention is a project choice. What matters is that each version has a clear meaning and change record.

### 14.2 Dataset changelog

| Version | Date | Change | Reason | Impact |
|---|---|---|---|---|
| 0.1 | [Date] | Initial synthetic records created | Project setup | Draft |
| 0.2 | [Date] | Duplicate examples reviewed | Quality preparation | Record count may change |
| 0.9 | [Date] | Pilot candidate frozen | Calibration | Used for pilot |
| 1.0 | [Date] | Approved release | Pilot accepted | Main annotation begins |

Use actual dates when carrying out the project. Do not leave example dates in a real release record.

### 14.3 Record lineage

Lineage describes how an output was derived from inputs.

For example:
- Source version 0.1.
- Exact duplicate check.
- Manual removal of two invalid examples.
- ID assignment.
- Encoding normalisation.
- Output version 0.2.
- Validation report reference.

If an annotation is corrected, preserve enough information to determine which source and guideline version were used.

### 14.4 Hashes and integrity

A cryptographic hash can help verify that a file has not changed. It does not prove that the source is lawful, accurate or safe.

For a release manifest, a SHA-256 hash may be recorded for each file. If a file changes, its hash should change. Use a trusted tool and record the algorithm.

Do not treat a hash as a substitute for provenance or access control.

## 15. Responsible handling of multimodal project assets

The same provenance and permission principles apply across modalities, but the risk and preparation details differ.

### 15.1 Images

Check:
- Copyright and licence.
- People, faces, number plates and private locations.
- Embedded EXIF metadata, including GPS coordinates.
- Image dimensions, orientation and corruption.
- Whether crops or derivatives are permitted.
- Whether the image context is needed for the task.

A face blur does not automatically remove all identifying context. A street sign or distinctive location may still identify a person or place.

### 15.2 Audio

Check:
- Rights in the recording and underlying content.
- Speaker consent or other lawful permission.
- Names, phone numbers and private conversations.
- Voice as potentially identifying biometric information.
- Sample rate, channel count, duration and clipping.
- Whether transcription or derived text can be shared.
- Whether voice transformation or anonymisation is permitted and effective.

A voice recording can reveal more than the words spoken. Treat it as sensitive when the context or applicable rules require it.

### 15.3 Video

Check:
- Rights in video and audio tracks.
- Faces, vehicle plates, screens and location details.
- Frame timestamps and audio synchronisation.
- Embedded metadata.
- Whether frame extraction is permitted.
- Whether a clip exposes bystanders or private activity.

A video may contain sensitive information in frames that are not obvious from its thumbnail.

### 15.4 Multimodal alignment

For linked text, image, audio and video:
- Use stable parent and child IDs.
- Record timestamps and offsets.
- Preserve source-to-derived relationships.
- Validate that references resolve.
- Keep modality-specific permissions.
- Do not assume a licence for one component covers all components.

## 16. Prepare a reproducible project folder

A clear directory structure helps another person inspect the project without guessing.

Example:

~~~text
synthetic-service-feedback/
├── README.md
├── data/
│   ├── source/
│   │   └── synthetic_feedback_v1.jsonl
│   ├── prepared/
│   │   └── feedback_ready_v1.jsonl
│   └── splits/
│       ├── pilot_ids.txt
│       └── review_ids.txt
├── documentation/
│   ├── dataset-inventory.md
│   ├── data-statement.md
│   ├── provenance-register.csv
│   ├── data-dictionary.md
│   ├── taxonomy.yaml
│   ├── annotation-guidelines.md
│   └── limitations.md
├── schema/
│   └── annotation.schema.json
├── annotations/
│   ├── pilot_annotations.jsonl
│   └── final_annotations.jsonl
├── quality/
│   ├── validation-report.md
│   ├── review-log.csv
│   └── adjudication-log.csv
├── scripts/
│   └── validate_dataset.py
└── release/
    ├── manifest.txt
    └── release-notes.md
~~~

This is an illustrative structure. Adapt it to the actual project and platform. Do not create empty folders or scripts merely to make a project appear more sophisticated.

### 16.1 Separate working and release data

Working data may contain drafts, review comments or restricted files. A release package should contain only approved assets.

Before publication:
- Inspect every file.
- Check repository history for accidentally committed secrets or restricted data.
- Remove temporary files and unnecessary metadata.
- Confirm licences and attribution.
- Check screenshots and examples.
- Validate all references and links.
- Ensure the README accurately describes the dataset.

Deleting a file from the latest commit does not necessarily remove it from repository history. If a secret or sensitive file is exposed, follow the appropriate incident process and rotate compromised credentials where applicable.

## 17. Validation before annotation handoff

A dataset should pass readiness checks before annotators begin.

### 17.1 Structural validation

Check:
- Expected files exist.
- File formats are readable.
- Encoding is correct.
- Required fields are present.
- Data types are correct.
- Record IDs are unique.
- Required metadata is populated.
- No unexpected fields are present, unless allowed.
- Source references resolve.

### 17.2 Content validation

Check:
- Records are relevant to the task.
- Text or media is understandable enough for the task.
- Inclusion and exclusion rules have been applied.
- Duplicates are handled according to policy.
- Edge cases are represented where needed.
- No unnecessary personal information is present.
- Synthetic content is clearly identified.
- No record has been misrepresented as real-world evidence.

### 17.3 Rights and privacy validation

Check:
- Provenance is documented.
- Licence or permission basis is recorded.
- Intended use is compatible with the permission.
- Portfolio publication is permitted.
- Privacy risks have been reviewed.
- Retention and deletion requirements are known.
- External tool use is approved where required.

### 17.4 Annotation readiness decision

Use a clear status:
- **Ready:** all mandatory checks pass.
- **Ready with conditions:** documented non-blocking conditions and owners exist.
- **Not ready:** one or more blocking requirements remain unresolved.

A dataset with unclear rights is not ready for annotation simply because it passes JSON validation.

## 18. Handoff and release package

A handoff should make it possible for another person to understand what they are receiving and what they may do with it.

### 18.1 Handoff contents

A typical package includes:
- Dataset files and version.
- Source manifest and provenance register.
- Licence and permission notes.
- Data statement and inventory.
- Data dictionary.
- Taxonomy and annotation guideline.
- Schema and validation rules.
- Pilot and sampling information.
- Known limitations and exclusions.
- Quality or readiness report.
- Release manifest and change history.

### 18.2 Handoff note

A concise handoff note should state:
- Project and dataset name.
- Version and date.
- Intended use.
- Record count and modality.
- Source categories.
- Rights and access restrictions.
- Included files.
- Known limitations.
- Required next steps.
- Contact or responsible role.

### 18.3 Reproducibility

Reproducibility means another practitioner can understand and, within the available permissions and environment, repeat the documented preparation process.

Record:
- Input versions.
- Transformation steps.
- Tool and script versions.
- Parameters or configuration.
- Output versions.
- Validation checks.
- Known environment requirements.

Do not publish confidential prompts, credentials or restricted source material merely to make a process reproducible. Document the method at a safe level.

## 19. Worked example — preparing the 60 synthetic comments

We now apply the lesson to the running project.

### 19.1 Source decision

The project uses 60 comments created specifically for learning. No real customer records are collected.

The source statement says:
- The records are synthetic.
- They were created for the project.
- They do not represent actual customers or measured service performance.
- They are reviewed for accidental personal information and harmful stereotypes.
- The dataset is intended for annotation practice and portfolio demonstration.

### 19.2 Coverage plan

The project uses a coverage matrix to include:
- Delivery, billing, product/service quality, support and digital experience.
- Positive, negative, neutral and mixed examples.
- Single-aspect and multi-aspect records.
- Clear and ambiguous evidence.
- Informal language and spelling variation.
- Cases requiring insufficient-evidence or escalation handling.

The distribution is selected to exercise the taxonomy, not to estimate real customer sentiment.

### 19.3 Preparation sequence

1. Create the 60 fictional source records.
2. Assign stable IDs from SFB-001 through SFB-060.
3. Review every record for privacy, stereotypes, repetition and clarity.
4. Check topic coverage against the approved taxonomy.
5. Inspect duplicates and near-duplicates.
6. Store the source file separately from prepared data.
7. Create the source manifest and dataset inventory.
8. Create the data statement and data dictionary.
9. Validate IDs, fields, encoding and record count.
10. Freeze a version for pilot annotation.

### 19.4 Example source record

~~~json
{
  "record_id": "SFB-001",
  "text": "The parcel arrived earlier than expected, and the packaging was intact.",
  "source_id": "SRC-001",
  "source_type": "synthetic",
  "dataset_version": "1.0"
}
~~~

This record is fictional. The source_id points to the provenance entry describing the synthetic dataset. No real customer identity is needed.

### 19.5 Example data statement

> This dataset contains 60 synthetic service-feedback comments created for annotation training and portfolio demonstration. It is not a survey, customer dataset or measurement of actual service performance. Examples were designed to exercise a predefined topic and aspect-sentiment taxonomy. Records were reviewed for accidental personal information, obvious duplication and harmful stereotypes. The dataset may not represent natural language or real-world topic prevalence. Its intended use is instructional annotation practice. Dataset version, taxonomy, guideline and schema versions are recorded in the project manifest.

### 19.6 Readiness decision

The dataset is ready for pilot only after:
- All records are present and uniquely identified.
- Synthetic origin is documented.
- Coverage is checked.
- Content review is complete.
- Data dictionary and schema agree.
- Provenance and release conditions are documented.
- Validation results are recorded.

If a record contains questionable personal information or an unreviewed passage from a source, hold it and resolve the concern before release.

## 20. Practical labs

These labs are intended for later completion in GeekHub Skills Lab. Reading them now is enough.

### Lab 1 — Source selection and suitability assessment

**Tasks**
1. Compare synthetic, public-domain, openly licensed and explicitly authorised data for a proposed annotation task.
2. Identify the intended use and minimum required fields.
3. Complete a source suitability assessment across task fit, provenance, rights, privacy, quality, coverage and reproducibility.
4. Make an accept, conditional accept, hold or reject decision.
5. Explain what evidence supports the decision.

**Deliverable:** source assessment and decision record.

**Success criteria:** the decision is evidence-based and does not confuse public accessibility with reuse permission.

### Lab 2 — Provenance and licence register

**Tasks**
1. Create a provenance record for each source.
2. Record source identity, version, acquisition date and responsible role.
3. Record the exact licence or permission basis.
4. Identify attribution, modification, commercial-use and redistribution conditions.
5. Document unresolved rights questions and actions.

**Deliverable:** provenance and rights register.

**Success criteria:** every source has a traceable origin and a clearly stated use decision.

### Lab 3 — Synthetic dataset design

**Tasks**
1. Use the 60-record project requirements to define a coverage matrix.
2. Include clear, mixed, neutral and ambiguous examples.
3. Design examples for each primary topic and relevant aspect.
4. Review for stereotypes, accidental personal data, repetition and artificial patterns.
5. State clearly that the distribution is designed for coverage rather than prevalence.

**Deliverable:** synthetic data design brief and reviewed source records.

**Success criteria:** the examples exercise the taxonomy without being misrepresented as real-world evidence.

### Lab 4 — Dataset inventory and profiling

**Tasks**
1. Create a dataset inventory.
2. Profile record count, empty values, lengths, encoding, duplicates and missing IDs.
3. Identify any records that need review or exclusion.
4. Summarise the profile findings.
5. Record the actions taken because of the findings.

**Deliverable:** inventory and data profile report.

**Success criteria:** profiling findings lead to explicit preparation decisions.

### Lab 5 — Preparation and lineage

**Tasks**
1. Preserve an original source copy.
2. Create a prepared version using documented transformations.
3. Assign stable IDs.
4. Record duplicate and exclusion decisions.
5. Create a dataset changelog and lineage note.
6. Validate that source-to-output references remain intact.

**Deliverable:** source and prepared dataset versions with transformation log.

**Success criteria:** every material transformation is traceable and the original source is not silently overwritten.

### Lab 6 — Project asset pack

**Tasks**
1. Create a taxonomy, guideline, schema and data dictionary.
2. Add a source manifest and data statement.
3. Add a dataset inventory and limitations note.
4. Ensure label names and versions agree across assets.
5. Create a directory structure that makes the project inspectable.

**Deliverable:** complete annotation asset pack.

**Success criteria:** another practitioner can understand the data and annotation rules without relying on undocumented verbal explanations.

### Lab 7 — Privacy, rights and release review

**Tasks**
1. Identify possible personal, sensitive or confidential information.
2. Review the source permissions and intended publication use.
3. Check images, media metadata or text for accidental disclosures where relevant.
4. Create a release checklist.
5. Decide whether the package is ready, conditionally ready or blocked.

**Deliverable:** privacy and rights review with release decision.

**Success criteria:** unresolved permission or privacy risks block release rather than being ignored.

### Lab 8 — Reproducible handoff package

**Tasks**
1. Assemble source, prepared data and project assets.
2. Create a manifest listing files and versions.
3. Record transformation and validation steps.
4. Add a README with purpose, provenance, intended use and limitations.
5. Create a handoff note and readiness report.
6. Review the package as if you were an external recipient.

**Deliverable:** versioned project package and handoff note.

**Success criteria:** a recipient can identify the contents, permissions, versions, limitations and next steps.

## 21. Knowledge check

Choose the best answer. Explanations follow the questions.

### Questions

**1. What is the strongest reason to document dataset provenance?**

A. To make the README longer.  
B. To explain where data came from and how it was transformed.  
C. To guarantee that every record is accurate.  
D. To replace a licence.

**2. Which statement about publicly accessible data is correct?**

A. It is always free to reuse.  
B. It can always be used commercially.  
C. Public accessibility does not automatically establish permission to copy, adapt or redistribute.  
D. It never contains personal information.

**3. What is a major advantage of synthetic data for a portfolio project?**

A. It proves real-world prevalence.  
B. It can be designed for the task without collecting real customer records.  
C. It is automatically unbiased.  
D. It never requires review.

**4. What does data minimisation mean?**

A. Collect as much data as possible.  
B. Collect and retain only what is necessary for the stated purpose.  
C. Delete every metadata field.  
D. Keep only records with short text.

**5. Which statement about pseudonymisation is correct?**

A. It always makes data anonymous.  
B. It replaces every legal obligation.  
C. Data may remain personal if re-identification is possible using additional information.  
D. It is the same as encryption.

**6. What should a provenance register include?**

A. Only the name of the person who downloaded the data.  
B. Source identity, version, rights basis, acquisition details and relevant transformations.  
C. Only the final annotation labels.  
D. Only a screenshot of the source website.

**7. Why should synthetic data distributions be described carefully?**

A. Balanced synthetic examples automatically represent the population.  
B. Designed coverage does not establish real-world prevalence.  
C. Synthetic data cannot contain categories.  
D. The distribution is never relevant.

**8. What is the best practice when the licence for an external dataset is unclear?**

A. Use it and add a citation later.  
B. Assume that public access means permission.  
C. Hold or reject the source until the rights question is resolved.  
D. Remove the source URL.

**9. Why preserve an original source copy before cleaning?**

A. So transformations can be traced and the source is not silently overwritten.  
B. So duplicates can never occur.  
C. So every transformation is unnecessary.  
D. So the source does not need a licence.

**10. Which is a potential consequence of over-cleaning text?**

A. It always improves annotation.  
B. It may remove punctuation, disfluencies or spelling evidence needed by the task.  
C. It guarantees consistent labels.  
D. It prevents all privacy risks.

**11. What is a stable record identifier?**

A. A row number that changes whenever the file is sorted.  
B. A personal email address.  
C. A unique project identifier that remains consistent for the same record.  
D. A sentiment label.

**12. What is the purpose of a data dictionary?**

A. To list only dataset file names.  
B. To describe fields, types, meanings, requirements and allowed values.  
C. To replace the annotation guideline.  
D. To record only licensing information.

**13. Which practice helps prevent data leakage between model splits?**

A. Randomly splitting related frames from the same video.  
B. Keeping related records together at the appropriate grouping level.  
C. Copying test labels into training data.  
D. Ignoring duplicate records.

**14. What does a file hash help verify?**

A. Whether the data is lawful.  
B. Whether the dataset is unbiased.  
C. Whether a file's content has changed relative to a recorded hash.  
D. Whether the annotation is semantically correct.

**15. When is a dataset ready for annotation handoff?**

A. As soon as it downloads.  
B. When it passes a JSON parser, regardless of permissions.  
C. When required readiness checks, including provenance, rights, privacy, structure and content, have been completed.  
D. When the project folder contains many files.

### Answer key and explanations

1. **B — Provenance explains origin and history.** It allows reviewers to understand source versions, acquisition and transformations.
2. **C — Access is not the same as reuse permission.** Copyright, licence, privacy, terms and other rights may still apply.
3. **B — Synthetic data can be designed for controlled practice.** It can reduce the need to process real customer records, but still needs review and honest disclosure.
4. **B — Minimise data to what is necessary.** Unneeded fields create avoidable privacy and security risk.
5. **C — Pseudonymised data may still be personal data.** Additional information can make re-identification possible.
6. **B — Provenance needs enough detail to trace the source.** A downloader's name alone does not establish rights, version or transformations.
7. **B — Designed coverage is not population evidence.** A balanced teaching set cannot support claims about real-world frequency.
8. **C — Unresolved rights should block use.** Convenience does not establish permission.
9. **A — Preserve source integrity and lineage.** Separate source and prepared versions make changes auditable.
10. **B — Cleaning can destroy task evidence.** Normalisation must be driven by explicit annotation requirements.
11. **C — Stable IDs support reliable linking.** Row positions and personal identifiers are poor substitutes.
12. **B — A data dictionary defines the structure.** It helps annotators, reviewers and downstream users interpret fields consistently.
13. **B — Keep dependent records in the same split when appropriate.** Group-level splitting can prevent near-duplicate or related content from leaking across subsets.
14. **C — A hash helps detect file changes.** It does not prove rights, quality or semantic correctness.
15. **C — Readiness is broader than technical parsing.** Rights, privacy, content and structural checks must all be addressed.

## 22. Reusable project templates

Adapt these templates to the actual dataset, licence, project and jurisdiction. Replace prompts with evidence; do not leave assumptions looking like approvals.

### 22.1 Dataset inventory template

~~~markdown
# Dataset Inventory

- Dataset ID:
- Dataset name:
- Version:
- Owner / steward:
- Date created or acquired:
- Intended use:
- Modality:
- Format:
- Language(s):
- Record / file count:
- Unit of analysis:
- Source categories:
- Rights / permission basis:
- Sensitivity classification:
- Storage location:
- Access roles:
- Retention / deletion:
- Known limitations:
- Status: Draft / In review / Ready / Retired
~~~

### 22.2 Provenance and rights register template

| Source ID | Source / creator | URL or reference | Version / date | Acquisition method | Licence / permission | Intended use allowed? | Restrictions | Decision / reviewer |
|---|---|---|---|---|---|---|---|---|
| SRC-001 | [Source] | [Reference] | [Version] | [Method] | [Exact terms] | [Yes / No / Hold] | [Conditions] | [Decision] |

### 22.3 Data statement template

~~~markdown
# Dataset Statement

## Identity
- Dataset name:
- Version:
- Owner / steward:
- Date:

## Purpose and intended use
- Why was the dataset created or selected?
- Which tasks are appropriate?
- Which uses are outside scope?

## Composition
- Modality:
- Record count:
- Unit of analysis:
- Languages:
- Collection / generation period:
- Inclusion and exclusion rules:

## Source and provenance
- Source categories:
- Creation or acquisition method:
- Source versions:
- Transformation history:

## Rights and permissions
- Licence / permission basis:
- Attribution:
- Restrictions:
- Portfolio / redistribution conditions:

## Privacy and safety
- Personal data assessment:
- Sensitive content assessment:
- De-identification or minimisation:
- Access and retention controls:

## Quality and representation
- Coverage:
- Known gaps:
- Synthetic or sampling limitations:
- Potential bias:

## Maintenance
- Versioning approach:
- Correction process:
- Contact / responsible role:
~~~

### 22.4 Data preparation log template

| Step ID | Input version | Operation | Reason | Tool / version | Responsible role | Output version | Validation |
|---|---|---|---|---|---|---|---|
| PREP-001 | 0.1 | Assign stable IDs | Enable traceability | [Tool] | [Role] | 0.2 | Unique ID check |

### 22.5 Dataset release manifest template

| File path | Description | Version | Rights / sensitivity | Required? | Hash (algorithm) |
|---|---|---|---|---|---|
| data/prepared/feedback_ready_v1.jsonl | Prepared synthetic records | 1.0 | Approved synthetic content | Yes | [SHA-256] |
| documentation/taxonomy.yaml | Label definitions | 1.0 | Project asset | Yes | [SHA-256] |
| schema/annotation.schema.json | Annotation schema | 1.0 | Project asset | Yes | [SHA-256] |

### 22.6 Dataset readiness checklist

**Purpose and scope**
- [ ] Intended use is documented.
- [ ] Unit of analysis is clear.
- [ ] Inclusion and exclusion rules are defined.
- [ ] Required fields are justified by purpose.

**Source and rights**
- [ ] Every source has a provenance entry.
- [ ] Exact licence or permission basis is recorded.
- [ ] Planned use is compatible with source conditions.
- [ ] Attribution and redistribution conditions are addressed.
- [ ] Portfolio publication has been assessed separately.

**Privacy and safety**
- [ ] Unnecessary personal information has been removed or excluded.
- [ ] Sensitive content has been reviewed.
- [ ] External tool access is authorised.
- [ ] Retention and deletion expectations are known.
- [ ] Public release files and screenshots have been checked.

**Technical readiness**
- [ ] Files are readable and correctly encoded.
- [ ] Record IDs are unique and stable.
- [ ] Required fields and data types are valid.
- [ ] Duplicates and corrupt records are handled.
- [ ] Source references resolve.
- [ ] Data dictionary and schema agree.

**Documentation and handoff**
- [ ] Dataset inventory is complete.
- [ ] Data statement is complete.
- [ ] Transformations and versions are recorded.
- [ ] Limitations are documented.
- [ ] Release manifest is complete.
- [ ] Readiness decision is recorded.

## 23. Common dataset preparation failures

1. **Assuming a public webpage grants reuse rights.** Accessibility and permission are different questions.
2. **Failing to preserve source versions.** A URL alone may not identify the exact data used.
3. **Treating synthetic data as automatically safe.** Generated examples can reproduce stereotypes or accidental personal information.
4. **Calling synthetic examples real feedback.** This misrepresents the evidence and undermines trust.
5. **Collecting unnecessary personal information.** Every extra field can increase risk.
6. **Removing all metadata.** Some metadata is essential for provenance, alignment and validation.
7. **Over-cleaning the data.** Transformations can remove evidence needed by the task.
8. **Using row numbers as identifiers.** Sorting or filtering can break references.
9. **Ignoring near-duplicates.** Related records may distort review or model evaluation.
10. **Splitting related records carelessly.** This can create leakage.
11. **Keeping licence notes separate from the actual source files.** Rights information may be lost when files are copied.
12. **Publishing the working folder.** Drafts may contain comments, restricted data or temporary files.
13. **Creating a data statement with unsupported claims.** Describe only what was actually checked.
14. **Treating a hash as proof of quality.** Hashes verify file identity, not correctness or rights.
15. **Starting annotation before readiness review.** A dataset can be structurally valid but still unsuitable or unauthorised.

## 24. Reflection

Consider these questions as you read:

1. When would synthetic data be preferable to an openly licensed dataset?
2. What evidence would you need before using a public dataset in a commercial project?
3. Which transformations could damage the evidence required by a particular annotation task?
4. How would you explain the limitations of a deliberately balanced synthetic dataset?
5. Why might a de-identified dataset still create privacy risk?
6. What should happen when the licence permits research but portfolio publication is unclear?
7. Which project assets would be most important for an external reviewer?
8. How can a small project remain reproducible without publishing confidential details?

## 25. Completion criteria

You have completed this lesson when you can:

1. Distinguish synthetic, public-domain, openly licensed and authorised data.
2. Assess source suitability for a stated purpose.
3. Document provenance and exact rights conditions.
4. Apply data minimisation and privacy-aware source selection.
5. Design synthetic examples with transparent coverage limitations.
6. Build a dataset inventory, profile and data statement.
7. Prepare data without destroying task-relevant evidence.
8. Assign stable identifiers and preserve referential integrity.
9. Assemble taxonomy, guideline, schema and supporting project assets.
10. Explain sampling, dataset splits and leakage risks.
11. Version datasets and record transformation lineage.
12. Validate rights, privacy, content and technical readiness.
13. Produce a reproducible handoff package and release manifest.

## 26. Lesson summary

A responsible practice dataset is not simply data that can be downloaded or generated. It is a controlled project asset with a clear purpose, traceable origin, appropriate permissions, documented limitations and a reproducible preparation history.

Remember:

- Choose data based on intended use, not convenience.
- Public access does not automatically mean reuse permission.
- Record provenance and exact licence conditions.
- Minimise personal and sensitive information.
- Treat synthetic data honestly and review it carefully.
- Preserve original sources and document transformations.
- Use stable IDs and maintain referential integrity.
- Keep dataset, taxonomy, guideline and schema versions aligned.
- Avoid leakage and misleading claims about sample coverage.
- Validate rights, privacy, quality and structure before annotation.
- Release only approved files with a clear manifest and handoff note.

The next lesson moves into execution: how to run an end-to-end annotation project, organise work batches, apply guidelines consistently, manage progress, resolve issues and maintain operational control from first record to final delivery.

## 27. Further reading and reference points

Use current official documentation and the rules applicable to the source, project and jurisdiction.

- **Creative Commons — About CC Licences:** licence conditions, attribution and sharing. https://creativecommons.org/share-your-work/cclicenses/
- **Creative Commons — CC0:** information about the CC0 public-domain dedication. https://creativecommons.org/public-domain/cc0/
- **W3C PROV Overview:** concepts for documenting provenance. https://www.w3.org/TR/prov-overview/
- **W3C Data Catalog Vocabulary (DCAT):** vocabulary for describing datasets and data catalogues. https://www.w3.org/TR/vocab-dcat-3/
- **W3C Data on the Web Best Practices:** recommendations for discoverability, provenance, quality and reuse. https://www.w3.org/TR/dwbp/
- **JSON Schema:** vocabulary for describing and validating JSON structures. https://json-schema.org/
- **NIST Privacy Framework:** voluntary privacy-risk management guidance. https://www.nist.gov/privacy-framework
- **NIST AI Risk Management Framework:** guidance for identifying and managing AI-related risks. https://www.nist.gov/itl/ai-risk-management-framework
- **Datasheets for Datasets:** research proposing structured documentation of dataset motivation, composition, collection and uses. https://arxiv.org/abs/1803.09010
- **Data Statements for NLP:** research on documenting language data and its context. https://aclanthology.org/Q18-1041/
- **Git documentation:** version control and change history. https://git-scm.com/doc

These references are learning resources. They do not replace legal advice, source-specific licence review, contractual terms or an organisation's privacy and security policies.

---

**End of Module 10, Lesson 03.**

**Next lesson: Module 10, Lesson 04 — Executing an End-to-End Annotation Project.**
