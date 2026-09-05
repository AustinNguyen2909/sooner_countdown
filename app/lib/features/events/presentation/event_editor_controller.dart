import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/sync/conflict_merge.dart';
import '../../../core/time/clock.dart';
import '../../../core/time/recurrence.dart';
import '../../paywall/data/entitlement_repository.dart';
import '../../paywall/domain/entitlement.dart';
import '../data/event_local_service.dart';
import '../data/event_repository.dart';
import '../domain/event.dart';

/// Draft state for the create/edit flow.
///
/// Held separately from the stored event so an abandoned edit changes nothing —
/// and so the save is a single transaction rather than a stream of partial
/// writes that would each trigger a widget rewrite and a reschedule.
final class EventDraft {
  const EventDraft({
    required this.id,
    required this.title,
    required this.kind,
    this.emoji,
    this.colour = 0xFF2F6FED,
    this.localDate,
    this.instantUtc,
    this.recurrence,
    this.notes,
    this.displayFormat = DisplayFormat.auto,
    this.workingDaysOnly = false,
    this.workweek = 31,
    this.reminders = const [],
    this.isPinned = false,
    this.isNew = true,
  });

  final String id;
  final String title;
  final EventKind kind;
  final String? emoji;
  final int colour;
  final DateTime? localDate;
  final DateTime? instantUtc;
  final Recurrence? recurrence;
  final String? notes;
  final DisplayFormat displayFormat;
  final bool workingDaysOnly;
  final int workweek;
  final List<ReminderOffset> reminders;
  final bool isPinned;
  final bool isNew;

  /// Mirrors the `events_time_shape` database constraint: exactly one time
  /// representation must be populated (§4.3).
  bool get isValid {
    if (title.trim().isEmpty || title.trim().length > 120) return false;
    return switch (kind) {
      EventKind.allDay => localDate != null,
      EventKind.timed => instantUtc != null,
    };
  }

  EventDraft copyWith({
    String? title,
    EventKind? kind,
    String? emoji,
    int? colour,
    DateTime? localDate,
    DateTime? instantUtc,
    Recurrence? recurrence,
    bool clearRecurrence = false,
    String? notes,
    DisplayFormat? displayFormat,
    bool? workingDaysOnly,
    int? workweek,
    List<ReminderOffset>? reminders,
    bool? isPinned,
  }) => EventDraft(
    id: id,
    title: title ?? this.title,
    kind: kind ?? this.kind,
    emoji: emoji ?? this.emoji,
    colour: colour ?? this.colour,
    localDate: localDate ?? this.localDate,
    instantUtc: instantUtc ?? this.instantUtc,
    recurrence: clearRecurrence ? null : (recurrence ?? this.recurrence),
    notes: notes ?? this.notes,
    displayFormat: displayFormat ?? this.displayFormat,
    workingDaysOnly: workingDaysOnly ?? this.workingDaysOnly,
    workweek: workweek ?? this.workweek,
    reminders: reminders ?? this.reminders,
    isPinned: isPinned ?? this.isPinned,
    isNew: isNew,
  );

  /// Rebuilds the draft with a different time representation, clearing the one
  /// that no longer applies.
  EventDraft withTimeShape({
    required EventKind kind,
    DateTime? localDate,
    DateTime? instantUtc,
  }) => EventDraft(
    id: id,
    title: title,
    kind: kind,
    emoji: emoji,
    colour: colour,
    localDate: localDate,
    instantUtc: instantUtc,
    recurrence: recurrence,
    notes: notes,
    displayFormat: displayFormat,
    workingDaysOnly: workingDaysOnly,
    workweek: workweek,
    reminders: reminders,
    isPinned: isPinned,
    isNew: isNew,
  );

  static EventDraft from(Event event) => EventDraft(
    id: event.id,
    title: event.title,
    kind: event.kind,
    emoji: event.emoji,
    colour: event.colour,
    localDate: event.localDate,
    instantUtc: event.instantUtc,
    recurrence: event.recurrence,
    notes: event.notes,
    displayFormat: event.displayFormat,
    workingDaysOnly: event.workingDaysOnly,
    workweek: event.workweek,
    reminders: event.reminders,
    isPinned: event.isPinned,
    isNew: false,
  );
}

/// Drives the editor.
///
/// A plain [ValueNotifier] rather than a Riverpod notifier: the draft is
/// ephemeral state belonging to one screen, and an abandoned edit should leave
/// no trace in the provider graph. Repositories are still injected, so nothing
/// here reaches for its own dependencies.
final class EventEditorController extends ValueNotifier<EventDraft> {
  EventEditorController({
    required EventRepository repository,
    required EventLocalService local,
    required EntitlementRepository entitlement,
    required Clock clock,
    Event? existing,
  }) : _repository = repository,
       _local = local,
       _entitlement = entitlement,
       _clock = clock,
       _existing = existing,
       super(
         existing == null
             ? EventDraft(
                 id: repository.draft(title: '', kind: EventKind.allDay).id,
                 title: '',
                 kind: EventKind.allDay,
               )
             : EventDraft.from(existing),
       );

