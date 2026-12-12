# Module 09 · Lesson 03: Text Annotation Tools and Workflows

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 09 — Annotation Tools and Professional Workflows  
**Lesson:** 03 — Text Annotation Tools and Workflows  
**Estimated study time:** 3–4 hours  
**Prerequisites:** Modules 01–08 and Module 09 Lessons 01–02.

## 1. Introduction

Text annotation tools provide the working environment in which people classify messages, identify entities, mark spans, tag linguistic structures, connect references, assess meaning and prepare text data for downstream use. The tool may appear to be a simple interface with text and labels, but professional text annotation involves careful interaction between source text, task instructions, schema, offsets, language, context, quality controls and export.

A good annotator must know not only which label to choose, but also how to preserve the exact evidence to which that label applies. A good text annotation workflow protects the source, makes decisions consistent, supports review and produces output that another system can interpret without guessing.

This lesson focuses on practical, vendor-neutral workflows. Different platforms use different interface names and capabilities; the principles apply across dedicated annotation platforms, internal tools and carefully governed custom interfaces.

**The source text is evidence. The annotation is a structured interpretation of that evidence. Keep the two distinct.**

All examples are fictional and synthetic. Do not upload private, confidential or client text to an unapproved tool.

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Identify the main interface components of a text annotation tool.
2. Prepare and inspect text data before annotation.
3. Apply document-, sentence- and message-level classification workflows.
4. Annotate named entities and other spans accurately.
5. Apply sentiment, emotion, intent and topic labels without conflating them.
6. Annotate relations, coreference and structured text attributes where required.
7. Preserve exact source text, character offsets and Unicode behaviour.
8. Use keyboard shortcuts, search, filters and task navigation responsibly.
9. Handle long documents, multilingual text and ambiguous cases.
10. Use pre-annotations and model suggestions without automation bias.
11. Review, correct and adjudicate text annotations.
12. Validate text annotation exports and maintain provenance.

## 3. Text annotation tool landscape

A text annotation tool may support one or more task families:

- Document or message classification.
- Multi-label tagging.
- Sentiment and emotion annotation.
- Named entity recognition (NER).
- Span classification and extraction.
- Part-of-speech and linguistic tagging.
- Dependency and relation annotation.
- Coreference and discourse annotation.
- Summarisation and key-information extraction.
- Question answering and response evaluation.
- Conversation-level and turn-level annotation.
- Safety, policy and quality evaluation of model outputs.

Some tools are specialised for NLP; others are general annotation platforms with text features. Some workflows use spreadsheets or internal applications, but these require controls for validation, versioning, access and audit history.

### 3.1 Match the tool to the task

Before beginning, confirm:
- The annotation unit: document, paragraph, sentence, message, turn, token or span.
- The required label types and cardinality.
- Whether overlapping spans are permitted.
- Whether relation links or nested entities are supported.
- Whether the tool preserves source text exactly.
- Whether offsets are stored and exported.
- Whether Unicode, punctuation and multilingual scripts are handled correctly.
- Whether multiple annotators and reviewers can collaborate.
- Whether the tool records history and guideline versions.
- Whether the output can be validated and exported in the required format.

A tool that supports simple document classification may not be suitable for overlapping entity spans or complex relations. Verify capability with a pilot rather than relying on a feature list.

## 4. Anatomy of a text annotation workspace

Although interfaces differ, most text annotation workspaces contain familiar elements.

### 4.1 Task queue and item navigation

The queue lists work available to the annotator. It may show task IDs, language, batch, priority, status or due date.

Before opening a task:
1. Confirm that it is assigned to your account or role.
2. Check project and batch identifiers.
3. Confirm the task's language and annotation type.
4. Check whether the task is new, returned or reopened.
5. Follow the project's instructions for priority and sequencing.

Do not select work outside your assignment merely because it is visible.

### 4.2 Source-text panel

This displays the original text. It may provide highlighting, scrolling, search, context expansion or document navigation.

Treat the source as immutable unless the project explicitly defines a separate normalisation task. Do not silently correct spelling, punctuation, grammar, spacing or code-switching in the source.

If the task requires normalisation, preserve the original and store the normalised form in a separate field according to the schema.

### 4.3 Label and attribute panel

This contains approved labels, categories, attributes and relations. It should reflect the active taxonomy version.

Before applying a label, check its definition and compatibility rules. Do not invent a label because the correct option is inconvenient or missing.

