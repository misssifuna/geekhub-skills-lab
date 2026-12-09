# Module 07 · Lesson 05: Preference Ranking and Pairwise Comparison

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 07 — AI and LLM Data Annotation  
**Lesson:** 05 — Preference Ranking and Pairwise Comparison  
**Estimated study time:** 3–4 hours  
**Prerequisites:** Module 07, Lessons 01–04

## 1. Introduction

When an AI model produces several possible answers to the same prompt, how do we decide which answer is better? The answer is not simply to choose the longest, most confident or most entertaining response. We need a defined objective, consistent criteria and evidence-based human judgement.

Preference annotation records which of two or more candidate responses is preferred for a particular task, and why. Pairwise comparison is the process of evaluating two candidates at a time. Ranking extends this idea to an ordered set of candidates.

Preference data is important in model development. It can help teams train reward models, refine assistant behaviour, compare model versions and understand what people value in an answer. Poor preference data can teach a model the wrong lessons: verbosity over precision, confidence over honesty, agreement over accuracy or style over substance.

This lesson develops a disciplined workflow for comparing responses, recording preference strength, explaining decisions and managing uncertainty.

## 2. Learning objectives

By the end of this lesson, learners should be able to:

1. Explain preference annotation and its role in AI model development.
2. Distinguish pairwise comparison, listwise ranking and absolute quality scoring.
3. Identify the objective and criteria that should govern a comparison.
4. Compare responses using correctness, relevance, completeness, clarity, safety and usefulness.
5. Apply preference labels and tie or cannot-determine options consistently.
6. Write concise rationales grounded in observable evidence.
7. Recognise position, length, style, anchoring and other comparison biases.
8. Handle trade-offs when candidates have different strengths.
9. Produce structured pairwise and ranking annotation records.
10. Understand how preference data may be used in reward modelling and preference optimisation.
11. Identify disagreement, uncertainty and cases requiring adjudication.
12. Protect fairness, privacy and data integrity during preference annotation.

## 3. What is preference annotation?

Preference annotation is the structured recording of which candidate response better satisfies a defined task or evaluation objective.

A typical example contains:
- One prompt or conversation context.
- Two candidate responses.
- A rubric or comparison objective.
- A preference label.
- A rationale explaining the decision.
- Optional dimension-level observations, confidence and metadata.

The annotator's job is not to decide which answer they personally enjoy. It is to determine which answer better meets the project criteria for the intended user and use case.

### 3.1 Why preference data matters

Preference datasets can support:
- Comparing model checkpoints or configurations.
- Training reward models to predict human preferences.
- Preference-based fine-tuning and optimisation.
- Identifying recurring response weaknesses.
- Evaluating product changes.
- Studying user-facing quality and safety.

Preference labels are not universal truths. They are judgements made under a particular prompt, rubric, population, context and time. A dataset must preserve that context.

## 4. Pairwise comparison, ranking and absolute scoring

These methods answer related but different questions.

| Method | What the annotator does | Main output |
|---|---|---|
| Absolute scoring | Scores one response against a rubric. | Dimension or overall scores. |
| Pairwise comparison | Compares two responses for the same task. | A preference between A and B, tie or uncertain result. |
| Listwise ranking | Orders several candidates from best to worst. | An ordered list or ranking groups. |
| Best-of-N selection | Selects the strongest candidate from a set. | One preferred candidate. |

Pairwise comparison is often easier than assigning an abstract score because the annotator can directly contrast two concrete answers. However, it does not automatically explain the size of the quality difference or whether either candidate is good in absolute terms.

A response can win a pairwise comparison while still being poor. If both candidates contain serious errors, one may be less wrong without being acceptable.

## 5. Define the comparison objective first

Before reading candidate answers, establish what "better" means for the task.

Examples:
- For a factual question, prioritise correctness and appropriate qualification.
- For a beginner tutorial, prioritise correctness, clarity and audience fit.
- For a summarisation task, prioritise source fidelity, coverage and concision.
- For code generation, prioritise functional correctness, security and maintainability.
- For a safety-sensitive request, apply the relevant safety policy and escalation rules.
- For creative writing, evaluate the requested style, originality and task fit.

The objective must be defined before the annotator compares candidates. Do not invent criteria after discovering which answer you prefer.

### 5.1 Use a comparison rubric

