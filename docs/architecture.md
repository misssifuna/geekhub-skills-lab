# GeekHub Skills Lab — Architecture

## Status
Approved direction; implementation baseline for the first release.

## System boundaries
Skills Lab is a standalone application. It is not part of the Library Management System and must not reuse that application's database, authentication project, or production credentials.

## Logical architecture
1. React + TypeScript + Vite web application.
2. Cloudflare Pages for static frontend hosting.
3. Supabase Auth for team identity.
4. Supabase PostgreSQL for profiles, departments, courses, progress, assessments, credentials, and audit records.
5. Supabase Storage for approved learning resources and restricted assessment evidence.
6. Supabase Edge Functions for privileged server-side workflows and external integrations.
7. GitHub for source code, course source files, migration history, and CI.

## Core system of record
Skills Lab owns:
- Member learning profiles and department assignments.
- Course enrolments and lesson progress.
- Practice activity records.
- Formal assessment definitions, attempts, responses, and reviews.
- Practical assessment outcomes.
- Badge awards and certificate status.

External systems remain authoritative for their own operational data:
- Trello: cards, boards, task ownership, and task status.
- HubSpot: CRM contacts, companies, deals, activities, and representative properties.
- Notion: individual assignment pages and their content.

Skills Lab should initially store external references and limited permitted status metadata, not replicate entire external systems.

## Initial application areas
- Authentication and account recovery.
- Learner dashboard.
- Course catalogue and learning path.
- Lesson reader and resources.
- Flashcards and practice questions.
- Formal assessment experience.
- Trainer review workspace.
- Administrator and department management.
- Badges and certificate verification.

## Integration pattern
All external API calls must be server-side. Browser clients must never receive private integration tokens. Each integration should use the narrowest available scopes, explicit member mappings, request logging, and retry-safe synchronisation.

Initial integration mode is read-only. Do not create, move, update, or delete Trello cards; do not modify HubSpot records; and do not edit Notion pages without a separately approved workflow.

## Deployment environments
- Local development: synthetic data and local environment variables.
- Preview: isolated test configuration and synthetic data.
- Production: separate Supabase project and Cloudflare deployment, enabled only after security review.

## Architectural decisions
- Use Supabase Auth identities linked to a private member profile.
- Enforce record-level permissions with PostgreSQL Row Level Security.
- Keep assessment answer keys out of learner-readable tables and API responses.
- Use immutable attempt records; corrections are appended as reviews or audit events.
- Version published learning content and assessment definitions.
- Keep credentials and private assessment evidence inaccessible to public storage.
- Use a dedicated public verification endpoint that reveals minimal certificate information.

## Deferred decisions
- Whether a separate NestJS API is warranted.
- Whether to adopt a formal digital credential standard.
- Whether advanced remote proctoring is appropriate.
- Whether to add offline lesson support.
