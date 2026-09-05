/// Build-time configuration, supplied per flavour via
/// `--dart-define-from-file=config/<flavour>.json` (technical-design.md §18).
///
/// No secrets are committed. These are publishable keys only; service-role keys
/// exist solely in Edge Functions and Vercel server env (§16).
enum Flavour { dev, staging, prod }

final class Env {
  const Env._();

  static const String _flavourName = String.fromEnvironment(
    'FLAVOUR',
    defaultValue: 'dev',
  );

  static Flavour get flavour => switch (_flavourName) {
    'prod' => Flavour.prod,
    'staging' => Flavour.staging,
    _ => Flavour.dev,
  };

  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
  );
  static const String revenueCatApiKeyIos = String.fromEnvironment(
    'REVENUECAT_KEY_IOS',
  );
  static const String revenueCatApiKeyAndroid = String.fromEnvironment(
    'REVENUECAT_KEY_ANDROID',
  );
  static const String sentryDsn = String.fromEnvironment('SENTRY_DSN');
  static const String shareBaseUrl = String.fromEnvironment(
    'SHARE_BASE_URL',
    defaultValue: 'https://sooner.app',
  );

  /// The App Group / SharedPreferences namespace the native widget targets read
  /// their payload from (§9.1, §18.2).
  static const String appGroupId = String.fromEnvironment(
    'APP_GROUP_ID',
    defaultValue: 'group.app.sooner',
  );

  static bool get isProd => flavour == Flavour.prod;

  /// Fails fast at startup rather than at the first network call.
  static void assertConfigured() {
    if (supabaseUrl.isEmpty || supabaseAnonKey.isEmpty) {
      throw StateError(
        'Missing Supabase configuration. Run with '
        '--dart-define-from-file=config/$_flavourName.json',
      );
    }
  }
}
