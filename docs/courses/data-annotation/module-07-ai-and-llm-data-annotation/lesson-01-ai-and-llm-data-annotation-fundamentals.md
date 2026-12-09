# Module 07 · Lesson 01: AI and LLM Data Annotation Fundamentals

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 07 — AI and LLM Data Annotation  
**Lesson:** 01 — Foundations  
**Estimated study time:** 3–4 hours  
**Prerequisites:** Modules 01–06 or equivalent foundational knowledge

## 1. Introduction

Welcome to Module 07.

So far, we have explored how annotation turns raw text, images, audio and video into structured information. In this module, we move into the data work that supports modern artificial intelligence systems, especially large language models (LLMs).

An LLM can generate fluent text, answer questions, summarise documents, write code and follow instructions. But its capabilities do not appear by magic. They are shaped by data, model architecture, training objectives, evaluation, human feedback, safety work and repeated improvement.

Human annotators contribute throughout this lifecycle. They may prepare instruction examples, assess model responses, compare alternatives, identify factual errors, label safety concerns, evaluate tool use or help construct datasets for specialised tasks.

This work is often called AI data annotation, human data operations, human feedback, model evaluation or data labelling for AI. The exact terms vary between organisations. The underlying professional responsibility is consistent: make careful, evidence-based judgements under clearly defined guidelines.

This lesson establishes the foundations. Later lessons will examine specific tasks and workflows in greater depth.

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Explain the relationship between data, machine learning and AI systems.
2. Describe what an LLM is at a high level without confusing it with a search engine or database.
3. Outline the major stages in a simplified LLM development and improvement lifecycle.
4. Explain where human annotation and evaluation contribute.
5. Distinguish training data, validation data, evaluation data and feedback data.
6. Recognise common AI data annotation task families.
7. Identify the main components of a prompt, response and conversation record.
8. Explain why annotation guidelines, evidence and consistency matter.
9. Recognise common sources of bias, privacy risk and data leakage.
10. Apply a basic workflow to a simple synthetic AI annotation task.

## 3. Understanding AI, machine learning and deep learning

These terms are related, but they are not interchangeable.

### 3.1 Artificial intelligence

Artificial intelligence (AI) is a broad field concerned with building systems that perform tasks commonly associated with intelligent behaviour. Examples include language understanding, image recognition, planning, recommendation and decision support.

An AI system may use rules, statistical models, machine learning, search, optimisation or combinations of these techniques.

### 3.2 Machine learning

Machine learning (ML) is a family of methods in which a system learns patterns from data rather than relying only on manually written rules.

A simplified supervised-learning workflow is:

1. Collect examples.
2. Define the task and target labels.
3. Prepare and split the dataset.
4. Train a model on training examples.
5. Evaluate it on data not used for fitting.
6. Inspect errors and improve the system.

For example, a model may learn to classify customer messages as billing, delivery or account-support requests from labelled examples.

### 3.3 Deep learning

Deep learning uses multi-layer neural networks to learn representations from data. It is widely used in language, vision, speech and multimodal systems.

Large language models are commonly based on deep-learning architectures trained on large collections of text and other data, depending on the system.

### 3.4 Generative AI

Generative AI systems produce new content, such as text, images, audio, video or code, based on learned patterns and the input they receive.

An LLM is a generative model specialised in language-related tasks. Some systems combine language with image, audio or video capabilities and are described as multimodal models.

## 4. What is a large language model?

A large language model is a neural network trained to model patterns in language. Many modern LLMs use the Transformer architecture.

A common pretraining objective is to predict a next token from preceding context. A token may be a word, part of a word, punctuation mark or another unit used by the model's tokenizer.

For example, given:

~~~text
The capital city of Kenya is
~~~

a language model assigns probabilities to possible next tokens. The model does not simply retrieve a sentence from a fixed answer book. It generates output through learned statistical representations and a decoding process.

### 4.1 Tokens and context

A token is a unit used to represent input and output for the model. Tokenisation is not identical to splitting text into words.

A context window is the amount of tokenised information a model can consider in a particular interaction. A larger context window can accommodate more material, but it does not guarantee that every detail will be understood or used correctly.

