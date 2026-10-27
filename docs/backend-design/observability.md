# Backend Design: observability

> Split out of [`backend-design.md`](../backend-design.md) on 2026-10-27, content unchanged. `§` numbers are backend-design.md's numbering; its index maps every `§` to a file.

## 16. Observability

- **API service:** structured JSON logs, one line per request, with a correlation
  id; errors to Sentry with user id as context and request body excluded;
  `GET /health` (liveness) and `GET /health/ready` (checks the database).
- **Database:** `pg_cron` job history and `raise log` counts; an alert on any job
  that has not succeeded within twice its interval (§13.1).
- **Client:** sync outcomes and errors to Sentry, because the sync path no longer
  passes through a service that could count them.

Metrics worth having from day one, because each maps to a user-visible failure:

| Metric | Source | Why it matters |
|---|---|---|
| Parked sync operations (§7.3), by error code | Client → Sentry | Each one is an edit that will never sync |
| Optimistic-check retries per write (§6.4) | Client → Sentry | A spike means devices are fighting over rows, or the merge loops |
| Clock skew beyond 24h (§7.4) | Client → Sentry, diagnostics | Explains "my edits keep reverting" |
| Push fan-out success and `UNREGISTERED` rate | API | Early signal for a token-registry bug |
| Webhook processing failures | API | Directly equals users who paid and cannot sync |
| Feedback tickets by app version | Admin console | Whether a release regressed |

That last one is the single most valuable dashboard the backend feeds. Wire it
early.
