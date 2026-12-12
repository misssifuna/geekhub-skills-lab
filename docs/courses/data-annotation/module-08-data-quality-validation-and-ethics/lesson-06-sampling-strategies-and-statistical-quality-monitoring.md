# Module 08 · Lesson 06: Sampling Strategies and Statistical Quality Monitoring

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 08 — Data Quality, Validation and Ethics  
**Lesson:** 06 — Sampling Strategies and Statistical Quality Monitoring  
**Estimated study time:** 3–4 hours  
**Prerequisites:** Module 08, Lessons 01–05.

## 1. Introduction

A quality team may be responsible for thousands—or millions—of annotations. Reviewing every record can be expensive, slow and sometimes unnecessary. Yet inspecting too little work, or selecting records carelessly, can create a false sense of confidence.

Sampling provides a disciplined way to inspect part of a dataset and use the evidence to understand the larger population. Statistical quality monitoring extends this idea over time: it helps teams detect changes, identify unusual patterns and decide when an operation needs investigation or intervention.

The goal is not to inspect fewer records at any cost. The goal is to make review effort informative, representative, risk-aware and proportionate to the consequences of error.

This lesson connects five practices:

- **Sampling design:** deciding which units to inspect and how to select them.
- **Sample-size planning:** deciding how many units are needed for a useful estimate or decision.
- **Acceptance sampling:** deciding whether a batch meets a predefined acceptance rule.
- **Statistical process monitoring:** watching quality measures over time for meaningful changes.
- **Corrective response:** investigating signals and verifying that interventions work.

**Guiding principle:** A sample can support a conclusion about a population only when the selection method, measurement process, assumptions and limitations are understood.

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Explain population, sampling frame, sampling unit, sample and parameter.
2. Distinguish probability sampling from non-probability sampling.
3. Select a sampling strategy that fits an annotation task and its risk profile.
4. Identify selection bias, coverage gaps and dependence between observations.
5. Calculate a basic sample size for estimating a proportion.
6. Explain confidence levels, margins of error and finite population correction.
7. Interpret sample defect rates without overclaiming certainty.
8. Distinguish process monitoring from batch acceptance decisions.
9. Explain how control charts and run charts support quality monitoring.
10. Design a practical sampling and monitoring plan with escalation rules.

## 3. Sampling fundamentals

### 3.1 Population

The **population** is the complete set of units about which the team wants to make a statement.

Examples:
- All annotations in a completed batch.
- All audio segments submitted by a production team during a week.
- All image records processed using a particular tool version.
- All LLM evaluations produced under a specific rubric version.

Be precise about the population. “All annotations” may be too broad if the actual review concerns one batch, language, task type or production period.

### 3.2 Sampling frame

The **sampling frame** is the operational list or system from which sample units are selected.

Examples:
- A complete export of record IDs.
- A database query for all records submitted in a defined period.
- A platform queue containing all completed annotations awaiting review.

A sample can be random relative to its frame and still be biased if the frame excludes relevant records. For example, an export that omits failed uploads cannot represent all submitted work.

### 3.3 Sampling unit

The **sampling unit** is the entity selected for inspection.

It may be:
- A complete record.
- An image.
- A video clip.
- An audio segment.
- A token or entity span.
- A bounding box.
- An annotator-batch combination.
- A group of related records.

The unit matters because the same sample size can represent very different amounts of information. Inspecting 100 frames from one video is not necessarily equivalent to inspecting 100 independent videos.

### 3.4 Sample and population parameter

A **sample** is the subset actually inspected.

A **population parameter** describes the full population, such as its true record-level defect rate. A **sample statistic** is calculated from the inspected units and used to estimate or assess that parameter.

Suppose 30 of 200 randomly selected records contain at least one confirmed defect:

\[
\hat{p}=\frac{30}{200}=0.15=15\%
\]

The 15% is the observed sample defect rate. It is an estimate of the population rate, not proof that exactly 15% of all records are defective.

### 3.5 Define what counts as a defect

Before sampling, define:
- The quality dimension being assessed.
- The unit of analysis.
- What qualifies as a confirmed defect.
- Whether multiple defects in one record count once or several times.
- Severity categories.
- The review method and adjudication route.
- The applicable guideline and schema version.

If reviewers use inconsistent definitions, a larger sample will not repair the measurement problem.

