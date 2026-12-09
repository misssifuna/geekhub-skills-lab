# Module 05 · Lesson 07: Audio Classification and Environmental Sound Annotation

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 05 — Audio and Speech Annotation  
**Lesson:** 07  
**Estimated study time:** 180–240 minutes  
**Prerequisites:** Module 05, Lessons 01–06  
**Practice data:** Synthetic examples and properly licensed, consented audio only

## 1. Lesson purpose

Not every useful audio recording contains speech. A sound dataset may contain traffic, rain, machinery, alarms, footsteps, animals, household appliances, music, or complex mixtures of events. Even recordings that contain speech may also include environmental sounds that help describe the acoustic scene.

**Audio classification** assigns one or more labels to an audio recording or segment. **Environmental sound annotation** identifies and describes non-speech sounds in the recording, often with timestamps and event boundaries. These tasks support applications such as sound search, accessibility, smart devices, industrial monitoring, environmental research, and audio understanding systems.

The challenge is that real-world audio is layered and ambiguous. A recording may contain a vehicle passing while rain falls and people speak in the background. One sound may mask another. Similar sources can sound different depending on distance, recording equipment, and environment. A label may describe the whole clip, a continuous soundscape, or a short event.

This lesson develops a practical approach to classifying audio, designing sound taxonomies, annotating events and soundscapes, handling overlap and uncertainty, and preparing consistent structured outputs.

**Core principle: label the sound evidence at the level the task requires; do not guess a source or context that the recording does not establish.**

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Explain audio classification and distinguish clip-level labels from event-level sound annotation.
2. Differentiate speech, vocalisations, animal sounds, environmental sounds, music, and recording artefacts.
3. Design and apply a practical sound-event taxonomy.
4. Distinguish single-label, multi-label, hierarchical, and time-localised classification.
5. Identify sound sources and acoustic characteristics without overclaiming certainty.
6. Annotate continuous backgrounds, discrete events, repeated events, and overlapping sounds.
7. Apply timestamps and boundaries consistently.
8. Represent labels, event attributes, confidence, and uncertainty in structured data.
9. Validate annotations and review common quality problems.
10. Explain ethical, privacy, and safety considerations in environmental audio projects.

## 3. What is audio classification?

Audio classification is the task of assigning a category or set of categories to audio based on its content.

Examples:
- classify a short clip as rain;
- identify a segment containing a siren;
- determine whether a recording includes speech;
- label a clip as indoor ambience;
- classify an audio window as machinery noise.

The correct output depends on the task. Some projects classify entire clips. Others identify events within a timeline. Some predict broad acoustic scene categories, while others label exact sound sources.

### 3.1 Four common annotation levels

| Level | What is labelled | Example |
|---|---|---|
| Clip-level | Entire recording | rain |
| Scene-level | Overall acoustic environment | busy street |
| Event-level | A distinct sound event | car horn at 4.2–4.8 s |
| Frame/window-level | Short fixed-duration windows | speech present in 1-second window |

Do not confuse these levels. A clip may be mostly quiet indoor ambience but contain one short alarm. A clip-level label alone may hide the alarm's timing.

### 3.2 Classification versus detection

- **Classification:** What category describes this audio or segment?
- **Detection:** Does a particular sound occur, and when?
- **Event annotation:** Which sound events occur, what are their boundaries, and what attributes describe them?
- **Soundscape description:** What is happening acoustically across the recording?

A project may combine these tasks, but each output should have a clear definition.

## 4. Categories of audio content

Audio datasets may contain several broad kinds of content.

### 4.1 Speech and human vocalisations

Examples:
- conversation;
- announcements;
- singing;
- laughter;
- coughing;
- crying.

Module 05 Lessons 02–06 cover speech transcription, disfluencies, vocal events, diarization, and paralinguistic annotation. In a general sound-event project, these may be included as categories, but do not replace a specialised speech annotation schema with a generic sound label if the brief requires detailed speech work.

### 4.2 Animal vocalisations

