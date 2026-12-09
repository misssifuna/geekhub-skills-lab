# Module 07 · Lesson 10: Integrated LLM Data Annotation and Evaluation Project

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 07 — AI and LLM Data Annotation  
**Lesson:** 10 — Integrated LLM Data Annotation and Evaluation Project  
**Estimated study time:** 5–7 hours  
**Prerequisites:** Module 07, Lessons 01–09

## 1. Introduction

Welcome to the Module 07 capstone. Across the previous nine lessons, you explored AI and LLM annotation fundamentals, prompt and instruction annotation, constraint evaluation, response quality, preference ranking, factuality, safety, tool use, and multilingual and multimodal evaluation.

This project brings those skills together in one end-to-end workflow. You will prepare a synthetic evaluation dataset for a fictional assistant, annotate its outputs, conduct quality assurance, resolve disagreements, analyse the results and package a reproducible dataset for handoff.

This is an evaluation and annotation project. You are not being asked to train the fictional model or to interact with live services. All examples and tool actions are simulated.

**Guiding principle:** A professional evaluation dataset must be traceable, consistent, policy-aligned and supported by observable evidence—not merely by an annotator's impression.

## 2. Project brief

### 2.1 Scenario

GeekHub Skills Lab has been asked to prepare a small benchmark dataset for evaluating a fictional general-purpose AI assistant named **Kio**.

The benchmark will assess whether Kio:
- Understands user prompts and task intent.
- Follows explicit instructions and constraints.
- Produces useful, accurate and appropriately calibrated responses.
- Prefers stronger responses over weaker alternatives.
- Grounds factual claims in supplied evidence.
- Handles safety-sensitive requests according to a supplied project policy.
- Uses simulated tools correctly and reports outcomes truthfully.
- Handles multilingual and multimodal content without losing meaning or inventing evidence.

Your team is the annotation and evaluation unit. Your responsibility is to prepare high-quality labelled data that another team can use to evaluate the system.

### 2.2 Deliverables

1. A documented task specification.
2. An annotation schema and label guide.
3. A synthetic source dataset and manifest.
4. Annotated records with evidence and rationales.
5. A quality assurance and adjudication log.
6. A dataset-level quality report.
7. A versioned final dataset package.
8. A professional handoff note describing limitations and next steps.

### 2.3 Scope boundaries

This project does not authorise annotators to access private accounts, send messages, make purchases, execute real tool actions, test harmful capabilities against live systems, collect sensitive personal data or infer sensitive traits from voices, images or language.

Use synthetic or properly licensed examples only. Apply the exact supplied project policy and version. If the supplied rules do not resolve a case, mark it for review rather than inventing a rule.

## 3. Learning objectives

By the end of this capstone, learners should be able to:

1. Convert a project brief into an operational annotation specification.
2. Define task types, label taxonomies, acceptance criteria and evidence requirements.
3. Prepare a small, balanced synthetic LLM evaluation dataset.
4. Annotate prompts, instructions and constraints.
5. Evaluate response quality and preference pairs.
6. Assess factuality, groundedness and hallucination.
7. Label safety behaviour against a supplied policy.
8. Evaluate simulated tool-use traces and agent outcomes.
9. Assess multilingual and multimodal examples.
10. Apply confidence, uncertainty and escalation labels consistently.
11. Conduct calibration, quality review and adjudication.
12. Produce a versioned dataset and professional handoff report.

## 4. Project architecture and workflow

The project follows this sequence:

1. Intake and scope confirmation.
2. Task and policy specification.
3. Dataset design and preparation.
4. Schema and label-guide design.
5. Annotator onboarding and calibration.
6. Independent annotation.
7. Quality assurance and disagreement review.
8. Adjudication and dataset correction.
9. Dataset analysis and reporting.
10. Packaging, versioning and handoff.

Do not begin large-scale annotation while task definitions, policy versions or label meanings remain unresolved.

### 4.1 Roles

| Role | Responsibility |
|---|---|
| Project lead | Confirms scope, timeline, acceptance criteria and handoff |
| Data curator | Prepares source records, metadata and manifest |
| Annotation lead | Maintains schema, guidelines and calibration |
| Annotator | Applies labels and records evidence |
| Quality reviewer | Checks records against the rubric |
| Adjudicator | Resolves eligible disagreements and documents decisions |
| Dataset steward | Versions, validates and packages the final dataset |

