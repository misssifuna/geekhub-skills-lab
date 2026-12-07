# AI marking provider configuration

The API now contains a server-side Hugging Face marking adapter.

## Environment

Set these variables in the API runtime (Render for production):

- `HF_TOKEN`: Hugging Face access token with permission to use the selected inference model.
- `HF_MODEL`: the exact model identifier supported by the Hugging Face Inference Providers account.
- `HF_INFERENCE_URL` (optional): defaults to `https://router.huggingface.co/v1/chat/completions`.

Never put the token in Vite/client environment variables, source control, learner-visible settings, or request bodies. Use a Render secret for production.

## Adapter contract

`HuggingFaceMarkingService.mark()` accepts assessment instructions, one question, the learner's response, a maximum score and optional marking criteria. It requests JSON-only feedback and validates the provider response, including the score range, before returning it.

The adapter has a 60-second request timeout and returns a server error if the provider is unavailable, returns malformed output, or gives an invalid score. It does not write assessment records or publish results.

## Workflow integration status

This is the provider layer only; it is not yet exposed as a learner endpoint. The database's existing AI evaluation RPCs deliberately require a verified trainer identity and pathway-review permission, even when invoked with the service role. The learner-facing endpoint must therefore be connected to a trusted, authorised assessment workflow rather than accepting a learner-supplied actor ID or bypassing those checks.

Capstone work must remain on the human-assessment path. No existing learner results or feedback are modified by this provider adapter.
