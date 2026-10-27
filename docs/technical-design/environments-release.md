# Technical & Integration Design: environments release

> Split out of [`technical-design.md`](../technical-design.md) on 2026-10-27, updated the same day for the thin hybrid. `§` numbers are technical-design.md's numbering; its index maps every `§` to a file.

## 18. Environments and Release

| Environment | Supabase | API | Purpose |
|---|---|---|---|
| `dev` | Hosted `sooner-countdown-dev` project (no local stack, `DECISIONS.md` #7) | Local API service | Day-to-day development |
| `staging` | Hosted project | Hosted | TestFlight / Play internal, sandbox RevenueCat |
| `prod` | Hosted project | Hosted | Live |

Flutter flavours (`dev`, `staging`, `prod`) carry the Supabase URL, the API base URL, the RevenueCat key and the AdMob app ID via `--dart-define-from-file`. **No secrets are committed.**

### 18.1 CI/CD

GitHub Actions:

- **On PR:** analyze, format check, unit + widget tests, build both platforms
- **On merge to `main`:** build, sign via Fastlane match, upload to TestFlight and Play internal track
- **Supabase migrations:** applied via `supabase db push` in a gated job requiring manual approval for prod. They have applied cleanly to a local stack and to the hosted dev project, not yet to staging or prod — see `supabase/migrations/README.md`
- **Admin console:** Vercel preview per PR, production on merge

### 18.2 Native module builds

The iOS widget and Live Activity extensions are separate Xcode targets in `ios/`, sharing an App Group (`group.app.sooner`). The Android Glance widget and Wear tile live in the Android module. All four are versioned **in lockstep with the Flutter app** — a payload schema change (§9.2) requires shipping app and extensions together, which is why the payload is versioned.
