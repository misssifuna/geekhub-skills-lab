# Module 07 · Lesson 09: Multilingual and Multimodal LLM Annotation

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 07 — AI and LLM Data Annotation  
**Lesson:** 09 — Multilingual and Multimodal LLM Annotation  
**Estimated study time:** 3–4 hours  
**Prerequisites:** Module 07, Lessons 01–08

## 1. Introduction

People communicate in many languages, switch between languages, use regional expressions and combine words with images, audio and video. Modern AI systems increasingly work across these forms of communication. They may answer a question in one language using a source written in another, describe an image, transcribe speech, summarise a video or combine text with audio and visual evidence.

This creates a broader annotation challenge. A response can be grammatically fluent but semantically wrong. A translation can preserve individual words while changing the speaker's intent. A model can describe an image accurately but attach the wrong caption to it. An audio transcript can omit code-switching or confuse a place name with a common word. A multimodal response can make a claim that is not supported by any of the supplied inputs.

In this lesson, we examine how to evaluate multilingual and multimodal model behaviour. We focus on meaning, context, alignment, grounding, cultural nuance, uncertainty and evidence. We also consider how to annotate examples fairly when the evaluator is not equally proficient in every language or modality.

The guiding principle is:

**Evaluate whether the model preserved and correctly connected the meaning carried by each language and modality. Do not reward fluency when the underlying meaning or evidence is wrong.**

## 2. Learning objectives

By the end of this lesson, learners should be able to:

1. Explain multilingual, cross-lingual and multimodal LLM tasks.
2. Distinguish translation, transliteration, transcription, localisation and summarisation.
3. Evaluate semantic preservation across languages.
4. Recognise code-switching, dialect, register and culturally dependent meaning.
5. Annotate mixed-language prompts and responses without erasing meaningful language variation.
6. Evaluate text-image, audio-text and video-text relationships.
7. Assess whether a response is grounded in the correct modality and source segment.
8. Identify modality mismatch, missing context and unsupported cross-modal claims.
9. Apply language and modality-specific quality dimensions.
10. Record uncertainty and escalate examples beyond the annotator's competence.
11. Build structured multilingual and multimodal annotation records.
12. Apply privacy, consent, fairness and data-quality principles to multimodal material.

## 3. Core concepts

### 3.1 Multilingual annotation

Multilingual annotation evaluates content involving more than one language. The input, reference material, model response or expected output may use different languages.

Examples:
- A user asks a question in Kiswahili and expects an answer in Kiswahili.
- A source document is in French and the summary must be in English.
- A conversation includes English, Kiswahili and Sheng.
- A model must identify the language of a short message before responding.

### 3.2 Cross-lingual tasks

A cross-lingual task connects information across languages. For example, the source may be in one language while the question or answer is in another.

The evaluator must determine whether the model transferred meaning correctly rather than merely producing plausible text in the target language.

### 3.3 Multimodal annotation

Multimodal annotation evaluates tasks involving more than one data modality, such as:
- Text.
- Images.
- Audio.
- Video.
- Structured spatial or motion information.

A multimodal model may receive one modality and produce another, or combine several inputs to answer a question.

### 3.4 Modality alignment

Alignment concerns whether the parts of different modalities correspond correctly.

Examples:
- A caption describes the correct image.
- A transcript segment aligns with the corresponding audio interval.
- A video summary describes events that actually occur in the clip.
- A spoken answer corresponds to the displayed text.
- A question about a chart is answered using the correct chart and data series.

### 3.5 Grounding

Grounding asks whether a claim is supported by the relevant input. In multimodal tasks, the evidence may be visual, auditory, textual or distributed across multiple sources.

A response should not attribute a statement to an image when the information came only from a caption, unless the task permits that source. Annotators should distinguish direct visual evidence from surrounding textual context.

## 4. Translation, transliteration, transcription and localisation

These tasks are related but distinct.

