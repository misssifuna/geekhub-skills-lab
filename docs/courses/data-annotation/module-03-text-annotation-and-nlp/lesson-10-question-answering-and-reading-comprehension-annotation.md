# Module 03 · Lesson 10: Question Answering and Reading Comprehension Annotation

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 03 — Text Annotation and NLP  
**Lesson:** 10  
**Estimated study time:** 90–120 minutes  
**Prerequisites:** Module 03, Lessons 01–09  
**Practice data:** Synthetic examples only

## 1. Purpose

Question answering (QA) systems receive a question and produce an answer. Reading comprehension tasks test whether a system can use a passage or document to identify the information needed to answer that question.

For annotation professionals, the challenge is not simply to produce an answer that sounds plausible. It is to determine whether the supplied source contains enough evidence, locate the exact supporting passage, preserve qualifications and answer only what was asked.

**Question answering annotation** is the structured process of interpreting questions, identifying answerability, locating evidence and recording or evaluating answers under a defined schema.

The central rule is: **answer from the permitted evidence, not from what you happen to know or what seems likely.**

This lesson builds on earlier skills:
- Text classification helps identify question types and intent.
- Named Entity Recognition helps locate people, organisations, dates and other entities.
- Coreference resolution helps interpret references such as “she”, “the company” or “that decision”.
- Summarisation helps distinguish essential facts from surrounding detail.
- Evidence-based annotation helps separate what the source says from what an annotator assumes.

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Explain question answering and reading comprehension annotation.
2. Distinguish extractive, abstractive, open-domain and closed-domain QA.
3. Identify the question's intent and expected answer type.
4. Determine whether a question is answerable from the permitted source.
5. Locate and record evidence spans.
6. Produce answers that are complete, concise and faithful to the evidence.
7. Recognise unanswerable, ambiguous, underspecified and multi-hop questions.
8. Distinguish explicit facts from inference and outside knowledge.
9. Evaluate answers using a consistent rubric.
10. Represent uncertainty, missing information and conflicting evidence correctly.

## 3. What is question answering annotation?

A question answering task usually contains:
- a question;
- a source passage or document, when the task is source-grounded;
- an answer, if the question is answerable;
- evidence showing where the answer came from;
- a status or label describing answerability.

Example:

**Passage:** “Northstar opened its Eldoret service desk in March 2025. The desk handles account enquiries and payment support.”

**Question:** “When did Northstar open its Eldoret service desk?”

**Answer:** “March 2025.”

**Evidence:** “opened its Eldoret service desk in March 2025.”

The answer is short, but the annotation is more than the answer text. It includes the evidence and the decision that the passage supports the answer.

### QA versus related NLP tasks

| Task | Main question |
|---|---|
| Text classification | Which category does this text belong to? |
| Named Entity Recognition | Which named entities or entity spans appear? |
| Information extraction | Which structured facts can be extracted? |
| Summarisation | What are the most important points? |
| Question answering | What answer addresses this question, based on permitted evidence? |
| Coreference resolution | Which mentions refer to the same entity? |

These tasks can work together, but they are not interchangeable.

## 4. Types of question answering

### A. Extractive question answering

The answer is a span copied from the source.

Passage:
“The workshop will take place in Kitale on 18 July.”

Question:
“Where will the workshop take place?”

Answer:
“Kitale.”

The answer text is found directly in the passage.

### B. Abstractive question answering

The answer is written in new wording while preserving the source meaning.

Passage:
“The application cannot be used without an internet connection.”

Question:
“What limitation affects offline use?”

Answer:
“The application requires an internet connection.”

The wording differs from the passage, but the answer is supported.

### C. Closed-domain question answering

The system answers from a defined collection or domain, such as an organisation's approved knowledge base, product documentation or a supplied set of policies.

### D. Open-domain question answering

The system may use a broad body of information to answer general questions. The permitted sources and verification rules must still be defined.

### E. Single-hop and multi-hop questions

A single-hop question can be answered from one relevant fact.

A multi-hop question requires combining two or more facts.

Passage:
“Lina manages the Kitale office. The Kitale office opened in 2022.”

