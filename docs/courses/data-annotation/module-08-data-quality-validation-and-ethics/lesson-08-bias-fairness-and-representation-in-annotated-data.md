# Module 08 · Lesson 08: Bias, Fairness and Representation in Annotated Data

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 08 — Data Quality, Validation and Ethics  
**Lesson:** 08 — Bias, Fairness and Representation in Annotated Data  
**Estimated study time:** 3–4 hours  
**Prerequisites:** Module 08, Lessons 01–07.

## 1. Introduction

A dataset can be complete, consistently labelled, statistically monitored and technically valid while still giving an unfair or misleading picture of the people, languages, environments or situations it is meant to represent.

Imagine a speech dataset containing thousands of recordings but very few speakers from particular regions. Every transcript may be accurate according to the project rubric. The files may pass validation. The annotators may agree with one another. Yet the dataset may still be a poor basis for evaluating speech recognition across the intended population.

Or imagine an image dataset in which a particular object is usually photographed in bright daylight. The annotations may be technically correct, but a model trained on the data may perform poorly in low-light conditions. The issue is not necessarily annotator misconduct. It may arise from collection choices, missing coverage or the conditions under which evidence was captured.

This lesson examines how bias enters annotation datasets, how representation should be assessed, and how fairness risks can be identified and managed throughout the data lifecycle.

The central principle is:

**A dataset is not fair merely because its labels are consistent, its classes are balanced, or its validation checks pass. Fairness depends on whose experiences are represented, what the labels mean, how decisions are made, and how the resulting data will be used.**

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Define bias, representation, fairness, equality, equity and disparate impact in data work.
2. Distinguish dataset bias from model bias and explain how they interact.
3. Identify common sources of bias across data collection, sampling, annotation, review and deployment.
4. Evaluate whether a dataset represents its intended population and use case.
5. Explain why class balance and demographic representation are different questions.
6. Identify risks in subjective labels, proxies, missing data and annotator interpretation.
7. Design proportionate representation and fairness audits.
8. Interpret disaggregated results without overclaiming from small samples.
9. Recommend practical mitigation and governance controls.
10. Document limitations, uncertainty and residual fairness risks transparently.

## 3. Essential concepts and distinctions

### 3.1 Bias

Bias is a systematic distortion in data, measurement, selection or decision-making that can produce inaccurate or unfair conclusions for some groups, contexts or cases.

Bias is not always deliberate. It may arise from:
- Who was invited or able to participate.
- Which sources were collected.
- Which languages or environments were prioritised.
- What a label definition treats as normal.
- Which examples annotators see during training.
- Which cases are excluded as difficult.
- How disagreements are resolved.
- Which outcomes are measured and reported.

A biased process can produce a large amount of internally consistent data.

### 3.2 Representation

Representation concerns whether the data includes the people, groups, conditions, behaviours, contexts and variations relevant to its intended purpose.

A dataset may represent:
- A population, such as users of a public service.
- A task, such as customer-support conversations.
- A set of environments, such as indoor and outdoor scenes.
- A range of languages, dialects or communication styles.
- A distribution of events, such as common and rare safety incidents.

Representation is always relative to a defined target population and intended use. No dataset is universally representative of everyone and every possible context.

### 3.3 Fairness

Fairness is the requirement that data practices and downstream decisions avoid unjustified disadvantage, exclusion or unequal error burdens.

Fairness is context-dependent. The relevant question may concern:
- Whether groups are included in the data.
- Whether labels are applied consistently and appropriately.
- Whether a system has comparable error rates across groups.
- Whether people can challenge or correct harmful outcomes.
- Whether the system is suitable for the population in which it will be used.

There is no single fairness statistic that answers every one of these questions.

### 3.4 Equality and equity

- **Equality** generally means applying the same rule or providing the same resource.
- **Equity** considers whether different circumstances require different support or controls to achieve a fair outcome.

In annotation operations, identical instructions may not produce equally reliable results if annotators lack the language competence, contextual knowledge, accessibility support or time needed for a task. Equity may require appropriate training, accessible tools, contextual references or additional review.

Equity does not mean changing labels to achieve a preferred outcome. It means addressing avoidable barriers while preserving evidence-based annotation.

### 3.5 Disparate impact

Disparate impact describes a situation in which a policy, process or system has a disproportionately adverse effect on a group, even where the rule is not explicitly designed to target that group.

In data operations, a seemingly neutral rule may exclude:
- Speech that does not match a narrow accent expectation.
- Images captured under conditions not represented in the training data.
- Text written in a dialect that a narrow taxonomy treats as malformed.
- Names or cultural references unfamiliar to annotators.
- People whose communication or accessibility needs are not reflected in the task design.

The presence of a difference is a reason to investigate, not by itself proof of unlawful discrimination or a complete explanation of cause. Legal assessment depends on the applicable jurisdiction, facts and context.

### 3.6 Dataset bias and model bias

**Dataset bias** arises from the data's collection, composition, labels, omissions or transformations.

**Model bias** arises when a model's behaviour systematically disadvantages or misrepresents some cases or groups.

They interact, but they are not identical. A model can amplify a dataset limitation, learn an unintended proxy, or behave differently because of its architecture, objective, training procedure or deployment context. A dataset audit is important, but it cannot establish the fairness of every downstream model.

