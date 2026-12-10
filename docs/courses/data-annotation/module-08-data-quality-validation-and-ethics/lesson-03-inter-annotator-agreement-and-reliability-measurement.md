# Module 08 · Lesson 03: Inter-Annotator Agreement and Reliability Measurement

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 08 — Data Quality, Validation and Ethics  
**Lesson:** 03 — Inter-Annotator Agreement and Reliability Measurement  
**Estimated study time:** 3–4 hours  
**Prerequisites:** Module 08, Lessons 01–02; basic percentages, fractions and descriptive statistics.

## 1. Introduction

Imagine that three annotators independently review the same 200 customer messages. They agree on most records, but their disagreements cluster around two labels: account access and technical support. Is the dataset reliable? Are the guidelines unclear? Is one annotator applying a different interpretation? Or are the categories genuinely difficult to distinguish?

A quality programme must answer these questions with evidence rather than intuition.

**Inter-annotator agreement (IAA)** measures the extent to which two or more annotators assign the same labels or boundaries to the same items under a defined protocol. **Inter-annotator reliability** is the broader idea that annotation outcomes are reproducible across annotators, samples or conditions.

Agreement statistics help teams identify ambiguity, inconsistent instructions, difficult categories and training needs. They do not automatically prove that labels are correct. Two annotators can agree and still be wrong if they share the same misunderstanding.

**Guiding principle:** Measure agreement to understand reproducibility; use independent evidence to assess correctness.

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Explain why independent annotation and agreement measurement matter.
2. Distinguish agreement, reliability, validity, accuracy and adjudication.
3. Calculate observed percentage agreement from annotation records.
4. Build and interpret a confusion matrix and category-level agreement.
5. Calculate Cohen's kappa for two annotators and explain chance correction.
6. Explain weighted kappa, Fleiss' kappa and Krippendorff's alpha, including when each is appropriate.
7. Recognise prevalence, imbalance, missing-data and sample-size limitations.
8. Select suitable agreement approaches for text spans, audio segments, images and video.
9. Report reliability results transparently and interpret them without overstating what they prove.
10. Design a small reliability study and recommend evidence-based improvements.

## 3. The concepts behind reliability

### 3.1 Agreement

Agreement is the observed similarity between annotation decisions. If two annotators assign the same category to 90 of 100 items, their exact percentage agreement is 90%.

Agreement is intuitive, but it does not account for how often annotators might agree simply because a category is very common.

### 3.2 Reliability

Reliability concerns the reproducibility or consistency of measurement. In annotation, a reliable process should produce sufficiently similar results when qualified annotators apply the same instructions to comparable evidence.

Reliability is not a single universal property. It depends on:
- The task and unit of annotation.
- The label set and its granularity.
- The annotators and their training.
- The sample and category distribution.
- The annotation conditions and guideline version.
- The statistic used to quantify consistency.

### 3.3 Validity and accuracy

**Validity** asks whether the task and labels measure the intended concept. **Accuracy** asks whether an annotation is correct against a suitable reference or evidence standard.

A team may obtain high agreement because every annotator follows an incorrect definition. That is consistent but invalid. Conversely, a difficult task may have moderate agreement even when individual annotators are careful and competent.

Where appropriate, assess reliability alongside:
- Expert-reviewed reference labels.
- Gold-standard or benchmark items.
- Evidence-based adjudication.
- Error analysis by class and annotator.
- Checks that the taxonomy actually represents the intended construct.

### 3.4 Disagreement is diagnostic evidence

A disagreement is not automatically an annotator failure. It may indicate:
- Ambiguous definitions.
- Overlapping categories.
- Missing labels.
- Insufficient context.
- Different interpretations of evidence.
- Boundary uncertainty.
- Annotation-tool limitations.
- Inadequate training or calibration.
- A genuinely subjective task.

The objective is not to suppress disagreement. It is to understand its source and decide whether the task design, guidance, training or data needs improvement.

## 4. Design the agreement study before calculating a metric

A statistic is only meaningful when the study design is sound.

### 4.1 Define the unit of analysis

