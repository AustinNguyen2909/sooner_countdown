import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/notifications/notification_service.dart';
import '../../../core/sync/sync_status.dart';
import '../../../core/time/clock.dart';
import '../domain/feedback_ticket.dart';

/// Assembles the PII-free diagnostics payload (technical-design.md §14.2).
///
/// This exists because our two highest-severity risks — silent widget and
/// notification failure on Android OEMs, and ads dragging the rating down — are
/// both invisible without user reports. It converts "it doesn't work" into a
/// debuggable ticket (§14.1).
final class DiagnosticsCollector {
  const DiagnosticsCollector({
    required Clock clock,
    required NotificationService notifications,
  }) : _clock = clock,
       _notifications = notifications;

  final Clock _clock;
  final NotificationService _notifications;

  Future<Diagnostics> collect({
    required int eventCount,
    required bool premium,
    required int widgetsInstalled,
    SyncStatus? sync,
    int? remindersRequested,
    int? remindersScheduled,
  }) async {
    final packageInfo = await PackageInfo.fromPlatform();
    final permissions = await _notifications.checkPermissions();
    final device = await _describeDevice();

    return Diagnostics(
      appVersion: packageInfo.version,
      build: packageInfo.buildNumber,
      platform: Platform.operatingSystem,
      osVersion: device.osVersion,
      deviceModel: device.model,
      manufacturer: device.manufacturer,
      locale: Platform.localeName,
      timeZone: _clock.deviceTimeZone().name,
      notificationPermission: permissions.notificationsGranted
          ? 'granted'
          : 'denied',
      exactAlarmPermission: permissions.exactAlarmsGranted
          ? 'granted'
          : 'denied',
      batteryOptimisationExempt: await _batteryExempt(),
      widgetsInstalled: widgetsInstalled,
      eventCount: eventCount,
      premium: premium,
      lastSyncAt: sync?.lastSyncAt,
      lastSyncError: sync?.lastError,
      pendingSyncOperations: sync?.pendingOperations,
      remindersRequested: remindersRequested,
      remindersScheduled: remindersScheduled,
    );
  }

  Future<bool> _batteryExempt() async {
    if (!Platform.isAndroid) return true;
    return Permission.ignoreBatteryOptimizations.isGranted;
  }

  Future<({String model, String manufacturer, String osVersion})>
  _describeDevice() async {
    final plugin = DeviceInfoPlugin();

    if (Platform.isAndroid) {
      final info = await plugin.androidInfo;
      return (
        model: info.model,
        manufacturer: info.manufacturer,
        osVersion: info.version.release,
      );
    }
    if (Platform.isIOS) {
      final info = await plugin.iosInfo;
      return (
        model: info.utsname.machine,
        manufacturer: 'Apple',
        osVersion: info.systemVersion,
      );
    }
    return (model: 'unknown', manufacturer: 'unknown', osVersion: 'unknown');
  }
}

/// The Android OEMs that aggressively terminate background work and silently
/// cancel alarms (§9.5).
///
/// This is the highest-risk area on Android and is not fully solvable in code.
/// Detecting the vendor lets the doctor flow deep-link to the right settings
/// screen instead of offering generic advice nobody can act on.
enum AndroidVendor {
  xiaomi('Xiaomi', 'MIUI'),
  samsung('Samsung', 'One UI'),
  huawei('Huawei', 'EMUI'),
  oppo('OPPO', 'ColorOS'),
  vivo('vivo', 'Funtouch OS'),
  other('', '');

  const AndroidVendor(this.manufacturerPrefix, this.skinName);
  final String manufacturerPrefix;
  final String skinName;

  static AndroidVendor fromManufacturer(String manufacturer) {
    final lower = manufacturer.toLowerCase();
    for (final vendor in values.where((v) => v != other)) {
      if (lower.startsWith(vendor.manufacturerPrefix.toLowerCase())) {
        return vendor;
      }
    }
    return other;
  }

  /// Whether this vendor is known to need explicit autostart permission on top
  /// of the standard battery-optimisation exemption.
  bool get needsAutostartGuidance => this != other && this != samsung;
}
