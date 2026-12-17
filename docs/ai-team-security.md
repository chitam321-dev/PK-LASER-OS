# PK LASER AI Team Security
1. All API routes require an active PK LASER OS session.
2. Users can access only their own tasks; admins can inspect all tasks and approvals.
3. Only admins can decide approvals.
4. Task context is untrusted data; models have no tools or credentials.
5. Runtime is analysis/draft only. No external messaging, publishing, payment, inventory write, business-data mutation or production deploy.
6. Approval decision records reviewer, time, note and SHA-256 payload digest. Approval does not execute the action.
7. Critical-risk tasks are read-only.
8. Production deployment is blocked by policy.
9. Secrets remain in server environment only.
10. Apply migration only to dedicated staging after backup/restore verification.
