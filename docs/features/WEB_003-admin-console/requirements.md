# Requirements Specification: excerpt

> Split out of [`requirements.md`](../../requirements.md) on 2026-10-27, content unchanged. `§` numbers are requirements.md's numbering; its index maps every `§` to a file.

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