## 4. Probability and non-probability sampling

### 4.1 Probability sampling

In probability sampling, units are selected using a known random mechanism. Each eligible unit has a known, non-zero chance of selection.

This supports statistical inference when the sampling design and assumptions are respected.

Common methods:

| Method | How it works | Useful when |
|---|---|---|
| Simple random | Select units randomly from the complete frame | The population is reasonably homogeneous and a complete frame exists |
| Systematic | Select every kth unit after a random start | Records are ordered and periodic patterns are not aligned with the selection interval |
| Stratified | Divide population into groups, then sample within each group | Important subgroups must be represented |
| Cluster | Randomly select groups, then inspect units within selected groups | Work is naturally grouped or operational access is organised by clusters |
| Multistage | Select groups first, then units within them | Large, geographically or operationally distributed populations |

### 4.2 Simple random sampling

Every eligible unit has an equal selection probability.

Example:
- The batch contains 5,000 record IDs.
- A reproducible random selection process chooses 250 distinct IDs.
- Reviewers inspect those records using the same quality rubric.

Strengths:
- Easy to explain.
- Supports familiar statistical estimates.
- Reduces deliberate selection bias.

Limitations:
- Small or rare categories may be missed.
- A complete, accurate sampling frame is required.
- Random samples may be operationally inconvenient.

### 4.3 Systematic sampling

Select every kth unit after a random start.

If a population contains 2,000 records and the target sample is 200:

\[
k=\frac{N}{n}=\frac{2000}{200}=10
\]

Choose a random starting position from 1 to 10, then inspect every tenth record.

**Important caution:** If the record order contains a repeating pattern that aligns with the interval, systematic sampling can over- or under-represent particular units. Check the ordering before using it.

### 4.4 Stratified sampling

Divide the population into meaningful groups called **strata**, then sample from each group.

Possible strata in annotation operations:
- Language.
- Modality.
- Label category.
- Batch.
- Annotator.
- Source type.
- Risk tier.
- Tool version.

Example: A dataset has 1,000 records:
- 700 English records.
- 200 Swahili records.
- 100 French records.

A proportional sample of 100 would contain 70, 20 and 10 records respectively.

Stratification helps ensure that smaller but important groups are represented. If a team deliberately oversamples a rare or high-risk stratum, it should not treat the unweighted combined sample rate as the population rate.

### 4.5 Cluster sampling

A cluster is a naturally occurring group, such as a batch, project, session, annotator shift or source collection.

A team might randomly select 10 production batches and inspect records within those batches.

Cluster sampling can reduce operational cost, but records in the same cluster may be more alike than records from different clusters. This dependence can reduce the effective amount of independent information in the sample.

Do not calculate uncertainty as if all observations were independent when the design is clustered.

### 4.6 Multistage sampling

Multistage sampling combines selection stages.

Example:
1. Randomly select production days.
2. Select batches within each day.
3. Select records within each batch.
4. Inspect required annotation fields within each record.

Record the selection process at every stage. The probability of selecting a unit depends on the combined selection probabilities.

### 4.7 Non-probability sampling

Non-probability methods do not give every unit a known selection probability.

Examples:
- Convenience sampling: inspect whichever records are easiest to access.
- Purposive sampling: deliberately select difficult or unusual examples.
- Quota sampling: select a target number from each category without random selection.
- Expert-selected cases: reviewers choose examples based on experience.

These methods can be valuable for exploration, training and targeted risk investigation. However, they generally do not support ordinary population-level confidence statements because selection probabilities are unknown.

**Practical distinction:** A targeted sample of difficult cases can reveal failure modes. It should not be presented as an unbiased estimate of the overall defect rate.

## 5. Choosing a sampling strategy

Select a method based on the decision the sample must support.

| Operational question | Suitable approach to consider |
|---|---|
| What is the overall defect rate in a completed batch? | Probability sample from a complete frame |
| Are all languages represented in review? | Stratified probability sample |
| Is a rare safety category failing? | Targeted risk sample plus a separately reported probability sample |
| Are outputs changing between production shifts? | Time-based or stratified sampling |
| Is a tool update associated with defects? | Compare probability samples before and after the change |
| Which edge cases should be added to training? | Purposive sample of difficult cases |
| Is a batch acceptable under a defined rule? | Preplanned acceptance sampling design |

