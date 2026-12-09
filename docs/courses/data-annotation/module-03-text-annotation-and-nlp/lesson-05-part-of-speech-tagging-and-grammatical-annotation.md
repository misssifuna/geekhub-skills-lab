# Module 03 · Lesson 05: Part-of-Speech Tagging and Grammatical Annotation

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 03 — Text Annotation and NLP  
**Lesson:** 05  
**Estimated study time:** 90–120 minutes  
**Prerequisites:** Module 03, Lessons 01–04  
**Practice data:** Synthetic examples only

## 1. Purpose

In earlier lessons, we classified whole messages, identified sentiment and emotion, and marked named entities as precise text spans. We now move to the grammatical structure of language.

**Part-of-Speech (POS) tagging** assigns a grammatical category to each token in a sentence. Common categories include nouns, verbs, adjectives, adverbs, pronouns, determiners, prepositions or adpositions, conjunctions, auxiliaries and interjections.

A POS tagger does not simply identify what a word usually means. It identifies the grammatical role the word plays **in its particular context**.

Consider:

- “They **book** a room.” — *book* is a verb.
- “The **book** is on the desk.” — *book* is a noun.

The spelling is the same, but the grammatical function changes.

Our central rule: **tag the token according to how it functions in context, using the project's approved tagset and tokenisation rules.**

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Explain POS tagging and its role in NLP.
2. Distinguish tokens, POS tags, grammatical features and dependency relations.
3. Recognise common grammatical categories in context.
4. Apply a consistent POS tagset, including Universal POS (UPOS) categories.
5. Explain why the same word can receive different tags in different sentences.
6. Handle auxiliaries, contractions, punctuation, proper nouns and ambiguous words.
7. Distinguish POS annotation from named entity recognition and sentiment annotation.
8. Produce a structured token-level annotation.
9. Perform basic consistency and validation checks.
10. Identify uncertainty and escalate cases that cannot be resolved from the guidelines.

## 3. What is Part-of-Speech tagging?

POS tagging is the process of assigning a grammatical label to each token in a text sequence.

Example:

“Grace writes useful notes.”

| Token | POS tag | Explanation |
|---|---|---|
| Grace | PROPN | Name of a person |
| writes | VERB | Main action |
| useful | ADJ | Describes the notes |
| notes | NOUN | Thing being written |

POS tagging helps NLP systems analyse sentence structure, search and organise text, support information extraction, improve language understanding, and prepare data for downstream tasks such as parsing, machine translation and text generation.

A POS tag is a grammatical classification, not a topic label, entity type or sentiment label.

## 4. Tokens, tags and grammatical structure

These concepts are related but not interchangeable:

- **Text:** the original sentence or document.
- **Token:** a unit produced by the project's tokenisation rules.
- **POS tag:** the grammatical category assigned to a token.
- **Morphological feature:** additional grammatical information, such as number, tense, person or degree.
- **Dependency relation:** a label describing how one token relates grammatically to another token.
- **Sentence boundary:** the point at which one sentence ends and another begins.

Example:

“The learners are reading.”

A possible analysis:

| Token | POS | Additional information |
|---|---|---|
| The | DET | Definite article |
| learners | NOUN | Plural |
| are | AUX | Present-tense auxiliary |
| reading | VERB | Verb form used with the auxiliary |

POS tagging tells us the broad category. Morphological annotation can provide more detail. Dependency parsing would describe relationships such as which word is the subject and which is the main predicate.

Do not add grammatical features or dependency labels unless the task schema requests them.

## 5. Common grammatical categories

The following explanations use the Universal Dependencies Universal POS (UPOS) tag names. Projects may use another tagset, so always consult the task specification.

