# Module 03 · Lesson 03: Sentiment Analysis and Emotion Annotation

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 03 — Text Annotation and NLP  
**Lesson:** 03  
**Estimated study time:** 90–120 minutes  
**Prerequisites:** Module 03, Lessons 01–02  
**Practice data:** Synthetic examples only

## 1. Purpose

In Lesson 01, we learned to identify the text unit being annotated. In Lesson 02, we classified text by categories such as topic and intent. We now examine two related but different annotation tasks: **sentiment analysis** and **emotion annotation**.

Sentiment analysis identifies the evaluative tone or polarity expressed in text, commonly positive, negative or neutral. Emotion annotation identifies a more specific emotional state, such as joy, sadness, anger, fear or frustration, when the text provides sufficient evidence.

These tasks are related, but they are not interchangeable. A customer can be disappointed without expressing anger. A message can be positive in sentiment while expressing relief. A sentence can discuss a frightening event without its writer expressing fear.

Our central rule is: **annotate what the text supports, not what you assume the writer feels.**

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Define sentiment analysis and emotion annotation.
2. Distinguish positive, negative, neutral and mixed sentiment.
3. Explain why sentiment polarity and specific emotions are different annotation dimensions.
4. Identify the target or aspect toward which sentiment is directed.
5. Recognise explicit and implicit sentiment.
6. Handle negation, sarcasm, contrast and mixed feelings carefully.
7. Apply an emotion taxonomy without inventing emotional states.
8. Use intensity labels only when the task defines them.
9. Record uncertainty and escalate ambiguous examples.
10. Produce a small sentiment and emotion annotation dataset with evidence-based notes.

## 3. Sentiment analysis: what is being labelled?

Sentiment analysis is the annotation of the evaluative attitude expressed in a text toward a target, topic, product, service, event or experience.

A common starting taxonomy is:

| Label | Meaning | Example |
|---|---|---|
| POSITIVE | Favourable evaluation or approval | “The support team solved my issue quickly.” |
| NEGATIVE | Unfavourable evaluation or criticism | “The service was unreliable.” |
| NEUTRAL | No clear positive or negative evaluation | “The office opens at eight.” |
| MIXED | Both positive and negative evaluations are expressed | “The delivery was late, but the product is excellent.” |

The task brief must say whether MIXED is an approved label. Some projects use only positive, negative and neutral, while others allow mixed sentiment or require separate aspect-level labels.

### Sentiment is not the same as topic

Consider:

“The delivery arrived two days late.”

- Topic: DELIVERY.
- Sentiment: likely NEGATIVE, if the delay is being evaluated as an unfavourable experience.
- Emotion: not necessarily ANGER, SADNESS or DISAPPOINTMENT unless the text supports that conclusion.

A topic tells us what the text is about. Sentiment tells us the evaluative tone. Emotion identifies a more specific feeling.

### Sentiment is not the same as intent

“I want to cancel my subscription.”

- Intent: CANCEL_SUBSCRIPTION.
- Topic: ACCOUNT or SUBSCRIPTION, depending on the taxonomy.
- Sentiment: not automatically negative. The writer may be calm, neutral or even positive about the decision.

Do not use an intent label as a substitute for sentiment.

## 4. Emotion annotation: moving beyond polarity

Emotion annotation identifies a specific emotional state expressed in the text. A project may use a small set of common categories or a more detailed taxonomy.

A training taxonomy might include:

| Emotion label | Working definition | Possible textual evidence |
|---|---|---|
| JOY | Expressed happiness or delight | “I am delighted with the result.” |
| SADNESS | Expressed sorrow or unhappiness | “I feel very sad about the loss.” |
| ANGER | Expressed anger or strong irritation | “I am furious about this treatment.” |
| FEAR | Expressed fear or apprehension | “I am afraid this will happen again.” |
| FRUSTRATION | Expressed irritation arising from an obstacle or repeated difficulty | “I have tried five times and it still fails.” |
| DISAPPOINTMENT | Expressed dissatisfaction because expectations were not met | “I expected much better.” |
| SURPRISE | Expressed reaction to something unexpected | “I never expected that result!” |
| RELIEF | Expressed release from worry or difficulty | “I am relieved that the issue is finally fixed.” |
| DISGUST | Expressed strong aversion or revulsion | “That experience was revolting.” |
| NO_CLEAR_EMOTION | No specific emotion is sufficiently expressed | “Your appointment is at 10:00.” |

