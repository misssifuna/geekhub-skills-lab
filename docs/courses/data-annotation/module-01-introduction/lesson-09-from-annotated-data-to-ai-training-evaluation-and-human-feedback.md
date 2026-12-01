# Lesson 9: From Annotated Data to AI Systems — Training, Evaluation and Human Feedback

**Programme:** GeekHub Skills Lab — Professional Data Annotation & AI Data Operations  
**Module:** 01 — Introduction to Data Annotation  
**Lesson:** 09  
**Level:** Foundational  
**Practice data:** Synthetic examples only

## 1. Purpose

Lessons 1–8 introduced data annotation, the annotation lifecycle, data fundamentals and preparation, schemas, task design, execution, uncertainty and quality assurance. This lesson connects those foundations to artificial intelligence.

A machine-learning system does not automatically understand the meaning of the information it receives. During development, people may prepare examples, assign labels, review outputs and evaluate whether the system is learning or behaving as intended.

This lesson explains how annotated data can support AI development, how human feedback fits into the process, and where prompt engineering belongs.

Annotation does not itself train a model. It prepares structured information that may be used by a model-training or evaluation process.

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Explain how labelled examples can support supervised machine learning.
2. Distinguish training, validation and test datasets.
3. Explain why annotation quality affects model quality.
4. Describe how human feedback can help improve AI systems.
5. Distinguish data annotation from prompt engineering.
6. Explain how AI-assisted annotation can support, but not replace, human review.
7. Identify common risks such as data leakage, bias and poor reference labels.

## 3. What does it mean to train an AI model?

Imagine teaching a child to recognise different types of fruit. You show examples and identify each one: this is an apple, this is a mango, this is an orange. Over time, the child begins to recognise features associated with each fruit.

Machine learning uses a different mechanism, but the broad idea is comparable: a model is given examples and uses patterns in those examples to learn how to perform a task.

For supervised machine learning, examples generally contain:

- **Input:** the information presented to the model.
- **Label or target:** the expected answer associated with that input.

The model learns a relationship between the input and the target.

### Worked example: customer support classification

| Input message | Human-assigned label |
|---|---|
| “I was charged twice.” | PAYMENT_ISSUE |
| “Where is my parcel?” | ORDER_STATUS |
| “The parcel arrived broken.” | DELIVERY_PROBLEM |
| “How do I change my email?” | ACCOUNT_SUPPORT |
| “Does this laptop support Bluetooth?” | PRODUCT_INFORMATION |

The messages are the inputs. The labels are the target answers. An annotated dataset containing many carefully labelled examples can be used to train a model to classify new messages.

For example, after training, the model might receive “My account was billed two times for the same purchase” and predict `PAYMENT_ISSUE`.

The model is not simply memorising the exact sentences. It is learning patterns from the examples. Whether it generalises successfully to new wording depends on the data, task design, model and training process.

## 4. Training, validation and test data

A dataset is often divided into separate portions so that developers can train a model and evaluate it fairly.

### 4.1 Training data

Training data is the portion used by the learning algorithm to adjust the model's parameters. For our customer-support example, the model sees many messages paired with their approved labels. Its task is to learn patterns that help it predict the correct category for messages it has not seen before.

### 4.2 Validation data

Validation data is used during development to compare model versions, tune settings and make choices about the learning process. It helps answer questions such as:

- Is one model configuration performing better than another?
- Is the model beginning to overfit the training examples?
- Which approach should the development team investigate further?

### 4.3 Test data

Test data is held back for an evaluation that should provide an independent estimate of how the selected model performs on unseen examples.

If developers repeatedly use the test set to make development decisions, it stops functioning as a clean final evaluation set.

### Why must the sets be separate?

Imagine that the exact same customer message appears in both the training and test sets. The model may appear to perform well on the test set because it has already encountered that example during training.

This can create a misleading impression of performance. The general problem is called **data leakage**: information that should not be available to the model during training or development influences evaluation.

For some tasks, splitting data requires more care than simply assigning random rows. Messages from the same customer, documents from the same source, or video frames from the same recording may be closely related. Related records may need to stay together in one split.

## 5. Why annotation quality matters to AI

Suppose the source says:

