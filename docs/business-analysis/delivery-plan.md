# Business Analysis & Product Plan: delivery plan

> Split out of [`business-analysis.md`](../business-analysis.md) on 2026-10-27, content unchanged. `§` numbers are business-analysis.md's numbering; its index maps every `§` to a file.

## 10. Delivery Plan

Native platform work is deliberately sequenced late, so the Flutter core, its data model and its sync layer are stable before we bridge them out to four native surfaces. Widgets read from a settled schema rather than a moving one, which avoids rewriting SwiftUI and Glance code every time the model changes.

| Phase | Duration | Output |
|---|---|---|
| 0. Discovery & decisions | 1 wk | Stack locked, brand identity, this doc signed off |
| 1. Design | 2 wks | Design system, all screens, widget designs, paywall, brand |
| 2. Flutter core app | 4 wks | CRUD, repeats, notifications, tags, working-days, Drift store, dark mode, onboarding, templates |
| 3. Monetization | 2 wks | Paywall, RevenueCat subscriptions, AdMob + UMP consent |
| 4. Backend, sync & sharing | 3 wks | Supabase, cross-platform sync, shared countdowns, deep links |
| 5. Feedback & support tooling | 1 wk | Report flow, diagnostics capture, doctor, smart review prompt, Supabase ticket store |
| 6. Localisation | 1 wk | EN, ES, PT-BR, DE, FR, JA; ARB pipeline; layout overflow pass |
| 7. Web admin console (Next.js) | 2 wks | Feedback inbox, analytics, revenue and quality dashboards (can run in parallel with Phase 7) |
| 8. **Native modules** | 3 wks | iOS widget extension, Live Activity/Dynamic Island, Android Glance widget, Wear OS tile |
| 9. Beta & polish | 2 wks | TestFlight / Play internal test, OEM matrix, a11y |
| 10. Launch | 1 wk | Store listings, ASO, launch assets |
| **Total** | **~22 weeks**, or ~20 if the web admin runs parallel to native modules | |

**Risk of this sequencing, and the mitigation.** Widgets are both our retention engine and our highest-uncertainty work (WidgetKit refresh budgets, OEM battery killers). Putting them in Phase 8 concentrates risk at the end of the schedule. Mitigation: run a **1-week native spike in parallel with Phase 1** — one throwaway SwiftUI widget and one Glance widget reading dummy data through `home_widget` — purely to de-risk the bridge and prove the toolchain. No production code, just certainty.
