# Module 09 · Lesson 05: Audio and Speech Annotation Tools and Workflows

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 09 — Annotation Tools and Professional Workflows  
**Lesson:** 05 — Audio and Speech Annotation Tools and Workflows  
**Estimated study time:** 3–4 hours  
**Prerequisites:** Modules 01–08 and Module 09 Lessons 01–04.

## 1. Introduction

Audio annotation turns sound into structured, time-aware information. Depending on the project, an annotator may transcribe speech, identify speakers, align words to timestamps, label vocal events, describe emotion or delivery, classify environmental sounds, or connect speech to audio and video.

Audio work is different from text annotation because the source is a continuous signal unfolding over time. The annotator must listen carefully, navigate the waveform, replay difficult regions, distinguish speakers and events, and preserve temporal boundaries. A transcript can contain the right words but still be wrong if its timestamps drift, speaker labels are inconsistent or non-speech vocalisations are omitted.

Professional audio annotation requires listening discipline, a clear annotation unit, consistent conventions, reliable tools, careful handling of uncertainty and validation of the exported timeline.

**Listen to the source. Mark what is audible. Align the evidence in time. Preserve speaker and event identity. Validate the result.**

This lesson is vendor-neutral. Tool interfaces and supported formats vary. Consult current documentation for the platform and schema selected by a project. Use only authorised recordings, and respect consent, privacy, retention and access requirements.

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Identify the main components of an audio annotation workspace.
2. Inspect audio assets and understand relevant technical metadata.
3. Navigate waveforms, playback controls and spectrograms.
4. Produce accurate verbatim or task-specific transcripts.
5. Segment speech and align words or utterances to timestamps.
6. Identify and diarise speakers consistently.
7. Annotate non-speech vocalisations and sound events.
8. Apply emotion, tone and paralinguistic labels only when supported.
9. Use playback speed, looping and audio filters responsibly.
10. Review ASR suggestions without automation bias.
11. Apply quality assurance and adjudication to audio annotations.
12. Validate exports, time units, speaker IDs and provenance.

## 3. Audio annotation tool landscape

Audio platforms support different combinations of tasks:

- Verbatim and clean transcription.
- Utterance- and sentence-level segmentation.
- Word-level timestamp alignment.
- Speaker diarization and speaker turns.
- Speaker attributes permitted by the project.
- Non-speech vocalisation annotation.
- Environmental sound and acoustic event classification.
- Emotion, tone and vocal delivery annotation.
- Audio captioning and soundscape description.
- Speech translation and language identification.
- Audio quality assessment.
- Human review of automatic speech recognition (ASR) or diarization output.

A platform may provide a waveform editor, transcript editor, speaker panel, event-label panel, playback controls and review queue. A specialist tool may offer phonetic analysis, spectrograms, forced alignment or detailed timeline editing.

Choose a tool based on the actual task, not a feature list alone. Confirm that the platform can represent the required annotation unit, precision, overlap, speaker structure and export schema.

## 4. Anatomy of an audio annotation workspace

### 4.1 Recording queue and task metadata

The queue identifies recordings, batches and task states. Confirm the recording ID, source, assigned task, language, project, guideline version and status before beginning.

Do not assume that two files with similar names contain the same recording. Check the identifier and duration.

### 4.2 Audio player

Common controls include:
- Play and pause.
- Seek and timeline navigation.
- Playback speed.
- Volume.
- Loop or repeat selection.
- Skip forward and backward.
- Channel selection, where available.
- Waveform zoom and timeline zoom.

Learn whether the time display uses seconds, milliseconds, samples or another unit. Confirm whether a selection loops precisely or includes a small buffer.

### 4.3 Waveform display

A waveform represents changes in signal amplitude over time. It can help locate pauses, speech bursts, clipping and broad acoustic events.

A waveform does not reveal the words being spoken. Similar-looking waveforms can correspond to different sounds, and quiet speech may be difficult to see at a broad scale.

### 4.4 Spectrogram

A spectrogram displays signal energy across time and frequency. It can help inspect speech structure, harmonics, fricatives, tones and other acoustic patterns.

Use it as supporting evidence, not as a substitute for listening. Spectrogram interpretation requires care, and visual patterns can be misleading without context.

### 4.5 Transcript and segment editor

The transcript editor may display:
- Utterance or sentence segments.
- Individual words.
- Start and end times.
- Speaker identifiers.
- Event and attribute labels.
- Confidence or review status.
- Notes and adjudication decisions.