### 4.4 Annotation canvas or span selector

For span tasks, the annotator selects a precise part of the text and assigns a label. The tool may display highlighted spans, character offsets, token boundaries or a structured list.

Check the start and end boundaries carefully. A correct label on an incorrectly selected span is still an annotation error.

### 4.5 Instructions and reference panel

The active guideline, examples, clarifications and escalation route should be accessible while working. Confirm that the version displayed matches the project configuration.

### 4.6 Review, comment and history panel

This may display reviewer feedback, previous submissions, adjudication decisions or revision history. When correcting returned work, address the stated issue and preserve the history.

## 5. Preparing text before annotation

Text preparation has a direct effect on annotation reliability.

### 5.1 Inspect source integrity

Check:
- Source identifiers are present and unique.
- Text is not truncated unexpectedly.
- Encoding is valid.
- Line breaks and paragraph boundaries are preserved as intended.
- The language and script are correctly represented.
- Duplicate records are handled under project rules.
- Metadata is consistent with the source.
- The correct document or message is displayed.

Do not attempt to repair an unexpected ingestion problem by editing the text unless the workflow authorises it. Record and escalate the defect.

### 5.2 Encoding and Unicode

Text is represented digitally using character encodings such as UTF-8. A visible character may consist of one or more code points, and a displayed symbol may be represented in more than one Unicode sequence.

This matters because annotation tools may count:
- Bytes.
- Unicode code points.
- UTF-16 code units.
- Grapheme clusters (user-perceived characters).
- Tokens produced by a tokenizer.

These are not interchangeable. A span offset must follow the exact convention defined by the project and output format.

An accented character may be represented as one precomposed code point or as a base letter followed by a combining mark. Emoji can contain multiple code points joined into one visible symbol. A visual highlight can look correct while a stored offset is wrong if the tool and export use different indexing conventions.

### 5.3 Do not normalise invisibly

Normalisation may alter case, whitespace, punctuation, accents or Unicode representation. Such transformations can change offsets and sometimes meaning.

If normalisation is required:
1. Preserve the raw source.
2. Define the transformation.
3. Record the normalised text separately.
4. State which version annotations reference.
5. Recalculate offsets only under a documented mapping.
6. Test round-trip export and re-import.

### 5.4 Context windows

A sentence may be ambiguous without surrounding sentences or earlier conversation turns. Confirm how much context the task permits.

Use only the context available and authorised by the project. Do not search external websites or private customer records to resolve ambiguity unless the brief explicitly permits it.

## 6. Document and message classification workflow

Classification assigns one or more labels to a defined unit of text.

### 6.1 Recommended workflow

1. Read the entire item or required context.
2. Identify the target concept being classified.
3. Consult the label definitions.
4. Locate direct evidence in the text.
5. Check whether one or multiple labels are permitted.
6. Apply only labels supported by the evidence and rules.
7. Use an approved unknown, unclear or other option only as defined.
8. Complete required attributes.
9. Review the selected labels against the source.
10. Submit or save according to workflow.

### 6.2 Keep dimensions separate

Topic, intent, sentiment, emotion and urgency answer different questions.

Synthetic example:

> “My package has not arrived, and I am really frustrated. Please tell me where it is.”

Possible annotations:
- Topic: delivery.
- Intent: track order.
- Sentiment: negative.
- Emotion: frustration, if the project includes this category.
- Urgency: only if the project's urgency rules support a specific rating.

Do not use negative sentiment as a substitute for a delivery intent. Do not infer high urgency solely from emotional wording unless the guideline says that is relevant.

### 6.3 Single-label and multi-label decisions

For single-label classification, select the best-supported category under the project's tie-break rules. For multi-label classification, apply all compatible labels that are independently supported.

If two requests appear in one message, determine whether the project treats the whole message as one multi-intent unit or requires segmentation into separate clauses or sentences.

Never create a new unit of annotation by splitting text unless the task design permits it.

## 7. Span annotation and named entities

Span annotation attaches a label to a precise range of source text. Named entity recognition is one common form.

### 7.1 Span selection procedure

1. Read the complete sentence or context.
2. Identify the exact textual evidence.
3. Select the smallest span that satisfies the project's boundary rule.
4. Apply the correct entity or span label.
5. Check punctuation and surrounding whitespace.
6. Verify that the highlighted text matches the source.
7. Review overlapping or nested spans under the project rules.
8. Save and confirm that the span remains aligned after navigation or reload.