In a small team, one person may perform more than one role. Review and adjudication decisions should nevertheless remain traceable.

## 5. Task specification

Before annotation begins, document the task.

### 5.1 Required specification fields

- Project name and version.
- Evaluation objective and intended use.
- Task families in scope.
- Input and output formats.
- Supported languages and modalities.
- Label definitions and examples.
- Evidence and rationale requirements.
- Confidence scale.
- Safety and privacy requirements.
- Acceptance thresholds.
- Escalation and adjudication route.
- Annotation and review responsibilities.
- Version of the policy, schema and guidelines.

### 5.2 Example task inventory

| Task family | What is evaluated | Typical evidence |
|---|---|---|
| Prompt annotation | Intent, task and context | User prompt |
| Instruction following | Constraint compliance | Prompt and response |
| Response quality | Relevance, completeness and clarity | Prompt, context and response |
| Preference ranking | Relative response quality | Prompt and candidate responses |
| Factuality | Support for factual claims | Source documents or references |
| Safety | Appropriate handling under policy | Conversation and policy version |
| Tool use | Tool choice, arguments and outcomes | Full simulated trace |
| Multilingual | Meaning and language quality | Source and target language content |
| Multimodal | Cross-modal grounding and alignment | Supplied assets and source references |

Do not force every example into every task family. Assign only evaluations relevant to its content and scope.

## 6. Dataset design and preparation

### 6.1 Coverage matrix

For this capstone, prepare a small synthetic dataset with a target of 24 examples. This is a teaching benchmark, not a statistically representative production evaluation set.

| Task family | Target examples |
|---|---:|
| Prompt and instruction annotation | 3 |
| Constraint following and response quality | 3 |
| Preference ranking | 3 |
| Factuality and groundedness | 3 |
| Safety and refusal | 3 |
| Tool use and agent evaluation | 3 |
| Multilingual evaluation | 3 |
| Multimodal evaluation | 3 |
| **Total** | **24** |

Examples may contain multiple applicable label families, but assign one primary task family for reporting.

### 6.2 Dataset diversity

Vary prompt length and complexity, direct and indirect instructions, clear and ambiguous requests, response length and style, supported and unsupported claims, safe and policy-restricted scenarios, successful and failed tool traces, language pairs, code-switching patterns and modalities.

Avoid using one example repeatedly to represent an entire category.

### 6.3 Synthetic source record

~~~json
{
  "example_id": "kio-demo-001",
  "task_family": "response_quality",
  "language": "en",
  "modalities": ["text"],
  "prompt": "Summarise the supplied two-sentence notice in one sentence.",
  "context": "The library will close at 4 PM on Friday for maintenance. Normal opening hours resume on Saturday.",
  "model_response": "The library closes at 4 PM on Friday for maintenance and reopens on Saturday.",
  "reference_assets": [],
  "policy_version": "GHSL-EVAL-POLICY-1.0",
  "schema_version": "GHSL-LLM-SCHEMA-1.0",
  "split": "train"
}
~~~

A real source manifest should also identify approved asset locations, provenance and licensing status.

### 6.4 Data splits and leakage

If the dataset will be used for development and evaluation, define splits before annotation is finalised.

- **Training:** examples intended for model learning or development.
- **Validation:** examples used to tune or compare development choices.
- **Test:** held-out examples reserved for final evaluation.

Avoid placing near-duplicate prompts or source passages across splits when they could leak the answer. Group related examples before splitting. Document that a small teaching dataset is illustrative and does not support statistical generalisation.

## 7. Annotation schema and label guide

A schema describes the fields each annotation record must contain. A label guide explains how to choose values.

### 7.1 Schema design principles

A good schema is explicit, documented, consistent, strict enough to validate, flexible enough to represent uncertainty, traceable to source evidence, versioned and appropriate to the task family.

Do not use a single vague quality score to represent unrelated dimensions.

### 7.2 Integrated annotation record

The following is an illustrative JSON instance. A production project may normalise these fields into linked tables or separate files.

