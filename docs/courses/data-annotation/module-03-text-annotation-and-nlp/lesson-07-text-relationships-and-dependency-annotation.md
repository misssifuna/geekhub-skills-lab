# Module 03 · Lesson 07: Text Relationships and Dependency Annotation

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 03 — Text Annotation and NLP  
**Lesson:** 07  
**Estimated study time:** 90–120 minutes  
**Prerequisites:** Module 03, Lessons 01–06  
**Practice data:** Synthetic examples only

## 1. Purpose

A sentence is not merely a sequence of words. Its words have grammatical relationships: a subject performs or experiences an action, an object may receive that action, and modifiers add information about other words.

**Dependency annotation** represents these relationships between individual words. It helps NLP systems analyse sentence structure, extract relationships, support information extraction and build syntactic representations.

In earlier lessons, you classified text, identified entities, assigned parts of speech and normalised words. This lesson builds on that foundation by asking:

- Which word is the central head of a relationship?
- Which word depends on that head?
- What grammatical relation connects them?
- Do all tokens form a valid dependency tree?

The central principle is: **annotate the grammatical relationship supported by the sentence and the project's annotation conventions, not the relationship you think the writer intended.**

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Explain dependency grammar and dependency annotation.
2. Distinguish a head from its dependent.
3. Identify the root of a dependency tree.
4. Recognise common dependency relations, including subjects, objects and modifiers.
5. Distinguish dependency annotation from POS tagging, NER and constituency parsing.
6. Represent a simple sentence as token-level head and relation annotations.
7. Apply basic tree-integrity checks.
8. Recognise ambiguous attachment, coordination and language variation.
9. Follow a project-specific dependency scheme consistently.
10. Document uncertainty and escalate unresolved syntactic ambiguity.

## 3. What is dependency annotation?

Dependency annotation describes how words in a sentence depend on other words. A dependency relation connects a **head** to a **dependent**.

Consider:

**The learner reads a book.**

The main action is **reads**. The learner is the subject of that action; book is its object. The words The and a are determiners attached to their respective nouns.

A simplified dependency representation is:

- reads → learner: nominal subject (nsubj)
- reads → book: object (obj)
- learner → The: determiner (det)
- book → a: determiner (det)

The arrow here means “the word on the left is the head of the word on the right”.

A dependency annotation commonly records, for every token:
- Its token ID and text.
- Its part-of-speech tag.
- Its head token ID.
- Its dependency relation to that head.

The exact fields and label inventory depend on the project's scheme.

## 4. Essential vocabulary

| Term | Meaning |
|---|---|
| Token | A unit produced by the project's tokenisation rules, usually a word or punctuation mark |
| Head | The word that another token depends on |
| Dependent | The token connected to a head by a grammatical relation |
| Dependency relation | The label describing the grammatical relationship |
| Root | The central token of the sentence's dependency tree, with no ordinary head |
| Dependency tree | A structured representation connecting sentence tokens through head-dependent relations |
| Attachment | The decision about which head a token or phrase depends on |
| Coordination | A structure joining words or phrases of similar grammatical status |

A head is not necessarily the first word, longest word or most important word in a sentence. In a basic English clause, the main lexical verb is often the root, but other constructions and language-specific conventions can differ.

## 5. Dependency annotation versus other NLP tasks

These tasks are related, but they answer different questions.

| Task | Main question | Example output |
|---|---|---|
| Tokenisation | Where are the tokens? | The / learner / reads / a / book / . |
| POS tagging | What grammatical category is each token? | learner = NOUN; reads = VERB |
| NER | Which spans refer to named entities? | Nairobi = LOC |
| Dependency annotation | How are the tokens grammatically connected? | reads → learner = nsubj |
| Constituency parsing | How are words grouped into nested phrases? | [NP The learner] [VP reads a book] |

A sentence can have all these annotations at once. POS tags describe individual tokens; dependency relations describe connections between tokens.

### Dependency versus constituency

Dependency parsing focuses on head-dependent relationships between words. Constituency parsing focuses on phrase structure and nested groups, such as noun phrases (NP) and verb phrases (VP).

Neither representation replaces the other. The project should specify which representation it requires.

## 6. Heads, dependents and the root

Take this sentence:

**Mina carefully opened the door.**

A simplified analysis:

- opened is the root.
- Mina is the subject of opened.
- carefully modifies opened.
- door is the object of opened.
- the is a determiner attached to door.

A compact tree-like view:

~~~text
                 opened (ROOT)
                /      |       \
          Mina       carefully  door
         (nsubj)      (advmod)  (obj)
                                  |
                                 the
                                (det)
~~~