### 7.2 Boundary conventions

Projects must specify whether spans include:
- Titles or honorifics.
- Leading or trailing punctuation.
- Currency symbols.
- Abbreviations and internal punctuation.
- Possessive endings.
- Hyphens and apostrophes.
- Multiword names.
- Attached particles or grammatical markers in agglutinative languages.

There is no universal boundary rule for every task. Follow the project's operational definition.

Synthetic example:

> “Amina ordered two books from Kijiji Books on 14 March.”

Possible spans:
- Amina — PERSON.
- Kijiji Books — ORGANIZATION, if the taxonomy includes organisations.
- 14 March — DATE.

Whether “two books” is annotated depends on the target schema. Do not label every meaningful phrase just because it can be identified.

### 7.3 Nested and overlapping spans

A nested span occurs when one entity is contained within another. Overlapping spans share some text but are not identical.

A location name embedded in a larger organisation name may create a nested structure. A tool that supports only non-overlapping spans may be unable to represent the intended annotation.

Before work begins, verify:
- Whether nesting is allowed.
- Whether overlap is allowed.
- Whether the same text may receive multiple labels.
- How the export represents these cases.
- How reviewers should assess boundaries.

Do not work around a platform limitation by silently dropping a valid annotation. Escalate and agree on a documented alternative.

## 8. Relations and coreference in text tools

Some projects require links between entities or references across sentences.

### 8.1 Relation annotation

A relation links two or more annotated entities according to a defined relationship.

Synthetic example:

> “Njeri joined Green Valley School in 2022.”

Potential entities:
- Njeri — PERSON.
- Green Valley School — ORGANIZATION.
- 2022 — DATE.

A project might define a relation such as ENROLLED_AT, but the exact relationship must be supported by the text and taxonomy. Do not infer a relationship from world knowledge.

### 8.2 Coreference

Coreference connects expressions that refer to the same entity.

Synthetic example:

> “David submitted the report. He later corrected it.”

The project may link “He” to “David” and “it” to “the report”.

Check whether the tool supports cross-sentence links, document-level context and the project's rules for ambiguous pronouns or generic references.

### 8.3 Relation direction and arguments

A relation schema should define:
- Source and target roles.
- Directionality.
- Allowed entity types.
- Whether a relation is symmetric.
- Whether multiple relations can connect the same pair.
- Whether evidence spans are required.

A reversed relation can be wrong even when the two entities are correct.

## 9. Linguistic annotation workflows

Some text projects annotate grammatical or linguistic structure rather than only semantic categories.

### 9.1 Token-level tasks

Part-of-speech tagging assigns grammatical categories to tokens. The tool may pre-segment text into tokens or allow annotators to inspect token boundaries.

Confirm the project's tokenisation rules for contractions, punctuation, clitics, compounds, numbers and multilingual forms.

### 9.2 Lemmas and normalised forms

A lemma represents a dictionary or base form under a language-specific convention. Stemming applies a simpler procedure that may produce a root-like form that is not a dictionary word.

Do not substitute stemming for lemmatisation or vice versa. Use the project's language-specific instructions.

### 9.3 Dependency and syntax annotation

Dependency annotation connects tokens through grammatical relations. Interfaces may display a tree or allow selection of a head and dependent token.

Check the required tagset, root convention, direction of arcs and punctuation treatment. A visually plausible tree may still violate the chosen annotation scheme.

## 10. Long documents and conversation workflows

Long documents and conversations introduce context and navigation challenges.

### 10.1 Document-level workflow

- Confirm the document ID and version.
- Review the document structure.
- Use headings or sections as navigation aids.
- Preserve paragraph and sentence boundaries where required.
- Record spans against the correct source version.
- Save at defined intervals if the tool does not autosave.
- Verify completion across the full document.

Do not assume that the visible viewport represents the entire document.

### 10.2 Conversation-level workflow

A conversation may include multiple speakers, turns, quoted content, system messages or tool outputs. Confirm which roles and message types are in scope.

Distinguish:
- The speaker who authored a message.
- A person mentioned in a message.
- Quoted text from another source.
- Assistant or system output.
- Tool-generated content.
- The conversational intent of a turn versus the overall conversation goal.

A turn-level label should not automatically be copied to every message in the conversation.

### 10.3 Cross-turn context

Use previous turns only when the task permits them. If a pronoun or short reply depends on earlier context, document the relevant evidence according to the workflow. If the context is missing, use the approved uncertainty or escalation path rather than guessing.

