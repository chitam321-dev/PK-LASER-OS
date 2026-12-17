# PK LASER AI Team Foundation
## Architecture
Additive module in existing Next.js + PostgreSQL/Neon + Drizzle application. Does not replace AI Copilot or the separate Cloudflare/D1 production-foundation PR.
## Agents
Leader routes and synthesizes; Sales handles lead/product/quote drafts; Technical provides CNC laser fault hypotheses and safe tests; Marketing drafts content; Operations analyzes inventory/KPI/workflow; R&D supports engineering calculations and design review.
## Runtime
Uses existing server-side Experiential-compatible gateway config (EXPLABS_API_KEY) and model id. No tools or credentials are exposed to the model. Runtime is analysis/draft only.
## API
- GET/POST /api/ai/team/tasks: list authorized tasks / create task.
- POST /api/ai/team/runs: dispatch up to three specialists then Leader synthesis.
- GET/POST /api/ai/team/approvals: admin approval queue / propose side-effect request.
- POST /api/ai/team/approvals/:approvalId: admin approve/reject record.
## Approval boundary
Approval decisions are bound to SHA-256 payload hash. This increment records approvals only; it does not execute messages, publishing, payments, inventory operations, business-data changes or production deployments. Production deployment is blocked.
## Database
Migration 0004 is additive and references existing users. Apply only to dedicated staging Neon after backup and restore verification.
## Limits
Synchronous bounded execution; use durable worker before long-running production. Memory tables provisioned; retrieval/embeddings not enabled. Routing is deterministic keyword routing and needs evaluation on real Vietnamese tasks.
