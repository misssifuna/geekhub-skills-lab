# Security, Privacy, and Access Control

## Access policy
The initial platform is private to authorised GeekHub team members. There is no public learner registration. Accounts are provisioned by an authorised administrator.

## Roles
- `ADMIN`: manages platform configuration, member access, departments, integrations, and global reporting.
- `TRAINER`: authors/publishes learning content, manages assigned assessments, reviews work, and recommends or approves awards within delegated scope.
- `SUPERVISOR`: sees permitted progress and practical assessment records for assigned department members.
- `LEARNER`: accesses their own profile, assigned learning, attempts, feedback, badges, and permitted external task references.

A user may hold more than one role if explicitly assigned. Department scope must be checked independently from role.

## Minimum access rules
- Learners can read and update only permitted fields in their own profile.
- Learners can read published courses assigned or available to them.
- Learners can read and write only their own progress and assessment responses.
- Learners cannot read answer keys, unpublished questions, other learners' records, trainer notes, or restricted evidence.
- Trainers can access only the learners and courses within their assigned scope unless granted broader authority.
- Supervisors can access only their department's permitted summaries and reviews.
- Only authorised roles can publish courses, create formal assessments, finalise assessment reviews, award credentials, or revoke credentials.
- Public certificate verification returns only the minimum information needed to validate a credential.

## Authentication
- Supabase Auth manages authentication.
- Public sign-up must be disabled for the private-team release.
- Account provisioning and role assignment are administrative actions.
- Never trust role claims supplied by the browser. Enforce permissions in database policies and server-side functions.
- Require secure session handling and account recovery.

## Database security
- Enable Row Level Security on every table containing user, learning, assessment, evidence, or credential data.
- Deny access by default.
- Write explicit policies for each role and operation.
- Use database constraints for referential integrity and valid state transitions.
- Keep service-role credentials in server-side secret storage only.

## Examination integrity
Formal examinations must display and require acknowledgement of rules before starting. They should support time limits, randomised question selection, attempt limits, timestamps, and immutable attempt records.

Screenshots or screen-sharing evidence must be disclosed, proportionate, and collected only through a transparent supervised workflow. Do not implement covert whole-device monitoring. Explain what is captured, why, who can access it, and the retention period. Avoid passwords, private messages, unrelated personal information, and sensitive data.

Screenshots alone cannot prove that external assistance was not used. Higher-stakes assessments should combine supervised sessions, practical demonstrations, and oral verification where appropriate. Flags require human review; they are not automatic proof of misconduct.

## Evidence retention
Before production, define retention periods for:
- Assessment screenshots and recordings, if any.
- Uploaded practical evidence.
- Examination attempts and responses.
- Audit events.
- Integration logs.

Keep only evidence necessary for assessment, appeals, and legitimate audit purposes. Restrict access and document deletion procedures.

## Integrations
- Initial Trello, HubSpot, and Notion integrations are read-only.
- Store tokens only in server-side secrets.
- Use least-privilege scopes.
- Maintain explicit mapping between a GeekHub member and their external account/representative identity.
- Log synchronisation metadata without unnecessarily copying customer or private assignment content.
- Never expose CRM customer data to learners unless specifically authorised for their operational role.

## Credentials
Badge and certificate awards must be attributable to an authorised issuer and recorded in an audit trail. Revocation or suspension must include a reason and timestamp. Verification endpoints must not reveal assessment answers, private feedback, or learner profile details beyond the credential's intended public fields.

## Development safeguards
- Use synthetic data.
- Keep `.env` files and credentials out of Git.
- Add dependency and build checks to CI.
- Review migrations and RLS policies before production.
- Never test against live team or customer data without explicit approval.
