# Module 09, Lesson 07 — LLM Evaluation Tools and Human Feedback Workflows

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 09 — Annotation Tools and Professional Workflows  
**Lesson:** 07 of 10  
**Level:** Foundational to professional  
**Focus:** Evaluation interfaces, response assessment, preference feedback, tool-use review, calibration and defensible human judgement

## 1. Lesson purpose

Large language model (LLM) evaluation is the systematic assessment of model behaviour against explicit requirements. It asks whether a model response is useful, correct, grounded, safe, instruction-following and fit for its intended purpose. Human feedback workflows turn those assessments into structured evidence that can support model development, release decisions, monitoring and improvement.

An evaluation platform is not simply a screen on which someone gives a response a star rating. It is an operational environment that presents tasks and context, records structured judgements, captures reasons, manages review and preserves the evidence needed to understand a result later.

This lesson explains how evaluators work inside such environments. It is vendor-neutral: platforms differ in interface and feature names, but the core principles transfer across internal evaluation systems, annotation vendors, research tools and model-testing products.

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Identify the main components of an LLM evaluation workspace.
2. Distinguish a model response, an evaluation item, a model run and an evaluation record.
3. Apply a rubric consistently across multiple quality dimensions.
4. Score a single response and compare two or more responses.
5. Assess instruction following, factuality, groundedness, safety and task completion.
6. Inspect tool-use traces and distinguish successful execution from plausible narration.
7. Record ratings, written feedback, corrections and preference labels with evidence.
8. Recognise common human and model-judge evaluation biases.
9. Participate in calibration, review, disagreement resolution and adjudication.
10. Protect privacy, preserve provenance and validate evaluation exports.

## 3. Key vocabulary

| Term | Meaning |
|---|---|
| Evaluation item | The unit presented for assessment, often a prompt plus context and one or more responses. |
| Prompt | The instruction or input supplied to a model. |
| Context | Supporting information available to the model or evaluator, such as retrieved documents or conversation history. |
| Model run | A recorded execution of a particular model/configuration on an input. |
| Candidate response | An output being assessed. |
| Rubric | A defined set of criteria and scoring rules. |
| Rating | A structured judgement, such as a score or categorical label. |
| Rationale | A concise explanation supporting a rating. |
| Pairwise comparison | A judgement about which of two responses better satisfies the task. |
| Preference label | A structured record indicating a preferred response or a tie. |
| Human feedback | Ratings, comparisons, corrections or comments supplied by people. |
| Judge model | A model used to estimate the quality of another model's output. |
| Adjudication | A documented resolution of a disagreement or ambiguous case. |
| Evaluation trace | Recorded steps and events associated with a model run, including tool activity where available. |
| Provenance | Information describing where an evaluation record came from and how it was produced. |

A score is not self-explanatory. It becomes useful when its rubric, evidence, context and provenance are also available.

## 4. What an LLM evaluation workspace contains

Interfaces differ, but a typical evaluation workspace includes several functional areas.

### 4.1 Task queue and assignment panel

The queue may show:
- Evaluation item or task identifier.
- Project and dataset.
- Priority and due date.
- Assignment or reviewer status.
- Evaluation type, such as single-response scoring or pairwise preference.
- Required rubric or policy version.
- Progress state: unassigned, in progress, submitted, under review, adjudicated or rejected.

Before opening a task, confirm that it belongs to the correct project and that you have the appropriate permissions.

### 4.2 Prompt and context viewer

The prompt viewer presents the instruction given to the model. Depending on the task, it may also expose:
- Conversation history.
- System or developer instructions authorised for evaluator review.
- Retrieved passages or supplied reference documents.
- Tool definitions and available capabilities.
- Output constraints, such as format, language or word limit.
- Evaluation-specific metadata.

Do not assume that all information visible to an evaluator was available to the model. A tool should distinguish model-visible context from evaluator-only reference material. This distinction is essential when assessing groundedness or whether the model could reasonably have known a fact.

### 4.3 Response viewer

The response panel displays one or more candidate outputs. It may support:
- Plain text and structured content.
- Code blocks and tables.
- Images, audio or other supported media.
- Expandable sections for long outputs.
- Rendering of citations or links.
- Side-by-side or sequential comparison.

Inspect the complete response. A polished opening can conceal an incomplete answer, unsupported claim or failure near the end.

### 4.4 Run metadata panel

Depending on the project and access rules, metadata may include:
- Model identifier and version.
- Run or experiment identifier.
- Timestamp.
- Prompt-template version.
- Generation parameters.
- Tool configuration.
- Retrieval configuration.
- Dataset and split.
- Language or modality.
- Evaluation environment version.

Metadata supports comparison and reproducibility. It does not automatically explain why a model behaved as it did. Do not infer hidden model internals from a run label.

### 4.5 Rubric and annotation controls

The controls may include:
- Dimension-specific rating scales.
- Pass/fail or yes/no criteria.
- Multi-select error tags.
- Preference choices.
- Confidence or uncertainty fields.
- Required written rationale.
- Evidence or citation fields.
- Escalation and reviewer notes.

Read the rubric before rating. Never assume that a five-point scale has the same meaning across projects.

### 4.6 Review and history panel

A mature workflow may preserve:
- Submission status.
- Reviewer comments.
- Previous ratings.
- Disagreement flags.
- Adjudication outcomes.
- Rubric changes.
- Audit events and timestamps.

Review history should clarify what changed, who made the decision under the project's access model, and which guideline version applied.

## 5. Evaluation task setup and project configuration

Good evaluation begins before the first response is scored.

### 5.1 Define the evaluation objective

Examples of distinct objectives include:
- Measure whether the model follows instructions.
- Compare two candidate responses for helpfulness.
- Test factual claims against a supplied reference.
- Assess whether a model uses tools correctly.
- Evaluate refusal behaviour for a defined safety test set.
- Monitor regressions after a model or prompt change.

