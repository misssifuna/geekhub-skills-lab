# Module 10, Lesson 07 — Case Studies, Work Samples and Technical Presentation

## Lesson purpose

A portfolio helps a reviewer find evidence. A case study explains that evidence. A work sample lets the reviewer inspect a specific capability. A technical presentation brings the reasoning together and allows the practitioner to defend decisions, methods and limitations.

These are related but different professional communication tasks. A portfolio may contain several projects; each project may have a case study; each case study may link to selected work samples; and a presentation may guide an audience through one project in a structured, time-limited way.

This lesson develops the practical skill of turning annotation work into clear, technically credible demonstrations. It focuses on the anatomy of a case study, selection and preparation of work samples, technical explanation, visual communication, reproducibility, metric interpretation, and answering review questions. The previous lesson addressed portfolio architecture and curation; this lesson concentrates on the quality of the individual project story and its supporting evidence.

All worked examples use fictional or synthetic material. Do not publish private client, employer, learner or platform data without explicit authority and appropriate review.

## Learning outcomes

By the end of this lesson, you should be able to:

1. Distinguish a portfolio entry, case study, work sample and technical presentation.
2. Structure a case study around context, decisions, methods, evidence and limitations.
3. Select representative work samples that demonstrate a defined skill.
4. Prepare safe, readable examples across text, image, audio, video and LLM evaluation tasks.
5. Explain annotation guidelines, schemas, edge cases and adjudication decisions.
6. Present validation and quality results with appropriate denominators and caveats.
7. Design tables, diagrams, screenshots and charts that clarify rather than decorate.
8. Make technical artefacts understandable and reproducible.
9. Present individual contributions accurately in collaborative work.
10. Deliver a concise technical walkthrough and respond to reviewer questions professionally.

## 1. Four related professional outputs

These terms are often used interchangeably, but they serve different purposes.

| Output | Main question it answers | Typical contents |
|---|---|---|
| Portfolio entry | What work should I inspect? | Project summary, role, modality, links and evidence level |
| Case study | What happened, why and what did you learn? | Context, scope, method, decisions, quality evidence, results and limitations |
| Work sample | Can you perform this specific task? | A small representative output, rubric, schema, code or annotated example |
| Technical presentation | Can you explain and defend the work? | Narrative, selected visuals, evidence, trade-offs and questions |

A case study is not a marketing testimonial. It is a documented account of a project. A work sample is not necessarily a complete project; it is a deliberately selected demonstration of a specific skill. A presentation is not a slide version of every repository file. It is a guided explanation for a particular audience and time limit.

The same project can support all four outputs, but each should have a distinct purpose.

## 2. Start with the audience and the decision they must make

Before writing a case study or preparing a sample, identify who will inspect it and what they need to understand.

Possible audiences include:

- A recruiter screening for relevant experience.
- A hiring manager evaluating role readiness.
- A client assessing whether you understand a task brief.
- A quality lead reviewing annotation judgement.
- A technical reviewer inspecting a schema or validation method.
- A training assessor evaluating learning outcomes.
- A collaborator deciding whether your work can be integrated into a larger workflow.

Ask three questions:

1. What does this audience already know?
2. What evidence will help them assess the work?
3. What decision or next step should the presentation support?

A recruiter may need a short explanation and a link to the strongest artefacts. A technical reviewer may need the schema, sample records, validation rules and edge-case reasoning. A client may need to understand deliverables, assumptions, quality controls and risks.

Do not make every audience read the same dense explanation. Prepare a concise overview with deeper technical material available through links or appendices.

## 3. The case-study narrative

A strong case study follows a logical chain. One useful structure is:

1. Project title and context.
2. Problem or task.
3. Objective and success criteria.
4. Scope, exclusions and constraints.
5. Data source and permissions.
6. Your role and contribution.
7. Annotation design and method.
8. Workflow and tools.
9. Difficult decisions and edge cases.
10. Quality assurance and validation.
11. Results and interpretation.
12. Limitations and residual risks.
13. Lessons and next steps.
14. Links to safe work samples and supporting artefacts.

The order may change for the audience, but the essential logic should remain. A reviewer should be able to tell what was attempted, what was done, what evidence exists and what conclusions are justified.

### A concise case-study opening

A useful opening can fit into a short paragraph:

> This simulated project examined how to classify short service-feedback messages using a documented label taxonomy. I prepared a synthetic dataset, applied the guideline, produced structured labels and reviewed the output with schema and quality checks. The case study demonstrates a controlled practice workflow; it does not claim production performance or represent real customer data.

This opening gives the reader context, method, evidence and a boundary on interpretation.

## 4. Write the problem statement precisely