The tree shows the central verb and the words connected to it. The relation label is conventionally written on the dependent's arc to its head, although diagrams and tools may display direction differently. Always follow the project's display and export convention.

### The root convention

In a common Universal Dependencies representation:
- The sentence has one root token.
- The root token's head is represented by a special root value, commonly 0.
- The root relation is labelled **root**.
- Every other token has one head token in the same sentence.

Some projects use different encodings, so confirm the required schema before annotation.

## 7. Common dependency relations

Universal Dependencies (UD) provides a widely used cross-linguistic framework. The following labels are common UD relations. This is a practical introduction, not a complete label inventory.

| Relation | Meaning | Example |
|---|---|---|
| root | The root of the sentence | reads is root in “Sam reads.” |
| nsubj | Nominal subject | Sam → reads as subject of reads |
| obj | Direct object | book → reads as object of reads |
| iobj | Indirect object | Maya → gave in “Lee gave Maya a book.” |
| amod | Adjectival modifier | red → car |
| advmod | Adverbial modifier | quickly → ran |
| det | Determiner | the → car |
| case | Case-marking element, often a preposition in English | in → room |
| obl | Oblique nominal dependent | park → walked in “They walked in the park.” |
| aux | Auxiliary dependent | has → arrived |
| cop | Copula dependent | is → ready |
| compound | Compound element | school → bus in “school bus” |
| conj | Coordinated element | tea → coffee in “tea and coffee” |
| cc | Coordinating conjunction | and → coffee in “tea and coffee” |
| punct | Punctuation | . → reads |

**Important:** The examples above describe a common UD analysis. Some labels and attachment conventions can be unintuitive at first. For instance, in UD, a preposition such as **in** is commonly attached to the noun it introduces with the relation **case**, while that noun may attach to the verb as **obl**.

### Subject: nsubj

A nominal subject is commonly the noun or pronoun associated with the clause's predicate.

- “Amina laughed.”
- Amina is the nsubj of laughed.

### Direct object: obj

A direct object is a core argument of a verb in constructions that take one.

- “Amina opened the window.”
- window is the obj of opened.

### Indirect object: iobj

An indirect object is another core argument, often a recipient or beneficiary.

- “Amina gave Brian a notebook.”
- Brian is commonly analysed as iobj of gave.
- notebook is obj of gave.

The precise analysis can depend on the language and construction.

### Modifiers: amod and advmod

Modifiers add information to another word.

- “a quiet room”: quiet modifies room (amod).
- “spoke softly”: softly modifies spoke (advmod).

### Determiners: det

Determiners include words such as the, a and this.

- “the report”: the is attached to report with det.

### Auxiliary and copula relations: aux and cop

Auxiliary verbs help express tense, aspect, voice or modality.

- “She has arrived”: has is an auxiliary of arrived (aux).

In a UD-style copular construction:

- “The room is quiet”: quiet is the root; room is its subject; is attaches to quiet as cop.

This may feel different from the way a learner first identifies the verb in a sentence. Follow the selected annotation scheme rather than improvising a different analysis.

### Oblique and case relations: obl and case

In “They waited at the station”:
- waited is the main predicate.
- station may be an oblique dependent (obl) of waited.
- at is attached to station with case.

Prepositions and their attachment are a frequent source of confusion. Use the scheme's examples.

### Coordination: conj and cc

Coordination connects words or phrases of similar grammatical status.

In “Mina bought tea and coffee”:
- coffee is commonly attached to tea using conj.
- and is attached using cc.

The first coordinated element often attaches to the external head, while later coordinated elements attach to the first conjunct in a basic UD analysis.

## 8. A worked token table

Sentence:

**The young analyst reviewed the report carefully.**

For this simplified English UD-style example:

| ID | Token | POS (simplified) | Head ID | Relation |
|---:|---|---|---:|---|
| 1 | The | DET | 3 | det |
| 2 | young | ADJ | 3 | amod |
| 3 | analyst | NOUN | 4 | nsubj |
| 4 | reviewed | VERB | 0 | root |
| 5 | the | DET | 6 | det |
| 6 | report | NOUN | 4 | obj |
| 7 | carefully | ADV | 4 | advmod |
| 8 | . | PUNCT | 4 | punct |

How to read it:
1. Token 4, reviewed, is the root.
2. Token 3, analyst, depends on reviewed as its subject.
3. Token 1 and token 2 modify analyst.
4. Token 6 depends on reviewed as its object.
5. Token 5 modifies report.
6. Token 7 modifies reviewed.
7. The punctuation token attaches to the root.

This table is a simplified teaching example. A production project should state its exact tokenisation, POS tagset and dependency scheme.

## 9. Ambiguous attachment

A phrase may be capable of attaching to more than one part of a sentence.

Consider:

**I saw the teacher with binoculars.**