The unit must be explicit. Examples include:
- One complete document.
- One customer message.
- One sentence or token.
- One image or object instance.
- One audio utterance or word.
- One video frame, track or event.
- One model response or evaluation criterion.

Do not compare labels assigned to different units as though they were the same observation. For span tasks, define whether the unit is a token, character span, entity instance or document-level set of entities.

### 4.2 Use independent annotation

For a valid IAA study, annotators should label the same sample independently before seeing one another's decisions or the adjudicated answer.

If annotators discuss every item before submitting, the result measures group consensus rather than independent agreement. Discussion is useful during calibration, but calibration data and the final independent reliability sample should be distinguished.

A practical workflow is:

1. Select a representative sample.
2. Freeze the guideline and schema versions.
3. Assign the same records to the selected annotators.
4. Prevent access to other annotators' labels during the independent round.
5. Capture each annotation and relevant metadata.
6. Calculate the agreed metrics.
7. Inspect disagreements and category-level patterns.
8. Adjudicate where required.
9. revise guidance or training, then run a fresh independent sample.

### 4.3 Select a representative sample

A sample should reflect the conditions in which the annotation system will operate. Include common cases and meaningful difficult cases, such as rare classes, ambiguous examples, low-quality media and boundary cases.

A deliberately enriched sample can help diagnose rare categories, but its class proportions may not reflect production data. State how the sample was selected and whether results are representative of the production distribution.

### 4.4 Keep versions and conditions traceable

Record at least:
- Project, batch and sample identifiers.
- Guideline, taxonomy and schema versions.
- Annotator IDs or pseudonymous codes.
- Annotation date and tool version.
- Unit of analysis.
- Inclusion and exclusion rules.
- Missing, skipped or abstained items.
- Metric definitions and software or calculation method.

Do not expose personal annotator performance publicly or use a single metric as an unqualified ranking of workers. Use results proportionately, with context and a fair review process.

## 5. Observed percentage agreement

The simplest measure is the proportion of items on which annotators agree exactly.

For two annotators:

\[
P_o=\frac{\text{Number of exact agreements}}{\text{Number of items rated by both annotators}}
\]

As a percentage:

\[
\text{Percentage agreement}=P_o\times100
\]

### 5.1 Worked example

Two annotators independently label 100 support messages as either **billing** or **account access**.

| | Annotator B: Billing | Annotator B: Account access | Row total |
|---|---:|---:|---:|
| Annotator A: Billing | 40 | 10 | 50 |
| Annotator A: Account access | 10 | 40 | 50 |
| Column total | 50 | 50 | 100 |

The diagonal cells are agreements:

\[
P_o=\frac{40+40}{100}=0.80=80\%
\]

The annotators agree on 80 of 100 messages.

### 5.2 Strengths and limitations

Percentage agreement is:
- Easy to calculate and explain.
- Useful for operational monitoring.
- A good first diagnostic.
- Sensitive to category prevalence and marginal distributions.
- Unable, by itself, to distinguish systematic agreement from agreement expected by chance.

Always report the denominator. If 100 items were sampled but only 92 were rated by both annotators, do not silently use 100 as the denominator. Explain how the eight missing or skipped cases were handled.

## 6. Confusion matrices and category-level analysis

A confusion matrix shows how one annotator's labels correspond to another's. It helps identify which categories are confused, rather than reporting only one overall number.

Using the previous table:
- Billing agreement: 40 records.
- Account-access agreement: 40 records.
- Billing versus account-access disagreement: 20 records.

The overall agreement is 80%, but the matrix reveals that disagreements are symmetric in this example. In other datasets, one annotator may systematically overuse a particular category.

Useful diagnostic questions include:
- Which pairs of categories are most frequently confused?
- Does one annotator use a category more often than another?
- Are disagreements concentrated in rare labels?
- Do disagreements increase for low-quality or ambiguous records?
- Are errors associated with a specific guideline version or batch?

For more than two categories, calculate per-class precision-like or recall-like comparisons only when the reference role is clearly defined. When neither annotator is a gold standard, describe the analysis as a comparison between annotators, not as proof that one is correct.

