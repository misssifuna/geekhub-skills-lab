# Module 05 · Lesson 01: Audio Data and Speech Annotation Fundamentals

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 05 — Audio and Speech Annotation  
**Lesson:** 01  
**Estimated study time:** 150–210 minutes  
**Prerequisites:** Module 01 foundations; Module 02 data preparation; familiarity with annotation concepts from Modules 03–04  
**Practice data:** Synthetic examples and properly licensed, consented audio only

## 1. Lesson purpose

Welcome to Module 05. We are moving from visual data to sound. Audio annotation is the process of turning recorded sound into structured, consistently labelled information that people and machine-learning systems can use.

An audio file may contain spoken words, several speakers, laughter, traffic, music, silence, alarms or overlapping events. A useful annotation project must decide which of these elements matter, how they should be represented, and what evidence annotators may use when making a decision.

This lesson establishes the technical and operational foundations for the rest of the module. You will learn how digital audio is represented, how to inspect audio assets, how to distinguish common annotation tasks, and how to design a reliable annotation workflow.

The examples use fictional names and synthetic records. No real recordings are required for this lesson.

**Core principle:** annotate what the audio supports. Do not invent words, identities, emotions or context that cannot be reliably heard.

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Explain how sound is represented in a digital audio file.
2. Interpret sample rate, bit depth, channels, duration, encoding and file format.
3. Distinguish speech, vocalisations, environmental sounds, music and silence.
4. Identify common audio annotation tasks and select an appropriate unit of annotation.
5. Explain why timestamps, speaker labels and event labels need explicit guidelines.
6. Recognise audio conditions that make annotation difficult.
7. Design a basic audio annotation record and metadata checklist.
8. Apply privacy, consent, licensing and uncertainty principles to audio work.

## 3. What is audio data?

Audio is a representation of sound over time. In the physical world, sound travels as pressure variations through a medium such as air. A microphone converts those variations into an electrical signal. A recording system then stores a representation of that signal.

Audio data is different from an image in one important respect: **time is fundamental**. The order and duration of sounds matter. A short pause can separate two words; a speaker change can alter the meaning of a conversation; an alarm occurring after a spoken instruction may be important to a sound-event dataset.

An audio recording can contain:

- **Speech:** spoken language, including conversation, narration, commands and announcements.
- **Non-speech vocalisations:** laughter, coughing, sighing, crying, gasping and humming.
- **Environmental sounds:** vehicles, footsteps, rain, machinery, doors and birds.
- **Music:** instrumental or vocal musical content.
- **Silence or low-activity regions:** intervals with no clearly relevant sound, or sound below the project's defined threshold.
- **Mixed audio:** two or more categories occurring together, such as speech over music or traffic.

A recording may contain multiple categories at once. A project must state whether annotators label every audible event or focus on a narrower target such as speech only.

## 4. How digital audio works

### 4.1 Sampling

A digital recording does not usually store every instant of a continuous sound wave. Instead, it measures the signal at regular intervals. Each measurement is a **sample**.

The **sample rate** is the number of samples captured per second, measured in hertz (Hz).

Examples:
- 16,000 Hz (16 kHz) means 16,000 samples per second.
- 44,100 Hz (44.1 kHz) is a common audio rate for music distribution.
- 48,000 Hz (48 kHz) is common in video and production workflows.

A higher sample rate can represent a wider range of frequencies, but it also increases the amount of data when other settings remain the same. A higher sample rate does not automatically make a recording clearer: microphone quality, room conditions, clipping and compression also matter.

**Nyquist idea:** to represent a frequency accurately, the sampling rate must be greater than twice that frequency. This is why a 16 kHz sample rate can represent frequencies up to approximately 8 kHz under ideal sampling conditions. In practice, recording systems use filtering to manage frequencies near the limit.

### 4.2 Bit depth

Bit depth describes how precisely each sample's amplitude is represented.

