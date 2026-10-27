# Business Analysis & Product Plan: monetization

> Split out of [`business-analysis.md`](../business-analysis.md) on 2026-10-27, content unchanged. `§` numbers are business-analysis.md's numbering; its index maps every `§` to a file.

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
