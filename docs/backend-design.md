# Sooner — Backend Design (thin hybrid)

**Version:** 2.0
**Date:** 2026-10-27
**Status:** Draft for engineering review
**Changes in 2.0:** rewritten for the thin hybrid adopted in
[`DECISIONS.md`](DECISIONS.md) #1. The client reads and writes Postgres
directly through PostgREST under row-level security, which is the enforcement
point again. A small API service owns only what RLS cannot express: the
RevenueCat webhook, share create and join, push fan-out and account deletion.
Removed: the sync API, the server-side merge, the idempotency layer, the
feedback endpoint and signed upload URLs. **Every section number from v1.1 is
kept**, so the `§` references in code, migrations and other docs still resolve;
a section whose topic no longer exists says so and points to its replacement.
v1.1 is in git history.

**Scope:** The backend as a whole: the Postgres schema and its policies, the
API service, their contracts with the Flutter client, and third-party
integrations.

This document is self-contained. It restates the parts of the product's data
model and time semantics that constrain the backend. You do not need to read
the client design documents to work on it.

## Where the content lives

This document was split on 2026-10-27. Its content moved verbatim into the files below:
general sections into [`backend-design/`](backend-design/), feature-specific sections into
the matching [`features/`](features/README.md) folder. **Section numbers are unchanged**, so
every `§` reference to `backend-design.md` in code and other docs resolves through this table.

