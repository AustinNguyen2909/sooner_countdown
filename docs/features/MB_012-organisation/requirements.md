# Requirements Specification: excerpt

> Split out of [`requirements.md`](../../requirements.md) on 2026-10-27, content unchanged. `§` numbers are requirements.md's numbering; its index maps every `§` to a file.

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
