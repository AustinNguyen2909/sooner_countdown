import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:live_activities/live_activities.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/ads/ads_service.dart';
import '../core/ads/consent_service.dart';
import '../core/bridge/live_activity_bridge.dart';
import '../core/bridge/live_activity_coordinator.dart';
import '../core/bridge/widget_bridge.dart';
import '../core/data/database.dart';
import '../core/notifications/notification_scheduler.dart';
import '../core/notifications/notification_service.dart';
import '../core/notifications/reminder_planner.dart';
import '../core/sync/outbox_service.dart';
import '../core/sync/sync_cursor_store.dart';
import '../core/sync/sync_engine.dart';
import '../core/sync/sync_status.dart';
import '../core/time/time_providers.dart';
import '../features/events/data/event_local_service.dart';
import '../features/events/data/event_remote_service.dart';
import '../features/events/data/event_repository.dart';
import '../features/feedback/data/diagnostics_collector.dart';
import '../features/feedback/data/doctor_service.dart';
import '../features/feedback/data/feedback_remote_service.dart';
import '../features/feedback/data/review_prompt_service.dart';
import '../features/paywall/data/entitlement_repository.dart';
import '../features/paywall/data/entitlement_service.dart';
import '../features/sharing/data/share_remote_service.dart';
import '../features/sharing/data/share_repository.dart';

/// Re-exported so features import one place for time dependencies.
export '../core/time/time_providers.dart'
    show clockProvider, countdownCalculatorProvider;

/// Application-wide dependency graph.
///
/// Riverpod is the DI container as well as the state layer (technical-design.md
/// §3.2). Everything below is constructed once and injected downward; nothing
/// constructs its own dependencies.

// ---------------------------------------------------------------------------
// Platform singletons
// ---------------------------------------------------------------------------

final databaseProvider = Provider<SoonerDatabase>((ref) {
  final db = SoonerDatabase();
  ref.onDispose(db.close);
  return db;
});

final supabaseProvider = Provider<SupabaseClient>(
  (ref) => Supabase.instance.client,
);

final notificationsPluginProvider = Provider<FlutterLocalNotificationsPlugin>(
  (ref) => FlutterLocalNotificationsPlugin(),
);

final connectivityProvider = Provider<Connectivity>((ref) => Connectivity());

/// Whether the device currently has a route to the network.
///
/// Sync consults this to avoid burning outbox attempts and backoff while
/// offline; it is never used to gate a local read or write (§2.2).
final isOnlineProvider = StreamProvider<bool>((ref) {
  final connectivity = ref.watch(connectivityProvider);
  return connectivity.onConnectivityChanged.map(
    (results) => results.any((r) => r != ConnectivityResult.none),
  );
});

// ---------------------------------------------------------------------------
// Bridges
// ---------------------------------------------------------------------------

final widgetBridgeProvider = Provider<WidgetBridge>(
  (ref) => const HomeWidgetBridge(),
);

final liveActivityBridgeProvider = Provider<LiveActivityBridge>((ref) {
  if (Platform.isIOS) return ActivityKitLiveActivityBridge(LiveActivities());
  if (Platform.isAndroid) {
    return OngoingNotificationLiveActivityBridge(
      ref.watch(notificationsPluginProvider),
    );
  }
  return const NoopLiveActivityBridge();
});

final liveActivityCoordinatorProvider = Provider<LiveActivityCoordinator>(
  (ref) => LiveActivityCoordinator(
    bridge: ref.watch(liveActivityBridgeProvider),
    clock: ref.watch(clockProvider),
  ),
);

// ---------------------------------------------------------------------------
// Events
// ---------------------------------------------------------------------------

final eventLocalServiceProvider = Provider<EventLocalService>(
  (ref) => EventLocalService(ref.watch(databaseProvider)),
);

final eventRemoteServiceProvider = Provider<EventRemoteService>(
  (ref) => EventRemoteService(ref.watch(supabaseProvider)),
);

final eventRepositoryProvider = Provider<EventRepository>((ref) {
  final repository = EventRepository(
    local: ref.watch(eventLocalServiceProvider),
    clock: ref.watch(clockProvider),
    widgetBridge: ref.watch(widgetBridgeProvider),
  );
  ref.onDispose(repository.dispose);
  return repository;
});

// ---------------------------------------------------------------------------
// Entitlement — read before ads, because premium users never initialise the SDK
// ---------------------------------------------------------------------------

final entitlementServiceProvider = Provider<EntitlementService>(
  (ref) => EntitlementService(),
);