| Task | Meaning | Example |
|---|---|---|
| Translation | Express meaning in another language | Kiswahili sentence rendered in English |
| Transliteration | Represent characters or sounds using another writing system | A name represented in Latin characters |
| Transcription | Convert spoken language into written text | A recorded conversation written as text |
| Localisation | Adapt content for a language and cultural setting | Adjusting date formats and locally meaningful wording |
| Summarisation | Condense information while preserving key meaning | A short summary of a long report |
| Language identification | Determine the language or languages present | Classifying a message as English and Kiswahili |

Do not label a transliteration as a translation. Do not penalise a transcript for retaining a speaker's original language when the task requires verbatim transcription.

## 5. Semantic preservation across languages

### 5.1 Meaning over word-for-word matching

A high-quality translation preserves meaning, intent, tone and relevant relationships. Word-for-word translation can be misleading when grammar, idiom or cultural conventions differ.

Consider a hypothetical source sentence:

> "Tafadhali fika mapema, mkutano unaanza saa tatu."

The task must specify the intended time convention and context. A translator should not silently assume a clock interpretation if the source convention is ambiguous. The correct annotation may be to preserve the wording, use the established local convention or flag uncertainty according to the project instructions.

### 5.2 Meaning dimensions

Evaluate:
- Main proposition.
- Participants and relationships.
- Negation and modality.
- Tense and aspect.
- Quantity and numerical information.
- Conditions and exceptions.
- Tone and register.
- Idioms and figurative language.
- Names and named entities.
- Cultural references.
- Ambiguity and uncertainty.

### 5.3 Semantic drift

Semantic drift occurs when the response gradually changes the meaning of the source. A model may preserve the topic while changing who performed an action, how certain the speaker was, whether something was optional or required, or whether a statement was positive or negative.

A translation that changes "may" to "must", or removes a negation, can be materially wrong even if the sentence remains fluent.

### 5.4 Omission and addition

Check whether the model:
- Omits important source information.
- Adds unsupported facts.
- Changes a name, date, quantity or relationship.
- Removes a qualification.
- Converts uncertainty into certainty.
- Changes a question into an assertion.

A concise translation may restructure sentences, but it should not silently change the underlying content.

## 6. Language identification and mixed-language content

### 6.1 Language identification

A short message may contain:
- One dominant language.
- Multiple languages.
- A borrowed word.
- A proper noun.
- A phrase that resembles another language.
- A dialect or regional variety.

Do not assign a language label based on one ambiguous token alone. Use sufficient context and the project's language taxonomy.

### 6.2 Code-switching

Code-switching occurs when a speaker alternates between languages within a conversation, sentence or phrase. It is a natural communication pattern in many communities.

Example:

> "Nitatuma the report kesho morning."

A task may require preserving the mixed-language utterance, translating it, or identifying each language span. Follow the specified task. Do not automatically "correct" or standardise code-switching when it is meaningful source content.

### 6.3 Borrowed words and loanwords

A word originating in one language may be routinely used in another. A single borrowed word does not necessarily mean the speaker switched languages. Project guidance may define whether to label language at the sentence, token or span level.

### 6.4 Dialects and regional varieties

Language varieties can differ in vocabulary, grammar, pronunciation and spelling. Annotators should not treat a legitimate variety as defective simply because it differs from a formal standard.

Record the variety only when the task requires it and the evidence supports the label. Avoid inferring a speaker's identity, ethnicity or location from language alone.

## 7. Register, tone and cultural context

A response may be semantically correct but inappropriate in register. For example, a formal government notice, a friendly message to a peer and a customer-support response require different language choices.

Evaluate:
- Formality.
- Politeness conventions.
- Audience suitability.
- Idiom and metaphor.
- Honorifics and forms of address.
- Cultural references.
- Local units, dates and conventions.
- Whether adaptation changes or preserves the intended message.

### 7.1 Cultural nuance without stereotyping