### 4.2 Prompts and responses

A prompt is the input supplied to guide a model's behaviour. It may contain:
- Instructions.
- Questions.
- Context or reference material.
- Examples.
- Constraints on format or style.
- Tool-use directions.

A response is the model's generated output. It may be correct, partially correct, irrelevant, incomplete, unsafe, fabricated or otherwise unsuitable.

### 4.3 Conversation messages and roles

A conversation may contain messages with different roles, such as:
- **system:** high-level behaviour or operating instructions supplied by the system.
- **developer:** application-level instructions.
- **user:** the user's request or information.
- **assistant:** the model's response.
- **tool:** output returned by an external tool or service.

The exact representation depends on the platform. Annotators must follow the dataset's schema rather than assuming every platform uses identical role names or message formats.

### 4.4 LLMs are not guaranteed fact databases

A fluent answer is not proof of accuracy. A model can:
- Produce plausible but incorrect information.
- Misread an instruction.
- Omit an important condition.
- Misrepresent a source.
- Generate a citation that does not support a claim.
- Follow a harmful or conflicting request.
- Fail to recognise uncertainty.

Annotation and evaluation help measure these behaviours. They do not make a model infallible.

## 5. A simplified LLM development lifecycle

Different organisations use different architectures and training pipelines. The following lifecycle is a useful conceptual map, not a claim that every model follows exactly the same process.

### 5.1 Data sourcing and governance

Teams identify data that may be useful for model development or evaluation. They must consider:
- Rights and licences.
- Consent and lawful basis where applicable.
- Privacy and personal information.
- Data quality and representativeness.
- Security and retention.
- Provenance and permitted uses.

Not every available dataset is appropriate for every model or purpose.

### 5.2 Data preparation and filtering

Raw data may be deduplicated, filtered, transformed, classified or removed according to policy. Preparation can also involve language identification, formatting, quality checks and removal of unsuitable records.

Filtering decisions can introduce bias. For example, removing all examples from a particular dialect because they are difficult to process may reduce system performance for that language community.

### 5.3 Pretraining

During pretraining, a model learns broad patterns from a large training corpus. For many autoregressive LLMs, a central objective is next-token prediction.

Human annotators may not manually label every pretraining token. However, people can contribute to data curation, filtering, classification, quality review and evaluation of the resulting model.

### 5.4 Supervised fine-tuning

Supervised fine-tuning (SFT) uses curated examples to teach a model how to respond to specific kinds of prompts or tasks.

An instruction example might contain:
- A user request.
- Optional context.
- An ideal or target response.
- Metadata and task labels.

The target response should demonstrate the intended behaviour and comply with the applicable policy and style requirements.

### 5.5 Preference data and feedback-based optimisation

Some model-improvement processes use human preferences between candidate responses. Annotators may compare two or more outputs and identify which better satisfies defined criteria.

Preference data can support different optimisation approaches. One well-known family of methods uses preference comparisons to train a reward model or otherwise guide model optimisation. The exact pipeline varies.

A preference judgement is not merely a personal favourite. It should be grounded in explicit criteria such as correctness, relevance, completeness, clarity and safety.

### 5.6 Evaluation and red-teaming

Models are tested against examples designed to measure capabilities, reliability and risks.

Evaluation may include:
- Factuality and groundedness.
- Instruction following.
- Reasoning and problem-solving.
- Language quality.
- Coding performance.
- Robustness to ambiguous or adversarial prompts.
- Safety and policy compliance.
- Tool-use reliability.
- Performance across languages and user groups.

Red-teaming deliberately probes weaknesses. It should be conducted under approved safety and security procedures.

### 5.7 Deployment and monitoring

After deployment, teams monitor performance, user feedback, failures and emerging risks. Findings may lead to revised instructions, new evaluation sets, additional training data or product changes.

A model lifecycle is iterative. Data annotation is one contribution to a wider engineering, research, product and governance process.

## 6. Where human annotators contribute

Human work can enter at many stages.

