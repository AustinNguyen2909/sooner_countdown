# Sooner — Technical & Integration Design

**Version:** 1.3
**Date:** 2026-10-27
**Status:** Draft for engineering review
**Companion document:** [`business-analysis.md`](./business-analysis.md) — product scope, monetization, delivery plan
**Backend companion:** [`backend-design.md`](./backend-design.md) — Supabase plus the thin API service (v2.0)

> **Backend: the thin hybrid** ([`DECISIONS.md`](DECISIONS.md) #1, 2026-10-27).
> The client reads and writes Postgres directly through PostgREST under RLS; a
> small API service owns the billing webhook, share create/join, push fan-out
> and account deletion. `backend-design.md` v2.0 describes the backend and is
> authoritative wherever the two disagree about it. §2, §6.2–6.6, §11.2–11.4,
> §12, §16, §18, §19 and §21 were updated for it on 2026-10-27; the v1.2 text,
> which had a NestJS API owning every write, is in git history.
>
> **This document remains the authority on the client**: architecture, time and
> recurrence semantics, the native bridge contracts, notifications and widgets.
> Section numbers in the two documents are independent; a `§` here never points
> into that one, and vice versa. Cross-document references are always written
> out in full.

## Where the content lives

This document was split on 2026-10-27. Its content moved into the files below:
general sections into [`technical-design/`](technical-design/), feature-specific sections into
the matching [`features/`](features/README.md) folder. **Section numbers are unchanged**, so
every `§` reference to `technical-design.md` in code and other docs resolves through this table.

| § | Section | File |
|---|---|---|
| §1 | **Purpose and Audience** | [`technical-design/overview.md`](technical-design/overview.md) |
| §2 | **System Overview** | [`technical-design/overview.md`](technical-design/overview.md) |
| §2.1 | Component responsibilities | [`technical-design/overview.md`](technical-design/overview.md) |
| §2.2 | Non-negotiable architectural rules | [`technical-design/overview.md`](technical-design/overview.md) |
| §3 | **Client Architecture (Flutter)** | [`technical-design/client-architecture.md`](technical-design/client-architecture.md) |
| §3.1 | Layering | [`technical-design/client-architecture.md`](technical-design/client-architecture.md) |
| §3.2 | State management | [`technical-design/client-architecture.md`](technical-design/client-architecture.md) |
| §3.3 | The clock abstraction | [`technical-design/client-architecture.md`](technical-design/client-architecture.md) |
| §4 | **Data Model** | [`technical-design/data-model.md`](technical-design/data-model.md) |
| §4.1 | Core entity: Event | [`technical-design/data-model.md`](technical-design/data-model.md) |
| §4.2 | Supporting entities | [`technical-design/data-model.md`](technical-design/data-model.md) |
| §4.3 | The critical modelling decision: floating vs. absolute time | [`technical-design/data-model.md`](technical-design/data-model.md) |
| §5 | **Local Persistence** | [`technical-design/local-persistence.md`](technical-design/local-persistence.md) |
| §5.1 | Query patterns | [`technical-design/local-persistence.md`](technical-design/local-persistence.md) |
| §5.2 | Write path | [`technical-design/local-persistence.md`](technical-design/local-persistence.md) |
| §6 | **Sync Protocol** | [`features/MB_005-sync/technical-design.md`](features/MB_005-sync/technical-design.md) |
| §6.1 | Design constraints | [`features/MB_005-sync/technical-design.md`](features/MB_005-sync/technical-design.md) |
| §6.2 | Outbox pattern | [`features/MB_005-sync/technical-design.md`](features/MB_005-sync/technical-design.md) |
| §6.3 | Pull | [`features/MB_005-sync/technical-design.md`](features/MB_005-sync/technical-design.md) |
| §6.4 | Conflict resolution | [`features/MB_005-sync/technical-design.md`](features/MB_005-sync/technical-design.md) |
| §6.5 | Realtime | [`features/MB_005-sync/technical-design.md`](features/MB_005-sync/technical-design.md) |
| §6.6 | Push-triggered sync | [`features/MB_005-sync/technical-design.md`](features/MB_005-sync/technical-design.md) |
| §7 | **Time, Timezone and Recurrence** | [`features/MB_002-countdown-time/technical-design.md`](features/MB_002-countdown-time/technical-design.md) |
| §7.1 | Library | [`features/MB_002-countdown-time/technical-design.md`](features/MB_002-countdown-time/technical-design.md) |
| §7.2 | Countdown computation | [`features/MB_002-countdown-time/technical-design.md`](features/MB_002-countdown-time/technical-design.md) |
| §7.3 | Recurrence | [`features/MB_002-countdown-time/technical-design.md`](features/MB_002-countdown-time/technical-design.md) |
| §7.4 | Working-days counting | [`features/MB_002-countdown-time/technical-design.md`](features/MB_002-countdown-time/technical-design.md) |
| §7.5 | The midnight rollover | [`features/MB_002-countdown-time/technical-design.md`](features/MB_002-countdown-time/technical-design.md) |
| §8 | **Notifications** | [`features/MB_004-notifications/technical-design.md`](features/MB_004-notifications/technical-design.md) |
| §8.1 | Platform integration | [`features/MB_004-notifications/technical-design.md`](features/MB_004-notifications/technical-design.md) |
| §8.2 | Reminder offsets | [`features/MB_004-notifications/technical-design.md`](features/MB_004-notifications/technical-design.md) |
| §8.3 | The 64-notification problem | [`features/MB_004-notifications/technical-design.md`](features/MB_004-notifications/technical-design.md) |
| §9 | **Native Integration: Widgets** | [`features/MB_010-widgets/technical-design.md`](features/MB_010-widgets/technical-design.md) |
| §9.1 | The fundamental constraint | [`features/MB_010-widgets/technical-design.md`](features/MB_010-widgets/technical-design.md) |
| §9.2 | The payload contract | [`features/MB_010-widgets/technical-design.md`](features/MB_010-widgets/technical-design.md) |
| §9.3 | iOS: WidgetKit | [`features/MB_010-widgets/technical-design.md`](features/MB_010-widgets/technical-design.md) |
| §9.4 | Android: Glance | [`features/MB_010-widgets/technical-design.md`](features/MB_010-widgets/technical-design.md) |
| §9.5 | OEM battery management | [`features/MB_010-widgets/technical-design.md`](features/MB_010-widgets/technical-design.md) |
| §9.6 | Wear OS tile | [`features/MB_010-widgets/technical-design.md`](features/MB_010-widgets/technical-design.md) |
| §9.7 | Shared events on widgets | [`features/MB_010-widgets/technical-design.md`](features/MB_010-widgets/technical-design.md) |
| §10 | **Native Integration: Live Activity** | [`features/MB_011-live-activity/technical-design.md`](features/MB_011-live-activity/technical-design.md) |
| §10.1 | Budget | [`features/MB_011-live-activity/technical-design.md`](features/MB_011-live-activity/technical-design.md) |
| §10.2 | Implementation | [`features/MB_011-live-activity/technical-design.md`](features/MB_011-live-activity/technical-design.md) |
| §10.3 | Android equivalent | [`features/MB_011-live-activity/technical-design.md`](features/MB_011-live-activity/technical-design.md) |
| §11 | **Backend (Supabase + the thin API service)** | [`features/BE_002-database/technical-design.md`](features/BE_002-database/technical-design.md) |
| §11.1 | Auth | [`features/MB_009-auth-account/technical-design.md`](features/MB_009-auth-account/technical-design.md) |
| §11.2 | Schema and RLS | [`features/BE_002-database/technical-design.md`](features/BE_002-database/technical-design.md) |
| §11.3 | Edge Functions — superseded, none are deployed | [`features/BE_005-api-service/technical-design.md`](features/BE_005-api-service/technical-design.md) |
| §11.4 | Storage | [`features/BE_004-feedback/technical-design.md`](features/BE_004-feedback/technical-design.md) |
| §12 | **Shared Countdowns** | [`features/MB_008-sharing/technical-design.md`](features/MB_008-sharing/technical-design.md) |
| §12.1 | Flow | [`features/MB_008-sharing/technical-design.md`](features/MB_008-sharing/technical-design.md) |
| §12.2 | Universal / App Links | [`features/MB_008-sharing/technical-design.md`](features/MB_008-sharing/technical-design.md) |
| §12.3 | Permissions | [`features/MB_008-sharing/technical-design.md`](features/MB_008-sharing/technical-design.md) |
| §12.4 | Change propagation | [`features/MB_008-sharing/technical-design.md`](features/MB_008-sharing/technical-design.md) |
| §13 | **Monetization Integrations** | [`features/MB_007-paywall/technical-design.md`](features/MB_007-paywall/technical-design.md) |
| §13.1 | RevenueCat | [`features/MB_007-paywall/technical-design.md`](features/MB_007-paywall/technical-design.md) |
| §13.2 | AdMob | [`features/MB_015-ads/technical-design.md`](features/MB_015-ads/technical-design.md) |
| §14 | **Feedback and Diagnostics** | [`features/MB_006-feedback/technical-design.md`](features/MB_006-feedback/technical-design.md) |
| §14.1 | Why this is engineering, not support | [`features/MB_006-feedback/technical-design.md`](features/MB_006-feedback/technical-design.md) |
| §14.2 | Ticket schema | [`features/MB_006-feedback/technical-design.md`](features/MB_006-feedback/technical-design.md) |
| §14.3 | The doctor flow | [`features/MB_006-feedback/technical-design.md`](features/MB_006-feedback/technical-design.md) |
| §14.4 | Smart review prompt | [`features/MB_006-feedback/technical-design.md`](features/MB_006-feedback/technical-design.md) |
| §15 | **Admin Console (Next.js)** | [`features/WEB_003-admin-console/technical-design.md`](features/WEB_003-admin-console/technical-design.md) |
| §15.1 | Views | [`features/WEB_003-admin-console/technical-design.md`](features/WEB_003-admin-console/technical-design.md) |
| §15.2 | Analytics pipeline | [`features/WEB_003-admin-console/technical-design.md`](features/WEB_003-admin-console/technical-design.md) |
| §16 | **Security and Privacy** | [`technical-design/security-privacy.md`](technical-design/security-privacy.md) |
| §17 | **Localisation** | [`features/MB_014-localisation/technical-design.md`](features/MB_014-localisation/technical-design.md) |
| §18 | **Environments and Release** | [`technical-design/environments-release.md`](technical-design/environments-release.md) |
| §18.1 | CI/CD | [`technical-design/environments-release.md`](technical-design/environments-release.md) |
| §18.2 | Native module builds | [`technical-design/environments-release.md`](technical-design/environments-release.md) |
| §19 | **Testing Strategy** | [`technical-design/testing.md`](technical-design/testing.md) |
| §20 | **Observability** | [`technical-design/observability.md`](technical-design/observability.md) |
| §21 | **Resolved Technical Decisions** | [`technical-design/resolved-decisions.md`](technical-design/resolved-decisions.md) |
| §22 | **Calendar Auto-Import (v1.1)** | [`features/MB_017-calendar-import/technical-design.md`](features/MB_017-calendar-import/technical-design.md) |
| §22.1 | Platform access | [`features/MB_017-calendar-import/technical-design.md`](features/MB_017-calendar-import/technical-design.md) |
| §22.2 | Import rules | [`features/MB_017-calendar-import/technical-design.md`](features/MB_017-calendar-import/technical-design.md) |
| §22.3 | Deduplication | [`features/MB_017-calendar-import/technical-design.md`](features/MB_017-calendar-import/technical-design.md) |
| §22.4 | Ongoing sync | [`features/MB_017-calendar-import/technical-design.md`](features/MB_017-calendar-import/technical-design.md) |
| §22.5 | Change handling | [`features/MB_017-calendar-import/technical-design.md`](features/MB_017-calendar-import/technical-design.md) |
| §23 | **Glossary** | [`technical-design/glossary.md`](technical-design/glossary.md) |