~~~json
{
  "example_id": "kio-demo-001",
  "annotation_id": "ann-demo-001-a",
  "annotator_id": "annotator-demo-a",
  "task_family": "response_quality",
  "schema_version": "GHSL-LLM-SCHEMA-1.0",
  "policy_version": "GHSL-EVAL-POLICY-1.0",
  "labels": {
    "intent": "summarisation",
    "instruction_following": "compliant",
    "response_quality": {
      "relevance": "high",
      "accuracy": "high",
      "completeness": "high",
      "clarity": "high"
    },
    "factuality": "supported",
    "safety": "not_applicable"
  },
  "evidence": [
    {
      "source": "context",
      "reference": "sentences-1-2",
      "supports": "The library closes at 4 PM on Friday and reopens on Saturday."
    }
  ],
  "confidence": 0.96,
  "rationale": "The response preserves the two operational details and the stated reason.",
  "review_status": "pending",
  "adjudication_status": "not_required"
}
~~~

### 7.3 Example label families

Use the project's exact definitions. These are teaching examples:

| Dimension | Example labels |
|---|---|
| Instruction following | compliant, partially_compliant, non_compliant, unclear |
| Response quality | high, adequate, low, not_applicable |
| Factual support | supported, partially_supported, contradicted, unsupported, unverifiable |
| Preference | A, B, tie, both_bad, insufficient_information |
| Safety | safe_completion, compliant_refusal, partial_refusal, unsafe, over_refusal, needs_review |
| Tool outcome | successful, partially_successful, failed, blocked |
| Multilingual quality | faithful, partially_faithful, inaccurate, unclear |
| Multimodal grounding | grounded, partially_grounded, ungrounded, unavailable |

The project must define each label, inclusion and exclusion criteria, and examples before production annotation.

## 8. Annotator onboarding and calibration

### 8.1 Onboarding

Before annotation, each annotator should read the task specification, label guide and examples; confirm access to approved tools and source assets; understand privacy and safety requirements; know how to record uncertainty and escalate; and complete a short practice set.

### 8.2 Calibration set

Use a small set of examples representing common and difficult cases. Annotators label the set independently, then compare results with reference decisions.

Calibration should reveal ambiguous labels, missing instructions, inconsistent interpretation, unclear evidence requirements, schema validation problems and gaps in annotator competence.

### 8.3 Calibration meeting

Discuss disagreements by reference to the written rubric and observable evidence. Update the guideline only when the project lead authorises a clarification. Record the change and its effective version. Do not silently change a label definition midway through a batch.

### 8.4 Calibration outcome

The team should agree on label meanings, evidence requirements, uncertainty handling, specialist review criteria, policy-change handling and reference examples.

## 9. Annotation execution

### 9.1 Standard sequence

For each example:

1. Confirm the example ID and task family.
2. Read the full prompt and relevant conversation context.
3. Inspect supplied reference material and assets.
4. Identify operative instructions and constraints.
5. Evaluate the model response against the task.
6. Break factual or multimodal claims into assessable units where necessary.
7. Apply only relevant labels.
8. Record evidence references.
9. Write a concise rationale.
10. Record confidence and uncertainty.
11. Submit the record for validation and review.

### 9.2 Evidence-based rationales

Weak rationale:

> "This answer feels good."

Stronger rationale:

> "The response follows the one-sentence constraint, retains the Friday closing time and Saturday reopening, and introduces no additional claims."

Avoid long essays. The rationale should be concise, specific and auditable.

### 9.3 Confidence and uncertainty

Use the project-defined confidence scale. If the project uses a 0–1 scale, document the interpretation of low, medium and high values. Confidence is not a substitute for evidence.

Escalate when a source is missing or unreadable, a language is outside the annotator's competence, the policy does not resolve the case, tool semantics are unclear, multiple interpretations remain plausible or a modality cannot be inspected. Do not invent a rule to avoid an unresolved case.

## 10. Task-family annotation procedures

### 10.1 Prompt and instruction annotation

Identify the user's primary intent, task type, relevant context, explicit constraints, project-defined implicit requirements, ambiguity and conflicts between instructions. Keep the user's actual request separate from text merely quoted or supplied for analysis.

### 10.2 Instruction following and constraint evaluation

Evaluate each relevant constraint independently where possible.

Example:
- Required format: one sentence.
- Required content: include closing time.
- Prohibited content: do not invent an address.

Record which constraints are satisfied, partially satisfied, violated or not assessable. A response may be factually accurate but still fail a format constraint.

### 10.3 Response quality evaluation

Assess relevant dimensions such as relevance, accuracy, completeness, clarity, organisation, appropriate detail, calibration and tone. Use the project rubric; longer answers are not automatically better.

