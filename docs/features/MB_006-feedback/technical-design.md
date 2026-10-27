# Technical & Integration Design: excerpt

> Split out of [`technical-design.md`](../../technical-design.md) on 2026-10-27, content unchanged. `§` numbers are technical-design.md's numbering; its index maps every `§` to a file. Backend direction: see this folder's README and DECISIONS.

## 14. Feedback and Diagnostics

### 14.1 Why this is engineering, not support

Our two highest-severity risks — silent widget/notification failure on Android OEMs, and ads dragging the rating below 4.6 — are both invisible without user reports. A feedback path with auto-attached diagnostics converts "it doesn't work" into a debuggable ticket, and it is the only instrument we have for the OEM problem described in §9.5.

### 14.2 Ticket schema

```json
{
  "id": "uuid",
  "user_id": "uuid",
  "category": "widget_not_updating",
  "message": "free text, max 4000 chars",
  "email": "optional, user-supplied",
  "attachment_path": "feedback-attachments/...",
  "diagnostics": {
    "app_version": "1.0.3", "build": "412",
    "platform": "android", "os_version": "14",
    "device_model": "Xiaomi 23127PN0CG", "manufacturer": "Xiaomi",
    "locale": "es-ES", "time_zone": "Europe/Madrid",
    "notification_permission": "granted",
    "exact_alarm_permission": "denied",
    "battery_optimisation_exempt": false,
    "widgets_installed": 2,
    "event_count": 47,
    "premium": true,
    "last_sync_at": "2026-08-31T08:44:00Z",
    "last_sync_error": "timeout"
  },
  "status": "open",
  "created_at": "..."
}
```

**Diagnostics contain no PII.** No event titles, no notes, no email unless the user typed one, no advertising identifier. Counts and states only. The payload is shown to the user before submission — if we would be uncomfortable showing it, it does not belong in there.

### 14.3 The doctor flow

Runs *before* offering to file a ticket, and deflects the largest expected support category:

1. Check `POST_NOTIFICATIONS` / `UNAuthorizationStatus` → deep-link to settings if denied
2. Check exact alarm permission (Android 12+) → deep-link
3. Check battery optimisation exemption → deep-link, with vendor-specific instructions for MIUI, One UI, EMUI, ColorOS
4. Check widget payload freshness — if `written_at` is stale, force a rewrite
5. Fire a test notification 10 seconds out and ask the user whether it arrived

Only if the user is still stuck does the flow offer to submit a ticket, pre-filled with everything the doctor learned.

### 14.4 Smart review prompt

Ask in-app first: "How's Sooner working for you?" Positive responses route to `SKStoreReviewController` / Play In-App Review. Negative responses route to the feedback form instead. Gated on ≥ 3 sessions and ≥ 1 event created, at most once per 120 days.
