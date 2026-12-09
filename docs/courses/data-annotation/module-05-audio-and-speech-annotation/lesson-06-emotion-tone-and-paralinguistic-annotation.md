# Module 05 · Lesson 06: Emotion, Tone and Paralinguistic Annotation

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 05 — Audio and Speech Annotation  
**Lesson:** 06  
**Estimated study time:** 180–240 minutes  
**Prerequisites:** Module 05, Lessons 01–05  
**Practice data:** Synthetic examples and properly licensed, consented audio only

## 1. Lesson purpose

Words communicate literal content, but speech also carries information through vocal delivery. Pitch, loudness, rhythm, tempo, pauses, voice quality, emphasis, and other acoustic features can shape how an utterance is heard. A sentence may sound calm, excited, uncertain, strained, or emphatic even when its words remain unchanged.

The annotation of these audible features is often called **paralinguistic annotation**. Depending on the project, it may include emotion labels, speaking-style labels, vocal delivery, prosodic features, and non-neutral voice characteristics.

This work requires care. A loud voice does not automatically mean anger. A quiet voice does not prove sadness. Sarcasm can be difficult to identify from audio alone. The same acoustic pattern can have different meanings in different contexts, and a speaker's actual internal emotional state cannot be known with certainty from a recording.

The annotator's task is therefore not to read minds. It is to apply a documented label policy to audible evidence, represent uncertainty honestly, and avoid unsupported assumptions about the speaker.

**Core principle: describe the vocal evidence and apply the project's operational definitions; do not claim to know a person's inner state.**

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Explain paralinguistics and distinguish it from lexical content and non-speech vocal-event annotation.
2. Identify acoustic features such as pitch, intensity, tempo, rhythm, pauses, and voice quality.
3. Distinguish emotion labels from vocal-delivery and speaking-style labels.
4. Apply a defined emotion taxonomy without treating it as a universal description of human feelings.
5. Recognise why the same words can be delivered in different ways.
6. Annotate neutral, mixed, ambiguous, and low-confidence examples consistently.
7. Understand the limitations of sarcasm, confidence, politeness, and intent annotation.
8. Represent utterance-level and segment-level paralinguistic labels in structured data.
9. Apply quality assurance and adjudication to subjective or ambiguous labels.
10. Protect speakers from unsupported psychological, demographic, medical, or personality inferences.

## 3. What is paralinguistic information?

Paralinguistic information refers to aspects of vocal communication that accompany words but are not simply the dictionary meaning of those words.

Consider the sentence:

“That's a brilliant idea.”

It could be delivered:
- enthusiastically, with energetic pitch movement;
- flatly, with little pitch variation;
- sarcastically, depending on vocal cues and context;
- uncertainly, with hesitation or rising intonation;
- quietly, perhaps because the speaker is in a quiet environment.

The words alone do not fully describe the delivery.

### 3.1 Three layers to keep separate

| Layer | What it describes | Example |
|---|---|---|
| Lexical content | The words spoken | “I understand.” |
| Paralinguistic delivery | How the voice sounds | whispered, shouted, slow, strained |
| Emotion label | A project-defined interpretation of vocal expression | excited, frustrated, sad |

A project may request one, two, or all three layers. Do not add an emotion label when the task only asks for vocal delivery.

### 3.2 Emotion is not directly observable

An annotator can hear vocal evidence, but the speaker's internal state is not directly available. A label such as “angry” is therefore a task-specific annotation judgement, not a diagnosis or verified fact about the person.

A reliable project should define:
- which labels are permitted;
- what acoustic or contextual evidence qualifies;
- whether context beyond the current utterance may be used;
- whether multiple labels are allowed;
- when neutral or unknown should be used;
- how annotators express uncertainty.

## 4. Acoustic features that influence vocal delivery

Before assigning interpretive labels, learn to notice the underlying acoustic features.

### 4.1 Pitch and pitch movement

Pitch is closely related to the perceived highness or lowness of a voice. It may rise, fall, remain relatively level, or vary across an utterance.

Possible observations:
- rising pitch at the end of a question;
- broad pitch movement across an excited utterance;
- relatively level pitch;
- a sudden pitch change on an emphasised word.

Do not equate high pitch with excitement or low pitch with sadness. Pitch varies naturally across speakers and contexts.

### 4.2 Intensity and loudness

Intensity is an acoustic property related to signal energy; perceived loudness is how strong the sound seems to a listener.

Possible delivery descriptions:
- quiet;
- normal conversational level;
- loud;
- shouted.

