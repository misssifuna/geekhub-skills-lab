# Module 10, Lesson 01 — From Learning to Professional Practice: Project Selection, Scoping and Evidence

## Lesson purpose

We have reached the final module of the Professional Data Annotation & AI Data Operations course. Up to this point, we have studied the work: data preparation, text, image, audio, video and LLM annotation, quality, ethics, tools and production workflows.

Now we turn that knowledge into evidence.

This lesson introduces the transition from learning exercises to professional project work. You will learn how to select a suitable project, define its scope, identify the evidence needed to demonstrate competence and avoid the common mistake of presenting a collection of disconnected exercises as a professional portfolio.

The aim is not to pretend that a practice project is a paid client engagement. It is to produce a well-designed, honestly described project that demonstrates how you think, work, validate and communicate.

All examples in this lesson are synthetic. Do not use private client data, confidential platform tasks, personal records or restricted assessment material.

## Learning objectives

By the end of this lesson, you should be able to:

1. Explain the difference between a learning exercise, a portfolio project and a professional delivery.
2. Identify a project that is achievable, relevant and safe to demonstrate.
3. Convert a broad idea into a defined problem, scope and set of deliverables.
4. Match project complexity to available time, skills, tools and data.
5. Define measurable acceptance criteria and evidence of completion.
6. Identify data provenance, licensing, privacy and disclosure requirements.
7. Build a project evidence plan that demonstrates both technical and professional judgement.
8. Recognise exaggerated or misleading portfolio claims and replace them with defensible statements.
9. Create a project charter and initial risk register.
10. Prepare a project for the planning and execution lessons that follow.

## 1. The transition: learning, portfolio and professional delivery

These three contexts overlap, but they are not interchangeable.

### 1.1 Learning exercise

A learning exercise is designed primarily to practise a skill. It may be small, guided and intentionally narrow.

Examples:
- Label ten synthetic customer comments for sentiment.
- Draw bounding boxes around vehicles in a small image set.
- Transcribe a short licensed audio sample.
- Evaluate two model responses using a supplied rubric.

A learning exercise can be valuable even when it is not complete enough for a portfolio. Its purpose is practice and feedback.

### 1.2 Portfolio project

A portfolio project is a carefully selected and documented demonstration of competence. It should show the problem, method, decisions, artefacts, quality controls and limitations.

Examples:
- A text classification project with a taxonomy, annotation guide, labelled sample, validation checks and error analysis.
- A small image object-detection dataset with clear class definitions, bounding-box conventions and a quality report.
- An LLM response-evaluation project with a rubric, evidence notes, disagreement analysis and transparent limitations.

A portfolio project is not necessarily commercial work. It must simply be authentic, lawful to share and honestly represented.

### 1.3 Professional delivery

A professional delivery is work completed under an actual agreement, role or authorised organisational process. It may involve client requirements, service levels, confidentiality, security controls, acceptance procedures and commercial obligations.

A portfolio project can demonstrate readiness for professional work, but it does not become client experience merely because it looks polished.

### 1.4 The distinction in practice

| Dimension | Learning exercise | Portfolio project | Professional delivery |
|---|---|---|---|
| Primary purpose | Practise | Demonstrate competence | Meet an authorised requirement |
| Scope | Narrow | Coherent and bounded | Contractual or operational |
| Data | Training-safe | Shareable and authorised | Approved by data owner |
| Documentation | Helpful | Essential | Required by governance |
| Quality evidence | Feedback | Inspectable evidence | Formal acceptance evidence |
| Audience | Learner/instructor | Reviewer/employer/client | Receiving organisation |
| Claims | Learning completed | Work personally demonstrated | Work actually delivered |

The professional habit is to describe the context accurately. A self-directed synthetic project can be impressive without being misrepresented as paid work.

## 2. What makes a strong first portfolio project?

A strong first project is not necessarily the largest or most technically complex. It is one that can be completed to a high standard and explained clearly.

Use six selection tests.

### 2.1 Relevance

Does the project demonstrate a skill that appears in real annotation or AI data operations work?

Relevant skills include:
- Following detailed instructions.
- Applying a taxonomy consistently.
- Identifying entities or events.
- Recording evidence and uncertainty.
- Using structured data formats.
- Reviewing and correcting annotations.
- Validating outputs.
- Communicating limitations.

### 2.2 Feasibility

