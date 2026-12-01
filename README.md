# GeekHub Skills Lab

GeekHub Skills Lab is the private learning, assessment, and competency-recognition platform for GeekHub Solutions.

## Product principles

- Private access for authorised GeekHub team members.
- Sales Support and CRM Fundamentals is mandatory for every team member.
- Departmental learning paths establish consistent role-specific standards.
- Lesson completion, knowledge assessment, practical verification, and certification are distinct milestones.
- Individual practical drills and feedback remain private to the learner and authorised reviewers.
- Skills Lab is the system of record for learning progress, assessment outcomes, badges, and certificates.
- Trello, HubSpot, and Notion remain operational systems and are integrated with least-privilege access.
- Formal examination evidence is collected transparently, proportionately, and with appropriate notice and safeguards.

## Initial technology direction

- Frontend: React, TypeScript, Vite.
- Hosting: Cloudflare Pages.
- Identity, database, storage, and row-level access control: Supabase.
- Source control and content versioning: GitHub.
- Integrations: Trello, HubSpot, and Notion, initially read-only.

These are approved architectural directions, not proof that external services have been provisioned or connected.

## First release

The first release focuses on:
1. Secure team authentication and member profiles.
2. Learner, trainer, and administrator dashboards.
3. The five-lesson Sales Support and CRM Fundamentals learning path.
4. Flashcards and practice questions.
5. Controlled formal assessments and trainer review.
6. Internal badges and a foundation for verifiable certificates.

Departmental learning paths and operational integrations follow after the core learning journey is tested.

## Repository structure

- `docs/` — product, architecture, security, and delivery documentation.
- `apps/web/` — learner and management web application.
- `supabase/` — database migrations, seed data, and configuration.
- `content/` — approved course content and learning resources.
- `.github/workflows/` — automated checks and deployment workflows.

## Development safety

- Do not commit secrets, API tokens, service-role keys, passwords, or real learner evidence.
- Do not connect production operational accounts during local scaffolding.
- Use synthetic learner data for development and tests.
- Apply database changes through reviewed migrations.
- Keep integration tokens server-side.
- Do not expose examination answer keys to learner-facing clients.
- Protect the main branch; develop features in dedicated branches.

## Status

Foundation scaffold created on `feature/platform-foundation`. The current dashboard is a static interface preview; authentication, database connectivity, live member data, and external integrations are not yet enabled.
