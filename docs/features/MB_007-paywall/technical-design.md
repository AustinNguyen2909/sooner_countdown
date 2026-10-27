# Technical & Integration Design: excerpt

> Split out of [`technical-design.md`](../../technical-design.md) on 2026-10-27, content unchanged. `§` numbers are technical-design.md's numbering; its index maps every `§` to a file. Backend direction: see this folder's README and DECISIONS.

## 13. Monetization Integrations

### 13.1 RevenueCat

**Entitlement:** a single identifier, `premium`, granted by any of the three products.

| Product | Store identifier | Type |
|---|---|---|
| Monthly | `sooner_premium_monthly` | Auto-renewing, $2.99 |
| Annual | `sooner_premium_annual` | Auto-renewing, $14.99, 7-day trial |
| Lifetime | `sooner_premium_lifetime` | Non-consuming, $29.99 |

Integration notes:

- `Purchases.logIn(supabaseUid)` on session start so RevenueCat's app user ID matches our `uid`. Without this, entitlement cannot be reconciled server-side.
- The client reads entitlement from the RevenueCat SDK cache for **UI gating** (instant, works offline).
- The **webhook** is the source of truth for the `subscriptions` table, which is what RLS consults. Signature verified against the RevenueCat auth header; unverified payloads are rejected and logged.
- Paywall offerings are configured remotely in RevenueCat so pricing and layout experiments do not require an app release.
- Restore purchases must be reachable without an account, per App Store guideline 3.1.1.