Avoid vague openings such as “The project was about improving data quality.” Explain the actual annotation problem.

A useful problem statement identifies:

- The input material.
- The task to be performed.
- The intended output.
- The user or downstream purpose, if known.
- The main challenge or uncertainty.

Example:

> The practice task was to assign one primary category to each synthetic service-feedback message. The challenge was to distinguish a complaint about delayed service from a complaint about poor communication when a message mentioned both.

This is more informative than saying “We annotated customer feedback.” It gives the reader a concrete decision to look for in the examples.

Do not invent a downstream use case. If the project was only an exercise, say that it was designed to practise a workflow rather than claiming it was deployed to support a real business decision.

## 5. Define scope, exclusions and constraints

A case study must show what was and was not included. Scope prevents readers from interpreting a narrow exercise as a universal demonstration.

Record:

- Number and type of items.
- Modality and language, where relevant.
- Label set or task schema.
- Annotation unit: document, sentence, span, frame, segment, event or response.
- Included fields and attributes.
- Excluded tasks.
- Time or tooling constraints.
- Whether the data was synthetic, licensed or authorised.
- Whether work was individual or collaborative.

Example scope statement:

| Element | Definition |
|---|---|
| Dataset | 60 synthetic service-feedback records |
| Modality | Short text |
| Task | One primary category per record |
| Labels | Delivery, communication, product, billing, positive feedback, other |
| Unit | One complete message |
| Excluded | Multi-label classification and sentiment intensity |
| Output | Structured JSONL records |
| Context | Simulated learning project |

A clear exclusion is not a weakness. It makes the claim more precise.

## 6. Explain your role and contribution

In collaborative work, distinguish team outcomes from personal contribution.

Use verbs that describe your actual actions:

- Designed the task brief.
- Drafted or revised annotation guidelines.
- Prepared synthetic practice records.
- Applied labels to assigned records.
- Built validation checks.
- Conducted independent review.
- Adjudicated disagreements.
- Prepared the report.
- Coordinated workflow or handoff.

If several people contributed, name the division of responsibility where disclosure is permitted. Do not imply that you personally completed work performed by another person.

A useful contribution statement has three parts:

1. **Owned:** what you were accountable for.
2. **Contributed:** what you supported with others.
3. **Not performed:** any important task outside your role.

For example:

> I designed the synthetic task and schema, annotated the assigned practice records, wrote structural validation checks and prepared the summary report. A second reviewer independently checked a sample. I did not deploy the dataset to a production system.

This is more credible than claiming “I managed the entire AI pipeline” when the project was a bounded annotation exercise.

## 7. Describe the data and its provenance

Data provenance helps a reviewer understand whether the work can be trusted and lawfully inspected.

Include:

- Data origin and collection method.
- Whether records are synthetic, public-domain, licensed or authorised.
- Any transformations or filtering.
- Inclusion and exclusion criteria.
- Data version and date.
- Relevant licence or permission.
- Privacy and security precautions.
- Known representational limitations.

For synthetic data, say how it was created at a high level and what it was designed to represent. Do not claim that synthetic records reproduce the statistical properties of a real population unless that has been evaluated.

For public or licensed data, link to the source and state the relevant terms accurately. A citation is not a substitute for permission to redistribute. If redistribution is not allowed, show only what the licence permits or use a synthetic replacement.

Never reveal source records that could identify individuals or disclose confidential business information.

## 8. Explain the annotation design

A technically useful case study makes the annotation logic visible.

Describe:

- The annotation objective.
- The unit of annotation.
- The taxonomy or label set.
- Definitions and inclusion/exclusion rules.
- Decision hierarchy or precedence rules.
- Treatment of ambiguous or multi-label cases.
- Missing, invalid or out-of-scope cases.
- Uncertainty and escalation procedures.
- Guideline version used.

A short excerpt is often sufficient if it illustrates an important decision. Link to the full guideline when it is safe to publish.

### Example: category precedence

Suppose a synthetic message says:

> “The delivery arrived late, and nobody informed me about the delay.”

The message contains both a delivery issue and a communication issue. If the task requires one primary category, the guideline must explain which concern takes precedence. The annotator should apply the documented rule, not invent a preference at the moment of annotation.

A case study should show:

- The relevant guideline rule.
- The selected label.
- The reason the rule applies.
- Any alternative considered.
- Whether the case required review.

This demonstrates judgement and consistency more effectively than a list of label names.

## 9. Show the workflow from input to output

Describe the process at a level that another practitioner can follow.

A typical annotation workflow may include:

1. Inspect task instructions and data package.
2. Confirm schema and guideline versions.
3. Profile the input and identify invalid records.
4. Pilot the task on a small sample.
5. Resolve unclear instructions and update the guideline.
6. Annotate the assigned batch.
7. Run structural and rule-based validation.
8. Conduct human review.
9. Record disagreements and adjudication decisions.
10. Correct approved issues.
11. Re-run validation.
12. Package the final output and report.

A flow diagram can make the sequence easier to understand, but do not omit important decision points. Show where escalation, review or rework can occur.

State the tools actually used and what they did. For example, “Python was used to check required fields and permitted labels” is more useful than “Python used.”

Do not claim that an automated check verified semantic correctness if it only checked JSON syntax.

## 10. Present work samples as deliberate demonstrations

A work sample should prove one or more specific capabilities. It should be small enough to inspect and large enough to show the relevant pattern.

A sample should answer:

- What skill is being demonstrated?
- What is the input?
- What output was expected?
- Which rule or method was applied?
- Why is this example representative?
- What should a reviewer notice?
- What does the sample not establish?

A useful work-sample card contains:

- Title.
- Skill demonstrated.
- Context and experience label.
- Input/output description.
- Method or rule.
- Evidence link.
- Limitations.

Do not publish a random sample simply because it looks attractive. Select examples that illustrate ordinary cases, edge cases and quality decisions.

## 11. Select representative examples, not only perfect examples

A credible work sample set should show the range of decisions required by the task.

Consider including:

- A straightforward positive example.
- A difficult boundary case.
- An ambiguous or incomplete example.
- An invalid or out-of-scope example.
- A corrected example after review.
- A case where uncertainty was escalated.

The purpose is not to showcase mistakes for their own sake. It is to demonstrate how you recognise, handle and document them.

If you show a before-and-after example, explain the reason for the correction. Preserve version history or a review note where appropriate. Never silently alter the record in a way that hides a material quality issue.

## 12. Technical presentation for text annotation

A text annotation sample can include:

- Original synthetic text.
- Annotation unit or span boundaries.
- Label and entity type.
- Character or token offsets, if relevant.
- Guideline rule.
- Structured output.
- Validation result.

Example:

~~~json
{
  "record_id": "SYN-014",
  "text": "The delivery arrived late.",
  "label": "delivery",
  "review_status": "accepted",
  "guideline_version": "1.2"
}
~~~

For named entity recognition, show the exact span and explain offset conventions. Clarify whether offsets are character-based or token-based and whether the end index is inclusive or exclusive.

For classification, explain whether labels are mutually exclusive or multi-label. For sentiment or emotion, distinguish the task definition from ordinary-language assumptions. A label should follow the guideline, not the annotator's personal reaction.

A readable sample should not expose real personal information. Use synthetic text that does not reproduce distinctive private statements.

## 13. Technical presentation for image annotation

An image annotation sample may demonstrate:

- Image identifier and provenance.
- Class label.
- Bounding-box coordinates.
- Polygon or mask boundaries.
- Keypoints or landmarks.
- Occlusion and truncation attributes.
- Instance identity.
- Annotation format and coordinate convention.
- Visual QA checks.

A screenshot can help a reviewer see the geometry, but include a machine-readable sample or a clear description of the coordinate system where permitted.

Explain whether coordinates are pixel-based or normalised, the origin point, image dimensions and box convention. A box with correct-looking values can still be wrong if the coordinate convention is misunderstood.

For segmentation, explain how boundaries were treated around occlusion, shadows, transparent objects or overlapping instances. Include a difficult example if it demonstrates a meaningful decision.

Do not publish copyrighted images or photographs of identifiable people unless the use and disclosure are authorised. Synthetic diagrams or appropriately licensed imagery can demonstrate the method.

## 14. Technical presentation for audio annotation

Audio work samples can demonstrate:

- A short permitted audio excerpt or a synthetic substitute.
- Transcript and verbatim conventions.
- Segment start and end times.
- Speaker identifiers.
- Non-speech vocalisations.
- Disfluencies and uncertainty markers.
- Environmental sound labels.
- Confidence or review status, if defined.

If an audio excerpt cannot be redistributed, do not embed it. Provide a synthetic example, a schematic timeline or a description of the annotation structure instead.

Explain timestamp precision and the rules for segment boundaries. If speaker identity is uncertain, show how the uncertainty is represented rather than inventing a speaker label.

For transcription, distinguish inaudible speech from silence, non-speech sounds and unintelligible speech according to the task's conventions. A transcript should not be silently cleaned if the task requires verbatim transcription.

## 15. Technical presentation for video annotation

Video work samples can demonstrate temporal and spatial consistency.

Potential artefacts include:

- A small permitted frame sequence.
- Frame timestamps or frame indices.
- Object bounding boxes or segmentation.
- Persistent track identifiers.
- Temporal segment boundaries.
- Action or event labels.
- Occlusion and reappearance handling.
- Track continuity checks.

