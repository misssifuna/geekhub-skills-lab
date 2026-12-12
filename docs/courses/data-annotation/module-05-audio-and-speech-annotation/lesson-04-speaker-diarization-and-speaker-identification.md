# Module 05 · Lesson 04: Speaker Diarization and Speaker Identification

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 05 — Audio and Speech Annotation  
**Lesson:** 04  
**Estimated study time:** 180–240 minutes  
**Prerequisites:** Module 05, Lessons 01–02; Lesson 03 on time alignment and segmentation is recommended  
**Practice data:** Synthetic examples and properly licensed, consented audio only

## 1. Lesson purpose

A conversation can contain several voices. To understand who said what and when, an audio dataset may need speaker diarization: the task of dividing a recording into speaker turns and assigning consistent, usually anonymous, speaker labels.

Diarization is often described as answering **“who spoke when?”** It does not ordinarily answer “what is this person's real name?” That distinction is essential. Speaker labels such as speaker_1 and speaker_2 are annotation references, not verified identities.

This lesson explains speaker turns, anonymous labels, speaker changes, overlap, uncertain attribution, voice characteristics, cross-recording consistency, annotation schemas and quality assurance. It also distinguishes diarization from speaker identification and explains why identifying a real person from their voice requires a separate, carefully governed process.

The examples are synthetic. They do not describe real people or real recordings.

**Core principle:** distinguish voices only to the extent supported by the recording and project scope. Do not turn an annotation task into an identity investigation.

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Define speaker diarization and distinguish it from speaker identification.
2. Identify speaker turns, speaker changes, interruptions and overlapping speech.
3. Assign and maintain anonymous speaker labels consistently.
4. Use permitted audible evidence to distinguish voices without inferring identity.
5. Represent uncertain, unknown and overlapping speaker attribution.
6. Explain within-recording and cross-recording speaker-label policies.
7. Design a diarization annotation schema.
8. Identify common diarization errors and apply quality controls.
9. Explain diarization evaluation concepts and their limitations.
10. Apply privacy, consent and data-minimisation principles to voice data.

## 3. What is speaker diarization?

Speaker diarization is the process of determining which speaker is active at which points in an audio recording. In a simple two-person conversation, the output might identify one interval as speaker_1, the next as speaker_2, and a later interval as speaker_1 again.

A diarization system or annotator generally needs to determine:
- Where speech regions begin and end.
- Where one speaker's turn ends and another begins.
- Which segments belong to the same distinguishable voice within the permitted scope.
- Where speakers overlap.
- Where attribution is uncertain or cannot be made reliably.

Diarization is useful in:
- Meeting and interview transcription.
- Call-centre analytics.
- Podcast and broadcast transcription.
- Oral-history and research archives.
- Speech datasets for machine-learning systems.
- Captioning and accessibility workflows.

Diarization may be performed manually, with software assistance, or through automated speaker diarization models followed by human review.

## 4. Diarization is not speaker identification

These terms must not be used interchangeably.

### 4.1 Diarization

Diarization assigns anonymous labels to distinguish voices in a defined recording or project.

Example:
- speaker_1: “Good morning. Shall we begin?”
- speaker_2: “Yes, I have the report.”

The annotator does not need to know either person's name. The labels simply distinguish the two voices.

### 4.2 Speaker identification

Speaker identification attempts to determine whether a voice belongs to a particular known person, or to match a voice against an identity reference. It can involve voice biometrics and sensitive personal data.

It is a different task with different legal, ethical and security implications. Do not identify a speaker by searching the internet, comparing personal recordings or guessing from conversational context. Only conduct identity-related work when it is explicitly authorised, lawful, necessary, consented where required and governed by suitable safeguards.

### 4.3 Speaker verification

Speaker verification is a related but distinct task: it evaluates whether a voice sample matches a claimed identity. It is not ordinary diarization and should not be introduced into a diarization workflow without explicit authorisation and appropriate governance.

### 4.4 Comparison

