import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/data/database.dart';
import '../../../core/time/recurrence.dart';
import '../domain/event.dart';

/// Translates between the Drift row and the domain model.
///
/// Keeping this in one place is what lets the schema carry storage concerns
/// (jsonb-as-text, a materialised sort key) without leaking them into the
/// domain (technical-design.md §3.1).
extension EventRowMapper on Event {
  EventsCompanion toCompanion({DateTime? nextOccurrenceUtc}) => EventsCompanion(
    id: Value(id),
    title: Value(title),
    emoji: Value(emoji),
    colour: Value(colour),
    kind: Value(kind.name),
    localDate: Value(localDate == null ? null : _formatDate(localDate!)),
    instantUtc: Value(instantUtc),
    timeZone: Value(timeZone),
    recurrence: Value(
      recurrence == null ? null : jsonEncode(recurrence!.toJson()),
    ),
    notes: Value(notes),
    displayFormat: Value(displayFormat.name),
    workingDaysOnly: Value(workingDaysOnly),
    workweek: Value(workweek),
    reminders: Value(jsonEncode(reminders.map((r) => r.toJson()).toList())),
    isPinned: Value(isPinned),
    nextOccurrenceUtc: Value(nextOccurrenceUtc),
    createdAt: Value(createdAt),
    updatedAt: Value(updatedAt),
    deletedAt: Value(deletedAt),
    ownerId: Value(ownerId),
    shareId: Value(shareId),
    sourceCalendarId: Value(sourceCalendarId),
    sourceEventId: Value(sourceEventId),
  );
}

/// Builds the domain model from a Drift row.
Event eventFromRow(EventRow row, {List<String> tagIds = const []}) => Event(
  id: row.id,
  title: row.title,
  emoji: row.emoji,
  colour: row.colour,
  kind: EventKind.values.byName(row.kind),
  localDate: row.localDate == null ? null : DateTime.parse(row.localDate!),
  instantUtc: row.instantUtc,
  timeZone: row.timeZone,
  recurrence: row.recurrence == null
      ? null
      : Recurrence.fromJson(
          jsonDecode(row.recurrence!) as Map<String, dynamic>,
        ),
  notes: row.notes,
  displayFormat: DisplayFormat.values.byName(row.displayFormat),
  workingDaysOnly: row.workingDaysOnly,
  workweek: row.workweek,
  reminders: (jsonDecode(row.reminders) as List<dynamic>)
      .map((e) => ReminderOffset.fromJson(e as Map<String, dynamic>))
      .toList(growable: false),
  isPinned: row.isPinned,
  tagIds: tagIds,
  createdAt: row.createdAt,
  updatedAt: row.updatedAt,
  deletedAt: row.deletedAt,
  ownerId: row.ownerId,
  shareId: row.shareId,
  sourceCalendarId: row.sourceCalendarId,
  sourceEventId: row.sourceEventId,
);

/// `yyyy-MM-dd`, with no timezone. All-day events are floating (§4.3).
String _formatDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';