final entitlementRepositoryProvider = Provider<EntitlementRepository>((ref) {
  final repository = EntitlementRepository(
    ref.watch(entitlementServiceProvider),
  );
  ref.onDispose(repository.dispose);
  return repository;
});

final entitlementProvider = StreamProvider((ref) {
  final repository = ref.watch(entitlementRepositoryProvider);
  return repository.changes;
});

final hasPremiumProvider = Provider<bool>(
  (ref) => ref.watch(entitlementRepositoryProvider).hasPremium,
);

// ---------------------------------------------------------------------------
// Notifications
// ---------------------------------------------------------------------------

final notificationServiceProvider = Provider<NotificationService>(
  (ref) => NotificationService(ref.watch(notificationsPluginProvider)),
);

final reminderPlannerProvider = Provider<ReminderPlanner>(
  (ref) => ReminderPlanner(clock: ref.watch(clockProvider)),
);

final notificationSchedulerProvider = Provider<NotificationScheduler>((ref) {
  final scheduler = NotificationScheduler(
    service: ref.watch(notificationServiceProvider),
    planner: ref.watch(reminderPlannerProvider),
    clock: ref.watch(clockProvider),
    bodyBuilder: (reminder) => 'Your countdown is coming up.',
  );
  ref.onDispose(scheduler.dispose);
  return scheduler;
});

// ---------------------------------------------------------------------------
// Sync
// ---------------------------------------------------------------------------

final outboxServiceProvider = Provider<OutboxService>(
  (ref) => OutboxService(ref.watch(databaseProvider)),
);

final syncCursorStoreProvider = Provider<SyncCursorStore>(
  (ref) => const PreferencesSyncCursorStore(),
);

final syncEngineProvider = Provider<SyncEngine>((ref) {
  final engine = SyncEngine(
    outbox: ref.watch(outboxServiceProvider),
    remote: ref.watch(eventRemoteServiceProvider),
    local: ref.watch(eventLocalServiceProvider),
    repository: ref.watch(eventRepositoryProvider),
    cursors: ref.watch(syncCursorStoreProvider),
    clock: ref.watch(clockProvider),
    gate: () => (
      userId: ref.read(supabaseProvider).auth.currentUser?.id,
      hasPremium: ref.read(entitlementRepositoryProvider).hasPremium,
      online: ref.read(isOnlineProvider).value ?? true,
    ),
  );
  ref.onDispose(engine.dispose);
  return engine;
});

final syncStatusProvider = StreamProvider<SyncStatus>((ref) {
  final engine = ref.watch(syncEngineProvider);
  return engine.status;
});

// ---------------------------------------------------------------------------
// Sharing
// ---------------------------------------------------------------------------

final shareRemoteServiceProvider = Provider<ShareRemoteService>(
  (ref) => ShareRemoteService(ref.watch(supabaseProvider)),
);

final shareRepositoryProvider = Provider<ShareRepository>((ref) {
  final repository = ShareRepository(
    remote: ref.watch(shareRemoteServiceProvider),
    events: ref.watch(eventRepositoryProvider),
  );
  ref.onDispose(repository.dispose);
  return repository;
});

// ---------------------------------------------------------------------------
// Ads — never constructed for entitled users
// ---------------------------------------------------------------------------

final consentServiceProvider = Provider<ConsentService>(
  (ref) => ConsentService(),
);

final adsServiceProvider = Provider<AdsService>(
  (ref) => AdsService(consent: ref.watch(consentServiceProvider)),
);

// ---------------------------------------------------------------------------
// Feedback and diagnostics
// ---------------------------------------------------------------------------

final diagnosticsCollectorProvider = Provider<DiagnosticsCollector>(
  (ref) => DiagnosticsCollector(
    clock: ref.watch(clockProvider),
    notifications: ref.watch(notificationServiceProvider),
  ),
);

final feedbackRemoteServiceProvider = Provider<FeedbackRemoteService>(
  (ref) => FeedbackRemoteService(ref.watch(supabaseProvider)),
);

final doctorServiceProvider = Provider<DoctorService>(
  (ref) => DoctorService(
    notifications: ref.watch(notificationServiceProvider),
    widgets: ref.watch(widgetBridgeProvider),
    clock: ref.watch(clockProvider),
    readWidgetPayloadWrittenAt: () =>
        ref.read(eventRepositoryProvider).lastWidgetPayloadWrittenAt(),
    rewriteWidgetPayload: () =>
        ref.read(eventRepositoryProvider).rewriteWidgetPayload(),
  ),
);

final reviewPromptServiceProvider = Provider<ReviewPromptService>(
  (ref) => ReviewPromptService(clock: ref.watch(clockProvider)),
);
