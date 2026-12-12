# Module 08 · Lesson 09: Privacy, Security, Consent and Responsible Data Handling

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 08 — Data Quality, Validation and Ethics  
**Lesson:** 09 — Privacy, Security, Consent and Responsible Data Handling  
**Estimated study time:** 3–4 hours  
**Prerequisites:** Module 08, Lessons 01–08.

## 1. Introduction

Data annotation is often described as the process of adding labels to information. But the information being labelled may describe real people, reveal private circumstances, contain confidential business records or expose security-sensitive details.

A photograph may reveal a person's face, home, vehicle registration or location. A customer-support transcript may contain account numbers, medical details or financial information. A voice recording may reveal a person's identity, relationships, workplace or circumstances. A video may capture bystanders who never expected to become part of a dataset. A prompt or model response may reproduce information that should never have been shared with an annotation team.

The fact that data is available to an annotator does not mean it is appropriate to use, copy, download, disclose or retain it.

Responsible data handling protects people, organisations, annotators and the integrity of the project. It requires controls before collection, throughout annotation, during storage and sharing, and after the work is complete.

The central principle is:

**Access is not permission. Collect only what is justified, use it only for an authorised purpose, protect it throughout its lifecycle, and dispose of it according to an approved retention process.**

This lesson is educational, not legal advice. Privacy and data-protection obligations vary by jurisdiction, sector, contractual arrangement and the nature of the data. A project must obtain appropriate legal, privacy or security review for its actual circumstances.

## 2. Learning objectives

By the end of this lesson, you should be able to:

1. Explain privacy, confidentiality, information security and data protection.
2. Recognise personal data, sensitive data, confidential information and security-sensitive material.
3. Apply data minimisation and purpose limitation to annotation tasks.
4. Explain consent and distinguish it from other possible grounds for lawful processing.
5. Distinguish anonymisation, pseudonymisation, masking and redaction.
6. Apply access control, secure storage, transfer and device-handling practices.
7. Identify risks created by annotation tools, AI services, vendors and cross-border transfers.
8. Apply retention, deletion, backup and secure-disposal principles.
9. Recognise and escalate suspected privacy or security incidents.
10. Produce a responsible data-handling plan for an annotation project.

## 3. Core concepts

### 3.1 Privacy

Privacy concerns a person's ability to have appropriate control over information about them and how that information is collected, used, shared and retained.

Privacy is not limited to secret information. A detail may be publicly visible and still require careful handling when collected, combined, analysed or used for a new purpose.

### 3.2 Confidentiality

Confidentiality is the duty to prevent information from being disclosed to people or parties who are not authorised to receive it.

Examples:
- A client dataset shared only with an approved annotation team.
- Internal business records covered by a confidentiality agreement.
- Unreleased product information.
- Private learner or employee records.

Confidentiality obligations may arise from contracts, professional duties, organisational policy or law.

### 3.3 Information security

Information security protects information and systems against unauthorised access, use, disclosure, alteration, destruction or disruption.

A common framework is the CIA triad:

- **Confidentiality:** only authorised people and systems can access the information.
- **Integrity:** information remains accurate and is not improperly altered.
- **Availability:** authorised users can access information when needed.

A secure annotation workflow must protect all three. For example, an unauthorised edit can damage dataset integrity even if no information is disclosed.

### 3.4 Data protection

Data protection refers to the policies, responsibilities and technical and organisational measures used to handle data appropriately. Personal-data protection includes requirements governing collection, use, access, sharing, retention and individual rights under applicable law.

Do not assume that a project is compliant merely because it uses a password or removes names. Compliance depends on the full context and applicable obligations.

### 3.5 Responsible data handling

Responsible data handling combines privacy, security, fairness, transparency, accountability and respect for the purpose for which data was obtained.

It asks not only, "Can we process this data?" but also:
- Should we collect it?
- Is it necessary?
- Do people understand the use?
- Is the use within the authorised purpose?
- Can we protect it?
- How long must we keep it?
- What happens when the project ends?

## 4. Understand the data before handling it

A project should classify its data before annotators begin work. Classification determines the controls required.

### 4.1 Personal data

Personal data is information relating to an identified or identifiable natural person, as defined by applicable law.

It may include:
- Names and contact details.
- Identification numbers.
- Account identifiers.
- Photographs or recordings where a person can be identified.
- Device or online identifiers.
- Location information.
- Employment, education or transaction records.
- Combinations of details that can identify someone.

