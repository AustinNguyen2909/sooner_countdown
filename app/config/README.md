# Flavour configuration

Per technical-design.md §18, each flavour carries its Supabase URL, RevenueCat
key and AdMob app ID via `--dart-define-from-file`. **No secrets are committed.**

```
flutter run   --dart-define-from-file=config/dev.json
flutter build --dart-define-from-file=config/prod.json
```

`dev.example.json` is the committed template. The real `dev.json`,
`staging.json` and `prod.json` are gitignored — populate them locally, and in CI
from repository secrets.

These are publishable keys only. Service-role keys exist solely in the API
service's environment and the admin console's server env (§16).