Recording distance, microphone gain, compression, and background noise can affect apparent loudness. A quiet recording is not necessarily a quiet speaker.

### 4.3 Tempo and speaking rate

Tempo describes the pace of delivery.

Possible labels:
- slow;
- moderate;
- fast;
- variable.

A fast speaking rate may reflect excitement, urgency, habit, or simply the speaker's normal pace. Do not infer a reason unless the task explicitly supports it.

### 4.4 Rhythm and pausing

Speech rhythm includes the timing and pattern of syllables, words, stresses, and pauses.

Listen for:
- long pauses;
- short pauses;
- regular pacing;
- irregular pacing;
- hesitation;
- deliberate emphasis.

A pause can signal planning, turn-taking, emphasis, recording interruption, or many other things. It is not automatically evidence of uncertainty.

### 4.5 Voice quality

Voice quality describes characteristics of how a voice is produced and perceived.

Examples of task-relevant delivery descriptors may include:
- breathy;
- whispering;
- hoarse or raspy;
- strained;
- creaky;
- pressed;
- tremulous.

Use these terms only when the project defines them and the audio supports them. Avoid turning a temporary audible quality into a claim about a speaker's health or identity.

### 4.6 Emphasis and stress

Speakers may emphasise a word or phrase through increased intensity, pitch movement, duration, or a combination of cues.

Example:

“I said **Tuesday**, not Thursday.”

The emphasis may be relevant to a delivery annotation. It does not, by itself, prove frustration or anger.

## 5. Emotion labels and taxonomies

Emotion taxonomies differ across projects, languages, cultures, and research designs. There is no single universal set of labels that every audio dataset should use.

An illustrative taxonomy might include:

| Label | Operational description to define in a project |
|---|---|
| neutral | No clearly marked non-neutral vocal expression under the task policy |
| happy / positive | Vocal expression meeting the project's defined positive-affect criteria |
| sad | Vocal expression meeting the project's defined sadness criteria |
| angry | Vocal expression meeting the project's defined anger criteria |
| frustrated | Vocal expression meeting the project's defined frustration criteria |
| excited | Vocal expression meeting the project's defined excitement criteria |
| fearful | Vocal expression meeting the project's defined fear criteria |
| surprised | Vocal expression meeting the project's defined surprise criteria |
| uncertain | Audible delivery supports uncertainty under the project definition |
| mixed | More than one permitted expression is supported, if the schema allows it |
| unknown | Insufficient evidence for a reliable label |

These are example categories, not a recommendation to label every recording with all of them. Some projects use a smaller taxonomy, dimensional ratings, or no emotion labels at all.

### 5.1 Neutral is a valid annotation

Neutral should not be treated as a missing answer or an inferior category. If the task requires a label for every segment, neutral may be the correct choice when no defined non-neutral expression is clearly audible.

Do not invent emotion merely because a system requires a field to be populated.

### 5.2 Unknown is different from neutral

- **Neutral:** the available evidence supports the project's neutral category.
- **Unknown / uncertain:** the evidence is insufficient, ambiguous, or unsuitable for a reliable decision.

A noisy or clipped segment may be unknown rather than neutral.

### 5.3 Multi-label and mixed expression

A speaker may sound excited and nervous at the same time, or move from one expression to another during an utterance. Some schemas allow multiple labels; others require one dominant label.

Follow the schema. If multiple labels are permitted, define whether they apply to the entire segment or to separate time spans. Never add multiple labels simply because several interpretations are imaginable.

## 6. Emotion versus delivery: a critical distinction

A delivery label describes how speech is audibly produced. An emotion label interprets a vocal expression according to a task definition.

| Audio observation | Delivery label | Possible emotion interpretation |
|---|---|---|
| Very high volume | loud / shouted | not enough evidence by itself |
| Low volume | quiet / soft-spoken | not enough evidence by itself |
| Rapid speech | fast tempo | could be excitement, urgency, habit, or other causes |
| Long pauses | hesitant / pause-rich, if defined | not enough evidence by itself |
| Audible laughter | laughing delivery or laughter event | does not prove happiness |
| Tremulous voice | tremulous delivery | does not prove fear or sadness |
| Flat pitch movement | monotone / level delivery, if defined | does not prove boredom |

Where possible, annotate the observable delivery separately from any emotion category. This separation helps downstream users understand what was heard and what was inferred under the annotation policy.

## 7. Context, sarcasm and ambiguity

### 7.1 Sarcasm

