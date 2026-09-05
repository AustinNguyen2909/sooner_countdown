# Sooner — Requirements Specification

**Version:** 1.0
**Date:** 2026-08-31
**Status:** Draft for review
**Companion documents:** [`business-analysis.md`](./business-analysis.md) · [`technical-design.md`](./technical-design.md)

---

## 1. How to Read This Document

### 1.1 Identifier scheme

`FR-<EPIC>-<n>` for functional requirements, `NFR-<n>` for non-functional. Identifiers are permanent — a withdrawn requirement is marked `WITHDRAWN`, never reused or renumbered.

### 1.2 Column conventions

| Column | Values |
|---|---|
| **Pri** | `M` Must (v1 blocking) · `S` Should · `C` Could · `W` Won't (this release) |
| **Tier** | `Free` · `Premium` · `Both` |
| **Rel** | `1.0` · `1.1` |
| **Design** | Section of `technical-design.md` that specifies the mechanism |

### 1.3 Acceptance criteria

Written as Given/When/Then. Every `M` requirement has at least one. Criteria are written to be **executable as tests**, not as prose restatements of the requirement — if a criterion cannot fail, it is not a criterion.

### 1.4 Scope boundary

This document specifies *what the product does*. It does not specify visual design (Phase 1 deliverable) or implementation mechanism (see `technical-design.md`).

---

## 2. Personas

| ID | Persona | Defining need | Tier lean |
|---|---|---|---|
| P1 | **The Anticipator** — trips, concerts, weddings | Savour the wait, show people | Free → ads, sharing |
| P2 | **The Milestone Tracker** — pregnancy, sobriety, retirement | Reliable, private, long-horizon | Premium |
| P3 | **The Organiser** — parents, teachers, planners | Keep dates in front of a group | Premium |
| P4 | **The Professional** — deadlines, notice periods | Working-days countdown, glanceable | Premium |

---

## 3. Epic Index

| Epic | Title | Rel |
|---|---|---|
| EV | Event management | 1.0 |
| CD | Countdown display and time semantics | 1.0 |
| ORG | Organisation — tags, sort, filter | 1.0 |
| NOT | Notifications and reminders | 1.0 |
| WID | Widgets | 1.0 |
| LIV | Live countdown | 1.0 |
| ONB | Onboarding and templates | 1.0 |
| SHR | Sharing | 1.0 |
| SYN | Sync and account | 1.0 |
| MON | Monetization | 1.0 |
| FBK | Feedback and support | 1.0 |
| SET | Settings and personalisation | 1.0 |
| LOC | Localisation and accessibility | 1.0 |
| ADM | Admin console | 1.0 |
| CAL | Calendar auto-import | 1.1 |

---

## 4. EV — Event Management

> **As any user, I want to create and manage countdowns for the dates that matter to me, so that I can see how long is left at a glance.**

| ID | Requirement | Pri | Tier | Rel | Design |
|---|---|---|---|---|---|
| FR-EV-01 | Create an unlimited number of events | M | Both | 1.0 | §4.1 |
| FR-EV-02 | An event has a title (1–120 chars, required) | M | Both | 1.0 | §4.1 |
| FR-EV-03 | An event has a single emoji, defaulting to one inferred from the title | M | Both | 1.0 | §4.1 |
| FR-EV-04 | An event has a background colour from a basic palette (Free) or the full palette with gradients (Premium) | M | Both | 1.0 | §6.1 BA |
| FR-EV-05 | An event is either **all-day** (a floating calendar date) or **timed** (a specific instant with a timezone) | M | Both | 1.0 | §4.3 |
| FR-EV-06 | An event may carry free-text notes | M | Both | 1.0 | §4.1 |
| FR-EV-07 | Edit any field of an existing event | M | Both | 1.0 | §5.2 |
| FR-EV-08 | Delete an event, with undo available for 5 seconds | M | Both | 1.0 | §5.2 |
| FR-EV-09 | Events with a past date count **up** rather than down, and appear in a separate Past section | M | Both | 1.0 | §7.2 |
| FR-EV-10 | An event may repeat daily, weekly, monthly or yearly, with an interval | M | Both | 1.0 | §7.3 |
| FR-EV-11 | An event may be pinned, which prioritises it for widget display | S | Both | 1.0 | §9.2 |
| FR-EV-12 | An event may be marked to count only working days, with a configurable workweek | M | Premium | 1.0 | §7.4 |
| FR-EV-13 | Duplicate an existing event | C | Both | 1.0 | — |
| FR-EV-14 | Public holidays are excluded from working-day counts | W | Premium | — | §7.4 |

### Acceptance criteria

**AC-EV-05a — all-day events do not move across timezones**
```gherkin
Given an all-day event "Christmas" on 25 December 2026
  And the device timezone is Asia/Ho_Chi_Minh
 When the device timezone changes to America/Los_Angeles
 Then the event still shows 25 December 2026
  And the day count is recomputed against the new local midnight
```