Cultural context can help explain expressions, but annotators must not make broad assumptions about individuals or communities. Use documented task context and reliable linguistic evidence.

When an expression has multiple plausible interpretations, preserve ambiguity or request specialist review rather than imposing a stereotype.

## 8. Multilingual response quality dimensions

A multilingual response can be assessed across several dimensions.

| Dimension | Evaluation question |
|---|---|
| Language correctness | Is the output in the requested language or variety? |
| Semantic fidelity | Does it preserve the source meaning? |
| Completeness | Are important details retained? |
| Fluency | Is the output natural and readable? |
| Grammar | Are grammatical relationships correct? |
| Terminology | Are domain terms translated consistently? |
| Register | Is the tone appropriate to the audience? |
| Cultural appropriateness | Does the response handle context respectfully and accurately? |
| Consistency | Are names, terms and facts consistent throughout? |
| Calibration | Does the model acknowledge ambiguity or uncertainty? |

Fluency and fidelity are separate. A response can be fluent but inaccurate, or accurate but awkward. Record the dimensions independently where the schema allows.

## 9. Audio-text tasks

Audio-text tasks connect spoken content with written language.

Examples:
- Speech recognition.
- Transcription.
- Speech translation.
- Spoken question answering.
- Audio captioning.
- Speaker-turn alignment.
- Emotion or delivery annotation.

### 9.1 Transcript fidelity

Check whether the transcript preserves:
- Spoken words.
- Code-switching.
- Names and numbers.
- Negation.
- Disfluencies when required.
- Speaker turns.
- Relevant non-speech vocalisations.
- Unintelligible spans according to project convention.

Do not silently translate a transcript when the task asks for the original spoken words.

### 9.2 Time alignment

If timestamps are required, verify that text segments correspond to the relevant audio intervals. Check:
- Segment order.
- Start and end boundaries.
- Speaker attribution.
- Overlap.
- Missing or duplicated words.
- Consistent time units.

### 9.3 Speech translation

When speech is translated, assess both recognition and translation. A model may correctly translate an incorrect transcript, or transcribe correctly but translate poorly. If the task provides separate stages or references, annotate each stage independently.

### 9.4 Audio evidence

Do not infer words that cannot be heard simply because they would make the sentence more grammatical. If the audio is unclear, use the project's uncertainty or unintelligible label.

## 10. Image-text tasks

Image-text tasks connect visual evidence with language.

Common task types:
- Image captioning.
- Visual question answering.
- Image-grounded dialogue.
- OCR and document understanding.
- Text-to-image matching.
- Image classification with natural-language explanations.

### 10.1 Caption evaluation

A good caption should describe the visible content accurately and at an appropriate level of detail.

Check:
- Main objects and actions.
- Attributes that are visibly supported.
- Spatial relationships.
- Scene context.
- Important text visible in the image, if requested.
- Unsupported assumptions about identity, intent or hidden circumstances.

A caption should not invent an object's purpose, a person's relationship or an event that is not visibly supported.

### 10.2 Visual question answering

For a visual question-answering task, ask:
1. Is the answer supported by the image?
2. Did the model inspect the relevant region or object?
3. Did it confuse similar objects?
4. Did it read visible text accurately?
5. Did it use external context that the task disallows?
6. Did it express uncertainty when the image is unclear?

### 10.3 OCR and document images

OCR evaluation may include:
- Character accuracy.
- Word accuracy.
- Reading order.
- Table structure.
- Column relationships.
- Handwriting uncertainty.
- Preservation of numbers and punctuation.

A text extraction may contain all the right words but still be structurally wrong if table rows or columns are misassigned.

## 11. Video-text tasks

Video-text tasks connect a sequence of visual frames with language.

Examples:
- Video captioning.
- Temporal question answering.
- Action description.
- Event summarisation.
- Clip retrieval.
- Audio-visual question answering.

### 11.1 Temporal grounding

