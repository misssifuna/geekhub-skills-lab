# GeekHub Skills Lab

**A digital learning library and competency-development workspace for GeekHub Solutions.**

GeekHub Skills Lab is being developed to give GeekHub team members a structured place to learn, practise, demonstrate, and progressively develop the skills required for their roles. It begins with **CRM Fundamentals and Sales Support** and is designed to grow into a wider professional learning library.

The project is maintained as a full-stack learning platform, with a React learner experience, Supabase-backed identity and learning data, and a NestJS API foundation.

## Project vision

GeekHub's work spans sales support, research, virtual assistance, digital operations, and software development. Skills Lab is intended to make internal learning more consistent and measurable by connecting:

- structured learning pathways, modules, and lessons;
- practical exercises and knowledge checks;
- learner progress and evidence of applied skills;
- trainer and administrator oversight; and
- competency decisions that can support internal recognition.

The first learning collection is **CRM Fundamentals / Sales Support**. Future collections may include cloud and Azure fundamentals, data annotation and AI data operations, software engineering, and other role-specific capabilities.

## Current implementation

The repository contains working application code as well as areas that remain under development. The status below distinguishes implemented functionality from interface scaffolding and planned work.

| Area | Current status |
|---|---|
| React learner application | Implemented; responsive application shell and navigation |
| Supabase authentication integration | Implemented in the client (sign-in, sign-out, password recovery and password update); deployed Preview authentication configuration currently needs correction |
| Member profiles and access state | Implemented against Supabase profile and role-assignment data |
| Member administration | Member directory, search, profile details, role and department information, and administrative role actions are implemented in the client |
| Learning catalogue | Supabase-backed pathway, module, and lesson retrieval is implemented |
| Enrolment and learner progress | Enrolment/progress retrieval and lesson start/complete RPC calls are implemented |
| CRM learning practice | Initial flashcards, practice questions, and practical assignment examples are included in the learner interface |
| Learning administration | Data retrieval for pathways, departments, enrolments, competencies, achievements, and learner progress is implemented; further management workflows remain in progress |
| Assignment administration | Interface sections are present; assignment templates, allocations, and live operational metrics are not yet connected |
| Trainer feedback and competency review | Part of the planned learning workflow; end-to-end review, scoring, and approval workflows still require completion and verification |
| NestJS API | Deployed foundation with `GET /api` and `GET /api/health`; business workflows are not yet integrated into the API |
| Automated tests | Starter API unit and e2e tests exist; comprehensive tests for critical learning, access-control, and competency workflows remain outstanding |

**Important deployment note:** the frontend is deployed on Cloudflare Pages and the API is deployed on Render. At the time of this README update, the deployed Preview frontend is still producing a malformed Supabase Auth request because its Preview environment URL configuration is not yet correct. A successful live sign-in has therefore not been verified. The API health endpoint is independently reachable. Do not interpret deployment availability as proof that every user workflow is production-ready.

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
- Jest and Supertest for the existing API test foundation

### Data and infrastructure
- Supabase Auth, PostgreSQL, and Row Level Security (RLS)
- Supabase SQL migrations
- Cloudflare Pages for the frontend
- Render for the NestJS API
- GitHub for source control and project history

The current frontend uses the Supabase client directly for the implemented authentication and learning-data operations. The NestJS service is a separate deployed API foundation; it is **not yet** an integrated middle tier for those workflows.

## Repository structure