Sarcasm is especially difficult because the intended meaning may differ from the literal words. Audio may contain cues such as exaggerated stress, unusual pitch movement, timing, or a particular delivery style, but these cues are not reliable in every case.

Example:

“Wonderful. Just wonderful.”

The phrase could be sincere or sarcastic. A short audio excerpt may not provide enough evidence.

Use a sarcasm label only when:
- the task explicitly requests it;
- the project defines the label;
- the evidence threshold is clear;
- annotators know whether surrounding context may be used.

If the evidence is ambiguous, use unknown or escalate according to policy.

### 7.2 Politeness, confidence and assertiveness

Politeness, confidence, authority, and assertiveness can involve linguistic, cultural, and contextual judgements. They should not be inferred casually from accent, pitch, volume, gender presentation, or speaking style.

If a project asks for such labels, it must define observable criteria and the permitted context. Otherwise, do not add them.

### 7.3 Language and cultural variation

Vocal patterns differ across languages, dialects, communities, individuals, and conversational settings. A pitch contour or speaking rhythm that seems unusual to one annotator may be ordinary in another language variety.

Professional practice:
- use language-appropriate annotation guidance;
- avoid treating one dialect or accent as the neutral standard;
- involve qualified reviewers for languages and varieties they understand;
- distinguish linguistic prosody from emotion claims;
- record unresolved cultural or contextual ambiguity.

### 7.4 Text-only context versus audio evidence

Some projects provide a transcript alongside audio. The transcript can help locate words, but it can also bias the annotator. Do not let punctuation or the apparent meaning of a sentence override what is actually audible.

For audio emotion tasks, use the evidence sources authorised by the brief. If text context is allowed, document how it should be used.

## 8. Annotation granularity and boundaries

Paralinguistic labels can apply at different levels:

- **Recording-level:** a broad property of an entire recording, used sparingly.
- **Speaker-level:** a stable project-defined attribute, only where appropriate and authorised.
- **Utterance-level:** a label applied to a complete utterance.
- **Segment-level:** a label applied to a smaller portion of speech.
- **Word-level:** a label attached to a specific word or token, such as emphasis.

Choose the smallest useful unit supported by the task. Overly broad labels can hide changes within an utterance; overly fine labels can create inconsistent boundaries.

### 8.1 Boundary guidance

- Begin a segment where the defined delivery or expression becomes audible.
- End it where that feature stops.
- Do not extend an emotion label across an entire turn if it only applies to one phrase.
- Preserve overlapping delivery and vocal-event layers when the schema supports them.
- Use the project's timestamp tolerance.
- Do not create false precision beyond what the recording supports.

### 8.2 Example

Synthetic utterance:

“I really need that report today.”

Suppose the first words are spoken normally, while “today” is distinctly emphasised. If the task asks for word-level emphasis, annotate only the relevant word. Do not label the whole utterance as angry merely because the emphasis is strong.

## 9. Annotation workflow

A disciplined workflow reduces subjective drift.

1. Read the task brief, taxonomy, and examples.
2. Listen to the complete recording once without assigning labels.
3. Identify the speech segments and speaker turns.
4. Review the target utterance at normal speed.
5. Listen again for pitch, intensity, tempo, pauses, rhythm, and voice quality.
6. Record observable delivery features first, where the schema supports them.
7. Apply an emotion label only if the task requests it and its criteria are met.
8. Select neutral or unknown when appropriate.
9. Mark boundaries at the required granularity.
10. Record confidence or review status using the approved scale.
11. Validate labels, timestamps, and speaker references.
12. Re-listen to ambiguous segments and document unresolved cases.
13. Submit with a decision note when required.

Do not repeatedly listen until an imagined interpretation begins to feel certain. Repeated exposure can increase confirmation bias. Use a defined review limit and escalation path.

## 10. Structured annotation formats

The following examples are illustrative. A production project must define its own schema and controlled vocabulary.

### 10.1 Separate delivery and emotion fields

```json
{
  "recording_id": "synthetic_paralinguistic_001",
  "segments": [
    {
      "segment_id": "seg_001",
      "start": 1.20,
      "end": 2.85,
      "speaker_id": "speaker_1",
      "text": "That is excellent news.",
      "delivery": ["lively", "emphatic"],
      "emotion": ["excited"],
      "confidence": 0.82,
      "review_required": false
    }
  ]
}
```

This example assumes the project taxonomy defines lively, emphatic, and excited. Do not reuse these labels without definitions.

### 10.2 Delivery-only annotation