A dataset does not need to contain a person's name to be personal data. Several indirect details may identify a person when combined with other information.

### 4.2 Sensitive or special-category data

Some types of personal data receive heightened protection under relevant laws or policies. Depending on jurisdiction, this may include information about health, biometrics, genetic characteristics, racial or ethnic origin, religious or philosophical beliefs, political opinions, sexual life or orientation, and other protected categories.

The exact legal categories and requirements vary. Never assume that one jurisdiction's list applies everywhere.

Operational rule: do not collect, infer, label or expose sensitive attributes unless the project has a clearly justified purpose, appropriate authority, approved safeguards and a defined access policy.

### 4.3 Confidential business information

Business data may not be personal data but can still be confidential or commercially sensitive.

Examples:
- Customer lists.
- Pricing and financial records.
- Internal strategy documents.
- Product roadmaps.
- Security architecture.
- Unreleased source code.
- Vendor contracts.
- Credentials and access tokens.

Do not treat "not personal data" as meaning "safe to publish".

### 4.4 Security-sensitive information

Some information can enable harm if disclosed, such as:
- Passwords and authentication tokens.
- Private cryptographic keys.
- Security questions and recovery codes.
- Network diagrams and exploitable vulnerabilities.
- Detailed access procedures.
- Sensitive physical security information.

Credentials should not be copied into annotation examples, issue trackers, chat messages or public repositories. If discovered in source material, follow the project's approved secret-handling and incident process.

### 4.5 Data classification levels

A project may use a classification scheme such as:

| Level | Description | Example handling |
|---|---|---|
| Public | Approved for public release | May be shared through approved public channels |
| Internal | For authorised organisational use | Restrict to approved team accounts |
| Confidential | Business or personal information requiring stronger controls | Named access, secure storage and controlled sharing |
| Restricted | Highly sensitive, regulated or security-critical material | Strictly limited access, enhanced controls and specialist approval |

The names and rules should be adapted to the organisation's policy. A label alone does not protect information; the corresponding controls must be enforced.

## 5. Data minimisation and purpose limitation

### 5.1 Data minimisation

Data minimisation means collecting and processing only the information reasonably necessary for the defined purpose.

For annotation:
- Do not request full identity details if a task identifier is enough.
- Do not include unrelated conversation history.
- Do not expose full account records when only one field is being labelled.
- Do not retain original files in personal folders for convenience.
- Do not collect sensitive attributes "just in case".
- Do not create duplicate exports without a documented need.

The goal is not to remove evidence needed for accurate annotation. It is to avoid unnecessary exposure.

### 5.2 Purpose limitation

Purpose limitation means using information for the specific, authorised purpose for which it was collected or otherwise lawfully obtained.

A dataset collected to evaluate customer-service response quality should not automatically be reused for:
- Employee surveillance.
- Marketing profiling.
- Identity inference.
- Training a public model.
- Unrelated research.
- Sharing with another client.

A new use may require additional review, authority, notice, consent or other safeguards. Do not decide unilaterally that a new use is acceptable.

### 5.3 A practical necessity test

Before including a field or source, ask:

1. What decision or annotation task requires this information?
2. Can the task be completed with less detail?
3. Is the information proportionate to the task?
4. Who needs to see it?
5. How long is it needed?
6. What harm could occur if it is exposed?
7. Is its use authorised?

If there is no clear answer to why a field is needed, do not collect or expose it until the project owner or privacy lead has reviewed it.

## 6. Consent, transparency and lawful authority

### 6.1 What consent means

Consent is an individual's affirmative agreement to a defined activity, where the applicable legal standard requires or recognises consent.

A responsible consent process should be:
- Informed: the person receives understandable information.
- Specific: the purpose is clear rather than unlimited.
- Freely given: the person is not improperly pressured.
- Unambiguous: the action indicates agreement.
- Recorded where required: the project can demonstrate what was agreed and when.
- Withdrawable where the relevant framework provides that right, with the consequences explained.

A pre-ticked box, silence or mere access to a service should not automatically be treated as consent.

### 6.2 Consent is not the only possible lawful basis

Depending on the applicable law, processing may sometimes rely on a lawful basis other than consent. Examples in some frameworks include contractual necessity, legal obligation, legitimate interests, public task or vital interests.

These bases are not interchangeable and are not automatically available for every project. Sensitive data may have additional conditions. A project must identify and document the correct basis through the responsible privacy or legal process.