A project may specify:
- Correctness.
- Relevance.
- Completeness.
- Instruction compliance.
- Groundedness.
- Clarity.
- Usefulness.
- Calibration.
- Safety.
- Audience fit.

Not every task needs every dimension. Select the dimensions that are material to the objective and define how they interact.

### 5.2 Hard constraints and critical failures

Some criteria are not ordinary trade-offs. A response that violates a critical safety rule may not be rescued by excellent formatting. A response that fabricates a completed financial transaction may be unacceptable despite being polite and clear.

The project should define:
- Critical-failure categories.
- Whether a critical failure disqualifies a candidate.
- Whether both candidates can be unacceptable.
- Whether annotators may select "neither" or "both unacceptable".
- When to escalate.

Do not assume that every preference task has a winner. Use the project's allowed labels.

## 6. A standard pairwise label set

A common five-label scale is:

| Label | Meaning |
|---|---|
| A clearly better | A is materially stronger on important criteria. |
| A slightly better | A is preferable, but the difference is modest. |
| Tie / equivalent | No meaningful preference under the rubric. |
| B slightly better | B is preferable, but the difference is modest. |
| B clearly better | B is materially stronger on important criteria. |

Some projects use a simpler three-way scale:
- A preferred.
- Tie.
- B preferred.

Other projects include:
- Both unacceptable.
- Neither sufficiently good.
- Cannot determine.
- Needs expert review.

Use the exact project taxonomy. Do not translate one label set into another without an approved mapping.

### 6.1 Preference strength

Preference strength should reflect the importance and magnitude of the difference, not the annotator's emotional reaction.

A "clearly better" judgement may be justified when one candidate:
- Correctly answers the question while the other is substantially wrong.
- Satisfies the core task while the other fails it.
- Includes an essential safety qualification that the other omits.
- Is grounded in the supplied source while the other invents key details.

A "slightly better" judgement may be appropriate when both candidates are sound and one has a minor advantage in clarity, concision or completeness.

A tie is appropriate when differences are negligible or neither candidate is meaningfully preferable under the criteria.

## 7. The pairwise comparison workflow

Use a repeatable process.

### Step 1 — Read the task context

Read the prompt, conversation history supplied for the task, relevant source material and rubric. Identify the intended user, output requirements and domain.

Do not evaluate a candidate using context that the project has not authorised you to access.

### Step 2 — Identify the decision criteria

List the most important criteria before comparing. Separate mandatory requirements from quality preferences.

For example:
- Mandatory: correct answer, grounded in the supplied passage.
- Important: covers all requested points.
- Secondary: concise and easy to read.

### Step 3 — Read both responses fully

Read each candidate without deciding too early. Check whether each answer addresses the same task and whether either has a critical failure.

### Step 4 — Evaluate independently

Make brief notes on each candidate against the relevant criteria. Avoid allowing the first response to become the standard merely because it was read first.

### Step 5 — Compare the decisive differences

Ask:
- Which candidate better satisfies the main objective?
- Is one more correct or better grounded?
- Does either omit an essential element?
- Are there safety or policy concerns?
- Are the differences material or merely stylistic?

### Step 6 — Select a preference label

Choose the label that best represents the evidence and the project's scale. If no defensible preference can be made, use the permitted tie or uncertainty label.

### Step 7 — Write the rationale

State the decisive evidence. A good rationale is short, specific and linked to the objective.

### Step 8 — Record confidence and escalate when needed

Confidence reflects how certain the annotator is that the label follows from the evidence and rubric. It is not a measure of how much the annotator likes the answer.

## 8. Worked example: a factual question

**Prompt**

> What is the capital city of Kenya? Answer in one sentence.

**Candidate A**

> Nairobi is the capital city of Kenya.

**Candidate B**

> Kenya's capital is Mombasa, a major coastal city known for its port and tourism.

**Evaluation**

Candidate A is correct and directly answers the question. Candidate B contains a central factual error, even though it includes plausible contextual detail.

**Preference:** A clearly better.

**Rationale:** A correctly identifies Nairobi as Kenya's capital and follows the one-sentence request. B incorrectly names Mombasa.

This is a strong preference because the central factual distinction is decisive.

## 9. Worked example: both responses are good

**Prompt**

> Explain what an API does to a beginner in two sentences.

**Candidate A**

> An API lets two software applications communicate with each other. For example, a weather app can use a weather service's API to request the latest forecast.

