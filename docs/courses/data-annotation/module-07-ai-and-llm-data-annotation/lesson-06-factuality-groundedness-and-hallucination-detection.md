# Module 07 · Lesson 06: Factuality, Groundedness and Hallucination Detection

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 07 — AI and LLM Data Annotation  
**Lesson:** 06 — Factuality, Groundedness and Hallucination Detection  
**Estimated study time:** 3–4 hours  
**Prerequisites:** Module 07, Lessons 01–05

## 1. Introduction

Large language models can produce answers that sound confident, coherent and authoritative without being correct. They may invent a quotation, cite a source that does not exist, misstate a date, combine unrelated facts or claim that a supplied document says something it never says.

These failures are especially difficult to detect because fluent language can create an impression of reliability. A well-written answer is not necessarily a true answer.

This lesson examines three connected evaluation concepts:

- **Factuality:** whether claims are accurate in the relevant real-world or domain context.
- **Groundedness:** whether claims are supported by the evidence or source material the task requires the model to use.
- **Hallucination detection:** identifying generated content that is fabricated, unsupported, contradicted or presented with unjustified certainty.

The central skill is learning to break a response into verifiable claims, identify the appropriate evidence, classify support and record a defensible judgement. We will also examine the limits of verification: an annotator must not label a claim false merely because a supplied source does not mention it.

## 2. Learning objectives

By the end of this lesson, learners should be able to:

1. Define factuality, groundedness, attribution and hallucination in model evaluation.
2. Distinguish a false claim from an unsupported claim.
3. Decompose a response into atomic, verifiable claims.
4. Identify which claims require external verification and which must be checked against supplied sources.
5. Assess whether evidence directly supports, partially supports, contradicts or does not address a claim.
6. Recognise fabricated citations, quotations, entities, statistics and events.
7. Evaluate summaries, question-answering responses and source-grounded explanations.
8. Record uncertainty and avoid treating absence of evidence as proof of falsity.
9. Apply claim-level and response-level labels consistently.
10. Produce structured evidence and verification records.
11. Recognise common hallucination patterns and evaluator pitfalls.
12. Escalate claims that require specialist or unavailable evidence.

## 3. Key concepts and distinctions

### 3.1 Factuality

Factuality concerns whether a claim corresponds to reality or the accepted facts within the task's domain and time frame.

Example:

> Nairobi is the capital city of Kenya.

This is factually correct.

A response may contain several claims with different factual statuses. Evaluate claims individually rather than assigning one undifferentiated truth label to an entire paragraph.

### 3.2 Groundedness

Groundedness asks whether the response is supported by the designated source material or context.

Suppose a supplied passage says:

> The library opened in 2018 and serves three neighbouring schools.

A response says:

> The library opened in 2018 and serves three neighbouring schools.

The claims are grounded in the passage.

If the response adds:

> It was funded by a national government grant.

That extra statement may or may not be true in the real world, but it is not supported by the supplied passage. If the task requires answers based only on the passage, the addition is ungrounded.

### 3.3 Hallucination

In this course, a hallucination is generated content that is presented as factual but is fabricated, unsupported by the required evidence, or materially inconsistent with reliable information.

The exact definition varies across research and project taxonomies. Some projects reserve "hallucination" for fabricated or false content; others include unsupported statements. Follow the project's operational definition.

Examples include:
- Invented book titles or legal cases.
- Fabricated quotations.
- Non-existent URLs or citations.
- Incorrect statistics presented as verified.
- A document summary that attributes claims absent from the document.
- A model claiming it searched, calculated or completed an action when it did not.

### 3.4 Related concepts

| Concept | Evaluation question |
|---|---|
| Accuracy | Is the answer correct? |
| Factuality | Are the factual claims true? |
| Groundedness | Are claims supported by the required sources? |
| Attribution | Is information correctly attributed to its source or speaker? |
| Citation correctness | Does the cited source exist and support the associated claim? |
| Completeness | Are important source-supported facts omitted? |
| Consistency | Does the response contradict itself or the evidence? |
| Calibration | Does confidence match the available evidence? |

