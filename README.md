# GeekHub Skills Lab

**An internal digital learning library and competency-development platform for GeekHub Solutions.**

## Reviewer quick links

| What to inspect | Link |
|---|---|
| Live learner application | [Cloudflare Pages](https://geekhub-skills-lab.pages.dev/) |
| API service | [Render](https://geekhub-skills-lab.onrender.com) |
| API health endpoint | [Health check](https://geekhub-skills-lab.onrender.com/api/health) |
| Deployment configuration and known issues | [Deployment guide](./DEPLOYMENT.md) |
| Contribution and AI-assistance disclosure | [Contributions](./CONTRIBUTIONS.md) |
| Application screenshots | [Screenshots and visual evidence](./docs/screenshots/README.md) |
| Frontend automated tests | [Client test files](./client/src/lib/) |
| API unit tests | [API source and unit tests](./api/src/) |
| API end-to-end tests | [API e2e tests](./api/test/) |
| Continuous integration workflow | [GitHub Actions CI](./.github/workflows/ci.yml) |
| Implementation status and database migration reconciliation | [Implementation status](./docs/implementation-status-and-migration-reconciliation.md) |
| Stage 6–7 assessment architecture | [Architecture](./docs/stage-6-7-architecture.md) |

**Review note:** the frontend is deployed, but hosted Supabase sign-in on the current Preview deployment remains unverified. The NestJS API is a separately deployed foundation, not yet the application middle tier for learner workflows. The live API health check does not establish that every application workflow is production-ready.

GeekHub Skills Lab gives GeekHub team members a structured environment to learn, practise, demonstrate, and progressively develop the skills required for their roles. It connects professional learning with the practical capabilities needed to deliver GeekHub's services and participate effectively in the remote-work industry.

The platform begins with **CRM Fundamentals and Sales Support** and is designed to grow into a wider learning library covering operational, digital, and technical disciplines.

## Project purpose and vision

GeekHub Solutions works across areas including sales support, market research, virtual assistance, digital operations, and software development. Skills Lab is intended to make the team's internal learning more consistent, practical, and measurable.

It brings together:

- structured learning pathways, courses, modules, and lessons;
- practical exercises, assignments, and knowledge checks;
- learner enrolment and progress tracking;
- trainer and administrator oversight;
- evidence of applied skills and competency review; and
- achievements and badges that recognise learning progress and demonstrated competencies.

The platform is primarily intended for **GeekHub's internal team development**. Its wider industry orientation is deliberate: team members should build marketable skills that are useful in real remote-work roles and in the services GeekHub delivers.

The first published learning pathway is **CRM Fundamentals and Sales Support**. The repository also contains the source curriculum for **Professional Data Annotation and AI Data Operations**: ten modules and 96 lesson files. That curriculum is maintained as version-controlled course content; it should not be mistaken for a second pathway already published in the live learner application.

## Inspiration and development journey

GeekHub Skills Lab grew from the combination of practical software-development experience and an evolving interest in better digital learning environments.

The Full-Stack Software Engineering programme at **Power Learn Project (PLP)** provided an important foundation. Building a Library Management System introduced practical experience with application architecture, relational data, backend services, and frontend workflows. That work demonstrated how a structured digital system can organise resources and make them easier to access and manage.

A subsequent **hackathon marathon**, during which we worked on improving an Azure learning environment, expanded the idea beyond resource management. It prompted further thinking about how a digital environment could support guided learning and skills development.

Skills Lab brings those lessons into GeekHub's own context: an internal platform where team members can access role-relevant learning, practise new skills, track progress, and work towards recognised competencies.

## Core learning experience

| Capability | Purpose |
|---|---|
| Learning pathways | Organise courses around roles and professional-development goals |
| Modules and lessons | Break learning into manageable, progressive units |
| Practical learning | Reinforce concepts through exercises, practice questions, and assignments |
| Learner progress | Track enrolment and lesson activity |
| Trainer oversight | Support review, feedback, and guidance |
| Competency development | Connect learning evidence to skills the team needs to demonstrate |
| Achievements and badges | Recognise progress and competencies through visible milestones |
| Team administration | Support member profiles, roles, departments, and learning administration |

## Current implementation

The repository contains working application code alongside features that remain under development. The status below distinguishes implemented functionality from interface scaffolding and planned work.

| Area | Current status |
|---|---|
| React learner application | Implemented; responsive application shell and navigation |
| Supabase authentication | Client-side sign-in, sign-out, password recovery, and password update are implemented; deployed Preview configuration still needs correction |
| Member profiles and access state | Implemented against Supabase profile and role-assignment data |
| Member administration | Member directory, search, profile details, role and department information, and administrative role actions are implemented in the client |
| Learning catalogue | Supabase-backed pathway, module, and lesson retrieval is implemented |
| Enrolment and learner progress | Enrolment/progress retrieval and lesson start/complete RPC calls are implemented |
| CRM learning practice | Initial flashcards, practice questions, and practical assignment examples are included in the learner interface |
| Learning administration | Data retrieval for pathways, departments, enrolments, competencies, achievements, and learner progress is implemented; further management workflows remain in progress |
| Assignment administration | Interface sections are present; assignment templates, allocations, and live operational metrics are not yet connected |
| Trainer feedback and competency review | Part of the planned learning workflow; end-to-end review, scoring, and approval workflows require further completion and verification |
| NestJS API | Deployed foundation with `GET /api` and `GET /api/health`; product workflows are not yet integrated into the API |
| Automated tests | Frontend and API unit test suites exist, with an API e2e test foundation; comprehensive coverage for critical learning, access-control, and competency workflows remains outstanding |

**Deployment status:** The frontend is deployed on Cloudflare Pages and the API is deployed on Render. The deployed Preview frontend has required Supabase Auth environment-configuration correction, and successful live sign-in has not yet been verified. The API health endpoint is independently reachable. Deployment availability should not be interpreted as proof that every learner or administrative workflow is production-ready.

## Technology stack

### Frontend
- React 19
- TypeScript
- Vite 7
- React Router
- Supabase JavaScript client
- Lucide React icons

### Backend
- NestJS 12
- TypeScript
- Node.js
- NestJS platform-express
- Jest and Supertest for the API test foundation

### Data and infrastructure
- Supabase Auth, PostgreSQL, and Row Level Security (RLS)
- Supabase SQL migrations
- Cloudflare Pages for the frontend
- Render for the NestJS API
- Git and GitHub for version control and project history

The current frontend uses the Supabase client directly for implemented authentication and learning-data operations. The NestJS service is a separate deployed API foundation; it is not yet an integrated middle tier for those workflows.

## Architecture and repository structure

The project separates the learner-facing React application, the NestJS API foundation, and the Supabase database configuration and migrations.

```text
geekhub-skills-lab/
├── api/
│   ├── src/                 # NestJS application, health endpoint and unit tests
│   └── test/                # API end-to-end tests
├── client/
│   ├── src/
│   │   ├── components/      # Authentication, onboarding and admin components
│   │   ├── contexts/        # Authentication and member context
│   │   └── lib/             # Supabase client, learning operations and tests
│   ├── .env.example         # Frontend environment variable template
│   └── package.json
├── supabase/
│   ├── migrations/          # Versioned database migrations
│   ├── config.toml
│   └── seed.sql
├── docs/
│   ├── courses/
│   │   └── data-annotation/ # Ten-module source curriculum (96 lesson files)
│   ├── screenshots/         # Six genuine application screenshots and index
│   └── *.md                 # Architecture, implementation and deployment records
├── CONTRIBUTIONS.md
├── DEPLOYMENT.md
└── README.md
```

## Getting started

### Prerequisites

- Node.js (Node 24 was used during project development)
- npm
- A Supabase project for authentication and database operations
- Git

### 1. Clone the repository

```bash
git clone https://github.com/misssifuna/geekhub-skills-lab.git
cd geekhub-skills-lab
```

The active development branch used for this capstone work is:

```text
feature/learner-experience-prototype
```

### 2. Configure and run the frontend

```bash
cd client
npm install
cp .env.example .env.local
```

Set the following values in `client/.env.local`:

```env
VITE_SUPABASE_URL=https://YOUR-PROJECT-REF.supabase.co
VITE_SUPABASE_PUBLISHABLE_KEY=YOUR_SUPABASE_PUBLISHABLE_KEY
```

Use the project URL and publishable key from the **same Supabase project**. The URL must be the project base URL only; do not append `/rest/v1`, `/auth/v1`, or an individual endpoint.

Start the Vite development server:

```bash
npm run dev
```

Vite normally serves the application at `http://localhost:5173`.

### 3. Configure and run the API

In a second terminal:

```bash
cd api
npm install
npm run start:dev
```

The API listens on the configured `PORT` (3000 by default). Its global route prefix is `/api`.

Available starter endpoints:

- `GET http://localhost:3000/api` — starter response.
- `GET http://localhost:3000/api/health` — API health status.

For a deployed API, configure `CLIENT_ORIGIN` to the frontend origin so the API's CORS policy permits the deployed client. Observability credentials are optional for the current starter service; do not commit them to source control.

### 4. Database setup

The repository contains versioned SQL migrations under `supabase/migrations/` and Supabase project configuration under `supabase/config.toml`.

Review migrations before applying them to a Supabase project. Apply them using the Supabase CLI or the project's approved database deployment process. Check the hosted database's migration state independently; the presence of migration files in Git does not prove that they have been applied to a remote project.

## Implementation status and migration history

The current implementation findings, hosted Supabase migration-history comparison, known version mismatches, and release boundaries are recorded in [Implementation Status and Migration Reconciliation](./docs/implementation-status-and-migration-reconciliation.md). Review that report before attempting to apply or reconcile hosted database migrations. Do not infer that a migration file is pending or applied from its presence in Git alone.

## Useful development commands

Run frontend commands from `client/`:

| Command | Purpose |
|---|---|
| `npm run dev` | Start the Vite development server |
| `npm run build` | Run TypeScript project builds and create the production frontend bundle |
| `npm run typecheck` | Run TypeScript checks |
| `npm run lint` | Run ESLint |
| `npm test` | Run frontend unit tests |

Run API commands from `api/`:

| Command | Purpose |
|---|---|
| `npm run start:dev` | Start the NestJS API in watch mode |
| `npm run build` | Build the API |
| `npm test` | Run API unit tests |
| `npm run test:e2e` | Run API end-to-end tests |
| `npm run test:cov` | Run API tests with coverage |

The existing API tests exercise the health-controller response contract and the prefixed routes (`/api` and `/api/health`). These tests protect the API foundation; they do not yet provide comprehensive coverage of the highest-risk product rules. The NestJS API does not currently implement the client-side authentication, role administration, enrolment, lesson-progress, or competency-review workflows, so those behaviours should not be described as API-tested.

**CI scope:** The current [GitHub Actions workflow](./.github/workflows/ci.yml) runs frontend linting, tests, type checking, and build, plus API linting, unit tests, and build. It does not currently run the API end-to-end test command. The e2e test location and local command are provided above so reviewers can inspect and run that suite separately.

## Deployed services

| Service | URL | Notes |
|---|---|---|
| Frontend | https://geekhub-skills-lab.pages.dev/ | Cloudflare Pages deployment; hosted authentication configuration still requires verification |
| API | https://geekhub-skills-lab.onrender.com | Render deployment |
| API health | https://geekhub-skills-lab.onrender.com/api/health | Returns service health information |

The API health endpoint confirms that the API process is reachable; it does not imply that frontend authentication or all learning workflows are fully integrated. See [DEPLOYMENT.md](./DEPLOYMENT.md) for deployment configuration and troubleshooting.

## Screenshots

The following genuine application screenshots are committed in [docs/screenshots](./docs/screenshots/README.md). They provide visual evidence of the current prototype interfaces; they do not imply that every displayed workflow is fully integrated or production-ready.

### Member dashboard
![GeekHub Skills Lab member dashboard](./docs/screenshots/member-dashboard.PNG)

### Learning pathways
![GeekHub Skills Lab learning pathways](./docs/screenshots/learning-pathways.PNG)

### Lesson experience
![GeekHub Skills Lab lesson experience](./docs/screenshots/lesson-experience.PNG)

### Assessment interface
![GeekHub Skills Lab assessment interface](./docs/screenshots/assessment-interface.PNG)

### Feedback and review
![GeekHub Skills Lab feedback and review interface](./docs/screenshots/feedback-review.PNG)

### Badges and achievements
![GeekHub Skills Lab badges and achievements interface](./docs/screenshots/badges-achievements.PNG)

Screenshots must not contain passwords, access tokens, private learner information, or other secrets. The screenshot index provides the complete set of visual evidence.

## Security and development practices

- Only use a Supabase publishable key in browser-exposed `VITE_` variables.
- Never place a Supabase service-role key, database password, or other secret in frontend code or commit it to Git.
- Keep local environment files out of version control.
- Enforce access to protected records with database policies; frontend role-based navigation is not a replacement for server/database authorisation.
- Use test accounts and synthetic learner data during development.
- Review database migrations before applying them to a hosted project.
- Keep the main branch protected and use feature branches for ongoing work.

## Project direction

GeekHub Skills Lab is an evolving internal learning and professional-development platform. The initial CRM Fundamentals and Sales Support collection establishes a foundation that can be extended to additional departments and technical disciplines. Over time, the platform is intended to connect learning activity, practical evidence, trainer feedback, and competency recognition more closely.

The project is considered ready for wider operational use only when the documented repository, tested workflows, database state, and deployed application agree.
