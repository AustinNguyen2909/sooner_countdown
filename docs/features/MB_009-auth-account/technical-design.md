# Technical & Integration Design: excerpt

> Split out of [`technical-design.md`](../../technical-design.md) on 2026-10-27, updated the same day for the thin hybrid. `§` numbers are technical-design.md's numbering; its index maps every `§` to a file. Backend direction: see this folder's README and DECISIONS.


## 11. Backend (Supabase + the thin API service)

### 11.1 Auth

**Anonymous sign-in on first launch.** Free users never see a signup wall — they get a Supabase anonymous session immediately, which gives every device a stable `uid` for feedback tickets and analytics without collecting anything.

Upgrade paths, offered only when the user reaches for a feature that needs an account (sync, sharing):

- Sign in with Apple (mandatory on iOS if any third-party sign-in is offered)
- Google Sign-In
- Email magic link

Linking an anonymous session to a permanent identity preserves the `uid`, so local data and existing tickets carry over.
