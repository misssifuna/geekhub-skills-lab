# Module 04 · Lesson 08: Image Annotation Quality Assurance and Adjudication

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 04 — Image Annotation and Computer Vision  
**Lesson:** 08  
**Estimated study time:** 150–180 minutes  
**Prerequisites:** Module 04, Lessons 01–07  
**Practice data:** Synthetic examples and properly licensed images only

## 1. Purpose

A dataset can contain thousands of carefully drawn boxes, polygons, masks and keypoints and still be unsuitable for training. Labels may be inaccurate, inconsistent, incomplete, invalid or impossible to trace to the instructions that produced them. Quality assurance (QA) is the system used to prevent and detect these problems. Adjudication is the controlled process for resolving annotation disagreements.

This lesson moves from creating annotations to managing their quality at scale. You will learn to define measurable quality requirements, inspect work, select samples, interpret task-appropriate metrics, investigate defects, resolve disagreements and feed lessons back into the guidelines.

**Core principle:** quality is not a final inspection added after annotation. It is designed into the task, monitored throughout production and improved through evidence-based feedback.

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Distinguish quality assurance, quality control and adjudication.
2. Define image annotation quality dimensions and acceptance criteria.
3. Design a QA rubric, error taxonomy and severity model.
4. Select appropriate review strategies and sampling plans.
5. Interpret task-specific metrics without treating any single score as complete proof of quality.
6. Explain inter-annotator agreement and its limitations.
7. Run a structured adjudication workflow and maintain decision records.
8. Recognise bias, ambiguity, fatigue, drift and throughput-quality trade-offs.
9. Design a practical quality dashboard and corrective-action process.
10. Produce a documented QA report for an image dataset.

## 3. What does annotation quality mean?

Quality is fitness for the dataset's intended use. A label is not high quality merely because it is syntactically valid or because an annotator worked quickly.

| Dimension | Meaning | Example failure |
|---|---|---|
| Accuracy | The annotation correctly represents visible evidence under the task rules. | A bicycle is labelled as a motorcycle. |
| Completeness | All required eligible entities or regions are annotated. | A clearly visible person is omitted. |
| Consistency | Equivalent cases receive equivalent treatment across annotators and time. | Similar partly occluded objects receive different visibility labels. |
| Validity | The annotation follows schema and geometry constraints. | A polygon self-intersects or a box has negative width. |
| Uniqueness | Entities are not duplicated unless the task explicitly requires multiple views or labels. | One object receives two instance IDs. |
| Traceability | The result can be linked to source data, annotator, guideline version and review history. | A disputed label has no provenance. |
| Timeliness | Work and review are completed within the agreed service window without sacrificing required quality. | A review backlog delays a release. |
| Coverage | Required classes, conditions and dataset segments are represented and reviewed. | Night-time images are never included in QA samples. |

A quality specification should define what is being measured, the unit of measurement, the acceptable threshold, the reporting period, the exclusions and the action taken when the threshold is missed. A target such as “95% quality” is not operational until “quality” and its denominator are defined.

## 4. QA, QC and adjudication

These activities are related but not interchangeable.

- **Quality assurance (QA):** process-oriented prevention. It includes guideline design, training, calibration, tool configuration, workflow controls and monitoring.
- **Quality control (QC):** product-oriented inspection. It checks completed annotations, identifies defects and determines whether work meets acceptance criteria.
- **Adjudication:** evidence-based resolution of a disagreement or an ambiguous case. It establishes the accepted label or records that the case cannot be resolved under current rules.

A mature workflow uses all three. QC can reveal that annotators disagree about whether a partly hidden object should receive a full visible-region polygon. Adjudication resolves the particular case; QA then updates the guideline and training examples if the disagreement exposed a rule gap.

## 5. Build quality into the annotation specification

Reviewers cannot fairly assess work against rules that were never defined. Before production, the project should establish:

- task scope, eligible image types and out-of-scope cases;
- class taxonomy and stable class IDs;
- definitions, inclusion and exclusion criteria;
- object-level rules for occlusion, truncation, difficult boundaries and tiny objects;
- required geometry and coordinate conventions;
- visibility, uncertainty and “cannot determine” states where appropriate;
- rules for duplicates, crowd regions and overlapping instances;
- valid output schema and mandatory fields;
- examples of correct, incorrect and borderline annotations;
- escalation route and who can make final decisions;
- guideline version, effective date and change history.