```json
{
  "recording_id": "synthetic_paralinguistic_002",
  "segments": [
    {
      "start": 0.40,
      "end": 1.75,
      "speaker_id": "speaker_1",
      "text": "Could you come over here?",
      "delivery": ["quiet"],
      "emotion": null
    }
  ]
}
```

This format avoids adding an emotion interpretation when the task only asks how the words were delivered.

### 10.3 Word-level emphasis

```json
{
  "recording_id": "synthetic_paralinguistic_003",
  "tokens": [
    {"start": 0.30, "end": 0.48, "text": "I", "tags": []},
    {"start": 0.49, "end": 0.80, "text": "said", "tags": []},
    {"start": 0.81, "end": 1.32, "text": "TUESDAY", "tags": ["emphasis"]}
  ]
}
```

Capitalisation is only an illustrative display convention. A production schema should store the original transcript and represent emphasis as a tag rather than altering the spoken word.

### 10.4 Suggested validation rules

- Timestamps are numeric, non-negative, and within recording duration.
- End time is greater than start time.
- Speaker IDs exist or use an allowed unknown value.
- Every label belongs to the project's approved taxonomy.
- Delivery and emotion labels are stored in their correct fields.
- Null, unknown, neutral, and not_applicable have distinct documented meanings.
- Multi-label combinations follow the policy.
- Segment-level labels have valid boundaries.
- Confidence values use the documented scale and range.
- Review flags and notes use approved formats.
- Overlapping segments are accepted when the annotation design allows them.

A record can pass schema validation and still contain an unsupported interpretation. Structural checks must be paired with listening-based review.

## 11. Confidence and uncertainty

Confidence should represent the annotator's confidence in the annotation decision, not the intensity of the emotion or the strength of the speaker's voice.

For example:
- a clearly audible whisper may receive high confidence as a delivery label;
- the same segment may have low confidence for an emotion label;
- a clipped recording may require unknown even if one interpretation seems plausible.

If a numeric scale is used, the project must define it. One possible scale is:
- 0.90–1.00: strong evidence;
- 0.70–0.89: reasonably supported;
- 0.40–0.69: ambiguous; review recommended;
- below 0.40: insufficient evidence; use unknown or escalate.

These ranges are illustrative only. Do not treat them as universal thresholds or convert subjective certainty into false scientific precision.

## 12. Quality assurance and adjudication

Paralinguistic annotation is vulnerable to disagreement because labels can be subjective. Quality assurance should separate observable delivery from interpretive emotion.

### 12.1 Review dimensions

| Dimension | QA question |
|---|---|
| Evidence | Is the label supported by the audio? |
| Taxonomy | Is the label defined and permitted? |
| Layer | Is it delivery, emotion, or a vocal event? |
| Granularity | Does the label apply to the chosen time span? |
| Consistency | Would the same rule be applied to similar examples? |
| Context | Was only authorised context used? |
| Uncertainty | Was ambiguity represented honestly? |
| Bias | Did the annotator rely on stereotypes or assumptions? |

### 12.2 Common disagreements

Annotators may disagree about:
- neutral versus a non-neutral emotion;
- excited versus happy;
- frustration versus anger;
- sarcasm versus sincere delivery;
- loudness versus shouting;
- hesitation versus a normal pause;
- whether a label applies to one word or a whole utterance.

Do not settle these by majority vote alone. Identify which part of the policy is unclear and document a decision.

### 12.3 Adjudication procedure

1. Replay the same segment under the agreed listening conditions.
2. Compare each annotator's label and evidence note.
3. Separate disagreements about acoustic observation from disagreements about interpretation.
4. Consult the operational definition and positive/negative examples.
5. Decide the label, select unknown, or exclude the item if policy allows.
6. Record the rationale without making claims about the speaker's inner state.
7. Update the guide if the case is likely to recur.
8. Recheck a sample of earlier annotations if the policy changed.

### 12.4 Useful quality measures

A project may track:
- per-label precision, recall, and F1;
- confusion matrices between emotion categories;
- inter-annotator agreement;
- agreement separately for delivery and emotion;
- boundary deviation;
- unknown / review rates;
- adjudication frequency;
- label distribution by language, task, or recording condition where appropriate and privacy-safe.

High agreement does not prove that an emotion label is objectively true. It indicates how consistently annotators applied the project's definitions.

## 13. Common annotation errors

