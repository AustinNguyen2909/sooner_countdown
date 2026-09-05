import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../core/env/env.dart';
import '../core/time/clock.dart';
import '../core/time/time_providers.dart';

/// Everything that must happen before the first frame.
///
/// Deliberately short. The network is never on the critical path for reading or
/// writing an event (technical-design.md §2.2), so nothing here blocks on
/// Supabase beyond initialising the client.
Future<ProviderContainer> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  Env.assertConfigured();

  final clock = await _initTimeZones();
  await _initSupabase();

  return ProviderContainer(overrides: [clockProvider.overrideWithValue(clock)]);
}

/// Loads the full IANA database and resolves the device's zone (§7.1).
///
/// The zone is re-resolved on the platform's timezone-change notification;
/// `SystemClock.updateZone` is the hook for that.
Future<SystemClock> _initTimeZones() async {
  tz_data.initializeTimeZones();
  final name = await FlutterTimezone.getLocalTimezone();
  final zone = _resolveLocation(name.identifier);
  tz.setLocalLocation(zone);
  return SystemClock(zone);
}

tz.Location _resolveLocation(String name) {
  try {
    return tz.getLocation(name);
  } on tz.LocationNotFoundException {
    // A device reporting a zone we do not recognise is rare but must not be
    // fatal — a countdown app that refuses to start has failed at its only job.
    return tz.UTC;
  }
}

/// Anonymous sign-in on first launch: free users never see a signup wall, and
/// every device gets a stable uid for feedback tickets without us collecting
/// anything (§11.1).
Future<void> _initSupabase() async {
  await Supabase.initialize(
    url: Env.supabaseUrl,
    publishableKey: Env.supabaseAnonKey,
    authOptions: const FlutterAuthClientOptions(autoRefreshToken: true),
  );

  final auth = Supabase.instance.client.auth;
  if (auth.currentSession == null) {
    try {
      await auth.signInAnonymously();
    } catch (_) {
      // Offline first launch. The app is fully usable without a session; the
      // next foreground pass retries.
    }
  }
}
