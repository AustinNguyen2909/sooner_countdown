import 'package:flutter_test/flutter_test.dart';
import 'package:sooner/core/sync/conflict_merge.dart';
import 'package:sooner/core/sync/field_versions.dart';
import 'package:sooner/core/time/recurrence.dart';
import 'package:sooner/features/events/domain/event.dart';

void main() {
  final earlier = DateTime.utc(2026, 3, 1, 10);
  final later = DateTime.utc(2026, 3, 1, 12);

  Event event({
    String title = 'Trip',
    int colour = 0xFF111111,
    Recurrence? recurrence,
    DateTime? deletedAt,
    DateTime? updatedAt,
    String? shareId,
  }) => Event(
    id: 'e1',
    title: title,
    kind: EventKind.allDay,
    localDate: DateTime(2026, 7, 19),
    colour: colour,
    recurrence: recurrence,
    deletedAt: deletedAt,
    shareId: shareId,
    createdAt: earlier,
    updatedAt: updatedAt ?? earlier,
  );

  Event timedEvent({String title = 'Trip', DateTime? updatedAt}) => Event(
    id: 'e1',
    title: title,
    kind: EventKind.timed,
    instantUtc: DateTime.utc(2026, 7, 19, 14, 35),
    timeZone: 'Asia/Ho_Chi_Minh',
    colour: 0xFF111111,
    createdAt: earlier,
    updatedAt: updatedAt ?? earlier,
  );

  group('the time shape merges as one field, never four', () {
    test('an all-day/timed conversion is not mixed with a date edit', () {
      // The bug this guards: device A converts to timed (bumping kind,
      // instant_utc, time_zone) while device B edits local_date believing the
      // event is still all-day. Merging the four columns independently takes
      // kind + instant_utc from A and local_date from B, which violates the
      // events_time_shape constraint — so the row cannot be stored at all and
      // the sync fails forever instead of converging.
      // backend-design.md §7.3.
      // Note the updatedAt values matter as much as the versions: a group
      // member with no recorded version falls back to its row's updated_at, so
      // giving both rows the same updated_at would tie the group and hand it to
      // remote by the tie rule.
      final local = event(updatedAt: later); // all-day, date edited
      final remote = timedEvent(updatedAt: earlier); // converted to timed

      final merged = mergeEvent(
        local: local,
        localVersions: FieldVersions({'local_date': later}),
        remote: remote,
        remoteVersions: FieldVersions({
          'kind': earlier,
          'instant_utc': earlier,
          'time_zone': earlier,
        }),
      );

      // Local won the group, so every member comes from local — including the
      // instant and zone being null.
      expect(merged.event.kind, EventKind.allDay);
      expect(merged.event.localDate, isNotNull);
      expect(merged.event.instantUtc, isNull);
      expect(merged.event.timeZone, isNull);
    });

    test('the newest version in the group decides for the whole group', () {
      // Mirror image: the conversion is newer, so it takes the group whole and
      // local_date must be dropped even though its own version is later than
      // the individual kind version.
      final merged = mergeEvent(
        local: event(updatedAt: earlier),
        localVersions: FieldVersions({'local_date': earlier}),
        remote: timedEvent(updatedAt: later),
        remoteVersions: FieldVersions({
          'kind': later,
          'instant_utc': later,
          'time_zone': later,
        }),
      );

      expect(merged.event.kind, EventKind.timed);
      expect(merged.event.instantUtc, DateTime.utc(2026, 7, 19, 14, 35));
      expect(merged.event.timeZone, 'Asia/Ho_Chi_Minh');
      expect(merged.event.localDate, isNull);
      expect(merged.tookRemoteFields, containsAll(['kind', 'instant_utc']));
    });

    test('exactly one time representation is populated, whichever side wins', () {
      // The invariant itself, asserted independently of which side won: the
      // local Drift schema does not carry the check constraint, so this test is
      // the only thing standing between a mixed row and a permanently failing
      // outbox.
      for (final localNewer in [true, false]) {
        final stamp = localNewer ? later : earlier;
        final other = localNewer ? earlier : later;

        final merged = mergeEvent(
          local: event(updatedAt: stamp),
          localVersions: FieldVersions({'local_date': stamp}),
          remote: timedEvent(updatedAt: other),
          remoteVersions: FieldVersions({'kind': other}),
        );

        final isAllDay = merged.event.kind == EventKind.allDay;
        expect(
          isAllDay,
          merged.event.localDate != null,
          reason: 'allDay must carry a local date and nothing else',
        );
        expect(
          isAllDay,
          merged.event.instantUtc == null,
          reason: 'allDay must not carry an instant',
        );
        expect(
          isAllDay,
          merged.event.timeZone == null,
          reason: 'allDay must not carry a zone',
        );
      }
    });
  });

  group('field-level merge', () {
    test('a title edit on one device does not discard a colour edit on the other', () {
      // This is the whole reason field-level merge exists: whole-row LWW would
      // silently throw one of these away (§6.4).
      final local = event(title: 'Tokyo', colour: 0xFF111111, updatedAt: later);
      final remote = event(title: 'Trip', colour: 0xFF222222, updatedAt: later);

      final merged = mergeEvent(
        local: local,
        localVersions: FieldVersions({'title': later, 'colour': earlier}),
        remote: remote,
        remoteVersions: FieldVersions({'title': earlier, 'colour': later}),
      );

      expect(merged.event.title, 'Tokyo', reason: 'local title was newer');
      expect(
        merged.event.colour,
        0xFF222222,
        reason: 'remote colour was newer',
      );
    });

    test('the newer side wins per field', () {
      final merged = mergeEvent(
        local: event(title: 'Local'),
        localVersions: FieldVersions({'title': earlier}),
        remote: event(title: 'Remote'),
        remoteVersions: FieldVersions({'title': later}),
      );

      expect(merged.event.title, 'Remote');
      expect(merged.tookRemoteFields, contains('title'));
    });

    test(
      'a tie goes to the server, which stamps updated_at authoritatively',
      () {
        final merged = mergeEvent(
          local: event(title: 'Local'),
          localVersions: FieldVersions({'title': later}),
          remote: event(title: 'Remote'),
          remoteVersions: FieldVersions({'title': later}),
        );

        expect(merged.event.title, 'Remote');
      },
    );

    test('an unchanged row reports no change, so nothing is written back', () {
      final merged = mergeEvent(
        local: event(),
        localVersions: FieldVersions({'title': earlier}),
        remote: event(),
        remoteVersions: FieldVersions({'title': earlier}),
      );

      expect(merged.changed, isFalse);
    });

    test('a row with no field versions falls back to its updated_at', () {
      final merged = mergeEvent(
        local: event(title: 'Local', updatedAt: later),
        localVersions: FieldVersions.empty,
        remote: event(title: 'Remote', updatedAt: earlier),
        remoteVersions: FieldVersions.empty,
      );

      expect(merged.event.title, 'Local');
    });
  });

  group('deletion always wins over edit', () {
    test('a remote tombstone beats a newer local edit', () {
      final merged = mergeEvent(
        local: event(title: 'Edited locally', updatedAt: later),
        localVersions: FieldVersions({'title': later}),
        remote: event(deletedAt: earlier, updatedAt: earlier),
        remoteVersions: FieldVersions.empty,
      );

      expect(merged.event.isDeleted, isTrue);
      expect(merged.changed, isTrue);
    });

    test('a local tombstone is not resurrected by a newer remote edit', () {
      final merged = mergeEvent(
        local: event(deletedAt: earlier, updatedAt: earlier),
        localVersions: FieldVersions.empty,
        remote: event(title: 'Edited remotely', updatedAt: later),
        remoteVersions: FieldVersions({'title': later}),
      );

      expect(merged.event.isDeleted, isTrue);
      expect(merged.event.title, isNot('Edited remotely'));
    });
  });

  group('recurrence merges whole', () {
    test('the rule is taken from one side entirely, never field by field', () {
      // Merging sub-fields could produce a rule neither device specified (§6.4).
      const localRule = Recurrence(freq: RecurrenceFreq.monthly, byMonthDay: 3);
      const remoteRule = Recurrence(
        freq: RecurrenceFreq.yearly,
        byMonth: 12,
        byMonthDay: 25,
      );

      final merged = mergeEvent(
        local: event(recurrence: localRule),
        localVersions: FieldVersions({'recurrence': earlier}),
        remote: event(recurrence: remoteRule),
        remoteVersions: FieldVersions({'recurrence': later}),
      );

      expect(merged.event.recurrence, remoteRule);
    });
  });

  group('identity and ownership', () {
    test('share membership is taken from the server', () {
      final merged = mergeEvent(
        local: event(),
        localVersions: FieldVersions.empty,
        remote: event(shareId: 'share-1'),
        remoteVersions: FieldVersions.empty,
      );

      expect(merged.event.shareId, 'share-1');
      expect(merged.tookRemoteFields, contains('share_id'));
    });

    test('updated_at ends up as the later of the two', () {
      final merged = mergeEvent(
        local: event(updatedAt: later),
        localVersions: FieldVersions.empty,
        remote: event(updatedAt: earlier),
        remoteVersions: FieldVersions.empty,
      );

      expect(merged.event.updatedAt, later);
    });
  });

  group('field versions round trip', () {
    test('survives the jsonb column', () {
      final versions = FieldVersions({'title': later, 'colour': earlier});
      expect(
        FieldVersions.decode(versions.encode()).versionOf('title', earlier),
        later,
      );
    });

    test('stampAll marks every mergeable field', () {
      final stamped = FieldVersions.empty.stampAll(allMergedEventFields, later);
      for (final field in allMergedEventFields) {
        expect(stamped.versionOf(field, earlier), later);
      }
    });

    test('the merged field set covers every column the editor can change', () {
      // A column that is neither independent nor in an atomic group would
      // silently never merge, so the two sets are asserted together.
      expect(allMergedEventFields, {
        'title',
        'emoji',
        'colour',
        'notes',
        'display_format',
        'working_days_only',
        'workweek',
        'reminders',
        'is_pinned',
        'kind',
        'local_date',
        'instant_utc',
        'time_zone',
        'recurrence',
      });
    });
  });
}
