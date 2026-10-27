# Backend Design: excerpt

> Split out of [`backend-design.md`](../../backend-design.md) on 2026-10-27, content unchanged. `§` numbers are backend-design.md's numbering; its index maps every `§` to a file.

## 9. Billing and Entitlement Reconciliation

### 9.1 The products

| Product | Store identifier | Type |
|---|---|---|
| Monthly | `sooner_premium_monthly` | Auto-renewing |
| Annual | `sooner_premium_annual` | Auto-renewing, 7-day trial |
| Lifetime | `sooner_premium_lifetime` | Non-consuming |

All three grant the same `premium` entitlement. Write authorization against the
entitlement, never against a product id.

### 9.2 `POST /v1/webhooks/revenuecat`

The webhook is **the source of truth** for `subscriptions`, and therefore for
every RLS policy that calls `has_premium()`. The client's SDK cache is never
trusted server-side.

Verification, before parsing anything:

1. Compare the `Authorization` header against the configured shared secret using
   a **constant-time comparison**.
2. Reject unverified payloads with 401 and log the attempt with source IP.
3. Only then parse the body.

Idempotency: RevenueCat retries, and events can arrive out of order. Store the
event id and ignore duplicates. Compare the event's timestamp against the stored
row and **ignore anything older** — a delayed `RENEWAL` must not overwrite a later
`CANCELLATION`.

Map to `subscriptions`: `is_active`, `will_renew`, `is_trial`, `product_id`,
`store`, `purchased_at`, `expires_at` (null for lifetime), `unsubscribed_at`, and
`revenuecat_app_user_id`, on the elevated connection.

The client calls the billing SDK's `logIn(userId)` with its Supabase user id at
session start, which is what makes the app user id in the webhook match a row
here. **Without that, entitlement cannot be reconciled at all** — webhooks with
unrecognised app user ids mean that call is missing or running too late.

A paying user whose webhook failed cannot sync: their RLS checks fail. Return
200 quickly, alert on every processing failure (§16), and move processing to a
queue if it stops being fast.