No single method is best for every question. A project may operate two parallel streams:
1. A representative probability sample for estimating quality.
2. A targeted sample for discovering rare, severe or unusual failure modes.

Keep their results separate in reporting.

## 6. Bias, coverage and dependence

### 6.1 Selection bias

Selection bias occurs when the selection process makes some units more or less likely to be included in a way that distorts the result.

Examples:
- Reviewers inspect only records that look easy.
- A platform export omits rejected or failed submissions.
- Only daytime shifts are sampled.
- Reviewers select records from the first page of a queue.
- High-confidence annotations are preferentially inspected.

### 6.2 Coverage error

Coverage error occurs when the sampling frame does not adequately cover the intended population.

A random sample from an incomplete frame is still incomplete. Confirm that the frame includes the relevant records, categories, periods and production channels.

### 6.3 Non-response and unavailable units

Selected records may be missing, corrupted, inaccessible or ineligible. Record the reason and follow a predeclared replacement or exception rule.

Do not quietly replace every difficult-to-review record with an easier one. That can systematically remove the very cases most likely to contain quality problems.

### 6.4 Measurement bias

The review process itself can introduce bias:
- Reviewers interpret the rubric differently.
- Reviewers know the annotator's identity and are influenced by reputation.
- Reviewers see prior labels before independently assessing the item.
- The review tool hides important context.
- Adjudication outcomes are inconsistently applied.

Calibrate reviewers and use a consistent measurement protocol.

### 6.5 Dependence between observations

Records may be related because they share:
- An annotator.
- A source document or recording.
- A video sequence.
- A batch or shift.
- A template or tool version.
- A repeated event or near-duplicate item.

If many sampled units are closely related, the sample may contain less independent information than its raw size suggests. Consider stratification, cluster-aware analysis or sampling across more independent groups.

## 7. Sample-size planning

Sample size depends on the question, expected variation, acceptable uncertainty, population size, design and risk.

### 7.1 Estimating a proportion

For a simple random sample from a large population, a common planning formula for estimating a proportion is:

\[
n_0=\frac{z^2p(1-p)}{E^2}
\]

Where:
- \(n_0\) = initial sample size.
- \(z\) = normal critical value for the chosen confidence level.
- \(p\) = anticipated proportion.
- \(E\) = desired margin of error expressed as a proportion.

Common approximate z-values:
- 90% confidence: 1.645.
- 95% confidence: 1.96.
- 99% confidence: 2.576.

If the true proportion is unknown, \(p=0.5\) is often used for conservative planning because it produces the largest value of \(p(1-p)\).

### 7.2 Worked example: large population

A team wants to estimate a record-level defect rate with:
- 95% confidence.
- ±5 percentage-point margin of error.
- No reliable prior estimate.

Use \(z=1.96\), \(p=0.5\), and \(E=0.05\):

\[
n_0=\frac{1.96^2(0.5)(0.5)}{0.05^2}
\]

\[
n_0=\frac{3.8416(0.25)}{0.0025}=384.16
\]

Round up to 385 records.

This is a planning estimate for a large population under a simple random sampling model. It is not a universal mandatory sample size.

### 7.3 Finite population correction

When the population is not large relative to the sample, the required sample can be adjusted:

\[
n=\frac{n_0}{1+\frac{n_0-1}{N}}
\]

Where:
- \(n\) = adjusted sample size.
- \(n_0\) = initial sample size.
- \(N\) = population size.

Suppose the population contains 1,000 records and \(n_0=384.16\):

\[
n=\frac{384.16}{1+\frac{383.16}{1000}}\approx277.8
\]

Round up to 278 records.

The correction assumes a probability sample without replacement from a defined finite population. It does not fix selection bias or a poor measurement process.

### 7.4 Sample size for a different expected rate

If a team expects a defect rate around 10% and wants ±3 percentage points at 95% confidence:

\[
n_0=\frac{1.96^2(0.10)(0.90)}{0.03^2}
\]

\[
n_0=\frac{3.8416(0.09)}{0.0009}=384.16
\]

Again, round up to 385 before any finite population adjustment.

A lower expected proportion does not automatically mean a tiny sample will be sufficient. The desired margin of error matters.

### 7.5 What sample-size formulas do not guarantee

