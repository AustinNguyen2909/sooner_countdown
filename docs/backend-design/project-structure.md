# Backend Design: project structure

> Split out of [`backend-design.md`](../backend-design.md) on 2026-10-27, content unchanged. `§` numbers are backend-design.md's numbering; its index maps every `§` to a file.

## 4. Project Structure

The backend has two halves in one repository.

```text
supabase/
└── migrations/               # schema, RLS, triggers, pg_cron — the bulk of the backend
    └── tests/                # RLS and trigger tests (§18)

api/                          # the thin service
├── config/                   # env, validated at boot (§17)
├── auth/                     # JWKS verification, default-deny, @Public
├── db/                       # user-tier and elevated connections (§8.4.2)
├── errors/                   # RFC 9457 problem details (§14.3)
└── modules/
    ├── billing/              # §9  — RevenueCat webhook
    ├── shares/               # §10 — create and join
    ├── push/                 # §12 — webhook receiver, FCM fan-out
    ├── account/              # §15 — deletion
    └── health/
```

There is no `sync/`, `events/`, `tags/`, `feedback/` or `devices/` module. Those
paths go through PostgREST. Adding a module is a decision against the rule in
§2.1, not a convenience.
