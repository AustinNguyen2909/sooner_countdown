# Technical & Integration Design: observability

> Split out of [`technical-design.md`](../technical-design.md) on 2026-10-27, content unchanged. `§` numbers are technical-design.md's numbering; its index maps every `§` to a file.

## 20. Observability

- **Crashes:** Sentry for Flutter, with native symbol upload for both platforms
- **Structured logging:** local ring buffer, attached to feedback tickets on request — never auto-uploaded
- **Sync health:** outbox depth and failure rate reported as analytics events; surfaced in the admin quality view
- **Widget health:** the app records widget payload write success and whether widgets are installed; a rise in "widget installed but stale" is the early signal for an OEM regression