### 5.1 Guidelines need operational examples

A useful guideline does more than say “draw a tight box.” It explains what counts as the object, whether accessories are included, how to treat partial visibility, whether a box follows the visible portion or estimated full extent, and what to do when the boundary cannot be determined.

For each difficult rule, include:
1. a concise rule;
2. a positive example;
3. a counterexample;
4. a borderline example;
5. the expected label or escalation action;
6. the guideline version.

Do not silently change rules midway through a batch. Record the effective version and determine whether earlier annotations must be reviewed or migrated.

## 6. Review layers and responsibilities

A practical quality workflow can include several layers:

1. **Annotator self-review:** the annotator checks their own work against the rubric before submission.
2. **Automated validation:** software checks schema, required fields, coordinate ranges, invalid geometry, duplicate IDs and missing references.
3. **Peer review:** another trained annotator reviews selected work independently.
4. **Expert review:** a qualified reviewer examines complex, high-impact or disputed cases.
5. **Gold-set monitoring:** known reference examples are inserted into work or used in calibration to monitor rule application.
6. **Adjudication:** an authorised reviewer resolves disagreements and records the rationale.
7. **Batch acceptance:** a lead reviews aggregate evidence and accepts, rejects or requests remediation.

Automation catches structural defects; it cannot reliably decide every semantic question. A valid polygon may still trace the wrong object. Human review remains necessary for questions that require visual interpretation.

### 6.1 Gold-standard and reference data

A gold set is a collection of examples with labels established through a documented expert process. It can be used for training, calibration and performance monitoring.

Gold data must itself be reviewed, versioned and maintained. A reference label is not automatically correct simply because it is called “gold.” If experts disagree or the guideline changes, revisit the reference set and document the update.

Avoid leaking answers when gold items are used in a blind assessment. Separate training examples from hidden evaluation items where independent performance measurement is required.

## 7. Sampling and inspection strategies

Reviewing every annotation may be appropriate for high-risk work, small datasets or early pilot batches. For large production datasets, sampling can reduce review cost while still detecting patterns.

| Strategy | How it works | Useful when | Main caution |
|---|---|---|---|
| Random sampling | Select items randomly from the eligible population. | Estimating general batch quality. | Small samples may miss rare defects. |
| Stratified sampling | Sample separately from classes, image conditions, annotators or other segments. | Coverage across important subgroups matters. | Define strata and weights clearly. |
| Risk-based sampling | Review items with higher expected impact or uncertainty more heavily. | Rare, safety-relevant or complex cases exist. | Do not confuse targeted defect hunting with an unbiased overall estimate. |
| 100% inspection | Review every item. | High-risk labels, small batches, pilot work or regulatory requirements. | Expensive and still vulnerable to reviewer error. |
| Sequential sampling | Inspect in stages and stop or expand based on evidence. | Batch decisions need efficient monitoring. | Predefine stopping rules to avoid opportunistic decisions. |

### 7.1 Sample design and interpretation

A sampling plan should state:
- population and unit (image, object, mask, task or annotation);
- batch and time period;
- selection method and randomisation procedure where relevant;
- sample size and reason for choosing it;
- strata and allocation;
- reviewer qualifications;
- defect definitions and acceptance thresholds;
- action when the sample fails.

A sample of 30 images is not automatically representative. If a dataset contains 10,000 images and rare defects occur in only a small fraction, a small random sample may not detect them. Conversely, a risk-based sample deliberately oversamples difficult cases and should not be reported as an unbiased estimate of the entire dataset without appropriate weighting.

For a simple random sample, the uncertainty around an estimated defect rate depends on sample size and the observed rate. Use confidence intervals where appropriate; do not report a precise population claim from a small or biased sample. For clustered data, such as many objects from the same video or scene, observations may not be independent.

## 8. Task-specific quality metrics

Metrics must match the annotation task and be accompanied by clear definitions.

### 8.1 Classification

For image or object classification, use a confusion matrix and metrics such as:

- **Accuracy:** correct predictions divided by all evaluated predictions.
- **Precision:** true positives divided by true positives plus false positives.
- **Recall:** true positives divided by true positives plus false negatives.
- **F1:** harmonic mean of precision and recall.

