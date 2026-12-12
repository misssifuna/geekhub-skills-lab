# Module 06 · Lesson 08: Video Annotation Quality Assurance and Adjudication

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 06 — Video Annotation and Object Tracking  
**Lesson:** 08  
**Estimated study time:** 180–240 minutes  
**Prerequisites:** Module 06, Lessons 01–07  
**Practice data:** Synthetic scenarios, purpose-created clips or properly licensed video only

## 1. Purpose

Video annotation is not complete merely because labels have been added to frames. A dataset may contain accurate bounding boxes but inconsistent track identities, carefully drawn masks attached to the wrong objects, action intervals with unreliable boundaries, or event relationships that contradict the visible sequence.

Quality assurance (QA) is the disciplined process of checking whether annotations satisfy project requirements. Quality control (QC) is the operational inspection and acceptance activity used to detect and manage defects in completed work. Projects sometimes use these terms interchangeably; what matters is that responsibilities, checks and acceptance rules are explicit.

This lesson develops a practical quality system for video annotation. You will learn how to define acceptance criteria, inspect spatial and temporal labels, validate annotation structures, measure task-appropriate quality, resolve disagreements, identify root causes and make evidence-based batch acceptance decisions.

The central principle is simple: **quality is fitness for the intended use, demonstrated through evidence and consistent rules.** A single metric cannot prove that every part of a video dataset is correct.

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Distinguish QA, QC, calibration, review and adjudication.
2. Define measurable acceptance criteria for a video annotation project.
3. Identify critical, major, minor and advisory defects.
4. Review frame-level boxes, labels, masks, tracks, timestamps, actions, events, relationships and trajectories.
5. Select metrics that match the annotation task and explain their limitations.
6. Design risk-based and stratified sampling plans.
7. Use independent annotation and calibration to detect systematic disagreement.
8. Record adjudication decisions and preserve an audit trail.
9. Validate video annotation schemas and temporal references.
10. Recommend batch acceptance, rework, escalation or rejection using documented evidence.

## 3. The video annotation quality system

A robust quality system has several connected activities:

| Activity | Main question | Typical output |
|---|---|---|
| Guideline design | What does correct annotation mean? | Operational definitions and examples |
| Training and calibration | Do annotators apply the rules consistently? | Calibration results and clarifications |
| QA planning | What will be checked, how and how often? | Sampling and review plan |
| QC inspection | Does this work meet the requirements? | Defect records and review results |
| Automated validation | Is the data structurally and logically valid? | Validation report |
| Adjudication | Which interpretation should be accepted? | Final decision and rationale |
| Corrective action | How do we prevent recurrence? | Guideline, training or workflow change |

These activities operate at different points in the workflow. QA should not be postponed until the end. Early calibration and automated checks can prevent large batches of defective annotations.

### 3.1 QA versus QC

QA is primarily preventive and process-oriented. It asks whether the workflow, guidelines, tools and training are capable of producing acceptable work.

QC is primarily detection-oriented. It inspects outputs and identifies whether a particular annotation or batch meets the agreed standard.

Examples:

- QA: testing whether the definition of an object track is clear before production begins.
- QC: reviewing a sample of completed tracks for identity switches.
- QA: training annotators to apply a common frame-boundary convention.
- QC: measuring actual boundary deviations in a submitted batch.

Both are necessary. A project that only inspects outputs may repeatedly discover the same errors without fixing their cause.

### 3.2 Quality dimensions

Video annotation quality is multidimensional:

- **Semantic correctness:** Is the label appropriate for what is observable?
- **Spatial accuracy:** Does the box, polygon or mask match the visible object?
- **Temporal accuracy:** Are frame references and start/end boundaries correct?
- **Identity consistency:** Does a track ID continue to represent the same instance?
- **Relational consistency:** Are participants and relation directions correct?
- **Completeness:** Are required objects, events and intervals represented?
- **Structural validity:** Does the output conform to the schema?
- **Traceability:** Can reviewers determine who produced, changed and approved the annotation?

A dataset can pass structural validation and still be semantically wrong. Conversely, a reviewer may understand the intended label even when the file is malformed. These are different defect classes and require different checks.

## 4. Define acceptance criteria before production

An acceptance criterion describes a condition that must be met for work to be approved. Criteria should be agreed before annotators begin, not invented after a disagreement appears.