This is an illustrative taxonomy, not a universal psychological model. Real annotation projects must define their own labels, boundaries, exclusions and permitted combinations.

### Why sentiment and emotion must be separated

| Text | Sentiment | Possible emotion |
|---|---|---|
| “I am delighted that you helped me.” | POSITIVE | JOY or RELIEF |
| “I am worried the payment may fail again.” | NEGATIVE or task-defined concern | FEAR / ANXIETY, if available |
| “I am disappointed, but I appreciate your effort.” | MIXED | DISAPPOINTMENT and APPRECIATION, if the taxonomy permits |
| “The meeting starts at noon.” | NEUTRAL | NO_CLEAR_EMOTION |

An emotion label should not be mechanically derived from a sentiment label. Negative sentiment does not always mean anger, and positive sentiment does not always mean joy.

## 5. Identify the target of sentiment

A message may express different sentiments toward different things. This is why some projects use **aspect-based sentiment annotation**.

An aspect is a specific feature, component or subject being evaluated.

Example:

“The course content is excellent, but the registration process is frustrating.”

| Aspect | Sentiment | Evidence |
|---|---|---|
| Course content | POSITIVE | “excellent” |
| Registration process | NEGATIVE | “frustrating” |

A single overall label could hide this distinction. If the task asks for aspect-based sentiment, annotate each relevant aspect separately.

### Northstar example

Synthetic customer message:

“The parcel arrived late, but the support agent was very helpful.”

Possible aspect-level annotations:

- DELIVERY: NEGATIVE — “arrived late”.
- CUSTOMER_SUPPORT: POSITIVE — “very helpful”.

Overall sentiment may be MIXED if the project defines an overall message label and both evaluations are important.

**Important:** Do not create aspect labels that are absent from the approved schema. If the task asks only for one overall sentiment, follow that instruction.

## 6. Explicit and implicit sentiment

### Explicit sentiment

The writer directly states an evaluation or feeling.

Examples:
- “I love the new dashboard.”
- “The waiting time was terrible.”
- “I am disappointed with the response.”

Explicit statements are often easier to annotate because the evidence is direct.

### Implicit sentiment

The writer communicates an evaluation without using an obvious sentiment word.

Examples:
- “I have contacted support six times and nobody has replied.”
- “The parcel arrived three weeks after the promised date.”
- “I completed the entire process in less than two minutes.”

These statements may imply dissatisfaction or satisfaction, but the annotation decision depends on the task's rules and context.

For example, “I have contacted support six times and nobody has replied” strongly suggests a negative experience in a customer-feedback task. However, if a project requires explicit emotional expressions only, the annotator should not infer a specific emotion.

### Evidence before interpretation

Ask:
1. What exact words or sentence structure support this label?
2. Is the sentiment explicit or implicit?
3. Does the task permit implicit sentiment?
4. Am I labelling the text or guessing the writer's private state?

If the evidence is insufficient, use the approved neutral, no-clear-emotion or review procedure.

## 7. Difficult language patterns

### A. Negation

Negation can reverse or weaken a statement.

| Text | Annotation consideration |
|---|---|
| “The service is good.” | POSITIVE |
| “The service is not good.” | Usually NEGATIVE |
| “I am not unhappy with the service.” | May be weakly positive or neutral; context and guideline matter |
| “I do not hate the new design.” | Does not necessarily mean the writer likes it |

Do not annotate by searching for individual positive or negative keywords. Read the complete expression.

### B. Sarcasm and irony

Sarcasm uses language whose intended meaning may differ from its literal wording.

Example:

“Brilliant. The website crashed again just before I could submit my form.”

The word “Brilliant” is positive in isolation, but the full sentence suggests negative evaluation.

Annotation rule:
- Read the full context.
- Look for contrast between literal wording and the described event.
- Apply the project's sarcasm guidance.
- If the intended tone cannot be established, flag uncertainty rather than confidently assigning a label.

Do not assume every exaggerated phrase is sarcastic.