## 4. Where bias enters the data lifecycle

Bias can enter before the first annotation is made and remain through release and use.

### 4.1 Selection and coverage bias

Selection bias occurs when the included records differ systematically from the intended population.

Examples:
- A survey dataset includes only people with reliable internet access.
- A speech dataset recruits only from one city.
- An image collection uses only one camera type or lighting condition.
- A customer-service dataset excludes conversations that were abandoned or not resolved.
- A platform exports only users who completed a particular process.

Coverage bias occurs when parts of the target population or relevant conditions are absent or difficult to access.

Ask:
- Who could enter the dataset?
- Who could not?
- Which sources were excluded?
- Which channels, locations, times or devices are missing?
- Does the sampling frame cover the target population?
- Are missing records concentrated in particular contexts?

A large sample does not correct a systematically incomplete sampling frame.

### 4.2 Historical and social bias

Historical data may reflect unequal access, past discrimination, institutional practices or social stereotypes.

For example, historical complaint records may contain more complaints from groups that had greater access to reporting channels. Treating the number of recorded complaints as a direct measure of the underlying incidence can reproduce the reporting system's inequalities.

The annotation team must distinguish:
- What the source records.
- What the source does not record.
- What the label is intended to mean.
- What conclusions the data can reasonably support.

Historical frequency is not automatically a neutral measure of need, merit, risk or behaviour.

### 4.3 Measurement and instrumentation bias

Measurement bias occurs when a tool or procedure measures some cases less accurately than others.

Examples:
- A speech recording process captures some voices less clearly because of microphone placement or noise.
- A camera system performs differently across lighting conditions or image capture settings.
- A language detector is less reliable on code-switching or low-resource languages.
- A text-cleaning process removes characters used in a particular writing system.
- A transcription system normalises dialect forms into a different word.

The observed data may reflect the measurement process as much as the underlying phenomenon.

### 4.4 Annotator and interpretation bias

Annotators bring experience, language knowledge, expectations and assumptions to a task.

Possible sources include:
- Stereotypes or unconscious assumptions.
- Familiarity with some accents, dialects or cultural references but not others.
- Different interpretations of subjective labels.
- Different thresholds for what counts as polite, toxic, professional or emotional.
- Expectations formed by examples shown during onboarding.
- Fatigue, workload and time pressure.

The answer is not to assume that annotators can become entirely free of perspective. The professional response is to make decisions evidence-based, guidelines explicit, disagreements visible and review processes accountable.

### 4.5 Guideline and taxonomy bias

A guideline can encode a narrow or inappropriate definition.

Examples:
- Defining professional language using only one communication style.
- Treating unfamiliar names as misspellings.
- Assuming every speaker uses one language throughout a recording.
- Defining a facial expression as a universal indicator of emotion.
- Using a toxicity taxonomy that ignores reclaimed language or context.
- Treating a non-standard dialect as an error when the task is to transcribe what was said.

A taxonomy may omit important categories or force annotators to place evidence into an unsuitable label.

### 4.6 Aggregation and majority-vote bias

Aggregation can conceal meaningful disagreement.

If a majority of annotators share the same background or assumptions, majority vote may reproduce a shared blind spot. A low-frequency interpretation may be correct in context.

Do not assume:
- Majority vote always equals truth.
- High agreement proves fairness.
- A minority label is automatically an error.
- Disagreement should always be eliminated.

Review the evidence, guideline, context and possible systematic differences before deciding.

### 4.7 Missing-data bias

Missing data is not always random.

A recording may be missing because a particular device fails more often in certain environments. A form may be incomplete because its language is inaccessible to some respondents. A source may be absent because a collection channel excludes people who use assistive technology.

Distinguish:
- **Missing completely at random:** missingness is unrelated to observed or unobserved values under the assumed model.
- **Missing at random:** missingness is related to observed information.
- **Missing not at random:** missingness depends on unobserved information or the missing value itself.

These statistical categories require careful assumptions. In operational annotation, the practical task is to investigate why evidence is missing and whether the missingness is concentrated.

### 4.8 Proxy-variable bias

A proxy is a variable that indirectly reflects another characteristic.

Examples may include:
- Location as a proxy for socioeconomic circumstances.
- Language variety as a proxy for region or identity.
- Device type as a proxy for access or income.
- Employment history as a proxy for opportunity.

A proxy may be useful for a legitimate task, but it can also reproduce an unfair distinction. Do not infer sensitive traits from proxies or use them as substitutes for evidence without a justified, reviewed purpose.

### 4.9 Feedback-loop bias

When model outputs influence future data collection or annotation, existing errors can become self-reinforcing.

For example:
1. A model performs poorly on an underrepresented context.
2. The system flags or excludes more cases from that context.
3. Future training data contains even fewer examples from it.
4. The model receives less evidence for improvement.
5. The performance gap persists or grows.

Monitor not only the original dataset but also how downstream systems shape future data.

## 5. Representation: define the target before measuring it

A representation audit cannot begin with a generic question such as, "Is this dataset diverse enough?" It needs a defined target.

### 5.1 Define intended use

