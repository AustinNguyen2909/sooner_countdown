# BE_005-api-service: decisions

Project-wide decisions are in [`docs/DECISIONS.md`](../../DECISIONS.md).

| # | Decision | Why | Rejected | Date |
|---|---|---|---|---|
| 1 | Service scope = billing webhook, share create/join, push fan-out, account deletion | These need secrets, service role or CSPRNG + shared rate limit; RLS covers the rest | Full NestJS write path and sync API | 2026-10-27 |
| 2 | **Open:** TypeScript/NestJS vs Go | Load (~1k concurrent users) does not decide it; DB connections do. TS shares types with the Next.js admin console; Go is cheaper to host | — | 2026-10-27 |