Examples:
- dog barking;
- birdsong;
- cat meowing;
- insect calls;
- frog croaking.

Only label animal sources at the specificity supported by the audio and task. A short chirp may support bird_call without supporting a precise species identification.

### 4.3 Natural and weather sounds

Examples:
- rain;
- thunder;
- wind;
- flowing water;
- ocean waves;
- rustling leaves.

A sound may be natural without its exact source being certain. For instance, a continuous rushing sound might be water, wind, or machinery. Use a broad acoustic description or unknown label if the source cannot be established.

### 4.4 Human-made environmental sounds

Examples:
- vehicle engines;
- horns;
- footsteps;
- doors;
- alarms;
- tools;
- appliances;
- industrial machinery.

Distinguish a source category from an acoustic description. “Metallic impact” describes a sound quality; “hammer” identifies a likely source. Use the source label only when supported.

### 4.5 Music and media

Examples:
- instrumental music;
- singing;
- television audio;
- notification tones;
- recorded announcements.

Music can be continuous background audio or a distinct event. A project may label genre, instruments, tempo, or mood, but those are separate tasks and require their own definitions.

### 4.6 Recording artefacts

Examples:
- clipping;
- microphone handling noise;
- wind buffeting the microphone;
- electrical hum;
- compression distortion;
- dropouts.

Recording artefacts describe the capture process rather than an environmental source. Keep them in a separate annotation layer when the project needs both.

## 5. Designing a sound taxonomy

A taxonomy organises labels into categories and subcategories. A good taxonomy should be understandable, sufficiently complete for the task, and consistent across annotators.

### 5.1 Example hierarchical taxonomy

| Parent category | Child label examples |
|---|---|
| human_sound | speech, laughter, cough, footsteps |
| animal_sound | bird_call, dog_bark, cat_meow |
| weather | rain, thunder, wind |
| water | flowing_water, waves, dripping |
| transport | engine, horn, braking, passing_vehicle |
| machinery | motor, fan, generator, power_tool |
| household | door, appliance, utensil, running_tap |
| music | instrumental_music, singing, rhythmic_percussion |
| alarm_signal | siren, smoke_alarm, timer_beep |
| recording_artifact | clipping, handling_noise, dropout |

This taxonomy is illustrative. A real project should adapt it to the target use case. A dataset about urban transport may need detailed vehicle classes; a general accessibility dataset may need broader sound descriptions.

### 5.2 Parent and child labels

Use the most specific label supported by the evidence and required by the project.

Example:
- parent: transport
- child: vehicle_horn

If the sound is clearly a horn but the vehicle type is unclear, do not guess car_horn or truck_horn. A broader label is more accurate than a false precise label.

### 5.3 Mutually exclusive versus multi-label categories

Some classification tasks require one label only. Others allow multiple simultaneous labels.

**Single-label example:** choose one dominant acoustic scene category.

**Multi-label example:** rain, traffic, and speech may all be present in the same clip.

The annotation instructions must explain:
- whether labels can coexist;
- whether a dominant label is required;
- how to label background sounds;
- whether parent and child labels may both appear;
- how to handle uncertain or partially audible events.

### 5.4 Avoid taxonomy problems

Common taxonomy problems include:
- overlapping definitions;
- labels that mean different things to different annotators;
- excessive detail unsupported by audio;
- missing categories for common events;
- mixing sound source, emotion, scene, and recording quality in one flat list.

Define each label with inclusion criteria, exclusion criteria, examples, and boundary rules.

## 6. Acoustic descriptions and source identification

A sound can be described in more than one way.

**Source label:** what produced the sound, when supported.

**Acoustic description:** what the sound is like.

Useful acoustic dimensions may include:
- continuous or intermittent;
- tonal or noisy;
- impulsive or sustained;
- low-frequency or high-frequency;
- rhythmic or irregular;
- loud or quiet relative to the recording;
- near or distant, when the task permits;
- reverberant or dry.

Example:
- source: alarm;
- acoustic description: repeating high-pitched beeps.

