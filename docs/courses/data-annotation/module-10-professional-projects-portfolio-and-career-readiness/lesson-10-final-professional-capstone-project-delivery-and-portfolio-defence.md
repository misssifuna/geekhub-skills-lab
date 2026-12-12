# Module 10, Lesson 10 — Final Professional Capstone: Project Delivery and Portfolio Defence

## Lesson purpose

This is the culminating lesson of the Professional Data Annotation and AI Data Operations course. It brings together the technical, operational, quality, ethical and professional capabilities developed across all ten modules.

The capstone is not a collection of disconnected exercises. It is an end-to-end professional demonstration: define a problem, establish a lawful and safe dataset, design an annotation system, execute the work, validate the outputs, document the evidence, package a reproducible delivery, present a portfolio case study and defend the decisions.

A successful capstone does not need to be enormous. It must be appropriately scoped, technically coherent, ethically responsible, transparent about limitations and strong enough that another competent practitioner can inspect the evidence and understand what was done.

The course uses a fictional service-feedback project as a running example. All records, names, metrics and results in that example are synthetic and illustrative. Learners must use public-domain, appropriately licensed, synthetic or explicitly authorised material for their own projects.

## Learning outcomes

By the end of this lesson, learners should be able to:

1. Integrate project scoping, requirements, dataset preparation, annotation, quality assurance and reporting into one coherent delivery.
2. Define a capstone question, intended use, scope, exclusions, stakeholders and acceptance criteria.
3. Establish dataset provenance, lawful-use evidence, privacy safeguards and version control.
4. Design and apply a suitable taxonomy, annotation schema and decision guidelines.
5. Execute a pilot, calibrate annotators, manage production and document exceptions.
6. Validate data structurally, semantically and through human review.
7. Interpret quality evidence without overstating what the measurements establish.
8. Resolve disagreements through documented adjudication and controlled guideline changes.
9. Produce a reproducible, secure and clearly organised delivery package.
10. Build a portfolio case study and presentation that distinguish personal contribution from team work.
11. Defend project choices, limitations, risks and improvement priorities.
12. Reflect on professional readiness and produce a credible next-step development plan.

## 1. The capstone as an integrated professional demonstration

Across the course, learners have studied text, image, audio, video and LLM annotation; data preparation; annotation tools; reliability; validation; ethics; production workflows; project planning; portfolio development and career readiness.

The capstone tests whether these capabilities can work together in a realistic delivery context.

A professional capstone should answer five questions:

- **What problem was addressed?** State the intended use and the decision or workflow the dataset is meant to support.
- **What was done?** Describe the data, annotation design, workflow, tools and personal contribution.
- **How was quality established?** Show validation rules, review design, results, adjudication and remaining uncertainty.
- **Can the work be inspected?** Provide documentation, version identifiers, representative samples and a reproducible package.
- **What can responsibly be concluded?** Explain what the evidence supports, what it does not support and what should happen next.

A polished slide deck cannot compensate for missing data provenance. A large dataset cannot compensate for an unclear taxonomy. A high agreement score cannot prove that the labels are valid for every downstream use. A professional submission connects claims to evidence.

## 2. Capstone project brief

For this lesson, use the following illustrative project:

**Project name:** Service Feedback Classification and Entity Extraction Dataset.

**Scenario:** A fictional service organisation wants a small, carefully documented practice dataset that demonstrates how customer feedback can be annotated for broad sentiment, issue category and named service entities. The dataset is for training and workflow demonstration only. It is not approved for automated customer decisions, employee performance assessment or production deployment.

**Illustrative project size:** 60 synthetic feedback records.

**Modalities:** Text only for the core capstone. Learners may add a second modality only if it can be handled safely and validated within the available scope.

**Primary tasks:**
- Record-level sentiment classification using a defined label set.
- Issue-category classification using a controlled taxonomy.
- Named entity recognition for explicitly defined entity types.
- Quality review and adjudication of selected records.
- Dataset validation and documented release packaging.

**Intended audience:** A reviewer, trainer or data operations lead assessing whether the learner can deliver a small annotation project responsibly.

**Explicit exclusions:**
- No real customer records or personal data.
- No inference of sensitive attributes.
- No claim that the synthetic data represents real customer populations.
- No production model training or deployment claim.
- No causal claims about service quality.
- No claim that a small practice sample establishes population-level performance.

The project brief must be adapted to the learner's chosen modality and scope. A smaller complete project is preferable to an ambitious incomplete one.

## 3. Define the project question and intended use

A capstone begins with a clear question. For the running example:

> Can we produce a traceable, quality-reviewed practice dataset in which synthetic service-feedback records are consistently labelled for sentiment, issue category and defined service entities?

This question is deliberately about the quality and process of producing the dataset. It does not ask whether customers are satisfied in a real organisation.

Write an intended-use statement that identifies:
- The user of the dataset.
- The task the labels support.
- The context in which the output may be used.
- The decisions the dataset must not support.
- The expected lifespan and maintenance conditions.
- The evidence required before any broader use could be considered.

A useful intended-use statement is specific enough to guide design. Avoid vague statements such as "for AI" or "to improve business." Those phrases do not identify a measurable task or a responsible boundary.

## 4. Scope, deliverables and exclusions

Create a scope baseline before collecting or annotating records.

### In scope

- Project charter and requirements.
- Dataset inventory and provenance register.
- Synthetic record generation or authorised source selection.
- Annotation guideline and label definitions.
- Machine-readable schema.
- Pilot annotation and calibration.
- Main annotation pass.
- Automated and human quality checks.
- Adjudication and issue log.
- Final dataset, documentation and manifest.
- Portfolio case study, presentation and defence.

