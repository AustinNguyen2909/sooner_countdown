# Business Analysis & Product Plan: nfr risks metrics

> Split out of [`business-analysis.md`](../business-analysis.md) on 2026-10-27, content unchanged. `§` numbers are business-analysis.md's numbering; its index maps every `§` to a file.

## 7. Non-Functional Requirements
- **Cold start < 1.5s**, list scroll at 60fps with 200+ events
- **Widget refresh accuracy** — no stale day counts across midnight/timezone/DST boundaries (the single most damaging bug class in this category)
- **Offline-first** — the app is fully usable with no network; sync is an enhancement
- **Privacy** — GDPR/CCPA, ATT prompt on iOS, Google Play Data Safety, consent management for ads (UMP/CMP)
- **Accessibility** — Dynamic Type, VoiceOver/TalkBack, colour-contrast-safe palette (current reference design has white-on-light-blue contrast issues)
- **Localisation** — EN at launch; ES, PT-BR, DE, FR, JA, KO by v1.1

---

## 8. Key Risks

| Risk | Impact | Mitigation |
|---|---|---|
| Clone too close → App Store rejection (4.1 Copycats) | High | Distinct brand, icon, and UI language; sharing + Live Activity make it substantively different |
| Widget/notification reliability on Android OEMs (Xiaomi, Samsung battery killers) | High | Native spike in Phase 1; testing matrix on real devices; foreground-service fallback; in-app doctor flow (§5.1) with auto-diagnostics |
| Ads degrade rating below 4.5 | High | Strict placement rules above; A/B ad load; smart review prompt routing unhappy users to feedback rather than the store; monitor rating weekly |
| Shared countdowns require a backend → cost + moderation | Medium | Keep it link-based and minimal; no user-generated public feed in v1 |
| Low subscription conversion (utility apps convert poorly) | Medium | Lifetime tier + rewarded-video funnel + 7-day annual trial |
| Native work concentrated in Phase 7 slips the launch | Medium | Parallel de-risking spike in Phase 1 (§10) |
| Category is crowded, high UA cost | Medium | Lean on organic: share images, template packs, SEO landing pages for shared countdowns |

---

## 9. Success Metrics

| Metric | Target |
|---|---|
| D1 / D7 / D30 retention | 45% / 25% / 14% |
| Widget installed within 3 days | > 40% of actives |
| Free → paid conversion | ≥ 3% |
| Trial → paid | ≥ 45% |
| App Store / Play rating | ≥ 4.6 |
| Shared-countdown invite → install | ≥ 15% |
| Blended ARPDAU | ≥ $0.05 |
| Issue reports resolved within 72h | ≥ 90% |
| Negative-sentiment users routed to feedback instead of store review | ≥ 80% |
| Widget/notification failure reports per 1K actives | < 5 and falling month over month |