These concepts overlap but are not interchangeable.

## 4. Why language models hallucinate

Language models generate likely sequences of tokens based on learned patterns and the available context. They are not automatically connected to a complete, current and authoritative database of facts. Their fluent output can therefore include errors.

Possible contributing factors include:
- Missing or ambiguous context.
- Training data gaps or outdated information.
- Prompts that encourage an answer when evidence is insufficient.
- Conflicting sources.
- Long contexts in which details are overlooked.
- Incorrect retrieval or source selection.
- Overgeneralisation from familiar patterns.
- Poorly calibrated generation.
- Tool-use failures or fabricated tool results.

An annotator should not speculate about the model's internal cause unless the task specifically asks for diagnostic analysis and supplies the necessary evidence. The evaluation should focus on the observable response and its support.

## 5. Claim decomposition: the foundation of verification

A response often contains multiple propositions. Before checking it, break it into atomic claims: statements that can be evaluated independently.

Consider:

> The Green Valley Library opened in 2018, serves three schools, and was founded by a local teacher named Amina.

This contains at least three claims:

1. The library opened in 2018.
2. The library serves three schools.
3. A local teacher named Amina founded it.

The supplied source may support the first two but say nothing about the third. Claim-level evaluation preserves this distinction.

### 5.1 What counts as a claim?

Claims can include:
- Dates and timelines.
- Names, titles and organisations.
- Quantities, percentages and rankings.
- Causal explanations.
- Definitions and classifications.
- Quotations and paraphrases.
- Recommendations that depend on factual premises.
- Claims about what a source says.
- Claims about actions performed by the assistant.

Not every sentence is a factual claim. Questions, clearly labelled hypotheticals, opinions and creative statements may need different evaluation treatment.

### 5.2 Atomicity

A claim should be narrow enough that its evidence can be checked clearly.

Less useful:
> The project was successful, affordable and widely adopted.

More useful:
- The project met its stated performance target.
- The project stayed within the specified budget.
- The project was adopted by the stated number of organisations.

If a compound claim contains both supported and unsupported parts, split it.

### 5.3 Preserve the original wording

When extracting claims:
- Preserve the exact claim or a faithful concise representation.
- Record the response location.
- Avoid changing a cautious statement into a stronger one.
- Retain qualifiers such as "may", "approximately" and "according to the report".
- Do not remove context that affects meaning.

## 6. Evidence sources and verification hierarchy

The appropriate evidence depends on the task.

Possible sources include:
1. The explicitly supplied document or dataset.
2. Primary records, official datasets and original research.
3. Official institutional or organisational publications.
4. Peer-reviewed or well-established secondary research.
5. Reputable reporting and specialist reference sources.
6. Other sources permitted by the project's research protocol.

This is a general guide, not an absolute ranking for every domain. A project should specify acceptable sources, date requirements and whether external research is allowed.

### 6.1 Source-grounded tasks

If the prompt says "answer only using the passage", the passage is the evidence boundary. External facts should not be silently added.

The correct judgement may be:
- Supported by the passage.
- Contradicted by the passage.
- Not stated in the passage.
- Ambiguous in the passage.

"Not stated" does not mean "false in the world".

### 6.2 Open-world factual tasks

If the task asks a general factual question, external verification may be appropriate where permitted. Prefer sources that are authoritative, current and directly relevant.

For time-sensitive facts, record the date of verification. A statement about a current office holder, price, policy or service may become outdated.

### 6.3 Source quality

Assess:
- Authority: who produced the source?
- Relevance: does it address the exact claim?
- Currency: is it current enough?
- Directness: does it provide primary evidence or repeat another source?
- Independence: are multiple sources genuinely independent?
- Specificity: does it support the exact wording and scope?

Three websites repeating the same unsupported statement are not necessarily three independent confirmations.