## 11. Multilingual and code-switched text

Multilingual annotation requires language-aware instructions and review.

### 11.1 Language identification

The language of a message may differ from the language of a named entity, quotation, brand or technical term. A code-switched message may contain several languages.

Follow the project's rule for assigning language at document, sentence, token or span level. Do not assume that a single language code describes every segment.

### 11.2 Code-switching

Synthetic example:

> “Nisaidie ku-track order yangu, tafadhali.”

This message combines Kiswahili and English. The project may annotate the overall language as mixed, identify language at token or span level, or use a defined dominant-language rule.

Do not translate the text unless translation is a separate task. Preserve the original wording and apply the approved intent taxonomy.

### 11.3 Translation and transliteration

Translation changes the language; transliteration changes the writing system. They are different operations and should not be silently mixed with annotation.

If transliteration is required, preserve the source and store the transformed text separately with its method and version.

### 11.4 Language-specific quality review

Use reviewers with appropriate language competence. Test diacritics, script direction, punctuation, tokenisation, names and morphological conventions. Avoid assuming that rules designed for English transfer unchanged to other languages.

## 12. Efficient tool use: shortcuts, search and filters

Annotation interfaces may provide keyboard shortcuts, label search, task filters, text search, bulk actions and navigation controls.

### 12.1 Safe use of shortcuts

- Learn the approved shortcut list for the active platform.
- Practise on a sandbox or training batch.
- Confirm which field has keyboard focus.
- Verify the selected label after using a shortcut.
- Avoid shortcuts that submit or approve work unintentionally.
- Do not automate actions in ways that bypass required human judgement.

Shortcuts should reduce repetitive interaction, not reduce evidence checking.

### 12.2 Search and filtering

Search can help locate a term or move through a long document. Filters can narrow tasks by language, status, label or batch.

Be careful:
- Search results may omit context.
- A term may have different meanings in different contexts.
- Filters can hide incomplete or returned items.
- Bulk changes can affect more records than intended.

Review the selection scope before applying a bulk operation.

### 12.3 Autosave and recovery

Understand whether the platform saves continuously, on field change, on navigation or only after an explicit save. Confirm how unsaved work is indicated and what happens after connection loss.

For long or complex tasks, use the approved save cadence. Never assume that a visible annotation has been committed.

## 13. AI-assisted pre-annotation and automation bias

Some text tools display model-generated labels, entity spans, suggested summaries or draft classifications.

These are candidate annotations, not ground truth.

### 13.1 Human verification sequence

1. Read the source independently.
2. Identify the evidence and task requirement.
3. Inspect the model suggestion.
4. Accept, edit or reject it based on the guideline.
5. Verify boundaries and label compatibility.
6. Record required correction or confidence metadata.
7. Submit only after human review.

If the project requires blind annotation or independent agreement measurement, do not expose model or peer suggestions unless the protocol explicitly allows them.

### 13.2 Common automation-bias risks

- Accepting a fluent but unsupported prediction.
- Overlooking a missing entity because the model did not suggest it.
- Copying incorrect boundaries.
- Treating confidence scores as proof.
- Giving more attention to suggested labels than to the source.
- Allowing model errors to become gold labels.
- Failing to record when pre-annotations were used.

Measure pre-annotation impact through controlled comparison. Track correction rates, error types, time and quality, not just apparent speed improvements.

## 14. Review, correction and adjudication

A professional workflow includes review proportionate to task risk and complexity.

### 14.1 Self-review before submission

Check:
- Correct task and source ID.
- Correct annotation unit.
- Labels supported by evidence.
- Correct span boundaries.
- No missing required annotations.
- No prohibited label combinations.
- Relations point to the correct entities.
- Uncertainty is handled according to policy.
- Required metadata is present.
- Changes are saved.

### 14.2 Reviewer workflow

A reviewer should compare the annotation with the source and active guideline, not merely check whether the interface accepts the record.

Review may cover:
- Label correctness.
- Span boundary accuracy.
- Completeness.
- Consistency with taxonomy.
- Relation direction and target.
- Language-specific conventions.
- Schema and metadata validity.
- Guideline-version compliance.

### 14.3 Return reasons

A useful return comment identifies the location, issue, applicable rule and required correction.

Weak: “Wrong label.”

Better: “The selected span includes the comma after the organisation name. Apply the project boundary rule and exclude trailing punctuation. See Guideline 1.2, Entity Boundaries.”

