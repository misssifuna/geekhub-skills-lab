# Module 05 · Lesson 05: Speech Disfluencies, Non-Speech Vocalisations and Events

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 05 — Audio and Speech Annotation  
**Lesson:** 05  
**Estimated study time:** 180–240 minutes  
**Prerequisites:** Module 05, Lessons 01–04  
**Practice data:** Synthetic examples and properly licensed, consented audio only

## 1. Lesson purpose

Human speech is rarely a perfectly edited stream of words. Speakers pause, repeat themselves, restart sentences, hesitate, stretch sounds, laugh, cough, gasp, cry, hum, or make other vocal sounds. Recordings may also contain silence, clipping, background noise, and overlapping voices.

These events can carry important information. A speech-recognition system may need to learn how people actually speak. A conversational model may need to distinguish a spoken filler from a meaningful word. A speech analytics project may need to detect laughter or coughing. A carefully prepared transcript may preserve disfluencies instead of silently editing them away.

This lesson develops a disciplined method for identifying, classifying, segmenting, and representing speech disfluencies and non-speech vocal events. The central rule is simple:

**Annotate what the audio supports, not what you think the speaker intended.**

The goal is not to diagnose a speaker, infer an emotion from one sound, or make a transcript appear polished. The goal is to create consistent, evidence-based labels that another annotator or model can interpret.

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Explain the difference between fluent speech, speech disfluencies, non-speech vocalisations, and environmental sounds.
2. Identify fillers, repetitions, false starts, prolongations, stutters, and self-corrections.
3. Distinguish lexical interjections from non-lexical vocal events using a project policy.
4. Annotate laughter, coughing, crying, sighing, gasping, throat clearing, humming, and other audible vocal events.
5. Separate a vocal event from an environmental sound when the source is uncertain.
6. Apply event labels consistently without inferring a medical condition, personality, intent, or sensitive trait.
7. Represent events with timestamps, speaker labels, text spans, event types, and confidence or review flags.
8. Handle overlapping speech and vocal events without forcing them into an inaccurate sequence.
9. Identify common annotation errors and perform a structured quality review.
10. Explain how event annotation supports speech recognition, conversational AI, accessibility, and audio understanding.

## 3. The annotation landscape

Audio annotation projects may ask for several distinct outputs:

| Task | Main question | Example output |
|---|---|---|
| Verbatim transcription | What words were spoken? | “I, um, I think so.” |
| Disfluency annotation | Where did speech become hesitant or interrupted? | filler, repetition, false start |
| Vocal-event annotation | What audible vocal event occurred? | laughter, cough, sigh |
| Speaker diarization | Which anonymous speaker produced the event? | speaker_1 |
| Time alignment | When did the event begin and end? | start and end timestamps |
| Environmental sound annotation | What non-vocal sound is audible? | door slam, siren, traffic |

These tasks may be combined, but they are not interchangeable. A laugh is not a spoken word. A filler is usually part of speech, even when it has little lexical meaning. A cough is a vocal event, but it is not necessarily evidence of illness.

### 3.1 Three useful top-level categories

**A. Speech disfluencies**  
Features that interrupt, repeat, delay, or alter the flow of spoken language.

Examples:
- “um”, “uh”, and other hesitation fillers
- repeated words or syllables
- abandoned sentence beginnings
- sound prolongations
- stutter-like repetitions
- self-corrections and restarts

**B. Non-speech vocalisations**  
Audible vocal activity that is not ordinary lexical speech.

Examples:
- laughter and chuckling
- coughing and throat clearing
- sighing and gasping
- crying and sobbing
- humming
- screaming or groaning
- yawning, when clearly audible

**C. Non-vocal acoustic events**  
Sounds in the recording that are not produced by a person's vocal tract.

Examples:
- a door closing
- a phone notification
- a vehicle horn
- footsteps
- wind or microphone handling noise

A project may include all three categories. Keep their labels distinct.

## 4. Speech disfluencies in detail

Disfluency is a broad term for features that interrupt the smooth delivery of speech. It does not automatically mean that a speaker is confused, unprepared, or unable to communicate.

### 4.1 Fillers and hesitation markers

Fillers are short sounds or expressions used while a speaker plans, holds the floor, or hesitates.

Examples:
- “um”
- “uh”
- “erm”
- “mm” or “hmm”
- “you know”
- “I mean”

The last two examples can be meaningful discourse expressions rather than mere fillers. Context and the project's annotation policy matter.