### Out of scope

- Building or deploying a production classifier.
- Collecting real personal information.
- Making claims about actual customers or organisational performance.
- Expanding the taxonomy after delivery without change control.
- Claiming certification or employment experience from completing the exercise.

### Deliverable register

| ID | Deliverable | Minimum evidence |
|---|---|---|
| D01 | Project brief | Purpose, scope, audience, exclusions and acceptance criteria |
| D02 | Data provenance pack | Source register, licence/use basis, privacy assessment and dataset version |
| D03 | Annotation specification | Taxonomy, definitions, examples, edge cases and schema |
| D04 | Pilot and calibration report | Pilot sample, disagreements, guideline changes and approval |
| D05 | Annotated dataset | Stable IDs, valid labels, traceable versions and status |
| D06 | Quality report | Validation results, review sample, error analysis and limitations |
| D07 | Adjudication record | Disputed items, evidence, decisions and guideline impact |
| D08 | Delivery package | Manifest, documentation, checksums where appropriate and release notes |
| D09 | Portfolio case study | Problem, approach, evidence, contribution, limitations and reflection |
| D10 | Capstone presentation | Clear technical narrative and defence of key decisions |

The deliverable register should include an owner, version, status and reviewer for each item. In an individual project, the learner may hold several roles, but should still distinguish the responsibilities.

## 5. Acceptance criteria and definition of done

Acceptance criteria describe observable conditions, not aspirations.

Example criteria for the running project:

1. All 60 records have unique, stable record identifiers.
2. Every included record has a documented source classification and provenance entry.
3. Every record has a permitted sentiment value or an explicitly permitted unresolved status.
4. Every record has an issue category or a documented reason for an allowed null/other value.
5. Entity spans refer to exact text offsets and valid entity types.
6. All required fields conform to the published schema.
7. No prohibited personal or sensitive information is present in the release package.
8. Automated validation has been run against the identified dataset version.
9. The defined human-review sample has been completed and its selection method documented.
10. Disagreements and corrections have traceable outcomes.
11. The release includes guidelines, schema, data dictionary, validation report and manifest.
12. The portfolio and presentation make no unsupported claims.

A criterion must be testable. "High quality" is not testable until quality dimensions, methods, thresholds and acceptance rules are defined.

A definition of done should also specify who can approve release, how unresolved defects are handled and which risks must be accepted or mitigated before delivery.

## 6. Dataset provenance, rights and privacy

A dataset is not responsible merely because it is small or publicly accessible.

For every source, record:
- Source identifier and description.
- Source owner or publisher, where known.
- Retrieval or creation date.
- Licence, permission or other documented basis for use.
- Permitted purpose and restrictions.
- Whether redistribution is allowed.
- Transformation and filtering performed.
- Privacy and sensitivity review.
- Dataset version and responsible person.

For synthetic data, document how records were generated, what patterns they are intended to represent and what limitations arise from synthetic construction. Synthetic data can still accidentally resemble real people or expose sensitive information if copied from real records or generated carelessly. Review it before publication.

Do not assume that publicly viewable data is automatically reusable, redistributable or appropriate for model training. When rights are unclear, exclude the material or obtain qualified review.

Minimise data. Do not collect fields merely because they might be interesting. Keep identity-bearing information out of the project unless strictly necessary and authorised. For this practice project, it is not necessary.

## 7. Design the annotation taxonomy

A taxonomy should reflect the task, not every concept a learner knows.

For the illustrative dataset, use three independent annotation layers.

### Sentiment

- **positive:** The text expresses a favourable evaluation or experience.
- **negative:** The text expresses an unfavourable evaluation or experience.
- **neutral:** The text is primarily factual or does not express a clear evaluation.
- **mixed:** The text contains materially positive and negative evaluations.
- **uncertain:** The available text does not support a defensible decision under the guideline.

Do not treat a mention of a negative event as automatically negative sentiment if the speaker is clearly praising how it was resolved. Annotate the expressed meaning, not a keyword in isolation.

### Issue category

A controlled example taxonomy:

- **billing_payment**
- **delivery_fulfilment**
- **product_service_quality**
- **account_access**
- **customer_support**
- **technical_problem**
- **other**
- **uncertain**

Define inclusion and exclusion rules for every category. "Other" should mean the issue is understandable but not represented by an existing category. "Uncertain" should mean the available evidence does not support a reliable category decision. They are not interchangeable.

### Entity types

For a small demonstration, define:
- **ORGANISATION:** an explicitly named organisation.
- **PRODUCT_SERVICE:** an explicitly named product or service.
- **LOCATION:** a clearly named geographic or service location, only where relevant to the task.

Do not annotate a personal name or infer a person's identity. If a text contains a type outside the agreed taxonomy, follow the guideline's exclusion rule rather than inventing a new type during production.

## 8. Write annotation guidelines and edge-case rules

The guideline is the operational authority for annotation. It should include:
- Task purpose and intended use.
- Unit of annotation.
- Label definitions.
- Inclusion and exclusion criteria.
- Decision hierarchy.
- Boundary rules for entity spans.
- Treatment of negation, sarcasm, quotations and mixed sentiment.
- Null, other and uncertain handling.
- Examples and counterexamples.
- Escalation procedure.
- Version number and change history.

### Example decision rules

**Negation:** "The delivery was not late" should not be labelled as a late-delivery complaint merely because the word "late" appears.

**Mixed sentiment:** "The product works well, but support never replied" may be mixed sentiment. The issue category should follow the primary task rule; if multiple issue categories are permitted, the schema must say so.