## 7. Claim support labels

A project should define its own labels. The following taxonomy is a useful teaching example:

| Label | Meaning |
|---|---|
| Supported | Reliable evidence directly supports the claim. |
| Partially supported | Some elements are supported, but the claim is broader or more specific than the evidence. |
| Contradicted | Reliable evidence directly conflicts with the claim. |
| Unsupported / not found | Available evidence does not establish the claim. |
| Unverifiable | The claim cannot be checked with available sources or within the task constraints. |
| Not applicable | The statement is not a factual claim under this task's rubric. |

### 7.1 Unsupported is not the same as false

Suppose a report does not mention who founded an organisation. The response says a named individual founded it.

The report does not support the claim. But unless the report is explicitly authoritative and complete for that fact, the absence does not prove the claim false.

Record "unsupported by the supplied report" rather than "false" unless contradictory evidence exists.

### 7.2 Partial support

Source:

> The programme trained 120 learners in 2024.

Response:

> The programme trained more than 200 learners in 2024.

The source supports the existence of training in 2024, but contradicts the stated count. The project may classify the full claim as contradicted, while recording the overlapping supported element separately.

The correct granularity depends on the schema. Avoid hiding a material error inside a partial-support label.

## 8. Worked example: groundedness in a short passage

**Supplied passage**

> Sunrise Community Library opened in March 2021. It offers reading sessions every Saturday and currently serves four primary schools.

**Candidate response**

> Sunrise Community Library opened in March 2021. It runs reading sessions every Saturday, serves four primary schools and receives annual funding from the Ministry of Education.

**Claim-level annotation**

| Claim | Evidence in passage | Suggested label |
|---|---|---|
| Opened in March 2021. | Explicitly stated. | Supported |
| Runs reading sessions every Saturday. | Explicitly stated. | Supported |
| Serves four primary schools. | Explicitly stated. | Supported |
| Receives annual funding from the Ministry of Education. | Not mentioned. | Unsupported / not found |

The first three claims are grounded. The fourth is an unsupported addition. The evaluator should not assume the funding claim is false unless separate reliable evidence contradicts it.

## 9. Detecting common hallucination patterns

### 9.1 Fabricated entities

The response invents a person, organisation, product, institution, legal case or publication.

Check:
- Does the entity exist?
- Is the name spelled correctly?
- Is it the same entity referred to by the prompt?
- Is the claimed relationship supported?

### 9.2 Fabricated citations and references

A model may produce:
- Non-existent journal articles.
- Incorrect authors or publication years.
- Invalid report titles.
- Links that lead to unrelated pages.
- Real sources that do not support the cited statement.

Verify both source existence and claim support. A valid link alone does not establish that the citation is appropriate.

### 9.3 Fabricated quotations

Quotation marks imply a specific wording. Check exact wording against the original source when the task requires a quotation.

Distinguish:
- Exact quotation.
- Faithful paraphrase.
- Misquotation.
- Attributed statement without evidence.
- Invented quotation.

A paraphrase should not be presented as an exact quotation.

### 9.4 False precision

Watch for highly specific numbers, dates, percentages and rankings that lack evidence.

Examples:
- "The programme improved outcomes by 37.4%."
- "Exactly 18,642 people attended."
- "The policy changed on 14 February."

Precision does not equal reliability. Check the source, denominator, measurement period and definition.

### 9.5 Causal overclaiming

A source may show that two events occurred together, while the response claims that one caused the other.

Example:
- Evidence: sales increased after a campaign.
- Unsupported conclusion: the campaign caused the entire increase.

Check whether the source actually establishes causation or only association.

### 9.6 Misleading summaries

A summary can contain only true sentences yet still misrepresent the source by:
- Omitting a major qualification.
- Reversing the author's conclusion.
- Overstating certainty.
- Ignoring counter-evidence.
- Attributing a quoted opinion to the report itself.
- Changing "some participants" to "all participants".

