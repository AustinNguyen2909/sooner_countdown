import 'dart:async';
import 'dart:convert';

import '../../features/events/data/event_local_service.dart';
import '../../features/events/data/event_remote_service.dart';
import '../../features/events/data/event_repository.dart';
import '../../features/events/domain/event.dart';
import '../result/result.dart';
import '../time/clock.dart';
import 'conflict_merge.dart';
import 'field_versions.dart';
import 'outbox_service.dart';
import 'sync_cursor_store.dart';
import 'sync_status.dart';

/// What the engine needs to know about the session and entitlement, without
/// depending on Supabase or RevenueCat directly.
typedef SyncGate = ({String? userId, bool hasPremium, bool online});

/// Orchestrates the two halves of sync: drain the outbox, then pull the delta
/// (technical-design.md §6).
///
/// Nothing here is on the critical path for reading or writing an event. The
/// local database is the source of truth; this engine only makes two devices
/// agree eventually (§2.2).
final class SyncEngine {
  SyncEngine({
    required OutboxService outbox,
    required EventRemoteService remote,
    required EventLocalService local,
    required EventRepository repository,
    required SyncCursorStore cursors,
    required Clock clock,
    required SyncGate Function() gate,
  }) : _outbox = outbox,
       _remote = remote,
       _local = local,
       _repository = repository,
       _cursors = cursors,
       _clock = clock,
       _gate = gate;

  final OutboxService _outbox;
  final EventRemoteService _remote;
  final EventLocalService _local;
  final EventRepository _repository;
  final SyncCursorStore _cursors;
  final Clock _clock;
  final SyncGate Function() _gate;

  static const String _entityType = 'event';

  final _statusController = StreamController<SyncStatus>.broadcast();
  SyncStatus _status = const SyncStatus();
  bool _running = false;

  Stream<SyncStatus> get status => _statusController.stream;
  SyncStatus get currentStatus => _status;

  /// Runs one full cycle. Safe to call on every app foreground, after a
  /// push-triggered wake, and from a background refresh task.
  ///
  /// The foreground call is the correctness guarantee — Realtime and silent
  /// push only accelerate convergence (§12.4).
  Future<void> syncNow() async {
    if (_running) return;

    final gate = _gate();
    if (!gate.hasPremium || gate.userId == null) {
      // Free users run purely local; there is nothing to reconcile (§6.1).
      _emit(_status.copyWith(phase: SyncPhase.disabled, clearError: true));
      return;
    }
    if (!gate.online) {
      _emit(_status.copyWith(phase: SyncPhase.idle));
      return;
    }

    _running = true;
    _emit(_status.copyWith(phase: SyncPhase.syncing));

    try {
      await _outbox.collapseSupersededUpserts();
      final pushed = await _drainOutbox(gate.userId!);
      final pulled = await _pullDelta(gate.userId!);

      final depth = await _outbox.depth();
      final failed = !pushed || !pulled;
      final failures = failed ? _status.consecutiveFailures + 1 : 0;

      _emit(
        _status.copyWith(
          phase: failures >= SyncStatus.failureThreshold
              ? SyncPhase.failing
              : SyncPhase.idle,
          pendingOperations: depth,
          consecutiveFailures: failures,
          lastSyncAt: failed ? null : _clock.nowUtc(),
          clearError: !failed,
        ),
      );

      if (!failed) {
        // A pull may have changed dates the widgets and reminders depend on.
        await _repository.rewriteWidgetPayload();
      }
    } finally {
      _running = false;
    }
  }

  /// Uploads pending mutations. Returns false if any operation failed, so the
  /// caller can count the cycle as unsuccessful without losing the queue.
  Future<bool> _drainOutbox(String userId) async {
    final now = _clock.nowUtc();
    final operations = await _outbox.due(now);
    var allSucceeded = true;

    for (final operation in operations) {
      if (operation.entityType != _entityType) continue;

      final result = await _apply(operation, userId);
      switch (result) {
        case Ok<void>():
          await _outbox.succeed(operation.id);
        case Err<void>(:final error):
          await _outbox.fail(operation.id, error, now);
          _emit(_status.copyWith(lastError: error.toString()));
          allSucceeded = false;
      }
    }
    return allSucceeded;
  }

  Future<Result<void>> _apply(OutboxOperation operation, String userId) async {
    final payload = jsonDecode(operation.payload) as Map<String, dynamic>;

    if (operation.op == 'delete') {
      final deletedAt =
          DateTime.tryParse('${payload['deleted_at']}')?.toUtc() ??
          _clock.nowUtc();
      return _remote.softDelete(operation.entityId, deletedAt);
    }

    // Re-read from the local store rather than trusting the queued snapshot:
    // the row may have been edited again since, and the newest local state is
    // what we want on the server.
    final event = await _local.findById(operation.entityId);
    if (event == null) return const Result.ok(null);

    final versions = await _local.fieldVersionsOf(event.id);
    return _remote.upsert(event, ownerId: userId, versions: versions);
  }

  /// Pulls everything changed since our cursor and merges it in, paging until
  /// the server has nothing more (§6.3).
  Future<bool> _pullDelta(String userId) async {
    var cursor = await _cursors.read(_entityType);

    for (var page = 0; page < 50; page++) {
      final result = await _remote.pullSince(cursor, ownerId: userId);

      switch (result) {
        case Err<EventDelta>(:final error):
          _emit(_status.copyWith(lastError: error.toString()));
          return false;

        case Ok<EventDelta>(:final value):
          for (final remote in value.events) {
            await _reconcile(
              remote,
              value.fieldVersions[remote.id] ?? FieldVersions.empty,
            );
          }

          if (value.cursor != null) {
            cursor = value.cursor;
            await _cursors.write(_entityType, value.cursor!);
          }
          if (!value.hasMore) return true;
      }
    }
    return true;
  }

  Future<void> _reconcile(Event remote, FieldVersions remoteVersions) async {
    final local = await _local.findById(remote.id);

    if (local == null) {
      // Never seen it. A tombstone for a row we do not have is a no-op.
      if (remote.isDeleted) return;
      await _local.applyRemote(
        remote,
        nextOccurrenceUtc: _repository.nextOccurrenceUtc(remote),
        versions: remoteVersions,
      );
      return;
    }

    final merged = mergeEvent(
      local: local,
      localVersions: await _local.fieldVersionsOf(local.id),
      remote: remote,
      remoteVersions: remoteVersions,
    );

    if (!merged.changed) return;

    await _local.applyRemote(
      merged.event,
      nextOccurrenceUtc: _repository.nextOccurrenceUtc(merged.event),
      versions: merged.versions,
    );
  }

  void _emit(SyncStatus status) {
    _status = status;
    if (!_statusController.isClosed) _statusController.add(status);
  }

  Future<void> dispose() => _statusController.close();
}