### C. Contrast and concession

Words such as “but”, “although”, “however” and “despite” can connect different evaluations.

Example:

“The product is excellent, but delivery was disappointing.”

This contains positive and negative evaluations directed at different aspects. Aspect-based annotation is often more informative than forcing one label onto the entire sentence.

### D. Mixed feelings

Example:

“I am excited about joining the programme, but nervous about the final assessment.”

Possible emotion labels:
- EXCITEMENT
- NERVOUSNESS or FEAR, if the schema includes it

Possible overall sentiment: MIXED or NEUTRAL, depending on the project definition.

Do not force a single emotion when the task permits multiple emotions and the text clearly expresses more than one.

### E. Questions and requests

“Could you please help me? I am worried about losing my work.”

The request itself is an intent. The second sentence expresses concern. Annotate only the dimensions requested by the task.

### F. Quoted speech

“My manager said, ‘I am furious,’ but I think the issue is minor.”

Whose emotion is the task asking you to annotate: the message author, the quoted speaker, or every speaker? The guideline must answer this. Do not attribute quoted emotions to the author automatically.

### G. Describing an emotional event

“The film tells the story of a grieving family.”

This sentence discusses sadness but does not necessarily express sadness from the writer. Distinguish emotion *mentioned in the content* from emotion *expressed by the author*.

## 8. Emotion intensity: only when the schema requires it

Some annotation projects ask annotators to record the intensity of an expressed emotion. A simple illustrative scale might be:

| Level | Description | Example |
|---|---|---|
| 1 — Low | Mild or restrained expression | “I am a little disappointed.” |
| 2 — Moderate | Clear, ordinary expression | “I am disappointed with the delay.” |
| 3 — High | Strong or emphatic expression | “I am extremely disappointed and furious.” |

Intensity is not a measure of how serious the underlying event is. It describes the strength of the emotional expression in the text, according to the task definition.

Compare:
- “I am slightly worried.” — lower expressed intensity.
- “I am terrified.” — stronger expressed intensity.

Do not infer intensity from punctuation alone. Multiple exclamation marks, capital letters or repeated words may be relevant only if the guideline says they are.

If intensity is not part of the schema, do not add it to the output.

## 9. A repeatable annotation decision process

Use this sequence:

1. **Confirm the unit:** one message, sentence, document or aspect?
2. **Confirm the target:** overall message, a named aspect, the author, or a quoted speaker?
3. **Confirm the dimension:** sentiment, emotion, or both?
4. **Read the complete permitted context:** avoid keyword-only decisions.
5. **Identify evidence:** record the phrase or span supporting the label.
6. **Check language patterns:** negation, sarcasm, contrast, conditional wording and quotation.
7. **Apply the taxonomy:** use only approved labels and combinations.
8. **Apply intensity only if required:** follow the defined scale.
9. **Record uncertainty:** distinguish neutral from unclear or insufficient evidence.
10. **Submit and escalate:** preserve IDs, schema version and review status.

### A critical distinction: neutral versus uncertain

These are not automatically the same.

- **NEUTRAL:** the text has been assessed and no clear positive or negative sentiment is expressed.
- **UNCERTAIN / NEEDS_REVIEW:** the annotator cannot confidently decide because of ambiguity, missing context or unclear rules.
- **NO_CLEAR_EMOTION:** no specific emotion is sufficiently expressed, if this is an approved label.

A message can be neutral and clear. Another can be ambiguous and require review. Do not use neutral as a hiding place for uncertainty.

## 10. Worked example: Northstar sentiment and emotion protocol

**Project:** Northstar Customer Experience  
**Task ID:** NS-SENT-EMO-01  
**Unit:** One complete customer message  
**Sentiment mode:** Single overall label, with MIXED permitted  
**Emotion mode:** Multi-label, with NO_CLEAR_EMOTION permitted  
**Intensity:** Not collected in this task  
**Taxonomy version:** 1.0.0  
**Guideline version:** 1.0.0

### Sentiment labels

- POSITIVE
- NEGATIVE
- NEUTRAL
- MIXED

### Emotion labels

- JOY
- SADNESS
- ANGER
- FEAR
- FRUSTRATION
- DISAPPOINTMENT
- SURPRISE
- RELIEF
- DISGUST
- NO_CLEAR_EMOTION

