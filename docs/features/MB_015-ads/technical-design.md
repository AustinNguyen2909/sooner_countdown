# Technical & Integration Design: excerpt

> Split out of [`technical-design.md`](../../technical-design.md) on 2026-10-27, content unchanged. `§` numbers are technical-design.md's numbering; its index maps every `§` to a file. Backend direction: see this folder's README and DECISIONS.


## 13. Monetization Integrations

### 13.2 AdMob

`google_mobile_ads`, free tier only. The ad SDK is **not initialised at all** for entitled users — no initialisation, no requests, no data collection.

| Placement | Format | Rule |
|---|---|---|
| Event list | Native, inline | Every ~6 rows, never in the first screenful |
| Style unlock | Rewarded video | User-initiated only |
| Session | Interstitial | Max 1 per session, on return to list, never after the first session of the day |

**Absolute prohibition:** no ad may appear in, interrupt, or follow the create/edit/save flow. This is the top-cited complaint against every Android competitor in the category and is a release-blocking bug, not a tuning parameter.

**Consent, in strict order:**

1. UMP `ConsentInformation.requestConsentInfoUpdate()` → present the consent form where required (EEA, UK, and increasingly elsewhere)
2. **Then** iOS App Tracking Transparency prompt
3. **Then** initialise the ads SDK

Initialising before consent resolves is a policy violation. ATT must follow UMP, not precede it.

Google Play Data Safety and the App Store privacy nutrition label must both be updated in the same release as any change to ad SDK configuration.