A useful criterion specifies:

1. The annotation unit being evaluated.
2. The expected label or geometry.
3. The allowed tolerance, where relevant.
4. The method of inspection or measurement.
5. The required threshold.
6. The action when the threshold is not met.

For example:

| Dimension | Example criterion | Review method |
|---|---|---|
| Frame detection | Required visible instances are labelled | Frame sample review |
| Box geometry | Box meets project IoU threshold | Reference comparison |
| Track identity | No unexplained ID switch in reviewed interval | Temporal playback |
| Action interval | Boundaries fall within project tolerance | Boundary comparison |
| Segmentation | Mask meets class-specific overlap requirement | Mask comparison |
| Relationships | Direction and participants match evidence | Scene-graph review |
| Schema | All required fields and references validate | Automated checks |
| Provenance | Source and annotation version are recorded | Metadata inspection |

The numbers used as thresholds must be set by the project. A threshold suitable for a coarse activity-recognition task may be inadequate for precise motion analysis or safety-critical perception.

### 4.1 Acceptance is not a universal percentage

A project might require a minimum average score, but an average can conceal serious defects. For example, excellent box placement cannot compensate for a track ID that switches between two people if identity continuity is essential to the task.

Use both:
- **Aggregate criteria:** batch-level scores or defect rates.
- **Guardrail criteria:** non-negotiable requirements, such as no invalid timestamps, no broken required references, and no unresolved critical errors.

A batch should not be accepted simply because its average score is high when a critical guardrail has failed.

## 5. Video-specific inspection checklist

Video annotation combines spatial, temporal and relational information. Reviewers should inspect the full annotation chain rather than treating every frame as an isolated image.

### 5.1 Frame labels and object detection

Check that:

- Every required visible object category is represented.
- Labels follow the approved taxonomy.
- Boxes enclose the intended visible object and not unrelated background.
- Coordinates use the documented origin, units and normalization convention.
- Boxes remain within valid frame dimensions unless the schema explicitly permits out-of-frame coordinates.
- Occlusion and truncation are represented according to project rules.
- Small, blurred or partially visible objects are treated consistently.
- Duplicate boxes and unsupported detections are not introduced.

Do not demand a box around an object that the project definition says is not annotatable. Completeness means complete under the agreed rules, not indiscriminate labelling.

### 5.2 Track identity and continuity

Review a sequence, not just individual frames.

Ask:

- Does the same physical instance retain its track ID?
- Are new objects assigned new IDs according to the convention?
- Are IDs reused only when the project explicitly allows it?
- Does a track terminate and restart correctly after disappearance?
- Is re-identification supported by visual evidence?
- Are identity switches, fragmented tracks and duplicate tracks recorded?
- Are track observations linked to valid frame indices?

An object leaving the frame does not automatically prove that it has been destroyed or permanently ceased to exist. Track lifecycle rules must define what to do when an object is temporarily absent.

### 5.3 Temporal segments and action labels

Check that:

- Start and end boundaries follow the documented convention.
- The interval contains the action being labelled.
- The label matches the operational definition.
- Repeated actions are split or grouped consistently.
- Overlapping actions are represented when the schema permits them.
- Frame indices and timestamps refer to the same source timeline.
- The action is not extended into a period where it is no longer observable.

For frame-based intervals, determine whether end frames are inclusive or exclusive. Mixing conventions creates off-by-one errors.

### 5.4 Relations and events

Check the participants, direction and temporal validity of each relation.

For example, **person supports box** is not equivalent to **box supports person**. A relationship may also begin or end during the clip. Confirm that event participants refer to existing tracks and that event intervals are compatible with the evidence.

Avoid assigning motives, intentions or hidden causes when the video only supports a description of visible behaviour.

### 5.5 Masks and spatiotemporal segmentation

Review:

- Mask alignment with the visible object.
- Correct class and instance identity.
- Pixel dimensions and coordinate alignment with the source frame.
- Temporal consistency across adjacent frames.
- Treatment of occlusion, holes, boundaries and partial visibility.
- Whether propagated masks were manually checked after significant movement or deformation.
- Whether a mask is attached to the correct track.

A mask can be geometrically plausible and still be wrong if it belongs to another instance.

### 5.6 Motion and trajectories

Check that:

- Points are linked to the correct track.
- Coordinates and timestamps use consistent units.
- Missing observations are not silently replaced with invented positions.
- Camera movement is not mistaken for object movement.
- Interpolated points are distinguishable from observed points where required.
- Speed, displacement and other derived values are computed from valid observations.
- Behaviour labels describe observable patterns rather than unsupported intent.

## 6. Defect severity and triage

A severity taxonomy helps reviewers prioritise work and apply consistent consequences. The project must define its own examples and escalation rules.

| Severity | Meaning | Video annotation example | Typical response |
|---|---|---|---|
| Critical | Makes data unsafe or unusable for the intended task | Widespread identity corruption; wrong source video; serious privacy breach | Stop release; escalate; quarantine affected data |
| Major | Materially changes training or evaluation meaning | Incorrect class; track ID switch; missing required event; substantially wrong mask | Return for correction; expand review |
| Minor | Limited defect with small local impact | Small box deviation within a narrow non-critical region | Correct locally or record under policy |
| Advisory | Improvement or documentation issue | Ambiguous optional note; style inconsistency with no label impact | Clarify or improve guidance |

Severity is determined by impact, not by how easy an error is to notice. A single incorrect track identity may be major even if every box is well drawn.

### 6.1 Defect records

A useful defect record includes:

- Unique defect ID.
- Dataset, video and annotation identifiers.
- Frame or time interval.
- Track, segment, event or mask reference where applicable.
- Defect category and severity.
- Expected behaviour or rule.
- Observed behaviour.
- Evidence and reviewer notes.
- Assigned owner and status.
- Correction and verification outcome.

Keep defect descriptions factual. “Track identity changes from one instance to another at frame 82 without evidence” is more useful than “bad tracking”.

## 7. Metrics: choose the measure that matches the task

Metrics help quantify quality, but no metric replaces a well-defined annotation policy or expert review. A metric is meaningful only when the reference data, matching rules and evaluation unit are understood.

### 7.1 Detection and spatial metrics

**Intersection over Union (IoU)** measures overlap between a predicted region and a reference region:

\[
IoU = \frac{|A \cap B|}{|A \cup B|}
\]

Here, A and B may be bounding boxes or masks. Higher IoU means greater overlap. A project may use IoU thresholds to decide whether a detection matches a reference object.

**Precision** measures how many predicted positives are correct:

\[
Precision = \frac{TP}{TP+FP}
\]

**Recall** measures how many reference positives were found:

\[
Recall = \frac{TP}{TP+FN}
\]

**F1 score** is the harmonic mean of precision and recall:

\[
F1 = 2 \times \frac{Precision \times Recall}{Precision+Recall}
\]

Average Precision (AP) summarises precision-recall performance for a class under a specified evaluation protocol. Mean Average Precision (mAP) averages AP across classes and sometimes across multiple IoU thresholds. Always report the protocol; mAP values from different protocols may not be directly comparable.

### 7.2 Tracking metrics

Tracking metrics evaluate identity and continuity across frames.

- **MOTA (Multiple Object Tracking Accuracy):** combines false positives, false negatives and identity switches relative to the number of ground-truth objects. It is sensitive to detection errors and does not tell the entire identity story.
- **IDF1:** evaluates identity precision and recall using identity-level matching across a sequence.
- **HOTA (Higher Order Tracking Accuracy):** balances detection and association quality across matching thresholds.

These measures answer related but different questions. A tracking system can have good detection performance while still associating objects with the wrong identities. Inspect identity switches and fragmentation directly as well as reporting aggregate metrics.

### 7.3 Temporal segmentation metrics

**Temporal IoU (tIoU)** compares predicted and reference intervals:

\[
tIoU = \frac{\text{duration of interval intersection}}{\text{duration of interval union}}
\]

Boundary deviation measures the distance between predicted and reference start or end boundaries. The unit must be stated, such as frames or milliseconds.

For example, a predicted action from 2.0 s to 4.8 s and a reference interval from 2.2 s to 5.0 s have a start deviation of 0.2 s and an end deviation of 0.2 s. Whether this is acceptable depends on the task's tolerance.

### 7.4 Trajectory metrics

- **ADE (Average Displacement Error):** average distance between predicted and reference positions over evaluated time steps.
- **FDE (Final Displacement Error):** distance between predicted and reference positions at the final evaluated time step.
- **RMSE:** root mean squared error, which penalises larger deviations more heavily.