A calculated sample size does not guarantee:
- That rare defects will be found.
- That every stratum will be represented.
- That reviewers classify defects correctly.
- That the sampling frame is complete.
- That clustered records are independent.
- That the chosen confidence interval is valid under every design.
- That the sample is suitable for acceptance sampling.

Use the formula that matches the decision and sampling design.

## 8. Confidence intervals and uncertainty

A sample statistic is an estimate. A confidence interval communicates sampling uncertainty under a specified statistical model.

### 8.1 Approximate confidence interval

For a simple random sample, a basic normal approximation for a proportion is:

\[
\hat{p}\pm z\sqrt{\frac{\hat{p}(1-\hat{p})}{n}}
\]

This approximation can perform poorly with small samples or proportions near 0 or 1. In those situations, a Wilson interval or an exact binomial interval is often preferable.

### 8.2 Worked example

Suppose 30 of 200 randomly selected records contain a confirmed defect:

\[
\hat{p}=0.15
\]

The standard error under the simple binomial approximation is:

\[
SE=\sqrt{\frac{0.15(0.85)}{200}}\approx0.0252
\]

A basic 95% normal interval is:

\[
0.15\pm1.96(0.0252)
\]

\[
0.15\pm0.0494
\]

Approximately 10.1% to 19.9%.

This is an illustrative approximate interval. A Wilson interval may be preferable for formal reporting, and a finite population or complex sampling design may require a different calculation.

### 8.3 Interpret confidence correctly

A 95% confidence procedure has a long-run coverage interpretation: if the same sampling process were repeated many times under its assumptions, about 95% of the intervals constructed by that procedure would contain the fixed population parameter.

It does not mean:
- There is a 95% probability that this particular interval contains the parameter in the frequentist interpretation.
- 95% of records are correct.
- The review process itself is 95% accurate.
- The sample is representative merely because an interval was calculated.

### 8.4 Margin of error

The margin of error describes the range around an estimate under the selected confidence procedure. Smaller margins generally require larger samples.

Reducing the margin of error from ±5 percentage points to ±2.5 percentage points usually requires roughly four times as many observations under the same large-population assumptions, because sample size varies approximately with \(1/E^2\).

## 9. Rare defects and zero observed errors

A small sample may fail to detect a rare but serious defect.

### 9.1 Probability of detecting at least one defect

If each sampled unit independently has defect probability \(p\), the probability of observing at least one defect in \(n\) units is:

\[
P(\text{at least one})=1-(1-p)^n
\]

For a defect rate of 1% and a sample of 100 independent units:

\[
P=1-(0.99)^{100}\approx0.634
\]

So the chance of finding at least one defect is about 63.4%, under the stated assumptions.

A sample of 100 therefore has a meaningful chance of missing a defect that occurs in 1% of units.

### 9.2 The rule of three

When zero defects are observed in \(n\) independent trials, a rough upper 95% bound for the underlying defect proportion is:

\[
p_{\text{upper}}\approx\frac{3}{n}
\]

If zero defects are found in 100 independent records, the approximate upper bound is 3%.

This does not prove that the population has no defects. The rule is an approximation and assumes an appropriate independent sampling model.

### 9.3 Risk-based review for rare, severe defects

For privacy, safety, security or other high-consequence errors:
- Use targeted checks in addition to representative sampling.
- Consider mandatory review of critical fields or events.
- Define zero-tolerance or escalation rules where appropriate.
- Review the process controls that prevent the defect.
- Do not rely on a small random sample to establish absence of a rare event.

A zero-tolerance rule is an operational policy, not a claim that a sample can prove zero risk.

## 10. Stratified estimates and weighting

If the sample deliberately oversamples some groups, the raw combined sample rate may not represent the population.

Suppose a population has:
- 900 records in Group A.
- 100 records in Group B.

The team samples:
- 90 records from Group A.
- 50 records from Group B.

Assume the observed defect rates are:
- Group A: 5%.
- Group B: 20%.

The unweighted sample rate is:

\[
\frac{90(0.05)+50(0.20)}{140}
=\frac{14.5}{140}\approx10.36\%
\]

But the population-weighted estimate is:

\[
\hat{p}_{weighted}=0.9(0.05)+0.1(0.20)=0.065=6.5\%
\]

The raw sample overrepresents Group B, so its unweighted rate is higher than the population-weighted estimate.

For a stratified design:

\[
\hat{p}_{weighted}=\sum_{h=1}^{H}W_h\hat{p}_h
\]