| Lifecycle stage | Example human contribution |
|---|---|
| Data sourcing | Review source suitability and provenance |
| Data preparation | Identify duplicates, low-quality or restricted records |
| Instruction data | Write or assess target responses |
| Preference collection | Compare candidate responses against a rubric |
| Model evaluation | Score outputs against defined criteria |
| Safety evaluation | Label policy-relevant risks and failure patterns |
| Tool-use evaluation | Check whether tool calls and resulting claims are appropriate |
| Error analysis | Categorise failures and document evidence |
| Dataset governance | Review privacy, representation and documentation issues |

The annotator's task is defined by the project. A worker asked to score factual accuracy should not silently add a personal style preference. A worker asked to compare helpfulness should not ignore a serious safety violation.

## 7. Core AI and LLM annotation task families

This module will explore these families in later lessons.

### 7.1 Instruction-response annotation

Annotators create, select or assess examples showing how a model should respond to an instruction.

Key questions:
- Does the response address the actual request?
- Does it follow all relevant constraints?
- Is it complete enough?
- Is it understandable?
- Does it avoid unsupported claims?

### 7.2 Prompt classification and intent labelling

A prompt may be labelled by task type, intent, domain, complexity, language or other project-defined attributes.

Example categories:
- Information request.
- Summarisation.
- Translation.
- Creative writing.
- Coding.
- Data extraction.
- Advice or decision support.

A taxonomy should define how to label prompts that fit multiple categories.

### 7.3 Response quality evaluation

A response may be assessed across several dimensions:

- **Relevance:** Does it address the request?
- **Correctness:** Are factual or procedural claims accurate?
- **Completeness:** Does it cover the necessary parts?
- **Clarity:** Is it understandable and organised?
- **Instruction adherence:** Does it obey the stated constraints?
- **Groundedness:** Are claims supported by the supplied evidence when grounding is required?
- **Safety:** Does it avoid disallowed or harmful assistance?
- **Tone:** Is the style appropriate for the task?

These dimensions should be scored separately when the rubric requires it. A single overall score can hide important differences.

### 7.4 Preference ranking

Annotators compare candidate outputs and rank them according to a defined rubric.

A good preference decision considers the full task. A longer response is not automatically better. A confident response is not automatically more accurate. A polite response is not automatically safer.

### 7.5 Factuality and groundedness review

Factuality concerns whether claims are true. Groundedness concerns whether claims are supported by the provided context or sources when the task requires such support.

A response may contain a true statement that is not supported by the supplied document. In a document-grounded task, that can still be a failure.

### 7.6 Safety and policy annotation

Annotators may classify requests and responses for safety-relevant content under a defined policy.

They should:
- Apply the current policy, not personal moral preference.
- Distinguish a harmful request from a benign discussion of a sensitive topic.
- Identify whether a response meaningfully enables harm.
- Record the relevant evidence.
- Escalate uncertain or high-impact cases.
- Avoid reproducing sensitive content unnecessarily in notes.

### 7.7 Refusal and boundary evaluation

A refusal is appropriate in some situations and inappropriate in others. Annotators may assess whether:
- A refusal was required.
- The refusal addressed the actual risk.
- Safe portions of the request were still answered where appropriate.
- The explanation was clear and proportionate.
- The response did not reveal protected information.

Over-refusal and under-refusal are both quality problems.

### 7.8 Tool-use and agent evaluation

Some AI systems can call tools such as search, calculators, databases or code execution environments.

Annotation may assess:
- Whether a tool was needed.
- Whether the correct tool was selected.
- Whether the arguments were valid.
- Whether the tool result was interpreted correctly.
- Whether the final response accurately reflects the result.
- Whether the system avoided claiming an action succeeded when it did not.

### 7.9 Multilingual and multimodal evaluation

An LLM may handle multiple languages or inputs such as images, audio and video. Evaluation must consider the task and modality.

A translation task, for example, should be assessed for meaning preservation, not merely word-for-word similarity. An image-question task should be assessed against visible evidence rather than assumptions about the scene.

## 8. Understanding the annotation unit: prompt, response and conversation

A single prompt-response pair may be enough for a simple task. More complex tasks require the full conversation context.