Document:
- The task the dataset supports.
- The population or environments it is intended to cover.
- The geographic, linguistic or temporal scope.
- The expected deployment conditions.
- The users or stakeholders affected.
- Important exclusions and limitations.

A dataset designed for one local service may not need the same coverage as a national public-facing system. However, its limited scope must be stated and respected.

### 5.2 Distinguish population, source and annotated sample

These are not interchangeable:

1. **Target population:** the complete set about which the project wants to make claims.
2. **Accessible source population:** the records or people the collection process can reach.
3. **Sampling frame:** the operational list from which units are selected.
4. **Collected dataset:** the material actually obtained.
5. **Annotated dataset:** the subset or version that receives labels.
6. **Released dataset:** the data approved for a particular use.

Differences between these stages can reveal coverage loss.

### 5.3 Representation dimensions

Depending on the task and lawful, ethical purpose, relevant dimensions may include:
- Language and dialect.
- Geographic and environmental context.
- Device, sensor or recording conditions.
- Age range or accessibility context where genuinely necessary.
- Communication style and domain.
- Time period and season.
- Relevant event or object categories.
- Relevant demographic characteristics, where justified and appropriately governed.

Do not collect sensitive attributes merely because they might be interesting. Establish necessity, lawful basis, consent or other applicable authority, safeguards, access controls and retention before collection.

### 5.4 Class balance is not the same as representation

A balanced label distribution means that categories occur in chosen proportions. It does not prove that the dataset represents the target population.

For example:
- A dataset can contain equal numbers of positive and negative labels but only one language.
- A speech dataset can have equal counts per accent category but fail to reflect real-world recording environments.
- An image dataset can balance object classes while excluding important lighting conditions.
- A dataset can contain many demographic categories but too few examples to support meaningful analysis within each.

Class balancing is a task-design or modelling choice. Representation asks whether relevant populations and conditions are adequately covered.

### 5.5 Coverage matrices

A coverage matrix makes gaps visible.

Example for a fictional multilingual speech project:

| Language group | Quiet room | Street noise | Telephone audio | Total |
|---|---:|---:|---:|---:|
| Language A | 300 | 40 | 60 | 400 |
| Language B | 280 | 15 | 5 | 300 |
| Language C | 90 | 8 | 2 | 100 |
| Total | 670 | 63 | 67 | 800 |

This matrix does not establish that the dataset is fair or representative. It helps identify uneven coverage that should be compared with the intended population and use.

Questions:
- Are the proportions intentional?
- Are some conditions missing for particular language groups?
- Are the counts sufficient for the intended evaluation?
- Are some combinations too small to interpret safely?
- Does the target population have a different distribution?

### 5.6 Denominators matter

Always define the denominator behind a representation claim.

"Twenty percent of records are from Group B" is incomplete unless it states:
- Which dataset version?
- Which records are included?
- Is the unit a person, recording, image, utterance or annotation?
- Are repeated records from the same source counted separately?
- Are records weighted?
- What is the intended comparison population?

A dataset with many records from a small number of contributors may look diverse at record level while remaining narrow at contributor level.

## 6. Subjective labels and measurement fairness

Some annotation tasks require interpretation rather than direct measurement. These are especially vulnerable to inconsistent assumptions.

### 6.1 Sentiment and emotion

A phrase may express different sentiment depending on context, irony, culture or conversational history.

A facial expression or vocal tone should not automatically be treated as proof of a person's internal emotional state.

Good practice:
- Define what evidence the task asks annotators to label.
- Separate observable behaviour from inferred mental state.
- Include contextual examples and counterexamples.
- Allow unknown, mixed or insufficient-evidence outcomes where appropriate.
- Record uncertainty rather than forcing a confident guess.

### 6.2 Toxicity, abuse and offensive language

Language varies across communities and contexts. A phrase can be:
- A direct insult.
- A quotation.
- A reclaimed term.
- A discussion of harmful language.
- A fictional statement.
- A threat or targeted harassment.

A keyword-only rule can over-label some language and miss contextual harm elsewhere.

Guidelines should define target, context, intent where inferable, severity and evidence. Annotators should not infer a speaker's identity or motive without sufficient evidence.

### 6.3 Professionalism and quality labels

Labels such as "professional", "clear", "high quality" or "appropriate" can encode narrow expectations.

Ask:
- Is the rubric measuring task success or conformity to a preferred style?
- Are grammar, dialect and clarity being confused?
- Is the evaluation sensitive to language proficiency when that is not the target skill?
- Are accessibility and communication needs considered?
- Are examples drawn from a sufficiently broad range of valid styles?

### 6.4 Grounding and factuality

A response may be grounded in supplied evidence even when it uses an unfamiliar expression or communication style. Conversely, fluent and familiar language may still contain unsupported claims.

Evaluate the evidence and task criteria rather than rewarding familiarity or stylistic similarity.

## 7. Annotator diversity, positionality and calibration

A well-governed annotation programme recognises that annotators have different perspectives and different areas of expertise.

### 7.1 Positionality

Positionality refers to how a person's social position, experience, language, knowledge and relationship to a subject may influence interpretation.

It is not a label for judging an annotator's character. It is a reminder that interpretation occurs within context.

