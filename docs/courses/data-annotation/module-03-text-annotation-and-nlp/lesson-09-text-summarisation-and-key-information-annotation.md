# Module 03 · Lesson 09: Text Summarisation and Key Information Annotation

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 03 — Text Annotation and NLP  
**Lesson:** 09  
**Estimated study time:** 90–120 minutes  
**Prerequisites:** Module 03, Lessons 01–08  
**Practice data:** Synthetic examples only

## 1. Purpose

People rarely need every word in a long document. They need the information that matters for a particular decision: what happened, who was involved, what action was taken, what remains unresolved and what should happen next.

**Text summarisation annotation** is the work of identifying, selecting, organising and evaluating information that should appear in a summary. **Key information annotation** records important facts in a structured way so that people or systems can retrieve them consistently.

These tasks support search, customer-service handoffs, news digests, research synthesis, meeting records, legal and policy review, and AI-generated summaries.

The central rule is: **a summary may be shorter than its source, but it must not become less truthful.** A fluent sentence is not a good summary if it adds an unsupported fact, changes who did what, or hides an important qualification.

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Explain the purpose of summarisation annotation.
2. Distinguish extractive and abstractive summaries.
3. Identify the intended audience, purpose and length of a summary.
4. Select salient facts, events, actions, outcomes and unresolved issues.
5. Separate source-supported facts from inference and unsupported additions.
6. Evaluate summaries for faithfulness, coverage, relevance, conciseness and coherence.
7. Handle contradictions, uncertainty and missing information.
8. Extract key information into structured fields.
9. Apply a repeatable annotation rubric and error taxonomy.
10. Document decisions and escalate cases that cannot be resolved from the source.

## 3. What is text summarisation annotation?

A summary is a shorter representation of a source that preserves information relevant to a defined purpose.

Annotation may involve:
- selecting the sentences or passages that should be retained;
- writing or evaluating a concise summary;
- identifying the main idea and supporting facts;
- extracting entities, dates, quantities, actions and outcomes;
- identifying open questions, constraints and next steps;
- checking that every claim is supported by the source.

A summary is not simply the first few sentences, a collection of keywords, or an opinion about the source.

### The task purpose determines what matters

Consider a long support conversation. Different readers need different summaries:

| Audience or purpose | Information to prioritise |
|---|---|
| Support agent taking over | Problem, steps tried, current status, next action |
| Customer | What happened, what will happen next, any action required |
| Operations manager | Pattern, impact, severity, unresolved blocker |
| Product team | Feature or defect, reproduction details, affected workflow |
| Auditor | Events, dates, decisions, evidence and traceability |

There is no universally best summary independent of its intended use.

## 4. Extractive and abstractive summarisation

### Extractive summarisation

An extractive summary selects existing sentences or text spans from the source, usually without rewriting them.

Source:
“The delivery was scheduled for Tuesday. The courier did not arrive. The customer contacted support on Wednesday.”

Extractive summary:
“The courier did not arrive. The customer contacted support on Wednesday.”

Advantages:
- selected wording is directly traceable to the source;
- lower risk of paraphrase changing meaning;
- useful when exact wording matters.

Limitations:
- selected sentences may not flow smoothly;
- source wording may contain irrelevant detail;
- the summary may be longer than necessary.

### Abstractive summarisation

An abstractive summary expresses source information in new wording.

Source:
“The delivery was scheduled for Tuesday. The courier did not arrive. The customer contacted support on Wednesday.”

Abstractive summary:
“The customer reported a missed Tuesday delivery to support on Wednesday.”

Advantages:
- can be concise and coherent;
- can combine related information;
- can adapt wording to the reader and task.

Limitations:
- paraphrasing can change meaning;
- relationships may be invented;
- details can be omitted or incorrectly combined.

An abstractive summary is not permission to add plausible details. Every factual claim must remain grounded in the source.

### Other useful distinctions

- **Single-document summarisation:** summarises one source.
- **Multi-document summarisation:** combines information from several sources and must preserve source attribution and resolve or disclose conflicts.
- **Generic summarisation:** captures the overall content.
- **Query-focused summarisation:** answers a defined information need.
- **Structured summarisation:** fills fields such as issue, action, status and next step.
- **Free-form summarisation:** produces a paragraph, bullets or another specified narrative format.

## 5. Define the summary unit and output contract

Before annotating, establish what the task expects.

