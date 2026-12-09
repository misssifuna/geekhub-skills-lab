# Module 03 · Lesson 08: Coreference Resolution and Discourse Relationships

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 03 — Text Annotation and NLP  
**Lesson:** 08  
**Estimated study time:** 90–120 minutes  
**Prerequisites:** Module 03, Lessons 01–07  
**Practice data:** Synthetic examples only

## 1. Purpose

Language connects ideas across sentences. A writer may introduce a person by name, refer to that person as “she” in the next sentence, and later call the same person “the project lead”. A reader understands that these expressions may refer to one person even though the words are different.

**Coreference resolution** identifies expressions that refer to the same entity. **Discourse annotation** examines relationships between units of text, such as cause, contrast, explanation, sequence and elaboration.

These tasks help NLP systems move beyond isolated sentences and interpret how a passage holds together.

This lesson builds on earlier work:
- Named Entity Recognition taught us to identify entity mentions.
- POS tagging helped us recognise pronouns and noun phrases.
- Dependency annotation helped us analyse grammatical relationships inside sentences.
- Coreference resolution now links referring expressions across a text.

The key principle is: **link mentions only when the text supports the link. Do not treat every repeated word, related concept or plausible real-world connection as coreference.**

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Explain coreference resolution and discourse relationships.
2. Distinguish an entity from a mention of that entity.
3. Identify antecedents, anaphors and coreference chains.
4. Recognise pronoun, nominal and proper-name mentions.
5. Distinguish coreference from repeated vocabulary, semantic relatedness and bridging references.
6. Annotate straightforward coreference links consistently.
7. Recognise ambiguity, split antecedents and missing antecedents.
8. Identify common discourse relations between sentences or clauses.
9. Separate entity links from discourse-relation labels.
10. Record uncertainty and follow a project's annotation policy.

## 3. What is a mention and what is an entity?

An **entity** is the person, organisation, place, object, event or other referent being discussed.

A **mention** is a word or span of text used to refer to that entity.

Example:

“**Maya** submitted the report. **She** later corrected **the document**.”

- Maya is a mention of a person.
- She is another mention of the same person.
- the report and the document may refer to the same document, depending on the context.

A single entity can have several mentions. Coreference annotation identifies which mentions refer to the same entity.

Do not confuse the text span with the entity itself. The mention is visible in the text; the entity is the referent inferred from context.

## 4. Coreference vocabulary

| Term | Meaning |
|---|---|
| Mention | A word or span that refers to an entity |
| Entity | The person, object, organisation or other referent being discussed |
| Antecedent | An earlier expression that a later expression refers back to |
| Anaphor | An expression whose interpretation depends on an earlier expression |
| Coreference chain | A set of mentions referring to the same entity |
| Pronoun resolution | Determining which entity a pronoun refers to |
| Cataphora | A reference that appears before its fuller identifying expression |
| Singleton | A mention that has no other coreferential mention in the annotated text |
| Bridging reference | A related reference that is not identity with an earlier mention |
| Split antecedent | A reference whose meaning depends on more than one earlier entity |

A project may use different terminology or may not annotate every mention type. Always read its guidelines.

## 5. Simple coreference chains

Consider:

“**Amina** joined the meeting. **She** presented the budget. **The analyst** answered questions afterwards.”

If the context confirms that Amina and the analyst are the same person, the chain is:

**Entity E1**
- Mention 1: Amina
- Mention 2: She
- Mention 3: The analyst

A chain can be represented with an entity ID:

| Mention ID | Text | Entity ID |
|---|---|---|
| M1 | Amina | E1 |
| M2 | She | E1 |
| M3 | The analyst | E1 |

The entity ID groups mentions that refer to the same entity. It is not necessarily a real-world identity record and should not be enriched with personal details beyond the task.

### Pronouns

Pronouns often refer to previously mentioned entities:

“David opened the file. **He** checked it.”

- He may refer to David.
- it may refer to the file.

But pronoun interpretation depends on context, grammar and project rules. A pronoun should not automatically be linked to the nearest noun.

### Nominal mentions

Different noun phrases can refer to the same entity:

“**The school principal** welcomed the visitors. **The headteacher** then introduced the programme.”

These mentions may refer to the same person in the context, but the annotator needs textual evidence or sufficient context. Similar job titles do not automatically establish identity.

### Repeated proper names

“**Nairobi** hosted the event. The conference later moved outside **the city**.”

The city may refer to Nairobi. A coreference chain can include proper names and descriptive noun phrases, not just pronouns.

## 6. Coreference is not the same as repetition or relatedness

These distinctions are essential.

