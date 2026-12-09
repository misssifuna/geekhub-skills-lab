# Module 05 · Lesson 03: Time Alignment, Segmentation and Timestamps

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 05 — Audio and Speech Annotation  
**Lesson:** 03  
**Estimated study time:** 180–240 minutes  
**Prerequisites:** Module 05, Lessons 01–02 — Audio Fundamentals and Transcription  
**Practice data:** Synthetic examples and properly licensed, consented audio only

## 1. Lesson purpose

A transcript tells us what was said. A time-aligned transcript also tells us when each word or utterance occurred in the recording. This additional information makes speech searchable, supports subtitles, enables speech-model training and evaluation, and allows downstream systems to connect language with acoustic events.

Time alignment is not simply placing approximate timestamps beside sentences. Annotators must apply a consistent segmentation policy, locate boundaries in the waveform, handle pauses and overlapping speech, and represent timing in a format that can be validated. A transcript can contain the right words and still be unusable if its timestamps are inaccurate or its segments are inconsistent.

This lesson develops the practical skill of dividing audio into meaningful units and assigning defensible start and end times. It covers time units, sample conversion, word- and utterance-level alignment, boundary conventions, automated alignment, uncertainty, validation and quality assurance.

The examples are synthetic. They do not describe real recordings.

**Core principle:** a timestamp is an evidence-based estimate of an audible event's position in a recording. It must follow the project's boundary policy and must never imply more precision than the audio supports.

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Explain the difference between transcription, segmentation and time alignment.
2. Convert between samples, seconds and milliseconds using the recording's sample rate.
3. Distinguish utterance-, sentence-, phrase-, word- and phoneme-level segmentation.
4. Apply consistent start- and end-boundary conventions.
5. Annotate pauses, silence, clipped speech and overlapping speech according to a schema.
6. Explain manual alignment, automatic speech recognition timestamps and forced alignment.
7. Validate timestamp ranges, ordering, duration and overlap rules.
8. Review alignment quality and document uncertainty or adjudication decisions.
9. Produce structured, machine-readable time-aligned annotations.

## 3. Key terminology

| Term | Meaning |
|---|---|
| Segmentation | Dividing a recording into defined units such as utterances or words. |
| Time alignment | Associating a transcript or event label with its location on the audio timeline. |
| Timestamp | A numeric representation of a point in recording time. |
| Start time | The estimated time at which an annotated unit begins. |
| End time | The estimated time at which an annotated unit ends. |
| Boundary | The transition point between an annotated unit and surrounding audio. |
| Utterance | A continuous spoken contribution or meaningful speech unit, as defined by the project. |
| Word-level alignment | Timing assigned separately to each word. |
| Forced alignment | A tool-assisted process that aligns a supplied transcript to audio. |
| Overlap | Two or more speech or event segments occurring at the same time. |
| Tolerance | The permitted difference between an annotated boundary and an accepted reference boundary. |

A boundary is an annotation decision. It is not always a perfectly obvious physical point: coarticulation, reduced pronunciation, reverberation and background noise can make transitions gradual.

## 4. Understand the audio timeline

Digital audio is a sequence of samples captured at a known sample rate. The sample rate tells us how many samples represent one second of audio.

Common sample rates include:

- 16,000 samples per second (16 kHz), often used for speech datasets.
- 22,050 or 24,000 samples per second, used in some audio workflows.
- 44,100 samples per second, common in consumer audio.
- 48,000 samples per second, common in video and production workflows.

The recording's duration is determined by its sample count and sample rate:

    duration_seconds = number_of_samples / sample_rate

The sample index corresponding to a time is:

    sample_index = time_seconds * sample_rate

The time corresponding to a sample index is:

    time_seconds = sample_index / sample_rate

For example, at 16,000 Hz, sample 32,000 corresponds to 2 seconds. At 48,000 Hz, sample 96,000 also corresponds to 2 seconds.

The same moment in a recording has the same time regardless of sample rate. The sample index changes because the number of samples per second changes.

### 4.1 Seconds, milliseconds and samples

One second equals 1,000 milliseconds. A timestamp of 2.375 seconds is 2,375 milliseconds.

    milliseconds = seconds * 1000
    seconds = milliseconds / 1000

If a tool reports milliseconds but the dataset expects seconds, convert units before exporting. Do not merely change the label attached to the number.

### 4.2 Sample-rate awareness

Never calculate sample positions using a sample rate guessed from the file extension. Read the actual media metadata or use the rate supplied by the verified preprocessing pipeline.

