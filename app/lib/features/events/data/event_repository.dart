import 'dart:async';

import 'package:timezone/timezone.dart' as tz;
import 'package:uuid/uuid.dart';

import '../../../core/bridge/widget_bridge.dart';
import '../../../core/bridge/widget_payload.dart';
import '../../../core/time/clock.dart';
import '../../../core/time/recurrence.dart';
import '../domain/event.dart';
import 'event_local_service.dart';

/// The single source of truth for events, as far as the rest of the app is
/// concerned.
///
/// Every mutation runs the write path of technical-design.md §5.2: write the
/// row, recompute `next_occurrence_utc`, enqueue a sync operation, reschedule
/// notifications, rewrite the widget payload. The last two are debounced by
/// 300ms so a rapid sequence of edits produces one reschedule, not ten.
final class EventRepository {
  EventRepository({
    required EventLocalService local,
    required Clock clock,
    required WidgetBridge widgetBridge,
    RecurrenceExpander expander = const RecurrenceExpander(),
    Uuid uuid = const Uuid(),
    Duration sideEffectDebounce = const Duration(milliseconds: 300),
  }) : _local = local,
       _clock = clock,
       _widgetBridge = widgetBridge,
       _expander = expander,
       _uuid = uuid,
       _debounce = sideEffectDebounce;

  final EventLocalService _local;
  final Clock _clock;
  final WidgetBridge _widgetBridge;
  final RecurrenceExpander _expander;
  final Uuid _uuid;
  final Duration _debounce;

  Timer? _sideEffectTimer;

  Stream<List<Event>> watchActive() => _local.watchActive();

  Stream<Event?> watchById(String id) => _local.watchById(id);

  /// Mints a new event with a time-ordered v7 id (§4.1).
  Event draft({
    required String title,
    required EventKind kind,
    DateTime? localDate,
    DateTime? instantUtc,
  }) {
    final now = _clock.nowUtc();
    return Event(
      id: _uuid.v7(),
      title: title,
      kind: kind,
      localDate: localDate,
      instantUtc: instantUtc,
      timeZone: kind == EventKind.timed ? _clock.deviceTimeZone().name : null,
      createdAt: now,
      updatedAt: now,
    );
  }

  Future<void> save(Event event, {bool syncEnabled = false}) async {
    final stamped = event.copyWith(updatedAt: _clock.nowUtc());
    await _local.upsert(
      stamped,
      nextOccurrenceUtc: nextOccurrenceUtc(stamped),
      enqueueSync: syncEnabled,
    );
    _scheduleSideEffects();
  }

  Future<void> delete(String id, {bool syncEnabled = false}) async {
    await _local.softDelete(id, _clock.nowUtc(), enqueueSync: syncEnabled);
    _scheduleSideEffects();
  }

  /// The materialised sort key (§5.1).
  ///
  /// For a recurring event this is the next occurrence; for a one-off it is the
  /// event's own instant, which may be in the past — the list screen keeps
  /// those in its "Past" section rather than dropping them.
  DateTime? nextOccurrenceUtc(Event event) {
    final zone = _clock.deviceTimeZone();
    final nowLocal = _clock.nowLocal();

    DateTime? seed;
    switch (event.kind) {
      case EventKind.allDay:
        final date = event.localDate;
        if (date == null) return null;
        seed = DateTime(date.year, date.month, date.day);
      case EventKind.timed:
        final instant = event.instantUtc;
        if (instant == null) return null;
        final local = tz.TZDateTime.from(instant, zone);
        seed = DateTime(
          local.year,
          local.month,
          local.day,
          local.hour,
          local.minute,
        );
    }

    final rule = event.recurrence;
    final occurrence = rule == null
        ? seed
        : _expander.nextOccurrence(
            rule: rule,
            seed: seed,
            from: DateTime(nowLocal.year, nowLocal.month, nowLocal.day),
          );

    return tz.TZDateTime(
      zone,
      occurrence.year,
      occurrence.month,
      occurrence.day,
      occurrence.hour,
      occurrence.minute,
    ).toUtc();
  }

  /// Recomputes every recurring event's sort key. Runs at each local midnight
  /// rollover (§7.5).
  Future<void> recomputeAllOccurrences() async {
    final events = await watchActive().first;
    for (final event in events.where((e) => e.isRecurring)) {
      await _local.setNextOccurrence(event.id, nextOccurrenceUtc(event));
    }
    await rewriteWidgetPayload();
  }

  /// Steps 4 and 5 of the write path, debounced (§5.2).
  void _scheduleSideEffects() {
    _sideEffectTimer?.cancel();
    _sideEffectTimer = Timer(_debounce, () async {
      // TODO(notifications): reschedule the 60-slot notification window (§8.3).
      await rewriteWidgetPayload();
    });
  }

  Future<void> rewriteWidgetPayload({String locale = 'en'}) async {
    final events = await watchActive().first;
    final payload = buildWidgetPayload(events, locale: locale);
    final result = await _widgetBridge.write(payload);
    if (result.isOk) _lastPayloadWrittenAt = payload.writtenAt;
  }

  DateTime? _lastPayloadWrittenAt;

  /// When the widget payload was last written successfully.
  ///
  /// The doctor flow checks this: a stale `written_at` means our writes are
  /// failing, which on Android is usually an OEM power manager killing us
  /// (§9.5, §14.3).
  Future<DateTime?> lastWidgetPayloadWrittenAt() async => _lastPayloadWrittenAt;

  /// Selects and shapes the events the native widgets will render (§9.2, §9.7).
  WidgetPayload buildWidgetPayload(List<Event> events, {String locale = 'en'}) {
    final own = <Event>[];
    final shared = <Event>[];
    for (final event in events) {
      (event.isShared ? shared : own).add(event);
    }

    final selected =
        <Event>[
          ...own.take(WidgetPayload.maxEvents),
          ...shared.take(WidgetPayload.maxSharedEvents),
        ]..sort((a, b) {
          if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
          final an = nextOccurrenceUtc(a);
          final bn = nextOccurrenceUtc(b);
          if (an == null || bn == null) return 0;
          return an.compareTo(bn);
        });

    return WidgetPayload(
      writtenAt: _clock.nowUtc(),
      locale: locale,
      events: selected
          .take(WidgetPayload.maxEvents)
          .map(
            (e) => WidgetPayloadEvent(
              id: e.id,
              title: e.title,
              emoji: e.emoji,
              colour: e.colour,
              kind: e.kind,
              // Absolute targets only — never a precomputed count (§9.2).
              targetLocalDate: e.localDate == null
                  ? null
                  : _isoDate(e.localDate!),
              targetInstantUtc: e.instantUtc,
              displayFormat: e.displayFormat,
              workingDaysOnly: e.workingDaysOnly,
              workweek: e.workweek,
              shared: e.isShared,
            ),
          )
          .toList(growable: false),
    );
  }

  void dispose() => _sideEffectTimer?.cancel();
}

String _isoDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';