| Output type | Typical purpose |
|---|---|
| Headline | State the central development in very few words |
| One-sentence summary | Capture the central point |
| Short summary | Provide the essential facts in a compact paragraph |
| Executive summary | Support a decision with key findings, implications and risks |
| Meeting summary | Record decisions, actions, owners and deadlines |
| Support-ticket summary | Enable a reliable handoff and resolution |
| Key-facts table | Make specific information searchable and comparable |

A task brief should specify:
- source type and scope;
- intended reader and purpose;
- output format;
- target length or word limit;
- required fields;
- whether direct quotations are allowed;
- whether external knowledge is prohibited;
- how to represent unknown, conflicting or missing information;
- whether multiple sources must be attributed separately.

Do not silently choose a different output format or length because it seems easier.

## 6. Selecting key information: salience

**Salience** is the importance of a piece of information to the task's purpose.

A useful starting framework is:

1. **Main idea:** What is the source principally about?
2. **Entities:** Who or what is involved?
3. **Event or issue:** What happened, or what problem was reported?
4. **Action:** What did someone do?
5. **Outcome or status:** What changed, or what is the current state?
6. **Time and quantity:** Which dates, deadlines, amounts or counts matter?
7. **Constraints:** What conditions or limitations affect the outcome?
8. **Unresolved issue:** What remains unknown or incomplete?
9. **Next step:** What action is required, by whom and when, if stated?

Not every summary needs all nine. Select only what the task requires.

### Salience is not the same as frequency

A source may repeat a minor detail several times while mentioning the decisive outcome once. Repetition can signal importance, but it is not a reliable substitute for judgement.

Ask:
- Would omitting this fact mislead the intended reader?
- Does it explain the problem, decision or outcome?
- Is it necessary to understand the next action?
- Is it explicitly required by the task?
- Is it supported by the source?

Avoid giving prominence to dramatic language merely because it is emotionally striking.

## 7. Faithfulness: the non-negotiable standard

A summary must preserve the source's meaning.

### Faithfulness rules

- Do not add people, events, causes, motives or outcomes that the source does not establish.
- Preserve who performed an action and who was affected.
- Preserve negation: “did not approve” is not “approved”.
- Preserve uncertainty: “may be delayed” is not “will be delayed”.
- Preserve conditions: “if payment clears” is not “payment cleared”.
- Preserve time order when it matters.
- Preserve quantities, units and currency accurately.
- Do not turn an allegation into an established fact.
- Do not turn a reported opinion into an objective conclusion.
- Do not imply that an action was completed when it was only proposed.

### Three evidence categories

| Category | Meaning | How to handle it |
|---|---|---|
| Source-supported fact | Explicitly stated or directly entailed by the source | May be included |
| Reasonable inference | Plausible interpretation, but not explicitly established | Include only if task permits and qualify it |
| Unsupported addition | Not supported by the source | Exclude |

Example source:
“The customer said the screen went blank after the update. The agent has not yet reproduced the issue.”

Supported:
- The customer reported a blank screen after an update.
- The agent has not reproduced the issue.

Possible but unconfirmed inference:
- The update caused the blank screen.

Unsupported addition:
- The update contained a confirmed software defect.

The sequence “after the update” does not, by itself, prove causation.

## 8. Coverage, relevance and conciseness

A good summary balances several dimensions.

### Coverage
Does it include the important information required by the task?

### Relevance
Does each included detail serve the reader's purpose?

### Conciseness
Can unnecessary words or repeated facts be removed without losing meaning?

### Coherence
Can the reader understand the relationships and sequence?

### Attribution
Is it clear who said, reported, decided or did something?

### Faithfulness
Can every factual claim be traced to the source?

These dimensions can conflict. A very short summary may omit an essential qualification. A comprehensive summary may include irrelevant detail. The task rubric determines the appropriate balance.

## 9. Structured key information annotation

A structured record makes important facts easier to search, compare and process.

For a support conversation, a possible schema is:

| Field | Description |
|---|---|
| record_id | Stable source record identifier |
| issue | Main problem or request |
| affected_item | Product, account or service involved |
| reported_by | Person or role making the report, if stated |
| event_date | Relevant date stated in the source |
| actions_taken | Actions explicitly completed |
| current_status | Status supported by the source |
| outcome | Confirmed result, if any |
| unresolved_questions | Important unknowns |
| next_action | Explicitly agreed or required next step |
| next_action_owner | Owner, only if stated |
| deadline | Deadline, only if stated |
| evidence_spans | Source text supporting the fields |
| confidence_or_review | Project-defined confidence or review status |