If audio has been resampled, use the sample rate of the version being annotated. If the annotation tool displays a transformed or cropped version, confirm how its displayed timeline maps to the original asset.

### 4.3 Timeline origin

A timestamp normally begins at zero for the start of the supplied audio asset. A cropped clip may have its own local timeline. If the project requires timestamps relative to the original recording, the crop offset must be added:

    original_time = clip_local_time + clip_start_offset

Document which convention applies. Mixing local clip time and original recording time creates systematic errors.

## 5. Choose the segmentation unit

The annotation brief determines the unit. Do not switch between sentence-level and word-level segments simply because one is easier.

### 5.1 Recording-level segments

A recording-level annotation describes the entire file or a broad event interval. It may be useful for classifying a clip as speech, music, noise or silence, but it is not sufficient for word-level transcription.

### 5.2 Utterance-level segments

An utterance is a continuous contribution or meaningful spoken unit. The project must define how it handles pauses, turn-taking and long contributions.

Example:

    [1.20, 3.85] "Please send the updated report."

Utterance-level alignment is useful for conversational analytics and some speech-recognition tasks.

### 5.3 Sentence-level segments

Sentence-level segmentation groups words according to sentence boundaries. Spoken language does not always contain neat grammatical sentences, so annotators should follow the project's audible and punctuation policy rather than silently rewriting speech.

### 5.4 Phrase-level segments

Phrase-level segments divide a sentence into smaller meaningful groups. They may support subtitle timing or speech-language research. The brief should define whether phrase boundaries follow syntax, pauses, prosody or another rule.

### 5.5 Word-level segments

Each spoken word receives its own start and end time. Word-level alignment supports detailed speech-model training, word highlighting and fine-grained search.

Example:

    1.20–1.48  Please
    1.50–1.78  send
    1.80–2.12  the
    2.14–2.72  updated
    2.75–3.35  report.

Word boundaries in natural speech may be acoustically ambiguous because adjacent words often flow together. Use a consistent project convention.

### 5.6 Phoneme-level segments

A phoneme is a smallest contrastive sound unit in a language's sound system. Phoneme alignment is specialised and requires a suitable phonetic representation and more detailed guidance. Do not attempt phoneme-level labels when a project only asks for words.

## 6. Establish boundary conventions

A project should define what counts as the beginning and end of a word or segment. Annotators should not invent individual conventions.

A practical general convention is:

- Start time: the earliest audible point attributable to the target word or event.
- End time: the latest audible point attributable to the target word or event.
- Exclude unrelated silence before or after the event.
- Do not cut off audible consonants, vowels or other speech sounds.
- Keep boundaries consistent across similar examples.
- Follow explicit project rules where they differ from these defaults.

### 6.1 Speech onset

Speech onset may begin with a stop closure, burst, frication, breathy onset or vowel. Some consonants are quiet or partially masked. Inspect the audio rather than relying only on visible waveform amplitude.

### 6.2 Speech offset

Speech offset is the end of the audible speech event. Consider final consonants, trailing vowels and reverberation. A room echo may continue after the speaker has stopped producing the word; whether reverberation belongs in the segment depends on the project policy.

### 6.3 Coarticulation

In fluent speech, the end of one word and the beginning of the next may blend. There may be no clean silence between them. Annotators should use a consistent acoustic boundary convention and avoid inserting artificial gaps simply to make every word look separate.

### 6.4 Pauses and silence

A pause is an interval without the target speech event. Projects differ on whether to label pauses explicitly.

Possible policies include:
- Leave pauses unlabelled while preserving the gap between speech segments.
- Add a silence event when it exceeds a defined minimum duration.
- Label meaningful non-speech events separately from silence.
- Treat breath sounds according to the event taxonomy, not automatically as silence.

Never create a speech word segment over a silent interval.

### 6.5 Clipped words

If a recording begins or ends in the middle of a word, annotate only what the policy permits. A clipped word may need a partial-word label, an uncertainty marker or an unintelligible-speech label. Do not reconstruct missing audio from context and present it as heard.

## 7. Timestamp precision and rounding

Timestamp precision is the number of decimal places or time units used in the annotation. More decimal places do not automatically mean greater accuracy.

For example:
- 1.4 seconds represents tenths of a second.
- 1.42 seconds represents hundredths.
- 1.423 seconds represents thousandths.

A project may require milliseconds, centiseconds or a specific number of decimal places. Follow that requirement.

### 7.1 Precision versus accuracy