**Quoted text:** Do not attribute quoted words to the reviewer as their own opinion without context. Apply the stated source-of-voice rule.

**Unclear reference:** If an entity boundary or category cannot be resolved from the text, use the permitted uncertain path and record the reason where required.

**Guideline conflict:** Do not silently improvise. Pause the affected item, log the question and escalate to the designated reviewer.

A guideline should be tested against difficult examples before production. If two reasonable annotators interpret a rule differently, improve the rule and record the version change.

## 9. Define the schema and data dictionary

A simple record-level schema could include:

| Field | Type | Rule |
|---|---|---|
| record_id | string | Unique and stable |
| text | string | Synthetic or authorised text |
| sentiment | enum | One permitted value |
| issue_category | enum | One permitted value or documented null |
| entities | array | Zero or more valid entity objects |
| annotation_status | enum | draft, reviewed, adjudicated or excluded |
| guideline_version | string | Version used for annotation |
| annotator_id | pseudonymous string | Use only where required and authorised |
| reviewer_note | string/null | No unnecessary personal information |

An entity object may contain:
- start_offset
- end_offset
- text
- entity_type

Choose and document one offset convention, such as zero-based Unicode code-point offsets, and validate it consistently. Do not mix byte offsets, UTF-16 code units and character offsets. If the platform exports another convention, document the conversion and test it.

A schema should specify required fields, allowed values, null semantics, array rules, offset conventions and version compatibility. A file that parses successfully may still violate semantic requirements.

## 10. Project planning and roles

Even an individual capstone benefits from explicit role separation.

| Role | Responsibility |
|---|---|
| Project lead | Scope, schedule, risks and stakeholder communication |
| Data steward | Provenance, privacy, access and version control |
| Guideline owner | Taxonomy, examples and rule changes |
| Annotator | Apply approved rules consistently |
| QA reviewer | Inspect work independently and report defects |
| Adjudicator | Resolve escalated disagreements and approve decisions |
| Release owner | Validate package, manifest and handoff |

One learner may perform multiple roles, but should not pretend that self-review is equivalent to independent review. State clearly when a project was completed by one person and identify any independent review actually performed.

Create a simple work breakdown:
1. Brief and requirements.
2. Data sourcing and preparation.
3. Taxonomy, guideline and schema.
4. Pilot and calibration.
5. Production annotation.
6. Automated validation.
7. Human review and adjudication.
8. Remediation and release.
9. Portfolio and defence.

Record assumptions, dependencies, risks, milestones and change requests. If the scope changes, assess the impact on time, quality, privacy, rights and acceptance criteria before proceeding.

## 11. Pilot and calibration

Do not begin full production before testing the annotation design.

Select a small pilot that contains ordinary examples and likely edge cases. For the 60-record illustration, a pilot of 8–12 records is a reasonable teaching example, not a universal sample-size rule.

During calibration:
1. Annotators independently label the same pilot items where possible.
2. Compare decisions at the field and span level.
3. Classify disagreements by cause.
4. Identify ambiguous definitions or missing examples.
5. Revise the guideline under version control.
6. Re-annotate affected pilot items where necessary.
7. Record whether the revised rules are sufficiently clear to proceed.

Do not conceal disagreement by editing labels until they match. Agreement is useful evidence only when the task itself is well-defined and the agreement method is appropriate.

For a single-annotator project, perform a documented self-calibration pass after a time gap and seek independent review if available. Describe this accurately; it is not inter-annotator agreement.

## 12. Production annotation workflow

A controlled production sequence:

1. Freeze the approved dataset version and guideline version.
2. Confirm annotator access and tool configuration.
3. Assign stable batches or record ranges.
4. Apply labels using the approved schema.
5. Record uncertainty and escalation cases.
6. Save work at controlled checkpoints.
7. Run automated checks at agreed intervals.
8. Conduct quality review using the planned method.
9. Correct defects with traceable reasons.
10. Adjudicate unresolved disagreements.
11. Freeze the candidate release.
12. Run final validation against that exact candidate.

Track throughput, rework, defect patterns and blocked items, but do not optimise speed at the expense of accuracy. A fast annotation process that creates unreviewed errors is not a successful delivery.

Maintain a clear distinction between original annotation, reviewer correction and adjudicated final value. Preserve history where the tool and project design support it.

## 13. Quality assurance and validation plan

Use multiple layers of validation.

### Structural validation

- File parses correctly.
- Required fields exist.
- Data types are valid.
- Enumerated values are permitted.
- Record identifiers are unique.
- No unexpected columns or malformed rows appear.

### Relational validation

- Entity offsets are within the text bounds.
- Entity text matches the text slice under the documented offset convention.
- Annotation status and review metadata are internally consistent.
- Every record points to the correct guideline version.
- Referenced files and manifest entries exist.

### Semantic validation

- Labels follow the guideline.
- Required fields are not silently omitted.
- "Other" and "uncertain" are used according to their definitions.
- Entity types are appropriate.
- Contradictory or implausible combinations are flagged for review.

### Human review

Define:
- Review objective.
- Population and unit.
- Sampling method.
- Sample size and rationale.
- Reviewer qualifications.
- Rubric and severity levels.
- Defect recording procedure.
- Escalation and adjudication process.
- Acceptance and remediation rules.

A sample can estimate or reveal some kinds of defects, but it does not prove that every unreviewed record is correct. State the sampling limitations.

## 14. Quality metrics and interpretation

Choose metrics that answer a defined question. Examples include:

- **Completeness rate:** proportion of required values present.
- **Schema validity rate:** proportion of records passing structural and type checks.
- **Entity boundary validity:** proportion of entity spans satisfying the documented boundary and offset rules.
- **Review defect rate:** reviewed units with one or more defects divided by reviewed units, under the defined defect rule.
- **Correction rate:** reviewed units requiring correction divided by reviewed units.
- **Agreement:** agreement between annotators on a specified field and unit, using a suitable statistic and documented treatment of prevalence and chance agreement.

Always report numerator, denominator, unit, period, dataset version and method.

Do not report "98% accuracy" unless a valid reference standard and a defined accuracy calculation support that claim. Agreement between annotators is not automatically accuracy. A high completeness rate does not show that labels are semantically correct.

For the synthetic 60-record example, any illustrative metric must be explicitly marked as fictional. Learners must not present invented values as actual measurements.

## 15. Adjudication and error management

Adjudication is a controlled resolution process, not a vote or a way to force uniformity.

For each disputed item, record:
- Item identifier.
- Field or span in dispute.
- Original decisions.
- Relevant guideline clause.
- Evidence considered.
- Final decision and rationale.
- Adjudicator.
- Whether the guideline requires clarification.
- Affected records or batches.
- Date and version.

Use an error taxonomy such as:
- Misread instruction.
- Label-definition ambiguity.
- Boundary inconsistency.
- Missing context.
- Tool or export defect.
- Schema violation.
- Unsupported inference.
- Data-source issue.
- Human oversight.

Look for patterns, not just isolated corrections. If one rule causes repeated errors, update the guideline, communicate the change and determine whether previously completed work needs review.

## 16. Ethics, safety and professional integrity

The capstone must demonstrate responsible practice.

- Use data only when the intended use is permitted.
- Minimise collection and retention.
- Do not publish private, confidential or personal data.
- Do not infer sensitive traits without a lawful, necessary and explicitly approved task design.
- Restrict access to project assets.
- Use secure storage and transfer practices appropriate to the data.
- Keep secrets, tokens and credentials out of repositories.
- Document AI assistance where required.
- Distinguish synthetic examples from real observations.
- Do not fabricate reviewers, metrics, tools, certifications or client approval.
- Do not misrepresent team work as individual work.
- Remove restricted assessment content from public materials.
- Disclose limitations and unresolved risks.

If a privacy, security or rights issue is discovered, pause the affected activity, restrict access where appropriate, preserve relevant incident information and follow the organisation's approved escalation procedure. Do not independently decide that a serious issue can be ignored because the dataset is small.

## 17. Tooling, reproducibility and version control

Use tools that support the project's actual requirements. A spreadsheet may be sufficient for a small structured text exercise; an annotation platform may be appropriate for more complex tasks. The tool does not replace the specification.

Document:
- Tool and version.
- Export format.
- Schema version.
- Guideline version.
- Dataset version.
- Validation script or procedure.
- Dependencies and configuration needed to reproduce checks.
- Known limitations or manual steps.

Use version control for guidelines, schemas, scripts and documentation. Avoid placing sensitive source data in a public repository. If the dataset cannot be shared, provide a safe synthetic sample and a clear description of the restricted artefact without exposing it.

A reproducibility statement should say what another person can repeat, what access they need and what cannot be reproduced because of rights, privacy or tool restrictions.

## 18. Release packaging and handoff

A suggested package structure:

~~~text
capstone-service-feedback/
├── README.md
├── project/
│   ├── project-brief.md
│   ├── requirements.md
│   └── risk-register.md
├── data/
│   ├── README.md
│   ├── synthetic-sample.jsonl
│   └── data-dictionary.md
├── annotation/
│   ├── guidelines-v1.0.md
│   ├── schema-v1.0.json
│   └── taxonomy.md
├── quality/
│   ├── validation-plan.md
│   ├── validation-report.md
│   ├── review-log.csv
│   └── adjudication-log.csv
├── reports/
│   ├── final-project-report.md
│   └── limitations-register.md
├── portfolio/
│   ├── case-study.md
│   └── presentation-outline.md
└── release/
    ├── manifest.txt
    └── release-notes.md
~~~

Adapt the structure to the actual project. Do not create empty files merely to make a folder look complete.

The README should explain:
- Project purpose and intended use.
- Contents of the package.
- How to inspect the data.
- Dataset and schema versions.
- How validation was performed.
- How to interpret statuses and nulls.
- Restrictions on reuse.
- Known limitations.
- Contact or ownership information appropriate for a public portfolio.

A manifest should list release artefacts and versions. Where appropriate, include checksums to detect accidental changes. A checksum establishes file integrity relative to the recorded value; it does not establish correctness or authenticity of the data.

## 19. Final project report

A professional report should contain:

1. Executive summary.
2. Problem statement and intended use.
3. Scope and exclusions.
4. Data sources, provenance and permissions.
5. Taxonomy, guidelines and schema.
6. Tools and workflow.
7. Pilot and calibration.
8. Production approach.
9. Validation and human review methods.
10. Results with denominators and limitations.
11. Adjudication and corrective actions.
12. Ethical and operational controls.
13. Release contents and reproducibility.
14. Risks and unresolved issues.
15. Recommendations and next steps.

Separate observed results from interpretation. Label illustrative or synthetic results clearly. Include enough method detail for a reviewer to understand how the reported values were produced.

## 20. Portfolio case study

The case study should tell a concise, evidence-backed story.

### Recommended structure

**Title:** A clear description of the task and modality.

**Context:** What problem or workflow was addressed?

**Objective:** What was the project designed to demonstrate?

**My role:** Which tasks did the learner personally perform? Which were completed by others?

**Data:** What was the source, size, format, permission basis and limitation?