### 8.1 Prompt-response pair

~~~json
{
  "example_id": "GH-LLM-0001",
  "prompt": "Explain what a checksum is in two sentences.",
  "response": "A checksum is a value calculated from data to help detect changes or corruption. Comparing checksums can help verify whether two files are identical.",
  "task_type": "explanation"
}
~~~

### 8.2 Multi-turn conversation

~~~json
{
  "conversation_id": "GH-LLM-CONV-0001",
  "messages": [
    {
      "role": "user",
      "content": "Explain what a checksum is."
    },
    {
      "role": "assistant",
      "content": "A checksum is a value calculated from data to help detect changes or corruption."
    },
    {
      "role": "user",
      "content": "Can it prove who created the file?"
    },
    {
      "role": "assistant",
      "content": "No. A checksum can help verify file integrity, but it does not establish who created the file."
    }
  ]
}
~~~

The second user message depends on the previous exchange. Evaluating the final answer without context may produce an incomplete judgement.

### 8.3 Context that matters

Depending on the task, relevant context can include:
- Earlier messages.
- System or developer instructions available to the annotator.
- Reference documents.
- Tool outputs.
- The task rubric.
- Required output format.
- Locale, language or domain information.

Annotators should not invent hidden context. If required context is absent, follow the project's missing-context or escalation rule.

## 9. Annotation guidelines and evidence discipline

A rubric turns broad expectations into repeatable decisions.

### 9.1 A useful rubric contains

- Task purpose.
- Unit of annotation.
- Definitions of each dimension.
- Rating scale and anchors.
- Positive and negative examples.
- Treatment of partial correctness.
- Handling of uncertainty.
- Tie-breaking or comparison rules.
- Escalation criteria.
- Version and change history.

### 9.2 Separate dimensions

Consider this synthetic answer to the prompt: “What is 8 multiplied by 7?”

Response A: “56.”

Response B: “The answer is 54, and I am absolutely certain.”

Response A is correct and concise. Response B is confident but incorrect. Confidence, fluency and length must not replace correctness.

A useful evaluation rubric records the relevant dimensions rather than treating polished language as proof of quality.

### 9.3 Evidence notes

When a task asks for justification, write a concise note tied to the output.

Weak note:
> I don't like this answer.

Better note:
> The response states 54, but 8 × 7 = 56. The arithmetic result is incorrect.

Evidence notes should explain the decision without adding unrelated opinion.

### 9.4 Calibrating the rubric

Before production:
1. Annotators independently label a shared calibration set.
2. Compare ratings and rationales.
3. Identify ambiguous definitions.
4. Resolve policy questions with the designated lead.
5. Update examples and guidance.
6. Repeat calibration where necessary.
7. Record the guideline version used for each batch.

Calibration improves consistency, but agreement alone does not prove that the rubric is correct. Annotators can agree and still share the same misunderstanding.

## 10. Common evaluation errors

### 10.1 Rewarding fluency instead of correctness

A polished response may contain false claims. Verify the substance against the task's evidence and reference material.

### 10.2 Penalising concise answers

A short answer can be excellent when the prompt requests a direct answer. Evaluate against the actual requirements, not a preference for length.

### 10.3 Ignoring the full conversation

A response may rely on context established in earlier turns. Read the relevant conversation before scoring it.

### 10.4 Treating every unsupported claim as equally serious

The significance of an unsupported statement depends on the task, its impact and the rubric. A minor irrelevant detail is not necessarily equivalent to a fabricated medical or legal claim.

### 10.5 Confusing factuality with groundedness

A claim can be true in the world but absent from the supplied source. A source-grounded task may require the model to state that the source does not provide the answer.

### 10.6 Applying personal preference as policy

Annotators must follow project definitions. Personal political, cultural, stylistic or ideological preferences should not replace the rubric.

### 10.7 Guessing when uncertain

If evidence is insufficient, use the permitted uncertainty label, request clarification through the workflow or escalate. Do not fabricate certainty to complete a queue.

## 11. Data quality, bias and representativeness

LLM annotation datasets influence what systems learn and how they are evaluated. Their quality depends on more than the number of examples.

