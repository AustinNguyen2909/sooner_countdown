# Requirements Specification: overview

> Split out of [`requirements.md`](../requirements.md) on 2026-10-27, content unchanged. `§` numbers are requirements.md's numbering; its index maps every `§` to a file.

## 1. How to Read This Document

### 1.1 Identifier scheme

`FR-<EPIC>-<n>` for functional requirements, `NFR-<n>` for non-functional. Identifiers are permanent — a withdrawn requirement is marked `WITHDRAWN`, never reused or renumbered.

### 1.2 Column conventions

| Column | Values |
|---|---|
| **Pri** | `M` Must (v1 blocking) · `S` Should · `C` Could · `W` Won't (this release) |
| **Tier** | `Free` · `Premium` · `Both` |
| **Rel** | `1.0` · `1.1` |
| **Design** | Section of `technical-design.md` that specifies the mechanism |

### 1.3 Acceptance criteria

Written as Given/When/Then. Every `M` requirement has at least one. Criteria are written to be **executable as tests**, not as prose restatements of the requirement — if a criterion cannot fail, it is not a criterion.

### 1.4 Scope boundary

This document specifies *what the product does*. It does not specify visual design (Phase 1 deliverable) or implementation mechanism (see `technical-design.md`).

---

## 2. Personas

| ID | Persona | Defining need | Tier lean |
|---|---|---|---|
| P1 | **The Anticipator** — trips, concerts, weddings | Savour the wait, show people | Free → ads, sharing |
| P2 | **The Milestone Tracker** — pregnancy, sobriety, retirement | Reliable, private, long-horizon | Premium |
| P3 | **The Organiser** — parents, teachers, planners | Keep dates in front of a group | Premium |
| P4 | **The Professional** — deadlines, notice periods | Working-days countdown, glanceable | Premium |

---

## 3. Epic Index

| Epic | Title | Rel |
|---|---|---|
| EV | Event management | 1.0 |
| CD | Countdown display and time semantics | 1.0 |
| ORG | Organisation — tags, sort, filter | 1.0 |
| NOT | Notifications and reminders | 1.0 |
| WID | Widgets | 1.0 |
| LIV | Live countdown | 1.0 |
| ONB | Onboarding and templates | 1.0 |
| SHR | Sharing | 1.0 |
| SYN | Sync and account | 1.0 |
| MON | Monetization | 1.0 |
| FBK | Feedback and support | 1.0 |
| SET | Settings and personalisation | 1.0 |
| LOC | Localisation and accessibility | 1.0 |
| ADM | Admin console | 1.0 |
| CAL | Calendar auto-import | 1.1 |