## 7. Cohen's kappa: two annotators and categorical labels

**Cohen's kappa** measures agreement between two annotators while adjusting for the agreement expected from their observed category distributions.

\[
\kappa=\frac{P_o-P_e}{1-P_e}
\]

Where:
- \(P_o\) = observed proportion agreement.
- \(P_e\) = expected agreement under the model of independent assignments using the observed marginal proportions.

### 7.1 Worked calculation

Use the 100-message confusion matrix in Section 5.

Observed agreement:

\[
P_o=\frac{40+40}{100}=0.80
\]

Both annotators used each category 50 times. The expected chance agreement is:

\[
P_e=(0.5\times0.5)+(0.5\times0.5)=0.50
\]

Therefore:

\[
\kappa=\frac{0.80-0.50}{1-0.50}
=\frac{0.30}{0.50}=0.60
\]

The observed agreement is 80%, while Cohen's kappa is 0.60 after the chance correction defined by the statistic.

### 7.2 Interpreting kappa carefully

Common descriptions call values near 0 no better than the model's chance expectation, values near 1 very high agreement, and negative values less agreement than expected under that model. Published interpretation bands are sometimes used, but they are not universal quality standards.

Do not turn a conventional band into an automatic pass/fail threshold. The acceptable level depends on:
- Consequences of an incorrect label.
- Number and nature of categories.
- Task ambiguity and subjectivity.
- Prevalence and marginal distributions.
- Intended downstream use.
- Whether errors are equally costly.

Report the actual statistic, sample size, confidence interval where available, and category-level diagnostics. Explain the task context.

### 7.3 Kappa's assumptions and limitations

Cohen's kappa is generally appropriate when:
- There are two annotators.
- Both rate the same set of items.
- Each item receives one categorical label from each annotator.
- The categories are nominal, unless a weighted version is used.
- Missing ratings are handled explicitly.

Kappa can behave unexpectedly when one category is extremely common or rare. This is often called the **prevalence problem** or **kappa paradox**: raw agreement can be high while kappa is comparatively low because the expected-agreement term is also high. The reverse interpretation can also be misleading when marginals are unusual.

Never report kappa alone. Pair it with observed agreement, category frequencies, the confusion matrix and a description of the sample.

## 8. Weighted Cohen's kappa for ordinal labels

Some labels have a meaningful order. For example:

1. Poor
2. Fair
3. Good
4. Excellent

A disagreement between Good and Excellent is usually less severe than a disagreement between Poor and Excellent. Ordinary unweighted kappa treats every mismatch as equally different.

**Weighted Cohen's kappa** assigns partial credit according to a declared disagreement weight.

Two common choices are:
- **Linear weights:** disagreement penalty increases in proportion to the distance between categories.
- **Quadratic weights:** larger category distances receive a stronger penalty, increasing with squared distance.

The precise weight convention must be stated because implementations may express weights as agreement credit or disagreement penalty.

Use weighted kappa only when:
- The categories have a defensible order.
- The distance or penalty between categories is meaningful.
- The weighting scheme is chosen before interpreting results.

Do not apply ordinal weighting to nominal labels such as billing, fraud, delivery and account access. Those categories have no natural ranking.

## 9. Agreement with more than two annotators

### 9.1 Fleiss' kappa

**Fleiss' kappa** extends chance-corrected agreement to multiple annotators rating the same items into a fixed set of categories. The standard form assumes the same number of ratings per item.

For item \(i\), with \(n\) ratings and \(k\) categories, let \(n_{ij}\) be the number of annotators assigning category \(j\) to item \(i\).

The item-level agreement is:

\[
P_i=\frac{1}{n(n-1)}\left(\sum_{j=1}^{k}n_{ij}^{2}-n\right)
\]

Average this across \(N\) items:

\[
\bar P=\frac{1}{N}\sum_{i=1}^{N}P_i
\]

Let \(p_j\) be the overall proportion of all ratings assigned to category \(j\). Expected agreement is:

\[
P_e=\sum_{j=1}^{k}p_j^2
\]

Then:

\[
\kappa_F=\frac{\bar P-P_e}{1-P_e}
\]

### 9.2 Small worked example

Three annotators rate two records using labels A and B.

| Record | Ratings | Agreement calculation |
|---|---|---|
| 1 | A, A, B | \(P_1=(2^2+1^2-3)/(3\times2)=1/3\) |
| 2 | B, B, B | \(P_2=(0^2+3^2-3)/(3\times2)=1\) |

Average observed agreement:

\[
\bar P=(1/3+1)/2=2/3
\]

Across the six ratings, A appears twice and B appears four times. Thus:

\[
P_e=(2/6)^2+(4/6)^2=5/9
\]

\[
\kappa_F=\frac{2/3-5/9}{1-5/9}
=\frac{1/9}{4/9}=0.25
\]

The example is intentionally tiny and should not be treated as a stable estimate. It demonstrates the calculation, not a recommended sample size.

### 9.3 When Fleiss' kappa is not the best choice

If different items have different numbers of ratings, some annotators abstain, or the measurement level is more complex, consider a method designed for those conditions rather than forcing the data into a fixed-rater structure.

## 10. Krippendorff's alpha

**Krippendorff's alpha** is a flexible reliability coefficient that can handle multiple annotators and, under its framework, missing data and different measurement levels.

Its general form is:

\[
\alpha=1-\frac{D_o}{D_e}
\]

Where:
- \(D_o\) = observed disagreement.
- \(D_e\) = disagreement expected under the relevant chance model.

The disagreement function depends on the measurement level:
- **Nominal:** categories either match or do not match.
- **Ordinal:** disagreement reflects ordered distance.
- **Interval:** disagreement reflects numerical distance.
- **Ratio:** disagreement accounts for meaningful ratios and a true zero.

Alpha is useful when annotation coverage varies or when the task needs a measurement-level-aware disagreement function. However, it is not automatically the best statistic for every task. The analyst must select the correct distance function, define the unit and explain missing-data handling.

### 10.1 Choosing between common coefficients

| Situation | Candidate measure | Important condition |
|---|---|---|
| Two annotators, nominal labels | Cohen's kappa | Same items, one label per item |
| Two annotators, ordered labels | Weighted Cohen's kappa | Defensible order and weights |
| Multiple annotators, fixed ratings per item | Fleiss' kappa | Standard fixed-rater design |
| Multiple annotators, varying coverage or measurement levels | Krippendorff's alpha | Correct distance function and missing-data rules |
| Simple operational overview | Percentage agreement | Always disclose its limitations |

Other coefficients, including Scott's pi and Gwet's AC1/AC2, may be appropriate in particular designs or prevalence conditions. Their assumptions differ. Do not select a coefficient merely because it produces a more attractive score. Choose it because its assumptions match the data and task, then document the choice.

## 11. Prevalence, imbalance and the kappa paradox

Consider a dataset where 98% of messages are ordinary and only 2% are safety-critical. Two annotators may agree on nearly all ordinary cases. Their raw agreement can look excellent, while their ability to identify the rare critical cases remains uncertain.

This creates several risks:
- Overall agreement is dominated by the common category.
- Rare categories may have too few examples for stable conclusions.
- Expected agreement can become high because both annotators mostly select the common label.
- A single summary statistic can conceal dangerous minority-class disagreement.

A good reliability report should include:
1. Class counts and proportions.
2. Confusion matrix.
3. Overall agreement.
4. A suitable chance-corrected coefficient.
5. Per-category agreement or error analysis.
6. Performance on rare or high-consequence cases.
7. Sampling method and any deliberate oversampling.

If a rare category was intentionally oversampled for analysis, report that. Do not present the enriched sample's overall agreement as though it were the production prevalence.

## 12. Missing ratings, abstentions and uncertainty

A blank label, an explicit abstention and a missing record are not necessarily the same.