Precision concerns the granularity of the reported value. Accuracy concerns how close the value is to the actual event boundary under the agreed convention.

An annotation of 1.423 seconds is not more accurate than 1.42 seconds merely because it has another decimal place. Do not report unsupported precision.

### 7.2 Rounding policy

Use one consistent rounding rule. Avoid rounding each boundary differently or converting units repeatedly, which can accumulate errors. If the schema accepts floating-point seconds, preserve sufficient precision internally and format only at export.

### 7.3 Boundary tolerance

A project may define an acceptable boundary deviation, such as a maximum number of milliseconds from a reference. This tolerance is a quality criterion, not permission to guess. Follow the specified tolerance and escalation process.

## 8. Manual, automatic and forced alignment

### 8.1 Manual alignment

An annotator listens to the recording, navigates the timeline and places boundaries.

Strengths:
- Human judgement can handle unusual speech and difficult acoustic conditions.
- The annotator can identify when the transcript itself is wrong.
- Decisions can be documented in context.

Limitations:
- Time-consuming for long recordings.
- Boundary placement can vary between annotators.
- Fatigue and playback conditions can affect consistency.

### 8.2 ASR-generated timestamps

Automatic speech recognition (ASR) systems may produce words or phrases with estimated timestamps. These are useful starting points, not unquestionable truth.

Common failure modes include:
- Missing or hallucinated words.
- Incorrect word boundaries.
- Poor handling of accents, code-switching or noisy audio.
- Collapsing repetitions or disfluencies.
- Misplacing words around overlapping speech.

Review both the text and timing against the audio.

### 8.3 Forced alignment

Forced alignment takes an existing transcript and attempts to align its words or phonetic units to the audio.

It answers approximately: "Given this transcript, where do its units occur in this recording?"

It does not independently prove that the transcript is correct. If a word is missing, substituted or incorrectly normalised, the aligner may produce misleading boundaries or fail.

A responsible workflow is:
1. Verify the transcript against the recording.
2. Run the aligner with the correct audio and transcript.
3. Inspect low-confidence, unusual or failed alignments.
4. Correct boundaries manually where necessary.
5. Validate the final output against the schema and audio.

### 8.4 Human review remains essential

Automation can accelerate alignment, but an output should not be accepted solely because a tool returned valid JSON. Syntactic validity is different from acoustic correctness.

## 9. A repeatable alignment workflow

Use the following workflow for each asset.

1. **Confirm the asset.** Verify file identity, duration, sample rate, channel count and any crop offset.
2. **Read the annotation brief.** Identify the required segment unit, boundary rules, timestamp unit, precision and overlap policy.
3. **Verify the transcript.** Resolve transcription errors before detailed alignment.
4. **Listen to the whole clip.** Understand context, speaker turns, background events and recording quality.
5. **Mark broad regions.** Identify speech intervals and major pauses.
6. **Segment at the required level.** Create utterance, sentence, phrase or word units consistently.
7. **Place boundaries.** Use repeated playback and waveform or spectrogram views where available.
8. **Handle difficult events.** Record overlap, clipping, uncertainty and non-speech events according to the schema.
9. **Review at normal speed.** Confirm the segments sound natural and include the complete target events.
10. **Validate mechanically.** Check time ranges, duration, ordering, required fields and allowed overlaps.
11. **Run quality review.** Sample or inspect boundaries according to project risk and quality targets.
12. **Export and document.** Preserve asset IDs, schema version, annotator and review provenance where required.

## 10. Represent aligned data

A useful segment schema contains:
- A stable segment identifier.
- Asset identifier.
- Start and end time.
- Text or event label.
- Segment type or unit.
- Optional speaker identifier.
- Optional confidence or review status.
- Provenance or annotation notes where permitted.

Example of a word-level JSON structure:

    {
      "asset_id": "audio_demo_001",
      "time_unit": "seconds",
      "segments": [
        {
          "segment_id": "seg_001",
          "start": 1.20,
          "end": 1.48,
          "text": "Please",
          "type": "speech"
        },
        {
          "segment_id": "seg_002",
          "start": 1.50,
          "end": 1.78,
          "text": "send",
          "type": "speech"
        },
        {
          "segment_id": "seg_003",
          "start": 1.80,
          "end": 2.12,
          "text": "the",
          "type": "speech"
        }
      ]
    }

The example is illustrative. A production schema may require speaker IDs, language codes, confidence values, offsets, annotator IDs or other fields. Do not add fields that the receiving system does not support.

