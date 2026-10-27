# Technical & Integration Design: excerpt

> Split out of [`technical-design.md`](../../technical-design.md) on 2026-10-27, updated the same day for the thin hybrid. `§` numbers are technical-design.md's numbering; its index maps every `§` to a file.


## 11. Backend (Supabase + the thin API service)

### 11.4 Storage

One bucket, `feedback-attachments`, private. Screenshots are capped at 2MB and auto-deleted 180 days after ticket resolution.

**The client uploads with its own session**, into a folder named for its user
id; the `feedback_attachment_insert` storage policy refuses any other folder
(`backend-design.md` §11.4). It then inserts the ticket with that path. A
trigger on `feedback_tickets` checks the path's first segment is the caller's
own user id, which is what stops a user attaching someone else's screenshot to
their ticket. Admin console access remains signed-URL only.