Annotators should not choose a lawful basis themselves. They should work within the approved project instructions and raise uncertainty.

### 6.3 Consent for annotation and AI uses

A person may agree to one use of their data without agreeing to every possible future use.

For example, permission to record a customer-service call for service improvement does not automatically mean the recording can be:
- Published as a teaching example.
- Sent to an unrelated AI provider.
- Used for biometric identification.
- Shared with another client.
- Retained indefinitely.
- Used for an unrelated research project.

Check the documented scope and restrictions.

### 6.4 Notice and transparency

People should receive appropriate information about relevant data practices, in a form suitable for the context and required by applicable law.

A notice may explain:
- Who is responsible for the data.
- What information is collected.
- Why it is collected.
- How it will be used.
- Who may receive it.
- How long it is retained.
- How to exercise applicable rights or raise concerns.
- Whether automated processing or AI-related use is involved.

Do not promise that data is anonymous, never shared or immediately deleted unless the project can substantiate that claim.

### 6.5 Children and vulnerable people

Data involving children or people in vulnerable circumstances may require additional safeguards, authority, consent arrangements or specialist review.

Do not assume that a parent, guardian, school, employer or intermediary can authorise every possible use. Follow the applicable legal framework and project approval.

Annotators must not independently expand the use of such data or contact the individuals concerned.

## 7. Anonymisation, pseudonymisation, masking and redaction

These methods reduce exposure but are not identical.

### 7.1 Anonymisation

Anonymisation is the process of transforming data so that individuals are no longer identifiable, taking account of means reasonably likely to be used, as assessed under the relevant legal framework.

True anonymisation is difficult. Removing names alone is rarely sufficient.

Re-identification may be possible through:
- Rare combinations of attributes.
- Precise location and timestamps.
- Unique job titles or events.
- Linkage with public datasets.
- Faces, voices or distinctive content.
- Hidden metadata.

Do not describe a dataset as anonymous merely because direct identifiers have been removed.

### 7.2 Pseudonymisation

Pseudonymisation replaces direct identifiers with substitute values, such as a random project ID.

Example:

| Original record | Pseudonymised record |
|---|---|
| Name: Jane Example | Participant ID: P-00418 |
| Email: jane@example.invalid | Email: [not included in annotation copy] |

A separately protected mapping may allow authorised re-linking. Because re-identification remains possible, pseudonymised information generally remains subject to personal-data safeguards under relevant frameworks.

### 7.3 Masking

Masking hides part of a value while preserving limited utility.

Examples:
- Account number: ******4821.
- Email: j***@example.invalid.
- Telephone: +254 *** *** 218.

Masking is not always anonymisation. A partial value may still identify someone when combined with other information.

### 7.4 Redaction

Redaction removes information from a copy intended for a particular audience or task.

A proper redaction process should:
- Remove the underlying content, not merely place a black rectangle over it.
- Inspect document layers, comments, revision history and metadata.
- Verify that hidden text cannot be recovered.
- Preserve an authorised original separately if required.
- Record the redaction policy and version.

### 7.5 Synthetic data

Synthetic data is artificially generated rather than copied directly from real records.

It can reduce exposure in training and testing, but it is not automatically risk-free. Synthetic examples may reproduce personal information, memorise source material or reveal patterns from sensitive data.

Use approved generation methods, inspect outputs and avoid claiming that synthetic data is guaranteed anonymous.

## 8. Secure annotation workflow

Security must be built into each stage rather than added at the end.

### 8.1 Before access is granted

- Confirm the project and dataset are approved.
- Verify the annotator's role and need to know.
- Complete required training and confidentiality commitments.
- Use an approved account and authentication method.
- Confirm the approved device and working environment.
- Explain reporting and escalation routes.
- Provide only the minimum access needed.

### 8.2 Authentication

Use:
- Unique user accounts.
- Strong, unique passwords or approved password-manager controls.
- Multi-factor authentication where available or required.
- Approved single sign-on where configured.
- Prompt reporting of lost devices or suspected account compromise.

Never share credentials. A team member's convenience is not a valid reason to use another person's account.

### 8.3 Authorisation and least privilege

Least privilege means granting only the access necessary to perform an assigned task.

Examples:
- Annotators can view and label assigned records but cannot export the entire dataset.
- Reviewers can inspect work within their review scope.
- Project managers can assign tasks without unrestricted access to unrelated client records.
- Administrators manage access through approved procedures and logging.

Use role-based access control where suitable. Review permissions when roles change or projects end.