Common PCM bit depths include:
- 16-bit: widely used for general recording and distribution.
- 24-bit: common in professional recording and production.
- 32-bit floating point: used in some production and processing workflows.

Greater bit depth allows more possible amplitude levels and a wider theoretical dynamic range. It does not repair a noisy recording or restore detail that was never captured.

### 4.3 Channels: mono and stereo

A channel is an individual audio signal stream.

- **Mono:** one channel. Often sufficient for speech recognition and many annotation tasks.
- **Stereo:** two channels, commonly representing left and right perspectives.
- **Multichannel:** more than two channels, sometimes used for microphones placed in different positions.

Do not assume stereo is always better. If two speakers were recorded on separate channels, channel information may help distinguish them. If a file is downmixed to mono, that separation may be lost.

### 4.4 Amplitude, frequency and waveform

- **Amplitude** relates to signal strength and is often perceived as loudness, though perceived loudness also depends on frequency and human hearing.
- **Frequency** is the number of cycles per second, measured in hertz. It relates to perceived pitch for periodic sounds.
- **Waveform** is a visual representation of amplitude over time.

A waveform can help an annotator locate pauses, bursts and possible speech regions. It does not reveal the words by itself. Listening remains essential.

### 4.5 Duration, file size and data rate

Duration is the length of the recording. For uncompressed PCM audio, an approximate file-size calculation is:

**File size in bits = sample rate × bit depth × number of channels × duration in seconds**

For example, 10 seconds of mono, 16 kHz, 16-bit PCM audio:

16,000 × 16 × 1 × 10 = 2,560,000 bits, or approximately 320,000 bytes before container overhead.

Compressed formats can be much smaller, depending on codec, bitrate and content. The calculation above is for uncompressed PCM and should not be applied directly to compressed MP3 or AAC files.

### 4.6 Containers, codecs and formats

A **container** packages audio data and metadata. A **codec** describes how audio is encoded and decoded.

Common examples:
- WAV: a container often used for PCM audio; WAV does not guarantee one specific encoding.
- FLAC: a lossless compression format.
- MP3: a lossy compressed audio format.
- AAC: a lossy codec commonly used in media workflows.
- Ogg: a container that can hold audio encoded with codecs such as Vorbis or Opus.
- Opus: a codec designed for efficient interactive and streaming audio.

Lossy compression can remove information to reduce file size. Repeated conversion between formats may introduce further degradation. Preserve an original source asset where permitted, and document any conversion or resampling applied to a working copy.

## 5. Audio quality: what annotators should notice

Audio quality is not a single score. Several conditions can affect whether content is intelligible and how accurately it can be annotated.

| Condition | What it means | Possible annotation impact |
|---|---|---|
| Background noise | Unwanted sound beneath the target | Masks words or events |
| Clipping | Signal peaks are cut off | Distorts speech and sound events |
| Low volume | Signal is too quiet for comfortable listening | Words may be missed |
| Reverberation | Sound reflections persist in a room | Reduces speech clarity |
| Codec artefacts | Distortion introduced by compression | Changes sound texture |
| Overlap | Two or more sources occur at once | Makes speaker attribution difficult |
| Dropouts | Missing or interrupted audio | Creates gaps in evidence |
| Wind or handling noise | Microphone movement or airflow | Obscures target content |
| Music under speech | Music and speech occur together | May mask words or affect speech boundaries |

Annotators should not silently repair unclear content by guessing. Follow the project's uncertainty labels and escalation rules.

## 6. Speech and audio annotation task taxonomy

Different projects ask different questions of the same recording. Identify the task before annotating.

### 6.1 Transcription

Transcription converts audible speech into written text. The guideline must specify whether to preserve fillers, repetitions, false starts, contractions, punctuation and casing.

### 6.2 Verbatim and normalized transcription

- **Verbatim transcription** preserves speech as spoken, according to the project's conventions. It may include fillers and repeated words.
- **Normalized transcription** applies agreed written conventions, such as standard number formatting or removing selected disfluencies.