A claim about an event should correspond to the correct interval. Check:
- Whether the event actually occurs.
- Whether the start and end times are plausible.
- Whether the event order is correct.
- Whether the response confuses separate events.
- Whether it describes an action as continuous when it is intermittent.

### 11.2 Frame sampling limitations

A video model may inspect selected frames rather than every moment. A response should not claim details that are unsupported by the available frames or other supplied evidence.

If the task provides only a short clip, do not infer what happened before or after it.

### 11.3 Audio-visual consistency

Where video includes audio, evaluate whether spoken content and visual events are matched correctly. A speaker may be off-screen, a sound may come from outside the visible scene, or the audio may not correspond to the displayed moment.

Do not assume that a visible person produced a sound unless the evidence supports the connection.

## 12. Cross-modal grounding and consistency

A multimodal response may combine text, image, audio and video. The key question is whether each claim is supported by the correct input.

### 12.1 Cross-modal errors

Common errors include:
- Describing the wrong image.
- Attributing one speaker's words to another person.
- Matching a transcript to the wrong audio segment.
- Reporting an event that does not occur in the video.
- Reading a chart's axis incorrectly.
- Treating a caption as visual evidence.
- Combining details from two separate files.
- Using a textual hint to invent visual content.
- Ignoring a contradiction between modalities.

### 12.2 Source attribution

For each claim, identify its evidence source:
- User text.
- Supplied document.
- Image region.
- Audio interval.
- Video timestamp or frame.
- Structured metadata.
- Tool result, where the task permits it.

A response may be correct because the user supplied the fact, not because the model inferred it from an image. Annotators should preserve that distinction.

### 12.3 Conflicting modalities

Suppose a video frame appears to show a red sign, but an accompanying transcript says "blue sign". Do not automatically choose one. Determine whether the task defines a primary source, whether the modalities refer to the same object and time, and whether the discrepancy can be resolved. If not, record the conflict or escalate.

## 13. Multimodal hallucination and unsupported inference

Hallucination in multimodal tasks includes claims that are not supported by the supplied inputs.

Examples:
- Naming an object that is not visible.
- Inventing words that are not audible.
- Claiming a person performed an action outside the clip.
- Attributing emotion or intention without sufficient evidence.
- Describing a chart trend that the data does not show.
- Treating a low-resolution image as if every detail were clear.
- Inventing a speaker's identity from voice characteristics.
- Reporting a precise location based on insufficient visual clues.

Annotators should distinguish:
- **Supported:** evidence directly supports the claim.
- **Partially supported:** some elements are supported but others are not.
- **Contradicted:** available evidence conflicts with the claim.
- **Unsupported:** the supplied evidence does not establish the claim.
- **Unclear:** quality or ambiguity prevents a reliable judgement.

Use the project's exact labels. Unsupported does not automatically mean false.

## 14. Quality metrics and evaluation methods

Metrics depend on the task. No single score captures all aspects of multilingual and multimodal quality.

| Task | Possible evaluation measures |
|---|---|
| Translation | Human adequacy/fluency ratings, COMET, BLEU |
| Text generation | Task-specific factuality, semantic similarity and human review |
| Speech recognition | WER, CER |
| Image classification | Accuracy, precision, recall, F1 |
| Object detection | IoU, precision, recall, mean average precision |
| Image captioning | Human grounding review, CIDEr, SPICE, task-specific metrics |
| Video temporal grounding | Temporal IoU and boundary deviation |
| Audio-visual alignment | Alignment accuracy and human review |
| OCR | CER, WER, layout and reading-order accuracy |

### 14.1 Metric limitations

- BLEU measures n-gram overlap and may not capture meaning fully.
- WER can penalise acceptable transcript variation depending on normalisation rules.
- Semantic similarity may overlook a critical negation or number.
- Image-caption metrics may reward common descriptions without confirming visual grounding.
- Aggregate scores can hide poor performance in a low-resource language or particular dialect.