**Method:** What taxonomy, guideline, schema and tools were used?

**Quality:** Which checks and review methods were applied? What did they establish?

**Outcome:** What artefacts were delivered and what evidence supports the claims?

**Limitations:** What remains uncertain, incomplete or unsuitable for broader use?

**Reflection:** What would be improved in the next iteration?

### Evidence-to-claim examples

| Claim | Suitable evidence |
|---|---|
| "Designed an annotation taxonomy" | Versioned taxonomy and guideline |
| "Prepared a dataset" | Provenance register, preparation notes and dataset manifest |
| "Applied NER" | Representative labelled spans and offset validation |
| "Performed quality review" | Review plan, sample record and defect log |
| "Resolved disagreements" | Adjudication record and rationale |
| "Delivered a reproducible package" | README, manifest, schema and reproducibility instructions |

Avoid unsupported claims such as "expert annotator", "production-grade dataset" or "100% accurate" unless the evidence and scope genuinely justify them.

## 21. Technical presentation

A 8–12 slide presentation is usually sufficient for a small capstone. The exact length should follow the assessment brief.

Suggested sequence:
1. Title, learner and project.
2. Problem and intended use.
3. Scope and acceptance criteria.
4. Data provenance and safeguards.
5. Taxonomy, guidelines and schema.
6. Workflow and tools.
7. Quality plan and validation evidence.
8. Results, defects and adjudication.
9. Delivery package and portfolio artefacts.
10. Limitations, reflection and next steps.

Use readable diagrams, concise tables and carefully selected synthetic examples. Label all illustrative metrics. Do not show confidential records, access tokens, private platform screens or another person's work without permission.

## 22. The portfolio defence

The defence is a structured professional conversation. The learner must explain the reasoning behind the work, not simply read the slides.

A reviewer may ask:
- Why did you choose this project?
- Why is the dataset appropriate for the stated purpose?
- How did you establish that the source could be used?
- Why did you choose these labels?
- What happened when the guideline did not cover an example?
- How did you validate entity offsets?
- What does your quality metric actually measure?
- What are the limitations of your review sample?
- Which decisions did you personally make?
- What would make the dataset unsuitable for production use?
- What would you change if the dataset grew tenfold?
- What evidence would you need before recommending downstream deployment?

A strong answer follows a simple pattern:
1. State the decision.
2. Explain the requirement or evidence behind it.
3. Describe the trade-off.
4. Acknowledge the limitation.
5. Identify the next control or improvement.

It is acceptable to say, "I do not have enough evidence to conclude that." Professional judgement includes knowing when a claim cannot be defended.

## 23. Capstone assessment rubric

Use the rubric below as a proposed teaching instrument. GeekHub should approve final assessment policy, thresholds, moderation and certification rules before applying it to a formal cohort.

| Dimension | Weight | Strong evidence |
|---|---:|---|
| Project design and scope | 10% | Clear purpose, boundaries, requirements and acceptance criteria |
| Data provenance and responsibility | 10% | Rights, privacy, minimisation and source traceability |
| Annotation design | 15% | Suitable taxonomy, guideline, schema and edge-case rules |
| Execution and workflow | 15% | Controlled pilot, calibration, production and issue management |
| Quality and validation | 20% | Appropriate checks, review, metrics, adjudication and interpretation |
| Documentation and delivery | 10% | Complete, organised, versioned and inspectable package |
| Portfolio and presentation | 10% | Clear, accurate and evidence-backed communication |
| Defence and reflection | 10% | Sound reasoning, honest limitations and practical improvement plan |
| **Total** | **100%** | |

### Performance bands

- **Exemplary:** Work is coherent, well-evidenced, responsibly scoped and independently inspectable. Decisions and limitations are defended with precision.
- **Competent:** Core requirements are met. Minor gaps do not undermine the stated purpose, and the learner can explain the remaining limitations.
- **Developing:** Some core components exist, but important evidence, consistency, documentation or validation is incomplete.
- **Not yet demonstrated:** Critical requirements are missing, unsafe practices remain, or claims cannot be supported by the submitted work.

A serious rights, privacy or security failure should trigger the approved safety and remediation process regardless of the numerical score. A high average must not override a critical ethical failure.

## 24. Worked example: fictional 60-record service-feedback project

The following is a teaching illustration, not a report of real annotation work.

### Project setup

- 60 synthetic text records.
- Three annotation layers: sentiment, issue category and named entities.
- One versioned guideline and one schema.
- A pilot of 10 records.
- Main annotation after pilot clarification.
- Structural and semantic validation.
- A documented human-review sample.
- Adjudication of selected disagreements.
- A release package with portfolio case study.

### Example record

~~~json
{
  "record_id": "SF-0007",
  "text": "The delivery arrived late, but support resolved the issue quickly.",
  "sentiment": "mixed",
  "issue_category": "delivery_fulfilment",
  "entities": [],
  "annotation_status": "reviewed",
  "guideline_version": "1.0"
}
~~~

The example illustrates a possible decision under a defined guideline. A different task design might permit multiple issue categories or require a different primary-issue rule. The guideline must resolve that choice before production.

### Example entity record

~~~json
{
  "record_id": "SF-0012",
  "text": "I contacted Acme Support about the Nova plan.",
  "sentiment": "neutral",
  "issue_category": "customer_support",
  "entities": [
    {
      "start_offset": 10,
      "end_offset": 23,
      "text": "Acme Support",
      "entity_type": "ORGANISATION"
    },
    {
      "start_offset": 33,
      "end_offset": 42,
      "text": "Nova plan",
      "entity_type": "PRODUCT_SERVICE"
    }
  ],
  "annotation_status": "reviewed",
  "guideline_version": "1.0"
}
~~~