### 14.4 Adjudication

When annotators disagree, the adjudicator applies the approved rule, records the decision and identifies whether the disagreement reveals an unclear guideline.

Do not silently overwrite one decision without preserving the required history. Repeated disagreement on the same boundary or label may indicate a taxonomy or training problem.

## 15. Exporting text annotations

An annotation is useful only if its meaning survives export and downstream processing.

### 15.1 Common output structures

Text annotation projects may export:
- CSV or TSV for flat classification and simple metadata.
- JSON or JSONL for nested records and multi-label tasks.
- XML for structured hierarchical representations.
- Standoff annotations, where text and annotations are stored separately.
- Platform-specific formats that require conversion.

Choose the format based on the task and downstream requirements, not familiarity alone.

### 15.2 Span offsets

A span is commonly represented with a start offset and an end offset. Many formats use a half-open interval: the start is included and the end is excluded. But the project must verify the exact convention.

Example source: Amina ordered a book.

If the span Amina begins at position 0 and contains five characters, a zero-based half-open representation is start 0, end 5.

Do not assume every platform uses this convention. Confirm:
- Zero-based or one-based indexing.
- Inclusive or exclusive end offset.
- Character, code-point, UTF-16 or byte indexing.
- Whether offsets refer to raw or normalised text.
- Whether whitespace and line endings are preserved.

### 15.3 Example JSONL record

~~~json
{
  "id": "MSG-0007",
  "text": "Amina ordered a book.",
  "labels": ["purchase_intent"],
  "entities": [
    {
      "start": 0,
      "end": 5,
      "label": "PERSON",
      "text": "Amina"
    }
  ],
  "taxonomy_version": "1.0.0",
  "guideline_version": "1.0.0"
}
~~~

This is an illustrative structure. A real export specification must define all fields, offset conventions, null semantics, identifiers and version metadata.

### 15.4 Export validation

Validate:
1. Every expected source record is accounted for.
2. IDs are stable and unique where required.
3. Text matches the source version.
4. Every span is within text bounds.
5. The substring at each span matches its stored text, if duplicated.
6. Labels belong to the approved taxonomy version.
7. Multi-label and relation structures are valid.
8. Required metadata is present.
9. Workflow status permits export.
10. Re-import or round-trip tests preserve meaning.

A successful download does not prove a valid export.

## 16. Worked example: annotating a multilingual support message

Project: fictional customer-support intent and entity annotation.

Active rules:
- One message is one annotation unit.
- Multiple compatible intents are allowed.
- Entity spans use zero-based, half-open offsets over the exact source string as represented by the platform.
- Annotators must not translate or correct source text.
- Unknown or ambiguous cases follow the escalation rule.

Synthetic message:

> “Habari, naomba kufuatilia oda ORD-4821. It has not arrived yet.”

### Step 1 — Confirm task identity

Check the task ID, source ID, language metadata and active guideline version. Confirm that the task is assigned to you.

### Step 2 — Read the complete message

The message contains Kiswahili and English. It asks to track an order and reports that it has not arrived.

### Step 3 — Identify the target dimensions

Possible project fields:
- Language: mixed, if supported by the language taxonomy.
- Intent: delivery.track_order.
- Additional intent: only if a separate approved label captures the late-delivery report and the guideline permits it.
- Entity: ORD-4821 as ORDER_REFERENCE.
- Sentiment: do not add unless the task requires it and evidence supports a defined sentiment label.

### Step 4 — Apply exact spans

Select only the order reference for the entity span. Confirm the exact visible text and offset convention. Do not include the full sentence or surrounding punctuation.

### Step 5 — Review and submit

Check the label definitions, required fields, source integrity and span boundaries. Save and submit through the configured workflow.

### Step 6 — Reviewer checks

The reviewer verifies that the intent is supported, the entity span matches the exact source, the language decision follows project rules and the output retains the correct versions.

### Step 7 — Export checks

Validate the record against the schema and source. Confirm that offsets still identify the intended substring after export.

## 17. Practical labs

These labs are intended for later practice in GeekHub Skills Lab. Use synthetic text only.

### Lab 1 — Workspace orientation and task inspection

**Objective:** Navigate a text annotation interface safely.

**Tasks:**
1. Use a training or sandbox workspace.
2. Identify the queue, source panel, label panel, guideline panel and history panel.
3. Open a synthetic task and verify its ID and version.
4. Locate save, submit, return and navigation controls.
5. Test the documented autosave behaviour.
6. Record any usability or accessibility issues.

