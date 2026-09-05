import 'package:drift/drift.dart';

import '../data/database.dart';
import 'sync_status.dart';

/// One pending mutation, as read back off the queue.
final class OutboxOperation {
  const OutboxOperation({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.op,
    required this.payload,
    required this.attempts,
  });

  final int id;
  final String entityType;
  final String entityId;
  final String op;
  final String payload;
  final int attempts;
}

/// Reads and retires entries in the local mutation queue
/// (technical-design.md §6.2).
///
/// The queue itself is written by the feature repositories inside the same
/// transaction as the row they are changing, so an operation can never be lost
/// between the write and the enqueue.
final class OutboxService {
  const OutboxService(this._db);

  final SoonerDatabase _db;

  /// Operations that are due now, oldest first.
  ///
  /// Ordering by `created_at` keeps a create ahead of the update that follows
  /// it, which matters because the server would reject an update to a row it
  /// has never seen.
  Future<List<OutboxOperation>> due(DateTime now, {int limit = 50}) async {
    final query = _db.select(_db.syncOutbox)
      ..where(
        (o) =>
            o.nextAttemptAt.isNull() |
            o.nextAttemptAt.isSmallerOrEqualValue(now),
      )
      ..orderBy([(o) => OrderingTerm(expression: o.createdAt)])
      ..limit(limit);

    final rows = await query.get();
    return [
      for (final row in rows)
        OutboxOperation(
          id: row.id,
          entityType: row.entityType,
          entityId: row.entityId,
          op: row.op,
          payload: row.payload,
          attempts: row.attempts,
        ),
    ];
  }

  Future<int> depth() async {
    final count = _db.syncOutbox.id.count();
    final row = await (_db.selectOnly(
      _db.syncOutbox,
    )..addColumns([count])).getSingle();
    return row.read(count) ?? 0;
  }

  Future<void> succeed(int id) =>
      (_db.delete(_db.syncOutbox)..where((o) => o.id.equals(id))).go();

  /// Records a failure and schedules the retry. Never drops the operation —
  /// after ten consecutive failures the sync status surfaces in Settings
  /// instead (§6.2).
  Future<void> fail(int id, Object error, DateTime now) {
    return _db.transaction(() async {
      final row = await (_db.select(
        _db.syncOutbox,
      )..where((o) => o.id.equals(id))).getSingleOrNull();
      if (row == null) return;

      final attempts = row.attempts + 1;
      await (_db.update(_db.syncOutbox)..where((o) => o.id.equals(id))).write(
        SyncOutboxCompanion(
          attempts: Value(attempts),
          nextAttemptAt: Value(now.add(outboxBackoff(attempts))),
          lastError: Value(_describe(error)),
        ),
      );
    });
  }

  /// Coalesces superseded writes for the same entity.
  ///
  /// An owner editing a title character by character otherwise queues one
  /// upload per keystroke; only the last one carries state the server needs.
  Future<int> collapseSupersededUpserts() async {
    final rows = await (_db.select(
      _db.syncOutbox,
    )..orderBy([(o) => OrderingTerm(expression: o.createdAt)])).get();

    final latestByEntity = <String, int>{};
    for (final row in rows.where((r) => r.op == 'upsert')) {
      latestByEntity['${row.entityType}:${row.entityId}'] = row.id;
    }

    var removed = 0;
    for (final row in rows.where((r) => r.op == 'upsert')) {
      if (latestByEntity['${row.entityType}:${row.entityId}'] != row.id) {
        await succeed(row.id);
        removed++;
      }
    }
    return removed;
  }

  /// Truncated so a stack trace or an HTML error page cannot bloat the row.
  static String _describe(Object error) {
    final text = error.toString();
    return text.length <= 500 ? text : '${text.substring(0, 500)}…';
  }
}
