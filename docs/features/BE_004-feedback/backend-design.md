# Backend Design: excerpt

> Split out of [`backend-design.md`](../../backend-design.md) on 2026-10-27, content unchanged. `§` numbers are backend-design.md's numbering; its index maps every `§` to a file.

## 11. Feedback and Diagnostics

### 11.1 Why this is engineering, not support

Two of the product's highest-severity risks — silent widget and notification
failure on Android OEM devices, and ad experience dragging the store rating down
— are both **invisible without user reports**. A feedback path with auto-attached
diagnostics converts "it doesn't work" into a debuggable ticket, and it is the
only instrument available for the OEM problem.

Treat it as a telemetry pipeline with a text field attached, not a contact form.

### 11.2 Submitting a ticket

Available to every user including anonymous sessions. **Never paywalled.** The
client inserts directly:

```http
POST /rest/v1/feedback_tickets
Prefer: resolution=ignore-duplicates
```

```json
{
  "id": "<client-generated uuid v7>",
  "user_id": "<auth.uid()>",
  "category": "widget_not_updating",
  "message": "free text, max 4000 chars",
  "email": "optional, user-supplied",
  "attachment_path": "<uid>/<uuid>.png",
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
    "last_sync_error": "timeout",
    "clock_skew_seconds": 0
  }
}
```

`feedback_insert_own` requires `user_id = auth.uid()`. The client-generated `id`
is the ticket reference shown to the user (FR-FBK-08), and makes a retried
submission a no-op (§14.4).

Categories: `bug`, `widget_not_updating`, `notification_missed`, `billing`,
`feature_request`, `other`.

### 11.3 The diagnostics payload contains no PII

Counts, versions, permission states and error codes only. No event titles, no
notes, no tag names, no advertising identifier, no email unless the user typed
one. **The client shows the exact payload to the user before submission.**

The database cannot validate the absence of PII. It is enforced by client
construction and code review; **adding a field needs a second pair of eyes**, and
a free-text field other than `message` needs a reason.

A `before insert` trigger **strips any diagnostics key outside the known set**,
so a client bug that starts attaching titles cannot fill the table with them.
Adding a key means changing the client, this list and that trigger together.

### 11.4 Rate limiting and attachments

**Rate limit:** `enforce_feedback_rate_limit()` caps inserts at 5 per user per
hour and raises `check_violation` with a hint. The client maps that to a "try
again later" message and backs off; it is usually a retry loop, not abuse.

**Attachments:** screenshots go to the private `feedback-attachments` bucket
(2 MB, PNG/JPEG/WebP). The client uploads directly; the
`feedback_attachment_insert` storage policy allows writes only under a folder
named for the caller's uid, and `feedback_attachment_select_own` stops anyone
reading another user's file.

The policies stop reading, not *referencing*. A user could put another user's
path in `attachment_path`, and staff would see that screenshot attributed to the
wrong reporter. A `before insert` trigger therefore requires:

```sql
split_part(new.attachment_path, '/', 1) = (select auth.uid())::text
```

Attachments are deleted 180 days after ticket resolution
(`purge-resolved-attachments`, §13).