Can you complete the project with the time, data, equipment and tools available?

A project that requires hundreds of hours, expensive specialist software or inaccessible data is a poor first choice unless it is deliberately staged.

### 2.3 Demonstrability

Can another person inspect the output and understand what you did?

If the project depends on hidden platform state, private data or an undocumented process, it may be difficult to demonstrate responsibly.

### 2.4 Evidence quality

Can you preserve enough evidence to show that the work is accurate and traceable?

Evidence might include:
- A versioned annotation guide.
- A schema.
- A small annotated dataset.
- Validation results.
- A review or adjudication log.
- A README explaining the workflow.
- A short case study.

### 2.5 Ethical and legal safety

Can you use and share the data lawfully and responsibly?

A technically interesting dataset is not suitable if its licence, consent, privacy status or permitted use is unclear.

### 2.6 Learning value

Will the project help you discover a meaningful gap in your knowledge?

A good project should stretch your skills without making successful completion unrealistic.

## 3. Choose a project type

The following project patterns are suitable starting points. They are examples, not a requirement to complete every type.

### 3.1 Text annotation project

**Example:** Classify synthetic service-feedback comments by topic and aspect-level sentiment.

Possible artefacts:
- Project brief.
- Label taxonomy.
- Annotation guidelines.
- Text dataset with stable IDs.
- Labelled output.
- Validation script or checklist.
- Error and disagreement report.

Skills demonstrated: text classification, evidence spans, sentiment targets, controlled vocabularies, consistency and structured export.

### 3.2 Image annotation project

**Example:** Annotate a small set of appropriately licensed street or transport images for a limited object taxonomy.

Possible artefacts:
- Class definitions.
- Bounding-box convention.
- Annotated images or export.
- Coordinate validation.
- Review sample.
- Known limitations.

Skills demonstrated: object recognition, class boundaries, geometry, attributes and QA.

### 3.3 Audio annotation project

**Example:** Transcribe a small set of public-domain or self-recorded clips with timestamps and non-speech event labels.

Possible artefacts:
- Audio source register.
- Transcription convention.
- Segment and timestamp output.
- Speaker-label policy.
- Quality review.

Skills demonstrated: transcription, time alignment, diarization conventions and uncertainty handling.

### 3.4 Video annotation project

**Example:** Annotate a short staged or appropriately licensed clip for a few object tracks and events.

Possible artefacts:
- Frame sampling policy.
- Track identity rules.
- Event taxonomy.
- Frame-level annotations.
- Temporal validation report.

Skills demonstrated: temporal reasoning, track continuity, event boundaries and spatial consistency.

### 3.5 LLM evaluation project

**Example:** Evaluate synthetic model responses to a controlled set of questions using a defined quality rubric.

Possible artefacts:
- Prompt and task specification.
- Evaluation rubric.
- Response comparison records.
- Evidence notes.
- Disagreement and calibration summary.

Skills demonstrated: instruction following, groundedness, factuality, completeness, preference comparison and defensible scoring.

### 3.6 Integrated multimodal project

**Example:** Create a small, synthetic dataset connecting text feedback, an image, an audio clip and a model response.

This is more demanding because it introduces cross-modal relationships and integration risks. It may be appropriate after completing the single-modality planning and execution exercises.

## 4. Define the problem before choosing the labels

Do not begin by inventing a taxonomy. First state the problem the project is intended to solve.

A useful problem statement answers:

1. What information is being organised or evaluated?
2. Who is the intended user of the output?
3. What decision or downstream task might the output support?
4. What is explicitly outside the project's scope?
5. What evidence is available?
6. What would count as a useful result?

### 4.1 Example problem statement

**Project:** Synthetic Public Transport Feedback Classification

**Problem:** A training team needs a small, documented example showing how short service-feedback comments can be classified consistently for topic and aspect-level sentiment.

**Intended use:** Demonstration and training only. The output is not intended for operational decisions about a real transport provider.

**In scope:**
- Topic classification.
- Aspect-level sentiment.
- Evidence spans for sentiment decisions.
- Uncertainty and ambiguity recording.
- Structural validation and review.

**Out of scope:**
- Identifying real customers.
- Inferring protected or sensitive characteristics.
- Determining whether a complaint is objectively true.
- Predicting future customer behaviour.
- Making operational decisions about real transport services.

A clear boundary prevents the project from expanding into unsupported or risky tasks.