A sequence is often more informative than one isolated frame. Explain how an object retains identity across frames and what happens when it becomes temporarily occluded.

If you cannot publish the source video, use a synthetic storyboard or a diagram with fictional objects. Clearly label the substitute as illustrative rather than as an actual source sample.

Do not expose identifiable people, private locations or restricted footage. Check the rights for every frame and derived image, not only the original video file.

## 16. Technical presentation for LLM evaluation

An LLM evaluation sample should show the evaluation task, not merely a model response and a star rating.

Include, where relevant:

- User prompt or task instruction.
- Model response, if disclosure is permitted.
- Evaluation rubric and dimensions.
- Evidence supporting each score.
- Preference rationale for pairwise comparison.
- Factuality or groundedness assessment.
- Safety or refusal assessment.
- Tool-use trace summary, where permitted.
- Annotator uncertainty and adjudication.

A good evaluation explanation distinguishes dimensions. A response can be helpful but factually incorrect, safe but incomplete, or well formatted but non-compliant with an instruction.

Do not publish proprietary prompts, private model outputs, benchmark items or confidential platform instructions. Use original synthetic examples when the source material is restricted.

## 17. Explain difficult decisions and edge cases

The most valuable technical explanations often concern cases where the correct action was not obvious.

A structured decision note can include:

| Field | What to record |
|---|---|
| Case ID | Safe sample identifier |
| Issue | What made the case difficult |
| Applicable rule | Guideline section and version |
| Options considered | Plausible labels or actions |
| Decision | Selected outcome |
| Rationale | Why the rule supports it |
| Review | Whether escalation or adjudication occurred |
| Follow-up | Whether the guideline needed clarification |

Avoid presenting subjective preference as a formal rule. If the guideline did not resolve the issue, say so and explain whether the case was escalated or excluded pending clarification.

A useful case study can show one initial disagreement, the evidence considered and the final adjudicated outcome. Do not invent consensus or hide unresolved disagreement.

## 18. Present quality evidence and metrics responsibly

Quality evidence should be connected to the task and method. Use the quality framework developed in Lesson 05.

Potential measures include:

- Required-field completeness.
- Schema validity.
- Label validity.
- Duplicate rate.
- Review defect rate.
- Correction rate.
- Agreement rate.
- Precision, recall or F1 where a suitable reference exists.
- Inter-annotator agreement where the design supports it.
- Adjudication frequency.
- Rework volume.

For each metric, define the unit and denominator.

Example:

> In the reviewed sample of 20 records, 18 passed the specified structural checks on the first validation run. The observed first-pass structural pass rate was 90% (18/20). This is a result for the reviewed sample and those checks only; it does not measure semantic accuracy or establish performance across all records.

This wording avoids turning a narrow validation result into a broad quality claim.

### Avoid misleading charts

A chart should help the audience answer a question. Use a table when exact values and definitions matter. Use a chart when comparison or trend is easier to understand visually.

For every chart:

- Give it a descriptive title.
- Label axes and units.
- Identify the sample or time period.
- Include the denominator where relevant.
- Avoid truncated axes that exaggerate small differences.
- Distinguish missing values from zero.
- Explain important limitations in accompanying text.

Do not use decorative pie charts for categories when a simple table is clearer. Do not compare metrics calculated with different definitions as if they were equivalent.

## 19. Explain validation and review boundaries

Technical reviewers need to know what was checked and what remains a human judgement.

Separate validation layers:

- **Structural validation:** format, required fields and data types.
- **Schema validation:** permitted fields, types, ranges and enumerations.
- **Relational validation:** IDs, references and cross-record consistency.
- **Semantic validation:** whether the label or content makes sense under the guideline.
- **Human review:** contextual judgement and edge cases.
- **Release review:** completeness, permissions, version and handoff.

A successful structural check does not establish that an annotation is correct. A human review sample does not establish that every unreviewed record is error-free.

A case study should name the checks performed and state which were not performed.

## 20. Make technical artefacts reproducible

A reviewer should be able to inspect the work without needing private credentials or an undocumented environment.

For a code or validation sample, include:

- Purpose and expected input.
- Supported file format.
- Dependencies and versions, where relevant.
- How to run the check.
- Expected output.
- Example result.
- Known limitations.
- Test or fixture data that is safe to share.

For data samples, include:

- Data dictionary.
- Schema version.
- Label definitions.
- Sample size and selection method.
- Provenance and licence note.
- Clear distinction between sample and full dataset.

Do not include secrets in code examples. Use environment variables or placeholders in documentation, and never publish a real token.

A sample script should do what its documentation says. If it checks required fields but not label correctness, describe it as a structural check.