```text
geekhub-skills-lab/
├── api/
│   ├── src/                 # NestJS application, health endpoint and unit tests
│   └── test/                # API end-to-end tests
├── client/
│   ├── src/
│   │   ├── components/      # Authentication, onboarding and admin components
│   │   ├── contexts/         # Authentication and member context
│   │   └── lib/             # Supabase client and learning data operations
│   ├── .env.example         # Frontend environment variable template
│   └── package.json
├── supabase/
│   ├── migrations/          # Versioned database migrations
│   ├── config.toml
│   └── seed.sql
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

Review the migrations before applying them to a Supabase project. Apply them using the Supabase CLI or the project's approved database deployment process. The hosted database's migration state must be checked independently; the presence of migration files in Git does not prove that they have been applied to a remote project.

## Useful development commands

Run frontend commands from `client/`:

| Command | Purpose |
|---|---|
| `npm run dev` | Start the Vite development server |
| `npm run build` | Run TypeScript project builds and create the production frontend bundle |
| `npm run typecheck` | Run TypeScript checks |
| `npm run lint` | Run ESLint |

Run API commands from `api/`:

| Command | Purpose |
|---|---|
| `npm run start:dev` | Start the NestJS API in watch mode |
| `npm run build` | Build the API |
| `npm test` | Run API unit tests |
| `npm run test:e2e` | Run API end-to-end tests |
| `npm run test:cov` | Run API tests with coverage |

The API test suite currently checks the health-controller response contract and exercises the deployed route structure (`/api` and `/api/health`). These tests protect the API foundation, but they do not yet cover the highest-risk product rules. The NestJS API does not currently implement the client-side authentication, role administration, enrolment, lesson-progress, or competency-review workflows, so those behaviours cannot honestly be claimed as API test coverage. Add focused tests when those rules are implemented in an appropriate service or backend boundary.

## Deployed services

| Service | URL | Notes |
|---|---|---|
| Frontend | https://geekhub-skills-lab.pages.dev/ | Cloudflare Pages deployment; live authentication configuration is still being corrected |
| API | https://geekhub-skills-lab.onrender.com | Render deployment |
| API health | https://geekhub-skills-lab.onrender.com/api/health | Returns service health information |

The API health endpoint confirms that the API process is reachable; it does not imply that the frontend's Supabase authentication or all learning workflows are fully integrated. See [DEPLOYMENT.md](./DEPLOYMENT.md) for deployment configuration and troubleshooting.

## Screenshots\n\nThe [`docs/screenshots/`](./docs/screenshots/) directory is reserved for genuine application screenshots. Screenshots will be added after capture and review; none are represented by placeholders. Once added, this section will be updated with selected images and descriptive alt text.\n\n## Security and development practices

- Only use a Supabase publishable key in browser-exposed `VITE_` variables.
- Never place a Supabase service-role key, database password, or other secret in frontend code or commit it to Git.
- Keep local environment files out of version control.
- Enforce access to protected records with database policies; frontend role-based navigation is not a replacement for server/database authorisation.
- Use test accounts and synthetic learner data during development.
- Review database migrations before applying them to a hosted project.
- Keep the main branch protected and use feature branches for ongoing work.

## Capstone delivery checklist

The capstone repository is being prepared against the submission requirements. These are the outstanding evidence and delivery items to complete before describing the project as fully assessed and production-ready:

- [x] Document the product purpose, current architecture, stack, local setup, and deployed service URLs.
- [x] Maintain separate frontend and API applications in the repository.
- [x] Deploy the frontend and API services.
- [ ] Resolve and verify hosted Supabase authentication on the deployed frontend.
- [ ] Verify the required Supabase migrations and policies against the target hosted database.
- [ ] Complete the critical learner, trainer, and administrator workflows.
- [x] Add unit and e2e tests for the current API health contract and prefixed routes.
- [ ] Add meaningful coverage for access-control, learning-progress, and competency-review rules when those workflows are implemented behind a testable application boundary.
- [ ] Complete `DEPLOYMENT.md` with the actual deployment steps and issues encountered.
- [ ] Complete `CONTRIBUTIONS.md` with one evidence-based entry per team member.

## Project direction

GeekHub Skills Lab is intended to become a progressive digital library for GeekHub's internal learning and professional development. The initial CRM Fundamentals collection establishes the foundation; future collections can extend the same learning and competency model to additional departments and technical disciplines.

The project will be considered complete only when the documented repository, tested workflows, database state, and deployed application agree.