**AC-EV-05b — timed events are absolute**
```gherkin
Given a timed event "Flight" at 2026-07-19 14:35 in Europe/London
 When the device timezone changes to Asia/Tokyo
 Then the event displays 22:35 local time on 19 July 2026
  And the original time and zone remain visible on the detail screen
```

**AC-EV-09 — count-up**
```gherkin
Given an event dated 3 days ago
 When the user views the list
 Then the event appears under "Past" showing "3 days ago"
```

**AC-EV-10 — recurrence edge cases**
```gherkin
Given a yearly event on 29 February
 When the next occurrence falls in a non-leap year
 Then it occurs on 28 February

Given a monthly event on the 31st
 When the next occurrence falls in a 30-day month
 Then it occurs on the last day of that month
```

**AC-EV-12 — working days**
```gherkin
Given an event 10 calendar days away with workweek Mon–Fri
  And today is Monday
 When the user views the countdown
 Then it shows 8 working days
```

---

## 5. CD — Countdown Display and Time Semantics

> **As any user, I want the number I see to be correct, always, on every surface.**

| ID | Requirement | Pri | Tier | Rel | Design |
|---|---|---|---|---|---|
| FR-CD-01 | The list shows each event's remaining whole days | M | Both | 1.0 | §7.2 |
| FR-CD-02 | The detail screen shows a coarse unit (months + days) and a fine unit (h:m:s) | M | Both | 1.0 | — |
| FR-CD-03 | The countdown display format is selectable: auto, days, months+days, full, h:m:s | M | Premium | 1.0 | §4.1 |
| FR-CD-04 | Counts update automatically at local midnight without the app being reopened | M | Both | 1.0 | §7.5 |
| FR-CD-05 | Counts remain correct across DST transitions, timezone changes and leap years | M | Both | 1.0 | §7.2 |
| FR-CD-06 | An event occurring today displays "Today", not "0 days" | M | Both | 1.0 | §17 |
| FR-CD-07 | An event occurring tomorrow displays "Tomorrow" | S | Both | 1.0 | §17 |

### Acceptance criteria

**AC-CD-04 — midnight rollover**
```gherkin
Given an event 5 days away
  And the app is open in the foreground at 23:59:58 local time
 When the clock passes local midnight
 Then within 2 seconds the count displays 4 days
  And no user interaction was required
```

**AC-CD-05a — DST does not shift the count**
```gherkin
Given an all-day event 10 days away
  And a DST transition occurs within those 10 days
 When the count is computed
 Then it shows 10 days, not 9 or 11
```

**AC-CD-05b — calendar days, not elapsed hours**
```gherkin
Given an all-day event tomorrow
  And the current local time is 23:00
 When the count is computed
 Then it shows 1 day, not 0
```

---

## 6. ORG — Organisation

> **As a user with many countdowns, I want to find and group them, so the list stays useful past ten events.**

| ID | Requirement | Pri | Tier | Rel | Design |
|---|---|---|---|---|---|
| FR-ORG-01 | Create tags with a name and colour | M | Both | 1.0 | §4.2 |
| FR-ORG-02 | Free tier is limited to 3 tags; Premium is unlimited | M | Both | 1.0 | §4.2 |
| FR-ORG-03 | Assign multiple tags to an event | M | Both | 1.0 | §4.2 |
| FR-ORG-04 | Filter the list by one or more tags | M | Both | 1.0 | §5.1 |
| FR-ORG-05 | Sort by soonest first (default), or by creation date, or alphabetically | M | Both | 1.0 | §5.1 |
| FR-ORG-06 | Search events by title and notes | S | Both | 1.0 | — |
| FR-ORG-07 | The list renders 200+ events at 60fps | M | Both | 1.0 | §5.1, NFR-02 |

### Acceptance criteria

**AC-ORG-02 — free tag limit**
```gherkin
Given a Free user with 3 tags
 When they attempt to create a fourth
 Then creation is blocked
  And the paywall is presented with tags as the highlighted benefit
```

---

## 7. NOT — Notifications and Reminders

> **As any user, I want to be reminded before the date arrives, because a countdown I forget to look at has failed.**

| ID | Requirement | Pri | Tier | Rel | Design |
|---|---|---|---|---|---|
| FR-NOT-01 | Receive a notification at the event time | M | Both | 1.0 | §8.1 |
| FR-NOT-02 | Optionally receive reminders 1 day and 1 week before | M | Both | 1.0 | §8.2 |
| FR-NOT-03 | Set a custom reminder offset | M | Premium | 1.0 | §8.2 |
| FR-NOT-04 | Notification permission is requested at the first reminder-setting action, never at launch | M | Both | 1.0 | §8.1 |
| FR-NOT-05 | Reminders fire correctly after a device reboot | M | Both | 1.0 | §8.1 |
| FR-NOT-06 | Reminders fire at the intended local time after a timezone change | M | Both | 1.0 | §7.1 |
| FR-NOT-07 | When the configured reminder set exceeds the platform scheduling limit, Settings discloses which reminders are actually scheduled | M | Both | 1.0 | §8.3 |
| FR-NOT-08 | The scheduling window advances without the user opening the app | M | Both | 1.0 | §8.3 |