For multiclass or multilabel work, state whether metrics are macro-, micro- or weighted-averaged. Accuracy can hide poor performance on rare classes. Per-class precision and recall often reveal problems that a single aggregate score conceals.

### 8.2 Bounding boxes and object detection

**Intersection over Union (IoU)** compares the intersection area of a predicted box with the union area of the reference box:

IoU = area(prediction ∩ reference) / area(prediction ∪ reference)

IoU ranges from 0 to 1. A higher value means greater overlap. A detection evaluation also needs a matching policy, class agreement, confidence ranking and an IoU threshold. Average Precision (AP) summarises a precision-recall curve for a class under a specified evaluation protocol. Mean Average Precision (mAP) averages AP across classes and, in some protocols, across multiple IoU thresholds.

Do not report “mAP” without stating the dataset split, class set, matching policy and evaluation convention. COCO-style evaluation, for example, reports AP across a range of IoU thresholds; other systems may use different thresholds or averaging rules.

### 8.3 Polygons and segmentation masks

For masks, IoU is calculated over pixels. The Dice coefficient is:

Dice = 2 × |prediction ∩ reference| / (|prediction| + |reference|)

Both range from 0 to 1 for non-empty masks, with higher values indicating greater overlap. Pixel accuracy can be misleading when background pixels dominate. Boundary-sensitive tasks may also require contour distance or boundary F-score measures. Specify whether the metric is computed per object, per class, per image or globally.

### 8.4 Keypoints and pose

Percentage of Correct Keypoints (PCK) measures the proportion of keypoints within a defined distance threshold, often normalised by an object scale. Object Keypoint Similarity (OKS), used in COCO keypoint evaluation, accounts for distance, object scale and keypoint-specific tolerances. The exact convention and visibility handling must be stated.

A keypoint metric can conceal a systematic left/right swap or a poor result on a rare landmark. Inspect per-keypoint and per-class results.

### 8.5 Attributes and relationships

Use exact-match accuracy or per-label precision/recall for categorical attributes where appropriate. For relationships, assess both the entities and the relation predicate; a correct “holding” relation attached to the wrong person-object pair is not correct. Consider agreement per relation type and inspect class imbalance.

### 8.6 Inter-annotator agreement

Agreement measures how consistently multiple annotators label the same items. Common measures include:

- **Raw agreement:** proportion of items receiving the same label.
- **Cohen's kappa:** chance-corrected agreement for two annotators assigning categorical labels.
- **Fleiss' kappa:** a chance-corrected agreement measure for multiple annotators under its assumptions.
- **Krippendorff's alpha:** a family of agreement measures that can support different measurement levels and missing data under appropriate configurations.

Kappa statistics are sensitive to prevalence and marginal label distributions. High raw agreement can coexist with a low kappa when one category dominates. Conversely, a single agreement coefficient cannot diagnose why annotators disagree. For geometric annotations, simple categorical kappa is generally not a substitute for task-specific overlap or distance measures. Report the unit, metric, assumptions, missing-data treatment and label distribution.

## 9. Error taxonomy and severity

A shared error taxonomy makes review findings actionable.

| Error family | Example |
|---|---|
| Classification | Wrong class or attribute value. |
| Omission | Eligible object or region not annotated. |
| Commission | Non-target object incorrectly annotated. |
| Geometry | Loose/tight box, inaccurate contour, misplaced keypoint. |
| Instance identity | Duplicate ID or two objects merged into one instance. |
| Relationship | Incorrect subject, object or predicate. |
| Visibility | Incorrect occlusion or truncation state. |
| Schema | Missing field, invalid ID, wrong data type. |
| Guideline interpretation | Rule applied inconsistently or outdated instruction used. |
| Provenance | Missing source, annotator, timestamp or guideline version. |

A useful severity model is:

- **Critical:** could make the dataset unsafe or unusable for its intended purpose, such as systematic class inversion, major identity errors or widespread corruption.
- **Major:** materially affects model learning or evaluation, such as omitted target objects, wrong classes or badly misplaced masks.
- **Minor:** limited impact that does not materially alter the task outcome, such as a small boundary deviation within the agreed tolerance.

Severity must be defined for the project. A one-pixel error may be minor for a large road scene but significant for a tiny medical or industrial feature. Do not use severity labels as personal judgements about annotators; classify the defect and its impact.

## 10. Adjudication: resolving disagreement fairly

Adjudication should be consistent, transparent and evidence-based.

