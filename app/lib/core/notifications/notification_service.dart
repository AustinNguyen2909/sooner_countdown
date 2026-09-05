import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../result/result.dart';
import 'reminder_instant.dart';

/// Whether the user has granted what we need to deliver a reminder (§8.1).
final class NotificationPermissions {
  const NotificationPermissions({
    required this.notificationsGranted,
    required this.exactAlarmsGranted,
  });

  final bool notificationsGranted;

  /// Android only. iOS has no equivalent; reported as true there.
  final bool exactAlarmsGranted;

  bool get isComplete => notificationsGranted && exactAlarmsGranted;
}

/// Thin wrapper over `flutter_local_notifications`.
///
/// Scheduling always uses `zonedSchedule` with an explicit [tz.TZDateTime].
/// The `schedule` variant with a raw `DateTime` does not survive DST correctly
/// (technical-design.md §8.1), and a reminder that fires an hour late twice a
/// year is a bug the user will attribute to the whole app.
final class NotificationService {
  NotificationService(this._plugin);

  final FlutterLocalNotificationsPlugin _plugin;

  static const String reminderChannelId = 'sooner_reminders';
  static const String sentinelChannelId = 'sooner_window';
  static const String liveChannelId = 'sooner_live';

  /// Reserved id for the window sentinel, kept outside the hash space that
  /// [ReminderInstant.notificationId] draws from.
  static const int sentinelNotificationId = 1;

  static const String sentinelPayload = 'advance_notification_window';

  Future<void> initialize({void Function(String? payload)? onTapped}) async {
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      // Permission is requested at the first reminder-setting action, not at
      // launch (§8.1), so every request flag here is false.
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );

    await _plugin.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: (response) =>
          onTapped?.call(response.payload),
    );
  }

  /// Asks for permission. Called from the first reminder-setting action.
  Future<NotificationPermissions> requestPermissions() async {
    if (Platform.isIOS) {
      final granted = await _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: true, sound: true);
      return NotificationPermissions(
        notificationsGranted: granted ?? false,
        exactAlarmsGranted: true,
      );
    }

    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final notifications =
        await android?.requestNotificationsPermission() ?? false;
    final exact = await android?.requestExactAlarmsPermission() ?? false;
    return NotificationPermissions(
      notificationsGranted: notifications,
      exactAlarmsGranted: exact,
    );
  }

  /// Current permission state, without prompting. Used by the doctor flow
  /// (§14.3) and by the diagnostics payload (§14.2).
  Future<NotificationPermissions> checkPermissions() async {
    if (Platform.isIOS) {
      final granted = await _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.checkPermissions();
      return NotificationPermissions(
        notificationsGranted: granted?.isEnabled ?? false,
        exactAlarmsGranted: true,
      );
    }

    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    return NotificationPermissions(
      notificationsGranted: await android?.areNotificationsEnabled() ?? false,
      exactAlarmsGranted:
          await android?.canScheduleExactNotifications() ?? false,
    );
  }

  Future<int> pendingCount() async =>
      (await _plugin.pendingNotificationRequests()).length;

  Future<void> cancelAll() => _plugin.cancelAll();

  Future<Result<void>> schedule(
    ReminderInstant reminder, {
    required tz.Location zone,
    required String body,
  }) async {
    try {
      await _plugin.zonedSchedule(
        id: reminder.notificationId,
        title: reminder.eventTitle,
        body: body,
        scheduledDate: tz.TZDateTime.from(reminder.instantUtc, zone),
        notificationDetails: _reminderDetails(),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: reminder.eventId,
      );
      return const Result.ok(null);
    } catch (error, stackTrace) {
      return Result.err(error, stackTrace);
    }
  }

  /// The sentinel is silent and low-importance: its only job is to wake the app
  /// so the window advances (§8.3). The user should never see it.
  Future<Result<void>> scheduleSentinel(
    DateTime instantUtc, {
    required tz.Location zone,
  }) async {
    try {
      await _plugin.zonedSchedule(
        id: sentinelNotificationId,
        scheduledDate: tz.TZDateTime.from(instantUtc, zone),
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            sentinelChannelId,
            'Reminder upkeep',
            channelDescription: 'Keeps your reminders scheduled. Never shown.',
            importance: Importance.min,
            priority: Priority.min,
            silent: true,
            showWhen: false,
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: false,
            presentSound: false,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: sentinelPayload,
      );
      return const Result.ok(null);
    } catch (error, stackTrace) {
      return Result.err(error, stackTrace);
    }
  }

  /// Fires ten seconds out so the doctor flow can ask the user whether it
  /// actually arrived (§14.3, step 5).
  Future<Result<void>> fireTestNotification({
    required tz.Location zone,
    required DateTime nowUtc,
    required String title,
    required String body,
  }) async {
    try {
      await _plugin.zonedSchedule(
        id: sentinelNotificationId + 1,
        title: title,
        body: body,
        scheduledDate: tz.TZDateTime.from(
          nowUtc.add(const Duration(seconds: 10)),
          zone,
        ),
        notificationDetails: _reminderDetails(),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
      return const Result.ok(null);
    } catch (error, stackTrace) {
      return Result.err(error, stackTrace);
    }
  }

  NotificationDetails _reminderDetails() => const NotificationDetails(
    android: AndroidNotificationDetails(
      reminderChannelId,
      'Countdown reminders',
      channelDescription: 'Reminders for your countdowns.',
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
  );
}