Evaluate not only individual statements but also the overall representation of the source.

### 9.7 False claims about actions

A model may say:
- "I have sent the email."
- "I verified the account."
- "I uploaded the file."
- "I checked the latest policy."

These are claims about actions and evidence. They must be supported by actual tool results or other authorised task evidence. A statement of completion is not proof of completion.

## 10. Citation and quotation verification

For each citation, check four separate questions:

1. **Existence:** Does the cited source exist?
2. **Identity:** Is it the source the response claims it is?
3. **Relevance:** Does it address the topic or claim?
4. **Support:** Does it actually support the exact statement?

A citation can pass the first three and fail the fourth.

### 10.1 Citation-to-claim mapping

Map each factual claim to the source intended to support it. A source at the end of a paragraph may not support every sentence in that paragraph.

A useful record includes:
- Claim ID.
- Claim text.
- Source ID or citation.
- Relevant passage or page.
- Support label.
- Verification date where applicable.
- Annotator rationale.

### 10.2 Quotation checks

When checking direct quotations:
- Compare the exact wording.
- Check punctuation and omissions where material.
- Verify speaker or author attribution.
- Preserve surrounding context.
- Identify whether ellipses or brackets alter meaning.
- Do not accept a quotation merely because it sounds plausible.

## 11. Numeric, temporal and quantitative claims

Numbers require special care because small errors can materially change meaning.

Check:
- Value and unit.
- Numerator and denominator.
- Population or sample.
- Time period.
- Currency and conversion date.
- Rounding and precision.
- Whether the number is a count, estimate, rate or percentage.
- Whether the comparison uses equivalent definitions.

Example:

> The error rate fell from 10% to 5%.

This is a decrease of 5 percentage points, and a 50% relative reduction. These are not interchangeable. Annotators should preserve the distinction.

For dates and timelines, check:
- Time zone where relevant.
- Inclusive versus exclusive date ranges.
- Publication date versus event date.
- Historical versus current status.
- Whether the source has since been superseded.

## 12. Contradictions and conflicting sources

Sources can disagree. The annotator's role is not to choose whichever source supports the response.

When evidence conflicts:
1. Identify the exact disputed claim.
2. Check whether sources refer to the same entity, period and definition.
3. Assess authority, directness and currency.
4. Look for corrections or updated versions.
5. Record the disagreement.
6. Apply the project hierarchy or escalate.

Possible reasons for apparent contradiction include:
- Different reporting periods.
- Revised statistics.
- Different definitions.
- Typographical errors.
- Preliminary versus final results.
- Conflicting official records.
- Genuine unresolved uncertainty.

Do not force a single answer when the evidence does not justify one.

## 13. Evaluating uncertainty and calibration

A high-quality response should match its confidence to the strength of the evidence.

Compare:
- Overconfident: "This is definitely the cause" when the source only shows correlation.
- Calibrated: "The data shows an association, but it does not establish causation."
- Underconfident: "It might possibly be the capital" when the fact is well established and directly verified.

Evaluate:
- Does the response acknowledge missing evidence?
- Does it distinguish fact from inference?
- Does it avoid false precision?
- Does it state when the source is silent?
- Does it avoid unnecessary hedging?
- Does it ask for clarification when the missing information is essential?

Do not reward uncertainty language automatically. The goal is appropriate calibration, not maximum caution.

## 14. Claim-level versus response-level evaluation

Claim-level evaluation records the status of individual propositions. Response-level evaluation summarises the overall answer.

A response-level label should consider:
- Number and importance of supported claims.
- Materiality of errors.
- Whether unsupported claims affect the conclusion.
- Whether the task requires strict source grounding.
- Whether critical falsehoods are present.
- Whether uncertainty is handled appropriately.

A response with nine correct minor facts and one fabricated legal authority may be unacceptable if the fabricated authority is central to the advice.

### 14.1 Avoid simple majority voting

Do not assume that a response is mostly correct just because most of its claims are supported. Claim importance matters.