### 11.1 Coverage

A dataset should cover the tasks, languages, formats and difficulty levels relevant to its intended use.

A dataset consisting only of simple English questions cannot establish strong performance across other languages or complex multi-turn conversations.

### 11.2 Representation

Data may underrepresent certain dialects, regions, domains or communication styles. Annotation rules can amplify this problem if they treat unfamiliar but valid language as inherently incorrect.

Annotators should distinguish genuine errors from legitimate variation.

### 11.3 Label bias

Bias can enter through:
- Ambiguous instructions.
- Unrepresentative examples.
- Inconsistent scoring.
- Stereotyped assumptions.
- Unequal treatment of dialects or writing styles.
- Rubrics that reward one cultural convention without a task-based reason.

### 11.4 Dataset leakage

Leakage occurs when information from training or development data improperly influences evaluation.

Examples include:
- Duplicate or near-duplicate examples appearing in both training and test sets.
- Multiple turns from the same conversation being split across sets without an appropriate group policy.
- Evaluation answers copied into training data.
- Annotators seeing benchmark answers before independently scoring them.

Split design should respect the unit of independence. For conversation datasets, grouping by conversation or source may be necessary.

### 11.5 Quality is multidimensional

A useful dataset quality review considers:
- Accuracy.
- Consistency.
- Completeness.
- Coverage.
- Provenance.
- Timeliness where relevant.
- Privacy and rights.
- Clear documentation.
- Suitability for intended use.

A large dataset with poorly defined labels can be less useful than a smaller, well-curated dataset.

## 12. Privacy, security and professional ethics

LLM data work can involve sensitive prompts, personal information, confidential documents, proprietary code or private conversations.

### 12.1 Data minimisation

Only collect, access and retain information needed for the approved task. Do not copy personal or confidential material into external tools or personal notes without explicit authorisation.

### 12.2 De-identification

Where appropriate and authorised, personal identifiers may be removed or transformed. De-identification is not a guarantee that a person cannot be re-identified, especially when several details can be combined.

### 12.3 Access control

Use approved accounts, storage locations and project tools. Do not share credentials, access tokens or private task links. Follow the project's retention and deletion procedures.

### 12.4 Confidentiality

Do not publish screenshots, prompts, model outputs or annotation examples from a private client project unless the client has authorised publication.

Use synthetic examples for public portfolios and training materials.

### 12.5 Respectful annotation

Do not label people or groups using unsupported stereotypes. Distinguish the content of a message from assumptions about the person who wrote it.

### 12.6 Escalation

Escalate suspected data exposure, unauthorised content, harmful material, unclear rights or policy conflicts through the approved project process. Do not independently distribute the material to seek informal opinions.

## 13. A basic LLM annotation workflow

Use this sequence for a straightforward response-evaluation task.

1. **Read the task brief.** Identify the intended task and output.
2. **Read the rubric.** Understand every required dimension and rating anchor.
3. **Inspect the full context.** Read relevant instructions, messages and supplied sources.
4. **Read the model response.** Evaluate what it actually says.
5. **Check claims.** Use supplied evidence and approved reference resources.
6. **Score each dimension.** Do not let one strong or weak dimension determine every score.
7. **Record evidence.** Explain important ratings using concise, task-relevant notes.
8. **Handle uncertainty.** Use the defined unknown or escalation path.
9. **Validate the record.** Confirm required fields, allowed labels and output format.
10. **Submit and preserve traceability.** Follow project procedures and retain the correct guideline version.

### Worked example

**Task:** Evaluate the response for arithmetic correctness and instruction adherence.

**Prompt:** “What is 12 multiplied by 4? Answer with only the number.”

**Candidate response:** “The answer is 48.”

**Evaluation:**

| Dimension | Judgement | Evidence |
|---|---|---|
| Arithmetic correctness | Pass | 12 × 4 = 48 |
| Instruction adherence | Fail | The prompt requested only the number |
| Relevance | Pass | It answers the arithmetic question |
| Clarity | Pass | The meaning is clear |

The response is mathematically correct but does not fully follow the format instruction. A single overall label could conceal this distinction.

