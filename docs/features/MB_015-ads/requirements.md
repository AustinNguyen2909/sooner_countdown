# Requirements Specification: excerpt

> Split out of [`requirements.md`](../../requirements.md) on 2026-10-27, content unchanged. `§` numbers are requirements.md's numbering; its index maps every `§` to a file.


## 13. MON — Monetization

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