Check how the editor handles punctuation, overlapping speech, blank segments and non-speech events.

### 4.6 Speaker and label panels

Speaker panels manage speaker IDs and permitted descriptors. Label panels hold the approved taxonomy for events, vocalisations, emotion, delivery or recording conditions.

Never create new speaker IDs or labels casually. Follow the project's naming and identity rules.

## 5. Audio asset inspection and technical metadata

Before annotating, confirm that the audio is usable and that the tool interprets it correctly.

### 5.1 Core metadata

Relevant fields may include:
- File name and recording ID.
- Duration.
- Sample rate, measured in samples per second (Hz).
- Number of channels.
- Bit depth or encoding characteristics.
- Codec and container format.
- File size.
- Language or locale, if supplied.
- Recording source and provenance.
- Known transformations or processing history.

Metadata describes the file; it does not establish what the recording contains.

### 5.2 Sample rate and sample position

Sample rate determines how many samples represent one second of audio. For example, at 16,000 samples per second, one second contains 16,000 samples per channel.

A sample index can be converted to time using:

\[
t = \frac{n}{f_s}
\]

where \(n\) is the sample index and \(f_s\) is the sample rate in samples per second.

Do not confuse sample indices with milliseconds. A coordinate or timestamp interpreted using the wrong unit can shift every annotation.

### 5.3 Channels and stereo audio

A recording may contain mono or multiple channels. Stereo channels may provide useful spatial or source separation information, but they may also contain different microphone levels or noise.

Confirm whether the project requires:
- Listening to a combined mix.
- Inspecting channels independently.
- Annotating channel-specific speakers.
- Preserving the original channel structure.

Do not downmix or discard channels unless the workflow authorises it.

### 5.4 Clipping, noise and silence

Listen for:
- Clipping or distortion.
- Background noise.
- Very low volume.
- Missing sections.
- Abrupt cut-offs.
- Long silence.
- Channel imbalance.
- Dropouts or corrupted audio.

Do not silently repair or denoise the source. If enhanced playback is permitted, preserve the original and record the transformation where required.

### 5.5 Asset identity and integrity

Check the file opens, plays to its expected duration and corresponds to the task. Report corrupted, empty, duplicated or mismatched files. Do not replace a source file with a locally modified copy without approval.

## 6. Audio navigation and listening technique

### 6.1 Global listening pass

Begin with a full or representative listen when the task permits. Understand the recording's structure, language, number of apparent speakers, background conditions and broad events.

Avoid committing to uncertain speaker identities or emotion labels after hearing only a tiny fragment.

### 6.2 Focused replay

Replay short regions when:
- A word is unclear.
- A speaker transition occurs.
- Speech overlaps.
- A vocalisation is ambiguous.
- A timestamp boundary needs refinement.
- A sound event begins or ends gradually.

Use enough surrounding context to interpret the fragment. Extremely short isolated playback can remove useful linguistic and acoustic context.

### 6.3 Playback speed

Slower playback can help inspect rapid speech, but excessive slowing may distort perceived timing or sound quality. Faster playback can help review long recordings but may hide detail.

Use normal speed to confirm final decisions unless the task defines another listening method. Remember that playback speed is not the source timeline.

### 6.4 Looping and selection

Loop a selected region to compare alternative interpretations. Check that the selection starts and ends where intended. A loop that cuts off a consonant or includes the next speaker can mislead.

### 6.5 Listening notes

For difficult sections, record concise notes about the issue, such as:
- Possible word boundary.
- Competing transcription hypotheses.
- Speaker change.
- Overlapping speech.
- Unclear event type.

Notes should describe uncertainty without introducing unsupported personal assumptions.

## 7. Transcription editors and verbatim conventions

Transcription records the spoken linguistic content according to the project's rules.

### 7.1 Verbatim levels

A project may request:
- **Strict verbatim:** preserve spoken words, repetitions, fillers and disfluencies according to detailed rules.
- **Clean verbatim:** remove specified non-semantic disfluencies while preserving meaning.
- **Edited transcript:** apply broader editorial conventions, usually for readability rather than acoustic fidelity.

These are not interchangeable. Follow the requested level.

### 7.2 Speech versus non-speech

Distinguish spoken lexical content from non-speech vocalisations such as laughter, coughing, crying, gasping or sighing. Some vocal sounds may function as words or discourse markers in a language. Follow the project's linguistic convention.

### 7.3 Punctuation and casing