Do not infer distance, location, or source identity unless the audio supports it. Microphone gain and room acoustics can make a nearby source sound quiet or a distant source sound prominent.

### 6.1 Use conservative source labels

If a sound resembles a siren but could be a musical effect, do not automatically label it as an emergency vehicle. A broad label such as rising_falling_tone may be appropriate if the task includes acoustic descriptions.

The objective is not to demonstrate how many sources an annotator can guess. It is to provide reliable labels.

## 7. Continuous soundscapes and discrete events

Environmental audio contains both continuous layers and short events.

### 7.1 Continuous background sounds

Examples:
- steady rain;
- air conditioning;
- road ambience;
- crowd murmur;
- flowing river.

These may be annotated as intervals covering the time the sound is present. If the sound fades or stops, boundaries should reflect the project policy.

### 7.2 Discrete events

Examples:
- a single door slam;
- a horn;
- a glass breaking;
- one dog bark;
- a short alarm beep.

Each event may have its own start and end time.

### 7.3 Repeated events

A sequence of repeated sounds may be represented as:
- separate events;
- one event with repetition count;
- one continuous event interval.

The correct choice depends on the task. Define a consistent rule for repeated footsteps, barking, beeps, or impacts.

### 7.4 Background versus foreground

Foreground and background describe the relative prominence of a sound in a recording, not necessarily its physical distance.

A project may include an attribute such as:
- foreground;
- background;
- ambient.

Define how annotators should decide. Do not assume that the loudest source is always the most important.

## 8. Overlapping sounds and complex scenes

Multiple sounds can occur simultaneously. A busy street may contain engines, tyres on wet pavement, horns, footsteps, and conversation.

Do not force overlapping events into a sequential list if the annotation format supports independent time intervals.

Example:

| Event | Start | End |
|---|---:|---:|
| rain | 0.0 | 10.0 |
| passing_vehicle | 2.1 | 5.8 |
| horn | 3.4 | 3.9 |
| footsteps | 6.2 | 7.1 |

The rain may continue throughout the other events. That is not an annotation error.

### 8.1 Masking and partial audibility

One sound may obscure another. If a horn is audible but its exact source is masked, label the horn without guessing the vehicle. If speech is present but unintelligible, use the relevant speech policy rather than inventing words.

### 8.2 Event separation

Separate events when:
- there is a meaningful pause;
- the source changes;
- the event category changes;
- the project requires instance-level records.

Merge events only when the policy defines them as one continuous event or sequence.

## 9. Time boundaries and segmentation

Use the timestamp principles from Lesson 03.

- Start at the first audible evidence of the event.
- End at the last audible evidence.
- Represent continuous sounds as intervals.
- Represent short events with appropriately narrow boundaries.
- Allow overlaps when sounds genuinely overlap.
- Keep all times within the recording duration.
- Apply the project's tolerance and precision rules.
- Do not create artificial gaps or merge distinct sources for convenience.

Some projects use fixed windows, such as one-second or ten-second segments. Others use event-driven boundaries. Do not mix the two methods without clear instructions.

## 10. Attributes and metadata

An event may have more information than its category.

Possible attributes include:
- source family;
- acoustic quality;
- continuous / intermittent;
- foreground / background;
- repetition count;
- approximate intensity category;
- confidence;
- uncertainty;
- speaker or source track ID, when supported;
- review status.

Only include attributes that the project defines. A long list of subjective fields can reduce consistency rather than improve the dataset.

### 10.1 Example event schema

```json
{
  "recording_id": "synthetic_soundscape_007",
  "duration": 10.0,
  "events": [
    {
      "event_id": "evt_001",
      "start": 0.0,
      "end": 10.0,
      "category": "weather",
      "label": "rain",
      "layer": "background",
      "continuity": "continuous",
      "confidence": 0.96
    },
    {
      "event_id": "evt_002",
      "start": 2.1,
      "end": 5.8,
      "category": "transport",
      "label": "passing_vehicle",
      "layer": "foreground",
      "continuity": "single_event",
      "confidence": 0.88
    },
    {
      "event_id": "evt_003",
      "start": 3.4,
      "end": 3.9,
      "category": "transport",
      "label": "vehicle_horn",
      "layer": "foreground",
      "continuity": "single_event",
      "confidence": 0.93
    }
  ]
}
```