Operational implications:
- Recruit and assign qualified annotators with relevant language or domain competence.
- Provide contextual resources where needed.
- Make it possible to disclose uncertainty or conflicts of interest.
- Use diverse review where the task warrants it.
- Avoid requiring annotators to disclose sensitive personal information unnecessarily.

### 7.2 Calibration

Calibration aligns understanding of the task through shared examples, discussion and feedback.

A useful calibration process:
1. Select representative and difficult examples.
2. Ask annotators to label independently.
3. Compare decisions and evidence.
4. Identify unclear instructions or missing categories.
5. Revise guidance where justified.
6. Repeat with a fresh set of examples.
7. Record the guideline version and unresolved questions.

Calibration should improve the decision process, not pressure annotators into agreement where evidence genuinely supports uncertainty or multiple interpretations.

### 7.3 Disagreement as evidence

Disagreement can reveal:
- Ambiguous guidelines.
- Missing contextual information.
- Taxonomy gaps.
- Different language interpretations.
- Uneven task difficulty.
- A need for specialist review.

Analyse disagreement by category, context, guideline version and other appropriate dimensions. Do not assume that a group-level difference is caused by an annotator's identity.

### 7.4 Escalation and specialist review

Escalate when:
- The evidence is insufficient.
- A label depends on specialist knowledge.
- A guideline appears to disadvantage a group.
- A sensitive or high-consequence decision is involved.
- Annotators disagree for reasons the existing rubric cannot resolve.
- A proposed category or proxy may create a new risk.

A responsible workflow permits abstention and records why a decision could not be made.

## 8. Fairness measurement: choose metrics for the question

Fairness metrics are not interchangeable. A team must state what outcome it is measuring and why that outcome matters.

### 8.1 Disaggregated performance

Disaggregation means examining results across relevant groups or conditions rather than relying only on an overall average.

Possible measures:
- Coverage and missingness.
- Annotation error rate.
- False-positive and false-negative rates.
- Precision and recall.
- Agreement and adjudication rates.
- Abstention or escalation rate.
- Review turnaround time.
- Data rejection or exclusion rate.

A high overall score can hide poor performance for a smaller subgroup.

### 8.2 Group representation and parity

A parity comparison may ask whether groups have similar rates for a selected quantity, such as:
- Selection or inclusion rate.
- Positive label rate.
- Coverage rate.
- Error rate.

Parity is not automatically the correct target. Different underlying populations, tasks, base rates, measurement conditions and consequences may require different analysis. A difference should prompt contextual investigation rather than an automatic conclusion.

### 8.3 Error-rate comparisons

For a classification task, common measures include:

- **False-positive rate (FPR):** false positives divided by all actual negatives.
- **False-negative rate (FNR):** false negatives divided by all actual positives.
- **True-positive rate (TPR or recall):** true positives divided by all actual positives.
- **Precision:** true positives divided by all predicted positives.

These measures answer different questions. State the reference labels, evaluation population, unit of analysis and uncertainty.

### 8.4 Calibration

A model is calibrated when predictions made with a stated confidence level correspond to the observed frequency at an appropriate level of aggregation.

For example, among cases assigned a predicted probability near 0.8, roughly 80% should be positive under the relevant evaluation conditions.

Calibration can differ across groups. However, calibration alone does not guarantee equal error rates or fair outcomes.

### 8.5 Individual fairness

Individual fairness is the idea that similar cases, under a task-relevant definition of similarity, should receive similar treatment.

The difficult part is defining similarity appropriately. Similarity should reflect relevant evidence and task purpose, not superficial resemblance or an unexamined proxy.

### 8.6 Trade-offs and incompatible goals

Some fairness criteria cannot all be satisfied simultaneously under certain conditions, especially when group base rates differ and predictions are imperfect.

Therefore:
- Do not promise that one metric proves fairness.
- Do not choose a metric solely because it produces a favourable result.
- Document the purpose, assumptions and trade-offs.
- Involve relevant stakeholders in defining acceptable risk.
- Evaluate real consequences, not only abstract parity.

A fairness audit is a structured inquiry, not a search for one magic number.

## 9. Disaggregated and intersectional analysis

### 9.1 Why aggregate results can mislead

Suppose an annotation project reports 95% agreement overall. That figure may conceal lower agreement for a language variety, a rare event category or a particular recording condition.

Disaggregation can reveal:
- Where error rates differ.
- Which categories generate more disputes.
- Which source conditions produce missing evidence.
- Where annotators frequently abstain.
- Whether review resources are unevenly distributed.

### 9.2 Intersectionality

People and contexts can be affected by multiple interacting factors. An analysis limited to one dimension at a time may miss important patterns.

For example, performance may vary for a combination of language variety and noisy recording environment even when each dimension appears acceptable on its own.

Intersectional analysis should be driven by a justified question and sufficient evidence, not by indiscriminately creating dozens of tiny subgroups.

### 9.3 Small samples and privacy

Small subgroup counts create two risks:
- Unstable estimates with wide uncertainty.
- Re-identification or disclosure of individuals.

Controls may include:
- Suppressing very small cells.
- Combining categories only where conceptually defensible.
- Reporting uncertainty intervals.
- Restricting access to detailed tables.
- Using secure analysis environments.
- Avoiding publication of identifiable examples.
- Documenting when a subgroup cannot be evaluated reliably.