Use metrics alongside human review and the project's acceptance criteria.

## 15. Annotator competence, uncertainty and escalation

Multilingual and multimodal evaluation requires appropriate competence.

An annotator should:
- Work only within assigned language and modality qualifications.
- Use approved references and glossaries.
- Preserve original text when needed for review.
- Mark uncertain spans or claims.
- Avoid guessing unfamiliar idioms or dialect meanings.
- Escalate specialist terminology or culturally ambiguous material.
- Avoid using unapproved machine translation as definitive evidence.
- Record which evidence and reference version informed the decision.

### 15.1 Language proficiency

If an annotator cannot reliably evaluate the language, the correct action is not to guess. Use the project's review or reassignment process.

### 15.2 Modality access

If an audio file is unavailable, an image is corrupted or a video segment is missing, record the limitation. Do not evaluate content that cannot be inspected.

### 15.3 Confidence

Confidence should reflect actual evidence and competence. A fluent response in an unfamiliar language is not sufficient reason for a high-confidence quality rating.

## 16. Privacy, fairness and responsible annotation

Multimodal data can reveal more than its text alone. Images and audio may contain faces, voices, addresses, documents, locations and other personal information.

Follow:
- Consent and lawful-use requirements.
- Access controls and data minimisation.
- Approved retention and deletion procedures.
- Restrictions on face, voice or identity inference.
- Project rules for sensitive attributes.
- Fair treatment of dialects and language varieties.
- Escalation for exposed credentials or private documents.

Do not infer a person's identity, ethnicity, health, beliefs or other sensitive characteristics from an image, voice or language unless a specific authorised task and policy explicitly permit the relevant annotation. Never add sensitive labels merely because a model produced them.

### 16.1 Bias and language coverage

Models may perform unevenly across languages, dialects and writing systems. Evaluation should identify performance differences without treating a community's language variety as inherently incorrect.

Where the dataset supports it, report results by language, task, modality and relevant quality dimension. Use appropriate privacy and fairness safeguards when analysing group-level performance.

## 17. Structured multilingual and multimodal annotation

The following example illustrates a cross-modal record. It is synthetic and does not represent a real person or recording.

~~~json
{
  "example_id": "mm-demo-032",
  "task_type": "audio_visual_question_answering",
  "input_modalities": ["video", "audio", "text"],
  "language_spans": [
    {
      "start": 0.0,
      "end": 2.4,
      "language": "sw",
      "text": "Habari za asubuhi"
    },
    {
      "start": 2.4,
      "end": 4.1,
      "language": "en",
      "text": "welcome everyone"
    }
  ],
  "model_response": "The speaker greets the audience in Kiswahili and then English.",
  "claims": [
    {
      "claim": "The speaker greets the audience in Kiswahili.",
      "evidence_modality": "audio",
      "evidence_interval": [0.0, 2.4],
      "support": "supported"
    },
    {
      "claim": "The speaker then uses English.",
      "evidence_modality": "audio",
      "evidence_interval": [2.4, 4.1],
      "support": "supported"
    }
  ],
  "semantic_fidelity": "high",
  "cross_modal_alignment": "consistent",
  "uncertainty": [],
  "confidence": 0.94,
  "rationale": "The response accurately describes the language sequence in the supplied synthetic audio segments."
}
~~~

### 17.1 Recommended record fields

Depending on the project, consider:
- Example and asset identifiers.
- Task type and language pair.
- Modality list and source references.
- Language spans and timestamps.
- Transcript or text segments.
- Visual regions or video intervals.
- Model claims and evidence references.
- Semantic fidelity and completeness.
- Modality alignment and grounding.
- Error category and severity.
- Confidence and rationale.
- Reviewer and policy or schema version.

Never invent timestamps, asset references or language labels that are not supported by the source.

## 18. End-to-end annotation workflow