Question:
“When did the office managed by Lina open?”

The answer requires linking Lina to the Kitale office, then linking that office to its opening year.

Do not call a question multi-hop merely because the answer appears in a long passage. The answer must actually require combining separate pieces of information.

## 5. Understand the question before answering

Identify what the question is asking for.

| Question word or form | Typical answer type |
|---|---|
| Who? | Person, group or role |
| What? | Object, event, action or explanation |
| Where? | Place or location |
| When? | Date, time or period |
| Why? | Reason or cause, if supported |
| How? | Method, process or manner |
| How many? | Count or quantity |
| Which? | Selection from a defined set |
| Is/Did/Can? | Yes/no or a qualified response |
| Compare… | Similarities, differences or relationship |

This is a guide, not a rigid rule. A question may contain more than one information need.

### Break compound questions into parts

Question:
“Who approved the request, and when was the approval recorded?”

This asks for:
1. The approver.
2. The date or time the approval was recorded.

A complete answer must address both parts, or clearly state which part cannot be determined.

### Preserve the question's scope

If asked “Which department approved the request?”, do not answer with the organisation's name.

If asked “When was the request submitted?”, do not substitute the approval date.

If asked “Why was the request rejected?”, do not invent a reason simply because the source states that it was rejected.

## 6. Answerability: can the source support an answer?

A question is answerable when the permitted source contains sufficient evidence to provide the requested answer under the project's rules.

Useful answerability labels include:

| Status | Meaning |
|---|---|
| ANSWERABLE | The source contains sufficient evidence |
| UNANSWERABLE | The permitted source does not provide the requested information |
| AMBIGUOUS | The source supports more than one plausible interpretation |
| UNDERSPECIFIED | The question lacks information needed to identify the intended answer |
| CONFLICTING | The permitted sources contain incompatible evidence |
| OUT_OF_SCOPE | The question cannot be answered under the task's source or domain restrictions |

A project may combine or rename these labels. Use its approved taxonomy.

### Unanswerable is a valid result

Passage:
“The community meeting took place on Tuesday. Members discussed the proposed water project.”

Question:
“How many people attended the meeting?”

The passage does not state the attendance count.

Correct annotation:
- Status: UNANSWERABLE
- Answer: null or the project's approved unanswerable marker
- Evidence note: “The passage gives no attendance figure.”

Incorrect answer:
“About 30 people.”

Even if 30 seems plausible, it is invented.

### Do not confuse absent evidence with a negative answer

Passage:
“The report does not mention whether the system was tested.”

Question:
“Was the system tested?”

The correct response is not necessarily “No”. The passage says the information is not reported. It does not establish that testing did not happen.

Distinguish:
- **No:** the source explicitly establishes a negative.
- **Not stated:** the source does not provide the information.
- **Unknown:** the answer cannot be determined from the permitted evidence.

## 7. Evidence spans and answer grounding

An **evidence span** is the exact portion of a source that supports an answer.

Evidence annotation makes answers auditable. A reviewer should be able to move from the answer to the source and see why the answer was given.

Example:

Passage:
“On 12 February, the county library launched its mobile reading programme in Kiminini.”

Question:
“When was the mobile reading programme launched?”

Answer:
“12 February.”

Evidence span:
“On 12 February”

A useful evidence record may contain:
- source_id;
- document_id or passage_id;
- start_offset;
- end_offset;
- exact_evidence_text;
- answer_id;
- evidence_role, if multiple spans are used.

### Span-boundary rules

Follow the project's rules for:
- inclusive or exclusive end offsets;
- character or token indexing;
- Unicode character handling;
- whitespace and punctuation;
- multiple evidence spans;
- overlapping spans;
- normalised versus original text.

Never calculate or copy offsets using a different convention from the project schema.

### Evidence must support the whole answer

Question:
“Who approved the budget and when?”

If the source says:
“Amara approved the budget. The approval was recorded on 7 April.”

A complete answer requires both pieces of evidence:
- “Amara approved the budget”
- “recorded on 7 April”

One evidence span may not support every part of a compound answer.