Use the project's schema. Do not create new fields or invent values in production work without approval.

### Unknown, not stated and not applicable

These values are not necessarily interchangeable:

- **Unknown:** the information may exist, but the annotator cannot determine it.
- **Not stated:** the source does not provide the information.
- **Not applicable:** the field does not apply to this record.
- **Conflicting:** the source contains incompatible values.
- **Pending confirmation:** the information has been requested but not confirmed.

A schema should define how each state is encoded. Avoid filling missing fields with guesses.

## 10. Handling contradictions and multiple sources

Sources can disagree. A multi-document summary must not silently choose whichever statement sounds more convincing.

Example:
- Message A: “The appointment is on 12 June.”
- Message B, sent later: “The appointment has moved to 14 June.”

Possible interpretations:
- the later message is an update;
- one message contains an error;
- the dates refer to different appointments.

Check source dates, authorship, context and explicit revision language. If the conflict cannot be resolved, report it.

A useful conflict record includes:
- field or claim in conflict;
- each source's statement;
- source identifier and timestamp;
- whether one source explicitly supersedes another;
- resolution or unresolved status.

Never treat recency alone as proof that a statement is authoritative unless the project defines that rule.

## 11. A repeatable summarisation workflow

1. **Read the task brief.** Identify audience, purpose, output format and constraints.
2. **Read the complete source.** Avoid summarising from a partial excerpt unless the task explicitly requires it.
3. **Identify source boundaries.** Record document IDs, dates and source versions.
4. **Extract candidate facts.** Note the issue, entities, events, actions, outcomes and open questions.
5. **Mark evidence.** Link each candidate fact to a source sentence or span.
6. **Assess salience.** Keep information needed for the stated purpose.
7. **Check uncertainty and contradictions.** Preserve qualifications and unresolved differences.
8. **Draft the summary.** Use neutral language and the requested format.
9. **Compare every claim with the source.** Remove unsupported additions and correct changed meaning.
10. **Check coverage and length.** Ensure essential facts remain and the output meets the specification.
11. **Complete structured fields.** Use approved null and unknown conventions.
12. **Record provenance.** Keep source IDs, guideline version and review status.

## 12. Worked example: Northstar support ticket

All names and events below are fictional.

### Source conversation

**Customer, 3 May:** “I ordered the blue desk lamp on 28 April. The tracking page said it would arrive on 2 May, but nothing came.”

**Support agent, 3 May:** “I checked the order. It was dispatched on 30 April. The courier's latest scan is from 1 May at the regional sorting centre.”

**Customer, 4 May:** “It still has not arrived. I need it before Friday, 8 May, if possible.”

**Support agent, 4 May:** “I have opened a delivery investigation with the courier. We have not received a delivery confirmation. I will update you when the courier responds.”

### Step A — Identify key information

| Category | Evidence-based information |
|---|---|
| Main issue | Customer reports that the lamp has not arrived |
| Item | Blue desk lamp |
| Order date | 28 April |
| Expected delivery | 2 May, according to tracking page |
| Dispatch date | 30 April, according to agent |
| Latest courier scan | 1 May at regional sorting centre |
| Customer's need | Wants the lamp before 8 May, if possible |
| Action taken | Agent opened a courier delivery investigation on 4 May |
| Confirmed outcome | No delivery confirmation had been received as of the agent's message |
| Next step | Agent will update the customer when the courier responds |

### Step B — Draft a short abstractive summary

“Customer reported that a blue desk lamp ordered on 28 April had not arrived by its 2 May expected delivery date. The order was dispatched on 30 April, and the courier's latest scan was at a regional sorting centre on 1 May. Support opened a delivery investigation on 4 May; delivery remains unconfirmed. The customer hopes to receive the lamp before 8 May, and the agent will provide an update when the courier responds.”

### Step C — Why this summary is faithful

- It distinguishes the expected delivery date from the dispatch date.
- It attributes the delivery expectation to the tracking page.
- It does not claim that the courier lost the parcel.
- It does not say the investigation has succeeded.
- It preserves the customer's requested date as a hope, not a guarantee.
- It records the confirmed next step without inventing an owner or deadline beyond what was stated.

### Step D — Structured output example