  final EventRepository _repository;
  final EventLocalService _local;
  final EntitlementRepository _entitlement;
  final Clock _clock;
  final Event? _existing;

  void setTitle(String title) => value = value.copyWith(title: title);
  void setEmoji(String? emoji) => value = value.copyWith(emoji: emoji);
  void setColour(int colour) => value = value.copyWith(colour: colour);
  void setNotes(String? notes) => value = value.copyWith(notes: notes);
  void setPinned(bool pinned) => value = value.copyWith(isPinned: pinned);

  void setRecurrence(Recurrence? recurrence) => value = recurrence == null
      ? value.copyWith(clearRecurrence: true)
      : value.copyWith(recurrence: recurrence);

  /// Switching to an all-day event drops the instant, and vice versa — keeping
  /// both would violate the time-shape constraint on save.
  void setAllDay(DateTime localDate) => value = value.withTimeShape(
    kind: EventKind.allDay,
    localDate: DateTime(localDate.year, localDate.month, localDate.day),
  );

  void setTimed(DateTime instantUtc) => value = value.withTimeShape(
    kind: EventKind.timed,
    instantUtc: instantUtc.toUtc(),
  );

  /// Premium (§13.1). Ignored rather than thrown, so a stale UI cannot put an
  /// unentitled value into the draft.
  void setDisplayFormat(DisplayFormat format) {
    if (!_entitlement.allows(PremiumFeature.customDisplayFormat)) return;
    value = value.copyWith(displayFormat: format);
  }

  void setWorkingDays({required bool enabled, int? workweek}) =>
      value = value.copyWith(workingDaysOnly: enabled, workweek: workweek);

  void toggleReminder(ReminderKind kind) {
    if (kind == ReminderKind.custom &&
        !_entitlement.allows(PremiumFeature.customReminderOffset)) {
      return;
    }

    final existing = value.reminders.any((r) => r.kind == kind);
    value = value.copyWith(
      reminders: existing
          ? [
              for (final r in value.reminders)
                if (r.kind != kind) r,
            ]
          : [...value.reminders, ReminderOffset(kind: kind)],
    );
  }

  /// Persists the draft. Returns false if it is not valid, so the view can
  /// surface the problem rather than silently doing nothing.
  Future<bool> save() async {
    final draft = value;
    if (!draft.isValid) return false;

    final now = _clock.nowUtc();
    final event = Event(
      id: draft.id,
      title: draft.title.trim(),
      emoji: draft.emoji,
      colour: draft.colour,
      kind: draft.kind,
      localDate: draft.kind == EventKind.allDay ? draft.localDate : null,
      instantUtc: draft.kind == EventKind.timed ? draft.instantUtc : null,
      timeZone: draft.kind == EventKind.timed
          ? _clock.deviceTimeZone().name
          : null,
      recurrence: draft.recurrence,
      notes: draft.notes,
      displayFormat: draft.displayFormat,
      workingDaysOnly: draft.workingDaysOnly,
      workweek: draft.workweek,
      reminders: draft.reminders,
      isPinned: draft.isPinned,
      createdAt: _existing?.createdAt ?? now,
      updatedAt: now,
      ownerId: _existing?.ownerId,
      shareId: _existing?.shareId,
    );

    await _repository.save(
      event,
      syncEnabled: _entitlement.allows(PremiumFeature.sync),
    );

    // Stamped after the write so a later merge can tell which side touched
    // what (§6.4). Every merged field, grouped ones included — an unstamped
    // field falls back to the row's updated_at and loses its independence.
    await _local.stampFieldVersions(event.id, allMergedEventFields, now);
    return true;
  }
}

/// One event, live. Used by the detail screen and to seed the editor.
final eventByIdProvider = StreamProvider.family<Event?, String>(
  (ref, id) => ref.watch(eventRepositoryProvider).watchById(id),
);

/// Builds a controller for [existing], or for a brand-new event when null.
///
/// Takes a [WidgetRef] because the editor is always constructed from a view;
/// the dependencies themselves still come out of the provider graph.
EventEditorController createEventEditorController(
  WidgetRef ref, {
  Event? existing,
}) => EventEditorController(
  repository: ref.read(eventRepositoryProvider),
  local: ref.read(eventLocalServiceProvider),
  entitlement: ref.read(entitlementRepositoryProvider),
  clock: ref.read(clockProvider),
  existing: existing,
);