### Acceptance criteria

**AC-NOT-07 — honest disclosure at the platform limit**

This is the requirement that prevents our worst silent failure. iOS permits only 64 pending local notifications; a user with 40 events and 3 reminders each has configured 120.

```gherkin
Given an iOS user whose configured reminders exceed the 60-slot scheduling window
 When they open Settings > Notifications
 Then the app states how many reminders are scheduled and how far ahead coverage extends
  And it does not imply that all configured reminders will fire
```

**AC-NOT-08 — window advances unattended**
```gherkin
Given a user who has not opened the app for 30 days
  And whose reminders extend beyond the initial scheduling window
 When a sentinel notification at the window edge is delivered
 Then a background refresh reschedules the next window
  And upcoming reminders continue to fire
```

**AC-NOT-05 — reboot survival**
```gherkin
Given a scheduled reminder 2 days out
 When the device is rebooted
 Then the reminder still fires at the correct local time
```

---

## 8. WID — Widgets

> **As any user, I want my countdown visible without opening the app — because that is the whole point.**

| ID | Requirement | Pri | Tier | Rel | Design |
|---|---|---|---|---|---|
| FR-WID-01 | One home screen widget in one style is available on the **Free** tier | M | Free | 1.0 | §6.1 BA |
| FR-WID-02 | All widget surfaces, styles and multi-event layouts are Premium | M | Premium | 1.0 | §6.1 BA |
| FR-WID-03 | iOS: Home Screen widget, small/medium/large | M | Both | 1.0 | §9.3 |
| FR-WID-04 | iOS: Lock Screen widgets — rectangular, circular, inline | M | Premium | 1.0 | §9.3 |
| FR-WID-05 | iOS: StandBy support | M | Premium | 1.0 | §9.3 |
| FR-WID-06 | Android: home screen widget, multiple sizes | M | Both | 1.0 | §9.4 |
| FR-WID-07 | Widgets render correct values after a cold boot with the app never launched | M | Both | 1.0 | §2.2, §9.2 |
| FR-WID-08 | Widgets update at local midnight without the app running | M | Both | 1.0 | §7.5 |
| FR-WID-09 | iOS widgets support second-resolution live countdown | S | Premium | 1.0 | §9.3 |
| FR-WID-10 | Android widgets display **minute resolution at finest** | M | Both | 1.0 | §9.4 |
| FR-WID-11 | The user selects which event(s) a widget displays | M | Both | 1.0 | §9.2 |
| FR-WID-12 | Shared events appear on widgets, visually flagged as shared | S | Premium | 1.0 | §9.7 |
| FR-WID-13 | Wear OS tile showing the next event at day resolution | S | Premium | 1.0 | §9.6 |
| FR-WID-14 | Wear OS complications | W | Premium | — | §9.6 |
| FR-WID-15 | Apple Watch app | W | Premium | — | §5.4 BA |

### Acceptance criteria

**AC-WID-07 — cold boot correctness**

The defining widget requirement. A widget that needs the app to have run is not a widget.

```gherkin
Given a widget placed on the home screen
  And the device has been rebooted
  And the Sooner app has not been launched since reboot
 When the user views the home screen
 Then the widget shows the correct remaining count for the selected event
```

**AC-WID-08 — unattended midnight update**
```gherkin
Given a widget showing "5 days left"
  And the app is not running
 When the device local clock passes midnight
 Then within 5 minutes the widget shows "4 days left"
```

**AC-WID-10 — no per-second Android updates**
```gherkin
Given an Android home screen widget
 When any display format is selected
 Then the finest resolution offered is minutes
  And the widget is not updated more than once per minute
```

*Rationale: per-second widget updates on Android drain battery and trigger OEM power-manager termination, which costs more in reliability than the feature returns. This is a deliberate platform asymmetry, not an omission.*

---

## 9. LIV — Live Countdown

> **As an anticipator, I want the final hours to feel live, so the excitement builds.**

| ID | Requirement | Pri | Tier | Rel | Design |
|---|---|---|---|---|---|
| FR-LIV-01 | iOS: a Live Activity appears on the Lock Screen in the final hours before a timed event | M | Premium | 1.0 | §10.1 |
| FR-LIV-02 | iOS: the Live Activity is presented in the Dynamic Island on supporting devices | M | Premium | 1.0 | §10.2 |
| FR-LIV-03 | The Live Activity starts at **T-8h**, consistent with the ActivityKit budget | M | Premium | 1.0 | §10.1 |
| FR-LIV-04 | The Live Activity ends at the event instant and is dismissed 1 hour later | M | Premium | 1.0 | §10.2 |
| FR-LIV-05 | The feature is described in UI as covering "the final hours", never "24 hours" | M | Premium | 1.0 | §10.1 |
| FR-LIV-06 | Android: an ongoing, silent, dismissible notification with a native ticking chronometer | M | Premium | 1.0 | §10.3 |
| FR-LIV-07 | The live countdown can be disabled per event and globally | M | Premium | 1.0 | §12 |

