# Module 03 · Lesson 06: Text Normalisation, Lemmatization and Stemming

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 03 — Text Annotation and NLP  
**Lesson:** 06  
**Estimated study time:** 90–120 minutes  
**Prerequisites:** Module 03, Lessons 01–05  
**Practice data:** Synthetic examples only

## 1. Purpose

Text arrives in many forms: inconsistent capitalisation, extra spaces, punctuation, spelling variants, inflected words, abbreviations and typographical errors. NLP systems often need a consistent representation before searching, comparing, classifying or analysing that text.

**Text normalisation** transforms text into a more consistent form according to explicit rules. Some normalisation is simple and relatively safe, such as trimming leading and trailing spaces. Other transformations can change meaning, such as removing punctuation, expanding abbreviations or converting words to base forms.

This lesson distinguishes three related ideas:

- **Normalisation:** a broad family of transformations that make text more consistent for a defined task.
- **Stemming:** reducing words to crude stems, often by removing affixes, without guaranteeing that the result is a valid dictionary word.
- **Lemmatization:** mapping an inflected word to its dictionary base form (lemma), using linguistic information such as vocabulary and often part of speech.

Our central rule: **normalise only for a defined purpose, preserve the original text, and document every transformation.**

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Explain text normalisation and why NLP pipelines use it.
2. Distinguish source text, cleaned text, normalised text, stems and lemmas.
3. Identify safe and potentially destructive normalisation operations.
4. Explain the difference between stemming and lemmatization.
5. Recognise how part of speech and context affect lemmatisation.
6. Apply consistent rules for casing, whitespace, punctuation, Unicode and spelling variants.
7. Explain why stopword removal and aggressive cleaning are task-dependent.
8. Design a traceable normalisation workflow.
9. Validate transformed text against the original.
10. Document ambiguity, exceptions and information loss.

## 3. What is text normalisation?

Text normalisation is the process of transforming text into a consistent representation that is suitable for a particular task.

Example source records:

- "  HELLO   team! "
- "Hello team!"
- "hello team"

A search pipeline might convert all three to a lowercase, whitespace-normalised form. A sentiment task, however, may need to preserve punctuation and capitalisation because they can express emphasis.

Normalisation is therefore **task-dependent**. There is no single cleaning recipe that is correct for every NLP project.

### Why normalise text?

Normalisation can help:
- Reduce accidental variation in search and matching.
- Make repeated text easier to compare.
- Prepare consistent input for model training.
- Standardise known spelling or formatting variants.
- Reduce avoidable noise in downstream analysis.
- Improve reproducibility when the rules are versioned.

But normalisation can also remove useful evidence. Changing "NOT satisfied!!!" to "not satisfied" loses emphasis; removing "not" entirely reverses the meaning.

## 4. Preserve the source text

A professional workflow should preserve the original source and store transformations separately.

A useful record structure:

| Field | Meaning |
|---|---|
| record_id | Stable identifier |
| original_text | Exact source text, unchanged |
| cleaned_text | Text after approved basic cleaning |
| normalised_text | Text after task-specific normalisation |
| lemma_tokens | Lemmas, if required |
| stem_tokens | Stems, if required |
| normalisation_version | Version of transformation rules |
| notes | Exceptions or review comments |

Do not overwrite the source field with a transformed version. Keeping both makes the process auditable and allows reviewers to inspect what changed.

### Example

Original:

"  The LEARNERS are running!!!  "

A project may produce:

- cleaned_text: "The LEARNERS are running!!!"
- normalised_text: "the learners are running!!!"
- lemma_tokens: ["the", "learner", "be", "run"]

Each output serves a different purpose. The lemma sequence is not a replacement for the original sentence.

## 5. Common normalisation operations

### A. Whitespace normalisation

Typical operations:
- Remove leading and trailing whitespace.
- Replace repeated spaces with one space where appropriate.
- Standardise line endings if the format requires it.

Be careful with layout-sensitive text, poetry, code, tables and transcripts. Whitespace may carry meaning.

### B. Case normalisation

Common choices:
- Preserve original case.
- Convert to lowercase.
- Convert to uppercase.
- Apply a controlled case-folding strategy for caseless comparison.

Lowercasing can help case-insensitive search, but it may collapse distinctions between names, acronyms and ordinary words. Case folding is language- and Unicode-aware; it is not always identical to simple lowercase conversion.

### C. Unicode normalisation

The same visible character can sometimes be represented by different sequences of Unicode code points. Unicode normalisation forms such as NFC and NFKC can help standardise representations.