The following is illustrative JSON. A real project must use its approved schema and null conventions.

    {
      "record_id": "NS-CASE-901",
      "issue": "Customer reports a delayed delivery",
      "affected_item": "Blue desk lamp",
      "reported_by": "Customer",
      "order_date": "28 April",
      "expected_delivery_date": "2 May",
      "dispatch_date": "30 April",
      "latest_tracking_event": "1 May, regional sorting centre",
      "actions_taken": [
        "Support opened a delivery investigation on 4 May"
      ],
      "current_status": "Delivery not confirmed",
      "outcome": "Unresolved at the end of the conversation",
      "unresolved_questions": [
        "Where is the parcel now?",
        "When will delivery occur?"
      ],
      "next_action": "Agent will update the customer when the courier responds",
      "customer_requested_by": "8 May",
      "evidence_source": "Synthetic conversation NS-CASE-901"
    }

Notice that the customer's requested date is not a confirmed delivery deadline. A schema may call this customer_requested_by or preferred_receipt_date, but it must not label it as a promised_delivery_date.

## 13. Summary quality rubric

Use a project-approved rubric. The following 1–5 scale is a teaching example, not a universal industry standard.

| Dimension | 1 — Poor | 3 — Adequate | 5 — Strong |
|---|---|---|---|
| Faithfulness | Contains material unsupported or distorted claims | Mostly accurate with a minor issue | Every claim is source-supported and meaning is preserved |
| Coverage | Omits central facts | Includes most essential facts | Includes all purpose-critical facts |
| Relevance | Dominated by irrelevant detail | Some unnecessary detail | Every detail serves the task |
| Conciseness | Confusing, repetitive or far too long | Understandable but could be tighter | Efficient without losing essential meaning |
| Coherence | Relationships or sequence are unclear | Generally understandable | Clear, logically organised and easy to follow |
| Attribution | Misstates who said or did something | Some attribution is implicit | Claims and opinions are correctly attributed |

A high score in fluency cannot compensate for a serious faithfulness failure. Some projects should treat unsupported claims, incorrect quantities or reversed actions as critical errors requiring rejection regardless of the average score.

### Common summary error taxonomy

- **Hallucination:** adds a fact absent from the source.
- **Contradiction:** states something that conflicts with the source.
- **Omission:** leaves out a purpose-critical fact.
- **Misattribution:** assigns a statement or action to the wrong person.
- **Temporal distortion:** changes event order or dates.
- **Causal overstatement:** turns sequence or correlation into proven cause.
- **Overgeneralisation:** makes a broad claim from limited evidence.
- **Loss of uncertainty:** converts a possibility into certainty.
- **Numerical error:** changes an amount, count, unit or date.
- **Irrelevance:** includes details that do not serve the task.
- **Poor compression:** removes context needed to interpret a fact.

## 14. Practical lab — Summarise without inventing

All examples are synthetic. You may read the notes now and complete the tasks later.

### Part A — Extract key information

Read this source:

“On 6 August, a customer reported that the mobile app closed whenever they opened the payment history page. They said the issue began after installing version 4.2. The support agent asked them to restart the phone and try again. The customer replied that the app still closed. The agent created a technical ticket and said the engineering team would review it. No fix or release date was provided.”

Create a table with:
- main issue;
- affected product or feature;
- reported start or context;
- troubleshooting attempted;
- result of troubleshooting;
- action taken by support;
- current status;
- unresolved questions;
- next step;
- evidence span for each field.

### Part B — Write two summaries

Using the same source, write:
1. A one-sentence handoff summary for another support agent.
2. A short customer-facing summary.

Keep both faithful, but adapt the emphasis to the audience. Do not promise a fix or date.

### Part C — Detect unsupported claims

Source:
“The school postponed the sports day because the field was waterlogged. The new date has not been announced.”

Review this proposed summary:

“The school cancelled its annual sports day after heavy rain damaged the field. Parents will receive a new date next week.”

Identify every unsupported or distorted claim. Rewrite the summary faithfully.

### Part D — Score competing summaries

Source:
“A customer requested a refund on 10 September because the item received was the wrong size. The agent confirmed that the return request was accepted. The refund had not yet been processed.”

Summary A:
“The customer requested a refund because the item was the wrong size. The return request was accepted, but the refund had not yet been processed.”

Summary B:
“The customer received a defective item and was refunded on 10 September.”

Score each summary from 1–5 for faithfulness and coverage. Identify the errors and explain your scores.

### Part E — Handle conflicting information

A fictional meeting note says:
- “The pilot will begin on 3 November.”
- Later in the same note: “The pilot start date is 5 November, subject to approval.”