The example intentionally allows the horn and vehicle intervals to overlap with rain and with each other.

### 10.2 Clip-level multi-label example

```json
{
  "recording_id": "synthetic_soundscape_008",
  "clip_labels": [
    "rain",
    "traffic",
    "human_speech"
  ],
  "classification_mode": "multi_label"
}
```

This format identifies categories present in the clip but does not show when they occur. Use event-level annotations when timing matters.

## 11. Quality assurance and validation

### 11.1 Structural checks

A validator should check:
- recording ID is present and unique within the dataset;
- timestamps are numeric and non-negative;
- end is greater than start;
- event end does not exceed recording duration;
- category and label belong to the approved taxonomy;
- required attributes are present;
- confidence uses the documented scale;
- event IDs are unique;
- speaker/source IDs follow the project rules;
- overlapping intervals are allowed or rejected according to policy.

### 11.2 Semantic checks

Human review should ask:
- Is the source label supported by the recording?
- Is the label at an appropriate level of specificity?
- Were audible events missed?
- Were events invented?
- Are continuous sounds represented consistently?
- Are repeated events split or merged consistently?
- Are background and foreground attributes applied consistently?
- Were recording artefacts confused with environmental sounds?

### 11.3 Useful quality metrics

Projects may measure:
- clip-level classification accuracy;
- per-class precision, recall, and F1;
- multi-label precision/recall;
- event-based precision and recall;
- event F1 under a defined temporal-overlap threshold;
- boundary deviation;
- confusion matrices;
- inter-annotator agreement;
- unknown-label rate;
- adjudication rate.

For event-based evaluation, define what counts as a match. A predicted event may need the correct class and sufficient temporal overlap with the reference event. The threshold should be documented rather than assumed.

### 11.4 Adjudication

When annotators disagree:
1. Replay the same segment.
2. Identify whether the disagreement concerns source, class, boundary, continuity, or attribute.
3. Review the label definition.
4. Use a broader label if the precise source is unsupported.
5. Mark unknown or escalate when evidence remains insufficient.
6. Record the resolution and update guidance if necessary.

Do not reward confident guessing over careful uncertainty.

## 12. Common annotation errors

| Error | Why it matters | Better practice |
|---|---|---|
| Guessing an exact source | Creates false specificity | Use the broadest supported label |
| Using one clip label for every event | Hides timing and overlap | Add event intervals when required |
| Missing background sounds | Produces incomplete soundscapes | Listen for continuous layers |
| Treating all sound as foreground | Loses relative scene structure | Apply defined layer rules |
| Splitting repeated events inconsistently | Reduces comparability | Follow a sequence policy |
| Merging unrelated sounds | Confuses distinct events | Keep separate event records |
| Confusing speech with generic noise | Loses specialised speech information | Use the correct speech task |
| Confusing artefacts with environmental sources | Misrepresents the scene | Use a separate artefact category |
| Overusing unknown | Discards evidence that supports broader labels | Use the most specific justified category |
| Avoiding unknown entirely | Encourages guesses | Mark genuine uncertainty |
| Rejecting all overlapping intervals | Misrepresents simultaneous sound | Allow overlap when appropriate |

## 13. Responsible handling of environmental audio

Environmental recordings can capture private conversations, identifiable locations, home routines, or sensitive events even when the project is not about people.

Professional safeguards:
- Use recordings collected with appropriate authorisation and consent.
- Follow privacy, access, retention, and deletion requirements.
- Do not attempt to identify people from incidental speech or background sounds.
- Do not infer a person's identity, health, income, or behaviour from the soundscape.
- Avoid publishing precise location clues unless the project requires and authorises them.
- Use synthetic or properly licensed recordings for practice.
- Escalate recordings containing unexpected sensitive content.
- Keep source files and annotations within approved systems.

