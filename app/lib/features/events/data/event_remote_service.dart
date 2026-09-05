import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/result/result.dart';
import '../../../core/sync/field_versions.dart';
import '../../../core/time/recurrence.dart';
import '../domain/event.dart';

/// One page of a delta pull, plus the cursor to resume from.
final class EventDelta {
  const EventDelta({
    required this.events,
    required this.fieldVersions,
    required this.cursor,
    required this.hasMore,
  });

  /// Includes tombstones (`deleted_at is not null`) so deletions propagate
  /// (technical-design.md §6.3).
  final List<Event> events;
  final Map<String, FieldVersions> fieldVersions;
  final DateTime? cursor;
  final bool hasMore;
}

/// Stateless wrapper over the Supabase `events` table.
///
/// Knows the wire format and nothing else. The row mapping is written out
/// explicitly rather than reusing `Event.toJson()`, because the table has
/// constraints the domain model does not encode — notably `events_time_shape`,
/// which refuses to represent an all-day event as an instant (§4.3).
final class EventRemoteService {
  const EventRemoteService(this._client);

  final SupabaseClient _client;

  static const String _table = 'events';
  static const int _pageSize = 500;

  /// Delta pull: `updated_at > cursor`, ordered, paged (§6.3).
  Future<Result<EventDelta>> pullSince(
    DateTime? cursor, {
    required String ownerId,
  }) async {
    try {
      var query = _client.from(_table).select().eq('owner_id', ownerId);
      if (cursor != null) {
        query = query.gt('updated_at', cursor.toUtc().toIso8601String());
      }
      final rows = await query.order('updated_at').limit(_pageSize);

      final events = <Event>[];
      final versions = <String, FieldVersions>{};
      DateTime? highest = cursor;

      for (final row in rows) {
        final event = _fromRow(row);
        events.add(event);
        versions[event.id] = FieldVersions.fromJson(
          (row['field_versions'] as Map?)?.cast<String, dynamic>() ?? const {},
        );
        if (highest == null || event.updatedAt.isAfter(highest)) {
          highest = event.updatedAt;
        }
      }

      return Result.ok(
        EventDelta(
          events: events,
          fieldVersions: versions,
          cursor: highest,
          hasMore: rows.length == _pageSize,
        ),
      );
    } catch (error, stackTrace) {
      return Result.err(error, stackTrace);
    }
  }

  /// Pushes one event. The server stamps `updated_at`, which is what bounds
  /// clock skew between devices (§6.4).
  Future<Result<void>> upsert(
    Event event, {
    required String ownerId,
    required FieldVersions versions,
  }) async {
    try {
      await _client
          .from(_table)
          .upsert(_toRow(event, ownerId: ownerId, versions: versions));
      return const Result.ok(null);
    } catch (error, stackTrace) {
      return Result.err(error, stackTrace);
    }
  }

  /// Soft delete. There is deliberately no DELETE policy on the table —
  /// deletion goes through the update path so the tombstone can propagate.
  Future<Result<void>> softDelete(String id, DateTime deletedAt) async {
    try {
      await _client
          .from(_table)
          .update({'deleted_at': deletedAt.toUtc().toIso8601String()})
          .eq('id', id);
      return const Result.ok(null);
    } catch (error, stackTrace) {
      return Result.err(error, stackTrace);
    }
  }

  Map<String, dynamic> _toRow(
    Event event, {
    required String ownerId,
    required FieldVersions versions,
  }) {
    final isAllDay = event.kind == EventKind.allDay;
    return {
      'id': event.id,
      'owner_id': ownerId,
      'title': event.title,
      'emoji': event.emoji,
      'colour': event.colour,
      'notes': event.notes,
      'kind': event.kind.name,
      // Exactly one time shape is populated; the other three columns must be
      // null or `events_time_shape` rejects the row.
      'local_date': isAllDay ? _isoDate(event.localDate!) : null,
      'instant_utc': isAllDay
          ? null
          : event.instantUtc!.toUtc().toIso8601String(),
      'time_zone': isAllDay ? null : event.timeZone,
      'recurrence': event.recurrence?.toJson(),
      'display_format': event.displayFormat.name,
      'working_days_only': event.workingDaysOnly,
      'workweek': event.workweek,
      'reminders': event.reminders.map((r) => r.toJson()).toList(),
      'is_pinned': event.isPinned,
      'next_occurrence_utc': null,
      'share_id': event.shareId,
      'field_versions': versions.toJson(),
      'deleted_at': event.deletedAt?.toUtc().toIso8601String(),
    };
  }

  Event _fromRow(Map<String, dynamic> row) {
    final kind = EventKind.values.byName(row['kind'] as String);
    final recurrence = row['recurrence'];
    return Event(
      id: row['id'] as String,
      title: row['title'] as String,
      emoji: row['emoji'] as String?,
      colour: (row['colour'] as num).toInt(),
      kind: kind,
      localDate: row['local_date'] == null
          ? null
          : DateTime.parse(row['local_date'] as String),
      instantUtc: row['instant_utc'] == null
          ? null
          : DateTime.parse(row['instant_utc'] as String).toUtc(),
      timeZone: row['time_zone'] as String?,
      recurrence: recurrence is Map
          ? Recurrence.fromJson(recurrence.cast<String, dynamic>())
          : null,
      notes: row['notes'] as String?,
      displayFormat: DisplayFormat.values.byName(
        row['display_format'] as String,
      ),
      workingDaysOnly: row['working_days_only'] as bool,
      workweek: (row['workweek'] as num).toInt(),
      reminders: [
        for (final reminder in (row['reminders'] as List? ?? const []))
          ReminderOffset.fromJson((reminder as Map).cast<String, dynamic>()),
      ],
      isPinned: row['is_pinned'] as bool,
      createdAt: DateTime.parse(row['created_at'] as String).toUtc(),
      updatedAt: DateTime.parse(row['updated_at'] as String).toUtc(),
      deletedAt: row['deleted_at'] == null
          ? null
          : DateTime.parse(row['deleted_at'] as String).toUtc(),
      ownerId: row['owner_id'] as String?,
      shareId: row['share_id'] as String?,
    );
  }
}

String _isoDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';