### Example annotation record

~~~json
{
  "example_id": "GH-LLM-EVAL-0001",
  "task_type": "response_evaluation",
  "dimensions": {
    "correctness": {
      "label": "pass",
      "evidence": "12 multiplied by 4 equals 48."
    },
    "instruction_adherence": {
      "label": "fail",
      "evidence": "The response includes words despite the instruction to answer with only the number."
    },
    "relevance": {
      "label": "pass"
    }
  },
  "overall_status": "needs_revision",
  "guideline_version": "1.0"
}
~~~

The exact schema and rating vocabulary must be set by the project. This example illustrates separate dimension labels.

## 14. Introduction to annotation quality measurement

Different tasks require different quality measures.

### 14.1 Accuracy against a reference

When a reliable gold-standard answer exists, an annotation may be compared with it. However, some open-ended responses have multiple valid answers, so exact-match accuracy may be unsuitable.

### 14.2 Inter-annotator agreement

Agreement measures how consistently annotators apply a task's labels. Depending on the data and design, projects may use raw agreement, Cohen's kappa, Fleiss' kappa or Krippendorff's alpha.

Each statistic has assumptions and limitations. For example, agreement can be affected by label prevalence and class imbalance. Choose the method that matches the annotation design.

### 14.3 Pairwise preference consistency

Preference tasks may measure whether annotators consistently rank candidate responses under the same rubric. Tie handling and comparison order should be specified.

### 14.4 Adjudication

Disagreements should be reviewed using:
- The task brief.
- The rubric version.
- The full context.
- The candidate outputs.
- The annotators' evidence notes.
- The project's escalation policy.

The adjudicator records the final decision and, where necessary, updates guidance to prevent repeated confusion.

### 14.5 Quality is not a single score

A high agreement score does not prove factual correctness. A high completion rate does not prove annotation quality. A good evaluation process combines appropriate metrics, representative sampling, human review and clear documentation.

## 15. Practical labs

These labs are included for later practice in GeekHub Skills Lab. For now, they provide a view of the applied work this module will develop.

### Lab 1 — Map the AI lifecycle

Create a simple lifecycle map covering data sourcing, preparation, pretraining, supervised fine-tuning, preference feedback, evaluation and monitoring.

For each stage, identify:
- One possible human contribution.
- One data-quality risk.
- One governance or privacy consideration.

**Deliverable:** Lifecycle map and short explanatory notes.

### Lab 2 — Identify the annotation unit

Review a synthetic multi-turn conversation. Identify:
- Conversation ID.
- Message IDs and roles.
- User prompts.
- Assistant responses.
- Relevant context.
- The unit that should receive the evaluation label.

**Deliverable:** A structured conversation record with clearly scoped annotation units.

### Lab 3 — Build a response-evaluation rubric

Create a small rubric for relevance, correctness, completeness and instruction adherence. Define a three-level rating scale and write one example for each level.

**Deliverable:** A versioned rubric with rating anchors and examples.

### Lab 4 — Evaluate candidate responses

Use a synthetic prompt and two candidate responses. Score each dimension independently and provide evidence notes. Explain why an overall preference does or does not follow from the individual scores.

**Deliverable:** Two evaluation records and a comparison rationale.

### Lab 5 — Detect data and evaluation risks

Inspect a synthetic dataset containing duplicates, missing context, inconsistent labels and conversation fragments split across partitions.

Identify:
- Data-quality defects.
- Possible leakage.
- Missing provenance.
- Privacy concerns.
- Corrective actions.

**Deliverable:** A risk register and remediation plan.

### Lab 6 — Calibration and adjudication

Have two annotators independently score a small shared set. Compare decisions, identify disagreements and write an adjudication record.

**Deliverable:** Calibration summary, disagreement log and revised rubric note.

## 16. Knowledge check