Define separate states where appropriate:
- **Unrated:** no annotation was submitted.
- **Abstained:** annotator deliberately declined to make a judgement.
- **Unclear/insufficient evidence:** evidence does not support a defensible label.
- **Not applicable:** the task does not apply to the item.
- **Technical failure:** the item could not be accessed or processed.

Do not silently convert all of these to a normal category. Doing so changes the measurement and may inflate or depress agreement.

Before calculating a metric, specify:
- Whether incomplete pairs are excluded from pairwise calculations.
- Whether abstention is an allowed label or missingness.
- Whether missingness is reported by annotator and category.
- Whether the missing-data mechanism may be systematic.
- How the sample denominator is defined.

If difficult examples are more likely to be skipped, complete-case agreement may overstate the reliability of the full task.

## 13. Agreement for spans, boundaries and structured annotations

Not every annotation task produces one category per item. Text, audio, image and video annotation often require annotators to identify boundaries, objects, events or relationships.

### 13.1 Text spans and named entities

For named entity recognition, two annotators may agree on the entity type but disagree on the exact character or token boundaries.

Example:
- Annotator A: “Nairobi County”
- Annotator B: “Nairobi”

A simple document-level category kappa cannot adequately describe this difference. Define:
- Exact span match.
- Token-level overlap.
- Intersection over Union (IoU) or another overlap measure.
- Whether entity type must also match.
- How nested or overlapping spans are treated.

Report boundary agreement separately from type agreement when both matter.

### 13.2 Audio segmentation and timestamps

For audio, annotators may identify the same word but disagree on its start and end times. Define an acceptable boundary tolerance, such as a project-specific number of milliseconds, based on the task's purpose.

Possible measures include:
- Absolute start-time deviation.
- Absolute end-time deviation.
- Proportion of boundaries within tolerance.
- Segment overlap or temporal IoU.
- Agreement on event type and speaker identity.

A tolerance must be justified and set before evaluation. Do not change it after seeing the results to make a batch pass.

### 13.3 Image and video annotations

For bounding boxes, polygons and tracked objects, agreement may be measured using:
- Intersection over Union (IoU).
- Boundary-distance measures.
- Object detection precision/recall against a reference.
- Track identity consistency.
- Temporal overlap for action or event segments.

IoU is:

\[
IoU=\frac{\text{Area of intersection}}{\text{Area of union}}
\]

An IoU threshold is a task-specific matching rule, not a universal measure of all annotation quality. Object matching, class agreement, missed objects and duplicate objects should be analysed separately.

### 13.4 Relationship and multi-label tasks

For multi-label records, annotators may select sets of labels rather than one category. Exact-set agreement is strict: every selected label must match. Other analyses can compare each label as a binary decision, or use set similarity such as Jaccard similarity.

For relationship graphs, compare nodes, edge types and endpoints according to explicit matching rules. Do not reduce a complex graph to one overall score without explaining what was compared.

**Rule:** Choose a metric that matches the structure of the annotation. A convenient statistic is not a substitute for a valid measurement design.

## 14. Sample size, uncertainty and confidence intervals

A reliability estimate from 20 items is generally less stable than one from a well-designed larger sample, but there is no single sample size that fits every project.

Sample-size planning should consider:
- Expected agreement or coefficient.
- Number and prevalence of categories.
- Desired precision of the estimate.
- Number of annotators.
- Heterogeneity and difficulty of records.
- Whether rare or high-risk classes need separate analysis.
- Cost and feasibility of double annotation.

A confidence interval communicates uncertainty around an estimate. Bootstrap methods can be useful: repeatedly resample units from the observed sample, calculate the statistic for each resample, and use the resulting distribution to estimate an interval. Resampling must respect the study structure. For example, clustered records from the same source may require cluster-aware resampling.

Do not interpret a narrow confidence interval as proof that the sample is representative. Precision and representativeness are different questions.

## 15. From measurement to improvement

A reliability result is valuable only when it leads to a reasoned action.

### 15.1 Diagnose the disagreement

Group disagreements by:
- Label pair.
- Annotator pair.
- Guideline section.
- Data source or batch.
- Evidence quality.
- Boundary or ambiguity type.
- Time period or guideline version.