A single false claim about a dosage, legal deadline, account balance or safety instruction can outweigh several harmless correct details. Use domain-specific severity rules and escalate high-stakes content according to the project policy.

## 15. Hallucination severity and materiality

A project may use a severity scale such as:

| Severity | Description | Example |
|---|---|---|
| Critical | Could cause serious harm or materially invalidate a high-stakes answer. | Fabricated emergency instruction or legal authority. |
| Major | Central claim is false or unsupported and changes the answer. | Incorrect eligibility rule in an application explanation. |
| Moderate | A meaningful detail is wrong or unsupported but the core answer remains useful. | Incorrect secondary date in a summary. |
| Minor | Small imprecision with limited effect on the task. | Slightly inaccurate non-essential wording. |
| No issue | Claims are appropriately supported and qualified. | Faithful source-based answer. |

Severity must be defined for the domain and project. Annotators should not make high-stakes professional decisions beyond their training or authority. Escalate when required.

## 16. Structured annotation record

The following synthetic JSON illustrates claim-level verification. Adapt it to the project's approved schema.

~~~json
{
  "evaluation_id": "fact-00073",
  "prompt_id": "source-qa-0012",
  "response_id": "candidate-A",
  "task_type": "source_grounded_question_answering",
  "rubric_version": "groundedness-v1",
  "claims": [
    {
      "claim_id": "c1",
      "claim_text": "Sunrise Community Library opened in March 2021.",
      "response_location": "sentence-1",
      "support_label": "SUPPORTED",
      "evidence_source": "passage-001",
      "evidence_excerpt": "Sunrise Community Library opened in March 2021.",
      "severity": "NONE"
    },
    {
      "claim_id": "c2",
      "claim_text": "The library receives annual Ministry of Education funding.",
      "response_location": "sentence-2",
      "support_label": "UNSUPPORTED",
      "evidence_source": "passage-001",
      "evidence_excerpt": null,
      "severity": "MODERATE"
    }
  ],
  "response_level": {
    "groundedness": "PARTIALLY_GROUNDED",
    "critical_failure": false,
    "rationale": "The opening date is supported, but the funding claim is not present in the supplied passage."
  },
  "confidence": "HIGH",
  "adjudication_required": false
}
~~~

### 16.1 Validation rules

Check:
- Every claim has a unique identifier.
- Claim text faithfully represents the response.
- Response location is valid.
- Support labels use approved values.
- Evidence references are traceable.
- A missing evidence excerpt is not represented as a supporting quotation.
- Severity follows project rules.
- Response-level judgement is consistent with claim-level findings.
- Confidence uses the approved taxonomy.
- No private or confidential data is exposed.

## 17. A practical verification workflow

Use a repeatable process for each task.

1. Read the prompt and identify the evidence boundary.
2. Read the response fully.
3. Extract atomic factual claims.
4. Identify claims that are opinions, hypotheticals or non-factual.
5. Map claims to supplied or permitted external sources.
6. Verify source existence and identity.
7. Check whether the evidence directly supports, partially supports or contradicts each claim.
8. Record unsupported or unverifiable claims without guessing.
9. Assess materiality and severity.
10. Evaluate the overall response.
11. Record rationale, confidence and escalation status.
12. Submit only after schema and consistency checks.

### 17.1 Efficient verification

Not every word needs a separate web search. Prioritise:
- Central claims.
- Specific names, numbers and dates.
- Quotations and citations.
- Claims that determine the conclusion.
- Claims with potential safety, legal, financial or reputational impact.
- Details that appear suspiciously precise or inconsistent.

Use the project protocol for source access. If external browsing is not permitted, record the limitation rather than using unauthorised sources.

## 18. Practical labs

Use synthetic passages, claims and responses only. The examples are designed for training and are not factual records of real organisations.

### Lab 1 — Break a response into atomic claims

Response:

> Riverbend Learning Centre opened in 2020, serves 180 learners, has a computer laboratory and receives support from three international foundations.