## 8. Answer quality: accuracy and completeness

A good answer should be:

- **Correct:** the answer matches the source.
- **Grounded:** evidence supports every factual claim.
- **Complete:** it addresses all parts of the question.
- **Relevant:** it answers the question rather than introducing unrelated information.
- **Concise:** it avoids unnecessary detail.
- **Well-formed:** it follows the expected answer format.
- **Qualified:** it preserves uncertainty, conditions and attribution.

### Minimal sufficient answer

Question:
“Which town hosted the workshop?”

Source:
“The annual workshop was held in Kitale, where the regional team presented its findings.”

Good answer:
“Kitale.”

Overlong answer:
“The annual workshop was held in Kitale, where the regional team presented its findings.”

The longer answer is not necessarily wrong, but the extra information is not needed.

However, do not shorten an answer so much that it becomes ambiguous.

Question:
“Which date was the first payment made?”

If the source contains several payment dates, answer with the date clearly associated with the first payment, not simply the first date mentioned in the document.

## 9. Inference, outside knowledge and unsupported answers

Source-grounded QA must respect the source boundary.

Passage:
“Peter travelled from Nairobi to Kisumu on Monday. The journey took six hours.”

Question:
“What transport did Peter use?”

The passage does not say. A person might commonly travel by bus, car, train or plane, but none is established by the passage.

Correct status: UNANSWERABLE.

### Three evidence levels

| Evidence level | Example | Treatment |
|---|---|---|
| Explicit | “The meeting began at 9:00.” | Answer directly |
| Directly entailed | “The meeting lasted two hours. It began at 9:00.” Therefore it ended at 11:00, assuming the duration is exact and no interruption changes the definition. | Answer only if the task permits this inference |
| Unsupported | “The meeting was probably held in the town hall.” | Do not answer as fact |

Projects differ in whether they allow arithmetic, temporal reasoning, common-sense inference or external knowledge. The guideline must specify what is permitted.

### Attribution matters

Passage:
“The customer claimed that the parcel was damaged. The agent had not inspected it.”

Question:
“Was the parcel damaged?”

A source-faithful response is:
“The customer reported that it was damaged; the agent had not inspected it.”

Do not convert a customer's report into a verified finding.

## 10. Difficult question types

### A. Ambiguous questions

Question:
“When did he submit it?”

If the passage mentions several men and several documents, “he” and “it” may be unclear.

Use the wider context if available. Otherwise mark the question ambiguous or request clarification according to the task.

### B. Questions with false assumptions

Passage:
“The programme was proposed but has not been approved.”

Question:
“Why did the committee approve the programme?”

The question assumes approval occurred. The source contradicts that assumption.

A suitable answer:
“The passage says the programme was proposed but had not been approved.”

Do not accept a false premise merely because it appears in the question.

### C. Compound questions

Question:
“Who submitted the form, when was it submitted and what happened next?”

Break the question into three slots:
- submitter;
- submission date;
- subsequent event.

Answer only the slots supported by evidence.

### D. Comparative questions

Question:
“Which project started earlier?”

You need evidence for both projects' start dates. If one date is missing, the comparison may be unanswerable.

### E. Numerical questions

Question:
“How many applications were approved?”

Check:
- the relevant time period;
- the definition of approved;
- whether the source reports a total or a partial count;
- whether repeated entries are duplicates;
- whether the question asks for a count, percentage or rate.

Do not confuse “received”, “reviewed”, “accepted” and “approved”.

### F. Multi-hop questions

Question:
“Which year did the organisation's Eldoret branch open if the branch is managed by Amina?”

You may need to identify the branch managed by Amina and then locate its opening year. Record all evidence needed to support the chain.

### G. Conflicting evidence

If one source says a project began in March and another says April, do not choose arbitrarily. Follow source-authority and version rules, or mark the result conflicting.

## 11. A repeatable QA annotation workflow