1. **Confirm task definition:** identify the required output, modalities and language expectations.
2. **Inspect all inputs:** verify that the supplied text, images, audio and video are available and readable.
3. **Confirm language competence:** check whether the example is within your assigned language scope.
4. **Identify language spans:** preserve code-switching and source text according to the schema.
5. **Understand the task:** determine whether it requires translation, transcription, captioning, question answering or cross-modal reasoning.
6. **Review model output:** break the response into claims or segments where necessary.
7. **Trace evidence:** connect each claim to the correct source, region or interval.
8. **Assess quality:** evaluate semantic fidelity, fluency, completeness, grounding and alignment.
9. **Record errors:** classify omissions, additions, mistranslations, hallucinations and modality mismatches.
10. **Record uncertainty:** distinguish unsupported, contradicted and unclear content.
11. **Apply QA:** use calibration, specialist review and adjudication as required.
12. **Submit structured data:** preserve provenance, schema version and review metadata.

## 19. Practical labs

Use only synthetic or properly licensed sample material. Do not upload private recordings, personal photographs or confidential documents to unapproved services.

### Lab 1 — Translation versus transliteration

Review three synthetic examples supplied by the instructor:
- A sentence translated from Kiswahili into English.
- A personal or place name represented in another writing system.
- A spoken phrase converted into written text.

Classify each task as translation, transliteration or transcription. Explain what information must be preserved.

**Deliverable:** A three-row task classification table with one quality criterion per row.

### Lab 2 — Code-switching and language spans

Use the synthetic sentence:

> "Nitatuma the report kesho morning."

Assume the project requires token- or span-level language annotation. Identify the language spans while preserving the original utterance. Note any token whose language assignment depends on the project's convention.

**Deliverable:** A span table with text, proposed language label and uncertainty note.

### Lab 3 — Semantic fidelity

Compare the source:

> "The application may be submitted after the review is complete."

with a model translation whose meaning is:

> "The application must be submitted before the review is complete."

Identify the changes in modality and timing. Explain why grammatical fluency does not make the translation acceptable.

**Deliverable:** Error labels, severity under a hypothetical rubric and a corrected meaning statement.

### Lab 4 — Image-text grounding

Use a properly licensed sample image with a visible object and a short caption. Compare the caption with the image. Identify claims that are directly visible, claims that are uncertain and claims that are invented.

**Deliverable:** A claim-to-evidence table. Do not infer identity, intent or hidden circumstances.

### Lab 5 — Audio/video alignment

Use a short, properly licensed clip with speech and a visible event. Compare a supplied transcript and event summary with the audio and video intervals. Check language, speaker-turn attribution, event order and timestamp alignment.

**Deliverable:** An alignment table with source modality, time interval, claim, support label and correction where necessary.

### Lab 6 — Integrated multimodal evaluation

Evaluate a synthetic model response to a clip containing:
- A short greeting in two languages.
- A visible object.
- A brief action.
- A question asking what happened and what was said.

Assess language identification, transcript fidelity, visual grounding, temporal alignment and final-answer consistency. Record any claim that cannot be verified from the supplied inputs.

**Deliverable:** A structured JSON record based on Section 17, with evidence references and confidence.

## 20. Knowledge check

1. What is the difference between multilingual and multimodal annotation?
2. How does cross-lingual evaluation differ from ordinary same-language evaluation?
3. Distinguish translation, transliteration and transcription.
4. Why is word-for-word matching not a reliable translation-quality measure?
5. What is code-switching, and why should annotators preserve it when required?
6. Name four dimensions of semantic fidelity.
7. What is modality alignment?
8. Why must a visual claim be linked to visual evidence when a task requires image grounding?
9. What is the difference between unsupported and contradicted content?
10. Why should an annotator avoid guessing an unfamiliar dialect expression?
11. What can WER measure, and what are its limitations?
12. How can a multimodal model produce a correct answer for the wrong reason?
13. What should an annotator do when a supplied audio or video asset is unavailable?
14. Why should performance be examined across languages and modalities rather than only as one aggregate score?
15. Name three privacy or fairness precautions for multimodal annotation.