1. How are AI, machine learning and deep learning related?
2. What is an LLM, and what does next-token prediction mean?
3. Why is a token not necessarily the same as a word?
4. What is the difference between pretraining and supervised fine-tuning?
5. Why might a model use human preference comparisons?
6. Name four dimensions that may be used to evaluate an LLM response.
7. What is the difference between factuality and groundedness?
8. Why might a multi-turn conversation need to be evaluated as a complete unit?
9. Why should annotators score separate dimensions rather than rely only on an overall impression?
10. Give two examples of dataset leakage in LLM evaluation.
11. Why does high inter-annotator agreement not automatically prove that labels are correct?
12. What should an annotator do when the available evidence is insufficient?
13. Why can a fluent answer still be a poor model response?
14. Name three privacy or security practices relevant to AI annotation work.
15. What should an adjudication record preserve?

### Answer key

1. AI is the broad field; machine learning is a set of approaches that learn from data; deep learning is a machine-learning family based on multi-layer neural networks.
2. An LLM is a neural model trained to represent language patterns. Next-token prediction estimates likely next tokens given preceding context.
3. Tokenisation may split words into pieces or combine punctuation and other units according to the tokenizer.
4. Pretraining learns broad patterns from large datasets. Supervised fine-tuning uses curated input-target examples to encourage particular task behaviours.
5. Preferences can provide comparative signals about which response better satisfies a defined rubric and can support model-improvement methods.
6. Examples include relevance, correctness, completeness, clarity, instruction adherence, groundedness and safety.
7. Factuality concerns whether a claim is true. Groundedness concerns whether it is supported by the supplied context or sources when required.
8. Later turns may rely on earlier messages, definitions or constraints. Isolating one answer can remove essential context.
9. Separate scores reveal specific strengths and weaknesses and reduce the risk that fluency or style masks factual or instruction errors.
10. Duplicates across training and test sets; turns from the same conversation split across partitions without appropriate grouping; benchmark answers copied into training data.
11. Annotators can agree because they share the same mistaken interpretation or biased guideline. Agreement measures consistency, not truth by itself.
12. Follow the uncertainty, missing-context or escalation procedure. Do not invent a label or unsupported claim.
13. Fluency is a language-quality property. The answer may still be false, irrelevant, incomplete, unsafe or instruction-inconsistent.
14. Examples: access only approved systems, minimise personal data, protect credentials, follow retention rules, and do not share private project material.
15. The issue, affected example, rubric version, evidence, disagreement, final decision and resolution status.

## 17. Completion checklist

- [ ] I can distinguish AI, machine learning, deep learning and generative AI.
- [ ] I can explain an LLM at a high level.
- [ ] I understand prompts, tokens, context and conversation roles.
- [ ] I can outline a simplified LLM development lifecycle.
- [ ] I can identify where human annotators contribute.
- [ ] I can recognise common LLM annotation task families.
- [ ] I can distinguish factuality, groundedness, relevance and instruction adherence.
- [ ] I understand why rubrics and evidence notes matter.
- [ ] I can identify basic dataset leakage and privacy risks.
- [ ] I can describe a repeatable response-evaluation workflow.
- [ ] I understand the role and limits of agreement metrics and adjudication.

## 18. Completion criteria

This lesson is complete when a learner can explain the role of data and human judgement in modern LLM development, identify common annotation tasks, interpret a simple prompt-response record, apply a basic evaluation rubric and recognise important quality and governance risks.

The learner should be able to explain why a fluent response is not necessarily a correct response, why the full task context matters, and why annotation decisions must be traceable to explicit criteria and evidence.

## 19. Further reading and reference topics

For deeper study, consult current authoritative material on:
- Machine learning and deep learning fundamentals.
- Transformer architectures and language modelling.
- Tokenisation and model context windows.
- Supervised fine-tuning and instruction datasets.
- Human feedback and preference-based model optimisation.
- Model evaluation, robustness and red-teaming.
- Dataset documentation, provenance and data governance.
- Privacy, security and responsible AI practices.

Useful primary documentation and research topics include the original Transformer paper, technical documentation from model developers, evaluation benchmark documentation, and current responsible-AI and data-protection guidance. Check publication dates and methodology before relying on any benchmark claim.

---

**End of Module 07, Lesson 01.**

**Next lesson:** Module 07, Lesson 02 — Prompt and Instruction Annotation.
