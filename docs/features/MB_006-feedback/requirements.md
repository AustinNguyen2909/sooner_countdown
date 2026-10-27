# Requirements Specification: excerpt

> Split out of [`requirements.md`](../../requirements.md) on 2026-10-27, content unchanged. `§` numbers are requirements.md's numbering; its index maps every `§` to a file.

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
