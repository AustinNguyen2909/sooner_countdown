# Sooner — Business Analysis & Product Plan (v0.4)

**Date:** 2026-08-31
**Status:** v0.4 — all decisions resolved; ready for requirements spec
**Author:** Business Analyst
**Stack:** Flutter (app) · Supabase (backend) · Next.js (admin)
**Working name:** Sooner: Countdown & Widgets

---

## 1. Executive Summary

We are building a cross-platform (iOS + **Android**) countdown/event-tracker app modelled on **Countdown by Find Appiness LLC** (App Store id1403367428, 4.8★ / 184K ratings, iOS-only), with a **hybrid monetization model**: free tier with ads + a premium subscription.

Three things make this a viable clone-and-improve play rather than a me-too:

1. **The incumbent is iOS-only.** Its Android equivalents are older, uglier, and poorly rated on ad experience. The design bar on Android is low.
2. **The incumbent monetizes as a one-time $6.99 unlock**, not a subscription. That caps LTV and leaves no recurring revenue. Hybrid ads+subscription lifts ARPDAU 30–80% over a single model.
3. **Social/shared countdowns are fragmented.** Several small apps (CountMeIn, CountTogether) do sharing; none combine it with best-in-class widgets. That combination is our wedge.

---

## 2. Reference Product Analysis (the app being cloned)

### 2.1 Identified original
| Attribute | Value |
|---|---|
| App | Countdown (Day Counter: Timer & Widget) |
| Developer | Find Appiness LLC |
| Platform | iOS + watchOS only |
| Rating | 4.8★, ~184,000 ratings |
| Model | Free + one-time IAP ($6.99 lifetime, $3.99 promo) |

### 2.2 Feature inventory (from `ideas/description.md` + screenshots)

**Free tier (original)**
- Unlimited countdown events
- Emoji + custom background colour per event
- Count-up from past events
- Repeat: daily / weekly / monthly / yearly
- Notifications at event time + 1-day / 1-week-before reminders
- Sort by nearest → most distant; "Past" section
- Tags for organisation
- Notes per event
- Count working days only
- Dark mode
- iCloud sync
- Share countdown (image/link)
- Apple Watch complication

**Premium (original)**
- Lock Screen widget
- Home Screen widget
- StandBy widget
- Calendar Auto-Import
- Countdown display format choice (months/days vs days vs h:m:s)

### 2.3 UI patterns observed in screenshots
- **List screen:** full-bleed coloured rows, emoji left, title + full date, large day count right, repeat badge, `PAST` section divider, single FAB-ish "add" button top-right.
- **Detail screen:** solid event colour fills the whole screen, giant emoji, title, date, then two grouped tiles — coarse unit (months/days) and fine unit (h:m:s). Back / Share / Edit / More in the top bar.
- Design language is iOS-native, high-saturation, very low chrome. Legible at a glance — this is the core product value.

### 2.4 Known weaknesses (our opportunities)
| Weakness | Evidence | Our response |
|---|---|---|
| No Android version at all | App Store listing | Ship Android as a first-class citizen, not a port |
| No onboarding/tutorial | Recurring App Store review theme | 3-screen onboarding that ends with the user's first countdown created |
| Widgets paywalled entirely | Listing | Give away 1 basic widget free; paywall styles/multi-event/Live Activity |
| No real-time shared countdowns | Feature list | Shared/collaborative countdowns as a headline premium feature |
| No Live Activity / Dynamic Island | Feature list | Live Activity in the final 24h; Android ongoing-notification equivalent |
| One-time purchase caps LTV | $6.99 IAP | Subscription + lifetime option |

---

## 3. Competitive Landscape

| App | Platform | Scale | Model | Notes |
|---|---|---|---|---|
| Countdown (Find Appiness) | iOS | 184K ratings, 4.8★ | Free + $6.99 lifetime | **Our reference** |
| Countdown Days App & Widget (smsr.com.cw) | Android | 10M+ installs | Free + ads + premium | Dated UI; ad complaints |
| Event Countdown (Beyond Learning) | Android | 130K+ ratings, 4.7★, 1M+ MAU | Freemium | Strong widget story |
| Countdown Widget (me.gira) | Android | — | Freemium | Clean, widget-first |
| Days Matter / Dreamdays | Both | 5M+ | Ads-heavy | Voice memos, categories |
| CountMeIn / CountTogether | Both | Small | Freemium | Shared countdowns only |
| Countdown – Pretty Progress | iOS | — | Freemium | Progress-ring aesthetic, tags |
| **Left: Widgets for Time Left** | iOS | 380 ratings, 4.6★ | Free + $2.99–$69.99 | **Closest threat.** Shared countdowns, 20+ widgets, Live Activity, templates — two of our four differentiators already shipped. Small but directly overlapping |

