# Backend Design: environments

> Split out of [`backend-design.md`](../backend-design.md) on 2026-10-27, content unchanged. `§` numbers are backend-design.md's numbering; its index maps every `§` to a file.

## 17. Environments and Configuration

| Environment | Purpose |
|---|---|
| `dev` | Hosted project `sooner-countdown-dev`; no local stack (`docs/DECISIONS.md` #7) |
| `staging` | Hosted. Sandbox billing, TestFlight and Play internal builds point here |
| `prod` | Live |

Each environment is a separate Supabase project. Migrations reach staging and prod
through CI (§18), never through the dashboard.

API service configuration is environment variables, validated at boot. **The
process refuses to start on a missing or malformed variable.**

```
PORT=3000

DATABASE_URL=postgres://…              # pooled; user-tier queries set role per transaction (§8.4.1)
DATABASE_URL_ADMIN=postgres://…        # service role, elevated operations only (§8.4.2)

SUPABASE_URL=https://<project>.supabase.co
SUPABASE_JWKS_URL=https://<project>.supabase.co/auth/v1/.well-known/jwks.json
SUPABASE_SERVICE_ROLE_KEY=…            # account deletion, Storage cleanup

REVENUECAT_WEBHOOK_SECRET=…
SHARE_WEBHOOK_SECRET=…                 # Database Webhook → /v1/webhooks/share-changed

FIREBASE_PROJECT_ID=…
FIREBASE_CLIENT_EMAIL=…
FIREBASE_PRIVATE_KEY=…

SENTRY_DSN=…
SHARE_BASE_URL=https://sooner.app
LOG_LEVEL=info
```

The client needs only `SUPABASE_URL`, the anon key, the API base URL and its
RevenueCat and AdMob keys (`app/config/`).

Use a pooled connection (Supabase's pooler, or PgBouncer in transaction mode).
Transaction mode disallows session state, which is why §8.4.1 sets identity per
transaction.
