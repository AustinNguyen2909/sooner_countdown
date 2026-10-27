# Requirements Specification: excerpt

> Split out of [`requirements.md`](../../requirements.md) on 2026-10-27, content unchanged. `§` numbers are requirements.md's numbering; its index maps every `§` to a file.

## 16. LOC — Localisation and Accessibility

| ID | Requirement | Pri | Tier | Rel | Design |
|---|---|---|---|---|---|
| FR-LOC-01 | Full UI localisation in EN, ES, PT-BR, DE, FR, JA | M | Both | 1.0 | §17 |
| FR-LOC-02 | Store listings localised in all six locales | M | — | 1.0 | §17 |
| FR-LOC-03 | Countdown strings use ICU plurals; no string concatenation | M | Both | 1.0 | §17 |
| FR-LOC-04 | Dates and numbers formatted per locale | M | Both | 1.0 | §17 |
| FR-LOC-05 | Widgets format consistently with the app in the user's locale | M | Both | 1.0 | §9.2 |
| FR-LOC-06 | No layout overflow at 1.4× string length in any locale | M | Both | 1.0 | §17 |
| FR-LOC-07 | Full VoiceOver and TalkBack support, including countdown values read as meaningful phrases | M | Both | 1.0 | §7 BA |
| FR-LOC-08 | Dynamic Type / font scaling support up to the platform maximum | M | Both | 1.0 | §7 BA |
| FR-LOC-09 | All text meets WCAG AA contrast against its event colour | M | Both | 1.0 | §7 BA |

### Acceptance criteria

**AC-LOC-03 — plurals, not concatenation**
```gherkin
Given the locale is Japanese
 When an event is 1 day away
 Then the string is rendered from a single ICU-pluralised resource
  And no runtime concatenation of number and unit occurs

Given the locale is any of the six
 When an event is 0, 1, 2 or 5 days away
 Then the grammatically correct form for that locale and count is displayed
```

**AC-LOC-09 — contrast on every palette colour**

The reference app has white-on-light-blue combinations that fail AA.

```gherkin
Given any colour in the event palette
 When white or black foreground text is placed on it
 Then the chosen foreground achieves at least 4.5:1 contrast ratio
```