**Example**

Audio: “We should, um, review the figures.”

Possible annotations:

| Text | Label |
|---|---|
| We should | speech |
| um | filler |
| review the figures | speech |

Do not delete a filler from a strict-verbatim transcript. A clean-verbatim project may remove selected fillers, but only when its written policy permits that transformation.

### 4.2 Repetitions

A speaker may repeat a sound, syllable, word, or phrase.

Examples:
- “I-I-I agree.”
- “We need, we need another day.”
- “The report is, is ready.”

A repetition is not automatically an error. Preserve the audible sequence in verbatim transcription.

Possible labels:
- repeated_sound
- repeated_word
- repeated_phrase

Use the label granularity specified by the project. Do not invent a detailed subtype if the schema only supports a general repetition label.

### 4.3 False starts and abandoned fragments

A false start occurs when a speaker begins a word or phrase and abandons it before completing the intended expression.

Example:

Audio: “We need to con— we need to confirm the booking.”

Possible representation:
- fragment: “con”
- event label: false_start
- completed speech: “we need to confirm the booking”

The fragment should be transcribed only to the extent that the project policy requires and the audio supports. Do not complete the fragment based on what seems likely.

### 4.4 Prolongations

A speaker may stretch a sound or syllable.

Examples:
- “Soooo, let's begin.”
- “I reaaally like it.”

A prolongation can be annotated as a disfluency when it is clearly relevant to the task. Ordinary expressive emphasis may not count as a disfluency under every policy. Do not label every long vowel as a stutter.

### 4.5 Stutter-like events

Speech may include repeated or blocked sounds, such as:
- “b-b-book”
- “I w-w-want to go”
- an audible interruption before a word can be completed

Annotators should describe the audible pattern using the project's permitted labels. They must not diagnose stuttering or assign a clinical label to a speaker.

Use neutral event descriptions such as repeated_sound or speech_block when supported by the schema. If the audio does not clearly establish the event, mark it for review rather than making a diagnosis.

### 4.6 Self-corrections and restarts

A speaker may replace an earlier word or phrase.

Example:

Audio: “Send it on Tuesday—sorry, Thursday.”

The transcript should preserve the correction in a verbatim task. The event may be labelled self_correction or restart if the schema includes that category.

A self-correction is different from an annotator correcting a speaker's grammar. Never silently rewrite the speaker's words.

## 5. Non-speech vocalisations

A non-speech vocalisation is an audible event produced by a person's voice or vocal system that is not ordinary lexical speech.

### 5.1 Common vocal-event labels

| Event | What to listen for | Annotation caution |
|---|---|---|
| laughter | chuckling, giggling, laughing bursts | Do not infer happiness |
| cough | one or more cough sounds | Do not infer illness |
| throat clearing | deliberate or audible clearing sound | Distinguish from a cough if policy requires |
| sigh | audible breath release, often voiced or expressive | Do not automatically label frustration |
| gasp | sudden intake of breath | Do not infer surprise |
| crying | sobbing, weeping, audible crying | Do not infer the cause |
| sob | interrupted crying breath or vocal burst | Use project-specific granularity |
| scream | loud, sustained vocal outburst | Do not infer danger without evidence |
| groan | low, sustained vocal sound | Do not infer pain |
| hum | voiced closed-mouth sound | Distinguish from a lexical “hmm” |
| yawn | audible yawning vocal/breath event | Include only if clearly audible |

A dataset may combine some labels. For example, it may use one label for laugh and chuckle, or one label for cough and throat clearing. Follow the project schema rather than creating your own taxonomy.

### 5.2 Lexical interjections versus vocalisations

Some short sounds can be interpreted in more than one way.

Consider:
- “Hmm, I agree.”
- a low non-lexical hum
- “Ah, now I understand.”
- a gasp that resembles “ah”

A lexical interjection functions as part of the spoken message. A non-speech vocalisation is an audible vocal event that is not being used as a word or conventional spoken expression.

Use context, acoustic evidence, and the project policy together. If the distinction remains unclear, use an uncertainty or review label where available.

### 5.3 Laughter during speech

A speaker may laugh while speaking. There are several possible annotation policies:
- preserve the spoken words and add a laughter event over the same time interval;
- mark the affected words with a laughing-while-speaking attribute;
- use a combined label if the schema explicitly defines one.