### 10.1 One segment per word

For word-level work, each word should normally have its own segment. Punctuation is usually attached to the relevant word token rather than assigned an independent duration, unless the schema specifies otherwise.

### 10.2 Utterance-level representation

An utterance-level record may contain the full text and a single start/end pair. Do not label it as word-level alignment.

### 10.3 Speaker and event fields

When diarization is also required, a segment may include an anonymous speaker label. When a non-speech vocalisation is required, use an event label from the approved taxonomy. Lesson 04 develops speaker diarization in detail; this lesson focuses on temporal structure.

## 11. Overlap, interruptions and simultaneous events

Two people may speak at once. A speaker may interrupt another speaker, or a speech event may overlap with laughter, music or background noise.

Do not force overlapping events into a non-overlapping sequence unless the project explicitly requires a single-track representation.

Example:

    speaker_1: 2.10–3.40 "I wanted to explain—"
    speaker_2: 3.05–3.85 "That's okay."

The intervals overlap between 3.05 and 3.40 seconds. This is valid when the schema and task permit overlapping speaker segments.

If the project prohibits overlap, follow its prescribed resolution rule. Do not silently shift boundaries to make the data appear tidy.

### 11.1 Interrupted speech

An interruption may create a cut-off word or incomplete phrase. Preserve what is audible and use the project's convention for partial words, interruption markers and speaker changes.

### 11.2 Simultaneous speech and background events

A background sound can overlap with speech. If the task annotates both, represent them as separate event layers or segments according to the schema. A single timeline can contain multiple simultaneous annotations.

## 12. Common alignment errors

| Error | Why it matters | Better practice |
|---|---|---|
| Guessing timestamps from memory | Human timing estimates are unreliable. | Replay the relevant audio and inspect the timeline. |
| Using the wrong sample rate | Converts sample positions to incorrect times. | Verify the actual audio metadata. |
| Mixing milliseconds and seconds | Creates large systematic timing errors. | Declare and validate one time unit. |
| Ignoring crop offsets | Shifts all timestamps relative to the original. | Record the timeline origin and apply offsets consistently. |
| Inconsistent word boundaries | Reduces comparability across annotators. | Use a shared boundary policy and examples. |
| Cutting off quiet consonants | Produces incomplete word segments. | Listen carefully and inspect acoustic detail. |
| Including long trailing silence | Inflates event duration. | End the segment at the target event's offset. |
| Removing natural overlap | Misrepresents conversational timing. | Preserve overlap when allowed. |
| Trusting forced alignment blindly | A wrong transcript can produce wrong timing. | Verify text first and review aligner output. |
| Excessive decimal places | Creates false confidence. | Match precision to the project specification. |
| Reordering segments to hide overlap | Destroys temporal relationships. | Preserve actual start and end values. |

## 13. Quality assurance and evaluation

A robust review combines structural validation with listening-based review.

### 13.1 Structural checks

For each segment:
- Start and end values are numeric.
- Start is non-negative.
- End is greater than start.
- End does not exceed the applicable audio duration.
- The asset ID exists.
- Required text or event labels are present.
- The time unit is explicit and consistent.
- Segment IDs are unique.
- Speaker or event labels belong to the approved taxonomy.

For a chronologically sorted list, start times should be non-decreasing. Do not require each segment's start to be after the previous segment's end if overlap is allowed.

### 13.2 Overlap checks

An overlap is not automatically an error. Validate it against the task policy:
- Is overlap allowed between different speakers?
- Can speech overlap with non-speech events?
- Are same-speaker overlaps permitted?
- Does the format support multiple simultaneous layers?

Flag unexpected overlap for review rather than automatically deleting or shifting it.

### 13.3 Boundary deviation

When a reference alignment exists, compare each annotated boundary with the reference:

    absolute_boundary_error = abs(annotated_time - reference_time)

For example, if a reference start is 2.400 seconds and an annotation starts at 2.460 seconds, the absolute deviation is 0.060 seconds, or 60 milliseconds.

A project may report mean absolute boundary error, median error, percentage of boundaries within tolerance, or other metrics. Always define whether the evaluation includes starts, ends or both.

### 13.4 Coverage and completeness

Check that all required spoken words or events have segments and that segments do not extend into unrelated silence. A useful review compares the aligned segment sequence with the verified transcript.

### 13.5 Word error rate is not an alignment metric

