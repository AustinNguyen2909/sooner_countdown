# Backend Design: excerpt

> Split out of [`backend-design.md`](../../backend-design.md) on 2026-10-27, content unchanged. `§` numbers are backend-design.md's numbering; its index maps every `§` to a file.

## 12. Push Notifications

### 12.1 Purpose

Realtime only reaches a foregrounded app. To propagate a shared-event change to a
device whose app is backgrounded or terminated — **which is the normal case** — we
need a push.

### 12.2 Token registry

The client upserts its FCM token directly into `device_tokens`
(`{ token, user_id, platform, app_version }`, primary key `token`) under
`device_tokens_owner_all`.

Registered **only for users with sync enabled.** Add `has_premium()` to the
policy's `with check` so that holds server-side too; free users are never sent a
push. Tokens FCM reports `UNREGISTERED` are pruned by the fan-out (§12.3), and
tokens unseen for 180 days by the weekly job (§13).

### 12.3 Fan-out

**Triggered by a Supabase Database Webhook** on `public.events` updates, filtered
to rows with a non-null `share_id`, calling `POST /v1/webhooks/share-changed` on
the API service with a shared secret. The webhook is asynchronous, so a slow or
failing push can never block or roll back the owner's write.

1. Verify the shared secret (constant-time), then read `share_id` and `owner_id`
   from the payload's new record.
2. Call `should_send_share_push(share_id)`; stop if it returns false.
3. Select member device tokens for the share, **excluding the owner's devices**.
   Sharing is one-way (§10.4), so the owner is always the actor.
4. Send a content-free data message (§12.4).
5. Prune tokens FCM rejects as `UNREGISTERED`.

Coalescing is **at most one push per share per 60 seconds**, so an owner editing a
title character by character does not fan out fifty wake-ups.

> **Fix before relying on it:** `should_send_share_push()` reads `last_sent_at`
> and then upserts, so two concurrent webhooks can both pass. Make it one
> statement — `insert … on conflict (share_id) do update set last_sent_at = now()
> where share_push_ledger.last_sent_at < now() - interval '60 seconds' returning
> true` — and treat no row returned as "do not send".

#### 12.3.1 The webhook replaces in-request fan-out

v1.1 decommissioned this webhook because it pointed at a `notify-share-members`
Edge Function and could not tell who the actor was. Both objections are gone:
it now points at the API service, and the actor is always `owner_id`. Configure
exactly one webhook, in the dashboard (it is not migration state, so
`supabase db reset` neither creates nor removes it), and deploy no
`notify-share-members` function. Two hooks on the same table would send every
member two wake-ups per change and break the 60-second window.

The comment above `share_push_ledger` in `…090400_device_tokens.sql` still names
the Edge Function; update it when that migration is next touched.

### 12.4 The payload carries no content

```json
{ "type": "share_changed", "share_id": "018f5b3c-...", "v": 1 }
```

No title, no date, no member name. It is a wake signal; the device pulls the
actual data over an authenticated channel. This keeps event content out of
Google's and Apple's infrastructure and means the payload needs no privacy
review.

### 12.5 Silent push is not a guarantee, and the design must not assume it

| | iOS | Android |
|---|---|---|
| Type | `content-available: 1`, `apns-push-type: background`, priority 5 | Data-only, normal priority |
| Delivery | **Best-effort, throttled** — roughly 2–3/hour, suppressed in Low Power Mode and after a force-quit | Delayed by Doze; OEM power managers may drop it entirely |

It is an optimisation that makes shared events feel live. **Correctness comes
from the client's unconditional foreground pull.** Never make a state transition
that only completes if a push is received, and never report success to a user on
the basis of a push having been sent.