Where:
- \(H\) = number of strata.
- \(W_h\) = proportion of the population in stratum \(h\).
- \(\hat{p}_h\) = estimated defect rate in stratum \(h\).

Use the correct population weights and a variance method appropriate to the design. Report stratum-level results as well as the overall estimate.

## 11. Acceptance sampling

Acceptance sampling is a decision method for deciding whether to accept, reject, hold or further inspect a batch based on a sample and a predefined plan.

It is different from estimating the overall defect rate and different from monitoring a process over time.

### 11.1 Define the plan before inspection

An acceptance plan may specify:
- Batch definition and size.
- Sampling method.
- Sample size.
- Defect definition and severity.
- Acceptance number.
- Rejection number.
- Treatment of critical defects.
- Retest or escalation procedure.
- Disposition of rejected or held batches.

For a simple single-sampling plan:
- Inspect \(n\) units.
- Count confirmed defective units \(d\).
- Accept if \(d\leq c\).
- Reject or hold if \(d>c\).

Here \(c\) is the acceptance number.

### 11.2 Synthetic example

A project defines a simple plan:
- Sample size \(n=80\).
- Acceptance number \(c=2\).
- Accept the batch if no more than two sampled records are defective.
- Hold and investigate if three or more are defective.

If 1 defective record is found, the batch meets this plan's acceptance rule. If 4 are found, the batch does not.

This does not mean that an accepted batch contains no more than two defects in total. It means the observed sample met the predefined rule.

### 11.3 Operating characteristic

An acceptance plan has a probability of accepting a batch at different underlying quality levels. This is often described by an operating characteristic (OC) curve.

A plan should consider:
- **Producer's risk:** risk of rejecting a batch whose quality is considered acceptable.
- **Consumer's risk:** risk of accepting a batch whose quality is considered unacceptable.
- The quality levels the plan is intended to distinguish.
- The consequences of false acceptance and false rejection.

For formal acceptance sampling, select a recognised plan and document its assumptions. Do not invent an acceptance number after seeing the sample results.

### 11.4 Critical defects

A project may require immediate rejection, containment or escalation if a critical defect is observed, regardless of the ordinary acceptance number. This rule must be specified in advance and linked to the project's risk and governance requirements.

## 12. Statistical quality monitoring over time

Sampling asks what a selected set of work tells us. Statistical process monitoring asks whether the process is behaving consistently over time.

A process may have an acceptable average defect rate but still experience sudden deterioration. Conversely, ordinary variation can produce temporary increases that do not indicate a true process change.

### 12.1 Run charts

A run chart plots a measure in time order.

Examples:
- Daily record-level defect rate.
- Weekly first-pass acceptance rate.
- Number of adjudications per batch.
- Median review turnaround time.

Run charts help identify shifts, trends, cycles and unusual patterns. They are useful starting points but do not automatically distinguish common-cause from special-cause variation.

### 12.2 Control charts

A control chart adds statistically derived control limits to a time-ordered process measure.

It typically includes:
- A centre line representing the process average.
- An upper control limit (UCL).
- A lower control limit (LCL).
- Observations plotted in time order.

Control limits describe expected process variation under a model. They are not the same as customer specifications, project acceptance thresholds or legal limits.

A process can be statistically stable and still fail a required quality target. It can also meet the target average while showing unstable variation.

### 12.3 Choose a chart that matches the data

| Chart | Typical use | Data structure |
|---|---|---|
| p-chart | Proportion of defective units | Sample sizes may vary |
| np-chart | Number of defective units | Constant sample size |
| c-chart | Count of defects per constant inspection unit | Constant opportunity or area |
| u-chart | Defects per unit | Sample size or opportunity may vary |
| Individual/moving-range chart | Continuous measure with one observation per time point | Individual measurements |

Chart selection matters. A chart designed for counts of defects should not be used without thought for a proportion of defective records.

### 12.4 p-chart concept

A p-chart monitors the proportion of defective units in each sample.

If the process average is \(\bar{p}\) and each sample has size \(n_i\), approximate three-sigma limits are:

\[
UCL_i=\bar{p}+3\sqrt{\frac{\bar{p}(1-\bar{p})}{n_i}}
\]

\[
LCL_i=\bar{p}-3\sqrt{\frac{\bar{p}(1-\bar{p})}{n_i}}
\]