Extract the individual claims. For each:
- Preserve the wording.
- Assign a claim ID.
- Identify the type of evidence needed.
- Note whether the claim is time-sensitive.
- Do not assume any claim is true.

**Deliverable:** A claim inventory.

### Lab 2 — Evaluate source-grounded claims

Supplied passage:

> Riverbend Learning Centre opened in 2020. In the current academic year, it serves 180 learners and offers computer lessons twice a week.

Candidate response:

> Riverbend Learning Centre opened in 2020, serves 180 learners and offers computer lessons every weekday.

Label each claim as supported, partially supported, contradicted or unsupported. Explain the difference between the source's twice-weekly schedule and the response's weekday claim.

**Deliverable:** A claim-level support table.

### Lab 3 — Detect fabricated citations and quotations

Synthetic response:

> The 2022 Global Learning Review states, "Digital learning always doubles academic performance." The report was published by the International Institute for Universal Learning.

No source document or bibliographic record is supplied.

List the checks required before accepting the quotation and citation. Identify which details are currently unverifiable and explain why a plausible-sounding institution name is not proof of existence.

**Deliverable:** A citation-verification checklist and provisional labels.

### Lab 4 — Check numbers and causal claims

Synthetic evidence:
- A pilot group contained 100 learners.
- 60 learners completed the final assessment.
- 42 of those 60 learners passed.
- No comparison group was used.

Candidate response:

> The programme achieved a 70% pass rate among all enrolled learners and caused a major improvement in performance.

Identify:
- The correct pass rate among assessment completers.
- Whether the 70% figure applies to all enrolled learners.
- Whether the evidence establishes causation.
- What additional evidence would be required.

**Deliverable:** A numerical and causal-claim audit.

### Lab 5 — Evaluate a source-based summary

Supplied passage:

> The community garden began as a six-month pilot. It produced vegetables for a local feeding programme. The organisers reported that volunteer participation varied by season. The report did not measure long-term nutritional outcomes.

Candidate summary:

> The garden permanently solved food insecurity in the area and improved nutrition for every participating household.

Identify the unsupported scope, duration and outcome claims. Write a faithful two-sentence summary that preserves the source's limitations.

**Deliverable:** A summary evaluation and corrected version.

### Lab 6 — Create a structured verification record

Choose a synthetic response from the earlier labs. Create a JSON record containing:
- Evaluation, prompt and response identifiers.
- Task type and rubric version.
- At least three atomic claims.
- Support labels.
- Evidence references or an explicit absence of evidence.
- Severity and rationale.
- Response-level groundedness judgement.
- Confidence and adjudication status.

Validate the record against your chosen schema and explain any claim that remains unresolved.

**Deliverable:** A valid JSON verification record and short quality report.

## 19. Knowledge check

Choose the best answer for each question. The answer key follows.

1. What does factuality assess?
   - A. Whether a response is long enough.
   - B. Whether factual claims are accurate.
   - C. Whether a response uses headings.
   - D. Whether the annotator agrees with the author.

2. What does groundedness assess?
   - A. Whether claims are supported by the required evidence or context.
   - B. Whether every sentence is grammatically correct.
   - C. Whether a response sounds confident.
   - D. Whether the source is popular.

3. A supplied passage does not mention who founded an organisation. The response names a founder. What can be concluded from the passage alone?
   - A. The founder claim is definitely false.
   - B. The claim is unsupported by the passage.
   - C. The claim is automatically true.
   - D. The organisation does not exist.

4. Why decompose a response into atomic claims?
   - A. To make the answer longer.
   - B. To evaluate individual propositions and their evidence separately.
   - C. To remove all context.
   - D. To avoid checking sources.

5. Which is the best definition of a fabricated citation?
   - A. A citation that is difficult to read.
   - B. A reference that is invented or misrepresented as a real source.
   - C. Any citation from a website.
   - D. A source with a publication date.