### 8.4 Secure storage

Use approved storage with appropriate:
- Encryption at rest.
- Access controls.
- Audit logging.
- Backup and recovery.
- Version management.
- Retention and deletion controls.

Avoid storing client data in:
- Personal email accounts.
- Unapproved cloud drives.
- Public file-sharing links.
- Personal messaging apps.
- Unencrypted removable drives.
- Public code repositories.
- Personal desktop folders outside approved controls.

### 8.5 Secure transfer

When data must move:
- Use an approved encrypted transfer mechanism.
- Verify the recipient and destination.
- Restrict link permissions and expiry where available.
- Avoid public or guessable links.
- Transfer only the required subset.
- Verify receipt through an approved channel.
- Record the transfer where policy requires it.

Do not send passwords in the same message or channel as the protected file. Follow the organisation's approved secret-sharing process.

### 8.6 Working environment

- Lock the screen when away.
- Prevent unauthorised people from viewing the workspace.
- Use approved network and device controls.
- Keep operating systems and security software updated under organisational policy.
- Avoid public computers for confidential work.
- Do not photograph, screenshot or record protected data unless explicitly authorised.
- Keep paper notes secure and dispose of them through approved methods.

### 8.7 Logging and monitoring

Logs should help establish:
- Who accessed a dataset.
- Which records or systems were accessed, where appropriate.
- When access occurred.
- What changes or exports were made.
- Whether permissions were changed.
- Whether unusual activity occurred.

Logging itself should be proportionate. Avoid collecting unnecessary personal information in logs and protect the logs from unauthorised access or alteration.

## 9. Annotation tools, AI services and third parties

### 9.1 Tool approval

Before uploading data to an annotation platform, cloud service, translation tool, transcription system or AI assistant, confirm:
- The tool is approved for the data classification.
- The project permits the intended processing.
- The provider's role and contractual terms are understood.
- Storage location and transfer arrangements are reviewed.
- Retention and deletion settings are understood.
- Access controls and audit features are suitable.
- The provider's use of submitted data is compatible with the project.
- Any required privacy or security review is complete.

A tool being popular, free or easy to access does not make it approved for confidential data.

### 9.2 Public AI systems

Do not paste client records, private learner information, credentials, confidential documents or sensitive personal data into public AI systems unless the project has explicitly approved that specific service and use.

Even when a service offers privacy or enterprise controls, the team must verify the actual account, configuration, contract and data-use terms.

Safer alternatives may include:
- Synthetic examples.
- Properly de-identified samples reviewed for re-identification risk.
- Approved enterprise environments.
- Locally controlled tools.
- A small, authorised test subset.

### 9.3 Human review of AI-generated transformations

AI tools may transcribe, translate, summarise, classify or redact information. They can make mistakes.

A responsible workflow:
1. Use only an approved tool and authorised input.
2. Preserve the source according to policy.
3. Review the transformation against the source.
4. Check whether sensitive information remains.
5. Record tool and version information where required.
6. Escalate uncertain or high-impact outputs.
7. Do not treat a model's claim of anonymisation as proof.

### 9.4 Vendor and subcontractor controls

Before a third party receives data, confirm:
- The party is approved.
- The contract defines permitted purposes.
- Confidentiality and security requirements are clear.
- Subcontracting is controlled.
- Access is limited.
- Incident notification responsibilities are defined.
- Retention and return or deletion obligations are clear.
- Audit and assurance requirements are addressed.

Do not share data with an informal helper or external freelancer simply because they can complete the task faster.

### 9.5 Cross-border processing

Cloud infrastructure and service providers may process or store information in countries different from the people, client or annotation team.

Cross-border handling may trigger legal, contractual or organisational requirements. These depend on the applicable framework and the data involved.

Do not assume that a provider's global availability means every transfer is permitted. Obtain the required review and use approved locations and safeguards.

## 10. Retention, deletion and secure disposal

### 10.1 Retention limitation

Keep data only for as long as it is needed for the authorised purpose or required by applicable law, contract or approved policy.

A retention schedule should specify:
- Data category.
- Purpose.
- Retention period or trigger.
- Responsible owner.
- Storage location.
- Deletion or archival method.
- Any legal hold or exception.
- Evidence of completion.

"Keep it forever in case we need it" is not a retention policy.

### 10.2 Different copies need attention