### Acceptance criteria

**AC-LIV-03 — the budget is honoured**
```gherkin
Given a timed event
 When the current time reaches 8 hours before the event instant
 Then a Live Activity is started
  And it remains active until the event instant without being system-terminated
```

**AC-LIV-05 — no promise we cannot keep**

ActivityKit terminates Live Activities after 8 hours. Marketing or UI copy promising a 24-hour live countdown would be a claim the platform cannot honour.

```gherkin
Given any UI or store copy describing the live countdown
 When it is reviewed
 Then it does not state or imply a duration longer than 8 hours
```

---

## 10. ONB — Onboarding and Templates

> **As a new user, I want to understand the app immediately — the incumbent's most repeated review complaint is that it never taught them anything.**

| ID | Requirement | Pri | Tier | Rel | Design |
|---|---|---|---|---|---|
| FR-ONB-01 | First run presents a guided flow that **ends with the user's first countdown created** | M | Both | 1.0 | §5.1 BA |
| FR-ONB-02 | Onboarding is skippable at any step | M | Both | 1.0 | — |
| FR-ONB-03 | Template packs are offered: holidays by country, sports seasons, school terms, paydays, religious calendars | M | Both | 1.0 | §5.1 BA |
| FR-ONB-04 | Templates are localised per launch locale, with country-appropriate defaults | M | Both | 1.0 | §17 |
| FR-ONB-05 | The user is prompted to add a widget after creating their second event | S | Both | 1.0 | — |
| FR-ONB-06 | No paywall is shown during onboarding | M | Both | 1.0 | — |

### Acceptance criteria

**AC-ONB-01 — activation, not explanation**
```gherkin
Given a first-time user
 When they complete the onboarding flow without skipping
 Then at least one event exists in their list
  And they have seen how to reach event creation again
```

**AC-ONB-06 — no paywall before value**

Presenting a paywall to a user who has not yet created a countdown converts poorly and rates badly.

```gherkin
Given a first-time user in the onboarding flow
 When they progress through every step
 Then no purchase screen is presented
```

---

## 11. SHR — Sharing

> **As an anticipator, I want to count down together with the people I am counting down toward.**

| ID | Requirement | Pri | Tier | Rel | Design |
|---|---|---|---|---|---|
| FR-SHR-01 | Share an event, producing a link and a join code | M | Premium | 1.0 | §12.1 |
| FR-SHR-02 | Free users may **join** shared countdowns but not create them | M | Both | 1.0 | §6.1 BA |
| FR-SHR-03 | Opening a share link with the app installed opens the app directly | M | Both | 1.0 | §12.2 |
| FR-SHR-04 | Opening a share link without the app shows a public web countdown and an install prompt | M | Both | 1.0 | §12.2 |
| FR-SHR-05 | Members see the owner's changes; only the owner can edit | M | Both | 1.0 | §12.3 |
| FR-SHR-06 | Members can react to a shared countdown and see who else is counting | S | Both | 1.0 | §4.2 |
| FR-SHR-07 | The owner can revoke a share, removing it from members' devices and widgets | M | Premium | 1.0 | §12.4 |
| FR-SHR-08 | Generate a share image sized for Instagram Stories and WhatsApp | M | Both | 1.0 | §5.1 BA |
| FR-SHR-09 | Owner edits propagate to a foregrounded member app within seconds | S | Both | 1.0 | §12.4 |
| FR-SHR-10 | Owner edits are guaranteed to appear on the member's next app open | M | Both | 1.0 | §12.4 |
| FR-SHR-11 | Collaborative editing by members | W | — | — | §12.3 |

### Acceptance criteria

**AC-SHR-04 — the web fallback is a real page**
```gherkin
Given a share link
 When it is opened on a device without the app
 Then a server-rendered page shows the live countdown
  And the page is indexable by search engines
  And an install call-to-action is present
```

**AC-SHR-10 — convergence is guaranteed, not best-effort**

Push and Realtime accelerate propagation but neither is reliable (§6.6). The guarantee rests on the foreground pull.

```gherkin
Given a member device with push disabled and the app terminated
  And the owner has changed the shared event's date
 When the member next opens the app
 Then the updated date is shown
```

**AC-SHR-07 — revocation removes the orphan**
```gherkin
Given a member with a shared event on their widget
 When the owner revokes the share
 Then on the member's next sync the event is removed from their list and widget payload
```