1. **Read the task specification.** Confirm permitted sources, answer format and answerability labels.
2. **Read the question carefully.** Identify the exact information requested.
3. **Determine expected answer type.** Person, date, location, quantity, reason, explanation or another type.
4. **Read the relevant source in context.** Do not rely on isolated keywords.
5. **Locate candidate evidence.** Find the sentence or span that supports the answer.
6. **Resolve references.** Use context to interpret pronouns and descriptions.
7. **Check answerability.** Determine whether evidence is sufficient and unambiguous.
8. **Draft the minimum sufficient answer.** Address all parts without adding unsupported detail.
9. **Attach evidence.** Record exact spans and source identifiers.
10. **Verify every claim.** Ensure each answer component is supported.
11. **Apply status and uncertainty rules.** Use approved labels for unanswerable or conflicting cases.
12. **Run quality checks.** Review completeness, boundaries, formatting and provenance.

## 12. Worked example: Northstar knowledge-base QA

All names, organisations and events are fictional.

### Source passage

“Northstar Support introduced a password-reset service on 5 January 2026. Customers can request a reset through the help portal. A reset link expires after 30 minutes. If the link expires, the customer must request a new one. The service is available every day, but live agent assistance operates from 8:00 a.m. to 5:00 p.m. on weekdays.”

### Question 1

**Question:** When was the password-reset service introduced?

**Answer:** 5 January 2026.

**Evidence:** “introduced a password-reset service on 5 January 2026”

**Status:** ANSWERABLE

### Question 2

**Question:** How long does a reset link remain valid?

**Answer:** 30 minutes.

**Evidence:** “A reset link expires after 30 minutes.”

**Status:** ANSWERABLE

### Question 3

**Question:** What must a customer do if the reset link expires?

**Answer:** Request a new reset link.

**Evidence:** “the customer must request a new one.”

**Status:** ANSWERABLE

### Question 4

**Question:** Is live agent assistance available on Saturday?

**Answer:** The passage does not specify live agent assistance on Saturday. It states that live agent assistance operates on weekdays from 8:00 a.m. to 5:00 p.m.

**Evidence:** “live agent assistance operates from 8:00 a.m. to 5:00 p.m. on weekdays.”

**Status:** The project may classify this as UNANSWERABLE for Saturday availability. Do not infer weekend service hours.

### Question 5

**Question:** Is the password-reset service available on Saturday?

**Answer:** Yes. The service is available every day.

**Evidence:** “The service is available every day”

**Status:** ANSWERABLE

Notice the distinction between the self-service reset and live agent assistance. The service is available every day, but the passage limits live agent assistance to weekdays.

### Question 6

**Question:** How many customers used the service in January?

**Answer:** Not stated in the passage.

**Status:** UNANSWERABLE

### Illustrative annotation record

A simplified record might look like this:

    {
      "question_id": "NS-QA-006",
      "source_id": "NS-KB-001",
      "question": "How long does a reset link remain valid?",
      "answer": "30 minutes",
      "answerability": "ANSWERABLE",
      "evidence_text": "A reset link expires after 30 minutes.",
      "evidence_role": "direct_support",
      "review_status": "not_reviewed",
      "guideline_version": "1.0.0"
    }

The exact schema, span offsets and status vocabulary must be defined by the project. This example demonstrates the concepts, not a universal data contract.

## 13. Evaluating question-answering quality

A project should define a rubric that reflects its intended use.

| Dimension | What to inspect |
|---|---|
| Answer correctness | Does the answer match the evidence? |
| Evidence alignment | Does the cited span support the answer? |
| Completeness | Are all requested parts addressed? |
| Answerability decision | Was the question correctly marked answerable or unanswerable? |
| Attribution | Are statements attributed to the correct source or speaker? |
| Qualification | Are uncertainty and conditions preserved? |
| Format compliance | Does the output follow the schema? |

### Common QA annotation errors

- **Unsupported answer:** answer contains facts absent from the permitted source.
- **Wrong evidence:** selected span does not support the answer.
- **Incomplete answer:** one or more parts of the question are missing.
- **Wrong answer type:** gives a date when asked for a location, or vice versa.
- **False-premise acceptance:** accepts an assumption contradicted by the source.
- **Answerability error:** guesses when the correct status is unanswerable.
- **Over-answering:** adds irrelevant or unsupported detail.
- **Misattribution:** assigns a statement to the wrong person.
- **Reference-resolution error:** links a pronoun or description to the wrong entity.
- **Boundary error:** evidence span includes too much, too little or the wrong text.
- **Numerical error:** misreads a count, unit, date or comparison.
- **Source leakage:** uses outside information when the task requires source-only answers.