These metrics require aligned time steps, a consistent coordinate system and a clear policy for missing observations. Do not compare pixel distances from videos with different resolutions without an appropriate normalization or conversion.

### 7.5 Agreement between annotators

Inter-annotator agreement indicates how consistently people apply a task definition.

- **Cohen's kappa** is commonly used for two annotators assigning categorical labels to the same items, with chance agreement accounted for.
- **Fleiss' kappa** extends a related approach to multiple annotators under suitable categorical-rating designs.
- For continuous or geometric outputs, task-specific measures such as IoU, boundary deviation or distance may be more appropriate.
- For complex multi-label, temporal or relational annotations, use a measure designed for the structure of the task rather than forcing a simple categorical agreement statistic.

High agreement does not prove correctness: annotators can consistently apply a flawed guideline. Low agreement is a signal to investigate definitions, examples, training and ambiguity.

## 8. Sampling and review design

Reviewing every annotation may be too costly, while reviewing too little may miss systematic defects. A sampling plan should balance risk, volume and project requirements.

### 8.1 Common sampling approaches

**Random sampling:** select items randomly so every eligible unit has a known chance of selection. Useful for estimating general batch quality.

**Stratified sampling:** divide the dataset into meaningful groups and sample from each. Possible strata include video source, scene type, object class, annotator, lighting condition, motion level or annotation task.

**Risk-based sampling:** review more heavily where failure is more likely or more consequential. Examples include dense scenes, heavy occlusion, fast motion, rare classes, long tracks and difficult scene transitions.

**Targeted sampling:** inspect known high-risk intervals, recently corrected work or areas flagged by automated checks. This is useful for defect discovery but should not be presented as an unbiased estimate of overall batch quality.

A practical plan can combine these approaches: random samples for batch estimation, stratified samples for coverage, and targeted samples for known risks.

### 8.2 Sampling must respect temporal structure

A sample of isolated frames may miss a track identity switch or a boundary error. For temporal tasks, sample clips or contiguous windows, not only individual frames. Include sufficient context before and after an event to judge continuity.

When sampling a video, record the selection method, eligible population, sample size, random seed if applicable, strata and reviewer. This makes the inspection reproducible.

### 8.3 Double annotation and calibration

Double annotation means two or more annotators independently label the same sample. It can reveal ambiguous guidelines and inconsistent interpretation.

A calibration cycle can follow this pattern:

1. Select a representative sample.
2. Have annotators label it independently.
3. Compare outputs using task-appropriate measures and qualitative review.
4. Categorise disagreements.
5. Discuss evidence and guideline interpretation.
6. Adjudicate unresolved cases.
7. Update examples or definitions where needed.
8. Re-annotate or re-review affected work.
9. Repeat until the project's calibration criteria are met.

Do not force consensus where the source itself is ambiguous. Use an uncertainty or unresolvable category if the project schema supports it.

## 9. Review workflow: from automated checks to human judgement

A reliable review workflow uses complementary layers.

### Stage 1 — Intake and version verification

Confirm the source video, video ID, frame rate, duration, dimensions, annotation version, schema version and project guideline version. A review against the wrong source or guideline is invalid.

### Stage 2 — Automated structural validation

Run checks for:
- Required fields and allowed data types.
- Valid class and relation labels.
- Non-negative frame indices and timestamps.
- Frame references within video duration.
- Start/end ordering and interval conventions.
- Valid coordinate ranges and box geometry.
- Mask dimensions matching the expected frame.
- Track IDs and referenced entity IDs existing.
- Required links pointing to valid tracks, segments or events.
- Duplicate IDs and duplicate records.
- Consistent time units and coordinate systems.

Automated validation catches structural and logical errors. It cannot reliably decide whether a person is carrying a bag or whether a subtle action label is semantically correct.

### Stage 3 — Visual and temporal inspection

Review selected frames and play the associated clip. Inspect sequences around track starts, exits, occlusions, reappearances, action boundaries and scene transitions. Compare masks, boxes, tracks and temporal labels together.

### Stage 4 — Defect classification

Record each issue with a severity, location, evidence and applicable rule. Distinguish a genuine annotation error from a guideline gap or source-quality limitation.

### Stage 5 — Correction and re-review