Do not hide an important gap simply because the sample is small. State that evidence is insufficient and plan a proportionate, lawful way to improve it.

## 10. Counterfactual and perturbation audits

A counterfactual audit asks whether a decision changes when a task-irrelevant feature changes while relevant evidence remains equivalent.

A perturbation audit tests whether a system or annotation process is sensitive to controlled variations.

Examples:
- Change a fictional name while keeping the task-relevant content constant.
- Present equivalent text in two valid dialect forms.
- Vary image brightness while preserving the object and scene.
- Test speech recognition under different background-noise conditions.
- Compare equivalent prompts with different non-substantive identity references.

Important safeguards:
- Use synthetic or properly authorised data.
- Change one factor at a time where possible.
- Ensure the examples are genuinely equivalent for the task.
- Do not assume that changing a name or dialect changes nothing in every context.
- Interpret differences with subject-matter expertise.
- Do not infer protected characteristics from real people to create test groups.

Counterfactual tests are diagnostic tools. They do not establish that every real-world case is equivalent.

## 11. Modality-specific fairness risks

### 11.1 Text and NLP

Risks:
- Dialect treated as incorrect language.
- Names or cultural references marked as misspellings.
- Code-switching removed during normalisation.
- Toxicity labels based only on keywords.
- Sentiment labels detached from conversational context.
- Low-resource languages underrepresented.
- Text cleaning removes meaningful characters or scripts.

Controls:
- Preserve original text and transformations.
- Document language and dialect scope.
- Include valid variation in examples.
- Test tokenisation and normalisation across scripts.
- Provide unknown or out-of-scope outcomes.
- Review error patterns by language and context where lawful and appropriate.

### 11.2 Audio and speech

Risks:
- Accent or dialect coverage gaps.
- Recording equipment and noise affecting some speakers more often.
- Speech disfluencies being removed inconsistently.
- Code-switching or multilingual speech being mis-transcribed.
- Speech impairment or atypical speech patterns being treated as annotation defects.
- Speaker attributes inferred from voice without a valid purpose.

Controls:
- Define transcription conventions precisely.
- Separate what is audible from assumptions about the speaker.
- Include varied recording conditions.
- Record unintelligible or uncertain segments according to policy.
- Avoid inferring identity or sensitive traits from voice.
- Evaluate word error and boundary performance across relevant conditions.

### 11.3 Images and computer vision

Risks:
- Lighting, camera quality or image resolution varies across groups or environments.
- Object visibility differs by skin tone, clothing, background or scene conditions.
- A dataset contains narrow geographic or environmental contexts.
- Annotators infer identity, emotion or other attributes from appearance without sufficient evidence.
- Cropping or preprocessing removes context relevant to interpretation.

Controls:
- Audit capture conditions and image quality.
- Evaluate object and attribute labels separately.
- Use observable, task-relevant definitions.
- Document occlusion and uncertainty.
- Avoid inferring sensitive traits from appearance.
- Test performance under relevant lighting, camera and environmental variations.

### 11.4 Video and tracking

Risks:
- Camera placement creates unequal visibility.
- Some people or objects are frequently occluded.
- Tracking identity is confused across crowded scenes.
- Frame sampling misses brief events.
- Motion blur affects some conditions more often.
- Dataset selection excludes particular environments or activities.

Controls:
- Audit camera and scene coverage.
- Document occlusion and track-loss conventions.
- Review identity switches and missed tracks across conditions.
- Preserve temporal context.
- Avoid interpreting absence from a frame as proof that an event did not occur.

### 11.5 LLM and AI evaluation

Risks:
- Preference datasets reward one dominant writing style.
- Evaluators prefer familiar dialects or cultural references.
- Safety labels over-refuse benign content from some communities or under-detect harmful content in others.
- Rubrics reward verbosity or formality unrelated to task success.
- Multilingual evaluation uses weak translations as ground truth.
- Model-generated examples dominate the evaluation set.

Controls:
- Define quality dimensions independently.
- Separate factuality, helpfulness, style and safety.
- Include linguistically and culturally varied valid examples.
- Use qualified multilingual reviewers.
- Examine refusal and error patterns across relevant tasks.
- Preserve source context and rubric versions.
- Document limitations in generated or translated test data.

## 12. Mitigation across the lifecycle

No single intervention solves every bias problem. Choose controls that address the identified cause and assess their side effects.

### 12.1 Before collection

- Define the target population and intended use.
- Map relevant coverage dimensions.
- Review the sampling frame for exclusions.
- Consult affected stakeholders where appropriate.
- Establish lawful authority, consent and privacy safeguards.
- Specify which sensitive attributes are necessary, if any.
- Document known limits before collection begins.

### 12.2 During collection and sampling

- Use a sampling design suited to the target population.
- Monitor source coverage and missingness.
- Record capture conditions and relevant metadata.
- Use stratification or targeted recruitment when justified.
- Avoid confusing oversampling with natural prevalence.
- Preserve weights and sampling documentation where required.
- Keep targeted risk samples distinct from representative estimates.

Oversampling can improve the number of examples available for evaluation or training, but it changes the sample distribution. Record the method and use appropriate weighting or separate reporting when making population claims.

### 12.3 During annotation

