# Requirements Specification: excerpt

> Split out of [`requirements.md`](../../requirements.md) on 2026-10-27, content unchanged. `§` numbers are requirements.md's numbering; its index maps every `§` to a file.

## 12. SYN — Sync and Account

> **As a milestone tracker, I want my countdowns on every device I own, and I want them to survive losing my phone.**

| ID | Requirement | Pri | Tier | Rel | Design |
|---|---|---|---|---|---|
| FR-SYN-01 | The app is fully usable with no network connection, indefinitely | M | Both | 1.0 | §2.2 |
| FR-SYN-02 | No account is required to use the Free tier | M | Free | 1.0 | §11.1 |
| FR-SYN-03 | Cross-device sync is a Premium feature | M | Premium | 1.0 | §11.2 |
| FR-SYN-04 | Sign in with Apple, Google, or email magic link | M | Both | 1.0 | §11.1 |
| FR-SYN-05 | Creating an account preserves all data created before signing in | M | Both | 1.0 | §11.1 |
| FR-SYN-06 | Concurrent edits on two offline devices converge deterministically without data loss on unrelated fields | M | Premium | 1.0 | §6.4 |
| FR-SYN-07 | Deletion on one device propagates to all devices | M | Premium | 1.0 | §6.4 |
| FR-SYN-08 | Sync failures are surfaced in Settings with a route to file a report | M | Premium | 1.0 | §6.2 |
| FR-SYN-09 | Export all data as JSON | M | Both | 1.0 | §16 |
| FR-SYN-10 | Delete the account and all associated server data | M | Both | 1.0 | §16 |

### Acceptance criteria

**AC-SYN-01 — offline is a first-class state**
```gherkin
Given a device in airplane mode since installation
 When the user creates, edits, views and deletes events
 Then every operation succeeds
  And no loading indicator or error is shown for any of them
```

**AC-SYN-06 — field-level merge**

Whole-row last-write-wins would silently discard the colour change. This is the requirement that prevents it.

```gherkin
Given an event synced to device A and device B, both offline
 When A changes the title
  And B changes the colour
  And both devices come online
 Then the event has A's title and B's colour on both devices
```

**AC-SYN-07 — deletion wins over stale edit**
```gherkin
Given an event deleted on device A while device B is offline
 When B, holding an older edit to that event, comes online
 Then the event remains deleted on both devices
```

**AC-SYN-05 — anonymous upgrade preserves data**
```gherkin
Given a user with 12 events created without an account
 When they sign in with Apple
 Then all 12 events remain, and are associated with the new identity
```