Return work to the appropriate owner with actionable feedback. Verify corrected records and inspect adjacent frames or related records where a local correction may affect continuity.

### Stage 6 — Adjudication and batch decision

Escalate unresolved disagreements to an authorised adjudicator. Apply the documented acceptance criteria and record whether the batch is accepted, conditionally accepted, returned for rework or rejected.

### Stage 7 — Learning loop

Aggregate defects by category, annotator, source condition and workflow stage. Use the findings to improve guidelines, training, tooling and sampling plans.

## 10. Adjudication: resolving disagreements fairly

Adjudication is a structured decision process used when annotations disagree or a case cannot be resolved through ordinary review.

The adjudicator should:
- Be trained in the project guidelines and annotation task.
- Review the original source, not only the competing labels.
- Consider the relevant time context and related tracks.
- Apply the written operational definition.
- Separate evidence from assumptions.
- Record the chosen outcome and rationale.
- Flag unclear rules for guideline improvement.
- Preserve the original submissions when auditability is required.

### 10.1 A disagreement is useful evidence

Disagreement may indicate:
- A genuine annotation mistake.
- An ambiguous taxonomy.
- Missing examples in the guideline.
- Insufficient video context.
- Poor source quality.
- A tool limitation.
- A boundary convention that is not explicit.
- A class distinction that cannot be reliably observed.

Do not automatically blame the annotator. First determine whether the task was sufficiently defined and the evidence was available.

### 10.2 Adjudication record

A structured record can preserve the decision:

~~~json
{
  "adjudication_id": "ADJ-VID-0042",
  "video_id": "SYNTH-CLIP-014",
  "annotation_unit": "track",
  "reference_id": "track-07",
  "issue": "possible_identity_switch",
  "frame_range": [118, 136],
  "submissions": [
    {
      "annotator_id": "ANN-01",
      "track_id": "track-07",
      "decision": "same_instance"
    },
    {
      "annotator_id": "ANN-02",
      "track_id": "track-12",
      "decision": "new_instance"
    }
  ],
  "adjudicated_decision": "insufficient_visual_evidence",
  "resolution": "mark_identity_uncertain",
  "rationale": "The object is fully occluded and reappears among visually similar instances; the clip does not support confident identity continuity.",
  "guideline_version": "1.3",
  "reviewer_id": "REVIEWER-02",
  "status": "resolved"
}
~~~

This is a synthetic example. The uncertainty outcome is appropriate only if the project's schema and policy permit it. If the project requires a different representation, follow that specification.

## 11. Root cause analysis and corrective action

A defect is an observed problem; a root cause explains why it happened. Correcting one record does not necessarily prevent the same error elsewhere.

A practical root-cause workflow:

1. Define the defect precisely.
2. Determine its scope: one frame, one clip, one annotator, one source group or the whole batch.
3. Review related records and recent changes.
4. Ask why the error occurred, using evidence rather than assumptions.
5. Identify contributing factors.
6. Choose a corrective action.
7. Assign an owner and due date.
8. Verify that the action reduced recurrence.

Possible corrective actions include:
- Clarifying an operational definition.
- Adding positive and negative examples.
- Changing the annotation interface.
- Adding a schema or range validator.
- Training annotators on a difficult edge case.
- Adjusting sampling for a high-risk class.
- Reprocessing an affected batch.
- Improving source-video metadata or frame extraction.

Track recurring defects over time. A falling defect rate after a guideline change is useful evidence, but ensure the sample and measurement method remain comparable.

## 12. Worked example: reviewing a synthetic video batch

A project receives 100 short clips. Each clip requires object boxes, persistent track IDs, action intervals and a small set of interaction labels.

The project defines the following illustrative rules:

- Every required visible target object must be labelled.
- Track identity must remain stable while continuity is supported by evidence.
- Action intervals use inclusive start and end frame indices.
- Every relation participant must refer to a valid track.
- All coordinates must be normalized to the range 0–1.
- Critical schema errors must be resolved before release.
- The project uses a separate, pre-agreed IoU threshold for box acceptance.

A stratified review selects clips from ordinary scenes, crowded scenes, low-light scenes and clips with substantial occlusion. The reviewer also inspects a random sample for a broader estimate.

The review discovers:
- Several boxes use pixel coordinates even though the schema expects normalized coordinates.
- Two tracks switch identities during an occlusion.
- One action interval ends one frame too early.
- A relation refers to a track ID that does not exist.
- Some low-light objects are genuinely unresolvable.