## 5. Turn the idea into a bounded scope

Scope describes what will be done, what will be delivered and what will not be done.

### 5.1 Scope dimensions

Define at least:

- **Modality:** text, image, audio, video or LLM output.
- **Dataset size:** number of assets or records.
- **Task types:** the annotation decisions required.
- **Taxonomy:** labels and definitions.
- **Output format:** CSV, JSONL, COCO-style structure or another agreed format.
- **Quality process:** validation, review and adjudication.
- **Documentation:** required project artefacts.
- **Timeline:** milestones and completion target.
- **Limitations:** known constraints and exclusions.

### 5.2 A practical scope statement

For a first text project:

> Annotate 60 synthetic service-feedback comments for one primary topic and aspect-level sentiment. Use a controlled taxonomy of six topic classes and three sentiment classes. Record evidence spans for each sentiment decision, mark ambiguous cases for review, validate required fields and deliver a versioned JSONL file with a README and QA summary. The project will not infer customer identity, demographic characteristics or factual truth beyond the supplied text.

This is specific enough to plan and test.

### 5.3 Avoid scope inflation

A small project can become unmanageable when new tasks are added without revisiting time, schema and quality requirements.

Use a change log. For each proposed addition, ask:
- Does it support the stated objective?
- Does it require a new label or schema field?
- Does it change the data permission or privacy assessment?
- Does it affect time or review capacity?
- Does it need new training or calibration?
- Should it be deferred to a later version?

A disciplined project is allowed to say “not in scope.”

## 6. Define deliverables and acceptance criteria

Deliverables are the artefacts handed over. Acceptance criteria define what must be true for each artefact to be considered complete.

### 6.1 Example deliverables register

| Deliverable | Description | Evidence of completion |
|---|---|---|
| Project charter | Objective, scope, owners and constraints | Approved or self-reviewed charter |
| Data register | Source, licence, count and provenance | Reconciled inventory |
| Annotation guide | Rules, labels and examples | Versioned guide |
| Schema | Fields, types and constraints | Validated schema |
| Annotated dataset | Labelled records | Export file and record count |
| QA report | Review results and defects | Completed report |
| Validation results | Structural and semantic checks | Test output |
| Case study | Project story and limitations | Portfolio-ready document |

### 6.2 Make acceptance criteria testable

Weak criterion: “The dataset should be accurate.”

Stronger criteria:
- Every record has a unique stable ID.
- Every record has exactly one primary topic from the approved set.
- Sentiment labels use only approved values.
- Each sentiment decision has a valid evidence span or an approved exception.
- All spans fall within the source text under the declared offset convention.
- Every uncertain record has a review status.
- The exported file parses successfully.
- The inventory count reconciles with the delivered record count.
- A documented review sample has no unresolved critical defects.

Acceptance rules must reflect the task. Do not require evidence spans if the task design does not call for them.

### 6.3 Definition of done

A task is not done merely because an annotator has entered labels. Define the state at which the work is complete: for example, submitted, reviewed, corrected where required, validated and accepted.

## 7. Build an evidence plan

A portfolio reviewer should not have to take your word for every claim. Plan evidence while designing the project.

### 7.1 Evidence categories

**Design evidence**
- Brief and scope.
- Requirements.
- Taxonomy and guideline.
- Schema and data dictionary.

**Execution evidence**
- Anonymised or synthetic task examples.
- Annotated output.
- Tool workflow explanation.
- Version history or change log.

**Quality evidence**
- Validation rules.
- Test results.
- Review sample.
- Error analysis.
- Adjudication rationale.

**Professional evidence**
- README.
- Delivery manifest.
- QA summary.
- Limitations statement.
- Reflection and improvement plan.

### 7.2 Evidence-to-claim mapping

| Claim you may make | Evidence that should support it |
|---|---|
| “I designed an annotation taxonomy” | Taxonomy with definitions and examples |
| “I applied text classification” | Labelled records and task rules |
| “I validated structured outputs” | Validation rules and test results |
| “I reviewed annotation quality” | Review sample and defect report |
| “I handled ambiguity” | Uncertainty examples and adjudication notes |
| “I prepared a reproducible handoff” | Manifest, schema, README and version information |

Do not claim a skill merely because you read about it. A claim should match the level of evidence available.

### 7.3 Evidence strength

A useful way to think about evidence:

- **Exposure:** you have encountered the concept.
- **Understanding:** you can explain it accurately.
- **Practice:** you have completed a guided exercise.
- **Demonstration:** you have independently produced and checked an artefact.
- **Professional application:** you have applied the skill in an authorised work context.

These are different levels. Use language that reflects the strongest level you can substantiate.

## 8. Data sourcing, provenance and permissions

A portfolio project is only as responsible as its data sourcing.

### 8.1 Safer data options

- Synthetic data you create specifically for the project.
- Public-domain material whose status is clear.
- Openly licensed data whose licence permits the intended use.
- Your own recordings or photographs, where other people's rights and privacy are not implicated.
- Data supplied with explicit authorisation for the intended processing and publication.

### 8.2 Do not assume public means unrestricted

A file being accessible online does not automatically mean it can be downloaded, modified, annotated, redistributed or displayed in a public portfolio.

Check:
- Copyright owner.
- Licence and version.
- Attribution requirements.
- Share-alike or derivative-work conditions.
- Commercial-use restrictions.
- Database rights where relevant.
- Platform terms.
- Privacy and consent considerations.
- Whether the licence permits the particular publication you plan.

If the permissions are unclear, do not use the data until the issue is resolved.

### 8.3 Provenance record

For each dataset or asset collection, record:
- Dataset or asset name.
- Source or creator.
- Source location or reference.
- Access date.
- Licence or authorisation.
- Permitted use.
- Required attribution.
- Modifications made.
- Any restrictions or expiry conditions.

For synthetic data, record that it was generated or authored for the project and explain any generation method that materially affects interpretation.

### 8.4 Privacy and portfolio safety

Never publish:
- Personal identifiers.
- Private correspondence.
- Client records.
- Internal platform screenshots.
- Credentials, access tokens or private URLs.
- Restricted task instructions.
- Employer or client information without permission.
- Unredacted faces, voices or location details where publication is not authorised.

A portfolio can show the structure and reasoning of your work using synthetic examples without exposing real people.

## 9. Plan time and complexity realistically

A project should fit the available capacity, including review and documentation.

### 9.1 Work breakdown

Break the project into stages:

1. Define objective and scope.
2. Confirm data permissions.
3. Inventory and profile the dataset.
4. Design taxonomy, schema and guidelines.
5. Pilot and calibrate.
6. Annotate production sample.
7. Review and correct.
8. Validate and adjudicate.
9. Export and document.
10. Prepare the portfolio case study.

### 9.2 Estimate total effort

A simple estimate:

\[
T_{\text{total}} =
T_{\text{design}} +
T_{\text{data}} +
T_{\text{annotation}} +
T_{\text{review}} +
T_{\text{validation}} +
T_{\text{documentation}}
\]

Do not estimate only the time required to enter labels. Review, correction, data preparation and documentation are real work.

### 9.3 Complexity factors

Consider:
- Number of labels.
- Similarity between classes.
- Ambiguity and edge cases.
- Media quality.
- Language variation.
- Number of modalities.
- Required precision.
- Review depth.
- Tool familiarity.
- Output and integration requirements.

A small dataset with difficult distinctions may require more effort than a large dataset with simple labels.

### 9.4 Capacity buffer

Include time for unexpected defects, clarification and rework. Do not plan every hour as if no task will be blocked or returned.

## 10. Build a simple project charter

A project charter is a concise document that authorises or frames the work.

### 10.1 Charter template

~~~text
PROJECT CHARTER

Project title:
Project ID:
Version:
Prepared by:
Date:

1. Problem and purpose
2. Intended users and use
3. Project objectives
4. In-scope tasks
5. Out-of-scope tasks
6. Data sources and permissions
7. Dataset size and modalities
8. Annotation taxonomy and schema
9. Deliverables
10. Acceptance criteria
11. Roles and responsibilities
12. Tools and storage
13. Quality and validation approach
14. Timeline and milestones
15. Risks and mitigations
16. Assumptions and dependencies
17. Known limitations
18. Approval or self-review record
~~~

For a self-directed portfolio project, approval may be a documented self-review rather than an external signature. Be transparent about that.

## 11. Risk identification before work begins

A risk is a possible future event that could affect the project. An issue is a problem that has already occurred.

Common early project risks:

| Risk | Example effect | Possible response |
|---|---|---|
| Unclear data licence | Cannot publish work | Replace source or obtain permission |
| Vague label definitions | Inconsistent annotation | Pilot and refine guidelines |
| Scope too large | Incomplete project | Reduce scope and version the work |
| Tool cannot export required fields | Data loss or rework | Test export before production |
| Missing source metadata | Weak provenance | Create an inventory and resolve gaps |
| Time estimate too optimistic | Rushed review | Include QA and buffer time |
| Sensitive information in sample | Privacy exposure | Use synthetic or authorised data |
| Unsupported portfolio claim | Misrepresentation | Map each claim to evidence |

Record a risk owner and status. A mitigation is useful only if someone is responsible for carrying it out.

## 12. Worked example: selecting a first project

Suppose a learner has completed the text, image, audio, video, LLM and quality modules. They have limited time and want a first project that demonstrates several transferable skills without becoming a large integration exercise.

Three options are considered:

| Option | Strength | Challenge |
|---|---|---|
| 60-record synthetic text classification | Feasible, easy to inspect, good for schema and QA | Narrow modality coverage |
| 20-image object annotation | Strong visual artefact | Geometry and licensing checks |
| Integrated text-image-audio project | Broad evidence of multimodal thinking | More complex relationships and validation |

The learner chooses the text project first. The decision is not a judgement that text annotation is more valuable. It is a sequencing decision: complete one coherent project, learn from its delivery, then expand.

### 12.1 Initial charter summary

- **Project title:** Synthetic Service Feedback Annotation.
- **Purpose:** Demonstrate controlled text classification and aspect-level sentiment annotation.
- **Dataset:** 60 synthetic comments.
- **Tasks:** One primary topic, aspect-level sentiment and evidence spans.
- **Deliverables:** Brief, taxonomy, guidelines, schema, annotated JSONL, validation report, QA summary and case study.
- **Exclusions:** Identity inference, sensitive-trait inference, factual verification and operational decision-making.
- **Quality:** Pilot, independent review sample, corrections and automated validation.
- **Publication:** Synthetic data only; no real customer content.

### 12.2 Example measurable criteria

- 60 records are present in the final dataset.
- Every record has a unique ID.
- Every record has one approved primary topic.
- Every sentiment label belongs to the approved set.
- Every evidence span is within the source text.
- Ambiguous records are marked and reviewed.
- All required schema checks pass.
- The README describes the data as synthetic.
- Known limitations are documented.

### 12.3 Why this is a good first project

It demonstrates a complete workflow without requiring a large dataset or specialist media equipment. It can be independently inspected, extended later and used as a foundation for a broader multimodal portfolio.

## 13. Professional claims and honest self-presentation

A portfolio is a record of evidence, not a marketing exercise in exaggeration.

### 13.1 Use precise verbs

Prefer:
- Designed.
- Annotated.
- Reviewed.
- Validated.
- Compared.
- Documented.
- Tested.
- Identified.
- Proposed.
- Improved.

Use verbs such as led, deployed, managed, delivered for a client or implemented in production only when those statements accurately describe your role and context.

### 13.2 Describe the context

A good project description identifies:
- Whether it was self-directed, academic, volunteer or paid.
- Whether data was synthetic, public-domain, licensed or authorised.
- Which parts you personally completed.
- Which tools you used.
- What was reviewed or validated.
- What the project did not attempt.

### 13.3 Example: weak versus defensible claim

**Weak:** “I am an expert AI engineer who built a production-grade transport intelligence system.”

This claim overstates the example and implies a deployment that did not occur.

**Defensible:** “I designed and completed a self-directed text annotation project using 60 synthetic service-feedback records. I defined a topic taxonomy, applied aspect-level sentiment labels, documented evidence spans and validated the exported records against a project schema.”

The second statement is specific, credible and verifiable.

## 14. A portfolio project is a product of decisions

The final labels are only one part of the work. A reviewer may learn more from the way you handled difficult cases than from a large count of easy records.

Document decisions such as:
- Why a class was included or excluded.
- How overlapping labels were resolved.
- When uncertainty was recorded.
- Why a record was escalated.
- How a schema changed after the pilot.
- What validation found.
- Which limitations remain.

A short decision log turns hidden judgement into inspectable evidence.

## 15. Practical labs

These labs are designed for later completion in GeekHub Skills Lab. For now, read the material and become familiar with the expected outputs. The exercises do not need to be completed before moving to the next lesson.

