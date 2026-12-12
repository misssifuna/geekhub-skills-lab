-- Publish the six-lesson CRM Fundamentals and Sales Support pathway.
-- Content is sourced from misssifuna/geekhub-crm-training on main.
-- This migration is safe to apply once and does not alter existing pathways or enrolments.

BEGIN;

DO $crm_pathway$
DECLARE
  v_pathway_id uuid;
  v_module_id uuid;
BEGIN
  INSERT INTO public.learning_pathways (
    title,
    slug,
    description,
    pathway_type,
    status,
    created_by,
    published_at
  )
  VALUES (
    'CRM Fundamentals and Sales Support',
    'crm-fundamentals-sales-support',
    'A six-lesson professional learning pathway covering CRM foundations, HubSpot records, opportunity management, reliable CRM data, reporting and accountable professional client delivery.',
    'SHARED'::public.learning_pathway_type,
    'DRAFT'::public.learning_pathway_status,
    '5ca2741f-9a7f-4594-b683-6ffe636c7408'::uuid,
    NULL
  )
  ON CONFLICT (slug) DO NOTHING;

  SELECT id INTO v_pathway_id
  FROM public.learning_pathways
  WHERE slug = 'crm-fundamentals-sales-support';

  IF v_pathway_id IS NULL THEN
    RAISE EXCEPTION 'CRM Fundamentals pathway could not be created or located';
  END IF;

  INSERT INTO public.learning_modules (
    pathway_id,
    title,
    summary,
    position
  )
  VALUES (
    v_pathway_id,
    'CRM Fundamentals and Professional Practice',
    'Six progressive lessons, from core CRM concepts to a client-ready professional capstone.',
    1
  )
  ON CONFLICT (pathway_id, position) DO NOTHING;

  SELECT id INTO v_module_id
  FROM public.learning_modules
  WHERE pathway_id = v_pathway_id
    AND position = 1;

  IF v_module_id IS NULL THEN
    RAISE EXCEPTION 'CRM Fundamentals module could not be created or located';
  END IF;

  INSERT INTO public.learning_lessons (
    module_id,
    title,
    summary,
    content_markdown,
    learning_objectives,
    duration_minutes,
    position,
    is_required
  )
  VALUES
    (
      v_module_id,
      'CRM Fundamentals',
      'Module: CRM Foundations | Level: Beginner | Suggested study time: 35–45 minutes.',
      '# Lesson 1: CRM Fundamentals

**Module:** CRM Foundations  
**Level:** Beginner  
**Suggested study time:** 35–45 minutes  
**Related live session:** 75–90 minutes

## 1. What you will learn

By the end of this lesson, you should be able to:

- Define Customer Relationship Management (CRM).
- Explain why CRM is more than a digital address book.
- Distinguish a prospect, lead, qualified lead and customer.
- Explain the value of reliable relationship records.
- Describe the GeekHub prospect-to-follow-up workflow.

## 2. The problem CRM solves

Imagine GeekHub identifies 100 organisations that may need its services. Information is scattered across notebooks, spreadsheets, email and WhatsApp. One team member contacts a school, another contacts the same school without knowing about the first conversation, and nobody is certain who promised to follow up.

This creates practical problems:

- Duplicate or contradictory communication.
- Lost information when a team member is unavailable.
- Missed follow-ups.
- Unclear responsibility.
- Difficulty identifying promising opportunities.
- Reports based on memory rather than evidence.

The underlying problem is not simply where information is stored. It is the absence of a shared process for managing relationships and acting on what the team learns.

## 3. What is CRM?

**Customer Relationship Management (CRM)** is the combination of strategy, processes and supporting technology used to manage an organisation''s relationships and interactions with current and potential customers.

CRM has three connected dimensions:

1. **Strategy:** how an organisation intends to build and maintain relationships.
2. **Process:** the steps people follow to identify, research, contact and support prospects or customers.
3. **Technology:** the tools used to organise information, record interactions, coordinate work and report progress.

A CRM platform supports the process; it does not replace judgement, clear procedures or responsible follow-through.

### CRM is more than an address book

An address book might store a person''s name, telephone number and email. A useful CRM record should help an authorised team member understand:

- Who the person or organisation is.
- How the record relates to a potential opportunity.
- What has happened so far.
- What the team has learned and where the information came from.
- What should happen next.
- Who is responsible for the next action.

## 4. Why organisations use CRM

A well-maintained CRM supports:

- **Organisation:** information is kept in a consistent structure.
- **Continuity:** authorised colleagues can understand relationship history.
- **Accountability:** owners and next actions are visible.
- **Follow-up discipline:** commitments are less likely to be forgotten.
- **Customer experience:** people are less likely to repeat information unnecessarily.
- **Sales visibility:** the team can see where opportunities stand.
- **Better decisions:** managers can use recorded evidence rather than guesswork.

The platform alone does not guarantee these benefits. They depend on the quality and responsible use of the information entered.

## 5. Important relationship terms

Use these working definitions throughout this course. Other organisations may define some terms differently.

| Term | Meaning in this course |
|---|---|
| Prospect | A potential customer or organisation identified for possible engagement, but not yet sufficiently assessed. |
| Lead | A prospect showing identifiable interest or meeting an initial criterion for further engagement. |
| Qualified lead | A lead assessed as having a credible need, fit or opportunity worth pursuing. |
| Customer | A person or organisation that has completed the required purchase or engagement. |
| Pipeline | An organised set of stages used to manage an opportunity. |
| Follow-up | A planned subsequent action after an interaction or attempted contact. |
| Conversion | Achievement of a defined desired outcome, such as a completed purchase. |

A name in a database is not automatically a qualified lead. Identification is the beginning; research and qualification help determine whether an opportunity is worth pursuing.

**Example:** A school found through public research is a prospect. If it asks for information about website services, it may become a lead. If its needs, decision process and timing are assessed and there is a credible fit, it may be qualified. It becomes a customer after completing the agreed purchase or engagement.

## 6. The GeekHub prospect workflow

GeekHub uses this working sequence:

**Prospect Database → Research → Qualification → Outreach → Results & Follow-up**

### Stage 1: Prospect Database

Record the potential organisation or contact in a structured way. Search for an existing record before creating another.

### Stage 2: Research

Find reliable information that helps the team understand the prospect. Record useful facts, the source and the date checked. Separate verified facts from assumptions.

### Stage 3: Qualification

Assess whether a credible opportunity exists. Consider the prospect''s need, service fit, evidence, access to an appropriate contact and timing. Record what remains unknown.

### Stage 4: Outreach

Make a relevant, respectful approach through an appropriate channel. Record the date, channel, purpose and outcome. Respect opt-outs and communication preferences.

### Stage 5: Results & Follow-up

Record what happened and determine the next step. An active opportunity should have a clear owner and a specific next action, with a sensible due date where applicable.

## 7. Example: applying the workflow

GeekHub discovers a local business whose website appears outdated.

- **Prospect Database:** create or locate the business record.
- **Research:** review its public website and record the date and source.
- **Qualification:** identify a possible website optimisation need, while noting that the business has not confirmed it.
- **Outreach:** contact the appropriate person respectfully and explain the reason for reaching out.
- **Results & Follow-up:** record the response. If the business requests a proposal, define the specific opportunity and next action.

Notice the distinction: an outdated-looking website is a research observation, not proof that the business wants to buy a service.

## 8. Data discipline from day one

Good CRM habits include:

- Enter information accurately and consistently.
- Search before creating a record.
- Record sources and research dates.
- Distinguish facts from assumptions.
- Log meaningful interactions promptly.
- Assign an owner and next action to active work.
- Update information when circumstances change.
- Respect privacy, access permissions and opt-outs.
- Never place passwords or unnecessary sensitive personal information in CRM notes.

Ask yourself: **If another authorised team member opened this record tomorrow, could they understand the situation and know what should happen next?**

## 9. Guided activity

A team member finds a school through its public website. The website lists a telephone number, but there is no evidence that the school needs a new website.

Write down:

1. Two facts that can be recorded from the public website.
2. One possible opportunity hypothesis.
3. One piece of information that remains unknown.
4. A suitable research or qualification next step.
5. Why it would be premature to label the school a customer.

**Suggested reflection:** Record the website as a source and the date it was checked. Treat the possible need as a hypothesis until confirmed.

## 10. Knowledge check

Answer before consulting the flashcards or question bank.

1. What three dimensions make up CRM?
2. Why is CRM more than a digital address book?
3. What is the difference between a prospect and a qualified lead?
4. Name the five stages of the GeekHub workflow.
5. Why should assumptions be distinguished from verified facts?

## 11. Lesson summary

- CRM combines strategy, process and technology.
- A useful CRM supports continuity, accountability and informed decisions.
- A prospect is not automatically a lead, qualified lead or customer.
- GeekHub''s workflow moves from identification through research and qualification to outreach and follow-up.
- Reliable records need evidence, ownership and a clear next action.

**Key principle:** Good relationship management begins with reliable information and consistent action.

## Continue learning

- [Revise with flashcards](../flashcards.md#lesson-1-crm-fundamentals)
- [Try the practice questions](../practice-questions.md#lesson-1-crm-fundamentals)
- [Complete Assignment 1](../assignments.md#assignment-1-crm-foundations-and-record-management)
- [Facilitator guide](../../../facilitator-guides/lesson-01-crm-fundamentals.md)
',
      ARRAY['Define Customer Relationship Management (CRM).', 'Explain why CRM is more than a digital address book.', 'Distinguish a prospect, lead, qualified lead and customer.', 'Explain the value of reliable relationship records.', 'Describe the GeekHub prospect-to-follow-up workflow.']::text[],
      40,
      1,
      true
    ),
    (
      v_module_id,
      'Understanding HubSpot CRM',
      'Module: Working with HubSpot | Level: Beginner | Suggested study time: 40–50 minutes.',
      '# Lesson 2: Understanding HubSpot CRM

**Module:** Working with HubSpot  
**Level:** Beginner  
**Suggested study time:** 40–50 minutes  
**Related live session:** 90 minutes

## 1. What you will learn

By the end of this lesson, you should be able to:

- Explain the purpose of the main HubSpot CRM records.
- Distinguish Contacts, Companies and Deals.
- Explain properties, activities and associations.
- Describe how records connect to tell the story of a relationship.
- Recognise why a Deal should represent a specific opportunity.

## 2. HubSpot as a relationship-management workspace

HubSpot CRM is a platform for organising information about people, organisations and business opportunities, recording interactions and coordinating follow-up.

The exact menus, features and limits available can depend on the account''s subscription, permissions and interface version. This lesson focuses on core CRM concepts rather than a particular screen layout.

## 3. The main record types

### Contacts

A **Contact** represents an individual person with whom an organisation may communicate.

Examples:
- A school principal.
- An ICT coordinator.
- A business owner.
- A person who has requested information about a service.

A Contact record may contain information such as name, email, phone, role and record owner, where those details are available and appropriate to collect.

### Companies

A **Company** represents an organisation.

Examples:
- A school.
- A retail business.
- A non-profit organisation.
- A potential strategic partner.

A company record helps the team keep organisation-level information together rather than scattering it across individual contact records.

### Deals

A **Deal** represents a specific potential sale or engagement being pursued.

Examples:
- Website redesign proposal for Green Valley School.
- Market research engagement for Sunrise Traders.
- Lead-generation campaign for a prospective client.

A prospect is not automatically a Deal. Create a Deal when there is a defined potential engagement that the team intends to manage through the sales process, following the organisation''s agreed criteria.

## 4. How the records relate

Consider this fictional example:

- **Company:** Green Valley School
- **Contact:** Mary Wanjiku, Deputy Principal
- **Contact:** Peter Otieno, ICT Coordinator
- **Deal:** Green Valley School — Website and SEO Proposal
- **Activity:** Discovery call with Peter Otieno

The Contacts are associated with the Company. The Deal is associated with the relevant Company and, where appropriate, the relevant Contact. The activity is associated with the records it concerns.

These relationships help an authorised colleague understand not just isolated names, but the context of the opportunity.

## 5. Properties: the information fields

A **property** is a field that stores information about a CRM record.

Examples include:
- Contact first name.
- Contact email.
- Company name.
- Deal amount.
- Deal stage.
- Record owner.
- Lifecycle stage.

A property gives information a consistent place. Structured fields are especially useful when the team needs to filter, sort, compare or report on information.

### Standard and custom properties

- **Standard properties** are provided by HubSpot.
- **Custom properties** are created to support an organisation''s particular workflow.

Potential GeekHub examples include:
- Prospect Type.
- Qualification Status.
- Research Confidence.
- Research Source.
- Research Date.
- Service Interest.
- Data Review Status.

These are examples for learning and design discussion. Do not create or change properties in a shared live portal without approval. First check whether an equivalent property already exists and agree its definition, record type, field type and allowed values.

### Structured fields and notes

Use structured properties for information that needs consistent filtering or reporting. Use notes for relevant context that does not fit a defined field. Do not put everything into one free-text field.

## 6. Activities: the interaction history

An **activity** records an interaction or task connected to a relationship.

Examples:
- A call.
- An email.
- A meeting.
- A note.
- A follow-up task.

A useful activity record should make it possible to understand:

1. When the interaction occurred.
2. Who was involved.
3. Which channel was used.
4. Why the interaction happened.
5. What was discussed or attempted.
6. What the outcome was.
7. What should happen next and who owns it.

Avoid vague notes such as “Talked to client.” Prefer a factual summary, for example: “Called the ICT coordinator to ask whether the school is reviewing its website. Coordinator requested a short service overview by email. Send overview by Thursday; owner: assigned sales representative.”

Do not record unnecessary sensitive information.

## 7. Associations: connecting the records

An **association** links records that are related.

Examples:
- A Contact is associated with the Company where the person works.
- A Deal is associated with the Company receiving the proposal.
- A Deal may be associated with the Contact involved in the decision.
- An activity is associated with the relevant Contact, Company or Deal.

Associations help preserve context. An incorrect association can make the history misleading, so verify the relationship before saving.

## 8. A simple record journey

Imagine GeekHub is researching a fictional business called Sunrise Traders.

1. Search HubSpot to see whether the Company already exists.
2. If it does not exist and creation is authorised, create the Company record with supported details.
3. Research its public-facing services and record the source and date.
4. Add a Contact only when an appropriate individual and relevant details are verified.
5. Associate the Contact with the correct Company.
6. Record a meaningful interaction as an activity.
7. If a specific potential engagement emerges, create a Deal according to the agreed process.
8. Associate the Deal with the relevant Company and Contact.
9. Record the next action and owner.

## 9. Guided activity: identify the right record

For each item, decide whether it describes a Contact, Company, Deal, property, activity or association.

| Example | Correct concept |
|---|---|
| Mary Wanjiku, Deputy Principal | Contact |
| Green Valley School | Company |
| Website and SEO proposal for Green Valley School | Deal |
| Research Date | Property |
| Discovery call with the ICT coordinator | Activity |
| Linking Mary to Green Valley School | Association |

Now invent one fictional organisation and describe the records you would expect to connect if it became a real opportunity.

## 10. Knowledge check

1. What does a Contact represent?
2. What does a Company represent?
3. Why is a Deal different from a prospect?
4. What is a property?
5. What is the purpose of an activity?
6. What does an association do?

## 11. Lesson summary

- Contacts represent people; Companies represent organisations; Deals represent specific potential sales or engagements.
- Properties store structured information about records.
- Activities preserve interaction and task history.
- Associations connect related records.
- Good records should make ownership, context and next actions understandable.

**Key principle:** A CRM becomes useful when its records are connected and kept meaningful.

## Continue learning

- [Revise with flashcards](../flashcards.md#lesson-2-understanding-hubspot)
- [Try the practice questions](../practice-questions.md#lesson-2-understanding-hubspot)
- [Complete Assignment 2](../assignments.md#assignment-2-build-and-manage-a-prospect-database)
- [Facilitator guide](../../../facilitator-guides/lesson-02-understanding-hubspot.md)
',
      ARRAY['Explain the purpose of the main HubSpot CRM records.', 'Distinguish Contacts, Companies and Deals.', 'Explain properties, activities and associations.', 'Describe how records connect to tell the story of a relationship.', 'Recognise why a Deal should represent a specific opportunity.']::text[],
      45,
      2,
      true
    ),
    (
      v_module_id,
      'Managing a Sales Pipeline',
      'Module: Managing Opportunities | Level: Beginner | Suggested study time: 45–55 minutes.',
      '# Lesson 3: Managing a Sales Pipeline

**Module:** Managing Opportunities  
**Level:** Beginner  
**Suggested study time:** 45–55 minutes  
**Related live session:** 90 minutes

## 1. What you will learn

By the end of this lesson, you should be able to:

- Explain what a sales pipeline helps a team manage.
- Distinguish the GeekHub prospect workflow from a HubSpot Deal pipeline.
- Apply evidence-based qualification.
- Record outreach, activities and follow-ups.
- Explain ownership and next-action discipline.
- Identify common signs of an unhealthy pipeline.

## 2. What is a sales pipeline?

A sales pipeline is a structured view of opportunities as they move through defined stages towards a decision or outcome.

It helps a team answer:
- What opportunities are being pursued?
- What stage is each opportunity at?
- What evidence supports its current stage?
- Who is responsible?
- What action is due next?
- Which opportunities are delayed or at risk?

A pipeline is not simply a list of names. It should represent meaningful work and clear decisions.

## 3. One workflow, two levels

GeekHub uses this prospect workflow:

**Prospect Database → Research → Qualification → Outreach → Results & Follow-up**

A HubSpot Deal pipeline, however, tracks specific potential sales or engagements through the organisation''s agreed Deal stages.

These concepts are related but not identical:

- The **prospect workflow** organises how the team discovers and engages potential clients.
- The **Deal pipeline** organises defined opportunities that the team has decided to manage as potential sales or engagements.

Do not create a Deal for every name discovered. A prospect may remain in research or qualification without becoming a Deal.

## 4. Moving through the GeekHub workflow

### Prospect Database

Record the organisation or person using the appropriate record type. Search first to avoid duplicates.

### Research

Collect relevant, supportable information. Record source, date and researcher where appropriate. Identify potential needs as hypotheses until confirmed.

### Qualification

Assess whether the prospect is worth pursuing. Consider:

- **Fit:** Does the prospect match the service or customer profile?
- **Need:** Is there a relevant problem or requirement?
- **Value:** Could the proposed service create meaningful value?
- **Access:** Can the team reach an appropriate contact or decision-maker?
- **Timing:** Is there a plausible timeframe?
- **Evidence:** What facts support the assessment?

Use the team''s agreed labels: **Strong, Moderate, Weak or Unknown**. Explain the evidence behind the label. Unknown is a valid result when information is missing.

### Outreach

Make a relevant, respectful approach. Record the date, channel, person contacted, purpose, factual outcome and any agreed next step. Respect opt-outs.

### Results & Follow-up

Record the outcome and decide what should happen next. An active opportunity needs an owner and a specific action, not just a vague reminder to “follow up.”

## 5. Deal stages and evidence

Organisations configure Deal stages differently. The following are illustrative training stages, not instructions to change GeekHub''s live HubSpot pipeline:

1. **Discovery / Needs assessment:** a specific potential engagement is being understood.
2. **Qualified opportunity:** the opportunity meets agreed criteria and has supporting evidence.
3. **Proposal / Scope:** a defined offer or scope has been shared.
4. **Decision / Negotiation:** the prospect is considering the offer or discussing terms.
5. **Closed won:** the defined engagement has been accepted or completed according to the organisation''s criteria.
6. **Closed lost:** the opportunity will not proceed, and the reason is recorded where known.

A stage should change because something meaningful happened, not because a team member hopes the opportunity will progress.

## 6. Activities turn conversations into continuity

A useful activity record includes:
- Date and channel.
- Person involved.
- Purpose of the interaction.
- Factual summary.
- Outcome.
- Next action.
- Owner and due date.

**Weak note:** “Spoke to school.”

**Stronger note:** “Called the school administrator to ask who handles website decisions. Administrator advised that the ICT coordinator handles technical enquiries and requested an email introduction. Send introduction by Wednesday; owner: assigned representative.”

The stronger note allows another authorised team member to continue the work.

## 7. Ownership and follow-up

Ownership means someone is accountable for moving the work forward.

A useful next action is:
- Specific.
- Relevant to the opportunity.
- Assigned to a person.
- Given a realistic due date where appropriate.

Examples:
- Confirm the decision-maker.
- Send the requested service overview.
- Arrange a discovery meeting.
- Verify whether the proposal was received.
- Record the prospect''s decision.

Do not contact people repeatedly without regard to their preferences. Follow the approved communication process and respect requests to stop.

## 8. Is the pipeline healthy?

A pipeline review can examine:

- Number of prospects at each workflow stage.
- Number of defined Deals at each Deal stage.
- Conversion between stages.
- Time spent in a stage.
- Overdue next actions.
- Opportunities with no owner.
- Open Deal value, where the data is reliable.
- Reasons for delays or losses.

Be careful with interpretation. Prospect counts and Deal counts are different measures. Open Deal value is not guaranteed revenue. A high number of records does not necessarily mean strong performance if the records are incomplete or inactive.

## 9. Guided activity

A fictional business asks GeekHub for information about SEO services. A representative sends an overview. The business replies that it is interested but needs approval from its manager.

Answer:

1. What should be recorded about the reply?
2. What is the next action?
3. Who should own that action?
4. What information is still unknown?
5. Should the opportunity be marked Closed won? Why not?
6. What evidence would justify moving it to a later Deal stage?

## 10. Knowledge check

1. What is the difference between the GeekHub prospect workflow and a Deal pipeline?
2. Why is a prospect not automatically a Deal?
3. Name four factors that can support qualification.
4. What evidence should support a stage change?
5. What makes a next action useful?
6. Why should prospect counts and Deal counts be reported separately?

## 11. Lesson summary

- A pipeline makes opportunities, stages and responsibilities visible.
- GeekHub''s prospect workflow and HubSpot Deal pipeline serve related but different purposes.
- Qualification should be evidence-based.
- Deal stages should reflect actual progress.
- Activities preserve context and next actions.
- Every active opportunity needs an owner and a clear next step.

**Key principle:** A healthy pipeline is built on evidence, ownership and timely action—not optimistic stage changes.

## Continue learning

- [Revise with flashcards](../flashcards.md#lesson-3-managing-a-sales-pipeline)
- [Try the practice questions](../practice-questions.md#lesson-3-managing-a-sales-pipeline)
- [Complete Assignment 3](../assignments.md#assignment-3-pipeline-management-and-reporting)
- [Facilitator guide](../../../facilitator-guides/lesson-03-managing-a-sales-pipeline.md)
',
      ARRAY['Explain what a sales pipeline helps a team manage.', 'Distinguish the GeekHub prospect workflow from a HubSpot Deal pipeline.', 'Apply evidence-based qualification.', 'Record outreach, activities and follow-ups.', 'Explain ownership and next-action discipline.', 'Identify common signs of an unhealthy pipeline.']::text[],
      50,
      3,
      true
    ),
    (
      v_module_id,
      'CRM Data Management',
      'Module: Reliable CRM Data | Level: Beginner | Suggested study time: 45–55 minutes.',
      '# Lesson 4: CRM Data Management

**Module:** Reliable CRM Data  
**Level:** Beginner  
**Suggested study time:** 45–55 minutes  
**Related live session:** 90 minutes

## 1. What you will learn

By the end of this lesson, you should be able to:

- Explain the characteristics of useful CRM data.
- Enter information accurately and consistently.
- Recognise possible duplicates and describe a safe review process.
- Explain standard and custom properties.
- Identify incorrect associations and unsupported values.
- Apply basic privacy and data-maintenance practices.

## 2. Why data quality matters

A CRM is only as useful as the information people put into it. Inaccurate, duplicated, incomplete or inconsistent information can lead to repeated outreach, missed follow-ups, unreliable reports, wasted time and loss of trust.

Data quality means information is fit for its intended use.

Useful CRM data should be:

- **Accurate:** supported by what is known.
- **Complete enough:** contains the information needed for the next task.
- **Consistent:** uses agreed names, formats and category values.
- **Current:** reviewed when circumstances change.
- **Unique where appropriate:** avoids multiple records for the same entity.
- **Traceable:** records source and date where relevant.
- **Relevant and lawfully handled:** collected and used for an appropriate business purpose.

Never turn an assumption into a fact. Use a value such as Unknown or Not yet verified when appropriate.

## 3. A reliable data-entry routine

1. Search before creating a record.
2. Confirm whether the person or organisation already exists.
3. Enter only relevant information that is supported.
4. Use agreed spelling, capitalisation, date formats and category values.
5. Record the source and research date where information comes from research.
6. Separate verified facts from assumptions.
7. Assign an owner and specific next action when follow-up is required.
8. Review the record before saving.

### Consistency example

| Field | Consistent approach | Avoid |
|---|---|---|
| Company name | Green Valley School | Green valley / G.V.S. / Green Valley used interchangeably |
| Research date | YYYY-MM-DD | Ambiguous date formats |
| Qualification | Strong / Moderate / Weak / Unknown | Hot / Maybe / Good used interchangeably |
| Source | Official school website, checked on a stated date | “Internet” |
| Next action | Confirm website needs with ICT coordinator by a stated date | “Follow up” |

Missing information should become a research task, not an invented value.

## 4. Duplicate records

A duplicate is a second record representing the same person or organisation.

Warning signs include:
- The same email address or phone number.
- The same organisation and website/domain.
- Similar names with matching location and role.
- Abbreviations or spelling variations.
- A person entered under slightly different names.

### Safe duplicate review

1. Search using available identifiers such as email, phone, name and domain.
2. Compare identifying details and record history.
3. Determine whether the records truly represent the same entity.
4. If uncertain, flag the records for review.
5. Follow the approved permissions and process before merging.
6. Check associations and important information after any approved merge.
7. Record the decision according to team procedure.

Two organisations with similar names, two people with the same name or two branches of one organisation are not automatically duplicates. Never merge or delete records based on a hunch.

## 5. Standard and custom properties

A property is a field that stores information about a CRM record.

- **Standard properties** are supplied by HubSpot.
- **Custom properties** are created to support a specific organisational workflow.

Potential GeekHub custom-property examples:

| Property | Purpose |
|---|---|
| Prospect Type | Distinguish business-growth clients, research clients, partners and campaign prospects |
| Qualification Status | Record Strong, Moderate, Weak or Unknown |
| Research Confidence | Indicate confidence in findings |
| Research Source | Make evidence traceable |
| Research Date | Show when information was checked |
| Service Interest | Record relevant GeekHub service interests |
| Data Review Status | Track whether a record needs review |

These are design examples, not permission to change a live portal. Before creating a property, check for an existing equivalent, agree the definition, record type, field type, allowed values, owner and intended use.

### Choosing a field type

- **Single-line text:** short labels.
- **Multi-line text:** contextual notes.
- **Dropdown:** one value from an agreed list.
- **Multiple checkboxes:** several valid selections.
- **Date:** research or review date.
- **Number:** counts or numeric measures.
- **Checkbox:** a simple yes/no condition.

Use structured properties for information that needs filtering, reporting or comparison. Do not use free-text notes as a substitute for every structured field.

## 6. Associations and record review

Associations connect related records.

For example:
- A Contact may be associated with the Company where the person works.
- A Deal may be associated with the relevant Company and Contact.
- Activities may be associated with the records they concern.

Before saving or completing a review, ask:
- Is this the correct record type?
- Is the information supported?
- Is the record associated with the correct organisation?
- Does a Deal represent a specific potential engagement?
- Is the owner correct?
- Is the next action clear?
- Have unnecessary sensitive details been excluded?

## 7. Privacy, access and maintenance

Responsible CRM data handling includes:

- Collect only information needed for a legitimate business purpose.
- Use approved systems and access permissions.
- Do not share passwords or expose personal data in public screenshots.
- Avoid unnecessary sensitive details in notes.
- Respect opt-outs and communication preferences.
- Correct inaccurate information through the approved process.
- Do not export or share CRM data outside approved channels.
- Review stale records and unnecessary tasks.
- Escalate suspected unauthorised access or accidental disclosure.

A clean CRM is not a reason to retain information indefinitely. Follow applicable law, client instructions and GeekHub data-handling procedures.

## 8. Guided activity: spot the data-quality issues

Review this fictional dataset:

| Record | Information | Possible issue |
|---|---|---|
| A | Green Valley School, greenvalley.example, Kitale | Research date missing |
| B | Green Valley Sch., greenvalley.example, Kitale | Possible duplicate of A |
| C | Mary Wanjiku, mary@example.test | Company association missing |
| D | Peter Otieno, peter@example.test | Role not recorded |
| E | Sunrise Traders, qualification “Hot” | Unapproved category |
| F | Bright Future Academy, qualification “Strong”, no source | Unsupported assessment |

Tasks:
1. Identify the possible duplicate and state what evidence is needed before a merge.
2. Identify missing or inconsistent information.
3. Explain why F''s Strong qualification needs review.
4. Recommend how E''s qualification should be handled.
5. Identify which associations need verification.
6. Suggest a next action for two records.

**Discussion:** A and B may be duplicates because the domain and location match, but the organisation identity and record history must be checked. F should not be labelled Strong without supporting evidence. E should be reassessed using the agreed qualification criteria, not automatically translated from Hot.

## 9. Knowledge check

1. Name four characteristics of useful CRM data.
2. Why should users search before creating records?
3. Are similar company names automatically duplicates?
4. What should happen when a key fact cannot be verified?
5. What is the difference between standard and custom properties?
6. When is a dropdown better than free text?
7. Why must record associations be checked?
8. Name two practices that protect CRM data.

## 10. Lesson summary

- Good CRM data is accurate, consistent, current, traceable and appropriate.
- Search before creating.
- Never invent missing facts.
- Review duplicates carefully and follow approval processes.
- Design properties with clear definitions.
- Verify associations and protect information.

**Key principle:** Reliable results begin with reliable records.

## Continue learning

- [Revise with flashcards](../flashcards.md#lesson-4-crm-data-management)
- [Try the practice questions](../practice-questions.md#lesson-4-crm-data-management)
- [Complete Assignment 4](../assignments.md#assignment-4-crm-data-quality-audit)
- [Facilitator guide](../../../facilitator-guides/lesson-04-crm-data-management.md)
',
      ARRAY['Explain the characteristics of useful CRM data.', 'Enter information accurately and consistently.', 'Recognise possible duplicates and describe a safe review process.', 'Explain standard and custom properties.', 'Identify incorrect associations and unsupported values.', 'Apply basic privacy and data-maintenance practices.']::text[],
      50,
      4,
      true
    ),
    (
      v_module_id,
      'Reporting and Accountability',
      'Module: Insight and Accountability | Level: Beginner | Suggested study time: 45–60 minutes.',
      '# Lesson 5: Reporting and Accountability

**Module:** Insight and Accountability  
**Level:** Beginner  
**Suggested study time:** 45–60 minutes  
**Related live session:** 90 minutes

## 1. What you will learn

By the end of this lesson, you should be able to:

- Explain why organisations use CRM reports.
- Distinguish an activity measure from an outcome measure.
- Calculate simple counts and conversion rates.
- Interpret pipeline and follow-up information.
- Identify risks, opportunities and data limitations.
- Recommend practical actions and communicate results honestly.

## 2. What is CRM reporting?

CRM reporting turns recorded information into a view of activity, progress and outcomes. It helps a team understand what has happened, what is happening now and where attention is needed.

A report is useful when it answers a business question. It should not exist merely to display numbers.

Examples of useful questions:
- How many prospects were researched this week?
- How many prospects were qualified?
- How many prospects were contacted?
- How many specific opportunities are active?
- Which follow-ups are overdue?
- Which service interests are appearing most often?
- What is preventing opportunities from progressing?

## 3. Activity measures and outcome measures

An **activity measure** describes work performed.

Examples:
- Calls attempted.
- Emails sent.
- Prospects researched.
- Meetings held.
- Follow-up tasks completed.

An **outcome measure** describes a result.

Examples:
- Qualified prospects.
- Meetings booked.
- Proposals requested.
- Deals won.
- Paying customers acquired.
- Revenue received.

Activity can contribute to outcomes, but it is not the same as an outcome. Sending 100 emails does not mean 100 prospects were converted.

## 4. Key metrics and simple calculations

### Counts

A count tells how many records meet a defined condition.

Example: 20 prospects were contacted during the reporting period.

Always state the period and what qualifies as “contacted.”

### Conversion rate

A conversion rate measures the proportion of a defined group that reached a defined outcome.

`Conversion Rate = (Number who converted ÷ Number in the defined starting group) × 100`

Example: 8 of 40 contacted prospects became qualified opportunities.

`(8 ÷ 40) × 100 = 20%`

The denominator matters. State exactly which group is being measured and over what period.

### Overdue follow-ups

Count active follow-up tasks whose due dates have passed and that have not been completed or appropriately rescheduled.

A large overdue count may indicate workload pressure, unclear ownership, poor planning or weak follow-through. Investigate the cause rather than assuming every overdue task is a failure by an individual.

### Pipeline stage counts

Count Deals at each defined stage. Do not mix these with the total number of prospects in the broader GeekHub workflow.

### Open Deal value

The sum of values assigned to open Deals can help describe the current pipeline, but it is not guaranteed revenue. It depends on accurate values, stage definitions and reliable records.

## 5. Reporting needs clear definitions

Before building a report, define:

1. **Question:** What decision should this report support?
2. **Population:** Which records are included?
3. **Period:** What dates does the report cover?
4. **Metric:** What exactly is counted or calculated?
5. **Source:** Which CRM fields or records provide the data?
6. **Owner:** Who prepares and reviews the report?
7. **Action:** What should happen if the result is above or below expectation?

If two people use different definitions of “qualified,” their reports may not be comparable.

## 6. Segmentation: making reports more useful

Segmentation means grouping records by a meaningful characteristic.

Possible GeekHub segments include:
- Service interest: lead generation, market research, virtual assistance, sales support, SEO/web optimisation or social media management.
- Prospect type.
- Qualification status.
- Research source.
- Assigned owner.
- Current workflow stage.
- Location, where appropriately collected and relevant.

Segmentation helps identify patterns, but small samples and incomplete data can be misleading. Avoid drawing strong conclusions from a handful of records.

## 7. Reading a simple pipeline report

Consider this fictional weekly summary:

| Measure | Result |
|---|---:|
| New prospects identified | 30 |
| Prospects researched | 24 |
| Prospects qualified | 12 |
| Prospects contacted | 10 |
| Discovery meetings booked | 3 |
| Open Deals | 4 |
| Overdue follow-up tasks | 5 |
| Closed-won Deals | 1 |

Questions to ask:
- Why were 6 new prospects not yet researched?
- Are the 12 qualified prospects supported by evidence?
- Why were only 10 prospects contacted?
- Are the 5 overdue tasks assigned to owners?
- What can be learned from the one closed-won Deal?
- Is the report comparing the same cohort of prospects, or simply totals from different groups?

Do not calculate a conversion rate from unrelated totals. For a valid rate, the numerator must be a subset of the defined denominator or the cohort must otherwise be clearly specified.

## 8. From reporting to accountability

A useful report should lead to action.

For each important finding, identify:
- What the data shows.
- Why it matters.
- What may explain it.
- What additional evidence is needed.
- What action should be taken.
- Who owns the action.
- When it should be reviewed.

Example:

**Finding:** Five follow-up tasks are overdue.

**Possible explanation:** Two representatives have overlapping workloads, and three tasks have no clear next step.

**Action:** Review the five tasks, confirm whether each is still appropriate, assign an owner and set realistic due dates.

**Accountability:** The team supervisor reviews the task list at the next weekly pipeline meeting.

This is more useful than simply reporting “five overdue.”

## 9. Report honestly and protect data

Good reporting:
- Uses consistent definitions.
- Shows the reporting period.
- Distinguishes activity from outcomes.
- Does not double-count records.
- Identifies missing or unreliable data.
- Avoids presenting pipeline value as guaranteed revenue.
- Does not hide unfavourable results.
- Shares only information that the audience is authorised to see.

A report should not be used to shame people or reward meaningless activity. It should help the team understand performance, remove obstacles and improve decisions.

## 10. Guided activity

Using the fictional weekly summary in Section 7:

1. Identify two positive signals.
2. Identify two possible risks.
3. State one limitation of the information.
4. Recommend three actions.
5. Assign an owner and review date to each action.
6. Explain why the figures do not automatically prove the team''s conversion performance.

## 11. Knowledge check

1. What is the difference between an activity measure and an outcome measure?
2. What is a conversion rate?
3. Why must the denominator be defined?
4. Why should prospect counts and Deal counts be reported separately?
5. What does an overdue follow-up count tell a manager?
6. Why is open Deal value not guaranteed revenue?
7. What should a report recommendation include?
8. Why should data limitations be disclosed?

## 12. Lesson summary

- Reports should answer business questions and support decisions.
- Activity measures and outcome measures are different.
- Conversion rates require clearly defined populations and periods.
- Pipeline, prospect and Deal counts must not be confused.
- Reports should identify risks, opportunities, limitations and next actions.
- Accountability requires a clear owner and review date.

**Key principle:** Reporting is not the end of the process. It is how evidence becomes better action.

## Continue learning

- [Revise with flashcards](../flashcards.md#lesson-5-reporting-and-accountability)
- [Try the practice questions](../practice-questions.md#lesson-5-reporting-and-accountability)
- [Complete Assignment 5](../assignments.md#assignment-5-reporting-and-accountability)
- [Facilitator guide](../../../facilitator-guides/lesson-05-reporting-and-accountability.md) — to be added
',
      ARRAY['Explain why organisations use CRM reports.', 'Distinguish an activity measure from an outcome measure.', 'Calculate simple counts and conversion rates.', 'Interpret pipeline and follow-up information.', 'Identify risks, opportunities and data limitations.', 'Recommend practical actions and communicate results honestly.']::text[],
      53,
      5,
      true
    ),
    (
      v_module_id,
      'Professional CRM Practice, Client Delivery and Portfolio Capstone',
      'Module: Professional Practice and Applied CRM | Level: Beginner to early intermediate | Suggested study time: 2–3 hours, excluding the capstone build.',
      '# Lesson 6: Professional CRM Practice, Client Delivery and Portfolio Capstone

**Module:** Professional Practice and Applied CRM  
**Level:** Beginner to early intermediate  
**Suggested study time:** 2–3 hours, excluding the capstone build  
**Related live session:** 120 minutes plus project review  
**Prerequisites:** Lessons 1–5 and Assignments 1–5

## 1. What you will learn

By the end of this lesson, you should be able to:

- Translate a client''s business need into a clear CRM task and agreed scope.
- Build a small, coherent CRM workspace or documented CRM prototype for a fictional client.
- Demonstrate reliable contact, company, deal, activity, pipeline and reporting practices.
- Protect client information and work within authorised access.
- Communicate progress, blockers, risks and decisions professionally in a remote setting.
- Deliver a handover that another person can understand and maintain.
- Turn your work into an honest portfolio case study and explain your decisions to a prospective client or employer.

This lesson moves from knowing CRM concepts to demonstrating professional delivery. A learner is not job-ready merely because they can name HubSpot objects or complete a quiz. They must show that they can use the concepts to solve a defined business problem, communicate clearly and deliver dependable work.

## 2. The professional CRM operator''s role

A CRM assistant or junior CRM operator may be asked to:

- Clean and organise contact or company records.
- Research and enter prospect information from approved sources.
- Apply agreed qualification labels.
- Maintain deal stages and activity histories.
- Create follow-up tasks and monitor overdue work.
- Prepare routine pipeline or activity reports.
- Identify data-quality issues and escalate decisions they are not authorised to make.
- Document processes and support a client handover.

The role is not simply data entry. It requires judgement, accuracy, discretion, consistency and communication.

### Work within your authority

Before changing a client''s CRM, establish what you are allowed to do.

| Usually suitable for an authorised junior operator | Requires approval or specific authority |
|---|---|
| Enter approved information and log activities | Delete or merge records |
| Update fields according to documented rules | Change pipeline stages or definitions outside agreed rules |
| Prepare draft reports | Send bulk campaigns or customer communications |
| Flag suspected duplicates and data issues | Export, share or transfer customer data |
| Create assigned tasks | Change user permissions, integrations or billing |
| Document completed work | Make commitments, pricing decisions or promises on behalf of the client |

When uncertain, pause, preserve the record and ask the designated supervisor. Never treat access to a system as permission to perform every available action.

## 3. Start with a client brief, not with the software

A professional assignment begins with the business problem. Do not start building fields, pipelines or dashboards before understanding what the client needs.

A useful brief answers:

1. **Business context:** What does the organisation do?
2. **Problem:** What is currently difficult, slow, inconsistent or invisible?
3. **Users:** Who will use the CRM and what responsibilities do they have?
4. **Records:** Which Contacts, Companies, Deals or other records are in scope?
5. **Workflow:** What process should the CRM support?
6. **Definitions:** What do stages, labels and key fields mean?
7. **Outputs:** What must be delivered: cleaned records, workflow, tasks, report, documentation or training?
8. **Constraints:** What access, privacy, time, budget or system limitations apply?
9. **Acceptance criteria:** How will the client decide the work is complete?
10. **Approver:** Who can answer questions and approve changes?

### Example client brief

**Client:** Northstar Learning Centre (fictional)  
**Problem:** Enquiries arrive through a website form, email and telephone. Staff cannot reliably see who owns each enquiry or when to follow up.  
**Users:** One admissions coordinator and one supervisor.  
**Scope:** Design a simple enquiry-tracking workflow using fictional training records.  
**Required outputs:** Contact and Company structure, enquiry stages, activity logging convention, follow-up task process, a basic weekly report and a short handover guide.  
**Out of scope:** Live website integration, bulk messaging, payment processing and migration of real student records.  
**Acceptance criteria:** A reviewer can trace five sample enquiries from receipt to current status, identify an owner and next action, and interpret the weekly summary without guessing.

Notice that this brief defines the problem and boundaries before choosing a technical solution.

## 4. Scope, assumptions and acceptance criteria

A scope statement protects both the client and the freelancer. It explains what will be done, what will not be done, what is assumed and what evidence will demonstrate completion.

A simple scope table:

| Item | Example |
|---|---|
| In scope | Configure a sample pipeline and enter 20 approved fictional records |
| Out of scope | Integrations, automation and live data migration |
| Assumption | The client will provide agreed stage definitions |
| Dependency | A supervisor will review the proposed workflow |
| Deliverable | Configured training workspace or annotated prototype, report and handover |
| Acceptance test | Five sample records can be traced and all active records have an owner and next action |
| Change process | New requests are recorded, estimated and approved before work begins |

Do not silently expand the assignment. If the client requests additional work, explain the impact on time, cost, access or quality and obtain agreement before proceeding.

## 5. Build a reliable CRM workflow

For the capstone, use the GeekHub workflow as the prospect-management process:

**Prospect Database → Research → Qualification → Outreach → Results & Follow-up**

Keep it distinct from a Deal pipeline. The prospect workflow describes the broader journey from discovery to follow-up. A Deal pipeline tracks a specific potential sale or engagement after one has been defined.

A sound implementation should demonstrate:

- Correct record types: Contact for a person, Company for an organisation and Deal for a specific potential engagement.
- Clear ownership for active work.
- Consistent property definitions and allowed values.
- Evidence, source and research date for researched facts.
- Activity notes that describe what happened without exaggeration.
- A specific next action and due date where appropriate.
- Associations that connect related records.
- Stage changes supported by evidence.
- No unnecessary duplicate records.
- No invented facts to fill missing fields.

### A useful activity note

**Weak:** “Spoke to client. Interested.”

**Better:** “12 Dec 2026 — Telephone call with the fictional operations manager. They requested an overview of lead-generation support and asked for a short capability summary. No budget or start date confirmed. Next action: prepare and send the approved overview by 15 Dec. Owner: CRM assistant.”

The better note separates confirmed information from unknowns and gives the next operator enough context to continue.

## 6. Quality assurance before delivery

A professional operator checks work before presenting it. Use a repeatable quality review.

### Record-level checks

- Required fields are present or explicitly marked unknown.
- Names and values follow agreed formatting rules.
- Sources and dates are recorded for researched information.
- Qualification labels have evidence.
- Contacts and Companies are correctly associated.
- Deals represent real, defined potential engagements in the scenario.
- Activity notes are factual and understandable.
- Active work has an owner and next action.
- Suspected duplicates are flagged rather than merged without authority.

### Workflow-level checks

- Every stage has a clear meaning.
- Records are placed in stages according to evidence.
- Stage changes are traceable.
- No record is left active without a meaningful next step unless the reason is documented.
- Prospect counts and Deal counts are not combined incorrectly.

### Report-level checks

- The reporting period and population are stated.
- Metric definitions are clear.
- Numerator and denominator belong to a defined cohort when calculating conversion.
- Missing or unreliable data is disclosed.
- Findings lead to realistic actions, owners and review dates.
- Confidential details are shared only with authorised recipients.

A useful rule is: **check the record, check the process, check the report, then check the handover.**

## 7. Remote client communication and work habits

Remote work depends on written clarity because the client and operator may not be online at the same time.

### Confirm the task

At the start of an assignment, send a concise confirmation covering:

- Your understanding of the requested outcome.
- Deliverables and boundaries.
- Due date and any milestones.
- Access or information required.
- Questions that need client decisions.
- How progress and completion will be reported.

### Send progress updates

A useful update is brief, factual and action-oriented:

**Completed:** Reviewed the approved sample records and identified four possible duplicates.  
**In progress:** Checking the agreed identifiers and preparing the pipeline configuration.  
**Blocked:** The client has not yet confirmed the definition of “Qualified”.  
**Needed:** Supervisor confirmation of the qualification rule.  
**Next update:** 15 Dec, 3:00 PM EAT.

Do not hide a blocker until the deadline. Raise it early, explain its effect and state what decision or information is needed.

### Manage deadlines and changes

- Break larger tasks into milestones.
- Keep a personal task list with owners and due dates.
- Confirm receipt of important instructions.
- Raise deadline risks early.
- Do not mark work complete before checking it.
- Record scope changes and approvals.
- If you make an error, disclose it promptly, explain the impact and propose a correction.

### Professional communication principles

Be respectful, specific, timely and calm. Avoid vague updates such as “working on it” when you can state what has been completed and what remains. Do not promise outcomes outside your control. Keep client communication in approved channels and preserve an appropriate record of decisions.

## 8. Confidentiality, privacy and responsible access

CRM systems often contain personal and commercially sensitive information. Treat access as a responsibility.

- Use only accounts, workspaces and records you are authorised to access.
- Use fictional or approved training data for exercises and portfolio demonstrations.
- Do not copy client records into personal spreadsheets, repositories, screenshots or public portfolios.
- Do not share passwords, access tokens or authentication codes.
- Use approved password and access-management procedures.
- Do not export or download data unless the client has authorised it and the method is approved.
- Avoid exposing personal details in screenshots, screen recordings or reports.
- Follow the client''s retention, deletion, incident-reporting and confidentiality instructions.
- Report suspected unauthorised access or disclosure immediately through the agreed channel.

For portfolio evidence, recreate the workflow with fictional data. A screenshot with names blurred may still reveal private information through notes, email addresses, record IDs or browser tabs. The safest portfolio sample is a clean demonstration workspace containing no client data.

## 9. Client handover and documentation

A task is not professionally complete merely because the CRM screen looks correct. The client must be able to understand what changed and what to do next.

A handover pack should include:

1. **Purpose and scope:** What problem the work addressed and what was included.
2. **Work completed:** Records, fields, workflow, reports or documentation created.
3. **Configuration notes:** Stage definitions, property meanings, naming conventions and assumptions.
4. **Quality checks:** What was tested, what passed and what remains unresolved.
5. **Known limitations:** Missing information, dependencies and items outside scope.
6. **Outstanding actions:** Action, owner and due date.
7. **Usage guidance:** How the client should maintain records and follow the process.
8. **Access and security:** Confirmation that access was handled according to the client''s instructions; never include passwords or secrets.
9. **Approval:** The client''s acceptance or a list of revisions requested.

Write for the next person who must operate the system, not only for the person who built it.

## 10. Turn the project into portfolio evidence

A portfolio should prove what you can do without exposing confidential information or making claims you cannot support.

A strong CRM case study contains:

### A. Project context
Use a fictional client or a clearly authorised, anonymised scenario. Explain the business problem in two or three sentences.

### B. Your role
State exactly what you designed, configured, checked, documented or reported. Distinguish individual work from team contributions.

### C. Approach
Describe the workflow, record structure, qualification rules, data-quality checks and reporting definitions.

### D. Evidence
Include safe artefacts such as:
- A fictional sample data dictionary.
- A pipeline-stage definition sheet.
- A synthetic contact/company/deal relationship diagram.
- A before-and-after example using fictional records.
- A quality-audit issue log.
- A sample weekly report.
- A handover checklist or quick-start guide.

### E. Results
Report only results supported by evidence. In a simulated project, describe the demonstrated outcome rather than claiming real revenue, conversion improvement or client impact.

### F. Reflection
Explain what you learned, what you would improve and what additional information or approval a real client would need to provide.

### Example portfolio statement

“I designed a fictional enquiry-management workflow for a small education provider. The demonstration includes a structured Contact and Company model, evidence-based enquiry stages, ownership and follow-up rules, a sample weekly report and a handover guide. I tested five sample enquiries for traceability and next-action completeness. The project uses synthetic records and does not represent a live client implementation.”

This statement is specific, honest and verifiable.

## 11. Present and defend your work

A client or interviewer may ask why you designed the workflow in a particular way. Be ready to explain:

- What business problem were you solving?
- Why did you choose these record types?
- What is the difference between the prospect workflow and Deal pipeline?
- How did you define each stage?
- How did you prevent unsupported qualification?
- How did you handle possible duplicates?
- What quality checks did you perform?
- What does the report show, and what does it not show?
- What would require client approval?
- How would another operator maintain the system?
- What would you do if the client requested an out-of-scope change?

Defend decisions with the brief, evidence, agreed definitions and trade-offs. It is professional to say “I would need to confirm that with the client” when a decision depends on information you do not have.

## 12. Capstone project: deliver a client-ready CRM workflow

### Scenario

You have been engaged as a junior CRM assistant by **Northstar Learning Centre**, a fictional organisation that receives enquiries from prospective learners. Enquiries currently arrive through several channels. Staff struggle to see the enquiry history, ownership, current status and next follow-up.

Your task is to design and demonstrate a small CRM workflow that makes the process visible and manageable.

Use a designated training environment or a documented prototype. Do not create fictional records in a live client portal.

### Project requirements

**Part 1 — Discovery and scope**
1. Write a one-page client brief using the scenario.
2. Define the business problem, users, scope, exclusions, assumptions and acceptance criteria.
3. List at least five questions you would ask the client before configuring a live system.

**Part 2 — CRM design**
4. Define the Contact and Company information required.
5. Define at least six useful properties, including their object, purpose, field type and allowed values where relevant.
6. Define at least five enquiry stages with clear entry or exit criteria.
7. Explain when a specific enquiry should become a Deal and when it should remain a prospect or enquiry record.
8. Draw or describe the relationships between Contacts, Companies, Deals and activities.

**Part 3 — Build and populate**
9. Create at least 10 fictional enquiry records.
10. Include at least five fictional Companies and appropriate Contacts.
11. Create at least three specific potential Deals only where the scenario supports them.
12. Assign an owner and next action to each active record.
13. Record at least two meaningful activities for each of three sample enquiries.
14. Include at least two deliberate data-quality issues in a separate test set and document how you would handle them safely.

**Part 4 — Quality and reporting**
15. Complete a record-quality checklist.
16. Produce a weekly report showing enquiry counts by stage, overdue tasks, active Deals by stage and at least one clearly defined outcome measure if the data supports it.
17. Explain at least three limitations or assumptions.
18. Recommend at least four actions, each with an owner role and review date.

**Part 5 — Professional delivery**
19. Prepare a concise progress update for the fictional client.
20. Prepare a handover pack with configuration notes, quality checks, limitations and outstanding actions.
21. Create a portfolio case study using only synthetic data and evidence.
22. Deliver a five-minute project presentation and answer reviewer questions.

### Required deliverables

- Client brief and scope.
- CRM data model and property dictionary.
- Workflow and stage definitions.
- Synthetic sample records.
- Activity and follow-up examples.
- Data-quality issue log.
- Weekly report and action plan.
- Client progress update.
- Handover document.
- Portfolio case study.
- Five-minute presentation or recorded demonstration, if authorised.

## 13. Capstone assessment rubric

| Assessment area | Marks |
|---|---:|
| Client discovery, scope and acceptance criteria | 10 |
| CRM design, record types, properties and associations | 15 |
| Workflow and evidence-based stage decisions | 15 |
| Record quality, activities, ownership and follow-up | 15 |
| Reporting, interpretation and action plan | 10 |
| Privacy, access discipline and professional ethics | 10 |
| Client communication and handover quality | 10 |
| Portfolio case study and presentation/defence | 15 |
| **Total** | **100** |

### Performance standards

- **85–100 — Client-ready foundation:** Work is coherent, well-evidenced, safe and professionally presented. Only minor refinements are needed.
- **70–84 — Competent:** The workflow works and is understandable, with some gaps in documentation, quality or explanation.
- **50–69 — Developing:** Core concepts are present, but important parts require revision and reassessment.
- **Below 50 — Not yet demonstrated:** The learner needs guided practice and a revised submission.

A passing score alone does not authorise a learner to access a real client''s CRM. Client access, scope and supervision are separate decisions.

## 14. Practical labs

### Lab 1 — Convert a request into a scope

Write a one-page brief for the Northstar scenario. Include the problem, users, deliverables, exclusions, assumptions, acceptance tests and approver.

**Evidence:** Client brief and scope table.

### Lab 2 — Design before configuring

Create a property dictionary and stage-definition table. For every field, explain why it is needed and how users should populate it.

**Evidence:** Data dictionary and workflow specification.

### Lab 3 — Run a quality review

Inspect your synthetic records. Identify missing values, unsupported labels, inconsistent formatting, missing associations and records without next actions. Create an issue log and prioritise the fixes.

**Evidence:** Completed QA checklist and issue log.

### Lab 4 — Deliver and defend

Prepare a client update, handover document and portfolio case study. Present the project in five minutes and answer at least five reviewer questions.

**Evidence:** Update, handover, portfolio entry and presentation notes.

## 15. Knowledge check

1. Why should a CRM operator understand the client''s business problem before configuring the system?
2. Name four items that should appear in a clear scope statement.
3. Does access to a CRM automatically authorise a user to merge records or export data? Explain.
4. What is the difference between the GeekHub prospect workflow and a Deal pipeline?
5. What should an operator do when a qualification definition is unclear?
6. Name four checks to perform before handing over CRM work.
7. Why should a progress update identify blockers early?
8. What should a client handover contain?
9. What makes portfolio evidence safe to publish?
10. Why must a learner distinguish simulated outcomes from real client results?
11. What should happen when a client requests work outside the agreed scope?
12. Why is it acceptable to say that a decision requires client confirmation?

### Answers and explanations

1. The business problem determines the required workflow, records, fields, reports and acceptance criteria. Configuring first risks building the wrong solution.
2. Any four of: deliverables, exclusions, assumptions, dependencies, deadline/milestones, acceptance criteria, approver, change process.
3. No. Permissions and agreed scope determine authority. Sensitive actions require explicit authorisation and approved procedures.
4. The prospect workflow manages discovery and engagement across a broader process. A Deal pipeline tracks specific potential sales or engagements.
5. Pause the affected classification, record the uncertainty and ask the designated approver. Do not invent a definition.
6. Check record completeness, evidence, associations, stage decisions, ownership, next actions, report definitions, privacy and documentation.
7. Early escalation gives the client time to provide information or approve a change before the deadline is affected.
8. Scope, work completed, configuration notes, quality checks, limitations, outstanding actions, usage guidance and approval status. Never include secrets.
9. It uses synthetic or specifically authorised information, removes confidential details and makes no unsupported claims.
10. A simulation demonstrates process and skill but does not prove live commercial impact. Honest claims protect trust.
11. Record the request, explain the impact, estimate the change and obtain approval before proceeding.
12. Professional judgement includes recognising limits of authority and missing information. Escalation prevents unsupported or unsafe decisions.

## 16. Completion checklist

- [ ] I can translate a business request into a clear CRM brief and scope.
- [ ] I can define deliverables, exclusions and acceptance criteria.
- [ ] I can design a simple CRM workflow before configuring it.
- [ ] I can distinguish prospect management from Deal management.
- [ ] I can maintain accurate records, activities, associations and next actions.
- [ ] I can perform record, workflow and report quality checks.
- [ ] I understand authorisation, confidentiality and safe data handling.
- [ ] I can communicate progress, blockers and scope changes remotely.
- [ ] I can prepare a client handover another operator can use.
- [ ] I can create an honest portfolio case study using safe evidence.
- [ ] I can present and defend my design decisions.

## 17. Glossary

- **Acceptance criteria:** Conditions that must be met for a deliverable to be accepted.
- **Client brief:** A concise description of the client''s context, problem, needs and expected result.
- **Handover:** Transfer of deliverables, documentation, limitations and next steps to the client or next operator.
- **Scope:** The agreed boundaries of work, including deliverables and exclusions.
- **Synthetic data:** Artificially created data that does not represent real individuals or client records.
- **Quality assurance (QA):** A structured check that work meets defined requirements.
- **Portfolio case study:** A documented example of work that explains the problem, approach, evidence and result.
- **Escalation:** Referring a question, risk or decision to the person with the appropriate authority.

## 18. Lesson summary

Professional CRM work combines system knowledge with business understanding, careful data handling, reliable execution and clear communication. A strong junior operator does not merely update records: they understand the assignment, follow agreed rules, check their work, communicate risks, document decisions and leave the client with something maintainable.

The capstone is the bridge from course completion to credible evidence of capability. It does not guarantee employment or authorise unsupervised access to client systems. It gives the learner a practical project they can explain honestly and use as a foundation for supervised work.

**Key principle:** A CRM task is complete when the work is accurate, authorised, understandable, handed over and supported by evidence.

## Continue learning

- [Revise with flashcards](../flashcards.md#lesson-6-professional-crm-practice-client-delivery-and-portfolio-capstone)
- [Try the practice questions](../practice-questions.md#lesson-6-professional-crm-practice-client-delivery-and-portfolio-capstone)
- [Complete Assignment 6](../assignments.md#assignment-6-professional-crm-capstone-and-portfolio)
- [Return to the learning path](../README.md)
',
      ARRAY['Translate a client''s business need into a clear CRM task and agreed scope.', 'Build a small, coherent CRM workspace or documented CRM prototype for a fictional client.', 'Demonstrate reliable contact, company, deal, activity, pipeline and reporting practices.', 'Protect client information and work within authorised access.', 'Communicate progress, blockers, risks and decisions professionally in a remote setting.', 'Deliver a handover that another person can understand and maintain.', 'Turn your work into an honest portfolio case study and explain your decisions to a prospective client or employer.']::text[],
      150,
      6,
      true
    )
  ON CONFLICT (module_id, position) DO NOTHING;

  -- Publish only after the complete module and all six lessons exist.
  UPDATE public.learning_pathways
  SET status = 'PUBLISHED'::public.learning_pathway_status
  WHERE id = v_pathway_id
    AND status = 'DRAFT'::public.learning_pathway_status;
END;
$crm_pathway$;

COMMIT;