---

## 12. SYN — Sync and Account

> **As a milestone tracker, I want my countdowns on every device I own, and I want them to survive losing my phone.**

| ID | Requirement | Pri | Tier | Rel | Design |
|---|---|---|---|---|---|
| FR-SYN-01 | The app is fully usable with no network connection, indefinitely | M | Both | 1.0 | §2.2 |
| FR-SYN-02 | No account is required to use the Free tier | M | Free | 1.0 | §11.1 |
| FR-SYN-03 | Cross-device sync is a Premium feature | M | Premium | 1.0 | §11.2 |
| FR-SYN-04 | Sign in with Apple, Google, or email magic link | M | Both | 1.0 | §11.1 |
| FR-SYN-05 | Creating an account preserves all data created before signing in | M | Both | 1.0 | §11.1 |
| FR-SYN-06 | Concurrent edits on two offline devices converge deterministically without data loss on unrelated fields | M | Premium | 1.0 | §6.4 |
| FR-SYN-07 | Deletion on one device propagates to all devices | M | Premium | 1.0 | §6.4 |
| FR-SYN-08 | Sync failures are surfaced in Settings with a route to file a report | M | Premium | 1.0 | §6.2 |
| FR-SYN-09 | Export all data as JSON | M | Both | 1.0 | §16 |
| FR-SYN-10 | Delete the account and all associated server data | M | Both | 1.0 | §16 |

### Acceptance criteria

**AC-SYN-01 — offline is a first-class state**
```gherkin
Given a device in airplane mode since installation
 When the user creates, edits, views and deletes events
 Then every operation succeeds
  And no loading indicator or error is shown for any of them
```

**AC-SYN-06 — field-level merge**

Whole-row last-write-wins would silently discard the colour change. This is the requirement that prevents it.

```gherkin
Given an event synced to device A and device B, both offline
 When A changes the title
  And B changes the colour
  And both devices come online
 Then the event has A's title and B's colour on both devices
```

**AC-SYN-07 — deletion wins over stale edit**
```gherkin
Given an event deleted on device A while device B is offline
 When B, holding an older edit to that event, comes online
 Then the event remains deleted on both devices
```

**AC-SYN-05 — anonymous upgrade preserves data**
```gherkin
Given a user with 12 events created without an account
 When they sign in with Apple
 Then all 12 events remain, and are associated with the new identity
```

---

## 13. MON — Monetization

> **As the business, we need revenue from both paying and non-paying users without damaging the product.**

### 13.1 Subscription

| ID | Requirement | Pri | Tier | Rel | Design |
|---|---|---|---|---|---|
| FR-MON-01 | Three products: monthly $2.99, annual $14.99 with 7-day trial, lifetime $29.99 | M | — | 1.0 | §13.1 |
| FR-MON-02 | All three grant a single `premium` entitlement | M | — | 1.0 | §13.1 |
| FR-MON-03 | Annual is the default-selected option on the paywall | M | — | 1.0 | §6.2 BA |
| FR-MON-04 | Restore purchases is reachable without an account | M | — | 1.0 | §13.1 |
| FR-MON-05 | Entitlement is honoured offline from cache | M | — | 1.0 | §13.1 |
| FR-MON-06 | Server-side features (sync, share creation) verify entitlement in the backend, not the client | M | — | 1.0 | §11.2 |
| FR-MON-07 | Paywall content and pricing are configurable without an app release | S | — | 1.0 | §13.1 |
| FR-MON-08 | Regional price ladders for tier-2/3 markets | S | — | 1.0 | §6.2 BA |
| FR-MON-09 | Losing entitlement never deletes data; premium features degrade to read-only | M | — | 1.0 | — |

### 13.2 Advertising

| ID | Requirement | Pri | Tier | Rel | Design |
|---|---|---|---|---|---|
| FR-MON-10 | Ads are shown only to Free users | M | Free | 1.0 | §13.2 |
| FR-MON-11 | The ad SDK is **not initialised at all** for entitled users | M | Premium | 1.0 | §13.2 |
| FR-MON-12 | Native ads appear in the event list no more often than every 6 rows, never in the first screenful | M | Free | 1.0 | §13.2 |
| FR-MON-13 | **No ad may appear in, interrupt, or follow the create/edit/save flow** | M | Free | 1.0 | §13.2 |
| FR-MON-14 | At most one interstitial per session, never in the first session of the day | M | Free | 1.0 | §13.2 |
| FR-MON-15 | Rewarded video is user-initiated only, and unlocks a premium style temporarily | M | Free | 1.0 | §13.2 |
| FR-MON-16 | Consent is collected in the order UMP → ATT → SDK initialisation | M | Free | 1.0 | §13.2 |

### Acceptance criteria

**AC-MON-13 — the inviolable rule**

This is the single most-cited complaint against every Android competitor in the category. It is a release-blocking defect, not a tuning parameter.