Punctuation is usually inferred from syntax, prosody and project rules; it is not a directly audible event in the same way as a word. Apply a consistent convention for sentence boundaries, capitalisation, numbers, abbreviations and names.

Do not use punctuation to invent certainty where the speech is unclear.

### 7.4 Unintelligible speech

If speech is audible but cannot be reliably understood, use the project's exact unintelligible-speech label or convention. If only part of an utterance is unclear, preserve the recoverable words and mark only the unresolved span.

Do not guess a word from topic context alone.

### 7.5 Multilingual and code-switched speech

Preserve the spoken language and code-switching as instructed. Confirm spelling conventions, script, diacritics, transliteration and treatment of borrowed words.

Avoid normalising a speaker's language into a different language unless translation or normalisation is explicitly required.

## 8. Segmentation and timestamp alignment

Segmentation divides a recording into defined units. Alignment attaches those units to points or intervals on the audio timeline.

### 8.1 Annotation units

A project may require:
- Recording-level labels.
- Speaker turns.
- Utterance-level segments.
- Sentence-level segments.
- Word-level segments.
- Phoneme-level alignment.
- Sound-event intervals.

Use the required unit consistently. Do not create word-level timestamps in a sentence-level task unless requested.

### 8.2 Start and end boundaries

A segment generally has a start and end time. The guideline should define how to handle:
- Initial and final silence.
- Breath sounds.
- Coarticulation.
- Plosives and weak consonants.
- Pauses within phrases.
- Overlapping speech.
- Uncertain boundaries.

The exact acoustic boundary can be difficult to identify. Apply the project's tolerance and boundary convention consistently.

### 8.3 Word-level alignment workflow

1. Listen to the full utterance.
2. Confirm the transcript.
3. Identify the first audible evidence for each word under the boundary rule.
4. Place start and end times.
5. Replay boundary regions.
6. Check adjacent words for gaps or unintended overlap.
7. Verify punctuation and tokenisation conventions.
8. Review the complete utterance at normal speed.

### 8.4 Overlap and simultaneous speech

Two speakers may talk at the same time. A timeline that forces all segments into a single non-overlapping sequence cannot represent this accurately.

Use separate speaker tracks or overlapping intervals if the schema supports them. Do not shift one speaker's timestamps merely to avoid overlap.

### 8.5 Timestamp precision

A tool may display milliseconds, but that does not mean every task requires millisecond-level accuracy. Follow the required tolerance and avoid false precision.

Validate:
- Start time is not later than end time.
- Times fall within recording duration.
- Units are consistent.
- Overlap is intentional and permitted.
- Segment order follows the schema's rules.

## 9. Speaker diarization and speaker identity

Diarization determines who spoke when. It is distinct from identifying a person's real-world identity.

### 9.1 Speaker IDs

Use stable, recording-local or project-defined IDs, such as SPEAKER_01 and SPEAKER_02. Confirm whether IDs are assigned by first occurrence or another rule.

Do not merge two voices because they sound similar, and do not split one speaker merely because the speaker changes volume, emotion or distance from the microphone.

### 9.2 Speaker turns

A speaker turn is a continuous contribution by one speaker under the project's segmentation convention. Turns may be separated by another speaker, a pause or a defined event.

### 9.3 Voice changes and recording conditions

A speaker may sound different when whispering, shouting, laughing, moving away from the microphone or speaking through a telephone. Consider context before assigning a new ID.

### 9.4 Overlapping speakers

Annotate each speaker's contribution independently when the tool and schema allow. If a voice cannot be attributed confidently, use the approved unknown or uncertain speaker value.

### 9.5 Speaker descriptions

Some projects permit limited acoustic descriptions, such as perceived pitch range or speaking style. Use only approved, observable descriptors. Do not infer a person's name, ethnicity, nationality, health condition or other sensitive personal characteristics from voice.

## 10. Non-speech vocalisations and acoustic events

### 10.1 Non-speech vocalisations

Examples include:
- Laughter.
- Coughing.
- Sneezing.
- Sighing.
- Gasping.
- Crying.
- Screaming.
- Humming.
- Throat clearing.

Apply the project's taxonomy and segmentation rules. Decide whether the event receives a speaker ID, an event label, a timestamp interval or a combination.

### 10.2 Environmental sound events

Examples include:
- Door closing.
- Vehicle passing.
- Alarm ringing.
- Dog barking.
- Footsteps.
- Music.
- Rain.
- Machinery.
- Impact or breaking sound.