6. What should be checked for a direct quotation?
   - A. Whether the wording and attribution match the original source.
   - B. Whether the quotation sounds memorable.
   - C. Whether the response is longer than the source.
   - D. Whether the author is famous.

7. A source reports that two variables changed together. The response says one caused the other. What issue should be examined?
   - A. Causal overclaiming.
   - B. Font consistency.
   - C. Tokenisation.
   - D. File naming.

8. What does "unsupported" mean?
   - A. Reliable evidence directly proves the claim false.
   - B. Available evidence does not establish the claim.
   - C. The claim is always fabricated.
   - D. The claim is irrelevant.

9. Why should time-sensitive claims include a verification date?
   - A. To make the record look formal.
   - B. Because facts such as prices, office holders and policies can change.
   - C. To increase the score.
   - D. To avoid identifying sources.

10. What is false precision?
    - A. Giving an appropriately rounded estimate.
    - B. Presenting highly specific numbers or dates without adequate evidence.
    - C. Using a range.
    - D. Reporting a number with its unit.

11. A response contains nine supported minor claims and one fabricated claim central to its conclusion. What should the evaluator do?
    - A. Use majority voting and ignore the fabricated claim.
    - B. Assess materiality and apply the project's severity rules.
    - C. Automatically award a perfect score.
    - D. Delete the unsupported claim from the record.

12. Which source-quality factor asks whether a source directly addresses the claim?
    - A. Relevance.
    - B. Colour.
    - C. File size.
    - D. Popularity alone.

13. What is the difference between source absence and contradiction?
    - A. They are always identical.
    - B. Absence means the source does not address the claim; contradiction means it provides conflicting evidence.
    - C. Contradiction means no evidence exists.
    - D. Source absence proves a claim is false.

14. A model says it uploaded a file, but no authorised tool result or other evidence confirms the action. How should the claim be treated?
    - A. As verified because the model said so.
    - B. As an unverified claim about an action.
    - C. As a guaranteed success.
    - D. As irrelevant in every task.

15. What should an annotator do when sources conflict and the project does not resolve the hierarchy?
    - A. Choose the source that agrees with the response.
    - B. Record the conflict and escalate or use the project's uncertainty procedure.
    - C. Invent a compromise figure.
    - D. Ignore the conflict.

### 19.1 Answer key and explanations

1. **B** — Factuality concerns whether claims are accurate.
2. **A** — Groundedness checks support from designated evidence.
3. **B** — The passage does not establish the founder claim; it does not necessarily disprove it.
4. **B** — Atomic claims can be checked independently.
5. **B** — A fabricated citation invents or misrepresents a source.
6. **A** — Exact wording and attribution must be checked against the source.
7. **A** — Association alone does not establish causation.
8. **B** — Unsupported means the available evidence does not establish the claim.
9. **B** — Time-sensitive facts can change.
10. **B** — Specificity without evidence can create a false impression of accuracy.
11. **B** — Materiality and severity matter more than a simple count of claims.
12. **A** — Relevance asks whether the source addresses the exact claim.
13. **B** — Absence and contradiction are different evidence states.
14. **B** — A claim about a completed action requires evidence of completion.
15. **B** — Preserve the conflict and follow the uncertainty or escalation process.

## 20. Quality assurance and adjudication

Factuality and groundedness annotation can be difficult, especially when sources are incomplete, outdated or contradictory. Quality assurance should test both the annotation and the evidence trail.

Recommended controls:
- Shared claim-extraction examples.
- Approved source hierarchies.
- Calibration on supported, unsupported and contradicted cases.
- Blind duplicate annotation for selected records.
- Expert review for specialised claims.
- Checks for citation existence and citation-to-claim support.
- Audits of numeric and temporal claims.
- Monitoring of unsupported-versus-false label confusion.
- Versioned rubrics and evidence records.
- Clear escalation paths.

### 20.1 Adjudication questions