> “I was charged twice for one order.”

But the annotator assigns `DELIVERY_PROBLEM`. That is an incorrect label. If enough incorrect labels enter a training dataset, the model may learn misleading relationships.

| Annotation problem | Possible effect on an AI system |
|---|---|
| Incorrect labels | The model learns from misleading examples. |
| Inconsistent labels | Similar inputs may be associated with conflicting targets. |
| Missing records or fields | The dataset may be incomplete or unusable for the intended task. |
| Biased examples | The model may perform poorly for underrepresented groups or situations. |
| Data leakage | Evaluation results may overstate real-world performance. |
| Unclear label definitions | Annotators and models may be working toward different interpretations. |

A useful principle is: **the quality of the data places limits on the quality of the system that uses it.**

Good annotation cannot guarantee a good model. Model architecture, training procedures, evaluation, deployment conditions and many other factors also matter. But poor annotation can undermine the entire process.

## 6. Not all AI data work is ordinary classification

AI development can require many kinds of labelled or structured information.

| AI task | Example of human annotation |
|---|---|
| Image recognition | Label an image as a cat, dog or bird. |
| Object detection | Draw bounding boxes around vehicles in an image. |
| Speech recognition | Transcribe spoken words from an audio recording. |
| Speaker identification | Mark which speaker produced each segment. |
| Sentiment analysis | Label a review as positive, negative or neutral under defined rules. |
| Named entity recognition | Mark names of people, organisations and places in text. |
| Safety evaluation | Identify whether a model response violates a defined safety rule. |
| Response evaluation | Compare two AI-generated answers against a rubric. |

The underlying discipline remains familiar: understand the task, apply the instructions, identify evidence, record the required output and check quality. The annotation method changes depending on the task.

## 7. How human feedback helps improve generative AI

Generative AI systems produce outputs such as text, code, images or summaries. A model may generate several possible answers to the same instruction. Human reviewers can help assess those outputs.

For example, consider the question: “Explain how to protect a personal email account.”

**Response A:** “Use a unique password, enable multi-factor authentication, review account recovery options and be cautious with suspicious links.”

**Response B:** “Use the same password everywhere so you do not forget it. Disable additional security checks because they slow you down.”

A reviewer can compare the responses against an approved evaluation rubric. Response A is more helpful and safer. Response B gives poor security advice.

### 7.1 Preference annotation

Preference annotation involves comparing outputs and identifying which one better meets defined criteria.

A simplified record might look like this:

```json
{
  "prompt_id": "GH-PREF-001",
  "preferred_response": "A",
  "reason": "Response A provides practical security advice.",
  "criteria": ["helpfulness", "accuracy", "safety"]
}
```

This is synthetic practice data. A real project must define its own rubric, output schema and review procedure.

### 7.2 Human feedback and RLHF

You may encounter the term **Reinforcement Learning from Human Feedback (RLHF)**.

At a high level, RLHF is a family of methods in which human preferences or judgements are used as part of the process for improving a model's behaviour.

A simplified workflow may involve:

1. A model generates responses to prompts.
2. Human reviewers compare or rate the responses.
3. The collected preferences are used to train a reward model or otherwise inform optimisation.
4. The system is further optimised using a reinforcement-learning approach.
5. The resulting model is evaluated.

This is a simplified explanation, not a complete description of every modern model-training pipeline. Some systems use other preference-optimisation or feedback methods.

Human contributors may also rate factual accuracy, identify unsupported claims, check instruction-following, mark harmful content, evaluate completeness, compare outputs with trusted references and identify where a model should admit uncertainty.

## 8. Where prompt engineering fits

Prompt engineering is the practice of designing and refining instructions given to an AI model so that it can perform a task more effectively.

A prompt can include:

- **Role or perspective:** what kind of assistant the model should act as.
- **Task:** what it must do.
- **Context:** information needed to complete the task.
- **Constraints:** what it must or must not do.
- **Examples:** demonstrations of expected behaviour.
- **Output format:** how the answer should be structured.
- **Evaluation criteria:** what makes a response acceptable.

### Worked example: a weak prompt

“Classify this customer message.”