| UPOS tag | Category | What it does | Example |
|---|---|---|---|
| NOUN | Noun | Names a person, place, thing or concept | learner, book |
| PROPN | Proper noun | Names a specific entity | Grace, Nairobi |
| VERB | Verb | Expresses an action, process or state | write, grow |
| AUX | Auxiliary | Helps another verb express tense, aspect, mood or voice | is, have, will |
| ADJ | Adjective | Describes or modifies a noun | useful, blue |
| ADV | Adverb | Modifies a verb, adjective, adverb or clause | quickly, very |
| PRON | Pronoun | Stands in for or refers to a noun phrase | she, they, it |
| DET | Determiner | Introduces or specifies a noun | the, a, this |
| ADP | Adposition | Expresses a relation, often in a prepositional phrase | in, on, under |
| NUM | Numeral | Expresses a number or numerical quantity | three, 25 |
| CCONJ | Coordinating conjunction | Connects units of equal grammatical status | and, but, or |
| SCONJ | Subordinating conjunction | Introduces a subordinate clause | because, although |
| PART | Particle | A grammatical particle, as defined by the tagset | not (in some schemes), to (in some uses) |
| INTJ | Interjection | Expresses an exclamation or discourse reaction | oh, wow |
| PUNCT | Punctuation | Marks punctuation | . , ? |
| SYM | Symbol | A symbol that is not ordinary punctuation | %, $, + |
| X | Other/unknown | Used when a token does not fit another category or cannot be analysed under the scheme | tagset-dependent |

### Important distinctions

- **NOUN versus PROPN:** *city* is generally a NOUN; *Eldoret* is a PROPN.
- **VERB versus AUX:** in “She is reading”, *reading* is the main VERB and *is* is AUX under UPOS conventions. In “She is happy”, *is* functions as a copular verb and is commonly tagged AUX in Universal Dependencies.
- **ADJ versus ADV:** *quick* in “a quick response” is an adjective; *quickly* in “respond quickly” is an adverb.
- **DET versus PRON:** *this* in “this book” is a determiner; *this* in “this is useful” is a pronoun.
- **CCONJ versus SCONJ:** *and* joins equal units; *because* introduces a subordinate clause.
- **PUNCT versus SYM:** a full stop is punctuation; a currency symbol may be tagged SYM depending on the tokenisation and tagset.

These are useful patterns, not substitutes for the project's detailed rules.

## 6. Context changes the tag

A word's dictionary category is not always its tag in a sentence. Annotators must read enough surrounding text to understand its function.

### Example A: book

| Sentence | Token | Likely UPOS |
|---|---|---|
| I will book a room. | book | VERB |
| I read a book. | book | NOUN |

### Example B: light

| Sentence | Token | Likely UPOS |
|---|---|---|
| Turn on the light. | light | NOUN |
| This bag is light. | light | ADJ |
| Light the candle. | Light | VERB |

### Example C: fast

| Sentence | Token | Likely UPOS |
|---|---|---|
| The fast car stopped. | fast | ADJ |
| The car moves fast. | fast | ADV |
| They fast during the day. | fast | VERB |

### Example D: email

| Sentence | Token | Likely UPOS |
|---|---|---|
| Send an email. | email | NOUN |
| Email the report. | Email | VERB |

**Practical method:** read the whole sentence, identify the token's role, compare it with the tag definitions, and then apply the approved label. Do not decide from the word alone.

## 7. Tokenisation must be consistent

POS annotation is usually performed at token level. Before tagging, the project must establish how text is divided into tokens.

Consider:

“Grace can't attend.”

Possible tokenisation conventions include:

1. `Grace` / `ca` / `n't` / `attend` / `.`
2. `Grace` / `can't` / `attend` / `.`

Neither representation should be selected casually. A particular platform or dataset convention determines the token boundaries and corresponding tags.

Other tokenisation decisions include:

- Punctuation: whether commas and full stops are separate tokens.
- Hyphenated words: whether “part-time” is one token or multiple tokens.
- Numbers: whether “2026” is one token.
- Currency: whether “KSh” and “5,000” are separate tokens.
- Contractions: how forms such as “I'm”, “don't” and “we've” are split.
- URLs and email addresses: whether each is treated as one token.
- Abbreviations: whether a full stop belongs to the abbreviation or is treated separately.