Neither is universally correct. The dataset's intended use determines which policy is appropriate.

### 6.3 Timestamping and segmentation

Timestamping attaches time boundaries to words, utterances, speaker turns or events. Segmentation divides a recording into meaningful units.

A project must define:
- Whether timestamps are clip-relative or source-file-relative.
- Whether boundaries mark the start and end of audible evidence.
- The required precision, such as milliseconds or hundredths of a second.
- How pauses, overlap and clipped words are handled.

### 6.4 Speaker diarization

Diarization identifies **who spoke when** within a recording, using anonymous speaker labels such as speaker_1 and speaker_2.

Diarization does not automatically reveal a speaker's real-world identity. Labels should be assigned consistently within the recording or dataset according to the project specification. Do not infer names, occupations, ethnicity or other personal attributes from a voice.

### 6.5 Speaker identification

Speaker identification may compare a voice with a known, authorised speaker reference. This is different from ordinary diarization and can involve biometric and privacy risks. It requires a clear lawful basis, consent and strict governance. A general annotation project should not attempt to identify real people from recordings without explicit authorisation and appropriate safeguards.

### 6.6 Vocal events and paralinguistic annotation

A project may label laughter, coughing, crying, sighing or other vocal events. It may also annotate audible delivery characteristics such as whispering, shouting, singing or a question-like intonation.

Emotion labels require particular care. A voice may sound loud without the speaker being angry. Annotators should use only the permitted, observable label definitions and should be able to select uncertainty or no-clear-evidence options.

### 6.7 Environmental sound and acoustic scene annotation

These tasks label sounds other than, or in addition to, speech:
- **Sound event classification:** identify events such as a dog bark, bell, engine or door slam.
- **Acoustic scene classification:** describe a broader sound environment, such as a busy street, office or forest.
- **Audio tagging:** assign one or more labels to an entire clip or a defined segment.

### 6.8 Task comparison

| Task | Main question | Typical annotation unit |
|---|---|---|
| Transcription | What was said? | Utterance or word |
| Timestamping | When did it happen? | Word, utterance or event |
| Diarization | Which anonymous speaker spoke when? | Speaker turn |
| Vocal event labelling | What vocal event occurred? | Event segment |
| Sound event classification | What sound occurred? | Event segment or clip |
| Acoustic scene classification | What overall environment is audible? | Whole clip |
| Emotion/delivery labelling | What permitted vocal quality is audible? | Utterance or segment |

## 7. Choosing the annotation unit

The annotation unit is the smallest or most useful piece of audio to which a label is attached. Choosing it affects consistency, review effort and downstream use.

- **Clip:** the complete audio file or a defined excerpt.
- **Utterance:** a continuous spoken contribution or meaningful speech unit.
- **Word:** an individual spoken word.
- **Speaker turn:** a continuous contribution from one speaker before another speaker takes over.
- **Event:** a sound or vocalisation with a start and end.
- **Frame or time window:** a fixed interval used by some audio classification projects.

Example: a 12-second recording contains a question from speaker_1, a short pause, a reply from speaker_2 and a door closing. A transcription project may create two utterance records. A diarization project adds anonymous speaker labels. A sound-event project adds a door-closing event with its own time boundaries.

Do not mix units casually. If one annotator labels whole utterances and another labels every word, their outputs may be impossible to compare.

## 8. A basic audio annotation schema

The following synthetic record illustrates a word-level transcription with speaker attribution. Times are illustrative and do not refer to an actual recording.

| Field | Example | Purpose |
|---|---|---|
| recording_id | demo_001 | Stable recording reference |
| segment_id | demo_001_seg_003 | Unique annotation segment |
| start | 2.140 | Segment start in seconds |
| end | 2.680 | Segment end in seconds |
| text | morning | Transcribed word |
| speaker_id | speaker_1 | Anonymous speaker label |
| event_type | speech | Type of audible content |
| confidence | high | Annotator's confidence under project rules |
| review_status | pending | Workflow state |