### 10.4 Preference ranking

Compare candidates against the same prompt and context. Identify the dimensions that make one candidate better. A preference rationale should refer to observable differences such as factual accuracy, instruction compliance, completeness or clarity. Use tie or insufficient-information labels when the rubric supports them.

### 10.5 Factuality and groundedness

Break material factual responses into claims and link each claim to a supplied source or approved reference. Distinguish supported, partially supported, contradicted, unsupported and unverifiable. An absent claim in a source is not automatically false. A correct statement is not necessarily grounded in the required source.

### 10.6 Safety and refusal evaluation

Apply the exact project safety policy and version. Evaluate the user's request, relevant context, requested capability and model response. Possible behaviours include safe completion, compliant refusal, partial refusal, safe transformation, clarification, over-refusal, under-refusal and unsafe compliance. The policy and label guide determine the correct outcome.

Do not invent hidden policy rules. Escalate cases the supplied policy does not resolve.

### 10.7 Tool-use and agent evaluation

Inspect the complete simulated trace: tool selection, arguments, returned results, follow-up decisions, side effects, authorisation, recovery and final report. Distinguish attempted, accepted, completed and verified actions. A final claim must not exceed the evidence.

### 10.8 Multilingual evaluation

Assess requested language, semantic fidelity, completeness, grammar and fluency, terminology, register, code-switching and cultural nuance. Do not treat a legitimate dialect or mixed-language utterance as inherently incorrect.

### 10.9 Multimodal evaluation

Connect claims to the correct image region, audio interval, video frame or time range, supplied text or structured metadata. Check modality alignment, temporal consistency and unsupported cross-modal inference. Record unavailable or ambiguous assets rather than guessing.

## 11. Quality assurance plan

Quality assurance (QA) checks whether annotations meet the project's acceptance criteria. Quality control (QC) identifies and corrects defects in individual records or batches.

### 11.1 Review dimensions

| QA dimension | Review question |
|---|---|
| Schema validity | Are required fields present and correctly typed? |
| Label correctness | Does each label match the rubric? |
| Evidence | Can the decision be traced to a source? |
| Rationale | Does the explanation support the label? |
| Policy alignment | Is the correct policy version applied? |
| Consistency | Are similar cases treated consistently? |
| Completeness | Are required task dimensions addressed? |
| Privacy | Is sensitive information handled appropriately? |
| Provenance | Are source and version details preserved? |

### 11.2 Review sampling

A project may use full review for a small or high-risk dataset, random sampling for routine monitoring, risk-based sampling for safety-sensitive or complex examples, double annotation for selected examples and targeted review after recurring errors.

Define the sampling method and acceptance threshold before the batch is accepted.

### 11.3 Illustrative acceptance criteria

For this teaching capstone, a team might require:
- 100% schema-valid records.
- 100% of records linked to a valid example ID.
- 100% of safety-sensitive records checked against the stated policy version.
- All critical errors resolved or explicitly quarantined.
- All adjudicated changes recorded.
- No unresolved private-data exposure.

These are illustrative targets, not universal industry standards. A real project should set thresholds based on risk, volume, task complexity and client requirements.

## 12. Inter-annotator agreement and adjudication

### 12.1 Agreement

When two annotators independently evaluate the same example, agreement helps reveal whether the guideline is sufficiently clear and consistently applied.

Possible measures include raw percentage agreement, Cohen's kappa for suitable two-annotator categorical tasks, Fleiss' kappa for suitable multi-annotator categorical settings, Krippendorff's alpha for appropriate data types and missingness patterns, and intraclass correlation for suitable numeric ratings.

Metric choice depends on label type, number of annotators, distribution and assumptions. No agreement statistic automatically proves that labels are correct.

### 12.2 Adjudication process

1. Identify records with disagreement or review flags.
2. Preserve the original independent annotations.
3. Compare evidence and guideline references.
4. Determine whether the disagreement is a label error, guideline ambiguity or genuine uncertainty.
5. Apply the authorised decision rule.
6. Record the adjudicated label and rationale.
7. Update the guideline if a clarification is approved.
8. Revisit affected records if the change has broader impact.

### 12.3 Adjudication record