Annotate only the event classes and detail level required. Do not infer the exact source when the sound does not support it.

### 10.3 Continuous and repeated events

A continuous background sound may be represented as one interval or several intervals depending on the task. Repeated events may require separate instances.

The guideline should define when a sound stops, resumes or changes class.

### 10.4 Speech and event overlap

A door slam may occur while a person speaks. Both may need separate intervals. Preserve overlap rather than forcing one event to replace another.

## 11. Emotion, tone and vocal delivery

These labels describe different dimensions and should not be conflated.

- **Emotion:** a task-defined interpretation of affect conveyed in the voice.
- **Tone:** a broader quality or communicative stance, if defined by the taxonomy.
- **Vocal delivery:** how speech is produced, such as whispering, shouting, laughing or crying.
- **Acoustic properties:** measurable or perceptual characteristics such as pitch, intensity or speaking rate.

### 11.1 Evidence-based labelling

Use audible evidence and operational definitions. Do not infer emotion from the transcript alone. The same sentence can be spoken with different vocal qualities.

### 11.2 Neutral and unknown labels

If neutral is a defined class, use it only according to the rule. If evidence is insufficient, use the project's unknown, unclear or not-applicable state rather than forcing a label.

### 11.3 Avoid over-interpretation

A loud voice is not automatically angry. A quiet voice is not automatically sad. Laughter does not always indicate happiness. Labels must follow the task definition and available acoustic evidence.

## 12. Speech recognition and AI-assisted annotation

ASR systems may generate transcripts, timestamps, language predictions or speaker suggestions. These outputs can speed up work but require human verification.

### 12.1 Review workflow

1. Confirm the correct audio file.
2. Listen independently or follow the project's blind-review procedure.
3. Compare the ASR transcript with the audio.
4. Correct omissions, substitutions and insertions.
5. Check names, numbers, code-switching and disfluencies.
6. Review punctuation and segmentation.
7. Verify timestamps and speaker assignments.
8. Mark unresolved sections using the approved convention.

### 12.2 Common ASR errors

- Homophones and similar-sounding words.
- Proper names.
- Accents and dialects.
- Low-volume speech.
- Background noise.
- Overlapping speakers.
- Code-switching.
- Numbers, dates and abbreviations.
- Laughter or other vocalisations mistaken for words.
- Hallucinated words during silence or noise.

### 12.3 Automation bias

Do not assume a fluent transcript is accurate. Model confidence may be poorly calibrated and may not reflect the difficulty of a specific word or speaker.

Keep independent human evidence and review all required fields.

## 13. Efficient audio annotation practices

### 13.1 Work in manageable passes

A useful workflow separates:
1. Asset and task verification.
2. Global listening.
3. Transcript drafting.
4. Speaker assignment.
5. Segmentation and alignment.
6. Event and attribute annotation.
7. Self-review.
8. Submission and export validation.

Some projects require a different order. Follow the official workflow where one exists.

### 13.2 Keyboard shortcuts

Learn shortcuts for play/pause, seek, playback speed, looping, segment creation, saving and undo. Verify shortcut behaviour before using it on production data.

### 13.3 Autosave and task locking

Understand autosave timing, task assignment locks, submission and reopening behaviour. Confirm that edits persist before leaving a task.

### 13.4 Avoid context switching errors

Do not switch rapidly between recordings without checking the active ID. Keep notes tied to the correct task and avoid copying speaker IDs or labels between unrelated recordings.

### 13.5 Throughput and quality

Measure productivity alongside accuracy, timestamp quality, correction rate and review outcomes. Fast completion is not successful if the transcript or alignment is unreliable.

## 14. Audio annotation quality assurance

### 14.1 Self-review

Before submission:
- Replay the complete recording or required sample.
- Check transcript fidelity against the audio.
- Review disfluencies and non-speech events.
- Check speaker IDs and turn changes.
- Verify overlap.
- Inspect segment boundaries.
- Check emotion and delivery labels.
- Confirm task-specific uncertainty conventions.
- Verify save and submission status.

### 14.2 Reviewer checks

A reviewer should assess:
- Transcript accuracy.
- Completeness of speech and event labels.
- Speaker consistency.
- Timestamp alignment.
- Segmentation conventions.
- Correct use of uncertainty labels.
- Language and script conventions.
- Schema compliance.
- Source and provenance integrity.

### 14.3 Error categories