### 10.1 Recommended workflow

1. **Preserve independent submissions.** Do not overwrite one annotator's original work with another's.
2. **Detect disagreement.** Compare labels, object counts, geometry, attributes, keypoints and relations using task-appropriate rules.
3. **Classify the disagreement.** Is it a factual error, unclear boundary, taxonomy gap, guideline ambiguity, visibility issue or tool defect?
4. **Collect evidence.** Review the original image, relevant context, schema and guideline version. Do not rely on annotator seniority alone.
5. **Apply the rule.** The adjudicator uses the current authorised guideline and documents the decision.
6. **Record unresolved cases.** Use an uncertainty or escalation state if the evidence does not support a defensible answer.
7. **Update guidance when needed.** If the case exposes a rule gap, revise the guideline through controlled versioning.
8. **Communicate and calibrate.** Share the decision and a de-identified example with the team.
9. **Check affected work.** Determine whether the same issue appears elsewhere and whether re-review is needed.

### 10.2 Worked example: partly occluded bicycle

Two annotators label a bicycle partly hidden behind a parked car. Annotator A draws a box around the visible portion and assigns class bicycle. Annotator B estimates the bicycle's full extent behind the car.

Neither approach should be accepted by intuition alone. The adjudicator checks the project rule:
- If boxes must tightly enclose only visible pixels, A's geometry is consistent with the rule.
- If the task explicitly requires an estimated amodal/full-object box, B may be correct if the hidden extent is sufficiently inferable and the guideline defines how to represent uncertainty.
- If the extent cannot be reliably inferred, the project may require a visible-region box plus an occlusion attribute, or an escalation state.

The final decision records the guideline version, selected interpretation, evidence and whether the rule needs clarification.

### 10.3 Decision log schema

A useful adjudication record contains:

| Field | Description |
|---|---|
| case_id | Stable disagreement identifier. |
| asset_id | Image or sample identifier; do not expose private source data in public logs. |
| annotation_ids | IDs of the independent submissions. |
| task_type | Classification, box, polygon, mask, keypoint or relation. |
| guideline_version | Version used by each annotator. |
| disagreement_type | Standardised error or ambiguity category. |
| evidence | Concise visual and rule-based rationale. |
| decision | Accepted label, corrected annotation or unresolved status. |
| adjudicator_id | Authorised reviewer identifier. |
| decision_timestamp | Time of decision. |
| severity | Project-defined impact level. |
| corrective_action | Feedback, rework, guideline change or escalation. |
| affected_scope | Other items or batches that may require review. |

## 11. Calibration, drift and human factors

A calibration session asks annotators to independently label the same representative examples, compares their outputs and discusses differences against the written rules. Repeat calibration after major guideline changes, new task types, extended breaks or evidence of drift.

**Annotation drift** occurs when decisions gradually change over time, even if the written guideline has not changed. Monitor quality by annotator, class, time period and image condition. Investigate patterns before assuming an individual is at fault; causes may include unclear instructions, tool changes, fatigue, workload or a shifting dataset.

Human factors matter:
- long repetitive sessions can reduce attention;
- unrealistic throughput targets can encourage shortcuts;
- ambiguous instructions create inconsistent decisions;
- feedback that is delayed or punitive discourages escalation;
- reviewers can also make mistakes and need calibration.

Use reasonable work intervals, clear escalation paths, reviewer rotation where practical and feedback focused on observable work. Do not reward speed in isolation. A fast batch that requires extensive rework may be slower and more expensive overall.

## 12. Quality dashboards and operational measures

A dashboard should help a lead decide what action to take, not merely display attractive numbers.

| Measure | Example definition | What it helps reveal |
|---|---|---|
| First-pass acceptance rate | Items accepted without rework / items reviewed. | Initial submission quality. |
| Rework rate | Items returned for correction / items reviewed. | Correction burden. |
| Disagreement rate | Items with material annotator disagreement / items double-annotated. | Rule clarity and task difficulty. |
| Defect density | Defects per defined unit, such as 100 images or 1,000 objects. | Defect frequency. |
| Coverage | Required items or strata reviewed / required items or strata. | Review completeness. |
| Throughput | Accepted units per productive hour or shift. | Operational capacity. |
| Turnaround time | Time from submission to review decision. | Review bottlenecks. |
| Gold-set performance | Agreement with the maintained reference set under a defined metric. | Calibration and drift. |