The reviewer does not treat all five findings identically. Coordinate-system errors may affect many records and require a batch-level investigation. Identity switches require temporal inspection and possibly adjudication. The boundary error is corrected under the inclusive-frame convention. The invalid relation is a structural defect. Unresolvable objects are handled under the project's uncertainty policy rather than guessed.

The batch is held from release until critical and major defects are resolved and the required re-review passes. The team then documents the decision and any residual limitations.

### 12.1 Example batch review summary

~~~json
{
  "batch_id": "SYNTH-BATCH-09",
  "videos_received": 100,
  "sampling_method": [
    "random",
    "stratified",
    "risk_based"
  ],
  "reviewed_videos": 24,
  "findings": {
    "critical": 0,
    "major": 4,
    "minor": 7,
    "advisory": 3
  },
  "systemic_risk": "coordinate_system_inconsistency",
  "decision": "hold_for_correction_and_expanded_review",
  "required_actions": [
    "validate coordinate normalization across the full batch",
    "adjudicate affected track identities",
    "correct temporal boundary",
    "repair invalid relation reference",
    "re-review corrected records and adjacent temporal context"
  ],
  "review_status": "open"
}
~~~

The figures are illustrative, not universal acceptance thresholds. The sample size and decision rules must be justified by the actual project design.

## 13. Schema and logic validation examples

The following pseudocode illustrates checks that can be adapted to a project's schema. It is not a universal video annotation format.

~~~python
def validate_interval(start_frame, end_frame, frame_count):
    errors = []

    if start_frame < 0 or end_frame < 0:
        errors.append("Frame indices must be non-negative.")

    if start_frame > end_frame:
        errors.append("Start frame must not exceed end frame.")

    if end_frame >= frame_count:
        errors.append("End frame is outside the video.")

    return errors


def validate_normalized_box(box):
    errors = []

    required = ["x_min", "y_min", "x_max", "y_max"]
    if any(key not in box for key in required):
        return ["Box is missing a required coordinate."]

    x1, y1 = box["x_min"], box["y_min"]
    x2, y2 = box["x_max"], box["y_max"]

    if not all(0 <= value <= 1 for value in [x1, y1, x2, y2]):
        errors.append("Coordinates must be between 0 and 1.")

    if x1 >= x2 or y1 >= y2:
        errors.append("Box must have positive width and height.")

    return errors


def validate_track_references(annotations, known_track_ids):
    errors = []

    for annotation in annotations:
        track_id = annotation.get("track_id")
        if track_id is not None and track_id not in known_track_ids:
            errors.append(f"Unknown track reference: {track_id}")

    return errors
~~~

A production validator should additionally check data types, nullability, duplicate identifiers, frame extraction conventions, timestamp/frame-rate consistency, class membership, mask dimensions, relation participants, provenance and project-specific overlap rules.

### 13.1 Example validation rules

| Rule | Example test | Why it matters |
|---|---|---|
| Frame bounds | frame_index is at least 0 and below frame_count | Prevents invalid frame references |
| Interval order | start is no greater than end | Prevents reversed segments |
| Timestamp bounds | time is between 0 and duration | Prevents out-of-range events |
| Box geometry | x_min < x_max and y_min < y_max | Prevents empty or inverted boxes |
| Normalized coordinates | Each coordinate is in the range 0–1 | Prevents unit mismatch |
| Track references | Referenced track exists | Prevents broken identity links |
| Relation references | All participants exist | Prevents orphan relations |
| Mask dimensions | Mask matches frame dimensions | Prevents spatial misalignment |
| Taxonomy | Label is in approved vocabulary | Prevents uncontrolled categories |
| Provenance | Source and version fields are present | Supports traceability |

## 14. Ethics, privacy and responsible review

Video can reveal faces, homes, workplaces, vehicle registrations, routines and other identifying details. Quality review must follow the same privacy and authorisation rules as annotation.

- Use only authorised source material.
- Do not copy video frames into personal devices or unapproved systems.
- Restrict access to reviewers who need it.
- Follow retention and deletion requirements.
- Avoid identifying real people unless the task is explicitly authorised and lawful.
- Do not infer sensitive traits, motives or personal circumstances from appearance or behaviour.
- Use uncertainty labels when evidence is insufficient and the schema allows them.
- Keep reviewer notes factual and respectful.
- Ensure adjudication does not become a route for collecting unnecessary personal information.