Do not force the annotation into a single label if the project supports overlapping events. Do not assume that laughter means the speaker is happy or that the statement is a joke.

### 5.4 Crying and speech

Speech may occur while a speaker is crying. The words and the vocal event can be represented separately when the schema allows it.

Example:
- transcript: “I'm fine.”
- vocal event: crying
- optional delivery attribute: crying_voice

The event label describes audible evidence. It does not establish why the person is crying.

## 6. Distinguishing vocal events from environmental sounds

A recording can contain many sounds. A chair squeak, dog bark, door slam, and human cough should not receive the same category.

Ask:
1. Is the sound clearly produced by a human voice or vocal system?
2. Is it ordinary speech, a non-speech vocalisation, or a non-vocal sound?
3. Can the source be identified from the audio with reasonable confidence?
4. Does the project include this event type?

Examples:

| Audible event | Likely category |
|---|---|
| Human cough | non-speech vocalisation |
| Dog bark | animal vocalisation, if included by policy |
| Door slam | environmental sound |
| Phone alert | electronic sound |
| Human laughter | non-speech vocalisation |
| Microphone pop | recording artefact |
| Unclear short burst | unknown or review, not a guessed label |

If the project only covers human speech, do not add animal or environmental labels unless the schema requests them.

## 7. Event boundaries and timestamps

Event annotation is more useful when its timing is accurate. Use the time-alignment principles from Lesson 03.

A typical event record includes:
- start time
- end time
- event type
- optional text or description
- speaker ID, when known
- optional confidence or review status

Example:

| start | end | event |
|---:|---:|---|
| 1.20 | 1.48 | filler |
| 3.10 | 3.62 | laughter |
| 5.40 | 5.78 | cough |

### 7.1 Boundary principles

- Start at the first audible evidence of the event.
- End at the last audible evidence of the event.
- Do not include unrelated silence unless the schema explicitly represents pauses.
- Keep separate events separate when a meaningful gap exists.
- Merge short continuous bursts only when the project policy says they form one event.
- Allow overlap when two events genuinely occur at the same time.
- Do not extend an event to make timestamps look neat.

### 7.2 One event or multiple events?

A sequence of three coughs may be annotated as:
- three separate cough events, or
- one cough_sequence event

Either can be valid if the project policy defines it. Consistency matters more than personal preference.

The same applies to laughter bursts, repeated fillers, and continuous crying. Establish a rule before annotating a dataset.

## 8. Speaker attribution and uncertainty

When diarization is included, assign an event to a speaker only when the audio supports the attribution.

Use the existing anonymous speaker IDs from the recording, such as speaker_1 and speaker_2. Do not attempt to identify a real-world person from their voice.

For an event that cannot be attributed confidently:
- use null or unknown for speaker_id if the schema permits;
- set a review flag when appropriate;
- record a concise uncertainty note if the workflow supports it.

Do not infer speaker identity from gender, age, ethnicity, accent, or assumed social role. Do not create demographic descriptions unless the project has a legitimate, explicit, safe, and consented requirement; even then, follow its narrowly defined policy.

## 9. Annotation policy and label design

Before annotating, read the task instructions and resolve the following questions:

1. Are fillers preserved in the transcript?
2. Are repetitions transcribed exactly?
3. Are false starts represented as partial words, tags, or both?
4. Which non-speech vocalisations are in scope?
5. Are animal vocalisations included?
6. Are events represented as independent segments or word-level attributes?
7. Can event timestamps overlap speech timestamps?
8. How are uncertain events represented?
9. Are repeated coughs or laughter bursts merged?
10. Is a speaker ID required for every event?

### 9.1 Example label taxonomy

A project may define a taxonomy like this:

| Parent category | Example child labels |
|---|---|
| disfluency | filler, repetition, false_start, prolongation, self_correction |
| vocalisation | laughter, cough, throat_clear, sigh, gasp, crying, sob, hum, scream, groan, yawn |
| speech delivery | laughing_while_speaking, crying_while_speaking |
| acoustic event | silence, clipping, unknown_event |

This is an illustrative taxonomy, not a universal standard. A project should document definitions, positive examples, exclusions, and boundary rules for each label.

### 9.2 Label definitions should be operational

A useful label definition tells annotators:
- what qualifies;
- what does not qualify;
- how to mark the boundaries;
- whether the event can overlap another event;
- how to represent uncertainty;
- at least one positive and one negative example.

Avoid vague definitions such as “sounds emotional” or “unusual voice”. They encourage subjective and inconsistent annotation.

