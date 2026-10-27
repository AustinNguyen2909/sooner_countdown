# Business Analysis & Product Plan: decisions

> Split out of [`business-analysis.md`](../business-analysis.md) on 2026-10-27, content unchanged. `§` numbers are business-analysis.md's numbering; its index maps every `§` to a file.

## 11. Decisions — Resolved

| # | Decision | Outcome |
|---|---|---|
| 1 | Tech stack | **Flutter**, locked. Native modules for widgets/Live Activity/Wear, sequenced last (§5.4, §10). Apple Watch deferred to v1.1. |
| 2 | Backend | **Build one**, cross-platform. Supabase — needed for sync, shared countdowns and the feedback ticket store. |
| 3 | v1 scope | **Full scope.** Now ~20 weeks with feedback tooling and localisation broken out. |
| 4 | Ad network | **AdMob**, with UMP consent. Revisit mediation once we have eCPM data at scale. |
| 5 | Pricing | **$2.99/mo · $14.99/yr (7-day trial) · $29.99 lifetime.** Annual default-selected; lifetime retained as anchor and as the migration path for the incumbent's one-time purchasers. |
| 6 | Localisation | **Localise at launch: EN, ES, PT-BR, DE, FR, JA.** Confirmed. |
| 7 | Brand | **`Sooner: Countdown & Widgets`.** Candidate *"Left — Event Tracker"* rejected (§12). Sooner cleared commercially with mitigations (§13); legal clearance pending. Fallback: *Soonly*. Visual identity in Phase 1. |

| 8 | Feedback destination | **Supabase**, with a companion internal web admin for tickets and analytics (§5.4). |
| 9 | Web admin stack | **Next.js + Supabase JS.** |

### Still open
- **Trademark clearance for "Sooner"** — counsel knockout search, domain and handles (§13.5). Blocking before brand spend, not before development starts.