Possible interpretations:
- I used binoculars to see the teacher.
- The teacher had binoculars.

The phrase “with binoculars” can attach to the seeing event or to teacher, depending on the intended structure. Without enough context, an annotator should not pretend certainty.

A professional procedure:
1. Read the full sentence and available context.
2. Identify the plausible heads.
3. Consult project examples and attachment rules.
4. Use an uncertainty or escalation label if the scheme provides one.
5. Do not infer facts that are not supported by the evidence.

## 10. Coordination and sentence complexity

Coordination can be deceptively difficult.

**Mina and Joel reviewed the report.**

The subject contains two coordinated names. In a common UD analysis:
- Mina is the subject of reviewed.
- Joel is connected to Mina with conj.
- and is connected to Joel with cc.

Now consider:

**Mina reviewed and approved the report.**

Here, reviewed and approved are coordinated predicates. The exact attachment and treatment of shared arguments follow the project's syntactic conventions.

Do not assume that every word following “and” is a new sentence or a dependent of the conjunction. Identify the grammatical units first.

## 11. Tree integrity and validation

A dependency annotation should form a valid structure under the selected scheme.

For a basic single-sentence UD-style tree, check:

1. **One root:** exactly one token is assigned the root relation.
2. **One head per non-root token:** each other token has one valid head.
3. **Valid head IDs:** every head points to a token in the same sentence, except the root's special head value.
4. **No self-heads:** a token cannot be its own head.
5. **No cycles:** following head links must not loop back to a token.
6. **Connected structure:** every token must ultimately connect to the root.
7. **Valid relation labels:** labels must belong to the approved inventory.
8. **Correct sentence boundaries:** tokens must belong to the correct sentence.
9. **Consistent token IDs:** IDs must be unique and follow the project's tokenisation convention.
10. **Punctuation handling:** punctuation must follow the project's rules.

A structurally valid tree can still be linguistically wrong. Automated validation catches structural defects; human review is needed to judge whether the grammatical relationships are correct.

## 12. Common annotation errors

| Error | Why it is a problem | Better practice |
|---|---|---|
| Choosing the first verb as root automatically | The construction may have a different root under the scheme | Identify the predicate and apply scheme rules |
| Confusing subject and object | Reverses grammatical roles | Ask which participant is subject and which is object |
| Treating every preposition as a child of the verb | May conflict with the chosen scheme | Apply the project's case/oblique conventions |
| Using a label not in the inventory | Makes output inconsistent or invalid | Use the approved label set |
| Assigning two heads to one token | Breaks the basic tree structure | Give each non-root token one head |
| Creating a cycle | Makes the dependency structure invalid | Trace every head path to the root |
| Guessing ambiguous attachment | Adds unsupported interpretation | Review context or escalate |
| Ignoring coordination | Misrepresents how phrases or predicates connect | Identify conjuncts and conjunction markers |
| Mixing POS and dependency labels | Confuses token category with syntactic function | Keep POS and dependency fields separate |
| Changing token boundaries without approval | Makes offsets and token IDs unreliable | Follow the tokenisation specification |

## 13. Northstar dependency annotation protocol

**Project:** Northstar Customer Correspondence  
**Task ID:** NS-DEP-01  
**Purpose:** Annotate basic syntactic dependencies in short English support messages  
**Scheme:** Universal Dependencies-style labels for this teaching task  
**Version:** 1.0.0  
**Tokenisation:** One token per whitespace-separated word or punctuation mark for the supplied examples  
**Output:** Token table with token ID, text, POS, head ID and dependency relation

### Project rules

- Preserve the original sentence.
- Do not merge or split tokens unless the task specification permits it.
- Use the supplied label inventory.
- Assign one root per sentence.
- Assign one head to every non-root token.
- Record uncertainty rather than guessing.
- Escalate cases where the scheme or context does not resolve the analysis.
- Keep sentence IDs and token IDs stable.

The simplified whitespace tokenisation in this exercise is for teaching convenience. Real NLP tokenisers may split contractions, punctuation and multi-part expressions differently.

## 14. Practical lab — Build dependency trees

All examples below are synthetic. Use the Northstar protocol and the simplified tokenisation rule.

### Part A — Identify heads and dependents

For each sentence:
1. Identify the root.
2. Identify the subject.
3. Identify the object if one is present.
4. Identify modifiers and punctuation.
5. Explain your reasoning.

| ID | Sentence |
|---|---|
| LAB-701 | The agent answered the question. |
| LAB-702 | Amina quickly closed the window. |
| LAB-703 | The careful student completed the assignment. |
| LAB-704 | Joel gave Mira a notebook. |
| LAB-705 | The service is reliable. |

### Part B — Create token tables