### Annotation rules

1. Label the sentiment expressed in the message as a whole.
2. Select MIXED when both positive and negative evaluations are clearly expressed and neither can reasonably be ignored.
3. Assign emotion labels only when the text expresses an emotion supported by evidence.
4. More than one emotion may be selected when the task permits it and the text supports each one.
5. Do not infer emotion from the seriousness of an event alone.
6. Do not attribute a quoted speaker's emotion to the message author unless the task explicitly asks for all speakers.
7. Record an evidence phrase for each emotion label.
8. Use NEEDS_REVIEW as a separate review status where interpretation is genuinely unresolved.
9. Do not treat NEEDS_REVIEW as a sentiment or emotion label.

### Worked decisions

| ID | Synthetic message | Sentiment | Emotion | Evidence / note |
|---|---|---|---|---|
| NS-301 | “Your team solved the problem quickly. Thank you!” | POSITIVE | JOY or RELIEF, if supported by the project rule | Appreciation and successful resolution |
| NS-302 | “I am furious that nobody has responded.” | NEGATIVE | ANGER, FRUSTRATION | “furious”; “nobody has responded” |
| NS-303 | “The office closes at five.” | NEUTRAL | NO_CLEAR_EMOTION | Factual statement |
| NS-304 | “The course is excellent, but the registration process is terrible.” | MIXED | NO_CLEAR_EMOTION unless a specific emotion is expressed | Positive and negative aspect evaluations |
| NS-305 | “I am relieved that my account is working again.” | POSITIVE | RELIEF | “relieved” |
| NS-306 | “The film is about a family experiencing grief.” | NEUTRAL, absent an author evaluation | NO_CLEAR_EMOTION | Emotion is described, not necessarily expressed by author |

These are training decisions under the stated protocol. A production team should pilot the guidelines and resolve disagreements before large-scale annotation.

## 11. Practical lab — Annotate sentiment and emotion

Use the Northstar protocol in Section 10. Work with synthetic records only.

For each record, provide:
- Record ID.
- Sentiment label.
- Emotion label or labels.
- Evidence phrase.
- Review status: CLEAR or NEEDS_REVIEW.
- A short explanation.

### Part A — Annotate the messages

| ID | Synthetic message |
|---|---|
| LAB-301 | “I absolutely love how quickly the team resolved my issue.” |
| LAB-302 | “I have waited for three weeks. This is unacceptable.” |
| LAB-303 | “Your appointment has been moved to Thursday at 2 p.m.” |
| LAB-304 | “The product works beautifully, but the delivery was awful.” |
| LAB-305 | “I am worried that I might lose all my saved work.” |
| LAB-306 | “I am not disappointed with the support I received.” |
| LAB-307 | “Wonderful! Another error just as I was about to finish.” |
| LAB-308 | “I am happy the issue is fixed, although I am still frustrated by the delay.” |
| LAB-309 | “The report describes how the accident left the family devastated.” |
| LAB-310 | “I expected a response yesterday. Nobody has contacted me.” |
| LAB-311 | “My colleague wrote, ‘I am terrified,’ but I have not experienced any problem myself.” |
| LAB-312 | “The dashboard has three tabs and a search box.” |

Remember:
- Do not infer a specific emotion just because sentiment is negative.
- Do not assume every positive-sounding word is genuinely positive.
- Separate the author's expression from quoted or described emotion.
- Use NEEDS_REVIEW only when a real ambiguity remains.

### Part B — Identify the target or aspect

For each sentence, identify the aspect and its sentiment:

1. “The lessons are useful, but the mobile app is difficult to navigate.”
2. “The delivery was prompt, although the packaging was damaged.”
3. “The support agent was polite, but the issue remains unresolved.”

Explain why an overall message label may hide useful information.

### Part C — Distinguish sentiment from emotion

For each statement, explain the difference:

1. “I am angry about the delay.”
2. “The delay was disappointing.”
3. “I am relieved that the delay is over.”
4. “The delay was two days.”

Which statements contain explicit emotions? Which contain an evaluation? Which are factual?

### Part D — Review the annotation rules

A project manager proposes these rules:

- Every complaint must be labelled ANGER.
- Any message containing “great” must be POSITIVE.
- A serious incident always means the writer is AFRAID.
- NEUTRAL should be used whenever an annotator is unsure.
- Every message must receive exactly one emotion label.

Identify the problems in these rules and propose safer alternatives.

### Part E — Reflection

1. Which message was most difficult to annotate, and why?
2. Did you encounter a difference between what the text described and what the author expressed?
3. Which words or sentence structures changed your interpretation?
4. When would you request clarification from a project owner?
5. What additional examples would improve the guideline?

## 12. Quality checklist

Before submitting a sentiment or emotion annotation batch:

- [ ] The task unit and target are clear.
- [ ] The requested dimension is known: sentiment, emotion or both.
- [ ] Overall and aspect-level sentiment are not confused.
- [ ] Sentiment labels follow the approved taxonomy.
- [ ] Emotion labels are supported by textual evidence.
- [ ] Neutral is not used as a substitute for uncertainty.
- [ ] Negation and contrast have been considered.
- [ ] Sarcasm is interpreted using the complete context and project rules.
- [ ] Quoted speech is attributed correctly.
- [ ] Mentioned emotions are not automatically treated as author emotions.
- [ ] Mixed sentiment is used only when the schema permits it.
- [ ] Multiple emotions are assigned only when allowed and supported.
- [ ] Intensity is recorded only when required.
- [ ] Evidence phrases are accurate and traceable to the source.
- [ ] Ambiguous examples are flagged rather than guessed.
- [ ] Schema and guideline versions are recorded.

## 13. Knowledge check

1. What is sentiment analysis?
2. How does emotion annotation differ from sentiment analysis?
3. What is the difference between positive, negative, neutral and mixed sentiment?
4. Why is a negative message not necessarily an expression of anger?
5. What is aspect-based sentiment annotation?
6. Explain explicit versus implicit sentiment.
7. Why can the word “great” be misleading when annotating sarcasm?
8. How can negation change the interpretation of a sentence?
9. Why should an annotator distinguish quoted emotion from the author's emotion?
10. What is the difference between neutral and uncertain?
11. When should a project use an intensity scale?
12. Why should emotion labels have evidence phrases?
13. What is the risk of inferring emotion from the seriousness of an event?
14. When is MIXED an appropriate sentiment label?
15. Why must the annotation taxonomy define whether multiple emotions are allowed?

## 14. Completion criteria

You complete this lesson when you can:

- Explain sentiment polarity and emotion annotation.
- Distinguish topic, intent, sentiment and emotion.
- Annotate mixed and aspect-level sentiment according to a task brief.
- Recognise explicit and implicit emotional evidence.
- Handle negation, sarcasm, contrast and quoted speech cautiously.
- Distinguish neutral, no-clear-emotion and needs-review outcomes.
- Apply an approved emotion taxonomy without inventing labels.
- Produce a small dataset with evidence phrases and review status.

**Lesson deliverable:** a synthetic sentiment-and-emotion dataset, an aspect-level annotation sample, an evidence log and a short list of guideline clarifications.

## 15. Looking ahead

In Lesson 04, we will study **named entity recognition and span annotation**. We will learn how to identify people, organisations, locations, dates and other entity types, mark their exact text boundaries, and apply consistent span rules.

## 16. Further reading

- [Hugging Face — Text classification](https://huggingface.co/tasks/text-classification): an overview of text-classification applications, including sentiment analysis.
- [Hugging Face Transformers — Text classification](https://huggingface.co/docs/transformers/tasks/sequence_classification): a practical technical introduction to sequence classification.
- [spaCy — Rule-based matching](https://spacy.io/usage/rule-based-matching): useful background on identifying text patterns; matching words alone is not a substitute for contextual annotation.
- [NRC Emotion Lexicon](https://saifmohammad.com/WebPages/NRC-Emotion-Lexicon.htm): a research resource for word-emotion associations. Lexicon matches should not be treated as definitive human emotion labels.
- [SemEval](https://semeval.github.io/): shared tasks and research in semantic evaluation, including work related to sentiment and emotion.

These resources provide technical and research context. The approved project brief, taxonomy and annotation guidelines remain authoritative for any production task.