An environmental sound label should describe the sound, not speculate about the people or private circumstances associated with it.

## 14. End-to-end workflow

1. Read the project brief and confirm whether the task is clip, scene, window, or event-level.
2. Review the taxonomy and its inclusion/exclusion rules.
3. Listen to the full recording for an overall impression.
4. Identify continuous background layers.
5. Identify discrete events.
6. Separate speech, vocalisations, animal sounds, environmental sounds, music, and artefacts.
7. Assign the most specific supported category.
8. Add timestamps and attributes at the required granularity.
9. Preserve genuine overlap.
10. Use unknown or review flags where evidence is insufficient.
11. Validate the structured output.
12. Replay difficult segments and perform a completeness review.
13. Record adjudication decisions and submit the dataset.

## 15. Worked examples

### Example A — Rain and traffic

Synthetic audio: steady rain, a vehicle passes, and a horn sounds briefly.

Possible annotations:
- rain: continuous background event;
- passing_vehicle: event interval;
- vehicle_horn: short event overlapping the vehicle and rain.

Do not force these events into a sequence. They occur together.

### Example B — Ambiguous mechanical sound

Synthetic audio: a low continuous hum with occasional vibration.

Possible annotation:
- source: unknown_mechanical_sound, if permitted;
- acoustic description: low continuous hum with intermittent vibration;
- review: required if exact source is essential.

Do not call it a generator, refrigerator, or air conditioner without evidence.

### Example C — Bird call

Synthetic audio: several short chirps outdoors.

Possible annotation:
- category: animal_sound;
- label: bird_call;
- event structure: separate calls or one sequence according to policy.

Do not infer species from a generic chirp.

### Example D — Clip-level versus event-level

A ten-second recording contains rain throughout and one door slam at second six.

Clip-level labels may be:
- rain;
- door_slam.

Event-level annotations should include:
- rain interval covering the recording;
- door_slam interval around its audible occurrence.

The clip labels alone do not communicate timing.

### Example E — Recording artefact

Synthetic audio contains a sudden digital crackle caused by a recording dropout.

Possible annotation:
- category: recording_artifact;
- label: dropout_or_digital_artifact.

Do not label it as a gunshot, impact, or explosion based only on a sharp transient. Use a conservative acoustic description and escalate if uncertain.

## 16. Practical labs

These labs are included in the finished curriculum for later practice. Use synthetic or properly licensed audio only.

### Lab 1 — Build a sound taxonomy

Design a hierarchical taxonomy for a small environmental sound dataset.
1. Create at least six parent categories.
2. Add useful child labels.
3. Define each label with inclusion and exclusion criteria.
4. Identify labels that could overlap or be confused.
5. Add an unknown or broader-label policy.

**Deliverable:** A taxonomy table and annotation guide.

### Lab 2 — Clip-level multi-label classification

Review a set of synthetic clips containing combinations of rain, traffic, speech, music, animal sounds, and machinery.
1. Identify all in-scope classes.
2. Apply the clip-level multi-label policy.
3. Distinguish absent from uncertain.
4. Record evidence for ambiguous labels.

**Deliverable:** A clip classification dataset.

### Lab 3 — Event-level sound annotation

Annotate a synthetic soundscape containing continuous rain, footsteps, a door closing, and a short alarm.
1. Identify continuous and discrete events.
2. Mark start and end times.
3. Preserve overlaps.
4. Apply source categories and attributes.

**Deliverable:** Event-based JSON.

### Lab 4 — Source versus acoustic description

Review ambiguous sounds such as a low hum, a high-pitched repeating tone, and a short metallic impact.
1. Write an acoustic description first.
2. Assign a source label only if supported.
3. Choose a broader label or unknown where necessary.
4. Explain the evidence threshold.

**Deliverable:** A source-identification decision log.

