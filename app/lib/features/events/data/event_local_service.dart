import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/data/database.dart';
import '../../../core/sync/field_versions.dart';
import '../domain/event.dart';
import 'event_mapper.dart';

/// Stateless wrapper over the local database. Knows SQL; knows nothing about
/// sync, widgets or notifications.
final class EventLocalService {
  const EventLocalService(this._db);

  final SoonerDatabase _db;

  /// Live query for the list screen, ordered by the materialised sort key
  /// (technical-design.md §5.1).
  Stream<List<Event>> watchActive() {
    final query = _db.select(_db.events)
      ..where((e) => e.deletedAt.isNull())
      ..orderBy([
        (e) => OrderingTerm(expression: e.isPinned, mode: OrderingMode.desc),
        (e) => OrderingTerm(
          expression: e.nextOccurrenceUtc,
          mode: OrderingMode.asc,
        ),
      ]);
    return query.watch().map(
      (rows) => rows.map((r) => eventFromRow(r)).toList(),
    );
  }

  Stream<Event?> watchById(String id) {
    final query = _db.select(_db.events)..where((e) => e.id.equals(id));
    return query.watchSingleOrNull().map(
      (r) => r == null ? null : eventFromRow(r),
    );
  }

  Future<Event?> findById(String id) async {
    final query = _db.select(_db.events)..where((e) => e.id.equals(id));
    final row = await query.getSingleOrNull();
    return row == null ? null : eventFromRow(row);
  }

  /// The write path of §5.2, steps 1–3, as a single transaction.
  ///
  /// Rescheduling notifications (step 4) and rewriting the widget payload
  /// (step 5) are the repository's job, because they are debounced across
  /// transactions rather than performed inside one.
  Future<void> upsert(
    Event event, {
    required DateTime? nextOccurrenceUtc,
    required bool enqueueSync,
  }) {
    return _db.transaction(() async {
      await _db
          .into(_db.events)
          .insertOnConflictUpdate(
            event.toCompanion(nextOccurrenceUtc: nextOccurrenceUtc),
          );

      await (_db.delete(
        _db.eventTags,
      )..where((t) => t.eventId.equals(event.id))).go();
      for (final tagId in event.tagIds) {
        await _db
            .into(_db.eventTags)
            .insertOnConflictUpdate(
              EventTagsCompanion.insert(eventId: event.id, tagId: tagId),
            );
      }

      if (enqueueSync) {
        await _enqueue(
          event.id,
          event.isDeleted ? 'delete' : 'upsert',
          event.toJson(),
        );
      }
    });
  }

  /// Soft delete. The tombstone is what carries the deletion to other devices
  /// (§6.3), and deletion always wins over a stale edit (§6.4).
  Future<void> softDelete(
    String id,
    DateTime deletedAt, {
    required bool enqueueSync,
  }) {
    return _db.transaction(() async {
      await (_db.update(_db.events)..where((e) => e.id.equals(id))).write(
        EventsCompanion(
          deletedAt: Value(deletedAt),
          updatedAt: Value(deletedAt),
          nextOccurrenceUtc: const Value(null),
        ),
      );
      if (enqueueSync) {
        await _enqueue(id, 'delete', {
          'id': id,
          'deleted_at': deletedAt.toIso8601String(),
        });
      }
    });
  }

  /// Rewrites the materialised sort key for one event (§7.5).
  Future<void> setNextOccurrence(String id, DateTime? nextOccurrenceUtc) {
    return (_db.update(_db.events)..where((e) => e.id.equals(id))).write(
      EventsCompanion(nextOccurrenceUtc: Value(nextOccurrenceUtc)),
    );
  }

  /// Writes a row that came from the server, without re-enqueueing it for
  /// upload and without touching the local tag join table (technical-design.md
  /// §6.3, §6.4).
  Future<void> applyRemote(
    Event event, {
    required DateTime? nextOccurrenceUtc,
    required FieldVersions versions,
  }) {
    return _db.transaction(() async {
      await _db
          .into(_db.events)
          .insertOnConflictUpdate(
            event
                .toCompanion(nextOccurrenceUtc: nextOccurrenceUtc)
                .copyWith(fieldVersions: Value(versions.encode())),
          );
    });
  }

  /// The per-field timestamps stored alongside an event (§6.4).
  Future<FieldVersions> fieldVersionsOf(String id) async {
    final query = _db.select(_db.events)..where((e) => e.id.equals(id));
    final row = await query.getSingleOrNull();
    return FieldVersions.decode(row?.fieldVersions);
  }

  /// Stamps every mergeable field with [at] after a local mutation.
  Future<void> stampFieldVersions(
    String id,
    Iterable<String> fields,
    DateTime at,
  ) async {
    final existing = await fieldVersionsOf(id);
    await (_db.update(_db.events)..where((e) => e.id.equals(id))).write(
      EventsCompanion(
        fieldVersions: Value(existing.stampAll(fields, at).encode()),
      ),
    );
  }

  Future<void> _enqueue(
    String entityId,
    String op,
    Map<String, dynamic> payload,
  ) {
    return _db
        .into(_db.syncOutbox)
        .insert(
          SyncOutboxCompanion.insert(
            entityType: 'event',
            entityId: entityId,
            op: op,
            payload: jsonEncode(payload),
            createdAt: DateTime.now().toUtc(),
          ),
        );
  }
}