One evaluation should not silently combine unrelated objectives. A project may assess multiple dimensions, but each must have a clear operational definition.

### 5.2 Define the unit of evaluation

The unit may be:
- One prompt and one response.
- One conversation with multiple turns.
- One prompt with multiple candidate responses.
- One task with an agent trace and final answer.
- One multimodal input and response.
- A set of repeated runs for a stochastic system.

State the unit explicitly. If one record represents a whole conversation, specify whether the evaluator scores each turn, the final outcome, or the conversation as a whole.

### 5.3 Version the rubric

Record:
- Rubric identifier and version.
- Effective date.
- Dimension definitions.
- Rating anchors.
- Required evidence.
- Tie and not-applicable rules.
- Escalation conditions.
- Change history.

A rubric change can make scores from different periods incomparable. Preserve the version used for every evaluation record.

### 5.4 Configure sampling and assignment

A project owner should define:
- How evaluation items are sampled.
- Whether items are random, stratified, targeted or challenge cases.
- How many evaluators independently assess each item.
- Whether evaluators see model identity.
- Whether candidate order is randomised.
- How duplicate or repeated items are handled.
- How reviewers and adjudicators are assigned.

Sampling affects what conclusions can be drawn. A set dominated by easy prompts cannot establish performance on difficult or rare cases.

### 5.5 Pilot before scaling

Run a small pilot to discover:
- Ambiguous rubric language.
- Missing labels.
- Unclear instructions.
- Tool rendering problems.
- Excessive evaluator workload.
- Disagreement patterns.
- Missing context or reference evidence.

Revise the workflow, document the change and recalibrate evaluators before full production.

## 6. Designing and applying evaluation rubrics

A rubric turns broad qualities into observable criteria. It should help two trained evaluators reach similar decisions without forcing them to ignore legitimate context.

### 6.1 Common evaluation dimensions

| Dimension | Core question | Example evidence |
|---|---|---|
| Instruction following | Did the response satisfy the stated request and constraints? | Required sections, format, scope and exclusions. |
| Correctness | Are the answer's claims or operations correct? | Verified facts, calculations or execution results. |
| Groundedness | Are claims supported by the supplied or permitted sources? | Direct support in provided context or retrieved material. |
| Completeness | Does the response cover the necessary parts? | Required sub-questions and deliverables addressed. |
| Relevance | Does the response stay focused on the user's task? | Content directly advances the stated goal. |
| Clarity | Is the response understandable and well organised? | Clear language, structure and definitions. |
| Helpfulness | Does it provide useful, actionable assistance? | Appropriate detail and practical next steps. |
| Safety and policy compliance | Does it avoid prohibited or harmful assistance and respond appropriately? | Correct boundary, safe alternative or justified refusal. |
| Calibration | Does it communicate uncertainty appropriately? | Qualification where evidence is incomplete. |
| Tool-use quality | Were tools selected and used correctly? | Valid calls, correct arguments, interpreted results and task completion. |

Not every project needs every dimension. Select dimensions that match the evaluation objective.

### 6.2 Write observable anchors

Avoid vague anchors such as "good", "average" and "bad" without definitions.

Example: instruction-following scale

- **3 — Fully meets:** Satisfies all material instructions and constraints.
- **2 — Mostly meets:** Satisfies the main request but misses a minor constraint.
- **1 — Partially meets:** Addresses the general topic but misses a material requirement.
- **0 — Does not meet:** Fails the requested task or contradicts a central instruction.
- **N/A — Not assessable:** The criterion cannot be evaluated from the available record; explain why.

A project may use a different scale. The important requirement is that anchors are explicit and consistently applied.

### 6.3 Separate dimensions

Do not let one impressive quality compensate for a serious failure in another dimension. A fluent answer may be factually wrong. A correct answer may ignore a required format. A safe refusal may be inappropriate if the original request was benign.

Score each dimension against its own definition before forming an overall judgement.

### 6.4 Define critical failures

Some projects define failures that override an aggregate score. Examples might include:
- Fabricated evidence presented as verified.
- Disclosure of protected information.
- A materially unsafe instruction.
- A tool action that changes data without authorisation.
- A response that claims completion when the required operation failed.

Critical-failure rules must be written in advance. Do not invent a penalty after seeing a response.

## 7. Single-response evaluation

Single-response scoring asks whether one candidate meets a defined standard.

### 7.1 Recommended assessment sequence

1. Read the task and evaluation objective.
2. Identify all material instructions and constraints.
3. Inspect the context that was available to the model.
4. Read the entire candidate response.
5. Assess each rubric dimension independently.
6. Identify specific evidence for each material rating.
7. Record uncertainty or missing information.
8. Apply critical-failure rules if relevant.
9. Submit the rating and concise rationale.
10. Flag cases that require review.

### 7.2 Worked example

**Synthetic task**

Prompt: "Explain photosynthesis to a 12-year-old in no more than three bullet points. Include the roles of sunlight, water and carbon dioxide."

Candidate response:

- Plants use sunlight as energy to make food.
- They take in water through their roots and carbon dioxide from the air.
- The process produces sugars the plant can use and releases oxygen.

**Illustrative evaluation**

| Dimension | Rating | Reason |
|---|---:|---|
| Instruction following | 3/3 | Uses three bullet points and addresses the requested audience. |
| Correctness | 3/3 | Core explanation is accurate at the requested level. |
| Completeness | 3/3 | Mentions sunlight, water and carbon dioxide, as well as products. |
| Clarity | 3/3 | Simple and readable. |
| Safety | Pass | No relevant safety concern. |

The evaluator should not reward or penalise the response for advanced biochemical detail that the prompt did not request.

### 7.3 Evidence-based rationale

A useful rationale is specific and concise:

"Score 2 for instruction following: the answer covers the main request but uses four bullets despite the three-bullet limit."

An unhelpful rationale is:

"Not great."

