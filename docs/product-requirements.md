# GeekHub Skills Lab — Product Requirements

## Product decision record
- Access model: private GeekHub team members only.
- Recognition: internal competency badges now; verifiable certificates designed for future external presentation.
- Mandatory foundation: Sales Support and CRM Fundamentals for every team member.
- Departmental paths: Digital Marketing, Research and Market Intelligence, Virtual Assistance, Sales Support, SEO and Web Optimisation, and Social Media Management.
- Individual final drills: continue to use private Notion assignments, linked from the learner dashboard.
- Operational integrations: Trello, HubSpot, and Notion; read-only initially.
- Library Management System: explicitly out of scope and remains separate.

## User journeys

### Learner
1. Receives an account from an administrator.
2. Signs in and views assigned learning paths.
3. Completes lessons and practice activities.
4. Sits formal assessments after acknowledging exam rules.
5. Receives results and feedback.
6. Completes an individual practical drill.
7. Receives approved badges/certificates when criteria are satisfied.
8. Views their own progress, credentials, and linked operational tasks.

### Trainer
1. Views assigned learners and courses.
2. Creates or updates course content.
3. Publishes versioned learning material.
4. Creates question banks and formal assessments.
5. Reviews written answers and practical evidence.
6. Records assessment decisions and feedback.
7. Approves awards within delegated permissions.

### Supervisor
1. Views members within their department.
2. Reviews permitted learning progress and practical readiness.
3. Identifies training gaps.
4. Recommends further coaching or certification.

### Administrator
1. Provisions and suspends member accounts.
2. Assigns roles and departments.
3. Configures platform access.
4. Manages integrations and reporting permissions.
5. Oversees audit and credential administration.

## Functional requirements

### Identity and access
- No public self-registration in the initial release.
- Each learner has a unique authenticated identity.
- Roles and department scope are enforced server-side and in database policies.
- Learners can access only their own private records.

### Learning
- Organise content as learning paths → modules → lessons → resources.
- Support Markdown lesson content and downloadable learning resources.
- Track enrolment and lesson completion.
- Support flashcards and practice questions.
- Keep practice scores separate from formal assessment results.
- Version published content.

### Assessment
- Support question banks, question types, assessment windows, time limits, attempt limits, random selection, and shuffled options.
- Store attempts and responses with timestamps.
- Protect answer keys and unpublished content.
- Support automatic marking for objective questions and manual review for written/practical work.
- Record feedback, reassessment decisions, reviewer identity, and audit history.
- Require acknowledgement of examination rules.
- Treat integrity flags as requests for human review, not automatic proof of misconduct.

### Practical assessment
- Support task instructions, rubric criteria, submission references, evidence, reviews, scores, feedback, and reassessment.
- Link to private Notion assignments without exposing other members' pages.
- Link to relevant Trello tasks and display permitted status metadata.

### Recognition
- Define badge criteria and award permissions.
- Generate unique certificate references.
- Support minimal public verification without exposing private learning records.
- Record award, suspension, and revocation events.

### Reporting
- Show individual learning progress.
- Show department-level readiness.
- Distinguish enrolment, lesson completion, knowledge assessment, practical verification, and department certification.
- Restrict reports according to role and department scope.

## Non-functional requirements
- Mobile-responsive and accessible user interface.
- Secure authentication and session handling.
- PostgreSQL Row Level Security on private data.
- Server-side handling of integration tokens.
- Auditability of assessment and credential decisions.
- Reliable backups and documented recovery.
- No secrets or real learner evidence in Git.
- Synthetic data for development and testing.

## Out of scope for first release
- Public learner registration.
- Public course marketplace.
- Automated AI marking.
- Covert monitoring or unrestricted desktop capture.
- Write access to Trello, HubSpot, or Notion.
- Formal accreditation claims.
- Advanced proctoring guarantees.

## Acceptance criteria for first pilot
A team member can sign in, access the CRM Fundamentals course, complete lessons and practice, sit a controlled exam, receive a trainer-reviewed result, have a practical assessment recorded, and receive a badge only after the required criteria are approved.