- **NFC** generally composes canonically equivalent sequences where possible.
- **NFKC** also applies compatibility mappings and can change distinctions that may matter in specialised text.

Choose a form deliberately. Do not apply compatibility normalisation blindly to legal, scientific, mathematical, financial or identifier data.

### D. Punctuation handling

Possible operations include:
- Preserve punctuation.
- Standardise selected quotation marks or dashes.
- Remove selected punctuation for a particular search task.
- Separate punctuation during tokenisation.

Punctuation can change meaning:
- "Let's eat, Grandma."
- "Let's eat Grandma."

Do not strip punctuation from tasks where it affects meaning, tone, sentence boundaries or entity spans.

### E. Spelling and variant standardisation

Projects may standardise known spelling variants, for example British and American spellings, but only when the task requires it and a controlled mapping exists.

Do not automatically rewrite a speaker's words in transcription, legal evidence, quotations or sentiment data. Preserve the original and record any standardised form separately.

### F. Number, date and currency formatting

A project may standardise dates, decimal separators, currency codes or number formats for structured extraction. These rules must account for locale.

For example, "1,500" and "1.500" can mean different quantities in different locales. Never assume formatting conventions without a project rule and source context.

## 6. Stemming: reducing words to stems

**Stemming** applies rule-based or statistical procedures to remove or alter word endings, often to group related word forms.

Illustrative examples:

| Word | Possible stem |
|---|---|
| connected | connect |
| connecting | connect |
| connection | connect |
| studies | studi (one possible Porter-style result) |
| running | run |

A stem is not guaranteed to be a valid dictionary word. For example, "studi" is a plausible stem output from a stemming algorithm even though it is not the normal English lemma.

### Common stemming approaches

- **Porter Stemmer:** a widely used rule-based English stemming algorithm.
- **Snowball Stemmer:** a family of stemming algorithms for multiple languages, including an English stemmer.
- **Other language-specific stemmers:** designed for the morphology and conventions of particular languages.

Stemming is usually faster and simpler than context-sensitive lemmatisation, but it can over-stem or under-stem.

### Over-stemming

Unrelated words are reduced to the same stem, potentially merging distinctions that matter.

### Under-stemming

Related forms are not reduced to the same stem, so the expected grouping is missed.

Stemming is useful in some information-retrieval and matching tasks. It is not a universal preprocessing step.

## 7. Lemmatization: finding the dictionary base form

**Lemmatization** maps a word form to its lemma, the canonical dictionary form used to represent a lexeme.

Examples:

| Word in context | POS/context | Lemma |
|---|---|---|
| running | VERB | run |
| ran | VERB | run |
| better | ADJ | good |
| children | NOUN | child |
| mice | NOUN | mouse |
| studies | VERB | study |
| studies | NOUN | study |

Unlike simple suffix removal, lemmatisation can require vocabulary knowledge, grammatical analysis and context.

### Why POS matters

Consider "saw":

- "I saw the report." — VERB; lemma: see.
- "The saw is sharp." — NOUN; lemma: saw.

A lemmatiser that ignores grammatical role may choose the wrong base form.

Another example:

- "The leaves fell." — leaves is a NOUN; lemma: leaf.
- "She leaves early." — leaves is a VERB; lemma: leave.

This connects directly to our previous lesson on POS tagging.

### Lemma is not always the shortest form

- better → good
- was → be
- children → child

Lemmatisation is not simply chopping off suffixes. It identifies a linguistically appropriate base form.

## 8. Stemming versus lemmatization

| Dimension | Stemming | Lemmatization |
|---|---|---|
| Main method | Affix-removal or reduction rules | Linguistic and lexical analysis |
| Needs context/POS | Often not | Frequently improves accuracy and may be required |
| Output | Stem; may not be a real word | Dictionary lemma in the relevant language |
| Complexity | Usually lower | Usually higher |
| Typical speed | Often faster | Often slower |
| Example | studies → studi (algorithm-dependent) | studies → study |
| Best fit | Some search and retrieval tasks | Linguistic analysis and meaning-aware processing |

Neither is automatically superior. The correct choice depends on the task, language, quality requirements and downstream system.

## 9. Stopwords: remove carefully

Stopwords are common words that some NLP workflows choose to exclude, often because they contribute less to a particular retrieval or statistical task.

Examples in English may include "the", "a", "is" and "of".

However, stopwords can carry essential meaning:

- "I do **not** agree."
- "I want **to** cancel."
- "The service is **not** working."

Removing "not" can reverse sentiment or intent. Removing "to" may affect grammatical structure or an instruction.