Word error rate (WER) evaluates differences between a hypothesis transcript and a reference transcript. It does not directly measure timestamp accuracy. A transcript may have low WER but poor timing, or accurate timing for the words it contains but omissions in the transcript.

Use metrics that match the task: text accuracy for transcription, boundary deviation for timing, and the appropriate event or speaker metrics for additional annotation layers.

### 13.6 Adjudication

When annotators disagree:
1. Identify the exact asset and disputed boundary.
2. Replay sufficient context before and after the event.
3. Check the project's boundary convention.
4. Compare the evidence and any tool output.
5. Apply the agreed rule.
6. Record the decision if the workflow requires it.
7. Update guidance when the disagreement reveals an unclear rule.

Do not resolve a disagreement by averaging two timestamps without checking the audio and policy.

## 14. Ethics, privacy and responsible handling

Audio can contain names, addresses, personal conversations and other sensitive information. Work only with recordings that the project is authorised to use.

- Use synthetic or properly licensed and consented recordings for practice.
- Do not upload client audio to an unapproved transcription or alignment service.
- Do not share recordings or transcripts outside authorised channels.
- Avoid placing unnecessary personal information in annotation notes.
- Follow retention, access-control and deletion instructions.
- Do not infer a speaker's identity or sensitive characteristics from a timestamping task.
- Report corrupted, mislabelled or unexpectedly sensitive files through the approved process.

A technically accurate annotation is not automatically an ethically authorised one.

## 15. Practical worked example

Consider a synthetic recording with the following verified transcript:

"Good morning. Please open the file."

The project requests word-level timestamps in seconds. After listening, an annotator records:

| Segment | Start | End | Text |
|---|---:|---:|---|
| 1 | 0.40 | 0.82 | Good |
| 2 | 0.83 | 1.20 | morning. |
| 3 | 1.55 | 1.88 | Please |
| 4 | 1.90 | 2.18 | open |
| 5 | 2.20 | 2.38 | the |
| 6 | 2.40 | 2.82 | file. |

The gap between 1.20 and 1.55 seconds is a pause. It is not an error if the project permits unlabelled silence.

Review questions:
- Does the first segment include the audible initial consonant?
- Does the second segment include the complete final syllable?
- Does the pause remain outside the word segments?
- Are all words in the verified transcript represented?
- Do the times fit within the asset duration?
- Does the output use seconds consistently?

The values are illustrative and should not be treated as reference timestamps for an actual recording.

## 16. Practical labs

Use only synthetic audio you create or recordings whose licence and consent permit the intended practice. The labs are included for the finished GeekHub Skills Lab curriculum; they do not need to be completed while reading these notes.

### Lab 1 — Convert samples and time units

**Objective:** Practise the mathematics behind audio timelines.

Given a recording sampled at 16,000 Hz:
1. Convert sample 48,000 to seconds.
2. Convert 3.25 seconds to a sample index.
3. Convert 2,750 milliseconds to seconds.
4. Explain why sample 48,000 represents a different time in a 48 kHz recording.

**Expected reasoning:** divide samples by samples per second; multiply seconds by sample rate; divide milliseconds by 1,000.

### Lab 2 — Create utterance-level segments

**Objective:** Apply a consistent broad segmentation policy.

Use a short synthetic recording containing three spoken utterances separated by pauses.
1. Listen to the entire recording.
2. Mark each utterance's start and end.
3. Leave pauses unlabelled if the brief requires that policy.
4. Record the transcript and timestamps.
5. Review each boundary with repeated playback.

**Deliverable:** an utterance-level annotation table and a short note describing the boundary policy used.

### Lab 3 — Align words

**Objective:** Build a word-level transcript.

Use the sentence "The team will review the final document tomorrow."
1. Verify the words against the recording.
2. Create one segment per word.
3. Assign start and end times.
4. Preserve natural gaps and coarticulation according to the brief.
5. Check that no word is omitted or duplicated.

**Deliverable:** a word-level JSON file or table.

### Lab 4 — Annotate overlap

**Objective:** Preserve simultaneous speech.

Create or use a consented synthetic dialogue in which one speaker begins before another finishes.
1. Label the two speakers anonymously.
2. Mark each speech interval.
3. Preserve the overlap.
4. Explain why sorting segments by start time does not mean removing overlapping time ranges.

**Deliverable:** an overlapping-segment annotation and a brief explanation.

### Lab 5 — Validate a malformed annotation

**Objective:** Identify structural errors.