| Task | Main question | Typical output |
|---|---|---|
| Diarization | Which anonymous voice spoke when? | speaker_1, speaker_2 and time segments |
| Identification | Which known person is speaking? | Identity match, if authorised |
| Verification | Does this voice match a claimed identity? | Match/non-match decision with controls |
| Transcription | What words were spoken? | Written words |
| Segmentation | Where are the relevant time boundaries? | Start and end times |

A project may combine transcription, segmentation and diarization, but each layer should have a clearly defined purpose.

## 5. Speaker turns and speaker changes

A **speaker turn** is a continuous contribution from one speaker. A turn can contain one word, a sentence or several sentences. It may also contain pauses.

A speaker change occurs when the active speaker changes. It may be obvious, as in a two-person conversation, or difficult to detect when:
- Speakers have similar voices.
- A speaker changes volume or speaking style.
- A recording has poor audio quality.
- One speaker interrupts another.
- Several people respond at once.
- A speaker gives a short backchannel such as “mm-hmm”.

Do not assume every pause indicates a speaker change. A speaker may pause and continue. Conversely, a speaker change can occur with no silence between turns.

### 5.1 Backchannels

Backchannels are short listener responses such as “mm-hmm”, “right”, “yeah” or “I see”. They may indicate acknowledgement without taking over the main conversational floor.

Whether they receive separate speaker segments depends on the project. If the task includes every audible speech contribution, annotate them according to the same speaker rules. Do not omit them simply because they are short.

## 6. Assigning anonymous speaker labels

A common convention is to assign labels in order of first confident occurrence:

- First distinct voice: speaker_1
- Next distinct voice: speaker_2
- Next distinct voice: speaker_3

The project must specify the rule. Some datasets assign labels per recording; others maintain speaker references across a collection when the project is authorised and designed for that purpose.

### 6.1 First-occurrence policy

A simple policy:
1. Start at the beginning of the recording.
2. Assign speaker_1 to the first distinguishable speaker.
3. Assign speaker_2 to the next new distinguishable speaker.
4. Reuse an existing label when the same voice returns confidently.
5. Do not renumber labels because a speaker talks more often.
6. Use the approved unknown or uncertain value when attribution is not reliable.

### 6.2 Labels are not identities

Labels such as speaker_1 are arbitrary identifiers. They do not imply:
- A person's name.
- Their gender or age.
- Their job or relationship to another speaker.
- Their ethnicity, nationality or location.
- Their role in an event.

If a project requires contextual role labels, such as interviewer and interviewee, these should be provided by authorised project metadata or clearly defined task evidence—not inferred from stereotypes or voice alone.

### 6.3 Stable labels within a recording

If speaker_1 appears at the beginning and again near the end, the same label should be reused if the voice is confidently the same. Creating a new label every time a speaker resumes would fragment the speaker record and make the dataset less useful.

If the evidence is ambiguous, do not force a match. Use the project's uncertain attribution convention and escalate where appropriate.

## 7. Audible evidence for distinguishing voices

Annotators may use permitted acoustic characteristics to distinguish voices within the recording. Relevant cues can include:
- Pitch range and habitual intonation.
- Timbre or voice quality.
- Rhythm and speaking rate.
- Pronunciation patterns.
- Resonance and vocal texture.
- Consistent speech habits that are audible in the sample.

No single cue proves that two segments belong to the same speaker. A person can change pitch, pace or loudness. Microphone distance, room acoustics, telephone channels and emotional delivery can also change how a voice sounds.

Use a combination of stable audible cues and the project's rules. Avoid overconfidence, especially with short interjections or heavily distorted audio.

### 7.1 What annotators must not infer

Do not infer or label sensitive personal traits from a voice unless the project has a specific, lawful, necessary and appropriately governed task. Ordinary diarization does not require annotators to classify a person's race, ethnicity, religion, health, sexual orientation, political beliefs or other sensitive attributes.

Even apparently simple categories such as age or gender can be uncertain and can introduce bias. If a project requests a voice-description field, use only approved, task-relevant, observable descriptions and explain uncertainty. Do not convert a perceived vocal quality into a claim about a person's identity.

## 8. Handling overlap and interruptions

**Overlap** occurs when two or more speakers produce audible speech at the same time.