## 10. Structured annotation formats

The following JSON is illustrative. Actual production schemas must be agreed and validated before use.

### 10.1 Event-based JSON

```json
{
  "recording_id": "synthetic_audio_005",
  "events": [
    {
      "event_id": "e001",
      "start": 1.20,
      "end": 1.48,
      "speaker_id": "speaker_1",
      "category": "disfluency",
      "label": "filler",
      "text": "um",
      "confidence": 0.98
    },
    {
      "event_id": "e002",
      "start": 3.10,
      "end": 3.62,
      "speaker_id": "speaker_1",
      "category": "vocalisation",
      "label": "laughter",
      "text": null,
      "confidence": 0.94
    },
    {
      "event_id": "e003",
      "start": 5.40,
      "end": 5.78,
      "speaker_id": "speaker_2",
      "category": "vocalisation",
      "label": "cough",
      "text": null,
      "confidence": 0.91
    }
  ]
}
```

### 10.2 Speech and event layers

A multilayer schema can preserve words and events separately:

```json
{
  "recording_id": "synthetic_audio_006",
  "transcript": [
    {
      "start": 0.50,
      "end": 0.82,
      "text": "I",
      "speaker_id": "speaker_1"
    },
    {
      "start": 0.83,
      "end": 1.12,
      "text": "um",
      "speaker_id": "speaker_1",
      "tags": ["filler"]
    },
    {
      "start": 1.13,
      "end": 1.80,
      "text": "agree",
      "speaker_id": "speaker_1"
    }
  ],
  "vocal_events": [
    {
      "start": 1.90,
      "end": 2.35,
      "label": "laughter",
      "speaker_id": "speaker_1"
    }
  ]
}
```

This structure separates lexical content from vocal events. It also allows downstream systems to use the layers independently.

### 10.3 Validation rules

A validator should check at least:

- Every event has a valid ID or stable array position.
- Start and end values are numeric.
- Start is non-negative.
- End is greater than start.
- Event end does not exceed recording duration.
- Category and label belong to the approved taxonomy.
- Speaker IDs exist in the recording's speaker inventory, or use an allowed unknown value.
- Required text fields are present for speech events.
- Non-speech events do not receive invented words.
- Overlaps follow the project's policy rather than being rejected automatically.
- Confidence values, if used, fall within the declared range.
- Uncertainty and review flags use approved values.

A structurally valid record can still be semantically wrong. Human review remains essential.

## 11. Common annotation errors

| Error | Why it matters | Better practice |
|---|---|---|
| Removing every filler | Destroys evidence in verbatim tasks | Follow the transcription mode |
| Treating every “hmm” as a filler | Ignores context and function | Apply lexical/non-lexical policy |
| Calling laughter happiness | Infers an emotion from a sound | Label the audible laughter |
| Calling a cough illness | Makes an unsupported health inference | Label cough only |
| Diagnosing a stutter | Exceeds the annotation task | Use neutral acoustic labels |
| Guessing the speaker | Creates false attribution | Use unknown or review |
| Merging separate events inconsistently | Reduces dataset consistency | Apply one boundary rule |
| Forcing overlapping events into sequence | Misrepresents the audio | Preserve overlap when supported |
| Labelling a door slam as a vocalisation | Confuses sound categories | Separate vocal and environmental events |
| Completing an unclear fragment | Invents speech | Preserve only audible evidence |
| Using vague labels | Makes training targets unreliable | Use operational definitions |

## 12. Quality assurance and adjudication

Quality assurance should assess both detection and representation.

### 12.1 Event detection review

Ask:
- Were all in-scope events captured?
- Were any events invented?
- Were disfluencies distinguished from ordinary fluent speech?
- Were non-speech vocalisations distinguished from environmental sounds?
- Were lexical interjections handled according to policy?

### 12.2 Boundary review

Ask:
- Do start and end times match the audible event?
- Are short pauses included or excluded consistently?
- Are continuous events merged according to policy?
- Are overlapping events represented correctly?

### 12.3 Label review

Ask:
- Does the label match the audio?
- Is the label defined in the taxonomy?
- Was an emotion, diagnosis, identity, or intention inferred without evidence?
- Are speaker attribution and uncertainty handled correctly?

### 12.4 Adjudication

