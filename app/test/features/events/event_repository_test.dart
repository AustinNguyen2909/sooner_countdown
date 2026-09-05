import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sooner/core/bridge/widget_bridge.dart';
import 'package:sooner/core/bridge/widget_payload.dart';
import 'package:sooner/core/data/database.dart';
import 'package:sooner/core/result/result.dart';
import 'package:sooner/core/time/recurrence.dart';
import 'package:sooner/features/events/data/event_local_service.dart';
import 'package:sooner/features/events/data/event_repository.dart';
import 'package:sooner/features/events/domain/event.dart';

import '../../core/time/clock_fixture.dart';

/// Captures what the repository asked the native side to render.
final class RecordingWidgetBridge implements WidgetBridge {
  final List<WidgetPayload> written = [];

  @override
  Future<Result<void>> write(WidgetPayload payload) async {
    written.add(payload);
    return const Result.ok(null);
  }

  @override
  Future<void> reloadAll() async {}
}

void main() {
  setUpAll(initTestTimeZones);

  late SoonerDatabase db;
  late RecordingWidgetBridge bridge;
  late EventRepository repository;

  setUp(() {
    db = SoonerDatabase(NativeDatabase.memory());
    bridge = RecordingWidgetBridge();
    repository = EventRepository(
      local: EventLocalService(db),
      clock: clockAt('Asia/Ho_Chi_Minh', DateTime(2026, 3, 1, 9)),
      widgetBridge: bridge,
      sideEffectDebounce: const Duration(milliseconds: 1),
    );
  });

  tearDown(() async {
    repository.dispose();
    await db.close();
  });

  group('write path', () {
    test('a saved event comes back out of the local store', () async {
      final event = repository.draft(
        title: 'Vacation',
        kind: EventKind.allDay,
        localDate: DateTime(2026, 7, 19),
      );

      await repository.save(event);

      final stored = await repository.watchActive().first;
      expect(stored, hasLength(1));
      expect(stored.single.title, 'Vacation');
      expect(stored.single.localDate, DateTime(2026, 7, 19));
    });

    test('deleting leaves a tombstone rather than dropping the row', () async {
      final event = repository.draft(
        title: 'Dentist',
        kind: EventKind.allDay,
        localDate: DateTime(2026, 4, 2),
      );
      await repository.save(event);
      await repository.delete(event.id);

      expect(await repository.watchActive().first, isEmpty);

      final row = await (db.select(
        db.events,
      )..where((e) => e.id.equals(event.id))).getSingleOrNull();
      expect(
        row,
        isNotNull,
        reason: 'the tombstone is what propagates the delete',
      );
      expect(row!.deletedAt, isNotNull);
    });

    test('sync operations are enqueued only when sync is enabled', () async {
      final free = repository.draft(
        title: 'Free tier',
        kind: EventKind.allDay,
        localDate: DateTime(2026, 5, 1),
      );
      await repository.save(free);
      expect(await db.select(db.syncOutbox).get(), isEmpty);

      final premium = repository.draft(
        title: 'Premium',
        kind: EventKind.allDay,
        localDate: DateTime(2026, 5, 2),
      );
      await repository.save(premium, syncEnabled: true);
      expect(await db.select(db.syncOutbox).get(), hasLength(1));
    });

    test('ids are UUID v7, which keeps index locality on sync', () async {
      final id = repository.draft(title: 'A', kind: EventKind.allDay).id;

      // The version nibble is the first character of the third group.
      expect(id.split('-')[2][0], '7');
    });
  });

  group('next occurrence', () {
    test('a recurring event points at its next occurrence, not its seed', () {
      final event = repository
          .draft(
            title: 'Birthday',
            kind: EventKind.allDay,
            localDate: DateTime(1994, 6, 12),
          )
          .copyWith(recurrence: const Recurrence(freq: RecurrenceFreq.yearly));

      final next = repository.nextOccurrenceUtc(event);

      expect(next, isNotNull);
      expect(next!.isAfter(DateTime.utc(2026, 3, 1)), isTrue);
    });
  });

  group('widget payload', () {
    test('carries absolute targets and never a precomputed count', () {
      final event = repository.draft(
        title: 'Vacation',
        kind: EventKind.allDay,
        localDate: DateTime(2026, 7, 19),
      );

      final payload = repository.buildWidgetPayload([event]);
      final json = payload.toJson();

      expect(payload.events.single.targetLocalDate, '2026-07-19');
      expect(
        json.toString(),
        isNot(contains('days_left')),
        reason:
            'a cached count would freeze on the widget until the app next ran',
      );
    });

    test('is capped so App Group storage is not used as a database', () {
      final events = [
        for (var i = 0; i < 40; i++)
          repository.draft(
            title: 'Event $i',
            kind: EventKind.allDay,
            localDate: DateTime(2026, 7, 19),
          ),
      ];

      expect(
        repository.buildWidgetPayload(events).events,
        hasLength(WidgetPayload.maxEvents),
      );
    });

    test('shared events cannot crowd out the user own events', () {
      final own = [
        for (var i = 0; i < 30; i++)
          repository.draft(
            title: 'Mine $i',
            kind: EventKind.allDay,
            localDate: DateTime(2026, 7, 19),
          ),
      ];
      final shared = [
        for (var i = 0; i < 30; i++)
          repository
              .draft(
                title: 'Theirs $i',
                kind: EventKind.allDay,
                localDate: DateTime(2026, 7, 19),
              )
              .copyWith(shareId: 'share-$i'),
      ];

      final payload = repository.buildWidgetPayload([...own, ...shared]);
      final sharedInPayload = payload.events.where((e) => e.shared).length;

      expect(sharedInPayload, lessThanOrEqualTo(WidgetPayload.maxSharedEvents));
    });

    test('is rewritten after a mutation, debounced', () async {
      final event = repository.draft(
        title: 'Vacation',
        kind: EventKind.allDay,
        localDate: DateTime(2026, 7, 19),
      );

      await repository.save(event);
      await repository.save(event.copyWith(title: 'Vacation!'));
      await Future<void>.delayed(const Duration(milliseconds: 40));

      expect(bridge.written, hasLength(1), reason: 'two edits, one rewrite');
      expect(bridge.written.single.v, WidgetPayload.currentVersion);
    });
  });

  group('json round trip', () {
    test('the payload survives the contract with native code', () {
      final event = repository.draft(
        title: 'Flight',
        kind: EventKind.timed,
        instantUtc: DateTime.utc(2026, 7, 3, 7, 35),
      );

      final payload = repository.buildWidgetPayload([event]);
      expect(WidgetPayload.fromJson(payload.toJson()), payload);
    });
  });
}