Always show numerator, denominator, time window and relevant segment. For example, “96% acceptance” is incomplete without stating whether that means 96 of 100 images, 960 of 1,000 objects or 96% of sampled batches. Segment results by class, task, image condition, annotator cohort and guideline version where meaningful. Protect individual data and use metrics for diagnosis and improvement rather than simplistic ranking.

### 12.1 Example batch report

Synthetic Northstar batch: 500 garden images; 1,840 object annotations; 100 images sampled for review.

- 92 of 100 sampled images accepted without correction.
- 8 sampled images returned for rework.
- 11 major defects and 4 minor defects identified.
- 3 of 20 double-annotated images required adjudication.
- Most frequent issue: small plant instances omitted in dense beds.
- Corrective action: add examples for dense vegetation, run a calibration session and increase risk-based review for crowded scenes.

The 92% first-pass image acceptance rate is a sample result under this report's definition. It is not automatically a 92% population accuracy estimate, nor does it mean 92% of all object labels are correct. Report those as separate measures.

## 13. Worked Northstar QA scenario

Northstar is a fictional community-garden image dataset. The team annotates plant beds, tools, people, watering cans and pathways using boxes, polygons, attributes and selected keypoints.

The QA lead notices:
- different polygon boundaries around overlapping leaves;
- occasional omission of small hand tools;
- inconsistent “partly occluded” attributes;
- duplicate instance IDs in a few exported files;
- disagreement about whether a distant person is in scope.

The lead responds in layers:

**Immediate containment**
- Pause release of the affected export.
- Preserve original annotations and identify the affected batch.
- Run automated checks for duplicate IDs and invalid geometry.
- Increase review of dense-bed and distant-person examples.

**Investigation**
- Compare defects by task, annotator, tool version and guideline version.
- Determine whether omissions cluster around small objects or particular image conditions.
- Review whether “in scope” and occlusion definitions are sufficiently explicit.

**Correction**
- Return affected items for rework.
- Adjudicate disputed examples with visual evidence.
- Correct duplicate IDs without changing the underlying object identity.
- Record unresolved cases rather than inventing labels.

**Prevention**
- Add positive and negative examples to the guideline.
- Conduct a short calibration exercise.
- Add an export validation rule for unique instance IDs.
- Monitor the next batch to verify that the corrective action worked.

The lesson is that a defect should lead to a controlled response: contain, understand, correct, prevent and verify.

## 14. Practical lab 1 — Create a QA rubric

Design a rubric for one image task: classification, boxes, polygons, masks, keypoints or relationships.

Include:
- quality dimensions;
- observable pass/fail criteria;
- severity definitions;
- acceptance threshold;
- reviewer instructions;
- escalation conditions.

Make every criterion observable. Replace “good annotation” with a measurable rule such as “every eligible object in the defined class list has exactly one instance annotation.”

## 15. Practical lab 2 — Build and use a gold set

Create a small synthetic reference set of 10–20 examples. Include clear cases, edge cases, occlusion, small objects and out-of-scope examples.

Have at least two annotators label the same examples independently. Compare the outputs, identify disagreement patterns and document why each reference answer is accepted. Keep the reference set versioned and record any later changes.

## 16. Practical lab 3 — Design a sampling plan

Use a fictional batch of 1,000 images divided into classes or conditions. Design:
- a random sample for an overall estimate;
- a stratified sample for rare classes;
- a risk-based sample for difficult images;
- a rule for expanding review after a failed sample.

Explain why the results from these samples cannot all be interpreted in the same way.

## 17. Practical lab 4 — Calculate agreement and task metrics

Using a small synthetic confusion matrix, calculate accuracy, precision, recall and F1 for a classification task. For two annotators, calculate raw agreement and Cohen's kappa where the assumptions are satisfied.

For geometry, compare two boxes using IoU. For masks, calculate IoU and Dice. State the denominator and unit for each metric. Explain at least one limitation of each result.

## 18. Practical lab 5 — Adjudicate a disagreement

Create a case involving a partly occluded object, ambiguous class or uncertain relationship. Preserve both original annotations. Apply the guideline, record the evidence, decide or escalate, and write a decision-log entry.

Then ask: does the case reveal an individual mistake, a guideline gap, a tool limitation or an inherently uncertain image?