**Read:** the category is crowded but shallow. Nobody holds all three of (a) premium visual design, (b) full widget/Live-Activity coverage on both platforms, (c) social sharing. Differentiation is achievable in one release cycle.

---

## 4. Target Users & Jobs to Be Done

| Segment | JTBD | Monetization lean |
|---|---|---|
| **Anticipators** (trips, concerts, weddings) — largest, skews 16–34 F | "Let me savour the wait and show people" | Ads + social virality |
| **Life-milestone trackers** (pregnancy, sobriety, retirement, deployment) | "Mark my progress, privately and reliably" | Subscription |
| **Organisers** (parents, teachers, event planners) | "Keep dates in front of me and my group" | Subscription (sharing, calendar import) |
| **Professionals** (deadlines, sprints, notice periods) | "Working-days-only countdown on my home screen" | Subscription |

---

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

---

## 6. Monetization Design

### 6.1 Tier structure (agreed)

| Capability | Free (ad-supported) | Premium |
|---|---|---|
| Events | Unlimited | Unlimited |
| Colours / emoji | Basic palette | Full palette + gradients + photo backgrounds |
| Widgets | **1 widget, 1 style** | All widgets, all styles, multi-event |
| Live Activity / Dynamic Island | ✕ | ✓ |
| Cross-device sync | ✕ (local only) | ✓ |
| Shared countdowns | Join only | Create unlimited |
| Calendar auto-import | ✕ | ✓ |
| Countdown format choice | ✕ | ✓ |
| Tags | 3 | Unlimited |
| Wear OS tile | ✕ | ✓ |
| Apple Watch | *deferred to v1.1* | *deferred to v1.1* |
| Feedback & issue reporting | ✓ | ✓ |
| Ads | Yes | None |

**Rationale on the free widget:** widgets are the retention engine. Paywalling all of them (as the original does) kills the habit loop before it forms and suppresses both ad impressions and eventual conversion. One free widget is the hook; styles and Live Activities are the upsell.