### Lab 5 — Validate and review a dataset

Create valid and invalid event records.
1. Test timestamp boundaries.
2. Test unknown labels and invalid taxonomy values.
3. Test duplicate event IDs.
4. Test overlap rules.
5. Test recording-duration limits.
6. Produce a QA summary.

**Deliverable:** Validation rules and a report.

### Lab 6 — Adjudicate a complex soundscape

Two annotators disagree about whether a repeated sound is a bird call, squeaking machinery, or an electronic tone.
1. Separate the acoustic observations from source hypotheses.
2. Identify the strongest supported category.
3. Decide whether to use a broad label or unknown.
4. Document the adjudication.
5. Update the taxonomy examples if necessary.

**Deliverable:** Adjudication record and revised guidance.

## 17. Knowledge check

Answer each question before reviewing the answer key.

1. What is the difference between clip-level classification and event-level annotation?
2. What is a hierarchical taxonomy?
3. Why should an annotator avoid guessing an exact sound source?
4. What is the difference between a continuous background and a discrete event?
5. Can two event intervals overlap?
6. Why might a broad label be better than a specific label?
7. How should a recording artefact be represented?
8. What is the difference between a source label and an acoustic description?
9. Name three quality checks for an event-based audio dataset.
10. Why is unknown a legitimate annotation outcome?

### Answer key

1. Clip-level classification labels the recording as a whole; event-level annotation labels individual sounds with their own time intervals.
2. A taxonomy organised into parent categories and more specific child labels.
3. Because false specificity creates unreliable training labels and misrepresents the evidence.
4. A continuous background persists over an interval; a discrete event is a distinct occurrence with its own boundaries.
5. Yes. Simultaneous sounds should overlap in the annotation when the schema supports it.
6. A broad label is more accurate when the recording does not support a precise source.
7. In a separate recording-artifact category or layer, according to project policy.
8. A source label identifies what produced the sound; an acoustic description describes how it sounds.
9. Examples include timestamp validity, taxonomy membership, event completeness, boundary review, duplicate IDs, and overlap-policy checks.
10. It preserves uncertainty rather than forcing an unsupported guess.

## 18. Completion checklist

- [ ] I can distinguish clip-level, scene-level, window-level, and event-level tasks.
- [ ] I can classify common speech, animal, natural, human-made, music, and artefact sounds.
- [ ] I can apply a hierarchical sound taxonomy.
- [ ] I understand single-label and multi-label classification.
- [ ] I can distinguish source labels from acoustic descriptions.
- [ ] I can annotate continuous sounds and discrete events.
- [ ] I can preserve simultaneous overlapping events.
- [ ] I can apply timestamps and event attributes consistently.
- [ ] I can validate structured annotation records.
- [ ] I can use broad labels and unknown appropriately.
- [ ] I can apply privacy and responsible-data safeguards.

## 19. Completion criteria

A learner completing this lesson should be able to produce a small audio classification and event-annotation dataset that:
- follows a documented task brief and taxonomy;
- distinguishes clip-level labels from time-localised events;
- captures continuous backgrounds and discrete events;
- preserves valid overlap;
- uses the most specific supported labels;
- records uncertainty where needed;
- passes structural validation;
- includes a concise QA and adjudication record.

The learner should be able to explain why each category is supported by the audio and why unsupported source guesses were avoided.

## 20. Further reading and reference areas

Consult current authoritative material on:
- environmental sound classification;
- sound event detection and soundscape analysis;
- audio event taxonomies and dataset documentation;
- temporal annotation and event-based evaluation;
- acoustic signal analysis;
- privacy, consent, and responsible audio data handling.

When using a benchmark, model, or annotation tool, verify the exact task definition, taxonomy, and evaluation protocol. Clip classification and event detection are different tasks and should not be compared as though they were interchangeable.

---

**End of Module 05 · Lesson 07**

**Next lesson:** Module 05 · Lesson 08 — Audio Annotation Quality Assurance and Adjudication.