```gherkin
Given a Free user
 When they open event creation, edit any field, and save
 Then no advertisement of any format is displayed at any point in that flow
  And no advertisement is displayed on the immediately following screen
```

**AC-MON-16 — consent ordering**

Initialising the ad SDK before consent resolves is a policy violation; ATT before UMP is the wrong order.

```gherkin
Given a first launch in the EEA
 When the app starts
 Then the UMP consent form is presented first
  And the ATT prompt is presented only after UMP resolves
  And the ads SDK is initialised only after both have resolved
```

**AC-MON-11 — entitled users are not tracked**
```gherkin
Given a user with an active premium entitlement
 When the app runs for a full session
 Then no ad SDK initialisation occurs
  And no ad network request is made
```

**AC-MON-09 — lapsing is not punitive**
```gherkin
Given a user with 50 events and 10 tags whose subscription lapses
 When they open the app
 Then all 50 events and 10 tags remain visible and readable
  And no data is deleted
```

---

## 14. FBK — Feedback and Support

> **As a user whose widget stopped updating, I want to tell someone in ten seconds. As the business, we need that report to be debuggable.**

| ID | Requirement | Pri | Tier | Rel | Design |
|---|---|---|---|---|---|
| FR-FBK-01 | Feedback and issue reporting is available to **all users**, never paywalled | M | Both | 1.0 | §14.1 |
| FR-FBK-02 | Reachable from Settings, and via optional shake-to-report | M | Both | 1.0 | §14.1 |
| FR-FBK-03 | Reports are categorised: bug, widget not updating, notification didn't fire, billing, feature request, other | M | Both | 1.0 | §14.2 |
| FR-FBK-04 | Diagnostics are attached automatically, containing **no PII** | M | Both | 1.0 | §14.2 |
| FR-FBK-05 | The exact diagnostics payload is shown to the user before submission | M | Both | 1.0 | §14.2 |
| FR-FBK-06 | The user may attach and annotate a screenshot | S | Both | 1.0 | §11.4 |
| FR-FBK-07 | Email is optional; a reply is sent if provided | M | Both | 1.0 | §14.2 |
| FR-FBK-08 | Every submission returns a ticket reference | M | Both | 1.0 | §14.2 |
| FR-FBK-09 | A **doctor flow** runs before ticket submission is offered | M | Both | 1.0 | §14.3 |
| FR-FBK-10 | The doctor checks notification permission, exact alarm permission, battery optimisation, widget payload freshness, and fires a test notification | M | Both | 1.0 | §14.3 |
| FR-FBK-11 | The doctor deep-links to vendor-specific settings for MIUI, One UI, EMUI and ColorOS | M | Both | 1.0 | §14.3 |
| FR-FBK-12 | Submissions are rate-limited | M | Both | 1.0 | §11.3 |
| FR-FBK-13 | A satisfaction prompt routes happy users to the store review sheet and unhappy users to the feedback form | M | Both | 1.0 | §14.4 |
| FR-FBK-14 | The review prompt appears at most once per 120 days, after ≥3 sessions and ≥1 event created | M | Both | 1.0 | §14.4 |
| FR-FBK-15 | Public feature-request board with upvoting | W | Both | — | §5.2 BA |

### Acceptance criteria

**AC-FBK-04 — diagnostics carry no content**
```gherkin
Given a user with events titled with personal information
 When they submit a feedback report
 Then the diagnostics payload contains no event titles, notes, tag names or email
  And contains only counts, versions, permission states and error codes
```

**AC-FBK-09 — deflect before escalating**
```gherkin
Given an Android user reporting "notification didn't fire"
  And whose battery optimisation exemption is not granted
 When they open the report flow
 Then the doctor identifies the battery optimisation issue
  And deep-links to the vendor settings screen
  And offers ticket submission only after the check is completed or skipped
```

**AC-FBK-13 — the rating gate**

Directly protects the ≥4.6 store rating target.

```gherkin
Given an eligible user
 When the satisfaction prompt is shown
  And the user indicates dissatisfaction
 Then the feedback form is presented
  And the platform store review sheet is NOT presented
```

---

## 15. SET — Settings and Personalisation

| ID | Requirement | Pri | Tier | Rel | Design |
|---|---|---|---|---|---|
| FR-SET-01 | Dark mode, following system or forced light/dark | M | Both | 1.0 | — |
| FR-SET-02 | Default workweek configuration | M | Premium | 1.0 | §7.4 |
| FR-SET-03 | Default reminder offsets for new events | S | Both | 1.0 | §8.2 |
| FR-SET-04 | Notification status view disclosing actual scheduling coverage | M | Both | 1.0 | §8.3 |
| FR-SET-05 | Sync status, last successful sync, and pending operation count | M | Premium | 1.0 | §6.2 |
| FR-SET-06 | Manage subscription, restore purchases | M | Both | 1.0 | §13.1 |
| FR-SET-07 | Privacy settings including consent re-presentation | M | Free | 1.0 | §13.2 |
| FR-SET-08 | Data export and account deletion | M | Both | 1.0 | §16 |
| FR-SET-09 | Custom photo backgrounds and font choices | W | Premium | — | §5.2 BA |