### Lab 1 — Distinguish project contexts

**Tasks:**
1. Take five sample activities from earlier course modules.
2. Classify each as a learning exercise, portfolio project or professional delivery.
3. Explain what additional evidence would be required to present each as a portfolio project.
4. Identify claims that would be misleading.

**Deliverable:** project-context comparison table.

**Success criteria:** the learner distinguishes practice from independently demonstrated work and from authorised professional delivery.

### Lab 2 — Select a feasible project

**Tasks:**
1. Propose three possible projects across at least two modalities.
2. Score each for relevance, feasibility, demonstrability, evidence quality, ethical safety and learning value.
3. Identify mandatory constraints that cannot be averaged away.
4. Select one project and justify the decision.

**Deliverable:** project-selection matrix and rationale.

**Success criteria:** the selected project is achievable, relevant, safe to demonstrate and supported by a clear rationale.

### Lab 3 — Write the problem statement and scope

**Tasks:**
1. Write a problem statement for the selected project.
2. Define intended users and intended use.
3. List in-scope and out-of-scope tasks.
4. Define dataset size, modality, task types and output format.
5. Record assumptions and open questions.

**Deliverable:** project scope statement.

**Success criteria:** the scope is bounded and does not promise outcomes beyond the evidence or data.

### Lab 4 — Create deliverables and acceptance criteria

**Tasks:**
1. List at least six project deliverables.
2. Write at least two acceptance criteria per major deliverable.
3. Identify which criteria are structural, semantic, quality-related or governance-related.
4. Define the final state that means the project is done.

**Deliverable:** deliverables register and acceptance matrix.

**Success criteria:** criteria are measurable and can be verified by another person.

### Lab 5 — Build an evidence map

**Tasks:**
1. Write at least eight skill claims you may want to make.
2. Map each claim to an artefact or result that could support it.
3. Identify claims for which you currently lack evidence.
4. Rewrite unsupported claims as learning goals.

**Deliverable:** evidence-to-claim matrix.

**Success criteria:** every proposed portfolio claim is supported or explicitly marked as a future goal.

### Lab 6 — Review data provenance and permissions

**Tasks:**
1. Select a synthetic, public-domain or appropriately licensed dataset.
2. Record source, creator, access date and licence or authorisation.
3. Identify attribution and redistribution conditions.
4. Assess whether the data is safe to publish in a portfolio.
5. Document any unresolved permission issue and a safer alternative.

**Deliverable:** data provenance and permission register.

**Success criteria:** the learner does not equate public availability with permission to reuse or publish.

### Lab 7 — Draft the project charter and risk register

**Tasks:**
1. Complete the charter template.
2. Identify at least six risks.
3. Assign an owner and response to each risk.
4. Separate assumptions, dependencies, risks and existing issues.
5. Review whether the planned timeline includes QA and documentation.

**Deliverable:** project charter and risk register.

**Success criteria:** the charter is coherent, bounded and operationally realistic.

### Lab 8 — Prepare an honest project summary

**Tasks:**
1. Write a short project description for a portfolio.
2. State whether the project is self-directed, academic, volunteer or paid.
3. Describe your personal contribution.
4. State the data source and permission basis.
5. Identify tools, quality checks and limitations.
6. Remove any claim that cannot be substantiated.

**Deliverable:** first draft of a portfolio project summary.

**Success criteria:** the description is specific, transparent and supported by evidence.

## 16. Knowledge check

Choose the best answer. Explanations follow the questions.

### Questions

**1. What distinguishes a portfolio project from a simple learning exercise?**

A. It must involve a paying client.  
B. It is documented and demonstrates competence through inspectable evidence.  
C. It must contain thousands of records.  
D. It must use a commercial annotation platform.

**2. Which is the strongest reason to keep a first project small and bounded?**

A. Small projects do not require quality assurance.  
B. A bounded project can be completed, reviewed and explained to a high standard.  
C. Small projects are automatically more accurate.  
D. A small project does not need a data licence.

**3. What should be defined before creating a taxonomy?**

A. The project's problem, intended use and scope.  
B. The portfolio colour scheme.  
C. The number of social media posts.  
D. The learner's preferred job title.

**4. Which statement is an example of a measurable acceptance criterion?**

A. “The dataset should look professional.”  
B. “The annotations should be excellent.”  
C. “Every record must have a unique ID and an approved topic label.”  
D. “The project should be impressive.”

