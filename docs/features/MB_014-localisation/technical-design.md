# Technical & Integration Design: excerpt

> Split out of [`technical-design.md`](../../technical-design.md) on 2026-10-27, content unchanged. `§` numbers are technical-design.md's numbering; its index maps every `§` to a file. Backend direction: see this folder's README and DECISIONS.

## 17. Localisation

Six launch locales: **EN, ES, PT-BR, DE, FR, JA.**

- Flutter `intl` with ARB files; `flutter gen-l10n` in CI
- **Never concatenate translated strings.** "3" + "days left" breaks in every inflected language. Use ICU plurals and placeholders throughout: `{count, plural, =0{Today} one{# day left} other{# days left}}`
- Japanese has no plural forms; German compounds run long. Every countdown string needs a pseudo-localisation pass at 1.4× length to catch overflow before it reaches a translator
- Dates and numbers via `DateFormat.yMMMMEEEEd(locale)` — never hand-formatted
- The widget payload carries `locale` so native code formats consistently with the app (§9.2)
- Store listings localised for all six