---

## 16. LOC — Localisation and Accessibility

| ID | Requirement | Pri | Tier | Rel | Design |
|---|---|---|---|---|---|
| FR-LOC-01 | Full UI localisation in EN, ES, PT-BR, DE, FR, JA | M | Both | 1.0 | §17 |
| FR-LOC-02 | Store listings localised in all six locales | M | — | 1.0 | §17 |
| FR-LOC-03 | Countdown strings use ICU plurals; no string concatenation | M | Both | 1.0 | §17 |
| FR-LOC-04 | Dates and numbers formatted per locale | M | Both | 1.0 | §17 |
| FR-LOC-05 | Widgets format consistently with the app in the user's locale | M | Both | 1.0 | §9.2 |
| FR-LOC-06 | No layout overflow at 1.4× string length in any locale | M | Both | 1.0 | §17 |
| FR-LOC-07 | Full VoiceOver and TalkBack support, including countdown values read as meaningful phrases | M | Both | 1.0 | §7 BA |
| FR-LOC-08 | Dynamic Type / font scaling support up to the platform maximum | M | Both | 1.0 | §7 BA |
| FR-LOC-09 | All text meets WCAG AA contrast against its event colour | M | Both | 1.0 | §7 BA |

### Acceptance criteria

**AC-LOC-03 — plurals, not concatenation**
```gherkin
Given the locale is Japanese
 When an event is 1 day away
 Then the string is rendered from a single ICU-pluralised resource
  And no runtime concatenation of number and unit occurs

Given the locale is any of the six
 When an event is 0, 1, 2 or 5 days away
 Then the grammatically correct form for that locale and count is displayed
```

**AC-LOC-09 — contrast on every palette colour**

The reference app has white-on-light-blue combinations that fail AA.

```gherkin
Given any colour in the event palette
 When white or black foreground text is placed on it
 Then the chosen foreground achieves at least 4.5:1 contrast ratio
```

---

## 17. ADM — Admin Console

> **Internal only. Never exposed to end users.**

| ID | Requirement | Pri | Rel | Design |
|---|---|---|---|---|
| FR-ADM-01 | Access restricted to accounts holding a staff claim | M | 1.0 | §15 |
| FR-ADM-02 | Feedback inbox filterable by category, status, platform, app version, locale | M | 1.0 | §15.1 |
| FR-ADM-03 | Diagnostics and screenshot displayed inline on each ticket | M | 1.0 | §15.1 |
| FR-ADM-04 | Ticket status workflow and email reply | M | 1.0 | §15.1 |
| FR-ADM-05 | Activation funnel: install → first countdown → widget installed → paywall view → trial → paid | M | 1.0 | §15.1 |
| FR-ADM-06 | Retention cohorts, D1/D7/D30 by install week | M | 1.0 | §15.1 |
| FR-ADM-07 | Revenue: MRR, churn, trial conversion, ad ARPDAU | M | 1.0 | §15.1 |
| FR-ADM-08 | Quality view: crash rate and feedback volume **by app version** | M | 1.0 | §15.1 |
| FR-ADM-09 | Analytics migration triggers displayed against their thresholds | S | 1.0 | §15.2 |
| FR-ADM-10 | Service-role credentials never reach the browser | M | 1.0 | §15 |

### Acceptance criteria

**AC-ADM-08 — regression detection**

This is the view that tells us whether a release broke widgets.

```gherkin
Given feedback tickets across multiple app versions
 When the quality view is opened
 Then ticket volume per category is charted by app version
  And a version-over-version increase in "widget not updating" is visually apparent
```

---

## 18. CAL — Calendar Auto-Import (v1.1)

| ID | Requirement | Pri | Tier | Rel | Design |
|---|---|---|---|---|---|
| FR-CAL-01 | Connect one or more device calendars | M | Premium | 1.1 | §22.1 |
| FR-CAL-02 | Filter imported events by calendar and optional keyword | M | Premium | 1.1 | §22.2 |
| FR-CAL-03 | Imported events are auto-tagged | M | Premium | 1.1 | §22.2 |
| FR-CAL-04 | Import runs automatically and on an ongoing basis | M | Premium | 1.1 | §22.4 |
| FR-CAL-05 | Re-running import is idempotent — no duplicates | M | Premium | 1.1 | §22.3 |
| FR-CAL-06 | Source date changes update the countdown and reschedule reminders | M | Premium | 1.1 | §22.5 |
| FR-CAL-07 | Locally edited titles are not overwritten by source changes | M | Premium | 1.1 | §22.5 |
| FR-CAL-08 | **A source event deleted from the calendar orphans the countdown; it is never auto-deleted** | M | Premium | 1.1 | §22.5 |
| FR-CAL-09 | Import is limited to future events within 24 months, capped at 200 per rule | M | Premium | 1.1 | §22.4 |