### 15.2 Select the right intervention

| Observed pattern | Possible intervention |
|---|---|
| Repeated confusion between two labels | Clarify definitions and add contrastive examples |
| One annotator consistently applies a different rule | Targeted coaching and calibration |
| Disagreement concentrated in rare cases | Add representative examples and review taxonomy coverage |
| Boundary disagreement | Define boundary conventions and tolerance |
| Missing labels or abstentions cluster in one task | Review evidence quality, tool access and uncertainty rules |
| Agreement falls after a guideline update | Review change impact and recalibrate |
| High agreement but poor gold performance | Revisit the construct, evidence rules or shared misconception |

Do not assume that every disagreement should be resolved by forcing annotators to choose one label. Sometimes the correct intervention is to revise the taxonomy, allow uncertainty or improve the source data.

### 15.3 Calibration and adjudication

Calibration is a structured exercise in which annotators apply the guideline to shared examples, compare decisions and discuss reasoning. It is useful for improving shared understanding.

Adjudication is the resolution of disputed annotations by an authorised reviewer or defined process. It should record:
- Original independent decisions.
- Evidence and rule used to resolve the case.
- Final decision and rationale.
- Whether the guideline needs updating.
- Whether other records may be affected.

Preserve the original annotations. The adjudicated answer should not erase the evidence of disagreement that informed quality improvement.

### 15.4 Repeat measurement after changes

If the team changes definitions, labels, training or tools, run another independent reliability sample. Reusing the same discussed examples can produce artificially optimistic results through familiarity.

Compare results only when the study design, sampling and metric remain sufficiently comparable. Document any changes.

## 16. Reporting an IAA study

A concise but defensible report should contain:

| Report field | What to disclose |
|---|---|
| Objective | What reliability question was being assessed |
| Task and unit | Label type and unit of analysis |
| Sample | Number of items, source, selection method and date |
| Annotators | Number of annotators and relevant training context |
| Protocol | Independent or collaborative; guideline and schema versions |
| Missingness | Unrated, abstained and excluded counts |
| Distribution | Category counts and prevalence |
| Metrics | Exact statistic, formula or implementation, and weighting |
| Results | Point estimate, confidence interval if available, and raw agreement |
| Diagnostics | Confusion matrix and important category-level patterns |
| Limitations | Sample, prevalence, subjectivity and design constraints |
| Actions | Guideline, training, taxonomy or data improvements |

### 16.1 Example report

> **Task:** Two-class intent annotation for customer-support messages.  
> **Unit:** One message.  
> **Sample:** 100 synthetic messages, independently rated by two annotators.  
> **Categories:** Billing and account access, 50 records per category in each annotator's marginal distribution.  
> **Observed agreement:** 80/100 = 80%.  
> **Cohen's kappa:** 0.60.  
> **Missing ratings:** None.  
> **Interpretation:** The annotators show meaningful but imperfect agreement. Twenty disagreements require category-level review. The result is not proof of label correctness; the next step is to inspect confusion cases against the guideline and an independent evidence standard.  
> **Limitations:** Small illustrative sample; no confidence interval; balanced synthetic category distribution; results should not be generalised to production without a representative study.

This example demonstrates transparent reporting. It does not establish a universal acceptance threshold.

## 17. Practical labs

Use synthetic records only. Keep the independent decisions separate until the exercise asks you to compare them.

### Lab 1 — Calculate observed agreement

Two annotators classify 20 synthetic records.

| Record group | Count | Annotator A | Annotator B |
|---|---:|---|---|
| Group 1 | 8 | Billing | Billing |
| Group 2 | 3 | Billing | Account access |
| Group 3 | 2 | Account access | Billing |
| Group 4 | 7 | Account access | Account access |

Tasks:
1. Identify the agreement cells.
2. Calculate the number of exact agreements.
3. Calculate observed percentage agreement.
4. State the number and proportion of disagreements.
5. Explain why this percentage alone does not prove validity.

**Expected result:** 15 agreements out of 20, or 75%.