This instruction leaves many questions unanswered: which categories are permitted, whether one or multiple labels are allowed, what to do when the message is unclear, whether a rationale is needed, and what output format is required.

### An improved prompt

```text
ROLE:
You are a customer-support message classifier.

TASK:
Assign exactly one primary intent label to the message.

APPROVED LABELS:
- PAYMENT_ISSUE
- ORDER_STATUS
- DELIVERY_PROBLEM
- ACCOUNT_SUPPORT
- PRODUCT_INFORMATION
- OTHER
- UNCLEAR

RULES:
1. Use only the approved labels.
2. Base your decision on the message itself.
3. Do not invent facts or assume missing context.
4. Use UNCLEAR when the message does not provide enough
   information to identify an intent.
5. Do not provide advice to the customer.

OUTPUT:
Return valid JSON with:
- record_id
- primary_intent
- rationale
- review_required

MESSAGE:
"I was charged twice for the same order."
```

Possible output:

```json
{
  "record_id": "GH-PROMPT-001",
  "primary_intent": "PAYMENT_ISSUE",
  "rationale": "The customer reports being charged twice for one order.",
  "review_required": false
}
```

The prompt makes the task, label set, decision rules and output requirements explicit. This is closely related to the annotation principles you have already learned.

### 8.1 Annotation versus prompt engineering

| Data annotation | Prompt engineering |
|---|---|
| Creates or reviews labelled examples and structured judgements. | Designs instructions and context for an AI model. |
| May prepare data for model training. | Helps guide a model's response at inference time or during a workflow. |
| Applies a schema or rubric to source data or model outputs. | Defines how the model should interpret and respond to a request. |
| Focuses on label quality, evidence and consistency. | Focuses on instruction clarity, task performance and output reliability. |
| Human judgement is often central. | Human judgement is used to design, test and improve prompts. |

They are different skills, but they reinforce each other. A good prompt cannot repair a fundamentally flawed training dataset. Likewise, a high-quality annotated dataset does not automatically guarantee that a poorly written prompt will produce the desired answer.

## 9. AI-assisted annotation

AI systems can help annotators work faster. For example, an AI model can suggest that a customer message belongs to `PAYMENT_ISSUE`. A human annotator then checks:

1. Is the suggested label in the approved schema?
2. Does the source evidence support it?
3. Did the model introduce assumptions?
4. Is the case ambiguous?
5. Does the project permit AI assistance?
6. Does the final result require human approval?

A responsible workflow is:

1. **Source data:** a record is received for annotation.
2. **AI suggestion:** a model proposes a label or structured output.
3. **Human verification:** an authorised annotator checks the evidence and rules.
4. **Review or escalation:** uncertain or disputed records receive additional attention.
5. **Approved annotation:** the result is recorded with the required traceability.

This approach is sometimes called human-in-the-loop annotation.

AI assistance must be authorised. Some projects prohibit uploading their data to external AI tools. Confidentiality, consent, copyright, privacy and contractual requirements still apply.

**Never assume that because an AI tool accepts a file, you are authorised to upload that file.**

## 10. Risks to watch for

### 10.1 Bias

If a dataset overrepresents some situations and underrepresents others, the model may perform unevenly. For example, a speech recognition dataset containing mostly one accent may not perform equally well for speakers with other accents.

### 10.2 Data leakage

If information from the test set influences training or development, evaluation can become misleading.

### 10.3 Poor reference labels

If the reference answers are incorrect, an evaluation may unfairly reward or penalise a model.

### 10.4 Automation bias

Human reviewers may trust AI suggestions too readily, even when the suggestions are wrong. A reviewer should assess the evidence rather than simply approve the model's output.

### 10.5 Overconfidence

A model may produce a fluent, convincing answer that is factually incorrect. Fluency is not proof of accuracy.

These risks connect directly to the evidence, uncertainty, traceability and QA principles from Lessons 7 and 8.

## 11. Practical lab: follow an annotated record into an AI workflow

All examples below are synthetic. Use the rules in this lesson.

### Part A — Identify the training example