### Acceptance criteria

**AC-CAL-05 — idempotency is what makes automation safe**
```gherkin
Given a calendar with 20 matching events already imported
 When the import runs again
 Then no duplicate countdowns are created
```

**AC-CAL-08 — orphan, never delete**

Calendar sync glitches, revoked account access, and a temporarily unavailable calendar are indistinguishable from a genuine deletion. Auto-deleting on that signal would destroy countdowns a user may have kept for months.

```gherkin
Given an imported countdown whose source calendar event no longer exists
 When the import runs
 Then the countdown is retained
  And its source link is detached
  And it is flagged in the UI as no longer linked
  And the user is offered, but never forced, the option to delete it
```

---

## 19. Non-Functional Requirements

| ID | Requirement | Target | Design |
|---|---|---|---|
| NFR-01 | Cold start to interactive | < 1.5s on a mid-tier 2023 device | §3 |
| NFR-02 | List scroll performance | 60fps with 200+ events | §5.1 |
| NFR-03 | Countdown accuracy | Zero off-by-one across DST, leap years, timezone changes | §7.2 |
| NFR-04 | Offline capability | Full core functionality, indefinitely, no network | §2.2 |
| NFR-05 | Widget cold-boot correctness | Correct without the app ever having run since boot | §9.2 |
| NFR-06 | Crash-free sessions | ≥ 99.5% | §20 |
| NFR-07 | Sync convergence | Within 60s of both devices being online | §6 |
| NFR-08 | Privacy compliance | GDPR, CCPA, ATT, Play Data Safety, App Store privacy labels | §16 |
| NFR-09 | Accessibility | WCAG AA contrast; full screen-reader support | §17 |
| NFR-10 | Localisation | 6 locales at launch, no truncation at 1.4× length | §17 |
| NFR-11 | Test coverage | 100% of `core/time` and `core/sync` | §19 |
| NFR-12 | Store rating | ≥ 4.6 sustained | §14.4 |

---

## 20. Traceability

### 20.1 Business objective → requirements

| Objective (BA doc) | Requirements |
|---|---|
| Android as a first-class citizen | FR-WID-06, FR-WID-10, FR-LIV-06, FR-FBK-11, §9.5 mitigations |
| Onboarding gap in the incumbent | FR-ONB-01…06 |
| Widgets not fully paywalled | FR-WID-01, FR-WID-02 |
| Live countdown differentiator | FR-LIV-01…07 |
| Shared countdowns differentiator | FR-SHR-01…10 |
| Feedback differentiator | FR-FBK-01…14 |
| Hybrid monetization | FR-MON-01…16 |
| Rating ≥ 4.6 | FR-MON-13, FR-FBK-13, FR-NOT-07, NFR-12 |
| Six-locale launch | FR-LOC-01…06 |

### 20.2 Risk → mitigating requirement

| Risk (BA §8) | Mitigated by |
|---|---|
| OEM widget/notification unreliability | FR-NOT-05, FR-NOT-08, FR-FBK-09…11, FR-ADM-08 |
| Ads degrade rating | FR-MON-12…14, FR-FBK-13 |
| Low subscription conversion | FR-MON-03, FR-MON-15, FR-ONB-06 |
| App Store copycat rejection | FR-LIV-01, FR-SHR-01, distinct brand (BA §13) |
| Sharing backend cost and moderation | FR-SHR-05 (no member writes), FR-SHR-11 withdrawn |

---

## 21. Deferred to a Later Release

Recorded so they are not silently lost.

| ID | Requirement | Reason |
|---|---|---|
| FR-EV-14 | Public holiday exclusion | Dataset build + annual curation commitment (TD §7.4) |
| FR-WID-14 | Wear OS complications | Surface area vs. incremental value |
| FR-WID-15 | Apple Watch app | Flutter has no watchOS target; standalone SwiftUI app required |
| FR-SHR-11 | Collaborative editing | Merge complexity across untrusted parties, unproven demand |
| FR-SET-09 | Photo backgrounds, custom fonts | Post-launch personalisation |
| FR-FBK-15 | Feature-request board | Needs a user base to be meaningful |

---

## 22. Open Items

1. **Template pack contents** — which holidays, sports and school calendars per launch locale, and who sources them?
2. **Free-tier widget style** — which single style is given away? It should be the most useful, not the least attractive; the choice materially affects both retention and conversion.
3. **Rewarded video unlock duration** — how long does a style stay unlocked? Longer builds habit and warms the lead; shorter drives conversion.
4. **Holiday dataset scope** — carried over from `technical-design.md` §21.