Create a table for LAB-701 and LAB-702 with these columns:

- sentence_id
- token_id
- token
- POS
- head_id
- dependency_relation

Use the worked example in Section 8 as your format guide. Apply the simplified UD-style conventions described in this lesson.

### Part C — Coordination

Analyse:

1. “Mina and Joel arrived.”
2. “The team planned and launched the project.”

Identify the coordinated elements and explain how conj and cc are used in your chosen analysis.

### Part D — Ambiguous attachment

Analyse:

**“The assistant saw the manager with a camera.”**

- What are the possible attachments for “with a camera”?
- What additional context could resolve the ambiguity?
- What should an annotator do if the context is unavailable?

Do not invent the intended meaning.

### Part E — Validate a dependency tree

Review this deliberately flawed table for the sentence “The learner reads a book.”

| ID | Token | Head ID | Relation |
|---:|---|---:|---|
| 1 | The | 2 | det |
| 2 | learner | 3 | nsubj |
| 3 | reads | 0 | root |
| 4 | a | 5 | det |
| 5 | book | 5 | obj |
| 6 | . | 3 | punct |

Identify the structural error or errors. Explain how to correct them. Check whether every token ultimately connects to the root and whether any token points to itself.

### Part F — Reflection

1. How is dependency annotation different from POS tagging?
2. What is the difference between a head and a dependent?
3. Why does a dependency tree need a root?
4. Why can a structurally valid tree still be linguistically incorrect?
5. Why should ambiguous attachment be escalated rather than guessed?

## 15. Quality checklist

Before submitting dependency annotations:

- [ ] The sentence and tokenisation follow the task specification.
- [ ] Original text is preserved.
- [ ] Token IDs are unique and stable within the sentence.
- [ ] POS tags and dependency labels are stored separately.
- [ ] Exactly one root is assigned under the selected convention.
- [ ] Every non-root token has exactly one head.
- [ ] Every head ID is valid.
- [ ] No token points to itself.
- [ ] The tree contains no cycles.
- [ ] Every token connects to the root.
- [ ] All relation labels belong to the approved inventory.
- [ ] Subjects, objects and modifiers are distinguished correctly.
- [ ] Coordination is handled consistently.
- [ ] Ambiguous attachments are documented or escalated.
- [ ] The scheme and guideline version are recorded.
- [ ] A human reviewer has checked linguistic correctness.

## 16. Knowledge check

1. What does dependency annotation represent?
2. What is a head?
3. What is a dependent?
4. What is the root of a dependency tree?
5. What does nsubj represent?
6. How does obj differ from iobj?
7. What is the difference between amod and advmod?
8. What do det, aux and punct represent?
9. In a UD-style analysis, how may a preposition such as “in” relate to an oblique noun?
10. How does dependency parsing differ from constituency parsing?
11. What do conj and cc represent?
12. Why should a basic dependency tree have no cycles?
13. Can a valid tree still contain an incorrect grammatical analysis? Explain.
14. What should an annotator do when a phrase has two plausible attachment points?
15. Why must a project specify tokenisation and label conventions?

## 17. Completion criteria

You complete this lesson when you can:

- Explain head-dependent relationships and the root.
- Distinguish dependency annotation from POS tagging, NER and constituency parsing.
- Identify common subject, object and modifier relations.
- Produce a basic token-level dependency table.
- Explain coordination and ambiguous attachment.
- Validate a dependency tree for structural integrity.
- Recognise when to escalate an uncertain analysis.
- Follow and document a defined annotation scheme.

**Lesson deliverable:** Two completed token-level dependency tables, a coordination analysis, an ambiguity note and a structural validation review using synthetic examples.

## 18. Looking ahead

In Lesson 08, we will continue developing text annotation skills by examining **Coreference Resolution and Discourse Relationships**: how pronouns and other expressions refer to entities introduced elsewhere in a text, and how meaning can connect across sentences.

## 19. Further reading

- [Universal Dependencies — Introduction](https://universaldependencies.org/u/overview/introduction.html): overview of the UD framework and dependency-based annotation.
- [Universal Dependencies — Relations](https://universaldependencies.org/u/dep/): definitions and examples of dependency relation labels.
- [Universal Dependencies — Guidelines](https://universaldependencies.org/guidelines.html): annotation conventions and language-specific guidance.
- [spaCy — Linguistic Features](https://spacy.io/usage/linguistic-features): token attributes, dependency parsing and syntactic relationships.
- [Stanford NLP — Dependency Parsing](https://nlp.stanford.edu/software/nndep.html): background on neural dependency parsing.

These resources explain general frameworks and tools. The project's approved scheme, language-specific guidelines and task instructions remain authoritative for production annotation.