| Error | Why it is a problem | Better practice |
|---|---|---|
| Equating loudness with anger | Volume has many possible causes | Label loud or shouted delivery separately |
| Equating laughter with happiness | Laughter does not establish inner emotion | Annotate laughter as an event |
| Treating a quiet voice as sadness | Quiet delivery is not a reliable emotion indicator | Use a delivery label if requested |
| Inferring confidence from accent | Introduces bias and stereotypes | Follow operational criteria |
| Calling every pause uncertainty | Pauses serve many functions | Use hesitation only when supported |
| Overusing sarcasm labels | Intended meaning can be ambiguous | Apply strict evidence criteria |
| Using neutral as a default for poor audio | Hides missing evidence | Use unknown or review |
| Applying one label to an entire long turn | Misses changes in delivery | Segment at policy-defined boundaries |
| Mixing delivery and emotion fields | Confuses observation with interpretation | Keep annotation layers separate |
| Diagnosing a speaker | Exceeds the annotation role | Describe only audible features |
| Treating annotator confidence as truth | Creates unjustified certainty | Document evidence and uncertainty |

## 14. Bias, ethics and responsible annotation

Paralinguistic labels can affect how people are represented by automated systems. Poorly designed taxonomies can encode stereotypes, overstate what audio reveals, or penalise speakers whose language variety or communication style differs from the annotator's expectations.

Professional safeguards:
- Use consented and authorised recordings.
- Apply the same definitions across speakers and groups.
- Do not treat accent, dialect, pitch range, or speech rate as evidence of character.
- Do not infer race, ethnicity, gender identity, age, disability, health, or personality from vocal delivery.
- Do not diagnose depression, anxiety, anger disorders, or other conditions.
- Do not infer intent or truthfulness from vocal cues.
- Use unknown when evidence is insufficient.
- Limit access to sensitive audio and follow retention rules.
- Escalate taxonomies that request unsupported or discriminatory judgements.
- Document limitations so downstream users do not overinterpret labels.

A dataset label is a task output, not a complete account of a human being.

## 15. Worked examples

### Example A — Same words, different delivery

Synthetic phrase: “I can do that.”

Recording A is spoken at an ordinary conversational pace and volume. Recording B is whispered. Recording C is shouted.

Possible delivery labels:
- A: neutral / ordinary conversational delivery, if the project uses that label;
- B: whispering;
- C: shouting.

Do not automatically label A as confident, B as afraid, or C as angry.

### Example B — Positive words, uncertain delivery

Synthetic phrase: “That sounds good.”

The speaker pauses and uses a rising, hesitant delivery. A delivery label such as hesitant may be supported if defined. Whether the emotion is uncertainty depends on the project criteria. The positive wording alone should not determine the label.

### Example C — Sarcasm ambiguity

Synthetic phrase: “Great job.”

The speaker uses a flat delivery. Without sufficient contextual or acoustic evidence, sarcasm should not be assumed. Apply the project's unknown or neutral rule.

### Example D — Delivery changes within an utterance

Synthetic phrase: “I thought it was fine, but I am really upset about the result.”

The first clause is calm; the second is delivered with a clearly different vocal expression. If the task uses segment-level labels, split the utterance at the point the defined delivery changes. Do not force one label across the entire sentence.

### Example E — No emotion label requested

Task instruction: “Annotate whether the speaker is whispering, shouting, or speaking normally.”

The correct output is a delivery annotation. Adding angry, sad, or happy would exceed the task scope.

## 16. Practical labs

These labs are included in the finished curriculum for later practice. Use synthetic or properly licensed, consented audio only.

### Lab 1 — Acoustic observation before interpretation

Listen to a set of synthetic utterances with different pitch movement, intensity, tempo, pauses, and voice quality.
1. Record only observable acoustic features.
2. Avoid emotion labels in the first pass.
3. Compare observations across clips.
4. Identify where recording quality may affect perception.

**Deliverable:** An acoustic observation sheet.

### Lab 2 — Delivery versus emotion

Annotate a set of clips using two separate layers:
- vocal delivery;
- emotion, only where explicitly requested.

Include examples where a delivery feature is clear but emotion is ambiguous.

**Deliverable:** A two-layer annotation table with uncertainty notes.

### Lab 3 — Neutral, unknown and non-neutral

Review synthetic clips that are clearly neutral, ambiguous, noisy, clipped, or strongly expressive.
1. Apply the project definitions.
2. Distinguish neutral from unknown.
3. Explain why a noisy clip should not automatically receive a neutral label.
4. Record confidence using the supplied scale.

**Deliverable:** A labelled set and short rationale for each decision.

### Lab 4 — Segment-level boundaries