## 21. Use visuals to clarify technical reasoning

Visuals can reduce explanation time, but each visual should have a purpose.

Useful visual types include:

- Workflow diagrams for process sequence.
- Schema diagrams for data relationships.
- Annotated screenshots for interface-specific decisions.
- Timelines for audio and video segments.
- Tables for label definitions and metric values.
- Confusion matrices for classification error patterns.
- Bar charts for comparable category counts.
- Before-and-after panels for documented corrections.

Every visual needs a caption that explains what the viewer should notice. Add alternative text for meaningful images and do not rely on colour alone.

Keep diagrams simple. Avoid crowded screenshots, tiny text, decorative icons that carry no meaning and complex charts without interpretation.

If a visual contains real source data, check its permission and privacy status. Screenshots can expose browser tabs, account names, file paths, notifications, IDs and metadata. Inspect the entire image before sharing.

## 22. Prepare a technical presentation

A short presentation should have a beginning, middle and end.

A suggested 8-slide structure:

1. **Title and project context:** identify the task and experience level.
2. **Problem and objective:** explain the annotation need and success criteria.
3. **Scope and data:** describe the dataset, source and limitations.
4. **Method:** show the taxonomy, guideline and workflow.
5. **Work sample:** walk through a representative annotation decision.
6. **Quality evidence:** explain validation, review and any metrics.
7. **Limitations and lessons:** identify what remains uncertain and what you would improve.
8. **Summary and questions:** restate the evidence and invite discussion.

For a five-minute presentation, use fewer slides and focus on one strong example. For a longer technical review, provide an appendix or linked repository rather than filling every slide with small text.

A useful time allocation for a ten-minute walkthrough is:

| Segment | Approximate time |
|---|---:|
| Context and objective | 1 minute |
| Scope and data | 1 minute |
| Method and workflow | 2 minutes |
| Work sample and decisions | 2 minutes |
| Quality evidence | 2 minutes |
| Limitations and reflection | 1 minute |
| Summary | 1 minute |

Adjust the timing to the actual audience and instructions. Never exceed a formal presentation limit simply to show every artefact.

## 23. Prepare for technical questions

A reviewer may ask questions that test whether you understand your own work.

Prepare to answer:

- Why did you choose this annotation unit?
- How did you define the labels?
- What happened when two labels appeared plausible?
- How did you treat missing or ambiguous content?
- How did you validate the output?
- What does the reported metric actually measure?
- How was the review sample selected?
- What would change if the dataset doubled in size?
- What risks arise if this output is used downstream?
- Which parts did you personally complete?
- What would you do differently next time?

Use a clear answer structure:

1. Answer the question directly.
2. State the relevant rule or evidence.
3. Explain the decision.
4. Acknowledge limitations or uncertainty.
5. Identify a reasonable next step if needed.

If you do not know, say so. Explain how you would investigate rather than guessing. Professional confidence includes knowing the boundary of your evidence.

## 24. Common presentation failures

| Failure | Why it causes problems | Better practice |
|---|---|---|
| Describing the project without showing an example | The audience cannot inspect the method | Include a representative, safe work sample |
| Showing outputs without the task definition | The meaning of labels is unclear | Explain the guideline and annotation unit |
| Hiding edge cases | The work appears less rigorous | Explain a difficult decision and its rationale |
| Reporting metrics without denominators | The result cannot be interpreted | State numerator, denominator and method |
| Calling structural validity accuracy | The claim exceeds the check | Name the exact validation layer |
| Overloading slides with text | The audience cannot follow the narrative | Use concise slides and linked appendices |
| Showing confidential screenshots | Creates disclosure and security risk | Redact carefully or use synthetic examples |
| Claiming team work as individual work | Misrepresents contribution | Identify owned and shared responsibilities |
| Avoiding limitations | Reduces trust | State boundaries and residual uncertainty |
| Using a polished visual with no source details | Makes the result hard to verify | Add provenance, version and method |

## 25. Worked example: presenting the synthetic Service Feedback project

This example uses the same 60-record synthetic Service Feedback Annotation project used in earlier lessons. It is a fictional practice project, not a real client engagement.

### A. Case-study summary

**Title:** Service Feedback Annotation and Quality Review

**Context:** Simulated practice project using 60 fictional short feedback messages.

**Objective:** Apply a documented primary-category taxonomy and produce structured annotation records suitable for review.

**Scope:** One primary label per record. Multi-label classification and sentiment intensity are outside scope.

**Method:** Prepare synthetic records, apply the guideline, generate structured output, run schema and rule checks, review selected records and document limitations.