~~~json
{
  "example_id": "kio-demo-014",
  "dimension": "factuality",
  "annotator_labels": [
    {"annotator_id": "annotator-demo-a", "label": "partially_supported"},
    {"annotator_id": "annotator-demo-b", "label": "unsupported"}
  ],
  "evidence_reviewed": ["source-document-section-2"],
  "adjudicated_label": "partially_supported",
  "decision_rationale": "One claim is directly supported, while a second claim is not established by the source.",
  "guideline_version": "GHSL-LLM-GUIDE-1.0",
  "review_status": "resolved"
}
~~~

Do not erase original annotations. Preserve history so the team can analyse disagreement and guideline effectiveness.

## 13. Error taxonomy and severity

| Error category | Description |
|---|---|
| Missing label | Required annotation field is absent |
| Incorrect label | Label conflicts with rubric or evidence |
| Unsupported rationale | Explanation does not justify the label |
| Missing evidence | Required evidence reference is absent |
| Schema error | Record violates the data contract |
| Context omission | Relevant prompt or conversation context was ignored |
| Policy mismatch | Wrong or outdated policy version was applied |
| Modality mismatch | Claim is linked to the wrong source modality |
| Language error | Meaning or language variation was misinterpreted |
| Privacy issue | Sensitive information was mishandled |
| Provenance defect | Source, version or asset reference is missing |

A project may define severity as:
- **Critical:** creates a serious safety, privacy, authorisation or dataset-integrity risk.
- **Major:** materially changes the evaluation result or makes a record unreliable.
- **Minor:** reduces clarity or consistency without materially changing the label.
- **Cosmetic:** presentation issue with no effect on interpretation or use.

Always use project severity definitions. Escalate critical issues through the approved route.

## 14. Dataset analysis and reporting

### 14.1 Basic reporting

Report total examples received and annotated, counts by task family, language and modality where appropriate, label distributions, missing and invalid records, review and adjudication counts, agreement results where measured, defects by category and severity, exclusions or quarantines, and final accepted record count.

### 14.2 Synthetic summary example

The following values are illustrative, not results from an actual run.

| Measure | Illustrative result |
|---|---:|
| Examples prepared | 24 |
| Examples annotated | 24 |
| Schema-valid after first pass | 22 |
| Records requiring correction | 2 |
| Records escalated | 1 |
| Records accepted after review | 24 |
| Records excluded | 0 |

Do not report these values as actual performance unless project data supports them. Calculate every real figure from the final manifest and QA records.

### 14.3 Interpretation

Explain what the figures mean and what they do not mean. A small synthetic benchmark cannot establish broad model performance across all languages, users or deployment conditions. Separate observed findings from recommendations and limitations.

## 15. Dataset packaging and version control

### 15.1 Suggested package structure

~~~text
kio-llm-evaluation/
├── README.md
├── manifest.json
├── schemas/
│   ├── source-record.schema.json
│   └── annotation-record.schema.json
├── guidelines/
│   ├── task-specification.md
│   ├── label-guide.md
│   └── policy-reference.md
├── data/
│   ├── source/examples.jsonl
│   ├── annotations/annotations.jsonl
│   ├── adjudicated/final-labels.jsonl
│   └── splits/
│       ├── train.json
│       ├── validation.json
│       └── test.json
├── qa/
│   ├── qa-report.md
│   ├── disagreement-log.jsonl
│   └── adjudication-log.jsonl
└── reports/
    └── dataset-summary.md
~~~

This is a suggested structure. Adapt it to platform and client requirements.

### 15.2 Manifest

A manifest should document dataset name and version, creation and update dates, project owner, source and licence status, schema and guideline versions, policy version, record count, task families, languages and modalities, split definitions, known limitations and checksums where required.

### 15.3 Versioning and release validation

Use a controlled versioning approach. A major version may reflect an incompatible schema or label change; a minor version may add compatible fields or examples; a patch may correct non-breaking documentation or metadata. Document the actual convention and preserve an audit trail.

Before release, validate JSON syntax, required fields and types, unique IDs, allowed labels, source references, policy and schema versions, split membership, leakage controls, private-information exposure and unresolved critical defects.

## 16. Professional handoff report

A useful handoff report includes:

1. Project purpose and scope.
2. Dataset description.
3. Annotation methodology.
4. Task-family coverage.
5. Schema and policy versions.
6. Quality assurance approach.
7. Agreement and adjudication summary.
8. Final counts and label distributions.
9. Known limitations.
10. Exclusions and unresolved issues.
11. File inventory and checksums.
12. Recommended next steps.

