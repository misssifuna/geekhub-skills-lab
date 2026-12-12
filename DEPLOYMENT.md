# Deployment Guide — GeekHub Skills Lab

This document records the deployment configuration and troubleshooting completed for the GeekHub Skills Lab repository.

The project is deployed as two separate services:

- **Frontend:** React + Vite on Cloudflare Pages.
- **API:** NestJS on Render.
- **Authentication and learning data:** Supabase.

> Deployment status: the API deployment and health check have been verified. The frontend has been deployed, but hosted Supabase authentication in the current Cloudflare Preview deployment has not yet passed verification. Database migrations are versioned in this repository; their application to the hosted Supabase project must be verified separately.

## 1. Deployment architecture

| Layer | Provider | Deployment |
|---|---|---|
| Learner frontend | Cloudflare Pages | `https://geekhub-skills-lab.pages.dev/` |
| NestJS API | Render | `https://geekhub-skills-lab.onrender.com` |
| API health check | Render | `https://geekhub-skills-lab.onrender.com/api/health` |
| Authentication and database | Supabase | Hosted Supabase project configured through environment variables |

The frontend currently calls Supabase directly for the authentication and learning-data operations implemented in the client. The NestJS API is a separately deployed service foundation and is not yet the middle tier for those application workflows.

## 2. Frontend deployment — Cloudflare Pages

### 2.1 Repository and build configuration

The Cloudflare Pages project is connected to the GitHub repository:

`misssifuna/geekhub-skills-lab`

The application source is in the `client/` directory. The Pages build configuration is:

| Setting | Value |
|---|---|
| Framework | Vite |
| Root directory | `client` |
| Build command | `npm run build` |
| Build output directory | `dist` |
| Production URL | `https://geekhub-skills-lab.pages.dev/` |

The build command runs the TypeScript project build and then creates the Vite production bundle.

### 2.2 Required environment variables

Configure the following variables in Cloudflare Pages under **Settings → Variables and Secrets**:

| Variable | Value |
|---|---|
| `VITE_SUPABASE_URL` | Base URL of the intended hosted Supabase project |
| `VITE_SUPABASE_PUBLISHABLE_KEY` | Publishable key belonging to that same Supabase project |

The URL must be the project base URL only, in this form:

```text
https://YOUR-PROJECT-REF.supabase.co
```

Do not append API paths such as `/rest/v1` or `/auth/v1/token`. The Supabase JavaScript client constructs the required endpoint paths itself.

The URL and publishable key must belong to the same Supabase project. Only a publishable/anon key may be exposed in the browser. Never place a service-role key or other secret in a `VITE_` variable.

Cloudflare Pages has separate **Production** and **Preview** deployment environments. Configure both environments when both production and preview builds need to connect to Supabase. A Preview deployment uses a deployment-specific hostname, for example:

`https://<deployment-id>.geekhub-skills-lab.pages.dev`

Changing Production variables alone does not guarantee that an existing Preview deployment will use them.

### 2.3 Deployment process

1. Push the intended application changes to the connected GitHub branch.
2. In Cloudflare Pages, confirm the project is connected to `misssifuna/geekhub-skills-lab`.
3. Confirm the root directory is `client`.
4. Confirm the build command is `npm run build` and the output directory is `dist`.
5. Configure the Supabase variables in the relevant Production and/or Preview environment.
6. Trigger a new deployment after changing build-time variables. Vite embeds `VITE_` variables into the frontend bundle at build time; saving a variable does not update an already-built deployment.
7. Wait for the deployment to complete, then open the exact deployment URL and perform a hard refresh.
8. Use browser Developer Tools → Network to confirm authentication requests go to the expected hosted Supabase project's `/auth/v1/token` endpoint.

### 2.4 Frontend deployment issue encountered

The first deployed login attempt showed a request to a local Supabase URL:

```text
http://127.0.0.1:54321/auth/v1/token
```

This showed that the deployed frontend bundle was using a local-development URL rather than the hosted project URL.