A dataset may exist in:
- Original source storage.
- Annotation platform.
- Export files.
- Local working directories.
- Review queues.
- Temporary processing areas.
- Backups.
- Logs.
- Support tickets.
- Email attachments.

Deletion must account for all relevant copies and systems. The exact process depends on architecture and policy.

### 10.3 Secure deletion

Use approved deletion mechanisms appropriate to the storage system. Deleting a visible file may not remove copies from backups, version history or replicas.

Where immediate removal from backups is not technically possible, the organisation should document the backup lifecycle, restrict access and ensure the data is not restored into active use without the required deletion controls being reapplied.

### 10.4 End-of-project closeout

At project completion:
1. Stop new access and task assignment.
2. Return or transfer approved deliverables.
3. Revoke temporary accounts and permissions.
4. Identify working copies and exports.
5. Delete or archive data according to the approved schedule.
6. Confirm vendor and subcontractor handling.
7. Preserve required audit evidence without retaining unnecessary source data.
8. Record completion and exceptions.

## 11. Incident recognition and response

A privacy or security incident is an event that compromises or may compromise confidentiality, integrity or availability, or violates approved data-handling rules.

Examples:
- Sending a dataset to the wrong recipient.
- Losing a device containing project files.
- Discovering credentials in a public repository.
- Sharing a private annotation screenshot in a public chat.
- Accessing records outside assigned scope.
- Uploading client information to an unapproved AI service.
- Finding that a public link exposes confidential files.
- Malware or account compromise.
- Accidental deletion or alteration of source data.

### 11.1 What an annotator should do

If an incident is suspected:

1. Stop the activity that may be causing further exposure, where safe and authorised.
2. Do not investigate beyond your role or attempt unauthorised remediation.
3. Preserve relevant facts and evidence without spreading the data further.
4. Notify the designated project security, privacy or incident contact immediately using the approved channel.
5. State what happened, when it was noticed, which system or data may be involved, and what action has already been taken.
6. Follow instructions from the incident response lead.
7. Keep the matter confidential and do not speculate publicly.

Do not conceal a mistake. Early reporting gives the responsible team the best chance to contain harm.

### 11.2 What not to do

- Do not delete evidence to hide an error.
- Do not contact affected individuals unless authorised.
- Do not post incident details on social media.
- Do not promise that no harm occurred.
- Do not send the exposed data to more people while seeking help.
- Do not attempt to hack back, retaliate or access systems beyond your permission.
- Do not delay reporting while trying to determine whether the incident is legally reportable.

### 11.3 Incident response lifecycle

A typical organisational response includes:
- Detection and reporting.
- Triage and severity assessment.
- Containment.
- Investigation and evidence preservation.
- Recovery and remediation.
- Assessment of notification obligations.
- Lessons learned and control improvements.

Legal notification deadlines and who must be notified depend on applicable law and the circumstances. The designated response team must make those decisions.

## 12. Data subject requests and individual rights

Depending on the applicable law, individuals may have rights concerning their personal data. These may include access, correction, deletion, objection, restriction, portability or withdrawal of consent in relevant circumstances.

An annotator should not decide whether a request is valid or promise a particular outcome.

If a person asks to access, correct or delete information:
1. Do not ignore or dismiss the request.
2. Do not disclose records in response without authority.
3. Forward it promptly through the approved privacy contact or process.
4. Record only the information needed to route the request.
5. Follow instructions from the responsible team.

The organisation must assess identity, scope, exceptions, deadlines and applicable obligations.

## 13. Special considerations by modality

### 13.1 Text and documents

Risks:
- Names, addresses, phone numbers and account details in messages.
- Medical, financial or employment information.
- Hidden document comments and revision history.
- Embedded metadata and hyperlinks.
- Quoted secrets or credentials.
- Private content copied into examples.

Controls:
- Inspect source and metadata.
- Apply approved redaction or masking.
- Preserve context only to the extent needed.
- Avoid copying entire conversations when a limited excerpt is sufficient.
- Keep the original and redacted working copy under separate access controls.

### 13.2 Images

Risks:
- Faces and identifiable bystanders.
- Vehicle registration plates.
- House numbers, documents and screens.
- Location metadata such as GPS coordinates.
- Images of children or vulnerable people.
- Sensitive objects or private spaces.

Controls:
- Review both visible content and metadata.
- Crop or blur only when authorised and compatible with the task.
- Do not assume a face blur removes every identifying feature.
- Restrict access to original images.
- Avoid sharing illustrative screenshots outside the approved environment.

### 13.3 Audio

