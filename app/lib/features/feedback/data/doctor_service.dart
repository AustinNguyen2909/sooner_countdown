import 'dart:io';

import 'package:permission_handler/permission_handler.dart';

import '../../../core/bridge/widget_bridge.dart';
import '../../../core/notifications/notification_service.dart';
import '../../../core/time/clock.dart';
import 'diagnostics_collector.dart';

/// One thing the doctor checked, and what the user can do about it.
final class DoctorCheck {
  const DoctorCheck({
    required this.id,
    required this.title,
    required this.passed,
    this.detail,
    this.remedy,
  });

  final String id;
  final String title;
  final bool passed;
  final String? detail;

  /// Opens the relevant settings screen. Null when there is nothing to fix or
  /// nothing we can deep-link to.
  final Future<void> Function()? remedy;
}

/// Runs *before* offering to file a ticket, and deflects the largest expected
/// support category (technical-design.md §14.3).
///
/// The order matters: each check is cheaper and more likely than the one after
/// it. Only if the user is still stuck does the flow offer to submit a ticket,
/// pre-filled with everything the doctor learned.
final class DoctorService {
  const DoctorService({
    required NotificationService notifications,
    required WidgetBridge widgets,
    required Clock clock,
    required Future<DateTime?> Function() readWidgetPayloadWrittenAt,
    required Future<void> Function() rewriteWidgetPayload,
  }) : _notifications = notifications,
       _widgets = widgets,
       _clock = clock,
       _readWrittenAt = readWidgetPayloadWrittenAt,
       _rewritePayload = rewriteWidgetPayload;

  final NotificationService _notifications;
  final WidgetBridge _widgets;
  final Clock _clock;
  final Future<DateTime?> Function() _readWrittenAt;
  final Future<void> Function() _rewritePayload;

  /// A payload older than this is treated as stale. Generous, because a
  /// correct payload carries absolute targets and stays right indefinitely
  /// (§9.7) — staleness only matters as a signal that writes are failing.
  static const Duration payloadFreshnessWindow = Duration(days: 2);

  Future<List<DoctorCheck>> run({required String manufacturer}) async {
    final permissions = await _notifications.checkPermissions();
    final checks = <DoctorCheck>[];

    // 1. Notification permission.
    checks.add(
      DoctorCheck(
        id: 'notification_permission',
        title: 'Notifications allowed',
        passed: permissions.notificationsGranted,
        detail: permissions.notificationsGranted ? null : 'Sooner cannot deliver reminders without notification permission.',
        remedy: permissions.notificationsGranted ? null : openAppSettings,
      ),
    );

    // 2. Exact alarms (Android 12+).
    if (Platform.isAndroid) {
      checks.add(
        DoctorCheck(
          id: 'exact_alarm_permission',
          title: 'Exact alarms allowed',
          passed: permissions.exactAlarmsGranted,
          detail: permissions.exactAlarmsGranted ? null : 'Without exact alarms, reminders may arrive late or not at all.',
          remedy: permissions.exactAlarmsGranted ? null : openAppSettings,
        ),
      );

      // 3. Battery optimisation, with vendor-specific guidance.
      final exempt = await Permission.ignoreBatteryOptimizations.isGranted;
      final vendor = AndroidVendor.fromManufacturer(manufacturer);
      checks.add(
        DoctorCheck(
          id: 'battery_optimisation',
          title: 'Battery optimisation exemption',
          passed: exempt,
          detail: exempt
              ? null
              : vendor.needsAutostartGuidance
              ? '${vendor.skinName} also needs Sooner added to autostart, '
                    'or it will silently cancel your reminders.'
              : 'Your device may stop Sooner from running in the background.',
          remedy: exempt
              ? null
              : () async {
                  await Permission.ignoreBatteryOptimizations.request();
                },
        ),
      );
    }

    // 4. Widget payload freshness — force a rewrite if it looks stale.
    final writtenAt = await _readWrittenAt();
    final age = writtenAt == null
        ? null
        : _clock.nowUtc().difference(writtenAt);
    final fresh = age != null && age <= payloadFreshnessWindow;
    checks.add(
      DoctorCheck(
        id: 'widget_payload',
        title: 'Widget data up to date',
        passed: fresh,
        detail: fresh ? null : 'Your widgets may be showing old information. Tap to refresh them.',
        remedy: fresh
            ? null
            : () async {
                await _rewritePayload();
                await _widgets.reloadAll();
              },
      ),
    );

    return checks;
  }

  /// Step 5: fire a test notification ten seconds out and ask the user whether
  /// it arrived. The only check whose result we cannot observe ourselves.
  Future<bool> fireTestNotification() async {
    final result = await _notifications.fireTestNotification(
      zone: _clock.deviceTimeZone(),
      nowUtc: _clock.nowUtc(),
      title: 'Test reminder',
      body: 'If you can see this, reminders are working.',
    );
    return result.isOk;
  }

  /// Whether the doctor found anything the user can act on. When false, the
  /// flow moves on to offering a ticket.
  static bool hasActionableFailure(List<DoctorCheck> checks) =>
      checks.any((c) => !c.passed && c.remedy != null);
}