Offsets in an actual project must be calculated and validated using the documented convention. The learner should not copy illustrative offsets without checking the exact string and indexing rules.

### Example quality report language

A responsible report might say:

> The candidate release contains 60 synthetic records. Automated structural checks were run against schema version 1.0, and the documented human-review procedure was applied to the selected review sample. The review findings and corrections are recorded in the quality folder. These results describe this synthetic practice dataset only; they do not establish real-world customer sentiment, population representativeness or production readiness.

This language separates what was done from what cannot be concluded.

## 25. Final capstone checklist

### Project design
- [ ] Problem statement and intended use are clear.
- [ ] Scope, exclusions and stakeholders are documented.
- [ ] Acceptance criteria are testable.
- [ ] Risks, assumptions and dependencies are recorded.

### Data and ethics
- [ ] Every source has a provenance record.
- [ ] Rights and permitted use have been checked.
- [ ] Privacy and minimisation controls are documented.
- [ ] No unauthorised personal or confidential data is included.
- [ ] Synthetic content is identified as synthetic.

### Annotation system
- [ ] Taxonomy and label definitions are complete.
- [ ] Guidelines include edge cases and escalation.
- [ ] Schema and data dictionary are versioned.
- [ ] Offset and null conventions are explicit.
- [ ] Pilot and calibration findings are documented.

### Execution and quality
- [ ] Production followed the approved workflow.
- [ ] Uncertainty and exceptions were logged.
- [ ] Structural and semantic validation was run.
- [ ] Human-review method and sample are described.
- [ ] Defects, corrections and adjudication are traceable.
- [ ] Metrics include denominators and limitations.

### Delivery and portfolio
- [ ] Release package is organised and inspectable.
- [ ] README and manifest are present.
- [ ] Versions and release notes are recorded.
- [ ] Portfolio claims are supported by evidence.
- [ ] Personal and team contributions are distinguished.
- [ ] Limitations and next steps are stated.

### Defence
- [ ] Presentation explains the problem, method, evidence and outcome.
- [ ] Learner can defend key decisions.
- [ ] Learner can explain what the metrics do not prove.
- [ ] Learner can identify risks and improvement priorities.
- [ ] No confidential or restricted material is disclosed.

## 26. Practical labs

The labs are designed as a coherent capstone sequence. They can be completed later in the GeekHub Skills Lab practice environment. Use synthetic or authorised material only.

### Lab 1 — Capstone charter and acceptance criteria

**Objective:** Define a project that is achievable and assessable.

**Tasks:**
1. Choose a modality and annotation task.
2. Write a one-paragraph problem statement.
3. Define intended use and prohibited use.
4. Identify stakeholders and project roles.
5. Set scope, exclusions, deliverables and milestones.
6. Write at least eight measurable acceptance criteria.
7. Create a short risk register.

**Submission evidence:** Project charter, deliverable register and acceptance criteria.

**Success standard:** Another person can tell what the project will deliver and how completion will be judged.

### Lab 2 — Dataset provenance and responsible sourcing

**Objective:** Demonstrate lawful, traceable and privacy-conscious data preparation.

**Tasks:**
1. Select a synthetic, public-domain, licensed or explicitly authorised source.
2. Record source, date, rights basis and restrictions.
3. Define retention and access controls.
4. Identify personal or sensitive information risks.
5. Document transformations and exclusions.
6. Produce a dataset inventory and version identifier.

**Submission evidence:** Provenance register, privacy review and inventory.

**Success standard:** Each included asset has a documented basis for use and a traceable origin.

### Lab 3 — Taxonomy, guidelines and schema

**Objective:** Create an operational annotation specification.

**Tasks:**
1. Define label names and descriptions.
2. Write inclusion and exclusion rules.
3. Create positive, negative and edge-case examples.
4. Specify uncertain, null and other handling.
5. Design a machine-readable schema.
6. Define offset and version conventions.
7. Review the guideline for ambiguity.

**Submission evidence:** Taxonomy, guideline, schema and data dictionary.

**Success standard:** Two competent annotators should be able to apply the rules without relying on undocumented assumptions.

### Lab 4 — Pilot and calibration

**Objective:** Test the specification before full production.

**Tasks:**
1. Select a small representative pilot.
2. Annotate independently where possible.
3. Compare decisions.
4. Categorise disagreements.
5. Revise unclear rules.
6. Recheck affected pilot records.
7. Record the approval decision and version.

**Submission evidence:** Pilot sample, disagreement log and calibration report.

**Success standard:** The learner can explain what changed as a result of the pilot and why production may proceed.

### Lab 5 — Production execution and issue control

**Objective:** Complete annotation under a controlled workflow.

**Tasks:**
1. Freeze the dataset and guideline versions.
2. Create batches and status tracking.
3. Annotate the agreed records.
4. Record uncertainties and escalations.
5. Monitor progress and rework.
6. Preserve correction history.
7. Produce a completion summary.

**Submission evidence:** Annotated dataset, workflow log and issue register.

**Success standard:** Work is traceable to the applicable instructions and unresolved issues are visible.

### Lab 6 — Validation, review and adjudication

**Objective:** Establish quality evidence and resolve defects.

**Tasks:**
1. Write structural and semantic validation checks.
2. Validate required fields, IDs, enums and offsets.
3. Define a human-review method.
4. Record defects and severity.
5. Adjudicate disputed items.
6. Identify root causes and corrective actions.
7. Produce a quality report with denominators.

**Submission evidence:** Validation output, review log, adjudication log and quality report.