- Write operational definitions and boundary examples.
- Include valid variations and counterexamples.
- Train annotators on context and uncertainty.
- Use specialist review where required.
- Provide abstention and escalation routes.
- Monitor disagreement and defect patterns.
- Avoid forcing consensus where evidence is ambiguous.
- Review categories that may encode stereotypes or proxies.

### 12.4 During quality assurance

- Disaggregate appropriate quality measures.
- Audit missingness and exclusion patterns.
- Compare error and adjudication rates across relevant conditions.
- Use independent review for high-consequence labels.
- Investigate systematic differences.
- Record unresolved concerns and limitations.
- Protect small-group and sensitive data.

### 12.5 Before release and downstream use

- Document intended use and prohibited or unsupported uses.
- Publish known coverage gaps and limitations.
- Preserve provenance and version history.
- Explain any reweighting, balancing or filtering.
- Record unresolved fairness risks.
- Define monitoring and review triggers.
- Establish a process for correction, challenge or withdrawal where appropriate.

### 12.6 Why simple fixes can fail

Avoid:
- Deleting all minority examples to make distributions look simpler.
- Blindly oversampling without checking duplication and overfitting.
- Treating demographic parity as a universal objective.
- Changing labels to make group statistics match.
- Inferring sensitive attributes from names, faces, voices or location without a justified and governed basis.
- Hiding small subgroup results without documenting the evidence gap.
- Assuming more annotator diversity alone guarantees reliable labels.
- Treating a fairness score as a substitute for stakeholder review.

Mitigation should improve evidence and process quality without creating new harms.

## 13. Fairness documentation and dataset governance

A dataset should carry enough documentation for users to understand what it can and cannot support.

### 13.1 Dataset statement or datasheet

A useful dataset document may include:

| Area | Information to record |
|---|---|
| Purpose | Intended task and use |
| Scope | Target population, geography, language and period |
| Collection | Sources, collection method and sampling frame |
| Consent and authority | Relevant permissions, consent and use restrictions |
| Composition | Counts, distributions and relevant coverage dimensions |
| Exclusions | What was omitted and why |
| Annotation | Guidelines, taxonomy, annotator qualifications and review |
| Quality | Validation, agreement, error and audit methods |
| Limitations | Known gaps, uncertainty and unsuitable uses |
| Governance | Owners, access, retention and change control |
| Versioning | Dataset, schema, guideline and audit versions |

### 13.2 Record decisions, not only outcomes

For important fairness decisions, preserve:
- The question or risk identified.
- Evidence reviewed.
- Stakeholders consulted where appropriate.
- Options considered.
- Decision and rationale.
- Approver and date.
- Residual risk.
- Follow-up action and review date.

This makes governance auditable and prevents a one-time review from being mistaken for permanent assurance.

### 13.3 Change management

A change to a taxonomy, sampling plan, source, guideline or preprocessing step may affect fairness.

For each material change:
1. Identify affected populations and tasks.
2. Review whether the change alters coverage or label meaning.
3. Test on appropriate synthetic or authorised examples.
4. Compare relevant quality measures before and after.
5. Record limitations and approval.
6. Version the dataset and documentation.
7. Monitor after release.

## 14. Worked example — auditing a fictional speech dataset

A fictional project is building a speech transcription dataset for a service intended to support three language communities.

The project has 1,000 recordings:

| Language group | Recordings | Record-level transcription errors |
|---|---:|---:|
| A | 700 | 35 |
| B | 250 | 25 |
| C | 50 | 10 |
| Total | 1,000 | 70 |

Observed record-level error rates:

- Group A: 35 / 700 = 5%.
- Group B: 25 / 250 = 10%.
- Group C: 10 / 50 = 20%.
- Overall: 70 / 1,000 = 7%.

### 14.1 What can we say?

The observed error rate differs across the three groups. Group C has the highest observed rate in this sample.

This is a signal for investigation. It is not enough to conclude why the difference exists or to attribute it to a particular group characteristic.

### 14.2 What should we investigate?

Potential explanations include:
- Group C recordings have more background noise.
- The sample contains a different mix of speakers or speaking styles.
- The transcription guideline has insufficient examples for Group C.
- Reviewers have less familiarity with the language variety.
- The recording equipment differs.
- Group C contains more difficult or longer recordings.
- The sample size is small and the observed rate is unstable.

### 14.3 What additional evidence is needed?

- Confidence intervals or other uncertainty estimates.
- Recording-condition breakdowns.
- Word-level error patterns.
- Sampling method and contributor counts.
- Reviewer and guideline version information.
- A specialist review of disputed examples.
- Evidence about the target population and intended deployment conditions.

### 14.4 Responsible action

A suitable response may include:
1. Review a stratified sample of errors from each group.
2. Check whether the sampling frame and recording conditions differ.
3. Ask qualified reviewers to inspect disputed examples.
4. Improve guideline examples if they are incomplete.
5. Collect additional authorised examples if coverage is inadequate.
6. Repeat the audit after corrective action.
7. Document uncertainty and avoid unsupported claims.

The purpose is to understand and reduce avoidable error, not to change labels until the table looks equal.

## 15. Practical labs