### A note on automatic evaluation

Some QA benchmarks use exact match or token-overlap measures. These can be useful, but they do not fully measure whether an answer is grounded, correctly attributed or appropriately qualified.

For example, “5 January 2026” and “January 5, 2026” may be equivalent even though their strings differ. Conversely, a response can share many words with a reference answer while making a crucial factual error.

Human review and evidence verification remain important.

## 14. Practical lab — Answer from evidence

All examples are synthetic. These exercises are included in the finished course material for later use in GeekHub Skills Lab.

### Part A — Identify question type

For each question, identify the expected answer type and whether it is single-hop or multi-hop.

1. “Who approved the budget?”
2. “When did the training begin?”
3. “How many participants completed the programme?”
4. “Which branch opened first?”
5. “What did the manager do after receiving the report?”
6. “Why was the application rejected?”

### Part B — Answer and cite evidence

Read this passage:

“On 14 March 2026, the fictional GreenSteps Centre opened a digital learning room in Kitale. The room contains 18 desktop computers and is managed by Ruth. Learners can use the room from Monday to Friday, between 9:00 a.m. and 4:00 p.m. Registration is free, but users must present a library membership card.”

Answer each question and quote the supporting evidence:

1. When did the learning room open?
2. Where is it located?
3. How many desktop computers does it contain?
4. Who manages the room?
5. On which days can learners use it?
6. What are the operating hours?
7. Is registration free?
8. What must users present?
9. How many learners used the room in its first week?
10. Does the passage state whether the room opens on Sunday?

For Questions 9 and 10, carefully distinguish missing information from an explicit negative.

### Part C — Detect false assumptions

Passage:

“The committee received the proposal on 2 June. It scheduled a review for 9 June. No approval decision had been made by the end of the report.”

Questions:
1. “Why did the committee approve the proposal?”
2. “When did the committee receive the proposal?”
3. “Was the proposal approved?”

For each, explain whether the question is answerable as written and correct any false premise.

### Part D — Resolve references

Passage:

“Lydia emailed Mark after the finance officer sent her the revised figures. He forwarded them to the project director.”

Questions:
1. Who received the revised figures?
2. Who forwarded them?
3. What does “them” most likely refer to?
4. Is the reference of “He” completely certain from this passage?
5. What additional context could resolve any ambiguity?

Explain which links are supported and which require caution.

### Part E — Handle answerability

Passage:

“The company opened its first office in 2020. It later established a second office in 2023. The report does not provide the number of employees at either office.”

Assign an answerability status and explain each decision:

1. When did the first office open?
2. When was the second office established?
3. How many employees worked at the first office?
4. Which office opened earlier?
5. How many offices are mentioned?

### Part F — Evidence-span annotation

Using Part B, create an evidence table with:

- question_id;
- question;
- answer;
- answerability;
- exact evidence text;
- source_id;
- review note.

For any unanswerable question, explain why no evidence span can support the requested answer.

### Part G — Quality review

Review this answer:

**Passage:** “The training began on 4 April. Twenty learners registered, and 16 completed the final assessment.”

**Question:** “How many learners completed the final assessment?”

**Proposed answer:** “Twenty learners completed the assessment.”

Identify the error, provide the corrected answer and explain the evidence.

### Part H — Reflection

1. What is question answering annotation?
2. How does extractive QA differ from abstractive QA?
3. What makes a question unanswerable?
4. Why is an unanswerable label a valid annotation outcome?
5. What is an evidence span?
6. How does a multi-hop question differ from a single-hop question?
7. Why should annotators identify false assumptions in questions?
8. What is the difference between “No” and “Not stated”?
9. Why must every part of a compound question be addressed?
10. Why is outside knowledge dangerous in source-grounded QA?