The lower limit cannot be below zero and the upper limit cannot exceed one.

For varying sample sizes, limits may vary by sample. More advanced methods may be needed when observations are dependent, rare-event rates are very low or the data do not fit the model.

### 12.5 Signals and investigation

Possible signals include:
- A point beyond a control limit.
- A sustained run on one side of the centre line.
- A persistent upward or downward trend.
- A repeating cycle.
- A sudden shift after a tool, guideline or staffing change.

Use the project's chosen signal rules consistently. Do not adjust limits simply to make an unusual point disappear. Investigate first and document any justified recalculation after a genuine process change.

## 13. A worked quality-monitoring example

A synthetic annotation team samples 100 records from each of eight consecutive batches. The observed defective-record counts are:

| Batch | Defective records | Sample size | Defect rate |
|---|---:|---:|---:|
| 1 | 5 | 100 | 5% |
| 2 | 6 | 100 | 6% |
| 3 | 4 | 100 | 4% |
| 4 | 5 | 100 | 5% |
| 5 | 6 | 100 | 6% |
| 6 | 5 | 100 | 5% |
| 7 | 14 | 100 | 14% |
| 8 | 15 | 100 | 15% |

The overall observed defect proportion is:

\[
\bar{p}=\frac{5+6+4+5+6+5+14+15}{800}
=\frac{60}{800}=0.075
\]

The pooled rate is 7.5%. However, the later batches show a marked increase compared with the earlier batches.

The correct operational response is not to declare a root cause from the chart alone. Investigate changes around the later batches:
- New annotators or shifts?
- A guideline revision?
- A new tool or export version?
- A change in source difficulty?
- A new language or category mix?
- A change in review or defect classification?

The signal identifies a question to investigate; it does not prove the explanation.

## 14. Designing a statistical quality monitoring plan

A practical plan should define the following.

### 14.1 Quality objective

State what the monitoring system is meant to protect:
- Record-level correctness.
- Critical-field validity.
- Safety and privacy compliance.
- Boundary accuracy.
- First-pass acceptance.
- Timeliness or completeness.

Do not combine unrelated quality dimensions into one measure without a justified model.

### 14.2 Population and sampling frame

Define:
- The production population.
- Inclusion and exclusion rules.
- The source of the sampling frame.
- How missing or inaccessible records are handled.
- How frame completeness is checked.

### 14.3 Sampling design

Specify:
- Probability or non-probability method.
- Sampling unit.
- Strata or clusters, if any.
- Randomisation method and reproducibility.
- Sample size and rationale.
- Sampling frequency.
- Oversampling and weighting rules.
- Separate targeted-risk checks.

### 14.4 Measurement protocol

Define:
- Reviewer qualifications.
- Quality rubric.
- Defect taxonomy.
- Guideline version.
- Independent review and adjudication procedure.
- Data capture and audit trail.
- Reviewer calibration.

### 14.5 Thresholds and response rules

Define in advance:
- Target quality level.
- Acceptance criteria.
- Critical defect response.
- Control-chart signal rules.
- Escalation owner.
- Containment and release authority.
- Re-review requirements.

A threshold is a decision rule. A control limit is a statistical description of process behaviour. Do not use them interchangeably.

### 14.6 Reporting and governance

Report:
- Population and period covered.
- Sampling method and frame.
- Sample size and unit.
- Observed statistics and uncertainty.
- Stratum-level results where relevant.
- Missing or excluded units.
- Critical defects and actions.
- Limitations and assumptions.
- Guideline and tool versions.

## 15. Common sampling and monitoring mistakes

- Treating a convenience sample as representative of the population.
- Selecting only easy or high-confidence records.
- Ignoring incomplete sampling frames.
- Using a sample size formula without defining the decision.
- Assuming a larger sample fixes biased selection.
- Treating every sampled record as independent when records are clustered.
- Combining oversampled strata without appropriate weights.
- Interpreting a confidence interval as a guarantee about the sample.
- Treating zero observed defects as proof of zero risk.
- Using a small random sample to rule out rare critical defects.
- Changing acceptance criteria after seeing the results.
- Confusing acceptance sampling with process control.
- Treating control limits as specification limits.
- Reacting to every fluctuation as proof of a process failure.
- Ignoring real signals because the overall average looks acceptable.
- Failing to investigate changes in task mix, guideline or tools.
- Reporting a defect rate without defining its numerator and denominator.