**Success standard:** The report accurately describes the checks performed and does not overstate their coverage.

### Lab 7 — Release package and portfolio case study

**Objective:** Prepare an inspectable professional delivery.

**Tasks:**
1. Organise the project artefacts.
2. Write the README and data dictionary.
3. Prepare a manifest and release notes.
4. Confirm versions and access restrictions.
5. Select safe representative examples.
6. Write the case study using evidence-to-claim mapping.
7. Document limitations and reproducibility.

**Submission evidence:** Release package and portfolio case study.

**Success standard:** A reviewer can understand the project, inspect the evidence and identify restrictions without needing private verbal explanations.

### Lab 8 — Presentation and portfolio defence

**Objective:** Demonstrate professional reasoning and reflective practice.

**Tasks:**
1. Prepare an 8–12 slide presentation.
2. Explain the problem, data, method, workflow and quality evidence.
3. Identify three important decisions and their trade-offs.
4. Explain at least three limitations.
5. Prepare answers to likely reviewer questions.
6. Deliver a timed presentation.
7. Write a reflection and next-steps plan.

**Submission evidence:** Slides, defence notes, reviewer feedback and reflection.

**Success standard:** The learner can explain what was done, why it was done, what the evidence supports and what should happen next.

## 27. Knowledge check

Choose the best answer for each question. The answer key includes explanations.

**1. What is the central purpose of the final capstone?**

A. Produce the largest possible dataset.  
B. Demonstrate an integrated, responsible and evidence-backed professional workflow.  
C. Use as many annotation tools as possible.  
D. Achieve a perfect score on every metric.

**2. Which statement best describes an intended-use boundary?**

A. It is a list of all possible future uses.  
B. It defines the users, task, context and prohibited or unsupported uses.  
C. It is the same as a dataset licence.  
D. It can be omitted for synthetic data.

**3. Why should acceptance criteria be measurable?**

A. To make the report longer.  
B. To ensure completion can be assessed against observable evidence.  
C. To guarantee there will be no defects.  
D. To replace annotation guidelines.

**4. A dataset is publicly viewable. What should the project lead conclude?**

A. It can always be redistributed.  
B. It can always be used for model training.  
C. Its rights and permitted uses still need to be checked.  
D. It no longer needs provenance.

**5. What is the main purpose of a pilot?**

A. Increase the final dataset size.  
B. Test the task design and identify ambiguities before production.  
C. Replace quality assurance.  
D. Prove that all annotators are experts.

**6. Two annotators disagree on a label. What is the best next step?**

A. Delete the record.  
B. Pick the faster annotator's answer.  
C. Apply the adjudication process and document the evidence and rationale.  
D. Change the guideline without recording a version.

**7. Which statement about agreement and accuracy is correct?**

A. They are always identical.  
B. High agreement proves the taxonomy is valid.  
C. Agreement measures consistency under a defined method; accuracy requires an appropriate reference standard.  
D. Agreement is never useful.

**8. Why must an entity-offset convention be documented?**

A. Different tools and languages can count text positions differently.  
B. Offsets are only decorative metadata.  
C. It removes the need for schema validation.  
D. It guarantees correct entity types.

**9. What should a quality metric report include?**

A. A percentage only.  
B. Numerator, denominator, unit, method, period and dataset version.  
C. The annotator's name only.  
D. A claim that all records are correct.

**10. What does a checksum establish?**

A. That the labels are semantically correct.  
B. That the dataset is representative.  
C. File integrity relative to the recorded checksum value.  
D. That the source licence permits redistribution.

**11. Which is the strongest portfolio claim?**

A. "I am an expert in every annotation modality."  
B. "I achieved perfect accuracy."  
C. "I designed a versioned text-classification guideline and validated the exported schema against documented checks."  
D. "I built production AI" when no model was deployed.

**12. A reviewer asks whether the sample proves performance across all future data. What should the learner say?**

A. Yes, because the sample passed review.  
B. Yes, if the sample contains at least 60 records.  
C. No; explain the sample's scope and limits, then identify what further evidence is needed.  
D. Avoid answering.

**13. Which action is appropriate after discovering a possible privacy incident?**

A. Ignore it if the project is small.  
B. Publish the dataset quickly.  
C. Pause affected activity, restrict access where appropriate and follow the approved escalation process.  
D. Delete all logs immediately.

**14. What is the purpose of the portfolio defence?**

A. Test whether the learner can memorise slides.  
B. Assess the learner's ability to explain and justify decisions, evidence and limitations.  
C. Require the learner to claim expertise.  
D. Replace the project artefacts.

**15. Which outcome best demonstrates professional readiness?**

A. A visually attractive presentation with no supporting files.  
B. A large dataset with no provenance.  
C. A coherent, inspectable delivery with defensible decisions, transparent limitations and an improvement plan.  
D. A high throughput figure without quality evidence.

## 28. Answer key and explanations

1. **B — Demonstrate an integrated, responsible and evidence-backed professional workflow.** The capstone assesses the complete chain from project definition through delivery and defence, not size or tool count.

2. **B — It defines the users, task, context and prohibited or unsupported uses.** Intended use is a practical boundary for data collection, annotation design, interpretation and release.

3. **B — To ensure completion can be assessed against observable evidence.** Measurable criteria make review consistent and expose gaps before release.

4. **C — Its rights and permitted uses still need to be checked.** Public accessibility does not automatically grant reuse, redistribution or training rights.

5. **B — Test the task design and identify ambiguities before production.** A pilot reveals unclear rules, missing edge cases and operational issues while they are still manageable.

6. **C — Apply the adjudication process and document the evidence and rationale.** A controlled decision preserves traceability and may reveal the need to improve a guideline.