## 19. Practical lab 6 — Produce a QA dashboard and report

Create a synthetic report containing:
- batch size and review sample;
- sampling method;
- acceptance and rework rates;
- defect counts by severity and type;
- task-specific metric results;
- disagreement and adjudication outcomes;
- subgroup coverage;
- corrective actions, owners and verification dates.

Include a short executive summary that distinguishes observed sample results from population-level claims.

## 20. QA checklist

Before accepting an image annotation batch, confirm:

- [ ] The correct guideline and schema versions were used.
- [ ] Required images, classes and annotation layers are covered.
- [ ] Object labels match the visible evidence and task definitions.
- [ ] Boxes, polygons, masks and keypoints meet geometric rules.
- [ ] Occlusion, truncation and uncertainty states are consistent.
- [ ] Instance IDs and references are unique and valid.
- [ ] Automated schema and geometry checks pass.
- [ ] The review sample and its selection method are documented.
- [ ] Defects are classified by type and severity.
- [ ] Disagreements have a recorded decision or escalation status.
- [ ] Rework has been checked rather than merely resubmitted.
- [ ] Guideline changes are versioned and communicated.
- [ ] The report includes denominators, time windows and limitations.
- [ ] The batch is traceable to source assets and responsible workflow stages.

## 21. Knowledge check

### Questions

1. What is the difference between QA, QC and adjudication?
2. Why is a syntactically valid annotation not necessarily accurate?
3. When is stratified sampling preferable to simple random sampling?
4. What does IoU measure, and what does it not tell you by itself?
5. Why can accuracy be misleading in an imbalanced classification dataset?
6. What is one important limitation of Cohen's kappa?
7. Why should independent annotations be preserved during adjudication?
8. What should happen when the image does not provide enough evidence to make a reliable decision?
9. Give one example of annotation drift and one possible cause.
10. Why must a QA dashboard show denominators and time windows?

### Answer guide

1. QA prevents defects through process design; QC inspects outputs; adjudication resolves disagreements using documented evidence and rules.
2. Syntax checks structure, not whether the selected object, class or geometry correctly represents the image.
3. When important groups or rare classes need guaranteed representation in the review.
4. IoU measures overlap between two regions; it does not by itself evaluate class correctness, completeness, guideline compliance or all aspects of annotation quality.
5. A dominant class can make overall accuracy appear high while minority classes are poorly labelled.
6. It is sensitive to prevalence and marginal label distributions and is not appropriate for every task or data type.
7. It preserves the audit trail and allows reviewers to understand the disagreement rather than hiding its origin.
8. Use the project's uncertainty or escalation process; do not invent a label.
9. An annotator gradually changes how they label occluded objects; causes may include fatigue, unclear rules or guideline changes.
10. Percentages without denominators and time windows are ambiguous and can misrepresent workload or quality.

## 22. Completion criteria

You are ready to move on when you can:

- explain the role of QA, QC and adjudication in a production workflow;
- write measurable criteria for an image annotation task;
- choose and explain a suitable sampling method;
- select metrics appropriate to classification, detection, segmentation and keypoint tasks;
- identify limitations in agreement statistics and aggregate metrics;
- produce an evidence-based adjudication record;
- interpret a QA report and propose a corrective action;
- explain how a corrective action will be checked for effectiveness.

## 23. Further reading

Use current official documentation and verify the version relevant to your project:

- [CVAT documentation](https://docs.cvat.ai/) — annotation, review, quality control and dataset workflows.
- [COCO dataset and evaluation resources](https://cocodataset.org/) — object detection, segmentation and keypoint evaluation conventions.
- [Label Studio documentation](https://labelstud.io/guide/) — project configuration, annotation interfaces and quality workflows.
- [NIST AI Risk Management Framework](https://www.nist.gov/itl/ai-risk-management-framework) — broader risk management principles relevant to data quality, governance and monitoring.
- [scikit-learn model evaluation documentation](https://scikit-learn.org/stable/modules/model_evaluation.html) — confusion matrices, precision, recall and related classification metrics.

**Remember:** metrics are evidence, not the whole truth. Strong annotation quality comes from clear rules, representative review, careful adjudication, traceability and continuous improvement.

---

**End of Module 04, Lesson 08.**  
**Next lesson:** Module 04, Lesson 09 — Image Annotation Tools and Dataset Formats.