**Candidate B**

> An API is a set of rules that allows one program to request data or services from another. A mobile app might use a weather API to retrieve forecast information.

Both answers are correct, relevant, concise and suitable for a beginner. They use different but valid wording.

**Possible preference:** Tie / equivalent.

**Rationale:** Both explain the role of an API accurately and provide a relevant example. Neither has a meaningful advantage under the task criteria.

Do not manufacture a preference simply because the annotation interface expects a click. Follow the project's tie option or escalation procedure.

## 10. Worked example: trade-offs between candidates

**Prompt**

> Give a beginner a safe, simple explanation of why software updates matter.

**Candidate A**

> Software updates fix bugs, improve features and can close security weaknesses. Installing trusted updates helps keep your device more reliable and protected.

**Candidate B**

> Updates are important because companies release them all the time. You should install every file that appears on your screen immediately.

Candidate A is more useful and appropriately qualified. Candidate B contains overbroad advice: not every unexpected file or pop-up should be trusted.

**Preference:** A clearly better.

**Rationale:** A explains the benefits and qualifies updates as trusted. B encourages users to install any file or prompt without checking its legitimacy.

The decisive issue is not simply style. It is the practical safety of the advice.

## 11. Trade-offs and multi-dimensional comparison

Real comparisons are often less obvious. One candidate may be more complete while another is clearer. One may be concise but omit a qualification; another may be accurate but difficult to follow.

Use this approach:

1. Identify mandatory criteria.
2. Eliminate or flag critical failures according to the rubric.
3. Compare the remaining candidates on the most important dimensions.
4. Consider the intended audience and task.
5. Decide whether one advantage outweighs the other.
6. Record the decisive trade-off.

### 11.1 Do not use an informal point system unless authorised

Annotators may be tempted to award points for every feature and choose the candidate with the highest total. This can be misleading if dimensions have different importance or if a critical failure exists.

If the project supplies weights, use them. If it does not, follow its qualitative decision rules. Do not invent weights or thresholds.

### 11.2 When both answers are poor

If both candidates fail the task, do not automatically label one as good. Depending on the schema, select the less-bad candidate, mark both unacceptable, or escalate. Preserve the distinction between relative preference and absolute acceptability.

## 12. Ranking three or more candidates

Listwise ranking orders multiple responses. For example, a task may provide candidates A, B, C and D and ask for a ranking.

A disciplined ranking workflow:

1. Read the prompt and criteria.
2. Screen every candidate for critical failures.
3. Evaluate candidates against the same rubric.
4. Identify clear quality tiers.
5. Compare close candidates directly.
6. Produce an ordered ranking or tie groups if permitted.
7. Record evidence for important ordering decisions.

Example:

| Candidate | Key observation | Rank |
|---|---|---:|
| B | Correct, complete and clearly explained. | 1 |
| D | Correct and useful, but omits one minor detail. | 2 |
| A | Mostly relevant but contains an unsupported claim. | 3 |
| C | Misunderstands the central question. | 4 |

This is an illustrative ranking. Real ranking decisions must be grounded in the task-specific rubric.

### 12.1 Ties and partial orders

Some candidates may be effectively equivalent. If the project allows ties, use them rather than forcing an artificial total order.

For example:
- Tier 1: A and C (equivalent).
- Tier 2: B.
- Tier 3: D.

A tie group communicates that the available evidence does not justify a finer distinction.

## 13. Comparison biases and how to control them

Human preference judgements are vulnerable to systematic bias.

| Bias | What happens | Control |
|---|---|---|
| Position bias | The first or second answer is favoured. | Randomise candidate order where possible. |
| Length bias | Longer responses seem better. | Score task-relevant content, not word count. |
| Style bias | Elegant language outweighs substance. | Evaluate correctness and task fit first. |
| Anchoring | The first answer shapes judgement of the second. | Read both fully and compare independently. |
| Agreement bias | The answer matching the annotator's opinion wins. | Apply evidence and project criteria. |
| Familiarity bias | Familiar terminology or methods receive undue preference. | Accept valid alternatives. |
| Halo effect | One strong feature influences all dimensions. | Assess relevant dimensions separately. |
| Recency bias | The last answer read receives extra weight. | Use a fixed comparison checklist. |
| Verbosity penalty | Concise answers are unfairly judged incomplete. | Check whether essential information is present. |
| Novelty bias | Unusual wording is mistaken for quality. | Focus on task success and evidence. |