Use synthetic, fictional or appropriately licensed data only. Do not infer sensitive traits about real people or place private client data into practice files.

### Lab 1 — Build a target-population statement

Choose a fictional annotation project, such as multilingual customer-support transcription or road-scene object detection.

Write a one-page statement defining:
- Intended use.
- Target population or environments.
- Geographic and temporal scope.
- Relevant language, device or context dimensions.
- Known exclusions.
- Stakeholders affected.
- Claims the dataset should not support.

Explain why the scope is specific enough to audit.

### Lab 2 — Identify sources of bias

For each scenario, identify the likely bias source, the evidence needed and one proportionate control.

1. A speech dataset is collected only from people who can complete an online form.
2. A text taxonomy labels every non-standard spelling as an error.
3. An image dataset contains mostly daytime outdoor photographs.
4. Annotators disagree frequently about whether informal language is unprofessional.
5. A model's previous predictions are used to decide which new records receive human review.
6. A data export excludes records with missing demographic fields, even though those fields are not required for the task.

Distinguish what is known from what remains a hypothesis.

### Lab 3 — Build a representation audit

Use this fictional dataset:

| Context | Group A | Group B | Group C |
|---|---:|---:|---:|
| Quiet indoor | 180 | 120 | 20 |
| Outdoor noise | 90 | 30 | 5 |
| Telephone | 60 | 10 | 0 |
| Total | 330 | 160 | 25 |

Calculate:
1. Total records.
2. Each group's share of the dataset.
3. Each context's share of the dataset.
4. Which group-context combinations have low or zero coverage.
5. What additional information is needed before calling the dataset representative.

Explain why balancing the table artificially may not reproduce the target population.

### Lab 4 — Review subjective annotation rules

A fictional sentiment project uses this rule:

"Mark a message negative if it contains informal language, slang or strong punctuation."

Identify at least four problems with the rule.

Rewrite it so that:
- The label reflects sentiment rather than writing style.
- Context is considered.
- Sarcasm and quotation are handled.
- Unknown or insufficient evidence is permitted.
- Annotators have examples and escalation guidance.

### Lab 5 — Interpret disaggregated quality results

A fictional evaluation reports:

| Group | Evaluated cases | Correct decisions | Incorrect decisions |
|---|---:|---:|---:|
| A | 500 | 470 | 30 |
| B | 200 | 174 | 26 |
| C | 40 | 30 | 10 |

Calculate the observed accuracy for each group and overall.

Then answer:
- Which group has the lowest observed accuracy?
- Why should the result for Group C be interpreted cautiously?
- What additional evidence would help explain the difference?
- What should be reported if the sample is too small for a reliable conclusion?

Do not assume that group membership caused the observed difference.

### Lab 6 — Design a counterfactual audit

Choose a fictional text, image or speech task.

Design five pairs of synthetic examples where one non-task-relevant feature changes while task-relevant evidence remains as equivalent as possible.

For each pair:
- State the intended invariant.
- Identify the changed feature.
- Define the expected annotation behaviour.
- Explain possible confounders.
- Specify how differences will be reviewed.

### Lab 7 — Write a fairness risk register

Create at least eight entries for a fictional dataset.

Include:
- Risk ID.
- Lifecycle stage.
- Affected task or context.
- Potential harm.
- Evidence and confidence.
- Severity and likelihood.
- Proposed mitigation.
- Owner.
- Residual risk.
- Review date.

Include at least one risk involving collection, missingness, subjective labels, annotator interpretation, small groups, privacy, downstream use and feedback loops.

## 16. Knowledge check

1. What is the difference between dataset bias and model bias?
2. Why is representation always relative to intended use?
3. Why does a large sample not necessarily correct selection bias?
4. How does measurement bias differ from annotator bias?
5. Why is class balance not proof of population representation?
6. What is a proxy variable, and why can it create risk?
7. Why can majority vote reproduce a shared blind spot?
8. What is the purpose of disaggregated evaluation?
9. Why must small subgroup results be interpreted carefully?
10. What is intersectional analysis?
11. What does a counterfactual audit test?
12. Why should annotators be allowed to abstain or escalate?
13. Why is demographic parity not a universal fairness target?
14. What should a dataset statement document?
15. Why must fairness risks be reviewed after release?

### Answer key with explanations

1. **Dataset bias arises from data collection, composition, labels or transformations; model bias arises from systematic behaviour of a trained model.** They can interact, but one does not fully explain the other.
2. **A dataset is collected for a particular population, task and deployment context.** Coverage suitable for one purpose may be inadequate for another.
3. **A large sample can still be drawn from an incomplete or systematically selected frame.** Increasing sample size does not repair missing coverage.
4. **Measurement bias comes from the tools or procedures used to observe evidence; annotator bias comes from human interpretation, assumptions or differing expertise.** Both can coexist.
5. **Class balance describes label frequencies, not whether relevant people, contexts or conditions are represented.** A balanced dataset can remain narrow.
6. **A proxy is a variable that indirectly reflects another characteristic.** It can reproduce an unjustified distinction or act as a substitute for evidence.
7. **Annotators may share assumptions, training examples or blind spots.** A majority can agree and still be wrong or unfair.
8. **It reveals patterns hidden by aggregate results**, such as different error, coverage or escalation rates across relevant groups or conditions.
9. **Small samples produce unstable estimates and may create privacy or re-identification risks.** Report uncertainty and avoid overclaiming.
10. **Intersectional analysis examines how multiple dimensions interact.** It can reveal patterns missed by examining each dimension separately.
11. **It tests whether a decision changes when a carefully selected, task-irrelevant feature changes while relevant evidence is intended to remain equivalent.**
12. **Abstention prevents unsupported guesses and creates a route for specialist review or missing-evidence handling.**
13. **Different fairness measures answer different questions and can conflict under some conditions.** The appropriate objective depends on task, context, evidence and consequences.
14. **Purpose, scope, collection, sampling, composition, exclusions, annotation, quality, limitations, governance and versioning** should be documented.
15. **Sources, populations, tools, guidelines and deployment conditions can change.** A one-time audit cannot guarantee continuing suitability.