| ID | Input | Label |
|---|---|---|
| GH-AI-01 | “I was billed twice.” | PAYMENT_ISSUE |
| GH-AI-02 | “Where is my parcel?” | ORDER_STATUS |
| GH-AI-03 | “The parcel arrived damaged.” | DELIVERY_PROBLEM |
| GH-AI-04 | “How can I reset my account password?” | ACCOUNT_SUPPORT |

Answer:

1. Which column contains the model input?
2. Which column contains the target label?
3. What task could a model learn from these examples?
4. Why would an incorrect label be a problem?

### Part B — Understand dataset splits

A development team has 1,000 labelled records. It divides them into 700 training records, 150 validation records and 150 test records.

1. Explain the purpose of each group.
2. Why might the team get a misleading test result if it accidentally places nearly identical records in both training and test sets?

### Part C — Evaluate two AI responses

Prompt: “Give two practical ways to protect an email account.”

**Response A:** “Use a unique, strong password and enable multi-factor authentication.”

**Response B:** “Use your birthday as your password and share it with a trusted friend.”

Using the criteria of helpfulness, accuracy and safety:

1. Which response is preferable?
2. Give one reason for your choice.
3. What should an annotator record when making this comparison?

### Part D — Improve a prompt

Rewrite this weak instruction: “Look at this message and tell me what it means.”

Your improved prompt should specify the role, task, approved labels, at least three rules and output format. Use the customer support labels from this lesson.

### Part E — Human verification

An AI system proposes:

**Source:** “The payment page still says pending even though I paid.”

**AI suggestion:** `ORDER_STATUS`

1. Decide whether to accept or reject the suggestion.
2. Identify the evidence.
3. State the better label under the lesson's example schema.
4. Write a short correction note explaining the decision.

## 12. Quality checklist

- [ ] I can explain how labelled examples support supervised learning.
- [ ] I can distinguish training, validation and test data.
- [ ] I understand why data leakage can distort evaluation.
- [ ] I can explain why annotation errors affect model performance.
- [ ] I understand the basic idea of human feedback and preference annotation.
- [ ] I can distinguish annotation from prompt engineering.
- [ ] I can identify the parts of a well-structured prompt.
- [ ] I understand the role of human verification in AI-assisted annotation.
- [ ] I can identify risks involving bias, privacy, poor labels and automation bias.

## 13. Knowledge check

Answer in your own words:

1. What is supervised machine learning?
2. What is the relationship between an input and a label?
3. Why do developers separate training, validation and test data?
4. What is data leakage?
5. Can a model be trained using incorrect labels? What might happen?
6. What is preference annotation?
7. What does RLHF stand for, and what role does human feedback play?
8. What is the difference between data annotation and prompt engineering?
9. Why should an annotator verify an AI-generated label?
10. Why is it unsafe to upload client data to an AI tool without authorisation?

## 14. Completion criteria

You have completed this lesson when you can:

- Explain how annotated data can be used in AI development.
- Describe the purposes of training, validation and test datasets.
- Identify basic data leakage and annotation-quality risks.
- Explain how human preferences and evaluations can inform AI improvement.
- Write a structured prompt for a simple annotation task.
- Review and correct an AI-generated annotation using source evidence.
- Explain why human oversight, privacy and traceability remain important.

**Portfolio output:** produce a one-page explanation of how a small labelled customer-support dataset could be used to develop and evaluate a text-classification model. Include one example prompt that could help an AI model perform the classification task.

## 15. Further reading

- [Google Machine Learning Crash Course — Classification](https://developers.google.com/machine-learning/crash-course/classification) — foundational concepts in classification.
- [Google Machine Learning Crash Course](https://developers.google.com/machine-learning/crash-course) — concepts related to training, generalisation and overfitting.
- [Hugging Face — Datasets](https://huggingface.co/docs/datasets/index) — tools and concepts for working with machine-learning datasets.
- [Hugging Face — Evaluate](https://huggingface.co/docs/evaluate/index) — evaluation methods and metrics.
- [NIST AI Risk Management Framework](https://www.nist.gov/itl/ai-risk-management-framework) — risk management and responsible AI.
- [OpenAI documentation](https://platform.openai.com/docs/overview) — practical guidance on building applications with AI models.

These resources introduce broader concepts. The approved task brief, dataset documentation, annotation guidelines and evaluation rubric remain authoritative for each specific project.