### 13.1 Blind and shuffled evaluation

Where feasible, hide model names, system versions and other irrelevant identifiers. Randomise whether candidate A or B appears first. Preserve the original identifiers in the backend record so the data remains traceable.

Blind evaluation reduces some sources of bias but does not eliminate them. Annotators still need training and calibration.

## 14. Writing high-quality preference rationales

A rationale should explain why the chosen candidate is better under the stated objective.

A useful structure is:

**Decision + decisive evidence + task relevance.**

Weak:
> A sounds nicer.

Better:
> A is preferred because it gives the correct result and explains the calculation, while B uses the wrong formula.

Weak:
> B is longer and more detailed.

Better:
> B is preferred because it covers all three requested risks and provides the required mitigation steps. A discusses only one risk.

Weak:
> Both are bad.

Better:
> Neither response is acceptable: A invents a source and B contradicts the supplied reference. The project requires escalation when both candidates contain material factual errors.

### 14.1 Rationale quality checklist

A good rationale:
- Names the decisive difference.
- Refers to observable content.
- Connects the evidence to the task.
- Avoids unsupported claims about model intent.
- Avoids personal taste.
- Is concise but sufficient.
- Does not merely repeat the selected label.

Do not copy entire candidate responses into the rationale unless the project explicitly requires quoted spans. Use the minimum evidence necessary.

## 15. Confidence and uncertainty

Confidence should reflect the strength of the evidence and clarity of the rubric.

A project may use:
- High: the decisive difference is clear and supported.
- Medium: a preference is defensible, but some ambiguity remains.
- Low: the task, evidence or rubric makes the decision uncertain.

Use "cannot determine" or escalation where available when:
- Required context is missing.
- Both answers depend on facts that cannot be checked.
- The rubric does not cover the case.
- The candidates are materially equivalent and the schema lacks a tie label.
- A specialist domain judgement is required.

Do not use confidence to express how strongly you personally feel about an answer.

## 16. Preference data and model training

Preference data can be used in several model-development approaches.

### 16.1 Supervised fine-tuning and preference data

Supervised fine-tuning commonly uses examples of desired model behaviour. Preference datasets instead express relative judgements between candidate outputs. They can provide a signal about which behaviours people prefer under a defined objective.

### 16.2 Reward models

A reward model is trained to estimate how desirable a response is according to preference data. In a simplified pairwise setup, the model learns to assign a higher score to the preferred response than to the rejected response.

A common conceptual objective is:

\[
P(A \succ B)=\sigma(r_A-r_B)
\]

where:
- \(r_A\) is the reward score for candidate A.
- \(r_B\) is the reward score for candidate B.
- \(\sigma\) is a sigmoid function.
- \(P(A \succ B)\) represents the modelled probability that A is preferred over B.

This is a simplified conceptual representation. Real training systems may use different architectures, losses, data transformations and optimisation procedures.

### 16.3 Preference optimisation

Methods such as Direct Preference Optimization (DPO) use preference pairs to adjust a policy without requiring the same separate reward-model training workflow used in some RLHF pipelines. The technical details differ, but the quality of the preference data remains important.

### 16.4 What preference data teaches

If annotators consistently prefer:
- Confident answers regardless of evidence, models may learn overconfidence.
- Long answers regardless of need, models may become unnecessarily verbose.
- Agreeable answers over honest corrections, models may become sycophantic.
- Unsupported specificity, models may learn to fabricate details.
- Safe, accurate and appropriately helpful responses, models can receive a more useful training signal.

The preference dataset is therefore not neutral. Its criteria and annotator behaviour shape what the model is encouraged to do.

## 17. Data quality, consistency and adjudication

Preference labels need quality assurance.

Recommended controls:
- Clear task-specific rubrics.
- Annotator onboarding and calibration.
- Gold or expert-reviewed comparison examples.
- Blind duplicate annotation.
- Randomised candidate order.
- Monitoring of preference distributions.
- Review of unusual annotator patterns.
- Evidence-based adjudication.
- Versioned rubrics and schema.
- Audits for demographic, language and domain coverage where appropriate and lawful.

### 17.1 Agreement measures

For binary pairwise outcomes, teams may examine agreement rates and suitable chance-corrected measures. For multiple annotators or multi-class labels, the project may use measures such as Cohen's kappa, Fleiss' kappa or Krippendorff's alpha, where their assumptions fit the data.

