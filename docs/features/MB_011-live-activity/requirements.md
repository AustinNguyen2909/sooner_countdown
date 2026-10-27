# Requirements Specification: excerpt

> Split out of [`requirements.md`](../../requirements.md) on 2026-10-27, content unchanged. `§` numbers are requirements.md's numbering; its index maps every `§` to a file.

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