| § | Section | File |
|---|---|---|
| §1 | **Purpose and Audience** | [`backend-design/overview.md`](backend-design/overview.md) |
| §1.1 | The one thing to understand before reading further | [`backend-design/overview.md`](backend-design/overview.md) |
| §2 | **System Overview** | [`backend-design/overview.md`](backend-design/overview.md) |
| §2.1 | What each component owns | [`backend-design/overview.md`](backend-design/overview.md) |
| §2.2 | Request topology | [`backend-design/overview.md`](backend-design/overview.md) |
| §2.3 | Non-negotiable architectural rules | [`backend-design/overview.md`](backend-design/overview.md) |
| §3 | **Technology Decisions** | [`backend-design/technology.md`](backend-design/technology.md) |
| §3.1 | Why typed SQL and not an ORM | [`backend-design/technology.md`](backend-design/technology.md) |
| §4 | **Project Structure** | [`backend-design/project-structure.md`](backend-design/project-structure.md) |
| §5 | **Data Model** | [`features/BE_002-database/backend-design.md`](features/BE_002-database/backend-design.md) |
| §5.1 | The critical modelling decision: floating versus absolute time | [`features/BE_002-database/backend-design.md`](features/BE_002-database/backend-design.md) |
| §5.2 | `events` | [`features/BE_002-database/backend-design.md`](features/BE_002-database/backend-design.md) |
| §5.3 | `next_occurrence_utc` is written by the client, never derived here | [`features/BE_002-database/backend-design.md`](features/BE_002-database/backend-design.md) |
| §5.4 | `recurrence` | [`features/BE_002-database/backend-design.md`](features/BE_002-database/backend-design.md) |
| §5.5 | Working days | [`features/BE_002-database/backend-design.md`](features/BE_002-database/backend-design.md) |
| §5.6 | Supporting tables | [`features/BE_002-database/backend-design.md`](features/BE_002-database/backend-design.md) |
| §5.7 | The free-tier tag cap is a client rule, not a server one | [`features/BE_002-database/backend-design.md`](features/BE_002-database/backend-design.md) |
| §6 | **Sync** | [`features/BE_003-sync/backend-design.md`](features/BE_003-sync/backend-design.md) |
| §6.1 | Design constraints | [`features/BE_003-sync/backend-design.md`](features/BE_003-sync/backend-design.md) |
| §6.2 | The client's model, restated | [`features/BE_003-sync/backend-design.md`](features/BE_003-sync/backend-design.md) |
| §6.3 | Delta pull | [`features/BE_003-sync/backend-design.md`](features/BE_003-sync/backend-design.md) |
| §6.4 | Writes | [`features/BE_003-sync/backend-design.md`](features/BE_003-sync/backend-design.md) |
| §6.5 | Tombstones | [`features/BE_003-sync/backend-design.md`](features/BE_003-sync/backend-design.md) |
| §6.6 | What sync deliberately does not cover in v1 | [`features/BE_003-sync/backend-design.md`](features/BE_003-sync/backend-design.md) |
| §7 | **Conflict Resolution** | [`features/BE_003-sync/backend-design.md`](features/BE_003-sync/backend-design.md) |
| §7.1 | Where the merge happens, and why | [`features/BE_003-sync/backend-design.md`](features/BE_003-sync/backend-design.md) |
| §7.2 | The algorithm | [`features/BE_003-sync/backend-design.md`](features/BE_003-sync/backend-design.md) |
| §7.3 | Three deliberate exclusions | [`features/BE_003-sync/backend-design.md`](features/BE_003-sync/backend-design.md) |
| §7.4 | Clock skew | [`features/BE_003-sync/backend-design.md`](features/BE_003-sync/backend-design.md) |
| §8 | **Authentication and Authorization** | [`features/BE_005-api-service/backend-design.md`](features/BE_005-api-service/backend-design.md) |
| §8.1 | Identity comes from Supabase Auth | [`features/BE_005-api-service/backend-design.md`](features/BE_005-api-service/backend-design.md) |
| §8.2 | Token verification | [`features/BE_005-api-service/backend-design.md`](features/BE_005-api-service/backend-design.md) |
| §8.3 | Entitlement | [`features/BE_005-api-service/backend-design.md`](features/BE_005-api-service/backend-design.md) |
| §8.4 | Row-level security is the boundary | [`features/BE_002-database/backend-design.md`](features/BE_002-database/backend-design.md) |
| §9 | **Billing and Entitlement Reconciliation** | [`features/BE_006-billing/backend-design.md`](features/BE_006-billing/backend-design.md) |
| §9.1 | The products | [`features/BE_006-billing/backend-design.md`](features/BE_006-billing/backend-design.md) |
| §9.2 | `POST /v1/webhooks/revenuecat` | [`features/BE_006-billing/backend-design.md`](features/BE_006-billing/backend-design.md) |
| §10 | **Sharing** | [`features/BE_007-sharing/backend-design.md`](features/BE_007-sharing/backend-design.md) |
| §10.1 | The flow | [`features/BE_007-sharing/backend-design.md`](features/BE_007-sharing/backend-design.md) |
| §10.2 | Join codes | [`features/BE_007-sharing/backend-design.md`](features/BE_007-sharing/backend-design.md) |
| §10.3 | Endpoints and direct paths | [`features/BE_007-sharing/backend-design.md`](features/BE_007-sharing/backend-design.md) |
| §10.4 | Permissions | [`features/BE_007-sharing/backend-design.md`](features/BE_007-sharing/backend-design.md) |
| §10.5 | Change propagation | [`features/BE_007-sharing/backend-design.md`](features/BE_007-sharing/backend-design.md) |
| §11 | **Feedback and Diagnostics** | [`features/BE_004-feedback/backend-design.md`](features/BE_004-feedback/backend-design.md) |
| §11.1 | Why this is engineering, not support | [`features/BE_004-feedback/backend-design.md`](features/BE_004-feedback/backend-design.md) |
| §11.2 | Submitting a ticket | [`features/BE_004-feedback/backend-design.md`](features/BE_004-feedback/backend-design.md) |
| §11.3 | The diagnostics payload contains no PII | [`features/BE_004-feedback/backend-design.md`](features/BE_004-feedback/backend-design.md) |
| §11.4 | Rate limiting and attachments | [`features/BE_004-feedback/backend-design.md`](features/BE_004-feedback/backend-design.md) |
| §12 | **Push Notifications** | [`features/BE_008-push/backend-design.md`](features/BE_008-push/backend-design.md) |
| §12.1 | Purpose | [`features/BE_008-push/backend-design.md`](features/BE_008-push/backend-design.md) |
| §12.2 | Token registry | [`features/BE_008-push/backend-design.md`](features/BE_008-push/backend-design.md) |
| §12.3 | Fan-out | [`features/BE_008-push/backend-design.md`](features/BE_008-push/backend-design.md) |
| §12.4 | The payload carries no content | [`features/BE_008-push/backend-design.md`](features/BE_008-push/backend-design.md) |
| §12.5 | Silent push is not a guarantee, and the design must not assume it | [`features/BE_008-push/backend-design.md`](features/BE_008-push/backend-design.md) |
| §13 | **Scheduled Jobs** | [`features/BE_002-database/backend-design.md`](features/BE_002-database/backend-design.md) |
| §13.1 | Why pg_cron and not the API service | [`features/BE_002-database/backend-design.md`](features/BE_002-database/backend-design.md) |
| §13.2 | The 90-day tombstone window | [`features/BE_002-database/backend-design.md`](features/BE_002-database/backend-design.md) |
| §14 | **API Conventions** | [`features/BE_005-api-service/backend-design.md`](features/BE_005-api-service/backend-design.md) |
| §14.1 | Versioning | [`features/BE_005-api-service/backend-design.md`](features/BE_005-api-service/backend-design.md) |
| §14.2 | Casing | [`features/BE_005-api-service/backend-design.md`](features/BE_005-api-service/backend-design.md) |
| §14.3 | Errors | [`features/BE_005-api-service/backend-design.md`](features/BE_005-api-service/backend-design.md) |
| §14.4 | Idempotency | [`features/BE_005-api-service/backend-design.md`](features/BE_005-api-service/backend-design.md) |
| §14.5 | Rate limits | [`features/BE_005-api-service/backend-design.md`](features/BE_005-api-service/backend-design.md) |
| §14.6 | Validation | [`features/BE_005-api-service/backend-design.md`](features/BE_005-api-service/backend-design.md) |
| §15 | **Security** | [`backend-design/security.md`](backend-design/security.md) |
| §16 | **Observability** | [`backend-design/observability.md`](backend-design/observability.md) |
| §17 | **Environments and Configuration** | [`backend-design/environments.md`](backend-design/environments.md) |
| §18 | **Testing Strategy** | [`backend-design/testing.md`](backend-design/testing.md) |
| §19 | **Project Initialization** | [`features/BE_005-api-service/backend-design.md`](features/BE_005-api-service/backend-design.md) |
| §19.1 | Scaffold | [`features/BE_005-api-service/backend-design.md`](features/BE_005-api-service/backend-design.md) |
| §19.2 | Order of work | [`features/BE_005-api-service/backend-design.md`](features/BE_005-api-service/backend-design.md) |
| §19.3 | Development project | [`features/BE_005-api-service/backend-design.md`](features/BE_005-api-service/backend-design.md) |
| §19.4 | Definition of done for initialization | [`features/BE_005-api-service/backend-design.md`](features/BE_005-api-service/backend-design.md) |
| §20 | **Client-Side Work This Requires** | [`features/MB_005-sync/backend-design.md`](features/MB_005-sync/backend-design.md) |
| §21 | **Open Questions** | [`backend-design/open-questions.md`](backend-design/open-questions.md) |
| §22 | **Glossary** | [`backend-design/glossary.md`](backend-design/glossary.md) |