**5. Why should a project record out-of-scope tasks?**

A. To prevent the project from expanding into unsupported or unauthorised work.  
B. To avoid documenting deliverables.  
C. To make the project appear larger.  
D. To remove the need for a review process.

**6. Which data source is most appropriate for a public portfolio?**

A. A private client export without permission.  
B. A restricted platform assessment task.  
C. A synthetic dataset or data with clear permission for the intended publication.  
D. A personal message copied from a friend without consent.

**7. What is the purpose of an evidence-to-claim map?**

A. To make every claim sound more senior.  
B. To connect each skill claim to an artefact or result that supports it.  
C. To replace the project documentation.  
D. To avoid explaining limitations.

**8. Which statement accurately represents a self-directed synthetic project?**

A. “I delivered a production system for a client.”  
B. “I managed a commercial annotation team.”  
C. “I completed a self-directed annotation project using synthetic records and documented its validation.”  
D. “I have professional client experience because I completed a course exercise.”

**9. Why should review and documentation be included in project estimates?**

A. They are optional activities unrelated to delivery.  
B. They are necessary work that contributes to quality and reproducibility.  
C. They always take longer than annotation.  
D. They eliminate all project risk.

**10. What is the difference between a risk and an issue?**

A. A risk may happen; an issue has already happened.  
B. An issue is always less important than a risk.  
C. A risk is a completed task.  
D. There is no difference.

**11. What should happen when a dataset's licence is unclear?**

A. Use it because it is publicly accessible.  
B. Remove the attribution and publish it.  
C. Resolve the permission question or choose a safer data source.  
D. Assume non-commercial use is always allowed.

**12. Which verb is safest when describing work that was actually completed independently?**

A. Deployed, even if nothing was deployed.  
B. Led, even if there was no team.  
C. Annotated, if annotation was personally performed.  
D. Managed, even if there was no management responsibility.

**13. Why is a decision log valuable?**

A. It records important judgement, changes and rationale that might otherwise be invisible.  
B. It replaces the dataset.  
C. It guarantees that no disagreements occur.  
D. It makes acceptance criteria unnecessary.

**14. Which factor should not be treated as proof of project quality on its own?**

A. Validated outputs.  
B. Clear documentation.  
C. A large record count.  
D. Evidence-backed decisions.

**15. What is the central professional habit introduced in this lesson?**

A. Present every exercise as commercial experience.  
B. Build a project that is scoped, lawful, documented, verifiable and honestly represented.  
C. Choose the most complex project available.  
D. Focus on speed and postpone quality checks.

### Answer key and explanations

1. **B — A portfolio project demonstrates competence through evidence.** It does not have to be paid work, but it must be clear, inspectable and honestly described.

2. **B — A bounded project can be finished well.** Completion, review and explanation are stronger evidence than an ambitious but unfinished project.

3. **A — Start with the problem and intended use.** Taxonomies should serve the task rather than define an arbitrary labelling exercise.

4. **C — The criterion is observable and testable.** It specifies a unique ID and membership in an approved label set.

5. **A — Scope boundaries protect the project.** They help prevent unsupported inference, unplanned work and unauthorised data use.

6. **C — Use data that is safe and permitted for publication.** Synthetic data or appropriately licensed material is preferable to private or restricted content.

7. **B — The map connects claims to proof.** It also reveals where a learner needs more practice before making a claim.

8. **C — The description is transparent about context and evidence.** It avoids implying client work or production deployment.

9. **B — Quality and reproducibility require time.** Review, validation and documentation are part of the work, not optional decoration.

10. **A — A risk is prospective; an issue is current.** The distinction helps teams choose prevention or incident response.

11. **C — Resolve permissions before use.** Public access is not equivalent to reuse or redistribution permission.

12. **C — Use verbs that accurately describe the work.** Claims about deployment, leadership or management require evidence of those activities.

13. **A — A decision log makes reasoning traceable.** It helps reviewers understand why rules or outputs changed.

14. **C — Dataset size alone does not prove quality.** A small, validated and well-documented dataset may demonstrate more competence than a large unreviewed one.

15. **B — Professional work is scoped, responsible and verifiable.** Honest representation is part of technical professionalism.

## 17. Project readiness checklist