Use a synthetic utterance in which delivery changes partway through.
1. Identify the change point.
2. Create segments using the required timestamp tolerance.
3. Assign labels only to the applicable spans.
4. Check whether labels overlap with other annotation layers.

**Deliverable:** Time-aligned segment annotations.

### Lab 5 — Taxonomy and guideline design

Create a small operational taxonomy with:
- at least four delivery labels;
- a neutral label;
- an unknown label;
- a limited set of emotion labels, if the task requires them.

For every label, include a definition, inclusion criteria, exclusion criteria, positive example, negative example, and uncertainty rule.

**Deliverable:** A short annotation guideline.

### Lab 6 — Adjudication and bias review

Two annotators disagree about whether a phrase is frustrated, angry, or simply loud.
1. Separate the acoustic observations from the emotion interpretation.
2. Identify the exact policy definition that applies.
3. Decide whether evidence supports a label or unknown.
4. Check whether any stereotype or unsupported inference influenced the decision.
5. Write a reusable adjudication note.

**Deliverable:** An adjudication record and bias-review checklist.

## 17. Knowledge check

Answer each question before reviewing the answer key.

1. What does paralinguistic annotation describe?
2. What is the difference between a delivery label and an emotion label?
3. Why does loud speech not automatically mean anger?
4. What is the difference between neutral and unknown?
5. Why can sarcasm be difficult to annotate?
6. Should a speaker's accent determine an emotion label?
7. What should an annotator do when delivery is clear but emotion is ambiguous?
8. Why should long utterances sometimes be divided into smaller segments?
9. Does high inter-annotator agreement prove that an emotion label is objectively true?
10. Name three safeguards for responsible paralinguistic annotation.

### Answer key

1. It describes vocal features and delivery that accompany spoken words, such as pitch, intensity, tempo, rhythm, pauses, and voice quality.
2. Delivery describes how speech sounds; emotion is an interpretation made according to a project-defined taxonomy.
3. Loudness may result from distance, environment, recording settings, habit, or emphasis; it does not establish anger.
4. Neutral means the evidence supports the neutral category; unknown means evidence is insufficient or ambiguous.
5. Literal wording and vocal cues may not reliably reveal intended meaning, especially without context.
6. No. Accent is not a valid shortcut for emotion and should not be used to stereotype speakers.
7. Annotate the delivery and use unknown or the project's uncertainty mechanism for emotion.
8. Because delivery or expression may change during the utterance, and one broad label can hide that variation.
9. No. It measures consistency in applying the project definitions, not objective access to internal emotional states.
10. Examples: use operational definitions, avoid unsupported psychological or demographic inferences, use unknown when needed, protect consented audio, and review for bias.

## 18. Completion checklist

- [ ] I can explain paralinguistic annotation.
- [ ] I can identify pitch, intensity, tempo, rhythm, pauses, and voice quality.
- [ ] I can distinguish delivery labels from emotion labels.
- [ ] I understand that emotion taxonomies are project-specific.
- [ ] I can distinguish neutral from unknown.
- [ ] I can handle sarcasm and ambiguous examples cautiously.
- [ ] I can apply labels at the correct time granularity.
- [ ] I can represent delivery and emotion as separate data layers.
- [ ] I can review annotations for consistency and bias.
- [ ] I avoid unsupported claims about a speaker's health, identity, personality, intent, or internal state.

## 19. Completion criteria

A learner completing this lesson should be able to produce a small paralinguistic annotation set that:
- follows a documented task brief and label taxonomy;
- distinguishes observable vocal delivery from emotion interpretation;
- uses neutral and unknown appropriately;
- marks accurate segment boundaries;
- records uncertainty where necessary;
- passes structural validation;
- includes a concise rationale for ambiguous cases;
- avoids unsupported psychological, medical, demographic, and identity claims.

The learner should be able to explain what the recording supports, what the annotation policy permits, and what remains unknown.

## 20. Further reading and reference areas

Consult current, authoritative material on:
- phonetics and prosody;
- acoustic analysis of speech;
- speech emotion recognition and its known limitations;
- paralinguistic speech annotation guidelines;
- inter-annotator agreement and annotation quality;
- responsible AI, dataset documentation, privacy, and consent.

When using a research paper, toolkit, or benchmark, verify its task definition and label taxonomy. A label set developed for one language, population, or research purpose should not automatically be treated as universal.

---

**End of Module 05 · Lesson 06**

**Next lesson:** Module 05 · Lesson 07 — Audio Classification and Environmental Sound Annotation.