Useful error categories include:
- Substitution: incorrect word.
- Deletion: omitted audible content.
- Insertion: text not supported by audio.
- Boundary error: incorrect start or end.
- Speaker error: incorrect or inconsistent speaker assignment.
- Event omission: missing vocalisation or sound event.
- Label error: unsupported or incorrect attribute.
- Format error: invalid or missing required fields.

### 14.4 Adjudication

When annotators disagree, compare the audio evidence and the exact guideline rule. Record the resolution and update guidance when a recurring ambiguity is discovered.

Do not resolve disagreements by choosing the longest transcript or the most confident annotator without examining evidence.

## 15. Audio annotation formats and export

The output format depends on the task and receiving system.

### 15.1 Common formats and representations

- **JSON/JSONL:** flexible representation for segments, words, speakers, labels, metadata and custom fields.
- **WebVTT:** time-aligned cues commonly used for captions and subtitles.
- **SRT:** subtitle cues with start/end times and text; generally less expressive for rich speaker or event metadata.
- **ELAN EAF:** tier-based annotation format used for time-aligned linguistic and multimodal work.
- **Praat TextGrid:** tier-based representation for intervals and points.
- **RTTM:** commonly used for diarization and speaker-turn evaluation.
- **CTM:** commonly used for time-aligned recognition output at token level.
- **WAV and other audio containers:** source or derived audio assets, not annotation formats by themselves.

Confirm the exact version and profile. A format's existence does not guarantee it can represent every field required by a project.

### 15.2 Example: word-level JSON segments

~~~json
{
  "recording_id": "AUD-0107",
  "duration_seconds": 4.8,
  "language": "en",
  "segments": [
    {
      "start": 0.42,
      "end": 0.91,
      "text": "Good",
      "speaker_id": "SPEAKER_01",
      "segment_type": "speech"
    },
    {
      "start": 0.93,
      "end": 1.38,
      "text": "morning.",
      "speaker_id": "SPEAKER_01",
      "segment_type": "speech"
    }
  ],
  "guideline_version": "1.0.0",
  "schema_version": "1.0.0"
}
~~~

This is illustrative, not a universal schema. A production specification must define timestamp units, boundary rules, tokenisation, speaker references, overlap handling and required metadata.

### 15.3 Export validation

Check:
1. Recording IDs resolve to the correct source.
2. Duration and sample metadata are accurate.
3. Timestamps use the declared unit.
4. Start and end values are valid.
5. Segments fall within the permitted timeline.
6. Speaker IDs are consistent and defined.
7. Overlaps are represented correctly.
8. Text, punctuation and event labels are preserved.
9. Required language and task metadata are present.
10. The receiving system can parse the export.

### 15.4 Provenance

Retain required source identifiers, schema and guideline versions, tool version, annotator/reviewer references according to access policy, transformation history, review status and export timestamp.

Do not include credentials, unnecessary personal details or unauthorised copies of recordings.

## 16. Worked example: short customer-support recording

Project: fictional English-language support recording.

Task requirements:
- Produce clean-verbatim transcription.
- Use word-level timestamps.
- Assign recording-local speaker IDs.
- Label laughter and other non-speech vocalisations.
- Mark unintelligible speech only when a word cannot be recovered.
- Preserve overlapping speech where present.

### Step 1 — Verify the asset

Confirm the recording ID, duration, channel count and expected language. Check that the recording plays from beginning to end.

### Step 2 — Listen globally

Identify the apparent number of speakers, the broad conversation structure and any obvious sound events. Do not finalise identities from a single short fragment.

### Step 3 — Draft the transcript

Listen to each utterance and enter the words using the clean-verbatim convention. Preserve meaning and apply the specified disfluency rules.

### Step 4 — Assign speaker IDs

Assign IDs according to first occurrence. Recheck voice changes against the surrounding context before creating a new speaker.

### Step 5 — Align words

Place word-level boundaries and replay uncertain regions. Check that times are in seconds and remain within the recording duration.

### Step 6 — Annotate vocal events

If a speaker laughs during a phrase, represent the event according to the project's overlap and vocalisation rules. Do not automatically label laughter as happiness.

### Step 7 — Review and export

Replay the recording while following the transcript. Verify speaker consistency, event coverage and boundaries. Export and validate the JSON against the project schema.

## 17. Practical labs

These labs are designed for later practice in GeekHub Skills Lab. Use recordings that are synthetic, openly licensed or otherwise authorised. Do not upload private conversations or identifiable recordings without the required permission.

### Lab 1 — Audio workspace and asset inspection