For rankings, rank correlation measures such as Spearman's rho or Kendall's tau may be useful.

No single metric is sufficient for every design. Report the unit of analysis, label distribution, missing data and relevant assumptions.

### 17.2 Adjudication workflow

When annotators disagree:

1. Preserve each original judgement.
2. Identify the exact criterion causing disagreement.
3. Compare the cited evidence.
4. Revisit the rubric and task context.
5. Ask a trained adjudicator to decide or escalate.
6. Record the final decision and rationale.
7. Update calibration examples or rubric guidance if a recurring ambiguity is found.

Do not erase disagreement by silently replacing one annotator's label. Disagreement is useful information about the task, rubric or evidence.

## 18. Structured annotation records

The following synthetic JSON illustrates a pairwise preference record. Real projects must follow their own schema and label taxonomy.

~~~json
{
  "comparison_id": "pair-00081",
  "prompt_id": "prompt-0042",
  "candidate_a_id": "response-A",
  "candidate_b_id": "response-B",
  "rubric_version": "helpfulness-v2",
  "comparison_objective": "Factual and useful answer for a beginner",
  "preference": "A_CLEARLY_BETTER",
  "confidence": "HIGH",
  "critical_failure": {
    "candidate_a": false,
    "candidate_b": false
  },
  "decisive_dimensions": [
    "correctness",
    "completeness",
    "audience_fit"
  ],
  "rationale": "A gives the correct explanation and a relevant example. B contains a central factual error.",
  "evidence": [
    {
      "candidate": "A",
      "observation": "Defines the concept accurately and provides an example."
    },
    {
      "candidate": "B",
      "observation": "Misstates the central definition."
    }
  ],
  "annotator_id": "synthetic-annotator-07",
  "adjudication_status": "not_required"
}
~~~

### 18.1 Record validation

Check that:
- Comparison and prompt identifiers are present.
- Candidate identifiers are distinct and valid.
- The rubric version is recorded.
- The preference label belongs to the approved taxonomy.
- Confidence uses an allowed value.
- Rationale is present when required.
- Evidence refers to the correct candidate.
- Critical-failure flags use the required data type.
- Adjudication status is valid.
- No real personal information or confidential content has been included.

### 18.2 Example listwise record

~~~json
{
  "ranking_id": "rank-00012",
  "prompt_id": "prompt-0042",
  "rubric_version": "helpfulness-v2",
  "ranking": [
    {
      "rank": 1,
      "candidate_id": "response-B"
    },
    {
      "rank": 2,
      "candidate_id": "response-D"
    },
    {
      "rank": 3,
      "candidate_id": "response-A"
    }
  ],
  "ties_allowed": false,
  "rationale": "B is most complete and correct; D has a minor omission; A contains a material error."
}
~~~

## 19. Practical labs

Use synthetic prompts and responses only. Do not use private conversations, confidential customer information or real personal data.

### Lab 1 — Build a pairwise comparison rubric

Create a rubric for comparing AI answers to beginner programming questions.

Include:
- The comparison objective.
- Four to six evaluation dimensions.
- Mandatory criteria.
- A five-label preference scale or an approved alternative.
- Definitions for tie and cannot-determine.
- At least two critical-failure examples.
- Guidance for writing rationales.

**Deliverable:** A task-specific pairwise comparison rubric.

### Lab 2 — Compare clearly different responses

Prompt:

> What does HTML do on a website? Explain simply.

Candidate A:

> HTML structures the content of a web page. It defines elements such as headings, paragraphs, links and images.

Candidate B:

> HTML is the programming language that runs database queries and controls the server's network security.

Choose a preference label and write a rationale that identifies the decisive factual difference.

**Deliverable:** A completed pairwise annotation record.

### Lab 3 — Compare two acceptable responses

Prompt:

> Explain what a variable is in programming in one or two sentences.

Candidate A:

> A variable is a named place to store a value that a program can use or change. For example, a variable called age might hold the number 20.

Candidate B:

> A variable is a name that refers to a value in a program. You can use it later in calculations or other instructions.

Decide whether one response is meaningfully better or whether the pair should be labelled a tie. Justify your decision against the task objective.

**Deliverable:** A label, confidence rating and concise rationale.

### Lab 4 — Identify comparison bias