A technically accurate annotation can still be inappropriate if it was produced or shared without proper authority.

## 15. Practical labs

Use synthetic clips, purpose-created recordings or properly licensed video. Do not use private footage or identifiable people without appropriate permission. The labs are included for later practice in GeekHub Skills Lab; you do not need to complete them while reading this course.

### Lab 1 — Build a video QA checklist

Create a checklist for a project that requires object detection, tracking and action intervals.

Include:
- At least five spatial checks.
- At least five temporal or tracking checks.
- At least three schema checks.
- A severity definition for critical, major and minor defects.
- A clear release guardrail.

**Deliverable:** A one-page QA checklist with measurable acceptance criteria.

### Lab 2 — Inspect a track for identity errors

Use a short synthetic clip containing two visually similar objects that cross paths or become occluded.

Record:
- Track IDs before and after the event.
- Frames where continuity becomes uncertain.
- Whether an identity switch occurred.
- Evidence supporting the decision.
- Whether adjudication is required.

**Deliverable:** A track continuity review with annotated frame references.

### Lab 3 — Review temporal action boundaries

Create reference intervals for three observable actions. Compare a second set of predicted intervals.

Calculate:
- Start-boundary deviation.
- End-boundary deviation.
- Temporal IoU.
- Whether each interval passes a stated tolerance.

**Deliverable:** A boundary comparison table and acceptance decision.

### Lab 4 — Design a sampling plan

Design a review plan for a batch of 500 clips with different scene conditions.

Specify:
- A random sample.
- At least three strata.
- High-risk categories that deserve targeted review.
- How contiguous temporal context will be selected.
- What conclusions can and cannot be drawn from the sample.

**Deliverable:** A reproducible sampling plan.

### Lab 5 — Conduct an adjudication

Prepare two deliberately different annotations for a synthetic event or track. Review the source and decide whether one interpretation is better supported, both are acceptable under the rules, or the evidence is insufficient.

Record:
- Competing submissions.
- Relevant guideline rule.
- Source evidence.
- Final decision.
- Rationale.
- Any guideline clarification required.

**Deliverable:** A structured adjudication record.

### Lab 6 — Create a batch quality report

Use a synthetic batch containing a mixture of structural, spatial, temporal and semantic defects.

Produce:
- Defect counts by severity.
- Defect rates by category.
- A list of systemic risks.
- Corrective actions and owners.
- A batch decision with reasons.
- A re-review plan.

**Deliverable:** A concise quality report and machine-readable summary.

## 16. Common mistakes and how to avoid them

| Mistake | Why it is harmful | Better practice |
|---|---|---|
| Treating one metric as total quality | Different errors are hidden by aggregate scores | Use multiple task-specific checks |
| Reviewing isolated frames only | Temporal errors remain invisible | Inspect contiguous clips and transitions |
| Using the same threshold for every task | Requirements differ by application | Define thresholds per task and risk |
| Treating every disagreement as annotator failure | Guideline gaps remain unresolved | Investigate definitions and evidence |
| Correcting a record without checking neighbours | Track and interval continuity may remain broken | Review affected temporal context |
| Accepting a high average with critical defects | Serious failures can be concealed | Apply non-negotiable guardrails |
| Assuming automated validation proves correctness | Structural validity is not semantic accuracy | Combine automated and human review |
| Guessing through occlusion | Creates unsupported identity continuity | Record uncertainty under project policy |
| Failing to record adjudication rationale | Decisions cannot be audited or learned from | Preserve evidence and decision history |
| Reporting a biased targeted sample as representative | Batch quality is misestimated | Distinguish targeted review from probability sampling |

## 17. Practical labs: expected evidence and submission standards

A strong submission should be reproducible and traceable. For every lab, include:

- Project or synthetic dataset identifier.
- Guideline and schema version.
- Annotation unit and source frame or time range.
- Review method and sampling approach.
- Findings with evidence.
- Metric definitions and calculation units where used.
- Decision and rationale.
- Any uncertainty or limitation.
- Reviewer and revision information.

Do not report a metric without stating what was measured. For example, “IoU = 0.82” is incomplete unless the reader knows whether it refers to boxes or masks, how instances were matched and what sample was evaluated.

