# Implementation Roadmap

## Phase 0 — Repository and product foundation
- [x] Create private repository.
- [x] Initialise README.
- [x] Establish feature branch.
- [ ] Finalise product and architecture documentation.
- [ ] Confirm visual design direction and initial administrator/trainer assignments.

## Phase 1 — Application foundation
- [ ] Scaffold React, TypeScript, and Vite.
- [ ] Add linting, formatting, type-check, and test scripts.
- [ ] Add responsive application shell and route structure.
- [ ] Add authentication screens and protected route handling.
- [ ] Configure Supabase client using public project URL and anon/publishable key only.
- [ ] Add environment variable examples and deployment documentation.
- [ ] Add GitHub Actions for install, lint, type-check, test, and build.

Acceptance:
- Application runs locally.
- CI passes on pull requests.
- No secrets are committed.
- Unauthenticated users cannot access protected application routes.

## Phase 2 — Identity, organisation, and permissions
- [ ] Create database migrations for profiles, departments, memberships, and role assignments.
- [ ] Link profiles to Supabase Auth users.
- [ ] Add RLS policies and policy tests.
- [ ] Build administrator member-management view.
- [ ] Build learner profile and dashboard shell.
- [ ] Build trainer and supervisor navigation scopes.

Acceptance:
- Private account provisioning works.
- Learners can access only their own protected records.
- Department and trainer scope is enforced in the database.

## Phase 3 — Learning management
- [ ] Create learning paths, modules, lessons, resources, and enrolments.
- [ ] Add content versioning and publication states.
- [ ] Import the five CRM Fundamentals lessons.
- [ ] Add flashcards and practice questions.
- [ ] Add lesson progress tracking.
- [ ] Build course and lesson reader interfaces.

Acceptance:
- An authorised learner can access the assigned CRM course.
- Lesson progress persists across sessions.
- Practice activities are separate from formal assessment records.

## Phase 4 — Formal assessments
- [ ] Create assessment definitions, question banks, options, attempts, responses, and reviews.
- [ ] Protect answer keys from learner access.
- [ ] Add timed assessment workflow and attempt limits.
- [ ] Add question randomisation.
- [ ] Add automatic and manual marking.
- [ ] Add transparent evidence upload and reviewer workflow.
- [ ] Add reassessment process and audit trail.

Acceptance:
- Assessment rules are acknowledged before the exam.
- Attempts are immutable and attributable.
- Results cannot be self-awarded or altered by learners.
- Trainers can review and document decisions.

## Phase 5 — Badges and certificates
- [ ] Define badge criteria.
- [ ] Build badge awards and audit history.
- [ ] Generate certificate references.
- [ ] Build minimal public verification endpoint.
- [ ] Add suspension and revocation workflows.

Acceptance:
- Credentials are awarded only after approved criteria are met.
- Verification works without disclosing private learner information.

## Phase 6 — Operational integrations
- [ ] Map members to Trello identities.
- [ ] Display permitted Trello task references and statuses.
- [ ] Map members to HubSpot representative identities/segments.
- [ ] Display permitted HubSpot summaries.
- [ ] Link individual Notion assignments.
- [ ] Add sync logs and error handling.

Acceptance:
- Initial integrations are read-only.
- Members see only their permitted operational references.
- Secrets remain server-side.

## Phase 7 — Departmental paths and reporting
- [ ] Publish Digital Marketing path.
- [ ] Publish Research and Market Intelligence path.
- [ ] Publish Virtual Assistance path.
- [ ] Publish Sales Support Operations path.
- [ ] Publish SEO and Web Optimisation path.
- [ ] Publish Social Media Management path.
- [ ] Add department readiness and management reports.

Acceptance:
- Departmental standards are versioned and consistent.
- Managers can identify gaps without exposing private information unnecessarily.

## First pilot
Use a small group of team members to test the full CRM Fundamentals journey:
login → enrolment → lessons → practice → formal examination → practical review → badge → certificate verification.

Do not connect live Trello, HubSpot, or Notion accounts until access mappings, scopes, and privacy rules have been reviewed.
