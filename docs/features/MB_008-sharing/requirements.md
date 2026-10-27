# Requirements Specification: excerpt

> Split out of [`requirements.md`](../../requirements.md) on 2026-10-27, content unchanged. `§` numbers are requirements.md's numbering; its index maps every `§` to a file.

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
