# PK LASER OS Copilot — first read-only API

Endpoint: `POST /api/ai/copilot`

## Behavior
- Requires a valid PK LASER OS session cookie for any recognized role (admin, sales, technical).
- Accepts JSON `{"question":"..."}`; rejects declared request bodies over 20,000 bytes before parsing, then trims and caps the question at 4,000 characters.
- Calls the Experiential OpenAI-compatible Chat Completions endpoint at `https://api.experientiallabs.ai/v1/chat/completions` using the server-side `EXPLABS_API_KEY` and fixed model `gpt-6.3-astra:free`.
- Uses non-streaming completion mode, a 25-second timeout, and a 1,200-token output cap. No tools are exposed to the model in this Copilot endpoint.
- Returns `mode: "read_only_copilot"`, the model id, and provider-reported prompt/completion/total token usage. Provider error bodies and credentials are not returned to the client.
- The endpoint does not read or write business data, send messages, or execute actions.
- If the server-side key is absent, returns HTTP 503 rather than pretending an AI answer was generated.

## Environment setup
Configure `EXPLABS_API_KEY` only in the server-side Preview environment first. Create the key in Experiential Settings → API Keys. Do not paste it into chat, commit it to source control, put it in `.env.example`, or expose it to browser code.

## Example request
```http
POST /api/ai/copilot
Content-Type: application/json
Cookie: pk_session=<valid-session>
```
```json
{"question":"Hãy lập checklist chẩn đoán máy laser cắt không đứt, nêu rõ dữ liệu cần hỏi thêm và các bước an toàn."}
```

## Limitations and next gates
- This is not retrieval-augmented generation (RAG): no internal manuals, tickets, machine records, CRM or inventory are connected.
- The authenticated chat UI is available at `/ai`. There is still no durable per-user rate limiter or cost ledger; apply gateway quotas and deployment-level rate limiting before broad rollout.
- API availability, actual model responses, authorization, token usage, cost, and timeout behavior must be verified in Preview after the Experiential key is configured.
- Do not configure Production secrets or deploy to Production as part of this increment.
