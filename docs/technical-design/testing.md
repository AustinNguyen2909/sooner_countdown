# Technical & Integration Design: testing

> Split out of [`technical-design.md`](../technical-design.md) on 2026-10-27, updated the same day for the thin hybrid. `§` numbers are technical-design.md's numbering; its index maps every `§` to a file.

## 19. Testing Strategy

| Layer | Coverage |
|---|---|
| Unit | Countdown arithmetic, recurrence expansion, working-days, conflict merge. **Target: 100% of `core/time` and `core/sync`.** These are pure functions with high bug cost. The merge's atomic groups (§6.4) need explicit coverage: a mixed time shape is a row the database rejects, and the local Drift schema has no equivalent constraint to catch it |
| Golden | Event list and detail rendering across all six locales, light and dark |
| Integration | Sync round-trip against a local Supabase stack, including offline-edit-on-two-devices convergence, concurrent writes through the optimistic check, and a page-boundary pull. The RLS suite runs against the same stack (`backend-design.md` §18) |
| Native | XCTest for widget timeline generation; instrumented tests for Glance state |
| Manual matrix | Xiaomi, Samsung, Pixel, plus iPhone with StandBy — for widget, alarm and battery behaviour that cannot be automated |

**Time-dependent tests inject a fake `Clock` (§3.3).** Any test that reads the real system clock will pass in CI and fail in production somewhere across the date line.
