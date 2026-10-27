# Requirements Specification: excerpt

> Split out of [`requirements.md`](../../requirements.md) on 2026-10-27, content unchanged. `§` numbers are requirements.md's numbering; its index maps every `§` to a file.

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