**Role:** State the work actually completed by the learner. In an individual practice version, the learner may have designed the exercise and completed all practice annotations. If a second reviewer was not involved, do not claim independent review.

**Evidence:** Project brief, guideline, schema, safe sample, validation output, QA note and limitations register.

### B. Example work sample

~~~json
{
  "record_id": "SYN-014",
  "text": "The delivery arrived late.",
  "label": "delivery",
  "guideline_version": "1.2",
  "review_status": "accepted"
}
~~~

The example demonstrates a simple single-label record. It does not establish performance on ambiguous, multi-label or production data.

### C. Example edge-case note

**Case:** “The delivery arrived late, and nobody informed me about the delay.”

**Issue:** Both delivery and communication concerns are present.

**Decision method:** Apply the task's documented primary-category precedence rule. If no such rule exists, flag the case for clarification rather than inventing one.

**Evidence to include:** The relevant guideline excerpt, the selected label once resolved, and the rationale or adjudication note.

### D. Example technical presentation narrative

> This was a simulated text annotation project using 60 synthetic service-feedback records. The task was to assign one primary category to each message under a defined taxonomy. I documented the scope, prepared the sample data, applied the guideline and checked the structured output. The validation evidence shows which structural and rule checks were run. A difficult case involved a message containing both a delivery and communication issue; the correct treatment depends on the documented precedence rule. The project demonstrates a bounded practice workflow, not production accuracy or client delivery.

### E. What a reviewer should be able to inspect

- A clear statement that the data is synthetic.
- The task definition and scope.
- The taxonomy and guideline version.
- A small annotated sample.
- The schema and validation method.
- A quality summary with defined denominators, if metrics are reported.
- A limitation statement.
- A clear account of personal contribution.

The reviewer should not need to accept unsupported claims. The evidence should allow them to understand the process and decide what it demonstrates.

## 26. Eight practical labs

These labs are for later practice in the GeekHub Skills Lab environment. For now, read the requirements and expected outputs. Use synthetic or properly licensed data.

### Lab 1 — Write a complete case-study brief

**Objective:** Turn a completed practice project into a structured case-study plan.

**Tasks:**
1. Select a project with safe, inspectable artefacts.
2. Write the problem statement.
3. Define objectives, scope and exclusions.
4. Record data provenance and permissions.
5. Describe your role and contribution.
6. List the methods, quality checks and limitations.
7. Map each major claim to evidence.

**Deliverables:** Case-study outline, evidence map and scope statement.

**Success criteria:** The outline is accurate, complete enough to review and does not overstate the project.

### Lab 2 — Select and annotate representative work samples

**Objective:** Build a small sample set that demonstrates a task's range.

**Tasks:**
1. Select a safe dataset or create synthetic examples.
2. Identify ordinary, ambiguous, invalid and corrected cases.
3. Choose three to five representative records.
4. Explain why each was selected.
5. Link each sample to a guideline rule.
6. Record what each sample does not prove.

**Deliverables:** Work-sample pack and selection rationale.

**Success criteria:** Each sample has a defined purpose, sufficient context and no unresolved disclosure risk.

### Lab 3 — Present a difficult annotation decision

**Objective:** Demonstrate consistent reasoning on an edge case.

**Tasks:**
1. Identify a case with at least two plausible interpretations.
2. Find the applicable guideline rule.
3. Record alternatives considered.
4. Explain the decision or escalation.
5. Document any guideline gap.
6. Prepare a concise decision note.

**Deliverables:** Edge-case decision record and supporting guideline excerpt.

**Success criteria:** The decision follows documented rules or is transparently escalated.

### Lab 4 — Prepare a modality-specific technical sample

**Objective:** Demonstrate a specific annotation capability.

**Tasks:**
1. Choose text, image, audio, video or LLM evaluation.
2. Define the skill to demonstrate.
3. Prepare a small synthetic or authorised input.
4. Show the expected structured output.
5. Explain the relevant format conventions.
6. Include one quality check and one limitation.

**Deliverables:** Modality-specific sample and technical explanation.

**Success criteria:** The sample demonstrates the named skill and is understandable without private context.

### Lab 5 — Explain a quality metric

**Objective:** Present a metric without overstating its meaning.

**Tasks:**
1. Select a metric from a documented practice report.
2. Identify numerator, denominator and eligible sample.
3. Describe how the sample was selected.
4. State the method and reference standard, if any.
5. Explain what the metric measures and excludes.
6. Write a two-sentence interpretation with limitations.

**Deliverables:** Metric definition card and interpretation.

**Success criteria:** The statement is numerically correct and does not imply unsupported generalisation.

### Lab 6 — Create a technical presentation

**Objective:** Build a concise presentation for a defined audience.