**Deliverable:** Workspace orientation checklist.  
**Acceptance criteria:** You can identify the active task, source, instructions and workflow state without changing unauthorised settings.

### Lab 2 — Document and message classification

**Objective:** Apply a controlled classification taxonomy.

**Tasks:**
1. Create or use 20 synthetic messages.
2. Assign one target dimension, such as intent.
3. Mark which examples are single-label and which are multi-label.
4. Include ambiguous and out-of-scope examples.
5. Apply the guideline's uncertainty rule.
6. Record a short evidence note for difficult cases.

**Deliverable:** Classified synthetic message set and decision log.  
**Acceptance criteria:** Every label is supported by the text and compatible with the taxonomy.

### Lab 3 — Named entity and span annotation

**Objective:** Select exact spans.

**Tasks:**
1. Prepare 15 synthetic sentences with people, organisations, dates and reference codes.
2. Annotate entities using stable label IDs.
3. Include punctuation, multiword names and boundary cases.
4. Include at least three examples with Unicode characters.
5. Export offsets and independently verify the extracted substrings.
6. Document any tool limitation with overlapping or nested spans.

**Deliverable:** Span-labelled dataset and boundary test report.  
**Acceptance criteria:** Every span points to the intended source substring under the declared offset convention.

### Lab 4 — Relations and coreference

**Objective:** Link text elements without inventing relationships.

**Tasks:**
1. Write ten synthetic multi-sentence examples.
2. Identify entities and references.
3. Annotate approved relations and coreference links.
4. Include ambiguous pronouns and unsupported relations.
5. Record direction and argument roles.
6. Review links against the source context.

**Deliverable:** Relation and coreference annotation set.  
**Acceptance criteria:** Every link is supported by the text and follows the schema.

### Lab 5 — Multilingual and code-switched annotation

**Objective:** Handle mixed-language text consistently.

**Tasks:**
1. Create synthetic English, Kiswahili and code-switched messages.
2. Apply the project's language-identification rule.
3. Annotate intent without translating the source.
4. Test diacritics, punctuation and mixed-language entities.
5. Identify examples needing a language-qualified reviewer.
6. Record unresolved language-specific issues.

**Deliverable:** Multilingual annotation sample and review notes.  
**Acceptance criteria:** Source text remains unchanged and language decisions follow explicit rules.

### Lab 6 — Pre-annotation review experiment

**Objective:** Measure the effect of model suggestions.

**Tasks:**
1. Prepare a small synthetic text set with trusted reference labels.
2. Annotate one sample independently without suggestions.
3. Annotate a comparable sample with model-generated suggestions.
4. Record accepted, corrected and rejected suggestions.
5. Compare error types and time spent.
6. Discuss automation bias and limitations of the comparison.

**Deliverable:** Pre-annotation evaluation report.  
**Acceptance criteria:** Suggestions are treated as candidates and quality is evaluated against a defensible reference.

### Lab 7 — Text annotation QA and adjudication

**Objective:** Review and resolve disagreements.

**Tasks:**
1. Have two annotators independently label a synthetic sample.
2. Compare document labels and span boundaries.
3. Categorise disagreements.
4. Write actionable reviewer return comments.
5. Adjudicate selected cases with rule references.
6. Identify whether any guideline change is needed.

**Deliverable:** Review log, disagreement analysis and adjudication record.  
**Acceptance criteria:** Decisions are traceable and recurring ambiguity is escalated as a process issue.

### Lab 8 — Export and round-trip validation

**Objective:** Preserve text annotation meaning outside the platform.

**Tasks:**
1. Export a synthetic dataset to JSONL or another agreed format.
2. Validate identifiers, labels, spans and metadata.
3. Check every span against its source substring.
4. Test Unicode and line-ending cases.
5. Re-import a sample if supported.
6. Document losses, transformations and limitations.

**Deliverable:** Validated export and round-trip report.  
**Acceptance criteria:** The exported representation preserves the required text, labels, offsets and provenance.

## 18. Knowledge check

### Questions

**1. What should an annotator treat as the primary evidence for a text label?**

A. The annotator's personal expectations.  
B. The source text and authorised context, interpreted under the active guideline.  
C. A model suggestion alone.  
D. A label used in a different project.

**2. Why must text encoding and offset conventions be tested?**