| Relationship | Example | Coreference? |
|---|---|---|
| Same entity, different wording | “Maya” / “she” | Yes, when context supports it |
| Same entity, repeated name | “Nairobi” / “Nairobi” | Usually, if both refer to the same place |
| Related but distinct entities | “the school” / “the principal” | No |
| Part-whole relationship | “the car” / “the engine” | No; this may be bridging |
| Same topic, different objects | “the invoice” / “the payment” | Not automatically |
| Two different people with same role | “the manager” / “the manager” | Not necessarily |
| Repeated word with different meaning | “bank” (riverbank) / “bank” (financial institution) | No |

**Coreference means identity of reference, not merely association.**

### Bridging references

A bridging reference is connected to an earlier mention but does not refer to the same entity.

Example:

“I entered a house. **The kitchen** was bright.”

The kitchen is part of the house, but it is not the same entity as the house. This is a part-whole or bridging relationship, not coreference.

Another example:

“The company hired a new director. **The board** approved the appointment.”

The board is associated with the company but is not the same entity.

Some projects annotate bridging relations separately. Others do not annotate them at all. Never force a bridging link into a coreference chain.

## 7. Anaphora and cataphora

### Anaphora

An expression refers back to something introduced earlier.

“**The customer** called support. **They** requested a refund.”

They is an anaphoric mention if it refers to the customer.

### Cataphora

An expression appears before the fuller reference that identifies it.

“Before **she** spoke, **Maya** checked the microphone.”

She may refer forward to Maya. This is cataphoric reference.

Not every project supports cataphoric links in the same way. Follow the specified mention and linking rules.

## 8. A practical annotation workflow

Use this process when annotating a passage.

1. **Read the entire passage.** Do not resolve every pronoun sentence by sentence without context.
2. **Identify candidate mentions.** Mark proper names, noun phrases, pronouns and any other mention types required by the schema.
3. **Assign mention spans.** Follow the project's exact span-boundary rules.
4. **Identify likely referents.** Ask what person, object or entity each mention denotes.
5. **Compare candidate mentions.** Determine whether they refer to the same entity, rather than merely related entities.
6. **Create entity chains.** Assign a stable entity ID to each coreference cluster.
7. **Leave singletons unlinked when appropriate.** A mention with no other coreferential mention should not be forced into a chain.
8. **Record uncertainty.** Use the project's review or unresolved status if evidence is insufficient.
9. **Run consistency checks.** Check span boundaries, entity IDs and chain membership.
10. **Review the passage as a whole.** Confirm that links make sense across sentence boundaries.

## 9. Worked example: Northstar support passage

Synthetic passage:

“**Nora** contacted Northstar Support on Monday. **She** said that **her account** was locked. A support agent reviewed **the account** and sent **Nora** a reset link. **The agent** asked **her** to try again.”

A possible annotation:

| Mention ID | Mention text | Mention type | Entity ID |
|---|---|---|---|
| M1 | Nora | Proper name | E1 |
| M2 | She | Pronoun | E1 |
| M3 | her | Pronoun | E1 |
| M4 | her account | Noun phrase | E2 |
| M5 | the account | Noun phrase | E2 |
| M6 | Nora | Proper name | E1 |
| M7 | The agent | Noun phrase | E3 |
| M8 | her | Pronoun | E1 |

Entity chains:
- **E1 — Nora:** M1, M2, M3, M6, M8
- **E2 — Nora's account:** M4, M5
- **E3 — Support agent:** M7

Important judgement:
- The pronoun her in “her account” refers to Nora.
- The full phrase “her account” refers to the account, not Nora.
- The phrase “the account” refers back to that same account in this passage.
- “The agent” introduces a different entity.

This example demonstrates why mention boundaries matter. The possessive pronoun and the noun phrase containing it do not refer to the same entity.

A project may represent possessive determiners, nested mentions and overlapping spans differently. The table above is a simplified teaching representation.

## 10. Ambiguous and difficult cases

### A. Competing antecedents

“Lena spoke to Grace after **she** received the email.”

Who received the email? Lena or Grace? The sentence alone may not resolve it.

Do not choose based only on which name is closest. Use the wider passage or escalate.

### B. Gender-neutral and plural pronouns

“They” may refer to one person or several people, depending on context and usage. Annotators must not assume number or identity from stereotypes or personal expectations.

### C. Collective nouns

“The committee announced its decision. The members later explained it.”

The committee is a collective entity; the members are people who belong to it. They are related, but not identical. Do not merge the committee and its members into one chain.

### D. Split antecedents

“Lina met Omar. **They** prepared the presentation together.”