Example:
- speaker_1: “I thought we should—”
- speaker_2: “Let's start with the first item.”

If the second speaker begins before the first has finished, the intervals may overlap. A valid diarization representation can contain concurrent segments.

Do not:
- Move one speaker's start time later merely to make turns sequential.
- Delete a quieter speaker because another voice is louder.
- Attribute all simultaneous speech to one speaker.
- Force an uncertain voice into an existing speaker label.

### 8.1 Interruption versus overlap

An interruption is a conversational event in which one speaker cuts into another's turn. It may or may not create acoustic overlap.

- **Sequential interruption:** speaker_1 stops, then speaker_2 begins immediately.
- **Overlapping interruption:** speaker_2 begins while speaker_1 is still speaking.

The diarization output should reflect the audio timing, not only the conversational interpretation.

### 8.2 Group speech

A crowd response, chorus or group utterance may not be separable into individual speakers. If the task includes group speech, define an approved label such as group_speech or multiple_speakers. Do not create individual speaker identities when the audio does not support them.

## 9. Unknown, uncertain and non-speech segments

A diarization project should define how to represent:
- Speech with no confidently attributable speaker.
- Very short speech that is insufficient to match a voice.
- Overlapping speech where one voice is masked.
- Distant background speech.
- Group speech.
- Non-speech vocalisations such as laughter or coughing.

Possible schema values might include:
- speaker_id: null
- speaker_id: "unknown"
- speaker_id: "multiple_speakers"

These are illustrative options, not universal standards. The project must choose one representation and validate it.

A laugh may be attributable to a known speaker if the evidence is strong and the task requires vocal-event attribution. If not, leave the speaker unknown. Do not assume that a laugh belongs to the person who spoke immediately before it.

## 10. Within-recording and cross-recording policies

A crucial project decision is the scope of speaker labels.

### 10.1 Recording-local labels

In a recording-local scheme, speaker_1 in file A is not assumed to be the same person as speaker_1 in file B. Each recording begins its own numbering sequence.

Advantages:
- Simple and privacy-preserving.
- Avoids accidental identity linking.
- Suitable for many transcription and diarization projects.

### 10.2 Dataset-level speaker references

Some authorised research datasets maintain a stable speaker reference across multiple recordings. This can support longitudinal or speaker-dependent research, but it also creates a greater privacy and linkage risk.

Such a project needs:
- A documented purpose and lawful basis.
- Appropriate consent and participant information.
- Restricted access to identity-linking information.
- A secure mapping process and retention policy.
- Clear separation between public annotation labels and any protected identity records.
- A process for withdrawal, deletion or correction where applicable.

Do not attempt cross-recording identity matching unless the project explicitly requires and authorises it.

## 11. Diarization annotation schema

A diarization dataset commonly stores time segments with speaker references. The following JSON is synthetic and illustrative:

```json
{
  "recording_id": "meeting_demo_001",
  "speaker_policy": "recording_local",
  "segments": [
    {
      "segment_id": "seg_001",
      "start": 0.80,
      "end": 2.35,
      "speaker_id": "speaker_1",
      "text": "Good morning. Shall we begin?",
      "event_type": "speech",
      "attribution": "confident"
    },
    {
      "segment_id": "seg_002",
      "start": 2.10,
      "end": 3.40,
      "speaker_id": "speaker_2",
      "text": "Yes, I have the report.",
      "event_type": "speech",
      "attribution": "confident"
    }
  ]
}
```

The overlapping intervals in this example are intentional: speaker_2 begins before speaker_1's segment ends.

### 11.1 Suggested fields

| Field | Purpose | Example |
|---|---|---|
| recording_id | Stable audio asset reference | meeting_demo_001 |
| segment_id | Unique segment identifier | seg_001 |
| start | Segment start in seconds | 0.80 |
| end | Segment end in seconds | 2.35 |
| speaker_id | Anonymous speaker label | speaker_1 |
| text | Transcript, if in scope | Good morning. |
| event_type | Speech, vocal event or other defined class | speech |
| attribution | Attribution confidence/status | confident |
| reviewer_status | Review state | pending |
| policy_version | Guideline version | 1.0 |