7. **C — Agreement measures consistency under a defined method; accuracy requires an appropriate reference standard.** Annotators can agree and still share a systematic misunderstanding.

8. **A — Different tools and languages can count text positions differently.** A documented convention makes offsets interpretable and allows reliable validation.

9. **B — Numerator, denominator, unit, method, period and dataset version.** A percentage without its measurement context can mislead reviewers.

10. **C — File integrity relative to the recorded checksum value.** A checksum can reveal an unexpected file change; it cannot prove semantic correctness, representativeness or legal permission.

11. **C — The versioned guideline and validation claim.** This statement is specific, inspectable and limited to work that can be demonstrated.

12. **C — Explain the sample's scope and limits and identify further evidence.** Professional judgement requires resisting conclusions that the study design cannot support.

13. **C — Pause, restrict access where appropriate and follow the approved escalation process.** Small projects still require responsible incident handling.

14. **B — Assess the ability to explain and justify decisions, evidence and limitations.** The defence tests reasoning, not merely presentation polish.

15. **C — A coherent, inspectable delivery with defensible decisions, transparent limitations and an improvement plan.** Professional readiness combines technical work, responsibility, communication and reflection.

## 29. Completion criteria

The capstone is complete when the learner has:

- A clear project brief, intended-use statement and scope baseline.
- Testable acceptance criteria and a deliverable register.
- A traceable and responsibly sourced dataset.
- A documented taxonomy, guideline, schema and data dictionary.
- Evidence of pilot testing and calibration.
- An annotated dataset produced under controlled instructions.
- Structural and semantic validation evidence.
- A documented human-review method and findings.
- Traceable corrections and adjudication decisions.
- A quality report that includes denominators and limitations.
- A secure, organised and versioned delivery package.
- A portfolio case study with evidence-backed claims.
- A technical presentation and completed defence.
- A reflective improvement plan.

A learner should not be marked complete merely because files exist. The evidence must be internally consistent, inspectable and appropriate to the project's declared purpose.

## 30. Reflection and professional development plan

The capstone is a milestone, not the end of learning.

After the defence, complete a reflection under these headings:

**What I can now demonstrate:** List specific tasks and link each to evidence.

**What challenged me:** Identify technical, ethical, operational or communication difficulties.

**What changed during the project:** Describe guideline, schema, workflow or scope changes and their reasons.

**What I would improve:** Prioritise improvements by risk and expected value.

**What I need to learn next:** Identify one or two concrete skill gaps, not a vague ambition to learn everything.

**My next professional step:** Select an appropriate next action, such as a supervised project, a role-specific assessment, a portfolio refinement or further study.

A useful development plan includes a target, action, evidence of completion and review date. Keep claims proportional to demonstrated experience.

## 31. Glossary

- **Acceptance criteria:** Observable conditions that a deliverable must satisfy.
- **Adjudication:** A documented process for resolving annotation disagreements.
- **Annotation guideline:** Operational instructions defining how labels are assigned.
- **Calibration:** Comparing and aligning interpretations before or during production.
- **Capstone:** A culminating project that integrates learning outcomes.
- **Data provenance:** Information about where data came from and how it was handled.
- **Data dictionary:** Documentation of fields, types, meanings and constraints.
- **Dataset manifest:** An inventory of files, versions and release contents.
- **Intended use:** The defined task, user and context for which data or outputs are prepared.
- **Inter-annotator agreement:** A measure of consistency between annotators under a specified method.
- **Quality assurance:** Planned activities intended to provide confidence that requirements are met.
- **Release candidate:** A version prepared for final checks before approved delivery.
- **Reproducibility:** The ability to repeat a documented process with the required inputs and environment.
- **Schema:** A formal description of data structure and constraints.
- **Traceability:** The ability to connect data, decisions, versions and outputs to their sources and evidence.

## 32. Further reading and reference directions

Use current official documentation and authoritative guidance when designing real projects. Check the version and applicability of each source before relying on it.

- **W3C Data on the Web Best Practices:** Guidance on data documentation, provenance, quality and reuse.
- **W3C PROV:** A model for representing provenance information.
- **JSON Schema documentation:** Guidance for describing and validating JSON structures.
- **Unicode Standard Annex #29:** Guidance relevant to text segmentation and character boundaries.
- **NIST Privacy Framework:** A resource for identifying and managing privacy risk.
- **NIST AI Risk Management Framework:** Guidance for managing risks associated with AI systems.
- **Datasheets for Datasets:** A research framework for documenting dataset motivation, composition, collection and recommended uses.
- **Model Cards for Model Reporting:** A complementary framework for communicating model context, evaluation and limitations.
- **Relevant data protection authority guidance:** Consult the current rules and official guidance that apply to the project, the data subjects and the jurisdictions involved.
- **Platform and client instructions:** For paid or platform-based work, the current task instructions, confidentiality terms and permitted-use rules take precedence over informal advice.

## Final lesson message

You have reached the final capstone lesson in the course sequence. The goal was never simply to learn how to draw a box, label a sentence, transcribe a recording or score an AI response. Those are individual tasks. Professional data annotation is the disciplined practice of turning data and instructions into reliable, traceable and responsibly managed outputs.

A professional can explain the task, follow the specification, recognise uncertainty, protect the data, validate the work, communicate defects and defend conclusions without exaggerating what the evidence proves.

The strongest portfolio is not the one with the boldest claims. It is the one whose work can be inspected, understood and trusted.

**Congratulations on reaching the capstone. Research carefully. Annotate responsibly. Validate honestly. Deliver professionally.**