Review this deliberately flawed example:

    {
      "asset_id": "demo_002",
      "time_unit": "seconds",
      "duration": 5.0,
      "segments": [
        {"segment_id": "a", "start": 1.4, "end": 1.1, "text": "Hello"},
        {"segment_id": "b", "start": -0.2, "end": 0.3, "text": "there"},
        {"segment_id": "b", "start": 4.7, "end": 5.4, "text": "today"}
      ]
    }

Identify at least four issues and propose corrections. Do not invent replacement timestamps; state which values require checking against the audio.

### Lab 6 — Compare manual and automatic alignment

**Objective:** Develop critical review skills.

Take a verified transcript and compare:
- A manually aligned version.
- An automatic or forced-alignment output.

Inspect at least five boundaries. Record where the outputs differ, whether the difference is meaningful under the project tolerance, and what evidence supports the final decision.

**Deliverable:** a comparison log with boundary, manual value, tool value, decision and rationale.

## 17. Knowledge check

Answer each question before consulting the answer key.

1. What is the difference between segmentation and time alignment?
2. At 16,000 Hz, what time does sample 64,000 represent?
3. What is the sample index at 2.5 seconds in a 48,000 Hz recording?
4. Why is a timestamp with three decimal places not necessarily more accurate than one with two?
5. What is forced alignment, and why must the transcript be verified first?
6. If two speakers talk at the same time, should one segment automatically be shifted to remove overlap?
7. What is the difference between a structural timestamp check and an acoustic quality check?
8. Why does WER not measure timestamp accuracy?
9. If a clip begins 10 seconds into an original recording, how do you convert a clip-local timestamp of 2.4 seconds to original-recording time?
10. What should an annotator do when a word boundary is acoustically ambiguous?

### Answer key

1. Segmentation divides audio into units; time alignment assigns those units positions on the timeline.
2. 4 seconds: 64,000 divided by 16,000.
3. 120,000 samples: 2.5 multiplied by 48,000.
4. Decimal places describe precision of representation, not whether the boundary estimate matches the audio.
5. Forced alignment maps a supplied transcript to audio. An incorrect transcript can lead to misleading or failed alignment.
6. No. Preserve overlap when the task and schema allow it; follow the project's explicit policy.
7. A structural check tests fields, numeric ranges and ordering. An acoustic check listens to determine whether the boundaries match the recording.
8. WER measures transcript token errors, not the temporal distance between boundaries.
9. Add the crop offset: 10 + 2.4 = 12.4 seconds.
10. Replay the relevant context, apply the documented convention, record uncertainty if required and escalate unresolved cases.

## 18. Completion checklist

A learner should be able to demonstrate that they can:

- [ ] Explain the relationship between sample rate, sample index and time.
- [ ] Convert seconds, milliseconds and samples correctly.
- [ ] Distinguish utterance-, sentence-, phrase- and word-level segmentation.
- [ ] Apply the project's start- and end-boundary convention.
- [ ] Preserve natural pauses and permitted overlap.
- [ ] Identify clipped or uncertain speech without inventing missing content.
- [ ] Explain the difference between manual alignment, ASR timestamps and forced alignment.
- [ ] Validate timestamps and segment structures.
- [ ] Review boundary quality against the audio.
- [ ] Export a consistent, machine-readable annotation.

## 19. Completion criteria

The lesson is complete when the learner can produce a time-aligned annotation at the required granularity, explain the boundary decisions, validate the output, and identify cases requiring review or adjudication.

A successful submission should include:
1. A verified transcript.
2. Segments with valid start and end times.
3. An explicit time unit and segmentation policy.
4. Correct handling of pauses and overlap.
5. A validation report.
6. A short explanation of uncertain or disputed boundaries.

## 20. Further reading and tools

Use official documentation and project-approved tools. Tool interfaces and capabilities change, so confirm current requirements before use.

- **ELAN:** a tool for creating time-aligned annotations on audio and video.
- **Praat:** a speech analysis tool with waveform, spectrogram and TextGrid workflows.
- **Audacity:** an audio editor useful for listening, inspecting waveforms and navigating recordings.
- **Hugging Face documentation:** explore audio datasets, speech models and model-assisted workflows; verify licensing and data-handling rules before uploading or processing audio.
- **W3C WebVTT specification:** useful background for timed text and caption cues.
- **Project annotation handbook:** always the primary authority for the required schema, boundary rules and acceptance criteria.

---

**End of Module 05 · Lesson 03**

**Next lesson:** Module 05 · Lesson 04 — Speaker Diarization and Speaker Identification (already preserved in the course repository).