Keep transcription and diarization logically distinct even if they are stored in one record. This makes it possible to review word accuracy separately from speaker attribution.

## 12. Speaker descriptions: useful but limited

Some projects use a short speaker description to help annotators maintain consistency. For example, an approved description may refer to an audible quality such as “lower-pitched voice with a measured speaking pace”.

Descriptions should:
- Be brief and task-relevant.
- Use observable vocal characteristics only.
- Avoid identity claims and sensitive inferences.
- Avoid stereotypes and subjective judgements.
- Include uncertainty where necessary.
- Follow the project's approved vocabulary.

Do not describe a voice as “the manager”, “the mother”, “the local person” or by a real name unless that role or identity is explicitly provided through an authorised source and is within the task's scope.

A voice description is a consistency aid, not a biometric profile. Do not retain unnecessary voiceprints or derived identity representations.

## 13. Common diarization challenges

| Challenge | Why it is difficult | Recommended response |
|---|---|---|
| Similar-sounding voices | Distinct speakers may share vocal characteristics | Compare multiple stable cues; use uncertainty if needed |
| Very short utterances | Too little evidence to compare | Use unknown attribution if policy allows |
| Background speech | Low volume and masking | Mark only recoverable segments |
| Overlap | Multiple voices occur simultaneously | Preserve concurrent intervals |
| Speaker changes delivery | Pitch and pace can vary | Avoid relying on one feature |
| Recording-channel changes | A voice may sound different across devices | Consider channel and acoustic conditions |
| Group speech | Individual voices may not be separable | Use the approved group label |
| Long recordings | Labels can drift over time | Maintain a speaker reference sheet |
| Laughter and vocal events | Source may be ambiguous | Attribute only when supported |
| Similar names in transcript | Text can bias voice matching | Base diarization on audio evidence |

## 14. A disciplined diarization workflow

1. **Read the specification:** confirm whether the task is recording-local diarization or a broader authorised speaker-reference task.
2. **Inspect the asset:** note channels, quality issues, duration and any known recording limitations.
3. **Listen to the full recording:** understand the conversational structure before assigning labels.
4. **Mark speech regions:** identify where speech occurs using the project's segmentation rules.
5. **Establish speaker labels:** assign labels in first-occurrence order or according to the specified convention.
6. **Annotate turns:** assign each speech segment to a speaker where supported.
7. **Represent overlap:** preserve simultaneous speech and do not force artificial sequential boundaries.
8. **Handle uncertainty:** use unknown or uncertain values according to the schema.
9. **Review consistency:** compare recurring voices and check for accidental label changes.
10. **Validate and hand off:** verify schema, timing, label usage, policy version and quality notes.

For long recordings, a speaker reference sheet can help. It should contain anonymous labels and brief, approved audible descriptions—not personal identity details.

## 15. Quality assurance and adjudication

Diarization quality requires more than checking whether every segment has a speaker label. A complete review examines both timing and attribution.

### 15.1 Review dimensions

- **Completeness:** have all in-scope speech regions been annotated?
- **Speaker consistency:** does a recurring voice retain the same label within the defined scope?
- **False speaker changes:** has one speaker been split into multiple labels?
- **Speaker merging:** have two distinct voices been incorrectly assigned one label?
- **Timing:** do boundaries follow the project's rules?
- **Overlap:** have simultaneous segments been preserved?
- **Unknown attribution:** are uncertain segments handled consistently?
- **Policy compliance:** are labels anonymous and within the approved scope?
- **Schema validity:** are IDs, values and timestamps valid?

### 15.2 Adjudication

When annotators disagree:
1. Identify the exact disputed interval.
2. Review the relevant audio with enough surrounding context.
3. Compare each annotator's evidence against the written policy.
4. Determine whether a speaker match is supported.
5. Use the unknown or uncertain label if the evidence remains insufficient.
6. Record the decision and update the guideline if it reveals an ambiguous rule.

Adjudication should not reward confident guessing. A defensible unknown label is better than an unsupported speaker assignment.