A more general sound-event record might include:
- recording_id
- event_id
- start and end
- label
- source_type
- optional speaker_id, if relevant and supported
- confidence or uncertainty status
- annotator_id and review_status

Schema design should be driven by the project specification. Avoid adding fields that annotators cannot reliably populate or that collect unnecessary personal information.

## 9. Worked example: one recording, multiple annotation layers

Imagine a fictional 8-second clip:

- A person says, “Please close the window.”
- A second person replies, “All right.”
- A window closes with an audible thud.

A transcription-only output might be:

| Start | End | Text |
|---:|---:|---|
| 0.80 | 2.35 | Please close the window. |
| 3.10 | 3.85 | All right. |

A diarization layer could add speaker_1 to the first utterance and speaker_2 to the reply. A sound-event layer could add a window-closing event from 5.20 to 5.75 seconds.

The same audio supports several annotation products, but each layer needs its own definitions and quality checks. The annotator should not label the first speaker as “the homeowner” or the second as “a visitor” unless that information is explicitly provided through an authorised source and is within project scope.

## 10. Uncertainty, unintelligible speech and overlap

A strong annotation system represents uncertainty instead of hiding it.

Common cases include:
- **Unintelligible speech:** speech is audible but the words cannot be reliably recovered.
- **Partially intelligible speech:** some words are clear and others are not.
- **Uncertain speaker:** the words are clear but the speaker cannot be assigned confidently.
- **Overlapping speech:** two or more people speak at the same time.
- **Clipped speech:** the recording begins or ends during a word or utterance.
- **Ambiguous event:** the sound is audible but cannot be confidently assigned to a specific source.

Guidelines should define exact labels and whether annotators may leave a field blank, use an uncertainty value or escalate the segment. Do not create improvised spellings for unintelligible words. Do not use an uncertainty label as a substitute for careful listening; use it when the evidence genuinely does not support a more specific annotation.

For overlap, preserve separate speaker segments when the tool and schema support them. Do not force overlapping speech into a single sequential transcript if doing so would misrepresent the recording.

## 11. Language, accent and code-switching

Audio projects may include different languages, dialects, accents and code-switching, where a speaker moves between languages within a conversation.

Project guidelines should clarify:
- Supported languages and language identification rules.
- Whether transcription uses the original script or a specified transliteration.
- How mixed-language utterances are represented.
- How dialectal words and pronunciation variants are handled.
- Whether non-standard grammar is preserved.
- How annotators flag speech outside their language competence.

An accent is not an error. Do not rewrite a speaker's words merely to make them conform to a preferred dialect or grammatical standard. If a project requires translation, keep translation separate from the original-language transcript.

## 12. Preparing and managing audio assets

Before annotation begins, inspect and document the audio assets.

### 12.1 Asset inventory

A useful inventory can include:
- Stable recording ID and file name.
- File format, codec and file size.
- Duration, sample rate, bit depth and channel count where available.
- Language or expected language, if provided by an authorised source.
- Recording source and collection date, where appropriate.
- Licence, consent and permitted use.
- Quality flags and known limitations.
- Processing history, including resampling, trimming or channel conversion.
- Storage location and access classification.

Do not put private names or sensitive personal details into file names. Use stable, non-identifying IDs.

### 12.2 Preserve source integrity

Keep an original source file where retention is permitted. Create working copies for conversion, channel splitting, resampling or noise reduction. Record each transformation so that another team member can reproduce the processing steps.

Never overwrite the source recording with a transformed version unless the project has an explicit, approved retention procedure.

### 12.3 Consent, licensing and privacy