When annotators disagree:
1. Compare the relevant audio segment and timestamps.
2. Identify the exact policy question.
3. Review the taxonomy definition and examples.
4. Decide whether the disagreement is about event detection, event type, boundary, or speaker attribution.
5. Record the resolution in the decision log.
6. Update guidance when the same ambiguity is likely to recur.

Do not resolve disagreements by choosing whichever annotator sounds more confident. Resolve them with evidence and a documented rule.

### 12.5 Useful quality measures

Projects may track:
- event precision: proportion of predicted events that are correct;
- event recall: proportion of in-scope events that were found;
- event F1: balance between precision and recall;
- label accuracy: correctness of event categories;
- boundary deviation: difference between annotated and reference start/end times;
- speaker-attribution accuracy: correctness of event-to-speaker assignment;
- adjudication rate: proportion of items requiring review.

A high event F1 score does not guarantee correct timestamps or labels. Review each dimension separately.

## 13. Ethical, privacy, and professional considerations

Audio can contain sensitive information, including names, private conversations, distress, and health-related sounds. Apply data minimisation and the project's privacy requirements.

- Work only with audio you are authorised to access.
- Follow consent, retention, and access-control requirements.
- Do not copy recordings into personal storage or public tools.
- Do not identify a speaker or search for their identity.
- Do not infer medical conditions from coughs, breathing, crying, or speech patterns.
- Do not infer emotional state, intent, or personality from one vocal event.
- Use neutral labels and document uncertainty.
- Escalate content that falls outside the project's scope or safety policy.
- Use synthetic or properly licensed, consented audio for practice.

An annotation is a structured description of evidence, not a judgement about the person who produced it.

## 14. End-to-end annotation workflow

1. Read the project brief and transcription mode.
2. Review the event taxonomy and examples.
3. Listen to the complete recording once for context.
4. Identify speech regions and existing speaker turns.
5. Transcribe speech according to the required verbatim policy.
6. Mark disfluencies without silently editing them.
7. Identify non-speech vocalisations.
8. Separate vocal events from environmental sounds.
9. Add timestamps using the project's boundary policy.
10. Attribute events to speakers only when supported.
11. Mark uncertain cases for review.
12. Validate the structured output.
13. Perform a listening-based quality review.
14. Submit the annotation and record unresolved issues.

## 15. Worked examples

### Example A: Filler and repetition

Synthetic audio:

“I, um, I think we—we should leave.”

Possible annotation:

| Text | Label |
|---|---|
| I | speech |
| um | filler |
| I think | speech |
| we—we | repetition |
| should leave | speech |

The exact token and segment structure depends on the project schema. Preserve both instances of “we” in a strict-verbatim task.

### Example B: False start and correction

Synthetic audio:

“Let's meet on Mon—Monday morning.”

Possible annotation:
- “Let's meet on” — speech
- “Mon” — false_start or partial fragment
- “Monday morning” — speech

Do not replace the entire utterance with a polished sentence that hides the restart.

### Example C: Speech followed by laughter

Synthetic audio:

“That was not part of the plan.” [laughter]

Possible annotation:
- speech transcript: “That was not part of the plan.”
- separate event: laughter
- speaker: attributed only if clear

Do not add an emotion label unless the task explicitly asks for a separate, evidence-based emotion annotation.

### Example D: Unclear vocal event

Synthetic audio: a brief, muffled burst between two sentences.

Possible annotation:
- category: unknown_event
- review_required: true
- note: “Brief vocal-like burst; event type unclear.”

Do not guess cough, gasp, or laugh merely to fill a required field. If the schema has no unknown label, follow the escalation procedure.

## 16. Practical labs

These labs are included in the finished curriculum for later practice. Use only synthetic or properly licensed, consented recordings.

### Lab 1 — Build a disfluency inventory

Given a short synthetic transcript containing fillers, repetitions, false starts, prolongations, and self-corrections:
1. Highlight each disfluency.
2. Assign the most specific label supported by the taxonomy.
3. Preserve the original spoken sequence.
4. Explain any ambiguous case.

**Deliverable:** A labelled transcript and a short decision log.

### Lab 2 — Classify vocal events

Review a set of synthetic audio clips containing laughter, coughing, sighing, gasping, humming, crying, and throat clearing.
1. Identify each event.
2. Assign the approved category and label.
3. Mark uncertain cases.
4. Explain why no medical or emotional inference is justified.

**Deliverable:** An event inventory with evidence notes.

### Lab 3 — Separate vocal and environmental sounds

