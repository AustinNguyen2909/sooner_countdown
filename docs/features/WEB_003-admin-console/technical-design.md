# Technical & Integration Design: excerpt

> Split out of [`technical-design.md`](../../technical-design.md) on 2026-10-27, content unchanged. `§` numbers are technical-design.md's numbering; its index maps every `§` to a file. Backend direction: see this folder's README and DECISIONS.

## 15. Admin Console (Next.js)

**Internal only.** Not a product surface, never exposed to end users.

| Aspect | Choice |
|---|---|
| Framework | Next.js App Router, TypeScript |
| Data access | `@supabase/supabase-js` — anon key + RLS in Server Components; service role **never** reaches the browser |
| Auth | Supabase Auth restricted to a `staff` claim, checked in middleware |
| Charts | Recharts |
| Hosting | Vercel |

### 15.1 Views

- **Feedback inbox** — filter by category, status, platform, app version, locale; diagnostics and screenshot inline; status workflow; email reply via Resend
- **Activation funnel** — install → first countdown → widget installed → paywall view → trial → paid
- **Retention cohorts** — D1/D7/D30 by install week
- **Revenue** — MRR, churn, trial conversion from RevenueCat webhooks; ARPDAU from the AdMob reporting API
- **Quality** — crash rate and feedback volume **by app version**, which is the view that tells us whether a release regressed widgets or notifications

### 15.2 Analytics pipeline

v1 uses a Supabase `analytics_events` table written directly from the client, with Postgres materialised views refreshed hourly for the dashboards.

This is deliberately the simple option, and it has a known ceiling. Building a dedicated pipeline now would be premature for a pre-launch product with no users — but the threshold is agreed **in advance** so the migration is planned rather than forced.

**Migration triggers — any one of these, checked monthly in the admin quality view:**

| Signal | Threshold |
|---|---|
| `analytics_events` volume | > 5M rows/month |
| Materialised view refresh duration | > 60s |
| Analytics table storage | > 20 GB |
| Supabase compute at refresh time | Sustained > 70% |

On trigger, migrate to a dedicated pipeline (PostHog or BigQuery export) with a one-release overlap period writing to both. Retention on the Postgres side drops to 90 days once the export is authoritative.