**Never change tokenisation halfway through a dataset.** A tag sequence is only interpretable when its token boundaries are clear and consistent.

## 8. A repeatable POS annotation workflow

Use this sequence:

1. **Read the complete sentence.** Do not tag isolated words without context.
2. **Confirm tokenisation.** Follow the project's exact token boundaries.
3. **Identify the token's grammatical function.** Ask what it does in this sentence.
4. **Consult the tagset.** Select the narrowest correct approved category.
5. **Check neighbouring tokens.** This often resolves ambiguity.
6. **Apply the tag.** Do not add features or relations outside the task scope.
7. **Review the sequence.** Check for inconsistent tags and token omissions.
8. **Flag unresolved cases.** Use the project's uncertainty or escalation procedure.

A useful decision sequence:

- Is it punctuation or a symbol?
- Is it a name of a specific entity or an ordinary noun?
- Does it express an action or state, or help another verb?
- Does it describe a noun, or modify a verb/adjective/clause?
- Does it specify a noun, or stand in for a noun phrase?
- Does it connect words, phrases or clauses?
- If no category fits, what does the approved tagset instruct?

This sequence is a reasoning aid, not a rigid grammatical test. The formal tag definitions remain authoritative.

## 9. Worked example: Northstar POS protocol

**Project:** Northstar Customer Correspondence  
**Task ID:** NS-POS-01  
**Annotation unit:** Token  
**Tagset:** Universal POS (UPOS)  
**Tokenisation:** Whitespace and punctuation-aware project tokenisation, as demonstrated in each example  
**Tagset version:** 1.0.0  
**Guideline version:** 1.0.0

### Example 1

Sentence: “The learners are reading useful books.”

| Token | UPOS | Reason |
|---|---|---|
| The | DET | Introduces the noun |
| learners | NOUN | Common plural noun |
| are | AUX | Helps form the verb construction |
| reading | VERB | Main action |
| useful | ADJ | Describes books |
| books | NOUN | Common noun |
| . | PUNCT | Sentence-ending punctuation |

### Example 2

Sentence: “Grace works carefully in Eldoret.”

| Token | UPOS | Reason |
|---|---|---|
| Grace | PROPN | Person's name |
| works | VERB | Main action |
| carefully | ADV | Modifies works |
| in | ADP | Introduces a location phrase |
| Eldoret | PROPN | Place name |
| . | PUNCT | Sentence-ending punctuation |

### Example 3

Sentence: “They submitted the report because the deadline was near.”

| Token | UPOS | Reason |
|---|---|---|
| They | PRON | Pronoun |
| submitted | VERB | Main action |
| the | DET | Introduces report |
| report | NOUN | Common noun |
| because | SCONJ | Introduces subordinate clause |
| the | DET | Introduces deadline |
| deadline | NOUN | Common noun |
| was | AUX | Copular/auxiliary form in this construction |
| near | ADJ | Describes the deadline's state |
| . | PUNCT | Sentence-ending punctuation |

The exact treatment of copulas and auxiliaries should follow the selected tagset's conventions. In Universal Dependencies, copular constructions have specific conventions that may differ from simplified school grammar labels.

## 10. POS tagging is not the same as other annotation tasks

| Task | Main question | Example output |
|---|---|---|
| Text classification | What category describes this text? | BILLING |
| Sentiment annotation | What attitude is expressed? | NEGATIVE |
| Emotion annotation | What emotion is expressed? | FRUSTRATION |
| NER | Which text spans mention entities? | Eldoret → LOCATION |
| POS tagging | What grammatical role does each token play? | Eldoret → PROPN |
| Dependency parsing | How are tokens grammatically related? | subject, object, modifier |

The same word can receive different labels across tasks because the tasks ask different questions.

For example, “Eldoret” may be:
- LOCATION in an NER task.
- PROPN in a POS task.
- Part of a neutral sentence in sentiment annotation.

Do not transfer a label from one task to another.

## 11. Structured POS annotation output

A token-level annotation can be represented as JSON:

~~~json
{
  "record_id": "NS-POS-001",
  "text": "Grace writes useful notes.",
  "tokens": [
    {"index": 0, "text": "Grace", "upos": "PROPN"},
    {"index": 1, "text": "writes", "upos": "VERB"},
    {"index": 2, "text": "useful", "upos": "ADJ"},
    {"index": 3, "text": "notes", "upos": "NOUN"},
    {"index": 4, "text": ".", "upos": "PUNCT"}
  ],
  "tagset": "UPOS",
  "tagset_version": "1.0.0",
  "guideline_version": "1.0.0"
}
~~~

### Recommended fields

| Field | Purpose |
|---|---|
| record_id | Stable source record identifier |
| text | Exact original sentence |
| tokens | Ordered collection of tokens |
| token.index | Position in the token sequence |
| token.text | Exact token surface |
| token.upos | Approved POS tag |
| tagset | Name of the tagset |
| tagset_version | Version of the tag definitions |
| guideline_version | Version of the annotation instructions |

Some projects also store character offsets, morphological features, dependency heads and relations. Add them only when required.

### Basic validation rules

- Every token has a stable position in the sequence.
- Token order matches the original text.
- Token text is preserved exactly.
- Every token has exactly one required POS tag, unless the schema explicitly permits otherwise.
- Every tag belongs to the approved tagset.
- Punctuation and symbols follow the project's tokenisation rules.
- No source words or tokens have been silently omitted.
- The tagset and guideline versions are recorded.
- Sentence boundaries are preserved.

If character offsets are included, verify that each token's offsets select its exact source substring. Do not assume token indices are character offsets.

## 12. Common annotation errors

1. **Tagging by dictionary meaning:** assigning NOUN to “book” even when it functions as a verb.
2. **Ignoring context:** tagging a token without reading the sentence.
3. **Inconsistent tokenisation:** splitting a contraction in one record but not another.
4. **Confusing AUX and VERB:** failing to follow the chosen tagset's treatment of auxiliaries and copulas.
5. **Confusing ADJ and ADV:** treating every descriptive word as an adjective.
6. **Confusing DET and PRON:** ignoring whether a word accompanies a noun or stands independently.
7. **Overusing PROPN:** treating every capitalised word as a proper noun, including sentence-initial common nouns.
8. **Mixing tagsets:** using UPOS labels in one record and another scheme's labels in the next.
9. **Adding unrequested analysis:** inserting dependency relations or grammatical features when only POS tags are requested.
10. **Guessing:** selecting a tag without sufficient context or a rule to support it.

When a sentence is genuinely unclear, follow the project's uncertainty and escalation rules rather than inventing certainty.

## 13. Practical lab — Annotate grammatical roles

All examples below are synthetic. Use the Northstar protocol and UPOS tags.

For each sentence:
- Record the token sequence.
- Assign one UPOS tag to every token.
- Include punctuation as a token where shown.
- Explain difficult decisions briefly.
- Keep the original token order.

### Part A — Basic tagging

Annotate each token in these sentences:

| ID | Sentence |
|---|---|
| LAB-501 | The learner reads a book. |
| LAB-502 | Grace writes carefully. |
| LAB-503 | They visited Eldoret yesterday. |
| LAB-504 | The useful report arrived early. |
| LAB-505 | Peter and Grace work together. |

### Part B — Context changes meaning

Tag the bolded word in each sentence and explain the difference.

1. They **book** a meeting.
2. The **book** is new.
3. Please **light** the room.
4. The room has bright **light**.
5. The **fast** vehicle arrived.
6. The vehicle moves **fast**.

### Part C — Function words

Annotate every token in these sentences, paying attention to DET, PRON, ADP, CCONJ and SCONJ:

1. This learner works in Nairobi.
2. She submitted the task because it was urgent.
3. Peter and Grace reviewed the report.
4. Although the team was tired, they continued.

### Part D — Verbs and auxiliaries

Annotate the tokens and explain the verb construction:

1. The students are learning.
2. Grace has completed the assignment.
3. They will submit the report.
4. Peter is confident.

Follow UPOS conventions rather than relying only on simplified classroom grammar labels.

### Part E — Tokenisation and quality review

A colleague produces this output for “Grace can't attend.”:

| Token | Tag |
|---|---|
| Grace | NOUN |
| can't | VERB |
| attend | NOUN |
| . | PUNCT |

Identify at least three problems or unresolved decisions. Explain why the tokenisation convention must be agreed before a final token-level annotation is accepted.

### Part F — Reflection

1. Which words were difficult to tag without reading the whole sentence?
2. Which UPOS categories were easiest to confuse?
3. How did tokenisation affect the annotation?
4. What should an annotator do when two interpretations seem possible?
5. Why is it important to use one tagset consistently?

## 14. Quality checklist

Before submitting a POS batch:

- [ ] The project's tagset and version are known.
- [ ] Tokenisation follows one documented convention.
- [ ] Every token is tagged in context.
- [ ] Every required token has one valid tag.
- [ ] NOUN and PROPN are distinguished appropriately.
- [ ] VERB and AUX follow the selected tagset.
- [ ] ADJ and ADV are distinguished by grammatical function.
- [ ] DET and PRON are distinguished by their use in context.
- [ ] CCONJ and SCONJ are used consistently.
- [ ] Punctuation and symbols follow the task rules.
- [ ] Original text and token order are preserved.
- [ ] No unrequested features or dependency labels have been added.
- [ ] Ambiguous cases are documented or escalated.
- [ ] Record and guideline versions are retained.

## 15. Knowledge check

1. What does POS tagging assign to a token?
2. Why must a POS annotator read the surrounding sentence?
3. What is the difference between NOUN and PROPN?
4. What is the difference between VERB and AUX in the UPOS tagset?
5. How do ADJ and ADV differ?
6. When is a word functioning as DET rather than PRON?
7. What is the difference between CCONJ and SCONJ?
8. Why is consistent tokenisation essential?
9. How does POS tagging differ from NER?
10. What does PUNCT represent?
11. Why should annotators avoid mixing tagsets?
12. What should happen when the grammatical role remains genuinely ambiguous?

## 16. Completion criteria

You complete this lesson when you can:

- Explain POS tagging and its purpose in NLP.
- Recognise the main UPOS categories.
- Tag ambiguous words based on sentence context.
- Distinguish POS tags from entities, sentiment labels and dependency relations.
- Apply a consistent tokenisation convention.
- Annotate auxiliaries, function words and punctuation according to the tagset.
- Produce a structured token-level dataset.
- Validate token order, text preservation and tag validity.
- Explain and escalate unresolved annotation decisions.

**Lesson deliverable:** a synthetic POS-tagged mini-dataset with token sequences, UPOS labels, a short ambiguity log and a quality-review checklist.

## 17. Looking ahead

In Lesson 06, we will study **Text Normalisation, Lemmatization and Stemming**. We will explore how NLP systems handle word forms, reduce words to base forms, and distinguish useful normalisation from changes that accidentally destroy meaning.

## 18. Further reading

- [Universal Dependencies — Universal POS tags](https://universaldependencies.org/u/pos/): definitions and examples for the UPOS tagset.
- [Universal Dependencies — Guidelines](https://universaldependencies.org/guidelines.html): broader guidance on consistent grammatical annotation.
- [spaCy — Linguistic features](https://spacy.io/usage/linguistic-features): practical introduction to tokenisation, POS tags, morphology and dependencies.
- [spaCy — Part-of-speech tagging](https://spacy.io/api/morphologizer): technical reference for assigning POS and morphological features.
- [NLTK — Part-of-speech tagging](https://www.nltk.org/book/ch05.html): background on categorising and tagging words.
- [Hugging Face — Token classification](https://huggingface.co/tasks/token-classification): how token-level labels are used in NLP workflows.

These references provide technical context. The approved project tagset, annotation guidelines and platform conventions remain authoritative for any production task.
