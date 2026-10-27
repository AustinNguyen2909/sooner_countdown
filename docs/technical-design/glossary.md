# Technical & Integration Design: glossary

> Split out of [`technical-design.md`](../technical-design.md) on 2026-10-27, content unchanged. `§` numbers are technical-design.md's numbering; its index maps every `§` to a file.

## 23. Glossary

| Term | Meaning |
|---|---|
| **Floating date** | A date with no timezone. "25 December" is the same day everywhere |
| **Absolute instant** | A specific point in universal time, rendered differently per zone |
| **Entitlement** | RevenueCat's term for a granted capability (`premium`), decoupled from which product granted it |
| **Outbox** | Local queue of mutations pending upload |
| **Tombstone** | A soft-deleted row retained so the deletion can propagate |
| **Payload** | The JSON contract between Dart and native widget code (§9.2) |
| **Doctor** | The self-diagnosis flow that checks permissions before offering support (§14.3) |
| **Silent push** | A content-free notification that wakes the app to pull data; never user-visible (§6.6) |
| **Orphaned event** | An imported countdown whose source calendar event has disappeared; kept, not deleted (§22.5) |