### Purpose and scope
- [ ] The problem statement is clear.
- [ ] Intended users and intended use are stated.
- [ ] In-scope and out-of-scope tasks are documented.
- [ ] Dataset size and modality are realistic.
- [ ] Deliverables are listed.
- [ ] Acceptance criteria are measurable.

### Data and responsibility
- [ ] Data sources are recorded.
- [ ] Licence or authorisation is understood.
- [ ] Attribution and redistribution rules are recorded.
- [ ] Personal and confidential information is excluded or appropriately protected.
- [ ] Portfolio publication is permitted.
- [ ] Limitations and assumptions are visible.

### Evidence and quality
- [ ] Taxonomy and guidelines are planned.
- [ ] Schema and output format are defined.
- [ ] Pilot and review steps are included.
- [ ] Validation evidence will be retained.
- [ ] Decisions and changes will be logged.
- [ ] Claims are mapped to evidence.

### Delivery and communication
- [ ] Timeline includes preparation, review and documentation.
- [ ] Risks have owners and responses.
- [ ] A README or project summary is planned.
- [ ] The learner's contribution can be distinguished from others' work.
- [ ] The project can be explained without exposing restricted information.

## 18. Reflection

Before moving into detailed project planning, consider these questions:

1. Which annotation skill can you currently demonstrate with the strongest evidence?
2. Which skill do you understand conceptually but have not yet practised independently?
3. What kind of project would let you show both technical accuracy and professional judgement?
4. What data would be safe and lawful to use?
5. What would a reviewer need to see to trust your claims?
6. What is one limitation you would be willing to disclose openly?

A professional does not need to know everything. A professional needs to know what they can do, what they cannot yet do, how to verify their work and when to ask for clarification.

## 19. Completion criteria

You have completed this lesson when you can:

1. Distinguish a learning exercise, a portfolio project and a professional delivery.
2. Select a project using relevance, feasibility, demonstrability, evidence, safety and learning value.
3. Write a problem statement and bounded scope.
4. Define deliverables and measurable acceptance criteria.
5. Create an evidence-to-claim map.
6. Identify suitable data sources and document permissions.
7. Draft a project charter and initial risk register.
8. Describe your work accurately without overstating experience.
9. Explain why review, validation and documentation belong in the project plan.
10. Present a realistic project readiness decision.

## 20. Lesson summary

The final module is about turning knowledge into demonstrable capability. A credible project is not defined by its size, its tool brand or the confidence of its description. It is defined by a clear purpose, responsible data, a bounded scope, defensible decisions, inspectable outputs and honest communication.

Remember these principles:

- Choose a project you can finish well.
- Define the problem before designing labels.
- Make scope and acceptance criteria explicit.
- Plan evidence before beginning execution.
- Check data permissions before using or publishing material.
- Include review, validation and documentation in the schedule.
- Keep a decision log and disclose limitations.
- Make claims that match the work you can prove.

The next lesson will take the project idea and turn it into a detailed plan, with requirements, milestones, roles, dependencies, quality gates and a practical work breakdown.

## 21. Further reading and reference points

Use current official guidance and the terms of the specific dataset or platform you choose.

- **Creative Commons — About CC Licences:** explains the main licence conditions and attribution expectations. https://creativecommons.org/share-your-work/cclicenses/
- **Creative Commons — CC0:** explains the public-domain dedication tool and its legal context. https://creativecommons.org/public-domain/cc0/
- **W3C PROV Overview:** introduces provenance concepts for data and activities. https://www.w3.org/TR/prov-overview/
- **W3C Web Annotation Data Model:** provides a model for annotations and their targets. https://www.w3.org/TR/annotation-model/
- **JSON Schema:** supports formal description and validation of JSON data. https://json-schema.org/
- **NIST Privacy Framework:** provides a voluntary approach to identifying and managing privacy risk. https://www.nist.gov/privacy-framework
- **NIST Cybersecurity Framework:** provides guidance for managing cybersecurity risk. https://www.nist.gov/cyberframework
- **Git documentation:** supports version control of project artefacts and documentation. https://git-scm.com/doc
- **OWASP Top 10:** provides awareness of common web application security risks when a project includes web tooling. https://owasp.org/www-project-top-ten/

A reference is a starting point, not a substitute for reading the actual licence, agreement, policy or law that applies to your project.

---

**End of Module 10, Lesson 01.**

**Next lesson: Module 10, Lesson 02 — Professional Annotation Project Planning and Requirements.**
