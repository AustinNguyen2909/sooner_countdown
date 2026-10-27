# Backend Design: glossary

> Split out of [`backend-design.md`](../backend-design.md) on 2026-10-27, content unchanged. `§` numbers are backend-design.md's numbering; its index maps every `§` to a file.

## 22. Glossary

| Term | Meaning |
|---|---|
| **Thin hybrid** | This architecture: client ↔ Postgres directly under RLS, plus a small API service for what RLS cannot express |
| **Floating date** | A date with no timezone. "25 December" is the same day everywhere |
| **Absolute instant** | A specific point in universal time, rendered differently per zone |
| **Entitlement** | A granted capability (`premium`), decoupled from which product granted it |
| **Outbox** | The client's local queue of mutations pending upload |
| **Parked operation** | An outbox entry the database refused permanently; kept for diagnosis, never retried (§7.3) |
| **Tombstone** | A soft-deleted row retained so the deletion can propagate to offline devices |
| **Delta pull** | Fetching only rows changed since a cursor, rather than a full table |
| **Cursor** | The `(updated_at, id)` pair of the last row a device pulled, stored per device. Never a bare timestamp (§6.3.1) |
| **Field versions** | Per-field timestamps enabling field-granular conflict merge |
| **Elevated operation** | One of the four API operations that use the service role (§8.4.2) |
| **Silent push** | A content-free notification that wakes the client to pull data; never user-visible |