**Objective:** Understand the audio annotation interface and inspect source assets.

**Tasks:**
1. Open a training project with at least 10 authorised audio files.
2. Identify the queue, player, waveform, transcript editor, speaker panel and label panel.
3. Record file IDs, duration, sample rate and channel count.
4. Listen for clipping, noise, silence and corruption.
5. Test seek, loop, playback speed and save behaviour.
6. Record any metadata or playback mismatch.

**Deliverable:** Audio asset inspection sheet and workspace checklist.  
**Acceptance criteria:** Each asset is correctly identified and source issues are reported rather than silently modified.

### Lab 2 — Verbatim transcription

**Objective:** Produce a faithful transcript under a defined convention.

**Tasks:**
1. Select five short authorised recordings.
2. Review the project's strict- or clean-verbatim rules.
3. Transcribe each recording.
4. Mark unclear speech using the approved convention.
5. Review fillers, repetitions, names, numbers and code-switching.
6. Replay each recording while checking the transcript.

**Deliverable:** Transcript set and uncertainty log.  
**Acceptance criteria:** Text is supported by the audio and follows the chosen transcription convention.

### Lab 3 — Segmentation and word-level timestamps

**Objective:** Align transcript units to the audio timeline.

**Tasks:**
1. Use five short recordings with clear speech.
2. Confirm transcripts before alignment.
3. Create the required utterance or word segments.
4. Set start and end times.
5. Inspect pauses, coarticulation and word boundaries.
6. Validate units, duration and permitted overlap.

**Deliverable:** Time-aligned transcript and boundary QA sheet.  
**Acceptance criteria:** Timestamps are consistent, valid and within the project's tolerance.

### Lab 4 — Speaker diarization

**Objective:** Maintain consistent speaker identities.

**Tasks:**
1. Select recordings containing two or more speakers.
2. Assign speaker IDs according to the project rule.
3. Mark speaker turns.
4. Include one example of overlapping speech.
5. Review voice changes caused by emotion, distance or delivery.
6. Document any uncertain speaker attribution.

**Deliverable:** Speaker-labelled transcript and diarization notes.  
**Acceptance criteria:** IDs remain stable and uncertainty is not resolved by guessing.

### Lab 5 — Vocalisations and environmental events

**Objective:** Annotate non-speech sounds and events.

**Tasks:**
1. Select authorised recordings containing vocalisations or environmental sounds.
2. Apply the approved event taxonomy.
3. Mark start and end times.
4. Assign speaker IDs to vocalisations only where required and supported.
5. Represent simultaneous speech and sound events.
6. Review event completeness.

**Deliverable:** Event annotation set and event coverage report.  
**Acceptance criteria:** Events are correctly classified and temporally aligned.

### Lab 6 — Emotion, tone and delivery

**Objective:** Distinguish affective interpretation from vocal production.

**Tasks:**
1. Review the project's definitions for emotion, tone and delivery.
2. Annotate a small set of clearly defined examples.
3. Include loud, quiet, laughing and neutral-sounding speech.
4. Record the audible evidence supporting each label.
5. Identify examples where the label is uncertain.
6. Compare decisions against the guideline.

**Deliverable:** Paralinguistic annotation sample and decision log.  
**Acceptance criteria:** Labels are evidence-based and the annotator does not infer emotion from words alone.

### Lab 7 — ASR and diarization proposal review

**Objective:** Evaluate automatic suggestions critically.

**Tasks:**
1. Prepare a small authorised audio set with reference transcripts.
2. Compare ASR output with the source audio.
3. Categorise substitutions, deletions and insertions.
4. Inspect names, code-switching, noise and overlapping speech.
5. Review any proposed speaker turns.
6. Record corrections and remaining uncertainty.

**Deliverable:** ASR/diarization evaluation report.  
**Acceptance criteria:** Suggestions are independently verified and measured against a defensible reference.

### Lab 8 — Export and timeline validation

**Objective:** Validate audio annotations after export.

**Tasks:**
1. Export a sample with transcripts, timestamps, speakers and events.
2. Validate recording references and duration.
3. Check timestamp units and boundaries.
4. Confirm speaker IDs and overlap representation.
5. Load the output in a compatible viewer or validation script.
6. Document missing fields, parsing errors or timeline drift.

**Deliverable:** Validated audio annotation export and QA report.  
**Acceptance criteria:** The export is parseable, preserves required information and aligns with the source recording.

## 18. Knowledge check

### Questions

**1. What is the primary role of a waveform display?**