### 6.2 Pricing (agreed, US)
- Monthly: **$2.99**
- Annual: **$14.99** (58% saving — headline offer, 7-day free trial)
- Lifetime: **$29.99** (captures the incumbent's one-time-purchase audience, who have already demonstrated willingness to pay once)
- Regional price ladders for tier-2/3 markets (US ARPDAU runs 4–8× tier-3; price accordingly rather than losing the market)

Annual is the default-selected option on the paywall. Lifetime is positioned as the anchor that makes annual look cheap, and as the migration path for users coming off the incumbent's one-time $6.99 unlock.

### 6.3 Ad strategy (free tier)
- **Formats:** native ad in the list every ~6 rows; rewarded video to temporarily unlock a premium style or an extra widget; interstitial capped at 1 per session, never on the edit/save path.
- **Hard rule:** no ad ever interrupts creating or editing a countdown. The #1 review complaint against Android competitors is exactly this.
- **Rewarded video as a conversion funnel**, not just revenue — a user who watches to unlock a widget style is a warm subscription lead.
- Ad-free is the single most-cited reason people buy in this category; keep it prominent on the paywall.

### 6.4 Revenue model (illustrative, year 1)
Assumptions to validate: 250K installs y1, D30 retention 14% (subscription-app benchmark), free→paid conversion 3%, ad ARPDAU $0.03 on free DAU.

| Line | Y1 estimate |
|---|---|
| Subscribers (3% of installs) | ~7,500 |
| Subscription revenue @ ~$16 blended ARPU | ~$120K |
| Ad revenue (free DAU × $0.03 × 365) | ~$40–70K |
| **Total** | **~$160–190K** |

*These are placeholders. Replace with real numbers once we agree on UA spend and launch markets.*

---

## 7. Non-Functional Requirements
- **Cold start < 1.5s**, list scroll at 60fps with 200+ events
- **Widget refresh accuracy** — no stale day counts across midnight/timezone/DST boundaries (the single most damaging bug class in this category)
- **Offline-first** — the app is fully usable with no network; sync is an enhancement
- **Privacy** — GDPR/CCPA, ATT prompt on iOS, Google Play Data Safety, consent management for ads (UMP/CMP)
- **Accessibility** — Dynamic Type, VoiceOver/TalkBack, colour-contrast-safe palette (current reference design has white-on-light-blue contrast issues)
- **Localisation** — EN at launch; ES, PT-BR, DE, FR, JA, KO by v1.1

---

## 8. Key Risks

| Risk | Impact | Mitigation |
|---|---|---|
| Clone too close → App Store rejection (4.1 Copycats) | High | Distinct brand, icon, and UI language; sharing + Live Activity make it substantively different |
| Widget/notification reliability on Android OEMs (Xiaomi, Samsung battery killers) | High | Native spike in Phase 1; testing matrix on real devices; foreground-service fallback; in-app doctor flow (§5.1) with auto-diagnostics |
| Ads degrade rating below 4.5 | High | Strict placement rules above; A/B ad load; smart review prompt routing unhappy users to feedback rather than the store; monitor rating weekly |
| Shared countdowns require a backend → cost + moderation | Medium | Keep it link-based and minimal; no user-generated public feed in v1 |
| Low subscription conversion (utility apps convert poorly) | Medium | Lifetime tier + rewarded-video funnel + 7-day annual trial |
| Native work concentrated in Phase 7 slips the launch | Medium | Parallel de-risking spike in Phase 1 (§10) |
| Category is crowded, high UA cost | Medium | Lean on organic: share images, template packs, SEO landing pages for shared countdowns |

---

## 9. Success Metrics

| Metric | Target |
|---|---|
| D1 / D7 / D30 retention | 45% / 25% / 14% |
| Widget installed within 3 days | > 40% of actives |
| Free → paid conversion | ≥ 3% |
| Trial → paid | ≥ 45% |
| App Store / Play rating | ≥ 4.6 |
| Shared-countdown invite → install | ≥ 15% |
| Blended ARPDAU | ≥ $0.05 |
| Issue reports resolved within 72h | ≥ 90% |
| Negative-sentiment users routed to feedback instead of store review | ≥ 80% |
| Widget/notification failure reports per 1K actives | < 5 and falling month over month |

---

## 10. Delivery Plan

Native platform work is deliberately sequenced late, so the Flutter core, its data model and its sync layer are stable before we bridge them out to four native surfaces. Widgets read from a settled schema rather than a moving one, which avoids rewriting SwiftUI and Glance code every time the model changes.

| Phase | Duration | Output |
|---|---|---|
| 0. Discovery & decisions | 1 wk | Stack locked, brand identity, this doc signed off |
| 1. Design | 2 wks | Design system, all screens, widget designs, paywall, brand |
| 2. Flutter core app | 4 wks | CRUD, repeats, notifications, tags, working-days, Drift store, dark mode, onboarding, templates |
| 3. Monetization | 2 wks | Paywall, RevenueCat subscriptions, AdMob + UMP consent |
| 4. Backend, sync & sharing | 3 wks | Supabase, cross-platform sync, shared countdowns, deep links |
| 5. Feedback & support tooling | 1 wk | Report flow, diagnostics capture, doctor, smart review prompt, Supabase ticket store |
| 6. Localisation | 1 wk | EN, ES, PT-BR, DE, FR, JA; ARB pipeline; layout overflow pass |
| 7. Web admin console (Next.js) | 2 wks | Feedback inbox, analytics, revenue and quality dashboards (can run in parallel with Phase 7) |
| 8. **Native modules** | 3 wks | iOS widget extension, Live Activity/Dynamic Island, Android Glance widget, Wear OS tile |
| 9. Beta & polish | 2 wks | TestFlight / Play internal test, OEM matrix, a11y |
| 10. Launch | 1 wk | Store listings, ASO, launch assets |
| **Total** | **~22 weeks**, or ~20 if the web admin runs parallel to native modules | |

**Risk of this sequencing, and the mitigation.** Widgets are both our retention engine and our highest-uncertainty work (WidgetKit refresh budgets, OEM battery killers). Putting them in Phase 8 concentrates risk at the end of the schedule. Mitigation: run a **1-week native spike in parallel with Phase 1** — one throwaway SwiftUI widget and one Glance widget reading dummy data through `home_widget` — purely to de-risk the bridge and prove the toolchain. No production code, just certainty.

---

## 11. Decisions — Resolved

| # | Decision | Outcome |
|---|---|---|
| 1 | Tech stack | **Flutter**, locked. Native modules for widgets/Live Activity/Wear, sequenced last (§5.4, §10). Apple Watch deferred to v1.1. |
| 2 | Backend | **Build one**, cross-platform. Supabase — needed for sync, shared countdowns and the feedback ticket store. |
| 3 | v1 scope | **Full scope.** Now ~20 weeks with feedback tooling and localisation broken out. |
| 4 | Ad network | **AdMob**, with UMP consent. Revisit mediation once we have eCPM data at scale. |
| 5 | Pricing | **$2.99/mo · $14.99/yr (7-day trial) · $29.99 lifetime.** Annual default-selected; lifetime retained as anchor and as the migration path for the incumbent's one-time purchasers. |
| 6 | Localisation | **Localise at launch: EN, ES, PT-BR, DE, FR, JA.** Confirmed. |
| 7 | Brand | **`Sooner: Countdown & Widgets`.** Candidate *"Left — Event Tracker"* rejected (§12). Sooner cleared commercially with mitigations (§13); legal clearance pending. Fallback: *Soonly*. Visual identity in Phase 1. |

| 8 | Feedback destination | **Supabase**, with a companion internal web admin for tickets and analytics (§5.4). |
| 9 | Web admin stack | **Next.js + Supabase JS.** |

### Still open
- **Trademark clearance for "Sooner"** — counsel knockout search, domain and handles (§13.5). Blocking before brand spend, not before development starts.

---

## 12. Brand Name Assessment — "Left — Event Tracker"

**Verdict: do not use.** The name is taken by a direct competitor, and it fails on three independent marketing grounds.

### 12.1 Availability — the name is taken, in our exact category

**`Left: Widgets for Time Left`** — Cntxt Limited, iOS, 4.6★ / 380 ratings, free with IAP $2.99–$69.99. It ships countdowns ("Ahead"), **shared countdowns with comments**, 20+ widgets, Live Activity, templates, habits and streaks.

This is worse than a naming collision. It is a competitor already shipping two of our four differentiators under the exact name we were going to launch with. Releasing "Left — Event Tracker" would (a) invite an App Store 4.1 copycat/confusion rejection, (b) send our paid and organic traffic to them, and (c) leave us permanently second in any search for our own brand.

The surrounding space is saturated too:

| App | Store |
|---|---|
| Left: Widgets for Time Left | iOS |
| Time Left — Countdown App | iOS |
| Days Left — Countdown to Event Date | iOS |
| Event Countdown Days Left Counter | iOS |
| Days Left — Events Countdown | Android |
| UNTIL: Countdown & Time Left | Android |
| TimeLeft | Android |
| Countdown App: Event Tracker | iOS — *also claims our descriptor* |

Note the last row: **"Event Tracker" is taken as a descriptor as well.** Both halves of the proposed name are already occupied.

### 12.2 ASO — the word is unrankable

"Left" is one of the highest-frequency words in English and carries almost no commercial search intent in this category. Nobody types "left" into an app store looking for a countdown app. A brand term should either be searched for or be distinctive enough to own; "Left" is neither.

### 12.3 Ambiguity

Standing alone, "Left" reads first as a direction, second as a political position, and third as "departed" — the sense of *remaining* is the least available reading. A brand should not need its own tagline to disambiguate its primary meaning.

### 12.4 It does not survive localisation — and we now launch in six languages

This is the decisive objection given decision #6. "Left" is an English pun on *remaining*, and the pun has no equivalent in any of our other five launch locales:

| Locale | "remaining" |
|---|---|
| ES | queda / quedan |
| PT-BR | resta / faltam |
| DE | übrig / verbleibend |
| FR | restant |
| JA | 残り (nokori) |

In five of six launch markets the name is a meaningless English word. We would be shipping a brand that only works for a sixth of our intended audience.

### 12.5 Trademark

"Left" is a bare common English word used descriptively in its own category. That combination is weak-to-unregistrable — descriptive marks are refused or admitted only on proof of acquired distinctiveness. We would spend on a brand we could never defend, against an incumbent already using it.

### 12.6 Adopted direction

Distinctive brand word + keyword-rich descriptor. The descriptor carries ASO; the brand carries trademark and recall.

**Adopted name: `Sooner: Countdown & Widgets`** (Play title and App Store name, 27 chars — within both stores' 30-char limits).

---

## 13. Brand Clearance — "Sooner"

*Preliminary commercial screening only. This is not a legal clearance opinion — a knockout search by trademark counsel is required before filing (§13.5).*

**Verdict: usable, with mitigations.** It passes the test that "Left" failed — no collision inside our category — but it carries meaningful noise outside it.

### 13.1 Category availability — clear ✅

No countdown, event-tracker or reminder app named "Sooner" exists on the App Store or Google Play. This is the decisive improvement over "Left", where a direct competitor already owned the name. In-store search for "Sooner" returns nothing we would be competing with for our own brand term.

### 13.2 Out-of-category collisions — moderate ⚠️

| Holder | What | Where | Concern |
|---|---|---|---|
| **Sooner** (film streaming) | Consumer subscription streaming app, `sooner.live.be` / `sooner.app.de` | Belgium, **Germany**, **France** | Highest concern. Consumer app, subscription model, Class 9/41, and it operates in **two of our six launch locales** |
| **University of Oklahoma** | "Sooners" / "Boomer Sooner"; Oklahoma is the "Sooner State" | US | Not a block (different goods) but overwhelming search noise in our largest market |
| SOONER, USPTO Serial 99188608 | Class 9 downloadable app, hospitality ordering. Filed 2025-05-16, live | US | Same class, different goods. Design mark (bee + lightning bolt) narrows it. Moderate citation risk |
| Sooner Inc. (oil & gas), Sooner State Bank, Sooner Plains Ag | B2B / regional | US | Noise only |

### 13.3 Localisation — neutral

"Sooner" is an English comparative adverb with no meaning in ES, PT-BR, DE, FR or JA. Unlike "Left", however, there is no *wrong-meaning trap* — it reads as an arbitrary, pronounceable brand word abroad rather than as a failed pun. Acceptable for a brand term; the descriptor does the semantic work in each locale.

### 13.4 SEO and ASO

- **Web SEO for the bare term is unwinnable** — US results are dominated by OU athletics, European results by the streaming service. Do not plan on it.
- **App-store search is scoped to apps and is winnable**, since the category is clear.
- Plan around long-tail: "sooner app", "sooner countdown", "sooner widget", plus the descriptor keywords.
- Secure a distinctive domain — `sooner.app` if free, otherwise `getsooner.app` or `soonerapp.com`. *(Domain availability not yet verified.)*

### 13.5 Required before we commit spend

1. Trademark counsel knockout search, US (USPTO) + EU (EUIPO) + JP, classes 9 and 42, specifically assessing the streaming mark and Serial 99188608
2. Domain acquisition
3. Social handle acquisition — @soonerapp or equivalent across the relevant platforms
4. App Store Connect and Play Console name reservation

### 13.6 Fallback if clearance comes back hostile

**`Soonly`** — invented, retains the same anticipation semantics, no existing holders in any class, materially stronger as a registrable mark, and clean in web search. Hold in reserve pending §13.5.

---

## Sources
- https://apps.apple.com/us/app/countdown/id1403367428
- https://play.google.com/store/apps/details?id=me.gira.widget.countdown
- https://play.google.com/store/apps/details?id=smsr.com.cw
- https://play.google.com/store/apps/details?id=uk.co.beyondlearning.eventcountdown
- https://apps.apple.com/us/app/count-me-in-shared-countdowns/id6673885018
- https://counttogether.app/
- https://apps.apple.com/us/app/countdown-pretty-progress/id1597616326
- https://adapty.io/blog/hybrid-monetization-for-subscription-apps/
- https://gamegrowthadvisor.com/blog/2026-04-02-f2p-monetization-models-comparison-2026/
- https://www.rankred.com/best-countdown-apps/
- https://apps.apple.com/us/app/left-widgets-for-time-left/id6740155884
- https://apps.apple.com/us/app/countdown-app-event-tracker/id6444544231
- https://apps.apple.com/us/app/days-left-countdown-to-event-date/id820954391
- https://play.google.com/store/apps/details?id=com.riseapps.daysleft.countdown
- https://play.google.com/store/apps/details?id=app.until.time
- https://play.google.com/store/apps/details?id=sooner.live.be
- https://play.google.com/store/apps/details?id=sooner.app.de
- https://trademarks.justia.com/991/88/sooner-99188608.html
- https://www.ou.edu/brand/resources/trademarks-and-licensing