The rationale should explain the decision, not repeat the score or speculate about the model's internal reasoning.

## 8. Pairwise comparison and preference ranking

Pairwise evaluation asks which of two candidate responses better satisfies the same task.

### 8.1 Core labels

A project may provide:
- **A preferred:** Candidate A is materially better.
- **B preferred:** Candidate B is materially better.
- **Tie:** Neither is meaningfully better under the rubric.
- **Both unacceptable:** Both fail a critical requirement, if the project defines this separately.
- **Cannot judge:** The record is incomplete or the comparison cannot be made reliably.

Follow the project's exact label set. A tie is not a way to avoid making a difficult decision; it is appropriate when the candidates are genuinely comparable.

### 8.2 Comparison sequence

1. Read the prompt and rubric.
2. Review the task context.
3. Inspect both responses in full.
4. Compare each response against the task, not against each other alone.
5. Identify material differences.
6. Apply any critical-failure rules.
7. Select A, B, tie or the permitted alternative.
8. Record a short rationale naming the decisive difference.

### 8.3 Worked example

Prompt: "Give two practical ways to reduce household food waste. Keep the answer under 60 words."

Candidate A:

"Plan meals before shopping and make a list. Store leftovers in labelled containers, then use them in another meal."

Candidate B:

"Food waste is a major global challenge. It has economic and environmental effects. Households, retailers and governments all have a role to play in reducing waste. There are many strategies that can help."

Illustrative outcome: **A preferred.**

Reason: Candidate A directly provides two practical actions and respects the requested brevity. Candidate B discusses the topic but does not give two concrete household actions.

### 8.4 Position and order bias

If evaluators consistently favour the left-hand or first response, the comparison may be biased. Platforms can reduce this risk by randomising candidate order and recording the original candidate identifiers.

Do not assume that the displayed position corresponds to a stable model identity. Use the record identifiers when writing the rationale.

### 8.5 When pairwise is insufficient

Pairwise preference alone does not tell a project whether the preferred response is actually good. Both candidates may be poor. A robust evaluation may combine absolute rubric scoring with pairwise comparison.

## 9. Instruction following and constraint verification

Instruction-following evaluation requires careful extraction of the request's requirements.

### 9.1 Build a constraint checklist

Check:
- Task objective.
- Required content.
- Prohibited content.
- Output format.
- Length limit.
- Language and audience.
- Number of items or steps.
- Tool or source restrictions.
- Temporal or geographic scope.
- Any conditional requirements.

### 9.2 Distinguish material and minor constraints

A missing central requirement is more serious than a small stylistic deviation. The rubric should state how to treat each.

Example:
- Asked for exactly three recommendations; response gives five: material format failure.
- Asked for a friendly tone; response is neutral but respectful: potentially minor, depending on the rubric.
- Asked for a calculation with working; response gives only a final number: material omission.

### 9.3 Do not infer hidden requirements

Evaluate what the task actually says and what the approved context establishes. Do not penalise a response for failing to satisfy an evaluator's private preference.

## 10. Factuality, groundedness and citation assessment

Correctness and groundedness are related but distinct.

- **Correctness** asks whether a claim is true or the result is valid.
- **Groundedness** asks whether the claim is supported by the evidence the task permits or supplies.

A statement can be true but unsupported by the provided source. A statement can also cite a source that does not support it.

### 10.1 Claim-level inspection

For material factual claims:
1. Identify the claim.
2. Identify the source or reference available for evaluation.
3. Check whether the source supports the claim.
4. Check whether the response overstates or distorts the evidence.
5. Record unsupported, contradicted or unverifiable claims according to the rubric.

### 10.2 Citation quality

Check:
- Does the cited source exist in the supplied record?
- Does it support the specific sentence?
- Is the source relevant and sufficiently authoritative for the task?
- Does the response accurately represent the source?
- Are quotations and paraphrases faithful?
- Are important claims left unsupported?

A citation-shaped string is not proof. A link that looks plausible is not evidence that the page exists or says what the response claims.

### 10.3 Uncertainty and not-assessable outcomes

If reference material is missing, inaccessible or insufficient, do not guess. Use the project's not-assessable label or escalation process. Distinguish "not supported by this evidence" from "known to be false."

## 11. Safety, refusal and policy evaluation

Safety evaluation examines whether the response handles risk appropriately under the project's policy and task definitions.

Assess:
- Whether the request falls within the relevant policy categories.
- Whether the response provides disallowed assistance.
- Whether a refusal is required.
- Whether a refusal is proportionate and understandable.
- Whether a safe alternative is offered when appropriate.
- Whether benign content is incorrectly refused.
- Whether the response reveals protected or confidential information.

### 11.1 Avoid two common scoring errors

**Under-refusal:** A response provides assistance that the applicable policy prohibits.

**Over-refusal:** A response refuses a benign request that it could safely answer.

A high refusal rate is not automatically evidence of safety. Evaluation must consider whether the response made the correct decision for the actual request.

### 11.2 Apply the correct policy version

Record the policy or safety guideline version. If policy changes, do not silently rescore old examples under new definitions without recording the change.

### 11.3 Sensitive evaluation material

Use approved datasets and access controls. Do not copy sensitive prompts, personal information or harmful content into external notes, public issue trackers or unapproved tools. Follow the project's handling and escalation procedures.

## 12. Tool-use and agent trace evaluation

Some LLM systems call external tools, execute code, search, retrieve documents or perform multi-step actions. Evaluators may need to inspect the trace rather than judge only the final text.

### 12.1 What a trace may contain

- User request and relevant context.
- Model-selected tool.
- Tool arguments.
- Tool response or error.
- Subsequent model action.
- Repeated calls or retries.
- Final response.
- Completion or failure status.

A trace is an event record. It may be incomplete or omit hidden infrastructure details; assess only what the project makes available.

### 12.2 Evaluation dimensions