Annotate a synthetic recording containing human speech, a cough, a phone alert, a door closing, and footsteps.
1. Classify each sound.
2. Keep vocal and non-vocal categories separate.
3. Exclude sounds outside the project scope.
4. Record uncertain source attribution.

**Deliverable:** A sound-event table.

### Lab 4 — Annotate timestamps and overlap

Use a synthetic timeline with speech, laughter, and a second speaker interrupting.
1. Mark start and end times.
2. Represent overlapping events where appropriate.
3. Apply a consistent rule to repeated bursts.
4. Validate all boundaries against the recording duration.

**Deliverable:** Event JSON and a boundary review checklist.

### Lab 5 — Create and validate an event schema

Design a JSON schema or validation specification for:
- event ID;
- start and end;
- category and label;
- speaker ID;
- optional text;
- confidence;
- review status.

Test it with valid and invalid examples. Include at least five validation failures and explain how each should be handled.

**Deliverable:** Schema, sample records, and validation report.

### Lab 6 — Adjudication exercise

Two annotators disagree about whether a short “mm” is a filler, an interjection, or a hum.
1. Identify the evidence needed to resolve the disagreement.
2. Consult the project policy.
3. Choose a label or mark the event uncertain.
4. Write a reusable clarification for the annotation guide.

**Deliverable:** An adjudication record and updated policy example.

## 17. Knowledge check

Answer each question before reviewing the answer key.

1. What is the difference between a speech disfluency and a non-speech vocalisation?
2. Why should fillers be preserved in strict-verbatim transcription?
3. What is a false start?
4. Does laughter prove that a speaker is happy?
5. Why should an annotator avoid diagnosing a stutter?
6. How should an unclear vocal event be represented?
7. Can laughter and speech overlap in an annotation?
8. What is the difference between a cough and a door slam in event taxonomy?
9. Why is consistent event merging important?
10. Name two quality measures that evaluate different aspects of event annotation.

### Answer key

1. A disfluency affects the flow or delivery of speech; a non-speech vocalisation is vocal activity that is not ordinary lexical speech.
2. Because strict-verbatim transcription records what was spoken, including hesitation markers.
3. A begun word or phrase that the speaker abandons before completing it.
4. No. Laughter is audible evidence of laughter, not proof of a particular emotion.
5. Diagnosis is outside the annotator's role; use neutral labels for the audible pattern.
6. Use an approved unknown or review label and document uncertainty according to policy.
7. Yes, when both occur simultaneously and the schema supports overlapping layers or intervals.
8. A cough is a vocal event; a door slam is an environmental sound.
9. Inconsistent merging changes event counts and boundaries, reducing comparability across annotators and recordings.
10. Examples include event precision/recall/F1, label accuracy, boundary deviation, and speaker-attribution accuracy.

## 18. Completion checklist

- [ ] I can distinguish speech disfluencies from non-speech vocalisations.
- [ ] I can identify fillers, repetitions, false starts, prolongations, and self-corrections.
- [ ] I can recognise common non-speech vocal events.
- [ ] I can distinguish vocal events from environmental sounds.
- [ ] I can apply a documented label taxonomy.
- [ ] I can preserve overlap and event boundaries accurately.
- [ ] I can use anonymous speaker labels and mark uncertainty.
- [ ] I can validate event-based JSON records.
- [ ] I can review event detection, labels, timestamps, and attribution separately.
- [ ] I can avoid unsupported emotional, medical, identity, or intent inferences.

## 19. Completion criteria

A learner completing this lesson should be able to produce a small, policy-compliant annotation containing:
- a verbatim transcript with disfluencies preserved as required;
- correctly labelled non-speech vocal events;
- accurate event boundaries;
- speaker attribution only where supported;
- valid structured output;
- an uncertainty and adjudication record for ambiguous cases.

The learner should also be able to explain why each label is supported by the recording and the project policy.

## 20. Further reading and reference areas

Consult current official documentation and project-specific guidance on:
- speech transcription conventions and verbatim policy;
- audio event detection and sound-event taxonomies;
- diarization and time-aligned annotation formats;
- JSON Schema and structured-data validation;
- dataset documentation, consent, privacy, and responsible data handling.

When using an external standard or tool, verify its current version and ensure that its label definitions match the project's requirements.

---

**End of Module 05 · Lesson 05**

**Next lesson:** Module 05 · Lesson 06 — Emotion, Tone and Paralinguistic Annotation.
