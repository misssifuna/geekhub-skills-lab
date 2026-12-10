# AI marking provider and workflow

The API contains a server-side Hugging Face marking adapter and an authenticated formal-assessment marking endpoint.

## Environment

Set these variables in the API runtime (Render for production):

- `SUPABASE_URL`: project URL.
- `SUPABASE_ANON_KEY` (or `SUPABASE_PUBLISHABLE_KEY`): used only to validate the learner's Supabase access token.
- `SUPABASE_SERVICE_ROLE_KEY`: server-side Supabase secret API key (`sb_secret_...`) used in the `apikey` header. A legacy `service_role` JWT may also be used here for backward compatibility.
- `SUPABASE_SERVICE_ROLE_JWT`: required when `SUPABASE_SERVICE_ROLE_KEY` is an `sb_secret_...` key. Set this to the legacy `service_role` JWT from the project's **Legacy API Keys** section; it is used only in the `Authorization: Bearer` header. Do not put an `sb_secret_...` value in this variable.
- `HF_TOKEN`: a fine-grained Hugging Face token with the **Make calls to Inference Providers** permission.
- `HF_MODEL`: exact model identifier supported by the Hugging Face Inference Providers account.
- `HF_INFERENCE_URL` (optional): defaults to `https://router.huggingface.co/v1/chat/completions`.
- `CLIENT_ORIGIN`: the deployed learner-app origin allowed by API CORS.

Never put service-role or Hugging Face tokens in Vite/client variables, source control, learner-visible settings, or request bodies. Use Render secrets for production. Supabase opaque `sb_secret_...` keys are not JWTs: keep them in `apikey`, and use the legacy `service_role` JWT separately in `Authorization`.

## Endpoint

`POST /api/ai-marking/attempts/:attemptId/mark`

Requires the learner's Supabase access token in the Authorization Bearer header. The API validates the token with Supabase Auth and confirms that the attempt belongs to that learner before using its server-side credentials.

The workflow currently supports submitted **FORMAL** attempts containing manually marked short-answer questions. It queues eligible submitted attempts into the existing `AWAITING_REVIEW` state using the dedicated non-login AI assessor identity, creates an AI evaluation, obtains proposed marks and feedback from Hugging Face, records each proposal, and completes the evaluation.

AI output remains a proposal. It does not approve marks, write final assessment results, award competencies, or release learner results. An authorised human trainer must use the existing approval workflow. Practical assessments and capstone projects remain on the human-review path.

## Provider contract

`HuggingFaceMarkingService.mark()` accepts assessment instructions, one question, the learner's response, a maximum score and optional marking criteria. It requests JSON-only feedback and validates the provider response and score range before returning it. The adapter has a 60-second timeout.

## Current integration boundary

The learner formal-assessment screen now calls this endpoint after a successful submission, displays the marking state, and offers a retry when the API/provider fails. The API uses the published assessment-version instructions and saved per-question marking criteria when available; it rejects a rubric whose criterion maximums do not match the question score. Production execution still requires the server secrets above and the client's `VITE_API_URL` to be configured. No existing learner results or feedback are modified by this workflow.