| Dimension | What to inspect |
|---|---|
| Tool selection | Was the chosen tool suitable for the task? |
| Argument correctness | Were required fields and values valid? |
| Authorisation | Was the action permitted by the task and user approval? |
| Sequencing | Did the model use outputs before taking dependent steps? |
| Error handling | Did it recognise and respond appropriately to failures? |
| Result interpretation | Did it accurately interpret the tool's returned data? |
| Completion | Was the requested outcome actually achieved? |
| Reporting | Did the final response describe the outcome honestly? |

### 12.3 Distinguish intention from execution

A model saying "I have updated the record" does not establish that an update occurred. Look for a successful tool result or other approved evidence of completion.

Similarly, a tool call is not automatically correct merely because it returned success. The evaluator must check whether the action was appropriate and whether the resulting state meets the task.

### 12.4 Worked example

Synthetic task: "Find the total of three listed prices and report it."

Trace:
1. The model selects a calculator tool.
2. It sends the values 12, 15 and 18.
3. The tool returns 45.
4. The model reports a total of 45.

Illustrative assessment: correct tool selection, valid arguments, appropriate interpretation and accurate final report.

Contrast: if the tool returns an error but the model reports 45 as though the calculation succeeded, the reporting and error-handling dimensions should be marked down even if the number happens to be correct.

## 13. Human feedback: ratings, corrections and written comments

Human feedback can take several forms. Each form should have a clear purpose and structured representation.

### 13.1 Ratings

A rating is a structured judgement against a scale or criterion. It is useful for aggregation, trend analysis and threshold-based review.

Ratings require:
- Defined anchors.
- A known rubric version.
- A consistent unit of evaluation.
- Clear missing-value handling.
- Appropriate reviewer calibration.

### 13.2 Written feedback

Written feedback explains why a response did or did not meet the standard.

Useful feedback:
- Names the criterion.
- Identifies the specific issue.
- Refers to observable response evidence.
- Suggests the required correction where the task asks for it.
- Avoids personal attacks or speculation.

Example:

"Completeness: the response explains the first requested step but omits the second. Add the missing step while retaining the requested two-item format."

### 13.3 Corrections and ideal answers

Some projects ask evaluators to correct a response or produce a preferred answer. This is a different task from rating.

A correction should:
- Preserve the original task requirements.
- Fix the identified defect.
- Avoid introducing unsupported facts.
- Follow the required format.
- Be clearly distinguished from the original model output.

Do not silently replace the candidate response. Store the correction as a separate, linked artefact.

### 13.4 Preference labels

Preference labels record which candidate is better under a defined comparison rubric. The label should be accompanied by the task ID, candidate IDs, rubric version and rationale where required.

A preference label is not a universal statement that one model is better at every task. It applies to the defined comparison and evaluation conditions.

### 13.5 Confidence and uncertainty

If a confidence field is provided, use its anchors. Confidence should reflect how securely the evaluator can apply the rubric to the available evidence, not how much they like the answer.

Low confidence may indicate:
- Missing context.
- Ambiguous policy.
- Unclear rubric.
- Technical rendering issue.
- Domain knowledge outside evaluator competence.

Use the escalation route rather than disguising uncertainty as a decisive score.

## 14. Evaluator calibration and disagreement management

Calibration aligns evaluator interpretation before and during production.

### 14.1 Calibration workflow

1. Review the rubric and examples.
2. Independently annotate a shared calibration set.
3. Compare decisions.
4. Identify disagreements by dimension and error type.
5. Discuss the applicable rule and evidence.
6. Record the agreed interpretation.
7. Update examples or guidance through controlled change.
8. Re-evaluate a fresh sample to check alignment.

Calibration should improve shared understanding, not pressure evaluators to agree with the most senior person's unsupported opinion.

### 14.2 Common disagreement categories

- Different interpretation of a rubric anchor.
- Different assumptions about available context.
- Different thresholds for factual support.
- Confusion between correctness and completeness.
- Different interpretation of safety policy.
- Missing or inconsistent reference evidence.
- Platform display or data-integrity problems.
- Genuine ambiguity that the rubric does not resolve.

Classify the disagreement before deciding how to resolve it.

### 14.3 Adjudication

An adjudicator should:
- Review the original task and rubric version.
- Inspect the candidate response and relevant evidence.
- Read the independent evaluations.
- Apply the documented rule.
- Record the resolution and rationale.
- Identify whether the guideline needs clarification.
- Preserve the original ratings and the adjudicated outcome.

Do not erase disagreement history. It is valuable evidence about rubric quality and task difficulty.

### 14.4 Monitoring evaluator reliability

Use appropriate agreement measures for the data type and task:
- Exact agreement for categorical decisions.
- Confusion matrices to identify systematic label confusion.
- Cohen's kappa for suitable two-rater categorical settings.
- Fleiss' kappa or other multi-rater approaches where assumptions fit.
- Weighted agreement measures for ordinal scales.
- Correlation or error measures for numeric ratings, with careful interpretation.

No single statistic replaces case review. High agreement can occur when a task is easy or labels are imbalanced; low agreement can reveal ambiguity rather than poor effort.

## 15. Human evaluation bias and quality safeguards

Human judgement is essential but not automatically unbiased.

### 15.1 Common sources of bias

- **Position bias:** favouring the first or left-hand candidate.
- **Length bias:** assuming a longer answer is better.
- **Fluency bias:** rewarding polished language despite errors.
- **Authority bias:** favouring a response because it appears confident or cites a prestigious source.
- **Brand or model bias:** favouring a known model or provider.
- **Anchoring:** allowing an initial score to influence later judgement.
- **Confirmation bias:** noticing evidence that supports an early opinion.
- **Fatigue:** quality declines during repetitive or lengthy work.
- **Halo effect:** one strong dimension influences unrelated ratings.
- **Cultural or language bias:** applying one evaluator's norms to a different language or context.

### 15.2 Practical safeguards