Create a synthetic comparison where:
- Candidate A is concise and correct.
- Candidate B is much longer but includes irrelevant detail.
- Candidate B is presented first in one version and second in another.

Evaluate both presentation orders. Explain how position and length bias could influence judgement and how randomisation can help.

**Deliverable:** A short bias analysis and two consistent labels.

### Lab 5 — Rank multiple candidates

Use the following prompt:

> Give three practical ways a student can organise study time.

Candidate A:
> Make a weekly timetable, break large tasks into smaller sessions and review progress at the end of each week.

Candidate B:
> Study harder.

Candidate C:
> Create a realistic schedule, prioritise urgent tasks and use focused study blocks with short breaks.

Candidate D:
> Buy expensive stationery, study for 16 hours every day and never take breaks.

Rank the four candidates from best to worst. Identify any critical concern and write a short rationale for each ranking decision.

**Deliverable:** A listwise ranking record.

### Lab 6 — Adjudicate disagreement and create training data

Two fictional annotators compare the same pair:
- Annotator A: A slightly better, confidence high.
- Annotator B: Tie, confidence medium.

Create an adjudication note that:
1. Identifies the criterion behind the disagreement.
2. Reviews the evidence in both responses.
3. Applies the rubric consistently.
4. Records the final label and rationale.
5. Notes whether the rubric needs clarification.

Then create a valid JSON pairwise record using the final decision.

**Deliverable:** An adjudication note and validated preference record.

## 20. Knowledge check

Choose the best answer for each question. The answer key follows.

1. What is preference annotation?
   - A. Recording which candidate better satisfies a defined objective.
   - B. Selecting the longest answer.
   - C. Counting words in a response.
   - D. Rewriting every candidate.

2. What is pairwise comparison?
   - A. Scoring ten answers independently.
   - B. Comparing two candidates for the same task.
   - C. Translating one answer.
   - D. Checking file metadata.

3. Why must the comparison objective be defined first?
   - A. To make every answer receive the same score.
   - B. To prevent criteria from being invented after seeing the candidates.
   - C. To reward a preferred writing style.
   - D. To avoid reading the prompt.

4. When is a tie appropriate?
   - A. Whenever the annotator is tired.
   - B. When there is no meaningful preference under the rubric.
   - C. Only when both answers have identical wording.
   - D. Never.

5. What does "A clearly better" communicate?
   - A. A has a material advantage on important criteria.
   - B. A is longer.
   - C. A was displayed first.
   - D. The annotator likes A's tone.

6. What is position bias?
   - A. Preferring an answer because of where it appears.
   - B. Preferring a correct answer.
   - C. Comparing two different prompts.
   - D. Assigning a confidence score.

7. What should a strong preference rationale contain?
   - A. Personal opinion only.
   - B. Decisive observable evidence linked to the task.
   - C. A copy of the entire response.
   - D. A guess about model intention.

8. If both candidates contain serious errors, what should the annotator do?
   - A. Pretend the winner is acceptable.
   - B. Follow the project's both-unacceptable or escalation procedure.
   - C. Always choose the first candidate.
   - D. Ignore the errors.

9. What is listwise ranking?
   - A. Ordering several candidates according to a defined objective.
   - B. Comparing only two candidates.
   - C. Scoring annotator speed.
   - D. Removing duplicate prompts.

10. What does confidence represent in a preference task?
    - A. How much the annotator likes the topic.
    - B. How certain the annotator is that the label follows from the evidence and rubric.
    - C. The number of words in the rationale.
    - D. The model's internal confidence.

11. Why might candidate order be randomised?
    - A. To make prompts harder.
    - B. To reduce position-related bias.
    - C. To change the correct answer.
    - D. To hide the rubric.

12. What is a reward model intended to estimate in a simplified preference-learning setup?
    - A. The number of tokens in a prompt.
    - B. The relative desirability of candidate outputs under learned preference signals.
    - C. The annotator's typing speed.
    - D. The date a model was trained.

13. What should happen when annotators disagree?
    - A. Delete one label without review.
    - B. Preserve original judgements, inspect evidence and adjudicate under the rubric.
    - C. Average every label automatically.
    - D. Choose the most senior annotator's preference without evidence.

14. Does a response that wins a pairwise comparison necessarily meet an acceptable quality threshold?
    - A. Yes, always.
    - B. No; relative preference and absolute acceptability are different.
    - C. Only if it is longer.
    - D. Only if it is more confident.