## 17. Common mistakes to avoid

- Treating fairness as a single score.
- Assuming that more data automatically means better representation.
- Confusing balanced labels with representative sampling.
- Treating historical frequencies as neutral ground truth.
- Ignoring who is absent from the sampling frame.
- Treating dialect, accent or unfamiliar style as an error without task justification.
- Assuming that annotator agreement proves labels are unbiased.
- Treating majority vote as unquestionable truth.
- Inferring sensitive traits from names, faces, voices or location.
- Collecting sensitive attributes without necessity and governance.
- Reporting subgroup percentages without denominators or uncertainty.
- Publishing tiny cells that could identify individuals.
- Treating a difference in observed error rates as proof of its cause.
- Oversampling without documenting the altered distribution.
- Changing labels to force parity.
- Using a counterfactual example without checking whether it is truly equivalent.
- Assuming that a dataset audit proves downstream model fairness.
- Failing to revisit risks after release.

## 18. Professional checklist

### Before collection
- [ ] Intended use and target population are defined.
- [ ] Relevant contexts and coverage dimensions are identified.
- [ ] Sampling frame limitations are documented.
- [ ] Collection and exclusion criteria are reviewed.
- [ ] Sensitive attributes are collected only when necessary and appropriately governed.
- [ ] Consent, permissions, access and retention are addressed.

### During annotation
- [ ] Guidelines use operational, task-relevant definitions.
- [ ] Examples include valid variation and difficult cases.
- [ ] Annotators have suitable language or domain competence.
- [ ] Uncertainty, abstention and escalation are available.
- [ ] Disagreements are reviewed for systemic patterns.
- [ ] Subjective labels are separated from unsupported inferences.
- [ ] Changes to taxonomy and instructions are versioned.

### During audit
- [ ] Population, sample and denominator are explicit.
- [ ] Coverage and missingness are examined.
- [ ] Relevant quality measures are disaggregated.
- [ ] Small samples and privacy risks are handled carefully.
- [ ] Differences are investigated rather than automatically explained.
- [ ] Counterfactual or perturbation tests are appropriately designed.
- [ ] Stakeholder and specialist input is sought where necessary.

### Before release
- [ ] Intended and unsupported uses are documented.
- [ ] Known gaps and limitations are visible.
- [ ] Sampling, balancing and weighting decisions are recorded.
- [ ] Residual risks have owners and review dates.
- [ ] Dataset and guideline versions are traceable.
- [ ] Monitoring and change-management plans exist.

## 19. Completion criteria

You have completed this lesson when you can:

1. Explain bias, representation and fairness using accurate distinctions.
2. Identify plausible sources of bias across the annotation lifecycle.
3. Define a target population and evaluate dataset coverage.
4. Distinguish class balance from representativeness.
5. Review subjective annotation labels for hidden assumptions.
6. Design a proportionate disaggregated quality audit.
7. Interpret small subgroup results with appropriate uncertainty and privacy safeguards.
8. Explain the purpose and limitations of counterfactual testing.
9. Recommend lifecycle controls that address identified risks.
10. Document dataset limitations, residual risks and governance decisions.

## 20. Further reading

- Gebru, T. et al. (2021). *Datasheets for Datasets*. Communications of the ACM — dataset documentation and transparency.
- Mitchell, M. et al. (2019). *Model Cards for Model Reporting*. Proceedings of the Conference on Fairness, Accountability, and Transparency — model documentation and evaluation context.
- Barocas, S., Hardt, M. and Narayanan, A. *Fairness and Machine Learning* — concepts, metrics and trade-offs in machine learning fairness.
- Suresh, H. and Guttag, J. V. (2021). *A Framework for Understanding Sources of Harm throughout the Machine Learning Life Cycle* — lifecycle sources of harm.
- NIST. *Artificial Intelligence Risk Management Framework (AI RMF 1.0)* — governance, mapping, measurement and management of AI risks.
- NIST. *Towards a Standard for Identifying and Managing Bias in Artificial Intelligence* (Special Publication 1270) — bias considerations across AI systems.
- UNESCO. *Recommendation on the Ethics of Artificial Intelligence* — human rights, inclusion and responsible AI principles.
- W3C. *Data on the Web Best Practices* — dataset metadata, quality and reuse.

**Next lesson:** Module 08 · Lesson 09 — Privacy, Security, Consent and Responsible Data Handling.