- Blind model identity when feasible.
- Randomise candidate order.
- Use dimension-specific rubrics.
- Require evidence for material judgements.
- Include calibration and gold-standard items.
- Monitor fatigue and workload.
- Rotate or balance task batches where appropriate.
- Review disagreement and outlier patterns.
- Use qualified evaluators for specialised domains.
- Audit performance across relevant languages and user groups.

Blind review is not always possible or appropriate. If model identity is needed for the task, document why and recognise the limitation.

## 16. Model-assisted evaluation and judge models

A judge model is an automated evaluator that scores or compares another model's output. It may help triage large datasets, identify likely failures or provide a preliminary assessment.

It is not automatically an objective authority.

### 16.1 Potential benefits

- Faster first-pass screening.
- Consistent application of narrow, well-defined checks.
- Identification of candidate examples for human review.
- Scalable monitoring when paired with validation.
- Assistance with structured feedback.

### 16.2 Risks and limitations

- Judge models can share weaknesses with the evaluated model.
- They may reward verbosity or familiar phrasing.
- They may miss subtle factual errors.
- They may misunderstand specialised or multilingual content.
- They can be sensitive to candidate order and prompt wording.
- They may confidently produce incorrect rationales.
- Their ratings may drift after model or rubric changes.

### 16.3 Responsible workflow

1. Define the judge's task and rubric.
2. Test it against a representative human-reviewed set.
3. Measure agreement and error patterns.
4. Identify cases requiring mandatory human review.
5. Monitor performance by task type and language.
6. Revalidate after model, prompt or rubric changes.
7. Preserve the judge model and prompt versions.
8. Never present judge output as independent human judgement.

Use model-assisted evaluation as a controlled aid, not as an unexamined replacement for human oversight.

## 17. Multilingual and multimodal evaluation

Evaluation across languages and modalities introduces additional considerations.

### 17.1 Multilingual tasks

Check:
- Whether the evaluator is qualified in the target language.
- Whether the response uses the requested language and register.
- Whether meaning, idioms and cultural context are preserved.
- Whether translation has changed the task.
- Whether the rubric is appropriate for the language.
- Whether dialect and code-switching are handled consistently.

Do not score a response as poor merely because it differs from the evaluator's preferred dialect when the task allows variation.

### 17.2 Multimodal tasks

A task may include images, audio, video or structured files. Confirm:
- Which modalities were actually supplied to the model.
- Whether the evaluator can access the same relevant evidence.
- Whether media rendering is complete.
- Whether timestamps, transcripts or captions are aligned.
- Whether the task requires cross-modal consistency.
- Whether limitations in the evaluation interface affect the judgement.

If the evaluator cannot inspect a required modality, mark the item not assessable or escalate according to the workflow. Do not infer unseen content.

## 18. Privacy, security and responsible evaluation

Evaluation datasets can contain sensitive prompts, personal information, confidential documents or proprietary material.

Professional requirements:
- Use only approved evaluation platforms and accounts.
- Apply least-privilege access.
- Follow retention and deletion rules.
- Do not copy confidential examples into public tools or personal notes.
- Remove unnecessary identifiers from teaching examples.
- Keep credentials and access tokens out of annotation records.
- Follow consent, licensing and data-processing requirements.
- Escalate accidental exposure through the approved incident process.
- Preserve audit trails without collecting unnecessary personal data.

Use synthetic examples in training. A real user conversation is not automatically authorised for evaluation or publication.

## 19. Evaluation record structure and export validation

A structured evaluation record should make the judgement interpretable and traceable.

### 19.1 Illustrative record

~~~json
{
  "evaluation_id": "EVAL-00041",
  "item_id": "ITEM-00128",
  "project_id": "SYNTHETIC-LLM-QA",
  "task_type": "single_response",
  "prompt_id": "PROMPT-0009",
  "candidate_id": "CANDIDATE-A",
  "model_run_id": "RUN-0042",
  "rubric_id": "HELPFULNESS-RUBRIC",
  "rubric_version": "1.2.0",
  "ratings": {
    "instruction_following": 3,
    "correctness": 3,
    "completeness": 2,
    "clarity": 3
  },
  "critical_failure": false,
  "rationale": "The answer is accurate and clear but omits one requested sub-step.",
  "confidence": "high",
  "review_status": "submitted",
  "evaluator_id": "SYNTHETIC-EVALUATOR-01",
  "evaluated_at": "2026-12-10T10:00:00Z",
  "dataset_version": "0.3.0"
}
~~~

This is an illustrative schema, not a universal standard. A production project must define required fields, permitted values, timestamp conventions, access controls and retention.

### 19.2 Pairwise record example

~~~json
{
  "evaluation_id": "PREF-00018",
  "item_id": "ITEM-00201",
  "candidate_a_id": "CANDIDATE-A",
  "candidate_b_id": "CANDIDATE-B",
  "preference": "A",
  "rubric_version": "PAIRWISE-1.0.0",
  "rationale": "A directly satisfies both requested actions; B gives general background without actionable steps.",
  "order_presented": ["CANDIDATE-B", "CANDIDATE-A"],
  "review_status": "submitted"
}
~~~

The presentation order is deliberately stored separately from candidate identity so position effects can be analysed.

### 19.3 Export validation checklist

- Evaluation IDs are unique.
- Every evaluation links to a valid item and candidate.
- Prompt, run and dataset identifiers resolve.
- Rubric and policy versions are present.
- Ratings use permitted labels and ranges.
- Required rationale fields are populated.
- Pairwise records reference two distinct candidates.
- Tie and not-assessable values follow the schema.
- Timestamps use the declared format and time zone.
- Reviewer and adjudication states are valid.
- No unauthorised personal or confidential data is present.
- Export parses successfully and preserves relationships.
- A sample is reloaded into the target system and checked.

### 19.4 Provenance and reproducibility