Record:
1. The two statements.
2. What is known and what is not known.
3. Whether the second statement clearly supersedes the first.
4. How you would represent the start date in a summary without inventing certainty.
5. What clarification you would request.

### Part F — Structured extraction

Create a structured record for the source in Part A. Use the fields from Section 9. For any information not supplied, use a clearly documented unknown or not-stated value rather than guessing.

### Part G — Reflection

1. How does extractive summarisation differ from abstractive summarisation?
2. Why must the task purpose be defined before selecting key information?
3. What is the difference between a source-supported fact and a reasonable inference?
4. Why is “after” not always evidence of “because of”?
5. How can a summary be fluent but inaccurate?
6. Why should an unresolved issue remain visible in a handoff summary?
7. What is the difference between “not stated” and “not applicable”?
8. Which summary error would you treat as most serious in a customer-support handoff, and why?

## 15. Quality checklist

Before submitting a summary or key-information annotation:

- [ ] The task purpose, audience and output format are understood.
- [ ] The complete source or approved source set has been reviewed.
- [ ] Important facts are selected according to task relevance, not just frequency.
- [ ] Every factual claim can be traced to source evidence.
- [ ] Names, roles, actions, dates, quantities and units are accurate.
- [ ] Negation, conditions and uncertainty are preserved.
- [ ] Opinions and allegations are attributed to their source.
- [ ] No cause, motive or outcome has been invented.
- [ ] Essential facts and unresolved issues are included.
- [ ] Irrelevant repetition and unnecessary detail are removed.
- [ ] Contradictions are disclosed or resolved using an approved rule.
- [ ] Structured fields use the approved schema and null conventions.
- [ ] Summary length and format meet the task specification.
- [ ] Source IDs, guideline version and review status are recorded.

## 16. Knowledge check

1. What is summarisation annotation?
2. How does extractive summarisation differ from abstractive summarisation?
3. Why does the intended audience affect what belongs in a summary?
4. Define salience in the context of summarisation.
5. What is the difference between a source-supported fact and an unsupported addition?
6. Why must uncertainty be preserved?
7. Give an example of a causal overstatement.
8. What is the difference between coverage and relevance?
9. Name five fields that may appear in a support-ticket summary.
10. How should an annotator handle conflicting dates from two sources?
11. Why is a fluent summary not necessarily a faithful summary?
12. What is misattribution?
13. When might a structured summary be preferable to a paragraph?
14. Why should a customer's requested date not be recorded as a confirmed delivery promise?
15. What evidence should support a structured key-information field?

## 17. Completion criteria

You complete this lesson when you can:

- Explain extractive, abstractive, single-source and multi-source summarisation.
- Identify the audience, purpose and output contract for a summary task.
- Select the main idea, events, actions, outcomes and unresolved issues.
- Produce a concise summary without adding unsupported information.
- Trace summary claims to source evidence.
- Preserve attribution, negation, conditions, dates and uncertainty.
- Identify omissions, hallucinations, contradictions and other summary errors.
- Extract key information into a structured record using approved null conventions.
- Explain how you would handle conflicting sources.

**Lesson deliverable:** Two audience-appropriate summaries, one structured key-information record, an evidence map and a short quality review using synthetic text.

## 18. Looking ahead

In Lesson 10, we will study **Question Answering and Reading Comprehension Annotation**: identifying answerable questions, locating supporting evidence, distinguishing unanswerable questions and evaluating whether an answer is fully supported by its source.

## 19. Further reading

- [Hugging Face — Summarization task](https://huggingface.co/tasks/summarization): an introduction to summarisation tasks and model workflows.
- [Hugging Face — Evaluate](https://huggingface.co/docs/evaluate/index): documentation for evaluating model outputs with task-appropriate metrics.
- [ROUGE: A Package for Automatic Evaluation of Summaries](https://aclanthology.org/W04-1013/): foundational work on overlap-based summary evaluation. Remember that lexical overlap alone does not establish factual faithfulness.
- [BERTScore](https://arxiv.org/abs/1904.09675): semantic similarity-based evaluation of generated text.
- [FactCC: A Benchmark for Factual Consistency](https://aclanthology.org/2020.emnlp-main.750/): research on factual consistency in summarisation.
- [Gov.uk — Writing for GOV.UK](https://www.gov.uk/guidance/content-design/writing-for-gov-uk): practical guidance on clear, audience-focused writing.

Evaluation metrics are diagnostic tools, not substitutes for human review. A production project must define its own task-specific rubric, evidence requirements and acceptance thresholds.