A. To reveal the exact words spoken.  
B. To visualise signal amplitude over time and support navigation.  
C. To assign speaker identity automatically.  
D. To replace listening.

**2. Why must sample rate and timestamp units be understood?**

A. They determine the speaker's name.  
B. Confusing samples, seconds and milliseconds can misplace annotations.  
C. They remove the need for duration checks.  
D. They affect only image annotation.

**3. What is strict verbatim transcription intended to preserve?**

A. Only the general meaning.  
B. Spoken content, including specified disfluencies and repetitions under the guideline.  
C. A polished editorial rewrite.  
D. Only complete sentences.

**4. What is diarization?**

A. Identifying when different speakers speak and assigning consistent speaker labels.  
B. Removing background noise.  
C. Translating speech.  
D. Converting audio to images.

**5. How should unintelligible speech be handled?**

A. Guess the most likely word from context.  
B. Use the project's uncertainty convention for only the unrecoverable portion.  
C. Delete the entire recording.  
D. Replace it with silence.

**6. Why can overlapping speech require separate timeline tracks or intervals?**

A. Because two speakers can speak at the same time.  
B. Because timestamps cannot contain decimals.  
C. Because speakers must never overlap.  
D. Because the waveform is always mono.

**7. Which statement about playback speed is correct?**

A. Slowed playback changes the original recording's timestamps.  
B. Playback speed is a listening aid; annotation times must refer to the source timeline.  
C. Faster playback always improves accuracy.  
D. Playback speed determines the sample rate.

**8. What is a speaker ID intended to represent in diarization?**

A. A verified real-world identity.  
B. A consistent speaker label within the scope defined by the project.  
C. The recording's file name.  
D. The speaker's emotional state.

**9. Which is a non-speech vocalisation?**

A. A clearly spoken noun.  
B. Laughter or coughing.  
C. A punctuation mark.  
D. A transcript paragraph.

**10. Why should emotion and vocal delivery be separate labels?**

A. They describe different dimensions and should not be conflated.  
B. They always mean exactly the same thing.  
C. Delivery is never audible.  
D. Emotion can be inferred from text alone.

**11. What is a common risk when reviewing ASR output?**

A. Automation bias: accepting fluent model output without listening carefully.  
B. The waveform becoming a polygon.  
C. Speaker IDs changing the sample rate.  
D. The audio duration disappearing.

**12. Which format is commonly used for subtitle cues?**

A. SRT or WebVTT.  
B. PNG only.  
C. Pascal VOC XML.  
D. COCO JSON only.

**13. What should happen when a sound event overlaps speech?**

A. Delete the speech segment.  
B. Preserve both annotations using the project's overlap representation.  
C. Move the event to a later time.  
D. Merge both into an invented word.

**14. Which check is essential after exporting time-aligned audio annotations?**

A. Confirm timestamps use the declared units and remain within the recording duration.  
B. Confirm every segment has the same text.  
C. Remove speaker references.  
D. Change the source audio to match the transcript.

**15. When should an audio task be escalated?**

A. When the source is corrupted, guidelines conflict or speech cannot be represented reliably with the available tool/schema.  
B. Whenever a recording contains two speakers.  
C. Only after submitting incorrect annotations.  
D. Never; the annotator should always guess.

### Answer key and explanations

1. **B** — A waveform helps locate signal activity and navigate time; it does not provide a transcript.
2. **B** — Time and sample units must be interpreted correctly to preserve alignment.
3. **B** — Strict verbatim preserves the specified spoken details rather than editorially cleaning them.
4. **A** — Diarization assigns consistent speaker labels to time-aligned speech.
5. **B** — Mark only the unresolved material using the defined convention; do not invent words.
6. **A** — Simultaneous contributions require a representation that allows overlapping intervals.
7. **B** — Playback controls do not change the source recording's time coordinate system.
8. **B** — A speaker ID is a project-defined annotation identity, not proof of a real person's identity.
9. **B** — Laughter and coughing are vocal events rather than lexical words.
10. **A** — Emotion, tone and vocal mechanics are related but distinct annotation dimensions.
11. **A** — Fluent recognition output can still contain omissions, substitutions, insertions and alignment errors.
12. **A** — SRT and WebVTT are widely used subtitle cue formats, though their capabilities differ.
13. **B** — Both events should be retained when the schema permits overlapping annotations.
14. **A** — Unit and duration checks catch common timeline errors.
15. **A** — Unresolvable source, guideline or representation problems require escalation, not guesswork.