Voice recordings can reveal identity and other personal information. Before annotation:
- Confirm that the recording was collected and licensed for the intended use.
- Check that required consent and notices are in place.
- Limit access to authorised team members.
- Use encryption and approved storage where required.
- Avoid uploading private recordings to unapproved third-party services.
- Define retention, deletion and incident-reporting procedures.
- Remove or protect direct identifiers where appropriate.
- Do not reuse recordings for unrelated purposes simply because the team can access them.

A publicly accessible recording is not automatically free to reuse. Follow the licence and project permissions.

## 13. The audio annotation workflow

A practical workflow can be organised into these stages:

1. **Receive:** confirm the project brief, scope, permissions and expected outputs.
2. **Inventory:** assign stable IDs and inspect metadata.
3. **Prepare:** create approved working copies and document transformations.
4. **Configure:** establish label definitions, annotation units, timestamp rules and uncertainty policy.
5. **Calibrate:** have annotators independently label a shared practice sample, then discuss disagreements.
6. **Annotate:** complete the assigned task using the approved guidelines.
7. **Review:** inspect completeness, timing, labels, speaker consistency and policy compliance.
8. **Adjudicate:** resolve disagreements using evidence and documented rules.
9. **Export:** validate the output schema and package data with metadata and documentation.
10. **Handoff:** record known limitations, quality results, version information and unresolved issues.

Calibration is especially important. Two annotators may hear the same sound but apply different conventions. A shared guideline and adjudication process turns individual judgement into a consistent dataset.

## 14. Quality risks and prevention

| Risk | Prevention or control |
|---|---|
| Guessing unclear words | Define unintelligible and partial-transcription labels |
| Inconsistent timestamps | Publish boundary conventions and tolerance |
| Speaker label drift | Define stable speaker-ID assignment rules |
| Overlooking vocal events | Specify whether non-speech vocalisations are in scope |
| Treating emotion as fact | Use observable definitions and uncertainty options |
| Mislabelled language | Define language scope and escalation process |
| Ignoring overlap | Provide overlap-specific instructions |
| Untracked audio conversion | Maintain processing logs and source copies |
| Privacy exposure | Restrict access and minimise personal data |
| Inconsistent formatting | Validate against a versioned schema |

## 15. Practical labs

These labs are included in the course design for later hands-on practice. They use synthetic records and do not require the learner to complete them now.

### Lab 1 — Build an audio asset inventory

Create a table for five fictional audio assets. Include recording ID, file name, format, duration, sample rate, channels, licence status and quality notes. Mark unknown values as unknown rather than inventing them.

**Expected deliverable:** an asset inventory with clear metadata and no personal identifiers.

### Lab 2 — Interpret audio properties

For each synthetic profile, explain what the metadata tells you:

- Asset A: WAV, PCM, 16 kHz, 16-bit, mono, 30 seconds.
- Asset B: MP3, 44.1 kHz, stereo, 3 minutes.
- Asset C: FLAC, 48 kHz, 24-bit, mono, 12 seconds.

Identify which profile may suit a speech transcription workflow and what additional checks you would perform before deciding.

**Expected deliverable:** a short technical assessment that distinguishes format, encoding, sample rate, bit depth and channels.

### Lab 3 — Map tasks to annotation units

For each scenario, select the task and annotation unit:
1. Produce the spoken words with punctuation.
2. Identify when each anonymous speaker talks.
3. Mark each dog bark and door slam.
4. Label the general environment of a 20-second clip.
5. Mark the start and end time of every spoken word.

**Expected deliverable:** a task-to-unit mapping with a brief rationale.

### Lab 4 — Design an annotation schema

Design a small schema for utterance-level transcription and diarization. Include recording ID, segment ID, start, end, text, speaker ID, language status, confidence and review status. Define allowed values for uncertain speaker and unintelligible speech.

**Expected deliverable:** a field dictionary and two synthetic example records.

### Lab 5 — Create an audio quality risk register

List at least six possible audio problems and record their impact, detection method and mitigation or escalation rule.