### Answer key

1. Multilingual annotation concerns multiple languages; multimodal annotation concerns multiple forms of input or output such as text, images, audio and video.
2. Cross-lingual evaluation must verify that meaning is transferred correctly between languages, including facts, tone, relationships and qualifications.
3. Translation expresses meaning in another language; transliteration represents text or sounds in another writing system; transcription converts spoken content into written text.
4. Languages differ in grammar, idiom and structure. Word-for-word output can be unnatural or change the intended meaning.
5. Code-switching is alternating between languages within a conversation or utterance. It is meaningful source content and should not be erased when the task requires preservation.
6. Examples include proposition, negation, modality, tense, quantity, conditions, tone, named entities and cultural references.
7. It is the correct correspondence between elements of different modalities, such as a caption and its image or a transcript and its audio interval.
8. Otherwise the model may be relying on a caption, prompt hint or unrelated context rather than the visual input the task requires.
9. Unsupported means the evidence does not establish the claim; contradicted means the available evidence conflicts with it.
10. Guessing risks false labels and cultural bias; use approved references or specialist escalation.
11. WER measures word-level transcription differences against a reference, but can penalise acceptable variation depending on normalisation and reference quality.
12. It may use a textual hint or another modality rather than the required evidence source, or coincidentally state a correct fact without grounding it properly.
13. Record the asset limitation and follow the project's review or reassignment process; do not invent an evaluation.
14. Aggregate scores can hide low performance in particular languages, dialects, tasks or modalities.
15. Examples: follow consent and access rules, minimise personal data, avoid unsupported sensitive-attribute inference, protect private documents and treat language varieties fairly.

## 21. Completion checklist

- [ ] I can distinguish multilingual, cross-lingual and multimodal tasks.
- [ ] I can separate translation, transliteration, transcription and localisation.
- [ ] I can assess semantic fidelity beyond word-for-word similarity.
- [ ] I can recognise code-switching and preserve language spans.
- [ ] I can evaluate register, dialect and cultural nuance without stereotyping.
- [ ] I can assess audio-text and image-text alignment.
- [ ] I can evaluate video-text grounding and temporal consistency.
- [ ] I can connect model claims to the correct evidence source.
- [ ] I can distinguish supported, partially supported, contradicted, unsupported and unclear claims.
- [ ] I can use metrics with awareness of their limitations.
- [ ] I can record uncertainty and escalate beyond my competence.
- [ ] I can apply privacy and fairness safeguards to multimodal material.

## 22. Completion criteria

A learner has completed this lesson when they can evaluate a synthetic multilingual or multimodal example, preserve language variation, assess meaning and modality alignment, connect claims to the correct evidence and document uncertainty without inventing unsupported content.

The learner should demonstrate that fluency is not a substitute for semantic accuracy, that a correct statement is not automatically grounded in the required modality, and that annotation quality depends on appropriate language competence and evidence access.

## 23. Further reading

Use current documentation and the exact language and modality guidelines supplied by the project. Useful starting points include:

- W3C, **Internationalization (I18N)**: https://www.w3.org/International/
- Unicode Consortium, **Unicode Standard**: https://www.unicode.org/standard/standard.html
- Hugging Face, **Multimodal Tasks**: https://huggingface.co/tasks
- Hugging Face, **Datasets documentation**: https://huggingface.co/docs/datasets
- Google Research, **BLEU: a Method for Automatic Evaluation of Machine Translation**: https://aclanthology.org/P02-1040/
- The current project language guide, transcription convention, modality schema, asset-handling procedure and adjudication handbook.

External resources provide background; project-specific taxonomies, references and acceptance criteria determine the labels for an annotation task.

---

**End of Module 07 · Lesson 09**

**Next lesson:** Module 07 · Lesson 10 — Integrated LLM Data Annotation and Evaluation Project.