## 19. Audio annotation quality checklist

### Asset and task
- [ ] Correct recording and task identifiers are confirmed.
- [ ] Duration, sample rate and channel count are checked.
- [ ] Audio plays correctly and source integrity is acceptable.
- [ ] Active language, taxonomy, schema and guideline versions are known.
- [ ] Recording access and permitted use are confirmed.

### Transcript and timeline
- [ ] Transcription convention is followed.
- [ ] Words are supported by the audio.
- [ ] Disfluencies and vocalisations are handled consistently.
- [ ] Unintelligible spans are marked without guessing.
- [ ] Segment units match the task.
- [ ] Start and end boundaries follow the defined rule.
- [ ] Timestamps use the correct units.
- [ ] Overlapping speech is preserved where required.

### Speakers and events
- [ ] Speaker IDs remain consistent.
- [ ] Speaker changes are evidence-based.
- [ ] Unknown attribution uses the approved value.
- [ ] Vocalisations and sound events are complete.
- [ ] Emotion, tone and delivery labels are distinct and supported.
- [ ] Simultaneous events are represented correctly.

### Review and export
- [ ] Transcript is checked against the source.
- [ ] ASR suggestions are independently verified.
- [ ] Required fields and speaker references are valid.
- [ ] Timestamps fall within recording duration.
- [ ] Export parses in the target system.
- [ ] Provenance and version metadata are preserved.
- [ ] Privacy and retention requirements are followed.

## 20. Common audio annotation tool mistakes

1. Starting without verifying recording identity or duration.
2. Treating waveform peaks as proof of particular words.
3. Confusing sample indices, seconds and milliseconds.
4. Applying clean-verbatim rules to a strict-verbatim task.
5. Guessing unintelligible words from context.
6. Omitting fillers, repetitions or non-speech events required by the task.
7. Creating inconsistent speaker IDs.
8. Forcing overlapping speech into a non-overlapping sequence.
9. Treating playback speed as a change to source timestamps.
10. Inferring emotion from sentence meaning alone.
11. Accepting ASR or diarization proposals without listening.
12. Ignoring clipping, channel imbalance or corrupted sections.
13. Using timestamp precision beyond the project's actual tolerance.
14. Exporting without checking time units and duration.
15. Sharing recordings or transcripts outside approved systems.

## 21. Further reading and reference points

Consult current official documentation and verify the exact version and profile used by your project.

- **Praat documentation:** Acoustic analysis, waveform and spectrogram inspection, and TextGrid annotation.
- **ELAN documentation:** Tier-based annotation of audio and multimodal recordings.
- **Audacity documentation:** Audio playback, waveform navigation, selection and basic inspection.
- **WebVTT specification:** Time-aligned text tracks and cue structure.
- **W3C Web Annotation Data Model:** General concepts for structured annotations.
- **OpenAI Whisper documentation and repository:** An example of automatic speech recognition; model output still requires task-specific human review.
- **Kaldi documentation:** Speech recognition and time-aligned output conventions, including common CTM-related workflows.
- **RTTM conventions:** Reference material for speaker diarization output and evaluation.

These are reference points, not endorsements. Check licensing, privacy, security, supported formats and project compatibility before selecting tools or processing recordings.

## 22. Completion criteria

You have completed this lesson when you can:

1. Inspect audio assets and verify their metadata.
2. Navigate a waveform and use playback controls effectively.
3. Produce a transcript under a defined verbatim convention.
4. Segment speech and align timestamps.
5. Maintain consistent speaker IDs and represent overlap.
6. Annotate non-speech vocalisations and environmental events.
7. Distinguish emotion, tone and vocal delivery.
8. Review ASR output without automation bias.
9. Apply self-review, quality assurance and adjudication.
10. Validate an export's time units, segments, speakers and provenance.

## 23. Lesson summary

Audio annotation tools provide the listening, timeline and labelling controls needed to turn recordings into structured data. Reliable work depends on verifying the source, understanding the task's transcription convention, using the correct annotation unit, maintaining speaker identity, aligning segments to the original timeline and distinguishing speech from non-speech events.

Waveforms and spectrograms support inspection but do not replace listening. ASR and diarization systems can accelerate production but must be checked against the recording. A professional annotator handles uncertainty transparently, preserves overlapping events when required and validates the exported structure before handoff.

**Verify the recording. Listen with context. Transcribe faithfully. Align precisely. Preserve speaker identity. Validate the timeline.**
