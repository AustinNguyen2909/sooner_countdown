# Requirements Specification: traceability

> Split out of [`requirements.md`](../requirements.md) on 2026-10-27, content unchanged. `§` numbers are requirements.md's numbering; its index maps every `§` to a file.

## 20. Traceability

### 20.1 Business objective → requirements

| Objective (BA doc) | Requirements |
|---|---|
| Android as a first-class citizen | FR-WID-06, FR-WID-10, FR-LIV-06, FR-FBK-11, §9.5 mitigations |
| Onboarding gap in the incumbent | FR-ONB-01…06 |
| Widgets not fully paywalled | FR-WID-01, FR-WID-02 |
| Live countdown differentiator | FR-LIV-01…07 |
| Shared countdowns differentiator | FR-SHR-01…10 |
| Feedback differentiator | FR-FBK-01…14 |
| Hybrid monetization | FR-MON-01…16 |
| Rating ≥ 4.6 | FR-MON-13, FR-FBK-13, FR-NOT-07, NFR-12 |
| Six-locale launch | FR-LOC-01…06 |

### 20.2 Risk → mitigating requirement

| Risk (BA §8) | Mitigated by |
|---|---|
| OEM widget/notification unreliability | FR-NOT-05, FR-NOT-08, FR-FBK-09…11, FR-ADM-08 |
| Ads degrade rating | FR-MON-12…14, FR-FBK-13 |
| Low subscription conversion | FR-MON-03, FR-MON-15, FR-ONB-06 |
| App Store copycat rejection | FR-LIV-01, FR-SHR-01, distinct brand (BA §13) |
| Sharing backend cost and moderation | FR-SHR-05 (no member writes), FR-SHR-11 withdrawn |
