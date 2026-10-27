# Business Analysis & Product Plan: product scope

> Split out of [`business-analysis.md`](../business-analysis.md) on 2026-10-27, content unchanged. `§` numbers are business-analysis.md's numbering; its index maps every `§` to a file.

## 5. Product Scope

### 5.1 MVP (v1.0) — parity + four differentiators

**Core**
- Unlimited events, emoji + colour, count-up for past events
- Repeat rules (daily/weekly/monthly/yearly), notes, tags
- Working-days-only counting
- Notifications: at event, 1 day, 1 week before, custom offset
- Sort/filter, Past section, dark mode
- Sync across devices + platforms

**Widgets — both platforms**
- iOS: Home Screen, Lock Screen, StandBy, Apple Watch complication
- Android: Home Screen (Glance), lock-screen-equivalent, Wear OS tile, Always-On Display where supported

**Differentiator 1 — Live countdown**
- iOS Live Activity + Dynamic Island in the final 24h
- Android persistent/ongoing notification with live timer

**Differentiator 2 — Shared countdowns**
- Share a countdown by link or QR; joiners see the same event live
- Reactions/"who's counting" on a shared event
- Public share image optimised for Instagram Stories / WhatsApp (growth loop)

**Differentiator 3 — Onboarding & templates**
- Guided first-run that ends with a created countdown
- Template packs: holidays by country, sports seasons, school terms, paydays, religious calendars

**Differentiator 4 — Frictionless feedback & issue reporting** *(free tier — never paywalled)*

This is a quality instrument, not a nice-to-have. Our two biggest risks are widget/notification unreliability across Android OEMs and ad placement dragging the rating below 4.6. Both are invisible to us unless users can tell us cheaply, and today their only channel is a one-star review.

- **Always reachable:** "Help & Feedback" in Settings, plus shake-to-report (toggleable).
- **Categorised report:** Bug · Widget not updating · Notification didn't fire · Billing/subscription · Feature request · Other. Category routes the ticket and pre-fills the right diagnostics.
- **Auto-attached diagnostics, no PII:** app version, build, OS version, device model, locale, timezone, battery-optimisation state, notification permission state, widget-installed state, last successful sync. This turns "it doesn't work" into a debuggable report.
- **Optional screenshot** captured in-app with simple annotation.
- **Self-serve doctor:** a "Notifications or widgets not working?" flow that checks permissions, battery optimisation, and OEM-specific settings, and deep-links the user to the right system screen *before* offering to file a report. Deflects the largest expected support category on Android.
- **Smart review prompt:** ask satisfaction in-app first. Happy users are routed to the store review sheet; unhappy users are routed to the feedback form instead. This directly protects the ≥ 4.6 rating target.
- **Closing the loop:** every report returns a ticket ID and, if the user supplies an email, a reply. Users who report and get a response are among the highest-converting and highest-retaining segments.
- **v1.1:** public feature-request board with upvoting, and in-app changelog showing "you asked for this".

### 5.2 v1.1+ (post-launch)
- Calendar auto-import (Google Calendar + Apple Calendar)
- Themes, custom photo backgrounds, fonts, progress-ring styles
- Siri Shortcuts / Google Assistant / App Intents
- Web view for shared countdowns (SEO + viral landing pages)
- Widget-stack "next 3 events"
- Import from competitor apps
- Apple Watch app (standalone SwiftUI — see §5.4)
- Public feature-request board with upvoting + in-app changelog

### 5.3 Explicitly out of scope for v1
- Ticketing / booking integrations
- Team/enterprise accounts
- AI event suggestions (revisit after we see retention data)

### 5.4 Technical approach (locked)

**Framework: Flutter.** Chosen for the design-heavy UI (this app is essentially a colour-and-motion showcase, which is Flutter's strongest ground), identical rendering across both stores, and first-party SDK support for every service in our stack.

| Layer | Choice |
|---|---|
| App | Flutter / Dart |
| Local store | Drift (offline-first, source of truth) |
| Backend & realtime sync | Supabase (first-party Flutter SDK, realtime for shared countdowns) |
| Subscriptions | RevenueCat (`purchases_flutter`) |
| Ads + consent | AdMob (`google_mobile_ads`) with UMP |
| Notifications | `flutter_local_notifications` + `timezone` |
| Deep links | `app_links` |
| Share images | Flutter `RepaintBoundary` → PNG |
| Localisation | intl / ARB |

**Native modules (unavoidable in any framework).** iOS widgets must be SwiftUI and Android widgets must be Kotlin — this is true of Flutter, React Native and Expo alike, so it is not a cost of choosing Flutter. Four small native codebases sit alongside the Dart app, bridged over App Groups / SharedPreferences via `home_widget` and `live_activities`:

1. SwiftUI widget extension — Home Screen, Lock Screen, StandBy
2. SwiftUI Live Activity / Dynamic Island
3. Kotlin Glance widget — Android home screen
4. Kotlin Wear OS tile

**Companion web admin (internal).** A small operations console, not a customer-facing product. It is the read side of the feedback loop in §5.1 — without it, tickets land in a Supabase table nobody looks at.

| Area | Contents |
|---|---|
| Feedback inbox | Tickets filtered by category, status, platform, app version, locale; attached diagnostics and screenshot inline; status workflow; email reply |
| Product analytics | DAU/MAU, D1/D7/D30 retention cohorts, activation funnel (install → first countdown → widget installed → paywall view → trial → paid) |
| Revenue | MRR, churn, trial conversion (RevenueCat webhooks); ad revenue and ARPDAU (AdMob reporting API) |
| Quality | Crash and error rates, feedback volume by category **and app version** — the signal that tells us whether a release regressed widgets or notifications |

Access is restricted to team accounts via Supabase Auth with row-level security. Stack: **Next.js + Supabase JS** (agreed), chosen over Flutter Web for its far stronger table and charting ecosystem in a data-dense console.

**Apple Watch is deferred to v1.1.** Flutter has no watchOS target, so a Watch app would be a full standalone SwiftUI application communicating over WatchConnectivity — disproportionate effort for a tier-differentiator with low reach. The Live Activity carries the glanceable story at launch. *Premium tier table in §6.1 updated accordingly.*