## 16. Practical labs

Use synthetic records and fictional projects only.

### Lab 1 — Choose the sampling design

For each scenario, recommend a sampling strategy and explain its strengths and limitations.

1. A completed batch contains 20,000 English text records, and the team wants to estimate the overall record-level defect rate.
2. A dataset contains 12 languages, but three languages account for fewer than 2% of records each.
3. A safety-critical label occurs rarely, and every occurrence has potentially serious consequences.
4. A team wants to investigate whether a new annotation interface introduced errors.
5. Reviewers want examples of difficult boundary cases to improve training materials.

Identify which scenarios call for probability sampling, targeted review or both.

### Lab 2 — Calculate a sample size

A team wants to estimate a proportion with:
- 95% confidence.
- ±5 percentage-point margin of error.
- No prior estimate of the proportion.

Calculate the initial sample size using \(p=0.5\), then apply finite population correction for a population of 1,000 records.

**Expected results:** Initial size approximately 384.16, rounded up to 385. Finite population correction gives approximately 277.8, rounded up to 278.

Explain why this is a planning estimate rather than a universal sample-size rule.

### Lab 3 — Interpret a sample result

A simple random sample of 200 records contains 30 records with at least one confirmed defect.

Calculate:
1. Observed defect rate.
2. Observed non-defective record count.
3. Approximate standard error using the basic binomial formula.
4. Approximate 95% normal confidence interval.

**Expected results:** Defect rate = 15%; 170 records have no confirmed defect; standard error ≈ 0.0252; approximate interval ≈ 10.1%–19.9%.

State at least two assumptions or limitations.

### Lab 4 — Understand oversampling and weights

A population consists of 900 Group A records and 100 Group B records. A sample includes 90 from Group A and 50 from Group B. The observed defect rates are 5% and 20% respectively.

Calculate:
1. The unweighted combined sample rate.
2. The population-weighted estimate.
3. Why the two figures differ.

**Expected results:** Unweighted sample rate ≈ 10.36%; weighted estimate = 6.5%.

### Lab 5 — Design an acceptance sampling plan

Create a hypothetical acceptance plan for a batch of image annotations.

Specify:
- Batch definition.
- Sampling frame and selection method.
- Sample size.
- Defect and severity definitions.
- Acceptance number.
- Critical defect rule.
- Rejection or hold process.
- Retest and escalation conditions.

Explain why the acceptance rule must be set before the sample is reviewed.

### Lab 6 — Interpret a quality trend

Use the eight-batch example in Section 13.

Identify:
- The pooled observed defect rate.
- The batches where the rate visibly increases.
- Three plausible hypotheses.
- Evidence needed to investigate each hypothesis.
- Immediate containment actions that may be appropriate.
- How to check whether a corrective action worked.

Do not claim the chart alone proves the cause.

### Lab 7 — Build a monitoring plan

Design a monitoring plan for an audio annotation project. Include:
- Population and sampling frame.
- Sampling unit and strategy.
- Sample-size rationale.
- Review rubric and defect definition.
- Critical event or privacy checks.
- Quality measures and chart type.
- Escalation thresholds.
- Reporting cadence.
- Governance and record retention.

Explain how the plan will detect both common defects and rare, high-consequence events.

## 17. Knowledge check

1. What is the difference between a population and a sampling frame?
2. Why does a random sample from an incomplete frame remain problematic?
3. What distinguishes probability sampling from non-probability sampling?
4. When is stratified sampling useful?
5. Why can cluster sampling provide less independent information than a simple random sample of the same size?
6. What does a sample defect rate estimate?
7. In the sample-size formula, what does \(E\) represent?
8. Why is \(p=0.5\) often used when the expected proportion is unknown?
9. What does finite population correction account for?
10. What does a 95% confidence procedure mean?
11. Why does zero observed defects not prove zero population defects?
12. What is the difference between acceptance sampling and statistical process monitoring?
13. What is the difference between control limits and specification limits?
14. Why should targeted risk samples be reported separately from representative probability samples?
15. Why should a monitoring signal trigger investigation rather than an automatic conclusion about root cause?

### Answer key with explanations