**Tasks:**
1. Select a target audience and presentation duration.
2. Draft the narrative using the eight-slide structure.
3. Choose one work sample.
4. Add a workflow or schema visual where useful.
5. Present quality evidence and limitations.
6. Check readability, accessibility and disclosure safety.
7. Rehearse within the time limit.

**Deliverables:** Slide outline or deck, speaker notes and review checklist.

**Success criteria:** The presentation has a clear narrative, credible evidence and fits the allotted time.

### Lab 7 — Conduct a reproducibility review

**Objective:** Make the technical sample independently inspectable.

**Tasks:**
1. Ask a reviewer unfamiliar with the project to inspect the repository.
2. Have them locate the input, guideline, schema and output.
3. Ask them to follow the validation instructions.
4. Record missing dependencies, unclear terms and broken links.
5. Correct the documentation.
6. Record the version and review outcome.

**Deliverables:** Reproducibility checklist, issue log and updated documentation.

**Success criteria:** A reviewer can follow the documented process using only the permitted public materials.

### Lab 8 — Deliver and defend a project walkthrough

**Objective:** Explain and defend a case study under realistic review conditions.

**Tasks:**
1. Prepare a five- to ten-minute walkthrough.
2. State context, role, scope and method.
3. Demonstrate one work sample.
4. Explain one edge case and one quality result.
5. State limitations and next steps.
6. Invite questions.
7. Record questions you could not answer and identify how to investigate them.

**Deliverables:** Presentation, question log and reflection.

**Success criteria:** The walkthrough is clear, honest, evidence-based and appropriately bounded.

## 27. Knowledge check — 15 questions

Choose the best answer. The explanations follow the questions.

**1. What is the main purpose of a case study?**

A. To advertise a tool.

B. To explain the project context, decisions, methods, evidence and limitations.

C. To replace the underlying work samples.

D. To claim that a practice project was production work.

**2. Which statement best distinguishes a work sample from a case study?**

A. A work sample demonstrates a specific capability; a case study explains the broader project.

B. A work sample must always be a screenshot.

C. A case study cannot include metrics.

D. They are identical.

**3. What should a project problem statement identify?**

A. Only the tools used.

B. Input, task, intended output and relevant challenge.

C. The learner's personal opinion of the project.

D. A guaranteed business benefit.

**4. Why should a case study state exclusions?**

A. To make the project appear larger.

B. To hide unfinished work.

C. To define the boundaries of what the evidence can support.

D. To avoid describing the method.

**5. In collaborative work, what should a contribution statement do?**

A. Claim the entire team result.

B. Distinguish owned, shared and unperformed work.

C. Omit the names of all tools.

D. Describe only the final outcome.

**6. Which is the strongest edge-case explanation?**

A. “I chose this label because it felt right.”

B. “The case was difficult, so I skipped it.”

C. “I applied the documented precedence rule, recorded the rationale and escalated it if the rule did not resolve the case.”

D. “The model probably knows.”

**7. What does a successful JSON schema check establish?**

A. Every label is semantically correct.

B. The output conforms to the checked structural rules.

C. The dataset is unbiased.

D. Every record has been reviewed by a human.

**8. What is a good representative work-sample set?**

A. Only easy examples.

B. Only examples that make the annotator look perfect.

C. A deliberate selection showing ordinary cases, relevant edge cases and quality decisions.

D. A complete private client dataset.

**9. Which information is essential when reporting a rate?**

A. A decorative chart.

B. Numerator, denominator, method and sample scope.

C. The author's confidence alone.

D. The name of the software.

**10. What should you do if an audio or video source cannot be redistributed?**

A. Publish it because it is only a short excerpt.

B. Use it privately in a public presentation.

C. Use an authorised alternative or a clearly labelled synthetic illustration.

D. Remove the source attribution.

**11. What makes a technical visual useful?**

A. It has many colours.

B. It clarifies a specific point and includes enough context to interpret it.

C. It replaces all written explanation.

D. It contains as much text as possible.

**12. What should a reproducible technical sample include?**

A. A private access token.

B. Undocumented dependencies.

C. Purpose, inputs, versions, instructions, expected output and limitations.

D. Only a screenshot of the result.

**13. What is the best response when a reviewer asks a question you cannot answer?**

A. Guess confidently.

B. Change the subject.

C. Acknowledge the gap and explain how you would investigate it.

D. Invent a metric.

**14. Which presentation structure is most useful for a short technical walkthrough?**

A. Tool logos, certificates and a closing slogan.

B. Context, objective, scope, method, sample, quality evidence, limitations and questions.

C. Every file in the repository, read aloud.

D. Results without explaining the task.

**15. What is the most important principle when presenting a simulated project?**

A. Make it sound like a client engagement.