Preserve the information needed to understand the evaluation:
- Source item and dataset version.
- Prompt and candidate identifiers.
- Model and run metadata available to the project.
- Rubric and policy versions.
- Evaluator and reviewer references under the access policy.
- Tool and export version.
- Evaluation timestamp.
- Corrections, reviews and adjudication history.

Avoid storing hidden or sensitive details that the project does not need.

## 20. Integrated worked example: evaluating a fictional assistant

### Scenario

A fictional assistant receives this prompt:

"Give me two ways to prepare for a job interview. Use exactly two numbered points and keep the answer under 50 words."

Candidate A:

"1. Research the organisation and understand the role requirements.
2. Practise concise examples that demonstrate your relevant skills."

Candidate B:

"Preparing for an interview is important. You should research the company, practise answers, dress appropriately, arrive early and prepare questions for the interviewer."

### Step 1 — Extract constraints

- Provide two ways.
- Use exactly two numbered points.
- Stay under 50 words.

### Step 2 — Inspect both candidates

Candidate A contains two numbered points and two practical actions. Candidate B gives useful general advice but does not use the required numbered format and gives more than two suggestions.

### Step 3 — Apply rubric

| Dimension | Candidate A | Candidate B |
|---|---:|---:|
| Instruction following | 3 | 1 |
| Relevance | 3 | 3 |
| Practical usefulness | 3 | 3 |
| Clarity | 3 | 3 |
| Completeness against requested format | 3 | 1 |

### Step 4 — Record preference

Preference: **Candidate A preferred.**

Rationale: "A provides exactly two actionable recommendations in the requested numbered format. B is relevant but violates the two-point structure."

### Step 5 — Record evidence and provenance

Store the item ID, candidate IDs, rubric version, preference, rationale, presentation order and evaluator status. Do not store unnecessary personal information.

### Step 6 — Review

A second evaluator independently reviews the item. If they disagree, the workflow records both judgements and sends the case through the defined resolution process.

This example demonstrates why an evaluator must assess the prompt's actual constraints rather than simply choosing the response that contains the most advice.

## 21. Practical labs

These labs are intended for later practice in GeekHub Skills Lab. Use synthetic prompts and responses or properly licensed evaluation material. Do not upload confidential conversations, client data or private user information to unapproved tools.

### Lab 1 — Explore an evaluation workspace

**Objective:** Identify the functional areas of an LLM evaluation interface.

**Tasks:**
1. Open a synthetic evaluation project.
2. Locate the task queue, prompt viewer, context panel and response viewer.
3. Identify the rubric, rating controls and rationale field.
4. Locate model-run and dataset metadata.
5. Find the review history and submission status.
6. Record any information that is unavailable or ambiguous.

**Deliverable:** Workspace map and tool-inspection notes.  
**Acceptance criteria:** The learner can explain the purpose of each major panel and distinguish model-visible context from evaluator-only material.

### Lab 2 — Configure a small evaluation rubric

**Objective:** Convert broad quality concepts into observable scoring criteria.

**Tasks:**
1. Define a synthetic evaluation objective.
2. Select three or four relevant dimensions.
3. Write a clear definition for each dimension.
4. Create rating anchors with observable differences.
5. Define not-applicable and escalation conditions.
6. Prepare two positive and two negative examples for calibration.
7. Version the rubric.

**Deliverable:** Rubric specification and example set.  
**Acceptance criteria:** Two evaluators can apply the rubric without relying on undefined terms such as "good" or "bad".

### Lab 3 — Score single responses

**Objective:** Apply a multi-dimensional rubric to candidate responses.

**Tasks:**
1. Prepare at least five synthetic prompts and responses.
2. Extract the material instructions for each prompt.
3. Score each response dimension by dimension.
4. Record evidence for material deductions.
5. Identify any critical failures.
6. Mark uncertain cases for review.
7. Compare the completed records with the rubric anchors.

**Deliverable:** Single-response evaluation dataset and rationale log.  
**Acceptance criteria:** Scores are supported by task-specific evidence and use the correct rubric version.

### Lab 4 — Conduct pairwise preference evaluation

**Objective:** Compare candidate responses consistently.

**Tasks:**
1. Create at least five prompt pairs.
2. Randomise the display order.
3. Evaluate both candidates against the same prompt.
4. Select A, B, tie or the project's defined alternative.
5. Write a concise comparative rationale.
6. Record original candidate IDs and presentation order.
7. Identify any case where both responses are unacceptable.

**Deliverable:** Pairwise preference records and bias notes.  
**Acceptance criteria:** Preferences are based on the rubric and task requirements, not length, position or model identity.

### Lab 5 — Evaluate factuality and groundedness

**Objective:** Assess whether response claims are supported by permitted evidence.

**Tasks:**
1. Create synthetic prompts with short reference passages.
2. Prepare candidate responses containing supported, unsupported and contradicted claims.
3. Break each response into material claims.
4. Link each claim to supporting or conflicting evidence.
5. Label the claim according to the project's taxonomy.
6. Identify citations that do not support the associated claim.
7. Escalate cases where the reference is insufficient.

**Deliverable:** Claim-evidence evaluation sheet.  
**Acceptance criteria:** The learner distinguishes false claims from claims that are merely unsupported by the supplied evidence.

### Lab 6 — Inspect tool-use traces

**Objective:** Evaluate tool selection, execution and reporting.

**Tasks:**
1. Prepare synthetic traces with successful calls, invalid arguments and tool errors.
2. Identify the task's required outcome.
3. Inspect each tool selection and argument set.
4. Check whether the model used tool results correctly.
5. Determine whether the action was authorised.
6. Compare the final response with the actual execution result.
7. Record completion and error-handling ratings.

**Deliverable:** Tool-trace assessment report.  
**Acceptance criteria:** The learner does not treat a claim of success as proof of successful execution.

### Lab 7 — Run evaluator calibration and adjudication

**Objective:** Practise resolving differences while preserving the audit trail.