A. They affect whether selected spans point to the correct source characters.  
B. They determine the project's colour scheme.  
C. They eliminate the need for review.  
D. They are relevant only to audio.

**3. Which statement about source normalisation is correct?**

A. Annotators should silently fix spelling before labelling.  
B. Source text should remain unchanged unless a defined workflow authorises a separate transformation.  
C. All punctuation should be removed.  
D. Normalisation never affects offsets.

**4. What is the best way to distinguish intent from sentiment?**

A. Treat both as the same field.  
B. Define each as a separate target dimension with its own evidence rules.  
C. Use sentiment as the default intent.  
D. Infer intent from the customer's emotional tone alone.

**5. What makes a span annotation correct?**

A. The label is plausible even if the boundary is wrong.  
B. The selected range matches the intended evidence and follows the project's boundary and offset rules.  
C. The span is always one word.  
D. The interface highlights something.

**6. What should you do if a platform cannot represent required overlapping spans?**

A. Drop one span without telling anyone.  
B. Invent a new label.  
C. Escalate the limitation and agree on a documented, validated alternative.  
D. Change the source text.

**7. Why are relation direction and argument roles important?**

A. Reversing them can change the meaning of the relationship.  
B. They are purely decorative.  
C. All relations are symmetric.  
D. They remove the need for entity labels.

**8. What is the correct treatment of code-switched text?**

A. Translate it automatically.  
B. Preserve the source and apply the project's language and annotation rules.  
C. Discard every message containing two languages.  
D. Assume the last language is always dominant.

**9. How should keyboard shortcuts be used?**

A. To bypass review and submit faster.  
B. Only after learning and verifying the platform's approved behaviour.  
C. Without checking which field has focus.  
D. To automate all judgement decisions.

**10. What is automation bias in pre-annotation?**

A. A system that saves a task.  
B. A tendency to accept model suggestions without sufficient independent verification.  
C. A Unicode encoding method.  
D. A form of data export.

**11. What makes reviewer feedback actionable?**

A. It says only “wrong”.  
B. It identifies the location, issue, applicable rule and required correction.  
C. It removes the annotation history.  
D. It asks the annotator to guess.

**12. Which offset description is most precise?**

A. “The position looks about right.”  
B. A defined indexing basis and start/end convention, tested against the exact source text.  
C. A screenshot of a highlight only.  
D. A word count without a source version.

**13. What should happen when a model suggestion conflicts with the source?**

A. Accept the model because it is automated.  
B. Follow the source and active guideline, correcting or rejecting the suggestion.  
C. Change the source to match the model.  
D. Ignore the guideline.

**14. Which is an essential export validation check?**

A. Confirm that the download button worked.  
B. Verify that each span offset identifies the intended substring and that required versions and IDs are preserved.  
C. Remove all metadata.  
D. Rename every label after export.

**15. When should a text annotation task be escalated?**

A. Whenever the annotator sees an unfamiliar word, regardless of the guideline.  
B. When evidence is insufficient, rules conflict, the tool cannot represent the task or an authorised decision is required.  
C. Only after the entire dataset is exported.  
D. Never; annotators should always guess.

### Answer key and explanations

1. **B** — Decisions must be grounded in the source and the permitted context, not personal assumptions.
2. **A** — Different indexing conventions and Unicode representations can shift span boundaries.
3. **B** — Unrecorded transformations can alter meaning and invalidate offsets.
4. **B** — Intent, sentiment and other dimensions answer different questions and require separate rules.
5. **B** — Both the label and the exact range must satisfy the annotation specification.
6. **C** — Tool limitations must be addressed transparently without silently losing required information.
7. **A** — A directed relation has a defined source and target; reversing them can change the claim.
8. **B** — Preserve the original and follow the project's explicit multilingual rules.
9. **B** — Shortcuts improve efficiency only when their effects are understood and verified.
10. **B** — Model output can anchor judgement and cause annotators to overlook unsupported or missing information.
11. **B** — Specific feedback helps the annotator correct the right issue and supports consistent learning.
12. **B** — Offsets are meaningful only when their indexing and boundary conventions are explicit.
13. **B** — Model suggestions are not ground truth; source evidence and approved rules govern.
14. **B** — Span and provenance integrity must survive export, not merely the file download.
15. **B** — Escalation is appropriate when the annotator cannot make a defensible decision within the approved rules.

## 19. Text annotation quality checklist

