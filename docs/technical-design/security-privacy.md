# Technical & Integration Design: security privacy

> Split out of [`technical-design.md`](../technical-design.md) on 2026-10-27, updated the same day for the thin hybrid. `§` numbers are technical-design.md's numbering; its index maps every `§` to a file.

## 16. Security and Privacy

| Area | Control |
|---|---|
| Data at rest (device) | SQLite via Drift; OS-level encryption. No separate app-level encryption in v1 — countdown dates are not credentials |
| Data in transit | TLS 1.2+ throughout; certificate pinning **not** used (it breaks more releases than it prevents attacks for this threat model) |
| Secrets | No API secrets in the client. RevenueCat and Supabase publishable keys only. The Postgres service role reaches only the API service's elevated connection and the admin console's server env, never a browser (`backend-design.md` §8.4.2) |
| Authorization | Postgres RLS is the enforcement point, and every policy is tested (`backend-design.md` §18). Client checks are UI affordances |
| PII | Email only if volunteered. No contacts, no location, no advertising ID beyond what AdMob requires post-consent |
| GDPR / CCPA | In-app export (JSON) and account deletion, the latter cascading through Postgres FKs and Storage |
| Store compliance | App Store privacy labels and Play Data Safety regenerated whenever an SDK or data flow changes |
| Children | Not directed at children; no COPPA-specific handling. Age gate not required at our content rating |