### Lab 2 — Calculate Cohen's kappa

Use the 100-record confusion matrix in Section 5.

Tasks:
1. Calculate each annotator's marginal category proportions.
2. Calculate expected agreement \(P_e\).
3. Calculate observed agreement \(P_o\).
4. Calculate Cohen's kappa.
5. Explain the difference between 80% observed agreement and a kappa of 0.60.

**Expected result:** \(P_o=0.80\), \(P_e=0.50\), \(\kappa=0.60\).

### Lab 3 — Explore multi-annotator agreement

Use the two-record, three-annotator table in Section 9.

Tasks:
1. Calculate item-level agreement for each record.
2. Calculate average observed agreement.
3. Calculate category proportions across all ratings.
4. Calculate expected agreement.
5. Calculate Fleiss' kappa.
6. Explain why the tiny sample is unsuitable for a production decision.

**Expected result:** \(\bar P=2/3\), \(P_e=5/9\), \(\kappa_F=0.25\).

### Lab 4 — Select a metric for the task

Choose a suitable agreement approach for each scenario and justify the choice.

1. Two annotators assign one of four unrelated intent labels to each message.
2. Two reviewers rate response quality from 1 to 5.
3. Five annotators rate the same image set, with exactly five ratings per image.
4. A team of varying size annotates the same records, with some missing ratings.
5. Two annotators mark named-entity spans and entity types.
6. Two annotators draw bounding boxes around vehicles in images.

For scenarios 5 and 6, explain why a simple categorical kappa is insufficient on its own.

### Lab 5 — Diagnose a prevalence problem

A dataset contains 990 ordinary messages and 10 safety-critical messages. Annotators agree on 985 ordinary messages but identify the 10 safety-critical messages differently.

Tasks:
1. Explain why overall agreement can look high.
2. Explain why rare-class performance needs separate attention.
3. Recommend the information that should accompany a single agreement coefficient.
4. Propose a sampling strategy for a diagnostic reliability study.
5. Explain why the enriched diagnostic sample must not be confused with production prevalence.

### Lab 6 — Write a reliability report and action plan

Create a one-page report for a fictional annotation batch.

Include:
- Task and unit.
- Sample selection and size.
- Annotator count and independent protocol.
- Guideline version.
- Raw agreement and an appropriate coefficient.
- Class distribution and confusion matrix.
- Missingness and limitations.
- At least three evidence-based improvement actions.
- A plan for a fresh reliability check after changes.

## 18. Knowledge check

Answer these questions before reviewing the key.

1. What does inter-annotator agreement measure?
2. Why is agreement not the same as validity?
3. What is the formula for observed percentage agreement?
4. What information does a confusion matrix add?
5. What does Cohen's kappa adjust for?
6. In the 100-record example, what are \(P_o\), \(P_e\) and \(\kappa\)?
7. When is weighted kappa appropriate?
8. What is an important design condition for standard Fleiss' kappa?
9. What makes Krippendorff's alpha useful in some multi-annotator settings?
10. What is the prevalence problem?
11. Why should abstentions and missing ratings be distinguished?
12. Why is simple nominal kappa insufficient for exact text-span or bounding-box agreement?
13. What does a confidence interval communicate?
14. Why should independent annotations be preserved after adjudication?
15. What should a team do after changing its guideline?

### Answer key with explanations