Before removing stopwords, ask:
1. What is the downstream task?
2. Which stopword list and language are approved?
3. Are negations, auxiliaries or intent-bearing words protected?
4. Is the original text retained?
5. Has the impact been tested on representative examples?

Do not remove stopwords automatically from sentiment, intent, legal, instruction-following or grammatical annotation tasks.

## 10. A safe normalisation workflow

Use this sequence:

1. **Define the purpose.** State which downstream task needs normalisation.
2. **Preserve the source.** Store the original text unchanged.
3. **Profile the data.** Identify languages, scripts, encoding, punctuation, spacing and common variants.
4. **Write transformation rules.** Specify exactly what changes and what must be preserved.
5. **Select tools and versions.** Record libraries, models, dictionaries and configuration.
6. **Run a small pilot.** Inspect representative examples, including edge cases.
7. **Compare before and after.** Identify unexpected changes and information loss.
8. **Validate output.** Check records, token counts where relevant, encodings and transformation results.
9. **Record exceptions.** Escalate unclear or high-risk cases.
10. **Version and monitor.** Ensure the same rules are applied consistently and changes are traceable.

### Example transformation specification

**Task:** Case-insensitive search of synthetic support messages.

- Preserve original text.
- Trim leading and trailing whitespace.
- Collapse repeated ordinary spaces to one.
- Convert normalised search text to lowercase.
- Preserve punctuation in this version.
- Do not remove negation words.
- Do not expand abbreviations.
- Store normalisation version NS-NORM-1.0.0.

This specification is explicit and testable. A different task may require different rules.

## 11. Worked example: Northstar normalisation protocol

**Project:** Northstar Customer Correspondence  
**Task ID:** NS-NORM-01  
**Purpose:** Prepare a case-insensitive search field while preserving evidence  
**Original text:** Always retained  
**Normalisation version:** 1.0.0  
**Language:** English for this synthetic exercise

Source record:

"  I AM NOT happy with the SERVICE!!!  "

Illustrative outputs:

| Field | Value |
|---|---|
| original_text |   I AM NOT happy with the SERVICE!!!   |
| cleaned_text | I AM NOT happy with the SERVICE!!! |
| normalised_text | i am not happy with the service!!! |

Notice what we did not do:
- We did not remove NOT.
- We did not delete the exclamation marks.
- We did not rewrite the customer's wording.
- We did not replace the original text.

A separate lemmatisation task could produce a token-to-lemma mapping, but that would be a distinct output with its own specification.

## 12. Structured transformation output

A simple JSON representation:

~~~json
{
  "record_id": "NS-NORM-001",
  "original_text": "  I AM NOT happy with the SERVICE!!!  ",
  "cleaned_text": "I AM NOT happy with the SERVICE!!!",
  "normalised_text": "i am not happy with the service!!!",
  "normalisation_version": "NS-NORM-1.0.0",
  "operations": [
    "trim_outer_whitespace",
    "lowercase"
  ]
}
~~~

For lemmatisation, a separate representation may be useful:

~~~json
{
  "record_id": "NS-LEMMA-001",
  "tokens": [
    {"text": "The", "upos": "DET", "lemma": "the"},
    {"text": "children", "upos": "NOUN", "lemma": "child"},
    {"text": "were", "upos": "AUX", "lemma": "be"},
    {"text": "running", "upos": "VERB", "lemma": "run"}
  ],
  "tool": "documented-lemmatiser",
  "language": "en"
}
~~~

These are teaching examples. A production schema should document the tool, model or dictionary version, language settings, tokenisation convention and any exceptions.

## 13. Practical lab — Normalise without losing meaning

All records are synthetic. Preserve every original string exactly.

### Part A — Basic normalisation

For each input, produce:
- Original text (unchanged).
- Cleaned text.
- Lowercase normalised text.
- List of transformations applied.

| ID | Input |
|---|---|
| LAB-601 |   HELLO   team!   |
| LAB-602 | The SERVICE is NOT working. |
| LAB-603 | Grace   submitted the report. |
| LAB-604 | PLEASE, do not delete my account!!! |

Use the Northstar rule: trim outer whitespace, collapse repeated ordinary spaces, lowercase the normalised field, preserve punctuation and negation.

### Part B — Stemming versus lemmatisation

For each word, propose a plausible English lemma. Then explain why a stemmer might produce a different output.

| ID | Word | Context |
|---|---|---|
| LAB-605 | running | They are running. |
| LAB-606 | ran | She ran yesterday. |
| LAB-607 | children | The children arrived. |
| LAB-608 | better | This result is better. |
| LAB-609 | studies | She studies data. |
| LAB-610 | studies | Her studies are complete. |