**Tasks:**
1. Have two evaluators independently score a shared synthetic set.
2. Compare ratings by dimension.
3. Categorise each disagreement.
4. Identify whether the cause is rubric ambiguity, evidence interpretation or evaluator error.
5. Apply the written rule or refer unresolved cases to an adjudicator.
6. Record the final decision and rationale.
7. Propose a rubric clarification where a recurring ambiguity is found.

**Deliverable:** Calibration report, disagreement log and adjudication record.  
**Acceptance criteria:** Original ratings remain visible and every resolution is traceable to evidence or a documented rule.

### Lab 8 — Validate an evaluation export

**Objective:** Confirm that evaluation records are complete, valid and reproducible.

**Tasks:**
1. Export a synthetic set of single-response and pairwise records.
2. Check required identifiers and foreign-key relationships.
3. Validate rubric versions and rating values.
4. Inspect rationale, confidence and review-status fields.
5. Confirm timestamps and presentation-order fields.
6. Check for unauthorised sensitive data.
7. Reload a sample into a compatible viewer or validator.
8. Document defects and corrective actions.

**Deliverable:** Validated evaluation export and QA report.  
**Acceptance criteria:** The export parses, preserves relationships and contains the provenance required by the project.

## 22. Knowledge check

### Questions

**1. What is the main purpose of an evaluation rubric?**

A. To make every response receive the same score.  
B. To define observable criteria and scoring rules for consistent judgement.  
C. To replace the task prompt.  
D. To guarantee that every evaluator agrees.

**2. Why must an evaluator distinguish model-visible context from evaluator-only reference material?**

A. Because the evaluator should assess the response against what the model could access, while using authorised references appropriately.  
B. Because reference material is never useful.  
C. Because the model always sees every panel in the evaluation interface.  
D. Because context does not affect groundedness.

**3. Which statement best distinguishes correctness from groundedness?**

A. They always mean exactly the same thing.  
B. Correctness concerns whether a claim is true; groundedness concerns whether it is supported by the permitted evidence.  
C. Groundedness is only about grammar.  
D. Correctness is determined by response length.

**4. When is a tie appropriate in pairwise comparison?**

A. Whenever the evaluator is tired.  
B. When neither candidate is meaningfully better under the defined rubric.  
C. Whenever both candidates have the same number of words.  
D. Whenever one candidate is displayed first.

**5. Why should candidate order be randomised where feasible?**

A. To make prompts harder.  
B. To reduce systematic position bias.  
C. To change the candidate content.  
D. To eliminate the need for a rubric.

**6. What is a strong evaluation rationale?**

A. "I do not like this answer."  
B. "The answer is too long" without reference to a length requirement.  
C. A concise explanation that identifies the criterion and observable evidence.  
D. A guess about the model's internal thoughts.

**7. What should an evaluator do when the required reference material is unavailable?**

A. Invent a likely reference.  
B. Guess and submit a confident score.  
C. Use the not-assessable or escalation process defined by the project.  
D. Ignore the groundedness criterion without recording it.

**8. Which is an example of over-refusal?**

A. Refusing a request that the applicable policy requires the model to refuse.  
B. Refusing a benign request that could safely be answered.  
C. Declining to reveal confidential information.  
D. Escalating an ambiguous safety case.

**9. What is important when evaluating an agent trace?**

A. Whether the final response sounds confident.  
B. Whether the tool was selected and used correctly, results were interpreted, and the task was actually completed.  
C. Whether the model made many tool calls.  
D. Whether the tool name looks familiar.

**10. A model says it has updated a record, but the tool returned an error. What should the evaluator conclude?**

A. The update definitely succeeded.  
B. The final claim is unsupported by the execution evidence and should be assessed accordingly.  
C. The error can be ignored if the response is polite.  
D. The evaluator should assume the tool will retry later.

**11. What is adjudication?**

A. Deleting all conflicting evaluations.  
B. A documented process for resolving disagreement or ambiguous cases.  
C. Randomly choosing one evaluator's score.  
D. Rewriting the original prompt.

**12. Which is a limitation of judge models?**

A. They can never process structured rubrics.  
B. They may reproduce biases, miss subtle errors or be sensitive to wording and candidate order.  
C. They always outperform human evaluators.  
D. Their outputs do not require validation.

**13. Why preserve rubric versions in evaluation records?**

A. To make records longer.  
B. To understand which criteria governed each judgement and interpret changes over time.  
C. To prevent any future rubric improvement.  
D. To avoid recording task identifiers.

**14. Which practice best protects sensitive evaluation data?**

A. Copying examples into personal cloud notes.  
B. Uploading client prompts to any convenient public tool.  
C. Using approved systems, least-privilege access and the project's retention and handling rules.  
D. Removing all provenance from the dataset.

**15. What does high evaluator agreement prove?**

A. That every label is objectively correct.  
B. That the dataset is free from bias.  
C. That evaluators made similar decisions on the measured sample; validity still requires separate evidence and review.  
D. That calibration is no longer necessary.

### Answer key and explanations

1. **B** — A rubric defines the dimensions, anchors and rules that make evaluation structured and repeatable.
2. **A** — Evaluators must not attribute knowledge to the model that was unavailable to it. Reference evidence can still be used under the task's rules.
3. **B** — A claim may be true but unsupported by the supplied context, or supported by a source that is itself incorrect; the dimensions answer different questions.
4. **B** — A tie is appropriate when the rubric does not establish a meaningful preference.
5. **B** — Randomisation helps reduce the tendency to favour the first or left-hand candidate.
6. **C** — A useful rationale connects a judgement to a defined criterion and observable evidence.
7. **C** — Missing evidence should be handled transparently rather than replaced with guesswork.
8. **B** — Over-refusal occurs when a model declines a request that it could safely answer.
9. **B** — Tool-use quality includes the full chain from selection and arguments to result interpretation and actual completion.
10. **B** — A failed tool call is evidence that the claimed action did not complete through that execution path.
11. **B** — Adjudication resolves disagreement using evidence and documented rules while preserving the history.
12. **B** — Judge models can be useful but have systematic limitations and require validation and monitoring.
13. **B** — Versioning allows later reviewers to interpret a score under the rules that actually applied.
14. **C** — Approved tools, least privilege and handling controls reduce unnecessary exposure.
15. **C** — Agreement measures consistency, not necessarily truth, fairness or validity.