1. **The population is the complete set about which a conclusion is intended; the sampling frame is the operational list from which units are selected.** The frame may fail to cover the population.
2. **Randomisation only operates on the units in the frame.** Excluded records have no chance of selection, creating coverage error.
3. **Probability sampling uses a known random selection mechanism and known non-zero inclusion probabilities; non-probability sampling does not.** Ordinary population inference is more defensible under an appropriate probability design.
4. **When important subgroups must be represented**, especially when some are small or have different quality risks.
5. **Units in a cluster may share common conditions and be correlated.** Their observations may contain less independent information than the raw count suggests.
6. **It estimates a population quantity under the sampling design and assumptions.** It is not automatically the exact population rate.
7. **The desired margin of error**, expressed as a proportion.
8. **It maximises \(p(1-p)\) and therefore gives a conservative sample size for estimating a proportion under the formula's assumptions.**
9. **It accounts for sampling without replacement from a finite population**, reducing the required sample when the sample is a meaningful fraction of the population.
10. **Over repeated samples under the model, about 95% of intervals constructed by the procedure would contain the fixed parameter.** It does not mean 95% of records are correct.
11. **A finite sample can miss defects.** The probability of detection depends on defect prevalence, sample size and sampling assumptions.
12. **Acceptance sampling makes a batch disposition decision; process monitoring looks for changes or unusual variation over time.**
13. **Control limits describe process variation under a statistical model; specification limits express required or acceptable performance.** A stable process can still fail a specification.
14. **Targeted samples deliberately overrepresent risk or difficult cases.** They are useful for discovery but should not be presented as an unbiased population estimate.
15. **A signal shows unusual behaviour relative to a monitoring model, not its cause.** Changes in task mix, staff, tools, instructions or source data must be investigated.

## 18. Professional checklist

Before sampling:
- [ ] The population and period are explicitly defined.
- [ ] The sampling frame is complete enough for the intended inference.
- [ ] The sampling unit and defect definition are documented.
- [ ] The sampling method matches the decision.
- [ ] Important strata and rare risks are considered.
- [ ] Sample size and assumptions are documented.
- [ ] Random selection is reproducible where applicable.
- [ ] Targeted samples are kept distinct from probability samples.

During review:
- [ ] Reviewers use the same guideline and rubric version.
- [ ] Reviewers are calibrated.
- [ ] Selected units and unavailable units are recorded.
- [ ] Defects are classified consistently.
- [ ] Critical defects trigger the defined response.
- [ ] Original evidence and review decisions are traceable.

When reporting:
- [ ] Numerators, denominators and units are explicit.
- [ ] Sampling method and sample size are reported.
- [ ] Uncertainty and limitations are explained.
- [ ] Stratum weights are used where required.
- [ ] Confidence intervals match the design.
- [ ] Acceptance decisions follow predeclared rules.
- [ ] Control limits are not confused with specifications.
- [ ] Signals are investigated and corrective actions verified.

## 19. Completion criteria

You have completed this lesson when you can:

1. Define a population, sampling frame, sampling unit and sample.
2. Select and justify a probability or non-probability sampling strategy.
3. Explain selection bias, coverage error and dependence.
4. Calculate a basic sample size and finite population adjustment.
5. Interpret a sample defect rate and confidence interval cautiously.
6. Explain why rare defects require risk-based controls beyond ordinary sampling.
7. Distinguish acceptance sampling from statistical process monitoring.
8. Explain the purpose and limits of run charts and control charts.
9. Design a documented sampling and monitoring plan.
10. Translate monitoring signals into investigation and verified corrective action.

## 20. Further reading

- NIST/SEMATECH. *e-Handbook of Statistical Methods* — sampling, confidence intervals, process monitoring and control charts.
- Montgomery, D. C. (2020). *Introduction to Statistical Quality Control* (8th ed.). Wiley.
- Cochran, W. G. (1977). *Sampling Techniques* (3rd ed.). Wiley.
- Lohr, S. L. (2021). *Sampling: Design and Analysis* (3rd ed.). Chapman & Hall/CRC.
- ISO 2859-1. *Sampling procedures for inspection by attributes — Part 1: Sampling schemes indexed by acceptance quality limit (AQL) for lot-by-lot inspection.*
- ISO 9001:2015. *Quality management systems — Requirements.*

**Next lesson:** Module 08 · Lesson 07 — Dataset Validation, Integrity and Automated Checks.