Do not assume that every stemming algorithm produces the same output. Identify algorithm dependence where relevant.

### Part C — Context and POS

Explain why context is important for these cases:

1. "I saw the learner."
2. "The saw is on the table."
3. "She leaves early."
4. "The leaves are green."

Provide the POS category and lemma for the ambiguous word in each sentence.

### Part D — Risk review

A colleague proposes the following cleaning rules for all customer-support messages:

- Convert everything to lowercase.
- Remove all punctuation.
- Remove all stopwords.
- Replace every spelling variant automatically.
- Overwrite the original source field.

Identify at least five risks. Propose safer alternatives.

### Part E — Transformation specification

Write a short normalisation specification for one of these tasks:

- Case-insensitive search.
- Sentiment analysis.
- Intent classification.
- Lemma-based word frequency analysis.

Your specification must state:
- Purpose.
- Operations allowed.
- Information to preserve.
- Operations prohibited.
- Version identifier.
- Validation checks.

### Part F — Reflection

1. What is the difference between cleaning and normalisation?
2. Why can stemming produce a non-dictionary word?
3. Why does lemmatisation benefit from POS information?
4. Which transformations can destroy sentiment or intent evidence?
5. Why should original text always remain available?

## 14. Quality checklist

Before accepting a normalised dataset:

- [ ] The downstream purpose is documented.
- [ ] Original source text is preserved exactly.
- [ ] Each transformation is documented.
- [ ] Language and encoding assumptions are recorded.
- [ ] Whitespace rules are consistent.
- [ ] Case handling is appropriate for the task.
- [ ] Unicode handling is explicitly selected where needed.
- [ ] Punctuation is preserved or changed according to the specification.
- [ ] Negation and other meaning-bearing words are protected.
- [ ] Stopword removal is justified and tested, if used.
- [ ] Stemming and lemmatisation are not confused.
- [ ] POS/context is considered where lemmatisation requires it.
- [ ] Tool, dictionary and rule versions are recorded.
- [ ] Unexpected changes and exceptions are reviewed.
- [ ] Output can be traced back to the original record.

## 15. Knowledge check

1. What is text normalisation?
2. Why is normalisation task-dependent?
3. Why should original text be preserved?
4. What is the difference between cleaning and normalisation?
5. What is stemming?
6. Why might a stem not be a dictionary word?
7. What is lemmatisation?
8. Why does POS information help lemmatisation?
9. What is the difference between saw as a verb and saw as a noun?
10. Why can removing stopwords be dangerous?
11. What is Unicode normalisation, and why should it be chosen carefully?
12. Why should a normalisation pipeline be versioned?
13. What is over-stemming?
14. What is under-stemming?
15. Which transformations would you avoid before sentiment annotation, and why?

## 16. Completion criteria

You complete this lesson when you can:

- Explain normalisation and its task-specific purpose.
- Preserve original text while creating transformed fields.
- Distinguish basic cleaning from more substantial transformations.
- Explain stemming and lemmatisation with examples.
- Use POS and context to reason about lemmas.
- Identify risks in punctuation, case, Unicode and stopword handling.
- Write a clear transformation specification.
- Validate and document normalisation outputs.

**Lesson deliverable:** A synthetic normalisation dataset with original, cleaned and normalised fields; a small stem-versus-lemma comparison; a transformation specification; and a quality-review note.

## 17. Looking ahead

In Lesson 07, we will study **Text Relationships and Dependency Annotation**. We will move beyond identifying grammatical categories to examining how words connect within sentences, including subjects, objects, modifiers and dependency structures.

## 18. Further reading

- [NLTK — Stemming](https://www.nltk.org/howto/stem.html): examples and documentation for stemming algorithms.
- [NLTK Book — Stemming](https://www.nltk.org/book/ch03.html): background on word forms and stemming.
- [spaCy — Linguistic features](https://spacy.io/usage/linguistic-features): tokenisation, lemmas, POS and morphology.
- [spaCy — Lemmatizer API](https://spacy.io/api/lemmatizer): lemmatisation modes and configuration.
- [Unicode Standard Annex #15](https://unicode.org/reports/tr15/): Unicode Normalization Forms.
- [Snowball](https://snowballstem.org/): stemming algorithms and language resources.
- [Universal Dependencies — Features](https://universaldependencies.org/u/feat/index.html): grammatical features relevant to morphological analysis.

These references provide technical context. The approved task specification and transformation rules remain authoritative for production work.