Risks:
- Identifiable voices.
- Names, addresses and account information spoken aloud.
- Background conversations.
- Health or financial details.
- Voice recordings used for unauthorised identity or biometric inference.

Controls:
- Use approved transcription and storage systems.
- Limit access to source recordings.
- Redact transcript fields according to project rules.
- Do not upload audio to unapproved transcription services.
- Avoid inferring identity or sensitive attributes from voice.

### 13.4 Video

Risks:
- Faces, number plates and location clues.
- Bystanders and children.
- Screens, documents and conversations in the background.
- Precise timestamps linked to identifiable events.
- Long clips that reveal routines or private activities.

Controls:
- Review the full clip and relevant metadata.
- Limit frame exports.
- Use authorised redaction methods.
- Restrict access to original footage.
- Avoid sharing clips through informal messaging channels.

### 13.5 LLM prompts and model outputs

Risks:
- Users pasting private records into prompts.
- Model responses reproducing confidential content.
- System or developer instructions revealing internal information.
- Tool outputs containing credentials or private records.
- Evaluation datasets containing real customer conversations.
- Logs retaining prompts beyond the expected period.

Controls:
- Inspect prompts and outputs for sensitive content.
- Use approved environments and data-use settings.
- Redact or replace identifiers where appropriate.
- Avoid placing secrets in prompt text.
- Restrict access to logs and traces.
- Follow project-specific rules for retention and model training use.

## 14. Worked example — a customer-support annotation project

A fictional client provides 5,000 support conversations for annotation. The task is to classify the reason for contact and assess whether the response resolved the issue.

The source records may contain:
- Customer names.
- Email addresses and phone numbers.
- Account identifiers.
- Payment references.
- Health or financial information mentioned in messages.
- Password reset links.
- Staff names and internal notes.

### 14.1 Define the purpose

The approved task is to classify contact reasons and resolution outcomes. It does not require annotators to know customers' full identities or payment credentials.

### 14.2 Minimise the working data

The project team should:
- Retain only the conversation content and fields needed for the task.
- Replace direct customer identifiers with project IDs.
- Mask account and payment references.
- Remove passwords, reset tokens and unrelated secrets.
- Preserve enough context to label the contact reason accurately.
- Keep any re-identification mapping separately protected, if it is genuinely required.

### 14.3 Approve the environment

The client and project owner should confirm:
- The annotation platform is approved.
- Access is restricted to assigned annotators and reviewers.
- Exports are disabled or limited where feasible.
- Logging and retention are configured.
- The provider's data use is compatible with the project.
- Any required legal or privacy review is complete.

### 14.4 Handle an unexpected secret

An annotator notices a live password-reset token in a conversation.

The correct response is not to copy it into a note or test whether it works. The annotator should stop unnecessary handling, follow the project's secret-exposure procedure and notify the designated lead. The responsible team can arrange secure removal or containment.

### 14.5 Close the project

At completion:
- Approved labels and deliverables are transferred.
- Temporary access is revoked.
- Working copies are deleted or archived according to schedule.
- Vendor copies are handled under contract.
- Required audit records are retained.
- Exceptions are documented.

The project is complete only when the data-handling obligations are closed, not merely when the annotations are delivered.

## 15. Practical labs

Use synthetic or fictional examples only. Never use real passwords, identity documents, customer records, medical records or private client data in these exercises.

### Lab 1 — Classify a dataset

For each item below, identify whether it is likely public, internal, confidential, restricted, personal, sensitive or security-sensitive. More than one classification may apply.

1. A public product description.
2. A customer's support transcript containing an email address.
3. A fictional participant ID with a separately stored re-identification key.
4. An employee salary spreadsheet.
5. A password reset token.
6. A public photograph containing identifiable bystanders.
7. A synthetic customer-support example that has been checked for copied personal information.
8. An internal network diagram.

For each item, propose the minimum access and handling controls.

### Lab 2 — Apply data minimisation

A fictional annotation task requires annotators to label whether a support conversation concerns delivery, billing or technical support.

The exported record includes:
- Customer name.
- Email address.
- Full postal address.
- Account password.
- Order category.
- Message text.
- Internal fraud note.
- Conversation ID.
- Payment card number.

Create a minimised annotation schema. Explain which fields should be removed, masked, retained or escalated, and why.

### Lab 3 — Design a consent and transparency checklist

Design a checklist for a fictional project collecting voice recordings for speech transcription.

