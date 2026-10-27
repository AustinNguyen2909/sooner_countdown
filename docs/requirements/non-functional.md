# Requirements Specification: non functional

> Split out of [`requirements.md`](../requirements.md) on 2026-10-27, content unchanged. `§` numbers are requirements.md's numbering; its index maps every `§` to a file.

## 19. Non-Functional Requirements

| ID | Requirement | Target | Design |
|---|---|---|---|
| NFR-01 | Cold start to interactive | < 1.5s on a mid-tier 2023 device | §3 |
| NFR-02 | List scroll performance | 60fps with 200+ events | §5.1 |
| NFR-03 | Countdown accuracy | Zero off-by-one across DST, leap years, timezone changes | §7.2 |
| NFR-04 | Offline capability | Full core functionality, indefinitely, no network | §2.2 |
| NFR-05 | Widget cold-boot correctness | Correct without the app ever having run since boot | §9.2 |
| NFR-06 | Crash-free sessions | ≥ 99.5% | §20 |
| NFR-07 | Sync convergence | Within 60s of both devices being online | §6 |
| NFR-08 | Privacy compliance | GDPR, CCPA, ATT, Play Data Safety, App Store privacy labels | §16 |
| NFR-09 | Accessibility | WCAG AA contrast; full screen-reader support | §17 |
| NFR-10 | Localisation | 6 locales at launch, no truncation at 1.4× length | §17 |
| NFR-11 | Test coverage | 100% of `core/time` and `core/sync` | §19 |
| NFR-12 | Store rating | ≥ 4.6 sustained | §14.4 |