After the hosted project URL and publishable key were configured, subsequent requests reached the hosted Supabase project. The troubleshooting then identified two malformed endpoint forms:

```text
/rest/v1/auth/v1/token
/auth/v1/token/auth/v1/token
```

The client source at `client/src/lib/supabase.ts` was inspected and uses the environment variable directly:

```ts
const supabaseUrl = import.meta.env.VITE_SUPABASE_URL;
const supabasePublishableKey = import.meta.env.VITE_SUPABASE_PUBLISHABLE_KEY;

export const supabase = createClient(
  supabaseUrl,
  supabasePublishableKey,
  {
    auth: {
      autoRefreshToken: true,
      persistSession: true,
      detectSessionInUrl: true,
    },
  },
);
```

The source does not append an authentication path. The remaining investigation is therefore focused on the value injected into the deployed Preview build and the Preview environment configuration.

**Outstanding verification:** set `VITE_SUPABASE_URL` to the project base URL only in the Preview environment, confirm the matching publishable key, trigger a fresh Preview build, and verify that the request URL is exactly:

```text
https://YOUR-PROJECT-REF.supabase.co/auth/v1/token?grant_type=password
```

Then test sign-in using an account that exists in that hosted Supabase project's Auth user list. Local Supabase users do not automatically exist in a hosted project.

## 3. API deployment — Render

### 3.1 Service configuration

A Render Web Service was created for the same GitHub repository.

| Setting | Value |
|---|---|
| Service | `geekhub-skills-lab` |
| Repository | `misssifuna/geekhub-skills-lab` |
| Branch | `feature/learner-experience-prototype` |
| Root directory | `api` |
| Runtime | Node.js |
| Build command | `npm install && npm run build` |
| Start command | `npm run start:prod` |
| Public URL | `https://geekhub-skills-lab.onrender.com` |

The deployed build used Node.js 24.22.1.

### 3.2 Environment variables

The API reads the following deployment configuration:

| Variable | Purpose |
|---|---|
| `PORT` | Port supplied by the hosting platform; the application defaults to 3000 when absent |
| `CLIENT_ORIGIN` | Permitted browser origin for the frontend CORS policy |
| `OBSERVE_APP_KEY` | Optional observability integration credential |
| `OBSERVE_APP_SECRET` | Optional observability integration credential |

The configured frontend origin used for the Render CORS check was:

```text
https://geekhub-skills-lab.pages.dev
```

Set `CLIENT_ORIGIN` to the exact frontend origin required by the deployment. If Preview deployments also need to call the API, the CORS policy must be deliberately configured to allow the required Preview origin(s); do not assume that allowing the production hostname also allows every Preview hostname.

Observability credentials were not configured during the initial deployment. The NestJS Observe integration logged warnings that placeholder credentials were in use. This did not prevent the API from starting or serving its health endpoint.

### 3.3 Deployment process

1. Create a Render Web Service connected to `misssifuna/geekhub-skills-lab`.
2. Select the `feature/learner-experience-prototype` branch.
3. Set the root directory to `api`.
4. Set the build command to `npm install && npm run build`.
5. Set the start command to `npm run start:prod`.
6. Add `CLIENT_ORIGIN` with the intended frontend origin.
7. Deploy and inspect the build and runtime logs.
8. Confirm the service reaches the **Live** state.
9. Request the health endpoint and verify the JSON response.

### 3.4 API verification

The deployed health endpoint is:

```text
https://geekhub-skills-lab.onrender.com/api/health
```

The endpoint returns a response in this form:

```json
{
  "status": "ok",
  "service": "geekhub-skills-lab-api",
  "timestamp": "..."
}
```

The API has the global route prefix `/api`. The currently registered starter routes are:

- `GET /api`
- `GET /api/health`

The Render deployment reached the Live state and the health endpoint returned HTTP 200.

### 3.5 CORS verification

The NestJS bootstrap reads `CLIENT_ORIGIN` and configures CORS with credentials, the required HTTP methods, and the `Content-Type` and `Authorization` headers.

CORS was checked by sending a request with the deployed frontend origin:

```bash
curl -i \
  -H "Origin: https://geekhub-skills-lab.pages.dev" \
  https://geekhub-skills-lab.onrender.com/api/health
```

The response returned HTTP 200 and included:

```text
access-control-allow-origin: https://geekhub-skills-lab.pages.dev
access-control-allow-credentials: true
vary: Origin
```

This verifies the configured production-origin CORS response for the health endpoint. It does not verify every API route or Preview origin.

## 4. Supabase configuration and database deployment

### 4.1 Client configuration

The frontend Supabase client is initialised in:

`client/src/lib/supabase.ts`

It reads:

- `VITE_SUPABASE_URL`
- `VITE_SUPABASE_PUBLISHABLE_KEY`

A safe example file is provided at `client/.env.example`. For local development, copy it to `client/.env.local` and enter the appropriate project URL and publishable key. Do not commit `.env.local`.

Restart the Vite development server after changing local environment variables.

### 4.2 Database migrations

Database schema changes are versioned under:

`supabase/migrations/`

The repository also contains Supabase CLI configuration in `supabase/config.toml` and a seed file at `supabase/seed.sql`.

The migration files describe the intended database evolution, including profile/onboarding, access and role foundations, learning operations, pathways, and assessment foundations.

Before applying migrations to a hosted project:

1. Confirm that the Supabase project is the intended project for this application.
2. Review the migration files and the current remote schema.
3. Back up important hosted data and plan the migration window.
4. Apply migrations using the approved Supabase CLI/database workflow.
5. Verify the remote migration history, tables, functions, grants, and Row Level Security policies.
6. Test the application against the hosted database.

**Important:** a migration file committed to Git is not evidence that the migration has been applied to the hosted database. The hosted project's migration state still needs independent verification.

## 5. Deployment troubleshooting record

| Issue | Investigation / resolution |
|---|---|
| Frontend initially called `127.0.0.1:54321` | Identified as a stale/local Supabase URL embedded in the deployed frontend configuration. Hosted URL and key were configured in Pages. |
| Supabase returned `UNAUTHORIZED_INVALID_API_KEY` | The request reached a hosted project, but the API key was not accepted for that project. Confirm that the URL and publishable key are from the same Supabase project. |
| Auth request contained `/rest/v1/auth/v1/token` | Identified an incorrect URL path in the deployed configuration. The Supabase URL must be the project base URL only. |
| Auth request contained `/auth/v1/token/auth/v1/token` | The auth path was being included in the base URL and appended again by the Supabase client. Preview environment configuration and a fresh Preview build still need verification. |
| API CORS needed the deployed client origin | Added `CLIENT_ORIGIN` to Render and verified the production Pages origin in the health response headers. |
| NestJS Observe emitted credential warnings | The service started and health check passed; optional observability credentials were not configured. |

## 6. Production readiness checks

Complete these checks before treating the full application as production-ready:

- [x] Cloudflare Pages frontend deployment exists.
- [x] Render API deployment is Live.
- [x] Render API health endpoint returns HTTP 200.
- [x] Production frontend origin is reflected in the API CORS response.
- [ ] Preview and Production Supabase environment variables are correct and consistent.
- [ ] Deployed Supabase sign-in and sign-out have been tested successfully.
- [ ] Password recovery and redirect URLs have been verified against the deployed frontend.
- [ ] Hosted database migration history and RLS policies have been verified.
- [ ] Critical application workflows have been tested end-to-end against hosted services.
- [ ] Automated unit and e2e coverage for the riskiest business logic is complete.
- [ ] Preview-origin CORS requirements have been reviewed if Preview builds are used for testing.

## 7. Operational notes

- Cloudflare Pages builds frontend assets at build time. Redeploy after changing `VITE_` variables.
- Render may spin down an inactive free web service; the first request after inactivity can take longer while it starts.
- Keep secrets in the hosting provider's environment-variable settings, not in Git.
- Check the deployment's branch and commit SHA when verifying that a live site matches the submitted source.
- Do not describe the API as implementing learning, assessment, or administration business logic until those workflows have been built and tested in the API.