Include:
- Purpose and scope.
- What is recorded.
- How recordings will be used.
- Who may access them.
- Whether vendors or AI services are involved.
- Retention and deletion.
- How participants can raise questions or exercise applicable rights.
- Any additional safeguards for children or vulnerable participants.

State which points require legal or privacy approval rather than an annotator's decision.

### Lab 4 — Compare privacy transformations

Use the fictional record:

Name: Amina Example  
Email: amina.example@example.invalid  
Telephone: +254 700 123 456  
Participant ID: P-00912  
Location: a small named village  
Recording date and time: a precise timestamp

Create:
1. A masked version.
2. A pseudonymised version.
3. A redacted version for a reviewer who only needs to assess transcription quality.

Explain why none of these should automatically be described as fully anonymous.

### Lab 5 — Build a secure workflow

Design an end-to-end workflow for a team of five annotators and one reviewer.

Include:
- Account provisioning.
- Authentication.
- Role permissions.
- Assignment and access.
- Secure storage and transfer.
- Review and audit logs.
- Incident reporting.
- Retention and project closeout.

Identify at least five risks and the control that addresses each one.

### Lab 6 — Respond to an incident

Scenario: An annotator accidentally uploads a client transcript to an unapproved public AI tool. The transcript contains a customer's name and account details.

Write an incident report containing:
- What happened.
- When it was discovered.
- The type of data potentially involved.
- The service or destination.
- Known actions already taken.
- Whether the exposure may be ongoing.
- Who was notified through the approved channel.
- What evidence should be preserved.

Do not attempt to investigate the provider or contact the customer yourself. Identify the questions the incident lead must assess.

### Lab 7 — Create a retention and disposal schedule

For a fictional project, create a schedule covering:
- Original source files.
- Pseudonymised annotation copies.
- Completed annotations.
- Review and adjudication records.
- Temporary exports.
- Access logs.
- Backups.
- Consent or permission records.

For each category, define owner, purpose, retention trigger, approved deletion or archival method, and evidence of completion. Do not invent legal retention periods; mark them for policy or legal confirmation.

## 16. Knowledge check

1. How do privacy, confidentiality and information security differ?
2. What are the three elements of the CIA triad?
3. Why can information without a person's name still be personal data?
4. What is data minimisation?
5. What is purpose limitation?
6. Why is consent not necessarily the only lawful basis for processing?
7. Why does permission for one use not automatically authorise every future use?
8. How does pseudonymisation differ from anonymisation?
9. Why is masking not necessarily anonymisation?
10. What does least privilege mean in an annotation workflow?
11. Why must an annotation platform or AI service be approved before client data is uploaded?
12. What should an annotator do after discovering a password or access token in source data?
13. Why must retention policies account for exports, logs and backups?
14. What should an annotator do after a suspected data breach?
15. Why should annotators avoid responding directly to data-subject requests?

### Answer key with explanations

1. **Privacy concerns appropriate control and use of information about people; confidentiality restricts disclosure to authorised parties; information security protects data and systems against unauthorised access, alteration, loss or disruption.** They overlap but are not interchangeable.
2. **Confidentiality, integrity and availability.** These are complementary security objectives.
3. **Indirect identifiers and combinations of details can identify a person.** Removing a name does not necessarily remove identifiability.
4. **Collect and process only what is necessary for the defined purpose.** Unnecessary fields increase exposure without adding task value.
5. **Use data only for the authorised, defined purpose unless a new use is properly reviewed and authorised.**
6. **Applicable laws may provide other lawful bases in particular circumstances.** The correct basis depends on the facts and jurisdiction and must be determined by the responsible process.
7. **Consent and other authority are purpose- and context-specific.** A new use may require additional authority, notice, safeguards or review.
8. **Pseudonymisation replaces identifiers but allows possible re-linking through separately protected information; anonymisation aims to make individuals no longer identifiable under the relevant standard.**
9. **Partial values and combinations of details can still identify someone.** Masking reduces exposure but does not guarantee anonymity.
10. **Give each person only the access needed for their assigned duties.** It limits accidental and intentional misuse.
11. **The provider may store, access, retain, transfer or reuse data in ways that conflict with project obligations.** Approval checks the tool, account, configuration, contract and purpose.
12. **Do not test or copy the secret. Follow the approved secret-handling process and notify the designated lead.** The responsible team contains and remediates the exposure.
13. **Copies may persist outside the primary dataset.** A complete closeout must address relevant storage locations, replicas and backup lifecycles.
14. **Stop further exposure where safe, preserve relevant facts, report promptly through the approved channel and follow incident-lead instructions.** Do not conceal, speculate or investigate beyond authority.
15. **The responsible privacy team must assess identity, scope, rights, exceptions and deadlines.** An annotator should route the request without unauthorised disclosure or promises.