They may refer to the combined group Lina and Omar. Some annotation schemes support split antecedents; others do not. Follow the schema.

### E. Generic or non-referential pronouns

“It is raining.”

The word it does not refer to a specific object in the ordinary sense. Depending on the scheme, it may be treated as an expletive or non-referential pronoun rather than linked to an entity.

### F. Implicit or missing antecedents

“After arriving, the visitor sat down.”

The subject of arriving may be understood from the sentence, but there may be no explicit mention to link. Do not invent a mention unless the project explicitly supports zero anaphora or implicit arguments.

### G. Events and propositions

“Northstar cancelled the launch. This disappointed the team.”

This may involve reference to the preceding event or proposition, not simply a person or physical object. Some schemes annotate event or abstract-entity coreference; others focus on concrete entities.

## 11. Discourse relationships

Coreference links entities. Discourse relations link clauses, sentences or larger text units by describing how their meanings relate.

Common discourse relations include:

| Relation | Meaning | Example |
|---|---|---|
| Cause / reason | One unit gives the reason for another | “The road flooded, so the school closed.” |
| Contrast | Two units present opposing or differing information | “The device is affordable, but it is slow.” |
| Concession | One unit qualifies an expectation from another | “Although it was late, the team continued.” |
| Elaboration | One unit adds detail to another | “The system failed. In particular, the login service stopped responding.” |
| Explanation | One unit clarifies another | “The launch was delayed because testing was incomplete.” |
| Temporal sequence | Units describe events in time order | “The customer registered. Later, she paid.” |
| Condition | One unit states a condition for another | “If payment succeeds, the account activates.” |
| Result | One unit describes the outcome of another | “The server restarted; consequently, service resumed.” |

Different discourse frameworks use different relation names and levels of granularity. The table is an introductory set of meanings, not a universal label inventory.

### Coreference versus discourse relation

Compare:

“**Maya** submitted the form. **She** received a confirmation.”

- Maya and She are coreferential mentions of the same person.
- The two sentences also have a temporal or sequence relationship, depending on the context and annotation scheme.

One passage can therefore contain both entity links and discourse relations. They answer different questions:
- Coreference: who or what is being referred to?
- Discourse: how do these text units relate in meaning?

## 12. Discourse annotation workflow

1. Divide the passage into the units required by the task: clauses, sentences or larger spans.
2. Read the surrounding context.
3. Identify the relation between each relevant pair of units.
4. Determine direction where the scheme requires it: which unit supports, explains or contrasts with the other?
5. Apply the project's relation inventory.
6. Distinguish explicit connectives (because, although, however) from relations inferred from context.
7. Avoid assigning a relation simply because two sentences are adjacent.
8. Record uncertainty where multiple interpretations remain possible.
9. Check that relation direction and span boundaries match the scheme.

A connective can be useful evidence, but it does not remove the need to interpret the actual relationship.

## 13. Northstar annotation protocol

**Project:** Northstar Customer Correspondence  
**Task ID:** NS-COREF-DISC-01  
**Purpose:** Identify entity mentions, coreference chains and basic discourse relations in short English passages  
**Version:** 1.0.0  
**Mention types:** Proper names, noun phrases and referential pronouns  
**Coreference output:** Mention ID, text span, sentence ID, entity ID and confidence/review status  
**Discourse output:** Unit IDs, relation label, direction and evidence  
**Policy:** Bridging, split antecedents and implicit mentions must be flagged for review unless explicitly supported by the project schema.

### Project rules

- Read the complete passage before linking mentions.
- Preserve original text and exact mention spans.
- Assign stable mention IDs and entity IDs.
- Do not merge entities merely because they are related.
- Do not assume a pronoun refers to the nearest noun.
- Do not infer a person's identity from demographic stereotypes.
- Mark ambiguous references for review.
- Use only approved discourse labels.
- Record guideline version and annotator decisions.
- Keep coreference and discourse annotations in separate fields.

## 14. Practical lab — Resolve references across a passage

All data below is synthetic.

### Part A — Identify mentions

Read the passage:

“**Ibrahim** opened a support ticket. **He** explained that **his laptop** would not start. **The device** had displayed an error message. A technician contacted **Ibrahim** and asked **him** to provide the model number.”

Create a mention table with:

- mention_id
- sentence_id
- exact_mention_text
- mention_type
- entity_id
- decision_note

Identify which mentions refer to the same person and which refer to the same device.

### Part B — Build coreference chains

For the passage in Part A:
1. Create an entity chain for Ibrahim.
2. Create an entity chain for the laptop/device if the context supports it.
3. Explain why “his” and “his laptop” must not be treated as the same referent.
4. Identify any singleton mentions.