**Expected deliverable:** a risk register suitable for an annotation team briefing.

### Lab 6 — Draft an annotation workflow

Write a ten-step workflow for a small audio annotation project. Include consent/licensing checks, calibration, annotation, QA, adjudication, export validation and handoff.

**Expected deliverable:** a repeatable workflow with named responsibilities and evidence of completion.

## 16. Knowledge check

Answer each question using the lesson content.

1. What does sample rate measure?
2. What is the difference between bit depth and sample rate?
3. Does a WAV extension guarantee that a file contains uncompressed PCM audio?
4. What is the difference between transcription and diarization?
5. Why should diarization labels normally be anonymous?
6. What should an annotator do when speech is audible but cannot be reliably understood?
7. Why is overlap important in conversational audio?
8. What is the difference between a codec and a container?
9. Why should transformations such as resampling be documented?
10. Why is a publicly accessible recording not automatically free to reuse?

### Answer key

1. The number of audio samples captured per second, measured in hertz.
2. Sample rate is the frequency of sampling; bit depth is the precision used to represent each sample's amplitude.
3. No. WAV is a container and can hold different audio encodings.
4. Transcription records what was said; diarization determines which anonymous speaker spoke when.
5. Because the task is generally to distinguish voices within the recording, not discover real-world identities. Anonymous labels reduce unnecessary identity exposure.
6. Apply the project's unintelligible or uncertainty convention, preserving any clearly recoverable content and escalating when required.
7. It can make words and speaker attribution difficult; guidelines must define how concurrent speech is represented.
8. A container packages data and metadata; a codec encodes and decodes the audio.
9. Documentation preserves traceability and reproducibility and helps reviewers understand how the working asset differs from the source.
10. Copyright, licence terms, privacy, consent and permitted-use restrictions may still apply.

## 17. Lesson completion checklist

A learner who has mastered this lesson should be able to:

- [ ] Explain sampling, sample rate, bit depth, channels and duration.
- [ ] Distinguish containers from codecs.
- [ ] Recognise common audio quality problems.
- [ ] Identify transcription, timestamping, diarization and sound-event tasks.
- [ ] Select an appropriate annotation unit.
- [ ] Design a basic audio annotation schema.
- [ ] Represent uncertainty and overlap without guessing.
- [ ] Explain language, accent and code-switching considerations.
- [ ] Describe safe asset preparation and processing documentation.
- [ ] Apply consent, licensing, privacy and access-control principles.
- [ ] Outline an end-to-end audio annotation workflow.

## 18. Completion criteria

This lesson is complete when the learner can explain the basic technical properties of audio, distinguish the major audio annotation tasks, describe a suitable annotation unit and schema, and identify the controls needed for quality, uncertainty and privacy.

The practical labs are designed for later use in GeekHub Skills Lab. They are part of the finished curriculum and do not need to be completed during this guided lesson sequence.

## 19. Further reading and reference documentation

Use primary documentation and reputable technical references when extending this lesson:

- [Hugging Face Datasets — Audio](https://huggingface.co/docs/datasets/audio): loading, representing and processing audio datasets.
- [Mozilla Common Voice](https://commonvoice.mozilla.org/): an open voice dataset initiative; review the dataset-specific terms and release information before reuse.
- [WAV format overview — Library of Congress](https://www.loc.gov/preservation/digital/formats/fdd/fdd000001.shtml): information about the WAVE audio format.
- [FLAC — Xiph.Org](https://xiph.org/flac/): documentation and overview of lossless audio compression.
- [Opus Codec](https://opus-codec.org/): technical information about the Opus audio codec.
- [ITU-R Recommendation BS.1770](https://www.itu.int/rec/R-REC-BS.1770/en): loudness and true-peak audio measurement.

Always check current documentation, licence terms and project-specific requirements before using a dataset or tool.

---

**Next lesson:** Module 05, Lesson 02 — Audio Transcription and Verbatim Annotation.
