# Backend Design: security

> Split out of [`backend-design.md`](../backend-design.md) on 2026-10-27, content unchanged. `§` numbers are backend-design.md's numbering; its index maps every `§` to a file.

## 15. Security

| Area | Control |
|---|---|
| Transport | TLS 1.2+ throughout. HSTS at the edge |
| Authentication | Supabase-issued JWT, verified by PostgREST and by the API against JWKS (§8.2). The backend issues no tokens |
| Authorization | **RLS on every table**, each policy tested (§8.4, §18). API guards for the API's own routes |
| Client credentials | The anon key is public by design; it grants nothing RLS does not. The service-role key never ships in the app or the admin console's browser bundle |
| Secrets | Environment only. Never committed, never logged. The service-role key reaches only the elevated connection of §8.4.2 |
| Webhook authenticity | Constant-time secret comparison before parsing, on both webhooks (§9.2, §12.3) |
| SQL injection | Parameterised queries only, in the service. PostgREST parameterises by construction |
| PII | Email only if volunteered. No contacts, no location, no advertising identifier. Diagnostics are counts and states (§11.3) |
| Logging | Never log tokens, JWTs, webhook bodies, event titles or notes. Log user ids, not emails |
| GDPR / CCPA | Account deletion (below). Data export is produced on the device from its local database, which holds everything the user owns |
| Dependency hygiene | Dependency audit in CI. Renovate for updates |

**Account deletion:** `POST /v1/account/delete` (authenticated) calls
`auth.admin.deleteUser(uid)` on the elevated connection. Every user-owned table
references `auth.users(id) on delete cascade`, so rows go with it; the service
then deletes the user's Storage objects. Verify the cascade on every table in
the RLS suite (§18). The client wipes its local database after a 200.

Three things worth calling out because they are easy to get wrong:

**A missing policy is now a data leak, not an empty result.** In v1.1 the API's
own `where owner_id` sat in front of RLS. Now nothing does. A new table without
`enable row level security`, or a policy written `using (true)`, exposes every
row to every signed-in user, including anonymous ones. The schema test asserts
RLS is enabled on every table in `public`.

**Do not log request bodies by default.** Event titles are personal — this
product is used for pregnancies, sobriety and deployments. Log method, path,
status, duration, user id and correlation id.

**The service role bypasses RLS.** It is confined to the four elevated operations
of §8.4.2 — grep for it in review, and treat a fifth use site as a finding.
