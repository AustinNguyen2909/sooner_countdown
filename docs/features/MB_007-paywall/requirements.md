# Requirements Specification: excerpt

> Split out of [`requirements.md`](../../requirements.md) on 2026-10-27, content unchanged. `§` numbers are requirements.md's numbering; its index maps every `§` to a file.

## 13. MON — Monetization

> **As the business, we need revenue from both paying and non-paying users without damaging the product.**

### 13.1 Subscription

| ID | Requirement | Pri | Tier | Rel | Design |
|---|---|---|---|---|---|
| FR-MON-01 | Three products: monthly $2.99, annual $14.99 with 7-day trial, lifetime $29.99 | M | — | 1.0 | §13.1 |
| FR-MON-02 | All three grant a single `premium` entitlement | M | — | 1.0 | §13.1 |
| FR-MON-03 | Annual is the default-selected option on the paywall | M | — | 1.0 | §6.2 BA |
| FR-MON-04 | Restore purchases is reachable without an account | M | — | 1.0 | §13.1 |
| FR-MON-05 | Entitlement is honoured offline from cache | M | — | 1.0 | §13.1 |
| FR-MON-06 | Server-side features (sync, share creation) verify entitlement in the backend, not the client | M | — | 1.0 | §11.2 |
| FR-MON-07 | Paywall content and pricing are configurable without an app release | S | — | 1.0 | §13.1 |
| FR-MON-08 | Regional price ladders for tier-2/3 markets | S | — | 1.0 | §6.2 BA |
| FR-MON-09 | Losing entitlement never deletes data; premium features degrade to read-only | M | — | 1.0 | — |
