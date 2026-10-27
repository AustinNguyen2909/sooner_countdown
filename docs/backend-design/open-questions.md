# Backend Design: open questions

> Split out of [`backend-design.md`](../backend-design.md) on 2026-10-27, content unchanged. `§` numbers are backend-design.md's numbering; its index maps every `§` to a file.

## 21. Open Questions

| # | Question | Why it matters | Blocking |
|---|---|---|---|
| 1 | Does the Supabase project issue asymmetric (ES256) or legacy symmetric (HS256) JWTs? | Determines the API's verification path. Asymmetric is preferred — the service then holds no signing secret | API auth guard |
| 2 | Supabase pooler or per-request connections for the API? | A capacity choice, not a correctness one; §8.4.1 works under either | No |
| 3 | ~~Normalise the `recurrence` blob's camelCase keys?~~ | **Closed: leave it.** It passes through untouched, and fixing it means migrating stored data | Closed |
| 4 | ~~Composite cursor?~~ | **Closed:** required (§6.3.1) | Closed |
| 5 | Does the admin console read Postgres directly or through the API? | **Recommendation: directly**, with staff sign-in and the existing `is_staff()` policies, consistent with the hybrid. The service-role key must not reach the browser | Before admin console work |
| 6 | Where does the API service deploy? | Serverless is viable: `pg_cron` owns scheduling and the rate limits are in Postgres | No |
| 7 | ~~Second instance prerequisites?~~ | **Closed:** the join limiter is in Postgres (§14.5), jobs run in `pg_cron` | Closed |
| 8 | How is a member's *removal* from a share recorded? | Deleting the `share_members` row destroys the evidence the §10.4.1 query needs. Soft-delete is the simplest answer | Before member removal ships |
| 9 | Do tags ever need to sync? | Needs a merge rule for the `(owner_id, name)` collision (§6.6) | Before promising tag sync |
| 10 | API language: TypeScript or Go? | §3; [`DECISIONS.md`](../DECISIONS.md) #3 | API scaffold |
| 11 | Optimistic check or upsert RPC for concurrent writes? | §6.4 recommends the optimistic check; `features/BE_003-sync` records the decision | Client sync fixes |
| 12 | Should share creation go direct too? | `shares_owner_all` already allows a premium owner to insert, and the client could mint codes with `Random.secure()`. It would remove an endpoint; it would also put code minting in every installed client version. Current decision: keep it in the API (`features/BE_007-sharing`) | No |