## 15. Quality checklist

Before submitting QA annotations:

- [ ] The approved task specification and source boundaries are understood.
- [ ] The question's exact information need has been identified.
- [ ] The expected answer type is correct.
- [ ] The complete relevant context has been read.
- [ ] Pronouns and references have been resolved using evidence.
- [ ] The answerability status follows the project's taxonomy.
- [ ] Every factual claim is supported by permitted evidence.
- [ ] Evidence spans identify the correct text and boundaries.
- [ ] Compound questions have been fully addressed.
- [ ] False assumptions have not been accepted.
- [ ] Negation, conditions, dates, quantities and attribution are preserved.
- [ ] Unknown and conflicting information is represented correctly.
- [ ] Outside knowledge has not been introduced where prohibited.
- [ ] The answer follows the required format and schema.
- [ ] Guideline version, source ID and review status are recorded.

## 16. Knowledge check

1. Define question answering annotation.
2. What is reading comprehension?
3. What is extractive question answering?
4. What is abstractive question answering?
5. What is the difference between open-domain and closed-domain QA?
6. What makes a question multi-hop?
7. What is an answerability label?
8. When should a question be marked unanswerable?
9. What is an evidence span?
10. Why is “not stated” different from “No”?
11. What is a false-premise question?
12. Why should answers be grounded in permitted sources?
13. What is the risk of answering from outside knowledge?
14. Why can exact-match evaluation be insufficient?
15. What should an annotator do when two sources conflict?

## 17. Completion criteria

You complete this lesson when you can:

- Explain the main types of question answering.
- Identify a question's intent and expected answer type.
- Determine whether the permitted source supports an answer.
- Produce concise, complete and evidence-grounded answers.
- Record exact evidence spans according to the project convention.
- Distinguish unanswerable, ambiguous, underspecified and conflicting cases.
- Identify false assumptions and unsupported inferences.
- Review answers for correctness, completeness and format compliance.
- Produce structured QA records with source provenance.

**Lesson deliverable:** A set of answered and unanswerable questions, evidence-span records, answerability decisions and a short QA review using synthetic passages.

## 18. Module 03 review

You have now reached the end of the planned ten-lesson sequence for **Module 03 — Text Annotation and NLP**.

The module has covered:

1. Understanding Text Annotation Tasks and Text Structure
2. Text Classification — Categories, Decisions and Consistency
3. Sentiment Analysis and Emotion Annotation
4. Named Entity Recognition and Span Annotation
5. Part-of-Speech Tagging and Grammatical Annotation
6. Text Normalisation, Lemmatization and Stemming
7. Text Relationships and Dependency Annotation
8. Coreference Resolution and Discourse Relationships
9. Text Summarisation and Key Information Annotation
10. Question Answering and Reading Comprehension Annotation

Together, these lessons move from identifying units of text and assigning labels to understanding relationships, extracting meaning and grounding answers in evidence.

**Next module:** Module 04 — Image Annotation and Computer Vision. We will move from text to visual data: image classification, object localisation, bounding boxes, polygons, segmentation and visual quality control.

## 19. Further reading

- [Stanford Question Answering Dataset (SQuAD)](https://rajpurkar.github.io/SQuAD-explorer/): a widely used reading-comprehension dataset based on passage-grounded questions.
- [Hugging Face — Question Answering](https://huggingface.co/tasks/question-answering): an overview of QA tasks and model workflows.
- [Hugging Face — Evaluate](https://huggingface.co/docs/evaluate/index): documentation for evaluation workflows and metrics.
- [Natural Questions](https://ai.google.com/research/NaturalQuestions): research dataset for real user questions and evidence from documents.
- [HotpotQA](https://hotpotqa.github.io/): a multi-hop question answering dataset designed to require reasoning over multiple supporting facts.
- [DROP: A Reading Comprehension Benchmark Requiring Discrete Reasoning](https://aclanthology.org/N19-1246/): research on numerical and discrete reasoning in reading comprehension.

Datasets use different source formats, answerability conventions and evaluation methods. Study their documentation before comparing annotation outputs across them.