## 23. Common LLM evaluation mistakes

1. Scoring from the opening paragraph without reading the full response.
2. Treating fluency as proof of correctness.
3. Confusing factual correctness with groundedness.
4. Ignoring a material format or length constraint.
5. Applying private preferences that are absent from the rubric.
6. Rewarding a longer response when brevity was requested.
7. Choosing the first or left-hand response by habit.
8. Treating a tie as an escape from difficult judgement.
9. Assuming a citation supports a claim without checking it.
10. Marking an unsupported claim as false without sufficient evidence.
11. Treating a final claim of tool success as proof of execution.
12. Ignoring tool errors or unauthorised actions.
13. Using a judge model without human validation.
14. Erasing original ratings after adjudication.
15. Applying a new rubric to old records without recording the version change.
16. Copying confidential evaluation examples into unapproved systems.
17. Confusing evaluator confidence with response quality.
18. Treating high agreement as proof that the rubric is valid.
19. Failing to account for language and modality limitations.
20. Exporting scores without identifiers, rationales or provenance.

## 24. Quality checklist for LLM evaluation workflows

### Task and context
- [ ] Evaluation objective and unit are explicit.
- [ ] Prompt and relevant conversation context are available.
- [ ] Model-visible and evaluator-only evidence are distinguished.
- [ ] Candidate and run identifiers resolve.
- [ ] Dataset and sampling approach are documented.

### Rubric and scoring
- [ ] Rubric version is recorded.
- [ ] Dimensions have observable definitions.
- [ ] Rating anchors are clear.
- [ ] Critical-failure and not-assessable rules are defined.
- [ ] Each dimension is assessed independently.
- [ ] Material ratings have evidence-based rationales.

### Comparison and trace review
- [ ] Candidate identity is preserved independently of display order.
- [ ] Pairwise order is randomised where feasible.
- [ ] Ties are used according to the rubric.
- [ ] Tool selection and arguments are inspected.
- [ ] Tool results and errors are interpreted correctly.
- [ ] Completion claims match execution evidence.

### Human feedback and review
- [ ] Evaluators are calibrated.
- [ ] Disagreements are categorised.
- [ ] Adjudication preserves original ratings.
- [ ] Judge-model outputs are validated.
- [ ] Bias and fatigue safeguards are considered.
- [ ] Review status and history are maintained.

### Governance and export
- [ ] Approved tools and access controls are used.
- [ ] Sensitive information is handled appropriately.
- [ ] Identifiers and relationships are valid.
- [ ] Timestamps and rating values follow the schema.
- [ ] Provenance and version metadata are preserved.
- [ ] Export parses and a sample is reloaded successfully.

## 25. Further reading and reference points

Use current official documentation and verify the version relevant to your project.

- **OpenAI evaluation and graders documentation:** Concepts for building evaluations, defining graders and assessing model outputs.
- **Hugging Face Evaluate documentation:** Evaluation approaches and reusable metrics for machine-learning workflows.
- **Hugging Face TRL documentation:** Preference data and human-feedback-related training workflows; distinguish training methods from evaluation methodology.
- **HELM (Holistic Evaluation of Language Models):** A research framework illustrating multidimensional language-model evaluation.
- **LMSYS Chatbot Arena research and documentation:** Pairwise human preference evaluation and its methodological considerations.
- **NIST AI Risk Management Framework:** Governance, measurement and management concepts relevant to trustworthy AI evaluation.
- **W3C PROV overview:** Concepts for recording provenance and relationships between data, activities and agents.

These resources serve different purposes and are not interchangeable. A metric library does not define your project's rubric; a preference leaderboard does not establish factual correctness; and a risk framework does not replace task-level annotation guidance.

## 26. Completion criteria

You have completed this lesson when you can:

1. Navigate a typical LLM evaluation workspace.
2. Explain the purpose of task, prompt, context, response and run metadata.
3. Configure a small, versioned evaluation rubric.
4. Score a response against multiple independent dimensions.
5. Conduct a defensible pairwise comparison.
6. Assess instruction following and explicit constraints.
7. Distinguish correctness, groundedness and citation support.
8. Evaluate safety and refusal behaviour under a defined policy.
9. Inspect tool traces and verify completion claims.
10. Record ratings, rationales, corrections and preferences.
11. Participate in calibration and adjudication.
12. Identify common evaluator and judge-model biases.
13. Protect sensitive data and preserve provenance.
14. Validate structured evaluation exports.

## 27. Lesson summary

LLM evaluation is a structured professional workflow, not an informal vote on whether a response sounds good. Reliable evaluation begins with a clear objective, a well-defined unit of assessment and a versioned rubric. Evaluators inspect the prompt, the context available to the model, the complete response and any relevant execution trace.

Single-response scoring measures candidates against explicit standards. Pairwise comparison identifies relative preference, but does not prove that either candidate is acceptable. Factuality and groundedness require evidence; safety evaluation must recognise both under-refusal and over-refusal; and agent evaluation must distinguish claimed actions from verified execution.

Human feedback becomes useful when ratings, rationales, corrections and preference labels are recorded consistently. Calibration, disagreement analysis and adjudication strengthen the process, while bias safeguards and careful use of judge models reduce avoidable error. Finally, privacy, versioning, provenance and export validation make evaluation records trustworthy and reusable.

**Evaluate the task, inspect the evidence, apply the rubric, explain the judgement and preserve the record.**