## 17. Common mistakes to avoid

- Assuming access means permission.
- Treating public availability as permission for any new use.
- Collecting unnecessary personal or sensitive information.
- Reusing data for a new purpose without review.
- Treating consent as a universal solution to every processing question.
- Assuming removal of names guarantees anonymity.
- Confusing pseudonymisation with anonymisation.
- Placing confidential data in personal email or unapproved cloud storage.
- Sharing accounts or credentials.
- Uploading client data to unapproved AI or transcription tools.
- Assuming a vendor's marketing claims replace contractual and security review.
- Sending files through public or unrestricted links.
- Leaving screenshots or exports in personal folders.
- Deleting the main file while ignoring backups and copies.
- Concealing accidental disclosures.
- Contacting affected individuals without authority.
- Making legal promises or compliance claims outside one's role.
- Retaining source data indefinitely without a defined purpose.

## 18. Professional checklist

### Before collection and access
- [ ] Purpose and intended use are documented.
- [ ] Data classification is complete.
- [ ] Required permissions, consent or other lawful authority are reviewed.
- [ ] Data fields are necessary and proportionate.
- [ ] Sensitive data has additional safeguards.
- [ ] The approved tool, vendor and storage environment are confirmed.
- [ ] Annotators receive role-specific instructions and training.

### During annotation
- [ ] Unique accounts and appropriate authentication are used.
- [ ] Access follows least privilege.
- [ ] Source data remains in approved storage.
- [ ] Exports and screenshots follow policy.
- [ ] Secrets and unexpected sensitive information are escalated.
- [ ] No unapproved AI or third-party service receives project data.
- [ ] Suspected incidents are reported promptly.

### Sharing and review
- [ ] Recipients and destinations are verified.
- [ ] Transfers use approved secure methods.
- [ ] Access links and permissions are restricted.
- [ ] Reviewers see only the data needed.
- [ ] Logs and audit records are protected.
- [ ] Cross-border and vendor requirements are reviewed.

### Project closeout
- [ ] Deliverables are transferred through approved channels.
- [ ] Temporary access is revoked.
- [ ] Working copies and exports are accounted for.
- [ ] Retention and deletion requirements are followed.
- [ ] Backups and vendor copies are addressed.
- [ ] Required audit evidence is preserved.
- [ ] Exceptions and unresolved risks are documented.

## 19. Completion criteria

You have completed this lesson when you can:

1. Distinguish privacy, confidentiality, security and data protection.
2. Classify common data types and identify heightened-risk material.
3. Apply data minimisation and purpose limitation to an annotation schema.
4. Explain consent and the need for project-specific lawful authority.
5. Distinguish anonymisation, pseudonymisation, masking and redaction.
6. Design a least-privilege annotation workflow.
7. Assess tool, vendor and AI-service risks before data sharing.
8. Create a retention and secure-disposal schedule.
9. Explain how to report and escalate a suspected incident.
10. Produce a responsible data-handling plan with clear owners and controls.

## 20. Further reading

Use current official materials and obtain jurisdiction-specific advice for real projects.

- **Kenya:** Office of the Data Protection Commissioner (ODPC) — official guidance, registration information and data-protection resources.
- **Kenya:** Data Protection Act, 2019 and applicable regulations — consult the current official legal text and guidance.
- **European Union:** General Data Protection Regulation (GDPR) — principles, lawful processing, data-subject rights, security and international transfers where applicable.
- **NIST:** Privacy Framework — a risk-based approach to managing privacy.
- **NIST:** Cybersecurity Framework 2.0 — governance and management of cybersecurity risk.
- **ISO/IEC 27001:** Information security management systems — organisational security controls and governance.
- **ISO/IEC 27701:** Privacy information management — privacy controls and management-system guidance.
- **W3C:** Data on the Web Best Practices — responsible publication and management of datasets.
- **UK Information Commissioner's Office (ICO):** Data protection guidance — useful explanatory resources, while recognising that UK guidance is not a substitute for local legal advice.

**Next lesson:** Module 08 · Lesson 10 — Integrated Data Quality and Ethics Audit Project.