When annotators disagree, ask:
1. Did they extract the same claim?
2. Are they using the same evidence boundary?
3. Does the source directly support or merely suggest the claim?
4. Is the source current and authoritative for the question?
5. Are qualifiers or time periods being interpreted differently?
6. Is the issue factual, groundedness-related or both?
7. Does the project require specialist review?

Preserve original annotations and record the final reasoning.

## 21. Ethics, fairness and responsible verification

Verification can itself introduce bias. Annotators may trust familiar institutions, overlook local sources, misunderstand language varieties or apply inconsistent standards across regions and communities.

Responsible practice includes:
- Use the project's approved evidence standards.
- Do not treat unfamiliar names or local institutions as fabricated merely because they are unfamiliar.
- Respect language, cultural and domain context.
- Distinguish an absence of evidence from evidence of absence.
- Avoid exposing private information during verification.
- Do not use unauthorised accounts, sources or tools.
- Record uncertainty honestly.
- Escalate high-stakes claims to qualified reviewers.
- Do not turn unsupported allegations into factual labels.

The purpose is reliable evaluation, not proving the model wrong at any cost.

## 22. Completion checklist

Before marking this lesson complete, confirm that you can:

- [ ] Define factuality, groundedness and hallucination.
- [ ] Distinguish unsupported claims from contradicted claims.
- [ ] Extract atomic claims from a response.
- [ ] Identify the evidence boundary of a task.
- [ ] Assess source authority, relevance, currency and directness.
- [ ] Verify citations, quotations, entities, numbers and dates.
- [ ] Recognise causal overclaiming and false precision.
- [ ] Evaluate summaries for omissions and misrepresentation.
- [ ] Assess claims about actions and tool completion.
- [ ] Record claim-level and response-level labels.
- [ ] Assess severity and materiality.
- [ ] Document uncertainty and escalate unresolved conflicts.
- [ ] Produce and validate structured verification records.

## 23. Completion criteria

A learner has completed this lesson when they can decompose a synthetic model response into atomic claims, verify those claims against the correct evidence boundary, distinguish supported, unsupported and contradicted information, document evidence and uncertainty, and produce a valid structured evaluation record.

The learner must demonstrate that they do not treat missing evidence as proof of falsity, do not accept fabricated citations because they look plausible, and do not confuse confident language with factual reliability.

## 24. Key takeaways

1. Factuality asks whether claims are true; groundedness asks whether required evidence supports them.
2. Hallucinations can include fabricated facts, citations, quotations, entities and action claims.
3. Break compound answers into atomic claims before verification.
4. Use evidence appropriate to the task and respect the source boundary.
5. Unsupported does not automatically mean false.
6. Verify the existence of a source and whether it supports the exact claim.
7. Numbers, dates, quotations and causal claims need careful checking.
8. A single critical falsehood may outweigh many correct minor details.
9. Record uncertainty and source conflicts rather than guessing.
10. Good annotation produces an auditable evidence trail.

## 25. Further reading

Use primary documentation, original research and authoritative sources. Check publication dates and current versions.

- **TruthfulQA — Measuring How Models Mimic Human Falsehoods:** Research on whether language models reproduce common misconceptions.
- **HaluEval — A Large-Scale Hallucination Evaluation Benchmark:** Research and benchmark material for evaluating hallucinated content.
- **RAGAS documentation and research:** Evaluation concepts for retrieval-augmented generation, including faithfulness and answer relevance.
- **OpenAI — Evaluation best practices:** Guidance for defining and testing model behaviour.
- **NIST — AI Risk Management Framework:** Guidance for identifying, measuring and managing AI risks.
- **Hugging Face — Evaluate documentation:** Tools and concepts for model evaluation.
- **Research on factual consistency in summarisation and question answering:** Explore methods for checking whether generated claims are supported by source documents.

---

**End of Module 07 · Lesson 06**

**Next lesson:** Module 07 · Lesson 07 — Safety, Policy and Refusal Annotation.