## 16. Measuring diarization quality

Diarization evaluation can use **Diarization Error Rate (DER)**. In simplified form, DER measures the proportion of evaluated time affected by speaker-attribution errors.

A common conceptual breakdown includes:
- **False alarm:** speech is detected where the reference has no speech.
- **Miss:** reference speech is not detected.
- **Speaker confusion:** speech is detected but assigned to the wrong speaker.

A simplified expression is:

```text
DER = (FA + MISS + CONFUSION) / TOTAL_REFERENCE_SPEECH_TIME
```

Actual scoring depends on the evaluation protocol, including overlap handling, collar tolerance around reference boundaries and treatment of unscored regions. Different protocols can produce different scores. Always report the scoring configuration.

### 16.1 Limitations

- A score can hide whether errors are concentrated in a short, important exchange.
- Overlap treatment can materially affect the result.
- Boundary tolerance changes what counts as an error.
- Reference annotations may contain ambiguity.
- A low error rate does not establish a speaker's real-world identity.
- Dataset quality also depends on privacy, consistency and correct task scope.

Use evaluation metrics alongside human review and documented adjudication.

## 17. Privacy, consent and responsible handling

Voice recordings can be personal data and may be identifying. Speaker diarization should collect only what the project needs.

Good practice includes:
- Confirming consent, lawful basis, licence and permitted purpose.
- Using anonymous recording-local labels by default where suitable.
- Avoiding unnecessary identity matching.
- Restricting access to recordings and annotation exports.
- Protecting files during storage and transfer.
- Avoiding unapproved uploads to third-party transcription or diarization services.
- Separating any authorised identity mapping from annotation data.
- Documenting retention and deletion requirements.
- Reporting accidental disclosure or misuse through the approved process.

A voice can be identifying even when the transcript contains no name. Removing names from text does not automatically anonymise an audio recording.

## 18. Practical labs

These labs are part of the curriculum for later hands-on practice in GeekHub Skills Lab. They use synthetic scenarios and do not require completion during this guided lesson sequence.

### Lab 1 — Assign anonymous speaker labels

Consider this synthetic conversation:

- 0.5–2.0 seconds: “Good morning, everyone.”
- 2.1–3.2 seconds: “Morning. Can you hear me?”
- 3.5–4.4 seconds: “Yes, clearly.”
- 5.0–6.0 seconds: “Let's begin.”

Assign speaker labels in first-occurrence order. State which later segments belong to the same speaker and explain the evidence you would seek in an actual recording.

**Expected deliverable:** a speaker-turn table and a short label policy.

### Lab 2 — Represent overlap

Use this synthetic timing scenario:
- speaker_1 speaks from 1.0 to 3.2 seconds.
- speaker_2 begins at 2.7 seconds and speaks until 4.0 seconds.

Create two segment records and explain why their intervals should overlap.

**Expected deliverable:** a valid two-segment annotation record.

### Lab 3 — Handle uncertain attribution

A short “yeah” is audible during a noisy section. It could belong to speaker_1 or speaker_2, but the audio does not provide enough evidence.

Create a record using an approved unknown or uncertain speaker value. Explain why guessing would reduce dataset quality.

**Expected deliverable:** one uncertain segment and an adjudication note.

### Lab 4 — Distinguish diarization from identification

For each request, decide whether it is diarization, identification or verification:
1. Label the first and second voices in one recording.
2. Determine whether a recording belongs to a named person using an authorised reference.
3. Check whether a speaker matches a claimed identity.
4. Mark the time intervals for speaker_1 in a meeting.

Explain which requests require additional governance beyond ordinary diarization.

**Expected deliverable:** a classification table with privacy considerations.

### Lab 5 — Create a speaker reference sheet

Build a fictional recording-local reference sheet for three speakers. Use anonymous labels and short, observable voice descriptions. Avoid claims about names, age, ethnicity, occupation or relationships.

**Expected deliverable:** a speaker reference sheet that supports consistency without creating identity profiles.

### Lab 6 — Perform a diarization QA review