1. **It measures the extent to which annotators make matching decisions on the same units.** It describes reproducibility of decisions under a defined protocol.
2. **Annotators can agree and still be wrong.** Shared misunderstanding or invalid label definitions can produce consistent but incorrect annotations.
3. **Agreements divided by items rated by both annotators.** Multiply by 100 to express it as a percentage.
4. **It reveals which categories are confused and how annotators use the label set.** Overall agreement hides the pattern of disagreements.
5. **It adjusts observed agreement using expected agreement based on the annotators' marginal category distributions.** This is a model-based correction, not a guarantee of truth.
6. **\(P_o=0.80\), \(P_e=0.50\), and \(\kappa=0.60\).** Substitute into \((P_o-P_e)/(1-P_e)\).
7. **When two annotators rate ordered categories and the distance between categories has a defensible meaning.** The weighting scheme must be declared.
8. **The standard design assumes a fixed number of ratings per item and a common category set.** If coverage varies, consider a method suited to missing or variable ratings.
9. **It supports multiple annotators, missing data under its framework, and different measurement levels through suitable disagreement functions.** The analyst must still define the unit and distance function correctly.
10. **A highly prevalent category can dominate raw agreement and affect chance-corrected statistics.** Rare categories may remain poorly understood even when overall agreement looks strong.
11. **An abstention is a deliberate decision; missingness means no rating was recorded.** Treating both as ordinary labels or silently dropping them can distort results.
12. **Those tasks involve boundaries, geometry or structured sets, not one categorical decision per item.** Use task-specific overlap, boundary or matching measures alongside class agreement.
13. **It communicates the uncertainty or precision of an estimate under the method's assumptions.** It does not prove that a sample is representative.
14. **They provide evidence about the original disagreement and support process improvement.** Overwriting them hides reliability problems.
15. **Document the change, recalibrate, then measure again on a fresh independent sample.** This checks whether the intervention improved reproducibility.

## 19. Common mistakes to avoid

- Reporting percentage agreement as the only reliability measure.
- Treating kappa as a direct measure of correctness.
- Selecting a metric after seeing which one gives the preferred score.
- Applying ordinal weights to nominal categories.
- Using a fixed-rater statistic when the study has variable ratings without checking its assumptions.
- Ignoring rare categories and class imbalance.
- Treating missing, abstained and not-applicable records as interchangeable.
- Comparing results from different guideline versions without disclosure.
- Using a tiny convenience sample to make broad claims.
- Treating an arbitrary kappa band as a universal pass mark.
- Hiding disagreement after adjudication.
- Assuming every disagreement is an annotator performance problem.

## 20. Professional checklist

Before reporting reliability, confirm:

- [ ] The task, unit of analysis and label set are defined.
- [ ] Annotators rated the same eligible items independently.
- [ ] The sample selection method and size are documented.
- [ ] Guideline, schema and tool versions are recorded.
- [ ] Missing, abstained and excluded records are accounted for.
- [ ] Category frequencies and a confusion matrix are available.
- [ ] The selected statistic matches the number of annotators and measurement level.
- [ ] The statistic's assumptions and limitations are stated.
- [ ] Raw agreement accompanies chance-corrected results where appropriate.
- [ ] Rare and high-consequence categories are examined.
- [ ] Uncertainty and sample limitations are communicated.
- [ ] Disagreements are investigated and adjudication is traceable.
- [ ] Improvement actions are followed by a fresh independent check.

## 21. Completion criteria

You have completed this lesson when you can:

1. Explain the difference between agreement, reliability, validity and accuracy.
2. Calculate percentage agreement and Cohen's kappa correctly.
3. Explain the purpose and design conditions of weighted kappa, Fleiss' kappa and Krippendorff's alpha.
4. Recognise prevalence and missing-data risks.
5. Select task-appropriate approaches for categorical labels, spans, timestamps and bounding boxes.
6. Produce a transparent reliability report with limitations and improvement actions.

## 22. Further reading

- Cohen, J. (1960). A coefficient of agreement for nominal scales. *Educational and Psychological Measurement*, 20(1), 37–46.
- Fleiss, J. L. (1971). Measuring nominal scale agreement among many raters. *Psychological Bulletin*, 76(5), 378–382.
- Krippendorff, K. (2018). *Content Analysis: An Introduction to Its Methodology* (4th ed.). SAGE.
- Artstein, R., & Poesio, M. (2008). Inter-coder agreement for computational linguistics. *Computational Linguistics*, 34(4), 555–596.
- McHugh, M. L. (2012). Interrater reliability: the kappa statistic. *Biochemia Medica*, 22(3), 276–282.

**Next lesson:** Module 08 · Lesson 04 — Quality Assurance, Quality Control and Review Workflows.