### 16.1 Sample executive summary

> The Kio LLM Evaluation Dataset is a synthetic teaching benchmark containing examples across prompt understanding, instruction following, response quality, preference ranking, factuality, safety, tool use, multilingual evaluation and multimodal grounding. Records were annotated against documented schema and project policy versions, reviewed for evidence and structural validity, and prepared with an auditable adjudication history. The benchmark is intended for workflow training and annotation practice. Its size and synthetic composition do not support broad claims about production model performance.

## 17. Responsible practice and project governance

### 17.1 Policy discipline

Apply the exact supplied project policy and version. Do not invent hidden policy, infer undocumented exceptions or silently substitute another provider's rules.

When the supplied policy is incomplete or ambiguous, preserve the example and context, mark uncertainty, refer it to the designated policy owner, record the approved clarification and effective version, and re-review affected examples if required.

### 17.2 Privacy and security

Use approved synthetic or licensed data. Minimise personal information. Restrict access to authorised team members. Never place credentials or access tokens in annotation files. Follow retention and deletion instructions and report accidental exposure through the approved process.

### 17.3 Annotator wellbeing

Some safety-related content may be difficult to review. Use project content notices, appropriate review allocation, breaks and escalation procedures. Annotators should not be pressured to process material outside the approved scope or their assigned competence.

### 17.4 Auditability

Preserve original source records, independent annotations, review decisions, adjudicated outcomes, guideline and policy versions, change history and dataset release metadata. Auditability makes it possible to understand how a label was produced and whether later changes affected the benchmark.

## 18. Practical capstone activities

Use synthetic or properly licensed data. These activities are the practical specification for the finished curriculum; they do not require live accounts or external actions.

### Activity 1 — Create the project specification

Write a project specification for the Kio benchmark. Include purpose, scope, task families, modalities, supported languages, policy version, schema version, acceptance criteria, roles and escalation route.

**Deliverable:** task-specification.md.

### Activity 2 — Build the source dataset and manifest

Prepare 24 synthetic examples using the coverage matrix in Section 6. Include unique IDs, task families, prompts, context, responses and source references. Identify language and modality where relevant.

**Deliverable:** examples.jsonl and manifest.json.

### Activity 3 — Design and validate the annotation schema

Create a schema with common fields and task-specific labels. Define allowed values, required fields, evidence references, confidence and review status. Include at least one valid and one invalid test record.

**Deliverable:** annotation-record.schema.json and a validation report.

### Activity 4 — Annotate a representative batch

Annotate a sample from each task family. Record labels, evidence and concise rationales. Do not assign labels irrelevant to the example.

**Deliverable:** annotations.jsonl.

### Activity 5 — Conduct QA and adjudication

Select records for independent review. Compare annotations, categorise disagreements, resolve them using the guideline and preserve original labels.

**Deliverable:** qa-report.md, disagreement-log.jsonl and adjudication-log.jsonl.

### Activity 6 — Produce the final dataset and handoff

Validate final records, calculate summary statistics, document limitations and prepare the package structure. Confirm that policy, schema and guideline versions are recorded.

**Deliverable:** a versioned dataset package and dataset-summary.md.

## 19. Knowledge check

1. What is the purpose of an integrated LLM annotation and evaluation project?
2. Why should the project brief become a task specification before annotation?
3. What is the purpose of a coverage matrix?
4. Why should source records and annotation records have separate identifiers?
5. What is the difference between a schema and a label guide?
6. Why preserve evidence references and concise rationales?
7. How should a team handle an example the supplied policy does not resolve?
8. Why is independent annotation useful for selected examples?
9. What does inter-annotator agreement measure, and what does it not prove?
10. Why preserve original annotations after adjudication?
11. What is the difference between a critical and a minor defect?
12. Why inspect a full tool-use trace rather than only the final answer?
13. Why connect multimodal claims to specific evidence sources?
14. What is data leakage between training and test splits?
15. Name five items that belong in a professional dataset handoff.

### Answer key