### Task and source
- [ ] Correct task and source identifiers are confirmed.
- [ ] Active guideline, taxonomy and schema versions are visible.
- [ ] Source text is complete and unchanged.
- [ ] Required context is available and authorised.
- [ ] Language and modality are correctly identified.

### Classification
- [ ] The target concept is clear.
- [ ] Labels are supported by direct evidence.
- [ ] Single-label or multi-label rules are followed.
- [ ] Topic, intent, sentiment and emotion are not conflated.
- [ ] Uncertainty and out-of-scope cases follow project rules.

### Spans and relations
- [ ] Span boundaries follow the operational definition.
- [ ] Offsets use the declared indexing convention.
- [ ] Unicode and punctuation are handled correctly.
- [ ] Nested and overlapping spans follow project rules.
- [ ] Relations have correct direction and arguments.
- [ ] Coreference links are supported by context.

### Workflow and review
- [ ] Work is saved through the approved mechanism.
- [ ] Shortcuts and bulk actions have been checked.
- [ ] Model suggestions have been independently verified.
- [ ] Reviewer comments are addressed.
- [ ] Disagreements and corrections are traceable.
- [ ] Required approval state is reached before export.

### Export
- [ ] IDs and source text are preserved.
- [ ] Labels belong to the correct taxonomy version.
- [ ] Spans are within bounds and match source substrings.
- [ ] Required metadata is included.
- [ ] Export passes schema and round-trip validation.

## 20. Common text annotation tool mistakes

1. Annotating before checking the active guideline version.
2. Treating source correction as part of annotation without authorisation.
3. Confusing intent, topic, sentiment and emotion.
4. Selecting spans by visual appearance without checking boundaries.
5. Assuming a displayed character equals one byte or one code unit.
6. Ignoring overlapping or nested span requirements.
7. Inferring relations from outside knowledge.
8. Translating or normalising multilingual text without permission.
9. Using shortcuts without confirming focus or action.
10. Trusting autosave without understanding its behaviour.
11. Accepting model suggestions without independent verification.
12. Returning work with vague reviewer comments.
13. Exporting without checking offsets and source integrity.
14. Treating a successful file download as proof of a valid dataset.
15. Failing to preserve guideline, taxonomy and schema versions.

## 21. Further reading and reference points

Consult current official documentation and verify the version relevant to your workflow.

- **Unicode Standard and Unicode Technical Reports:** Character encoding, normalisation and text representation.
- **Unicode Standard Annex #29:** Text segmentation, including grapheme, word and sentence boundaries.
- **W3C Web Annotation Data Model:** A model for representing annotations and their targets.
- **JSON Schema:** Validation of structured JSON annotation records.
- **Universal Dependencies:** Cross-linguistic framework and resources for grammatical annotation.
- **CoNLL-U format documentation:** Structured representation for token-level and dependency annotations.
- **brat rapid annotation tool documentation:** Example of a text-focused annotation interface and standoff representation.
- **doccano documentation:** Example of text classification, sequence labelling and text-to-text annotation workflows.
- **Label Studio documentation:** Example of configurable text annotation interfaces and task templates.

These are reference points, not endorsements or a guarantee that a particular tool is appropriate. Check current product capabilities, licensing, security, privacy, export behaviour and project requirements before adoption.

## 22. Completion criteria

You have completed this lesson when you can:

1. Navigate a text annotation workspace and verify the active task.
2. Inspect source text without making unauthorised changes.
3. Apply document and message classification rules.
4. Distinguish intent, topic, sentiment and emotion.
5. Annotate exact entity and text spans.
6. Explain Unicode and offset risks.
7. Represent relations and coreference where required.
8. Work with long documents and conversations.
9. Apply multilingual and code-switching rules.
10. Use shortcuts and model suggestions responsibly.
11. Review, correct and adjudicate text annotations.
12. Validate an export and preserve provenance.

## 23. Lesson summary

Text annotation tools are not simply digital forms. They are controlled environments for turning textual evidence into structured, reviewable data. Reliable work depends on understanding the annotation unit, preserving the source, applying operational label definitions, selecting exact spans, respecting language-specific rules and verifying how the tool stores and exports decisions.

A professional annotator does not guess when evidence is missing, silently alter source text or accept a model suggestion without checking it. A professional workflow makes every decision traceable and every exported annotation interpretable.

**Read the source. Apply the rule. Mark the exact evidence. Review the decision. Validate the export.**