## 18. Knowledge check

Answer each question before consulting the answer key.

1. What is the main distinction between QA and QC?
2. Why should acceptance criteria be defined before annotation production?
3. Why can a high average quality score fail to justify release?
4. What is the difference between random, stratified and risk-based sampling?
5. Which tracking metric family can help assess identity continuity, and why is detection quality alone insufficient?
6. What does temporal IoU compare?
7. When is Cohen's kappa an appropriate agreement measure?
8. Why does automated schema validation not prove semantic correctness?
9. What should an adjudicator do when the source video does not support a confident identity decision?
10. Why should a reviewer inspect adjacent frames after correcting a track or action boundary?
11. What is root cause analysis intended to achieve?
12. Name three privacy or ethics safeguards relevant to video annotation QA.

### Answer key

1. QA focuses on preventing defects through process, guideline and training design; QC inspects outputs to identify defects and determine acceptance.
2. Predefined criteria make decisions consistent, measurable and fair. They prevent reviewers from changing the rules after seeing results.
3. An average can conceal a critical defect, such as a wrong source video, broken identity chain or invalid required reference. Guardrails must be satisfied independently.
4. Random sampling supports broader estimation; stratified sampling ensures coverage of defined groups; risk-based sampling concentrates effort on areas more likely to fail or more consequential.
5. IDF1 and HOTA are useful identity/association measures, while MOTA combines detection errors and identity switches. Detection quality alone cannot show whether the same identity was maintained across time.
6. Temporal IoU compares the overlap of predicted and reference time intervals relative to their union.
7. Cohen's kappa is commonly appropriate for two annotators assigning categorical labels to the same items under a suitable design.
8. A schema validator can check types, ranges and references, but it cannot reliably decide whether the label matches what the video actually shows.
9. The adjudicator should apply the project's uncertainty policy, document the evidence and rationale, and avoid inventing continuity.
10. A local correction may affect track continuity, adjacent intervals, linked events or neighbouring frame references.
11. Root cause analysis identifies why a defect occurred so corrective actions can reduce recurrence rather than merely repairing one record.
12. Examples include using authorised footage, restricting access, following retention rules, avoiding unsupported identity or sensitive-trait inference, and keeping review notes factual.

## 19. Completion checklist

Before considering this lesson complete, confirm that you can:

- [ ] Explain QA, QC, calibration and adjudication.
- [ ] Write acceptance criteria and release guardrails.
- [ ] Classify defects by severity and impact.
- [ ] Review boxes, labels, tracks, masks, events and temporal intervals.
- [ ] Explain the purpose and limitations of IoU, AP/mAP, MOTA, IDF1, HOTA, tIoU, ADE and FDE.
- [ ] Choose an appropriate agreement measure for a task.
- [ ] Design a reproducible sampling plan.
- [ ] Record disagreements and adjudication decisions.
- [ ] Validate temporal, spatial and relational references.
- [ ] Identify root causes and propose corrective actions.
- [ ] Apply privacy and evidence-discipline safeguards.

## 20. Completion criteria

A learner is ready to progress when they can review a synthetic video annotation batch, identify and classify its defects, select appropriate metrics, explain the limits of the sample, document an adjudication decision and justify a batch acceptance or rework recommendation.

The learner should be able to distinguish a defect in the annotation from a gap in the guideline or a limitation in the source video. They should also be able to explain why a technically valid file is not necessarily a correct dataset.

## 21. Further reading and reference topics

Use current official documentation and project-specific specifications when implementing these methods.

- MOTChallenge evaluation resources and tracking metric definitions.
- HOTA: Higher Order Tracking Accuracy research and evaluation documentation.
- COCO evaluation protocol for object detection and segmentation.
- Scikit-learn documentation for Cohen's kappa and related agreement measures.
- Video annotation platform documentation for review queues, consensus workflows and audit logs.
- Dataset schema documentation for the specific project format, including frame indexing, coordinate conventions and temporal interval rules.
- Data protection and research ethics guidance applicable to the source material and jurisdiction.

Always verify metric implementations and dataset conventions before comparing results across projects.

---

**End of Module 06, Lesson 08.**

**Next lesson:** Module 06, Lesson 09 — Video Annotation Tools, Formats and Dataset Preparation.