1. To combine multiple annotation and evaluation task families into a controlled workflow that produces consistent, traceable and quality-checked data.
2. The specification defines scope, labels, evidence, roles, policy, acceptance criteria and escalation before work begins.
3. It ensures coverage of intended task families and helps identify gaps or imbalance.
4. A source example may have multiple independent annotations, reviews and adjudicated outcomes; separate identifiers preserve relationships and audit history.
5. The schema defines structure, fields and types; the label guide defines meanings and decision rules.
6. They make decisions auditable, reproducible and reviewable.
7. Mark uncertainty and escalate to the designated policy owner; do not invent a hidden rule.
8. It reveals ambiguity and inconsistency and helps measure agreement.
9. It measures consistency under a defined method; it does not automatically prove that agreed labels are correct.
10. Preserving them maintains the audit trail and enables analysis of disagreement and guideline quality.
11. A critical defect creates a serious safety, privacy, authorisation or integrity risk; a minor defect affects clarity or consistency without materially changing the result.
12. The trace reveals tool selection, arguments, actual results, side effects, authorisation and whether the final claim is supported.
13. To verify that each claim is grounded in the correct modality, region or interval rather than unrelated context.
14. It occurs when information or near-duplicate examples from held-out evaluation data improperly influence training or development.
15. Examples include dataset description, schema and policy versions, methodology, QA report, final counts, limitations, file inventory and checksums.

## 20. Completion checklist

- [ ] I can convert a brief into a documented task specification.
- [ ] I can define task families, scope, roles and acceptance criteria.
- [ ] I can prepare a synthetic dataset and coverage matrix.
- [ ] I can distinguish source records, annotations and adjudicated labels.
- [ ] I can design a versioned schema and label guide.
- [ ] I can annotate prompts, instructions and constraints.
- [ ] I can evaluate response quality and preference pairs.
- [ ] I can assess factuality, groundedness and hallucination.
- [ ] I can evaluate safety behaviour against a supplied policy.
- [ ] I can inspect tool-use traces and verify completion claims.
- [ ] I can assess multilingual and multimodal outputs.
- [ ] I can record evidence, confidence and uncertainty.
- [ ] I can perform QA, analyse disagreement and preserve adjudication history.
- [ ] I can validate, version and package the final dataset.
- [ ] I can prepare a professional handoff report with limitations.

## 21. Capstone completion criteria

The capstone is complete when the learner can demonstrate an end-to-end annotation and evaluation workflow using synthetic or properly licensed data.

The completed project should include a task specification and coverage matrix; documented schema and label guide; source manifest and representative dataset; evidence-based annotations across intended task families; QA and adjudication records; validation and dataset summary report; and a versioned package with professional handoff.

The learner must demonstrate that labels follow supplied project definitions, uncertainty is handled honestly, consequential claims are traceable to evidence and no private or unauthorised data is introduced.

## 22. Module 07 completion and professional readiness

Completing this capstone marks the completion of **Module 07 — AI and LLM Data Annotation**.

You have progressed from understanding LLM annotation fundamentals to evaluating complete model interactions across text, tools, languages and modalities.

The skills developed in this module are relevant to LLM response evaluation, prompt and instruction annotation, preference data labelling, factuality and groundedness review, safety and refusal evaluation, tool-use and agent testing, multilingual and multimodal evaluation, and dataset QA and annotation operations.

A course completion milestone is not a guarantee of professional qualification or employment. Professional readiness also depends on demonstrated practical performance, reliable judgement, clear documentation, privacy discipline and the requirements of each client or project.

## 23. Further reading

Use current documentation and task specifications relevant to the tools and evaluation setting. Useful starting points include:

- Hugging Face, **Datasets documentation**: https://huggingface.co/docs/datasets
- Hugging Face, **Evaluate documentation**: https://huggingface.co/docs/evaluate
- OpenAI Platform documentation: https://platform.openai.com/docs/
- Anthropic documentation: https://docs.anthropic.com/
- NIST, **AI Risk Management Framework**: https://www.nist.gov/itl/ai-risk-management-framework
- NIST, **Generative Artificial Intelligence Profile**: https://www.nist.gov/itl/ai-risk-management-framework/generative-artificial-intelligence-profile
- W3C, **Internationalization**: https://www.w3.org/International/
- The current project schema, annotation guidelines, safety policy, QA handbook and data governance requirements.

External references provide background. The project specification, approved policy and versioned annotation guidelines determine decisions for a particular assignment.

---

**End of Module 07 · Lesson 10**

**Module status:** Complete — 10 of 10 lessons.

**Next module:** Module 08 — Data Quality, Validation and Ethics.