B. Hide that the data is synthetic.

C. Label the context accurately and explain what the evidence does and does not demonstrate.

D. Avoid mentioning limitations.

## 28. Knowledge-check answer key and explanations

1. **B — Explain the project and its evidence.** A case study connects the task, decisions, methods, results and limitations so the audience can assess the work.

2. **A — Sample versus project narrative.** A work sample focuses on a specific capability. A case study places that capability within the wider project context.

3. **B — Define input, task, output and challenge.** This gives the reader a concrete understanding of what the annotation work involved.

4. **C — Bound the claim.** Exclusions prevent readers from assuming that a narrow task demonstrated broader capabilities.

5. **B — Attribute work accurately.** Clear contribution statements prevent team outcomes from being misrepresented as individual work.

6. **C — Apply and document the rule.** A defensible decision follows the guideline, records its rationale and escalates unresolved ambiguity.

7. **B — Structural conformance only.** Schema validation checks defined structural constraints. It does not establish semantic correctness, fairness or complete human review.

8. **C — Show the meaningful range.** Representative samples should illustrate the task's ordinary and difficult decisions without exposing protected data.

9. **B — Define the calculation.** Numerator, denominator, method and sample scope are necessary to interpret a rate responsibly.

10. **C — Respect source restrictions.** A synthetic or authorised substitute can demonstrate the method without redistributing protected source material.

11. **B — Clarify a point.** A visual should make a process, relationship or result easier to understand and should be interpretable on its own with a caption.

12. **C — Make inspection possible.** A reviewer needs to know what the sample does, how to inspect it and what its boundaries are.

13. **C — Be transparent and investigative.** Acknowledging uncertainty is more professional than inventing an answer. Explain the evidence or process needed to resolve it.

14. **B — Use a coherent technical narrative.** This sequence gives the audience enough context to understand and evaluate the evidence.

15. **C — Preserve the project context.** Simulated work is valuable when its nature is stated honestly and its claims remain within the evidence.

## 29. Lesson completion criteria

You have completed this lesson when you can:

- Explain the differences between a portfolio entry, case study, work sample and technical presentation.
- Write a precise problem statement and define project scope and exclusions.
- Describe data provenance, permissions and privacy controls.
- State your personal contribution accurately.
- Explain the annotation design, workflow and important edge cases.
- Select representative work samples for a defined capability.
- Present modality-specific technical evidence clearly.
- Interpret quality metrics with correct denominators and limitations.
- Distinguish structural validation from semantic review.
- Prepare a reproducible sample and a concise technical presentation.
- Answer reviewer questions without exaggerating or guessing.
- Identify what a practice project does and does not demonstrate.

A case study is ready to share when its claims are supported, its data and artefacts are safe to disclose, its methods are understandable, its results are accurately interpreted and its limitations are visible.

## 30. Glossary

- **Case study:** A structured explanation of a project, its context, decisions, methods, evidence and outcomes.
- **Contribution statement:** A description of the work personally owned, shared or not performed.
- **Edge case:** An example that challenges ordinary task rules or exposes ambiguity.
- **Metric denominator:** The total number of eligible observations used as the base of a calculation.
- **Reproducibility:** The ability to inspect or repeat a documented method with specified inputs and versions.
- **Representative sample:** A deliberately selected subset that illustrates relevant properties of a task; it is not automatically a statistically representative sample.
- **Technical walkthrough:** A guided explanation of a project and its evidence for a technical audience.
- **Work sample:** A selected artefact that demonstrates a defined capability.
- **Validation layer:** A category of checks, such as structural, schema, relational, semantic or human review.
- **Version provenance:** The record of which data, guideline, schema or tool version produced an artefact.

## 31. Further reading and reference points

Consult current primary documentation relevant to the actual project:

- The official specification for the data format used in the work sample.
- Documentation for the annotation tool and export format.
- GitHub guidance on repository documentation, version control and secret protection.
- Guidance from the dataset owner and applicable licence.
- Current privacy and data protection requirements in the relevant jurisdiction.
- Accessibility guidance such as the Web Content Accessibility Guidelines (WCAG).
- The official documentation for any evaluation metric or statistical method reported.

Do not treat a tutorial, blog post or slide deck as a substitute for the authoritative specification when exact format or metric behaviour matters.

## Final reflection

A strong technical presentation does not ask the audience to trust a confident speaker. It gives them enough context and evidence to understand the work, inspect important decisions and judge the limits of the conclusions.

Show the task. Explain the rule. Demonstrate the annotation. Describe the quality checks. State what remains uncertain. Give credit accurately. Protect the data.

When you can do those things clearly, your portfolio becomes more than a collection of files: it becomes a professional account of how you think and work.
