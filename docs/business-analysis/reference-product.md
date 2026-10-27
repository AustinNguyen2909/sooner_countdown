# Business Analysis & Product Plan: reference product

> Split out of [`business-analysis.md`](../business-analysis.md) on 2026-10-27, content unchanged. `§` numbers are business-analysis.md's numbering; its index maps every `§` to a file.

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