### Part C — Distinguish identity from association

For each pair, state whether it is coreference, bridging/association, or unrelated. Explain briefly.

1. “A school opened. The principal welcomed visitors.”
2. “A school opened. The institution welcomed visitors.”
3. “A car stopped. Its engine was still running.”
4. “Maya called. She left a message.”
5. “The invoice arrived. The payment was processed.”

### Part D — Resolve ambiguity

Analyse:

“**Peter** told **James** that **he** had been selected.”

- What are the possible antecedents of he?
- Does the sentence alone provide enough evidence?
- What context might resolve the reference?
- What should the annotator record if it remains ambiguous?

### Part E — Annotate discourse relations

Identify the most appropriate introductory discourse relation for each pair. Explain the evidence and note where more than one interpretation may be possible.

1. “The server failed. Therefore, the service became unavailable.”
2. “The product is inexpensive. However, it has limited storage.”
3. “The team completed the review. Next, it prepared the report.”
4. “The request was rejected because the form was incomplete.”
5. “The application supports offline access. For example, users can save drafts without a connection.”

### Part F — Reflection

1. What is the difference between an entity and a mention?
2. What is a coreference chain?
3. How does bridging differ from coreference?
4. Why should an annotator read the full passage before resolving pronouns?
5. What is a split antecedent?
6. How does a discourse relation differ from a coreference link?
7. Why should ambiguous references be escalated rather than guessed?

## 15. Quality checklist

Before submitting coreference and discourse annotations:

- [ ] The complete passage has been read.
- [ ] Mention spans follow the project's boundary rules.
- [ ] Mention IDs are unique and stable.
- [ ] Entity IDs are consistent within each chain.
- [ ] Only mentions referring to the same entity are grouped.
- [ ] Related but distinct entities are not merged.
- [ ] Possessive pronouns and the noun phrases they modify are distinguished.
- [ ] Pronouns are not linked solely by proximity.
- [ ] Singletons are handled according to the project rules.
- [ ] Ambiguous, split or implicit references are treated according to the schema.
- [ ] Discourse units and relation spans are correctly identified.
- [ ] Relation labels and direction follow the approved framework.
- [ ] Coreference and discourse fields are kept separate.
- [ ] Uncertainty and adjudication needs are documented.
- [ ] Guideline version and annotation provenance are recorded.

## 16. Knowledge check

1. What is a mention?
2. What is an entity?
3. What is an antecedent?
4. What is an anaphor?
5. What is a coreference chain?
6. Why is “the school” not coreferential with “the principal”?
7. What is a bridging reference?
8. What is the difference between anaphora and cataphora?
9. What is a singleton mention?
10. Why might “they” refer to a single person in some contexts?
11. What is a split antecedent?
12. Why should “it” in “It is raining” not automatically be linked to a physical entity?
13. How does a discourse relation differ from a coreference relation?
14. Name three common discourse relations and give an example of each.
15. What should an annotator do when two antecedents are plausible?

## 17. Completion criteria

You complete this lesson when you can:

- Identify entity mentions in a multi-sentence passage.
- Build a consistent coreference chain.
- Distinguish coreference from bridging and general association.
- Explain anaphora, cataphora, singleton mentions and split antecedents.
- Identify basic discourse relationships.
- Keep entity links separate from discourse relations.
- Document ambiguity and apply project-specific escalation rules.
- Produce a structured annotation record with stable IDs.

**Lesson deliverable:** A mention table, at least two coreference chains, an ambiguity note, a discourse-relation table and a short quality review using synthetic text.

## 18. Looking ahead

In Lesson 09, we will study **Text Summarisation and Key Information Annotation**: identifying the information that matters, distinguishing supported facts from inference, and annotating summaries for coverage, faithfulness and relevance.

## 19. Further reading

- [Stanford CoreNLP — Coreference](https://stanfordnlp.github.io/CoreNLP/coref.html): overview of coreference processing and annotation concepts.
- [Universal Anaphora — Guidelines](https://universalanaphora.github.io/UniversalAnaphora/): a cross-lingual resource and guidelines for anaphora annotation.
- [GUM Corpus](https://github.com/amir-zeldes/gum): a richly annotated corpus with coreference and discourse-related annotation.
- [RST Discourse Treebank](https://catalog.ldc.upenn.edu/LDC2002T07): a foundational resource for rhetorical/discourse structure.
- [spaCy — Linguistic Features](https://spacy.io/usage/linguistic-features): useful background on entities, noun chunks and linguistic processing.

These resources describe different annotation frameworks. Their labels and conventions are not interchangeable. The project's approved guidelines remain authoritative for production work.