Review this synthetic draft:
- Segment A: 0.0–2.0, speaker_1
- Segment B: 2.0–3.5, speaker_2
- Segment C: 3.5–5.0, speaker_3
- Segment D: 6.0–7.0, speaker_1

The recording notes say that the same voice speaks in A and D, but provide no evidence that B and C are different voices. Identify what can be accepted and what needs further review.

**Expected deliverable:** a QA decision log that distinguishes confirmed consistency from unresolved attribution.

## 19. Knowledge check

1. What question does diarization answer?
2. How does speaker identification differ from diarization?
3. Why are labels such as speaker_1 anonymous references rather than identities?
4. What is a speaker turn?
5. Why should a pause not automatically trigger a new speaker label?
6. How should overlapping speech be represented?
7. What should an annotator do when a short utterance cannot be confidently attributed?
8. Why is cross-recording speaker matching a separate governance decision?
9. What are false alarm, miss and speaker confusion in diarization evaluation?
10. Why is a voice recording not automatically anonymous when names are removed from its transcript?

### Answer key

1. It answers which distinguishable speaker spoke at which times in a recording.
2. Identification attempts to match a voice to a known person; diarization distinguishes anonymous voices within the defined task scope.
3. They distinguish voices for annotation and do not establish a real-world identity.
4. A continuous contribution from one speaker before another speaker takes over, subject to the project's turn conventions.
5. A speaker may pause and continue; a pause alone is not evidence of a speaker change.
6. Preserve separate concurrent segments with overlapping time intervals when supported by the schema.
7. Use the project's unknown or uncertain attribution convention and escalate if required.
8. It links voice data across recordings and increases privacy and identity-linkage risks; it requires explicit purpose and safeguards.
9. False alarm is speech detected where the reference has none; miss is reference speech not detected; speaker confusion is speech assigned to the wrong speaker.
10. The voice itself may contain identifying information even if the transcript has no name.

## 20. Lesson completion checklist

- [ ] Define diarization, identification and verification.
- [ ] Identify speaker turns and speaker changes.
- [ ] Assign anonymous labels consistently.
- [ ] Distinguish speakers using permitted audible evidence.
- [ ] Avoid inferring real-world identity or sensitive attributes.
- [ ] Represent overlap and interruptions accurately.
- [ ] Use unknown and uncertain attribution values correctly.
- [ ] Explain recording-local versus dataset-level speaker references.
- [ ] Create a valid diarization schema.
- [ ] Perform consistency and completeness checks.
- [ ] Explain DER and its evaluation dependencies.
- [ ] Apply consent, privacy and data-minimisation controls.

## 21. Completion criteria

This lesson is complete when the learner can explain the distinction between diarization and identity-related tasks, assign anonymous speaker labels consistently, preserve overlapping speech, represent uncertainty honestly and review speaker attribution against a documented policy.

The practical labs are included for later use in GeekHub Skills Lab. They do not need to be completed during this guided lesson sequence.

## 22. Further reading and reference documentation

- [pyannote.audio documentation](https://docs.pyannote.ai/): documentation for speaker diarization and audio processing workflows. Review service terms and data-handling requirements before uploading recordings.
- [Hugging Face — Audio course materials](https://huggingface.co/learn/audio-course): learning resources on audio and speech machine-learning tasks.
- [NIST Rich Transcription evaluations](https://www.nist.gov/itl/iad/mig/rich-transcription-evaluation): background on speech transcription and diarization evaluation.
- [NIST Speaker Recognition evaluations](https://www.nist.gov/itl/iad/mig/speaker-recognition): reference material on speaker recognition as a distinct evaluation area.
- [Hugging Face Datasets — Audio](https://huggingface.co/docs/datasets/audio): audio dataset representation and processing.

Always review current documentation, licence terms, privacy requirements and project-specific rules before using a tool or dataset.

---

**Sequence note:** Module 05, Lesson 03 — Time Alignment, Segmentation and Timestamps is the recommended technical prerequisite and will be added to the course index as the sequence is completed.

**Next lesson:** Module 05, Lesson 05 — Speech Disfluencies, Non-Speech Vocalisations and Events.