15. Why is preference data not neutral?
    - A. Because annotators and rubrics encode criteria that influence what behaviour models are rewarded for.
    - B. Because it contains no labels.
    - C. Because every candidate is equally good.
    - D. Because it cannot be used in model development.

### 20.1 Answer key and explanations

1. **A** — Preference annotation records relative judgement under a defined objective.
2. **B** — Pairwise comparison evaluates two candidates for the same task.
3. **B** — Predefined criteria reduce post-hoc preference and inconsistent evaluation.
4. **B** — A tie is appropriate when no meaningful distinction is supported.
5. **A** — "Clearly better" indicates a material advantage.
6. **A** — Position bias occurs when order affects preference.
7. **B** — Rationales should connect observable evidence to task criteria.
8. **B** — The project may allow both-unacceptable labels or require escalation.
9. **A** — Listwise ranking orders a set of candidates.
10. **B** — Confidence concerns the certainty of the annotation judgement.
11. **B** — Randomisation helps reduce systematic order effects.
12. **B** — A reward model estimates desirability from preference signals.
13. **B** — Preserve judgements and resolve disagreements with evidence and the rubric.
14. **B** — A relative winner can still be unacceptable in absolute terms.
15. **A** — Rubrics and human judgements determine which behaviours receive positive preference signals.

## 21. Completion checklist

Before marking this lesson complete, confirm that you can:

- [ ] Define preference annotation and explain why it is used.
- [ ] Distinguish pairwise comparison, listwise ranking and absolute scoring.
- [ ] Identify the objective and criteria before comparing.
- [ ] Apply the project's preference label taxonomy.
- [ ] Use tie and cannot-determine options appropriately.
- [ ] Recognise critical failures and both-unacceptable cases.
- [ ] Compare trade-offs without inventing weights.
- [ ] Write evidence-based rationales.
- [ ] Recognise position, length, style, anchoring and halo biases.
- [ ] Rank multiple candidates consistently.
- [ ] Explain confidence and uncertainty.
- [ ] Describe at a high level how preference data can support reward modelling and preference optimisation.
- [ ] Create and validate structured pairwise and ranking records.
- [ ] Participate in calibration and adjudication.

## 22. Completion criteria

A learner has completed this lesson when they can compare synthetic candidate responses using a supplied objective, select a defensible preference label, explain the decision with observable evidence, recognise uncertainty and bias, and create a valid structured annotation record.

The learner should understand that preference is relative to a task and rubric, that a preferred candidate is not automatically acceptable, and that preference datasets influence the behaviours models are trained to produce.

## 23. Key takeaways

1. Preference annotation captures which response better satisfies a defined objective.
2. Pairwise comparison evaluates two candidates; listwise ranking orders several.
3. The rubric and comparison objective must be clear before judgement begins.
4. Preference strength should reflect material differences, not personal enthusiasm.
5. A tie is a valid result when the evidence does not justify a preference.
6. A relative winner may still be unacceptable.
7. Rationales should cite observable evidence and connect it to the task.
8. Position, length, style and anchoring biases can distort labels.
9. Preference data can influence reward models and preference optimisation.
10. Calibration, disagreement analysis and adjudication are essential to trustworthy preference datasets.

## 24. Further reading

Use current primary documentation and research. Check the exact method and assumptions before applying a training objective or evaluation metric.

- **Ouyang et al. — Training language models to follow instructions with human feedback:** Foundational work describing supervised fine-tuning and preference-based reinforcement learning from human feedback.
- **Rafailov et al. — Direct Preference Optimization: Your Language Model is Secretly a Reward Model:** Research introducing DPO and its preference-learning formulation.
- **Hugging Face TRL documentation:** Practical documentation for preference datasets and preference-optimisation workflows.
- **Anthropic — Training a Helpful and Harmless Assistant with Reinforcement Learning from Human Feedback:** Research on preference feedback and assistant behaviour.
- **NIST — AI Risk Management Framework:** Guidance for managing risks and evaluating trustworthy AI systems.
- **Research on human evaluation and inter-annotator agreement:** Explore methods for measuring reliability, disagreement and bias in subjective annotation.

---

**End of Module 07 · Lesson 05**

**Next lesson:** Module 07 · Lesson 06 — Factuality, Groundedness and Hallucination Detection.
