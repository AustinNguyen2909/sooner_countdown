import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'database.g.dart';

/// The local event store. This table — not Supabase — is the source of truth
/// for the user's own device (technical-design.md §2).
///
/// The countdown value is never a column. It is derived on read; storing it
/// guarantees staleness at midnight (§5.1).
@DataClassName('EventRow')
class Events extends Table {
  TextColumn get id => text()();
  TextColumn get title => text().withLength(min: 1, max: 120)();
  TextColumn get emoji => text().nullable()();
  IntColumn get colour => integer()();
  TextColumn get kind => text()();

  /// Floating date for all-day events — stored as `yyyy-MM-dd`, deliberately
  /// not as a timestamp (§4.3).
  TextColumn get localDate => text().nullable()();
  DateTimeColumn get instantUtc => dateTime().nullable()();
  TextColumn get timeZone => text().nullable()();
  TextColumn get recurrence => text().nullable()();
  TextColumn get notes => text().nullable()();
  TextColumn get displayFormat => text().withDefault(const Constant('auto'))();
  BoolColumn get workingDaysOnly =>
      boolean().withDefault(const Constant(false))();
  IntColumn get workweek => integer().withDefault(const Constant(31))();
  TextColumn get reminders => text().withDefault(const Constant('[]'))();
  BoolColumn get isPinned => boolean().withDefault(const Constant(false))();

  /// Materialised sort key, recomputed on write and at each local midnight
  /// rollover (§5.1, §7.5). Null for past one-off events.
  DateTimeColumn get nextOccurrenceUtc => dateTime().nullable()();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  TextColumn get ownerId => text().nullable()();
  TextColumn get shareId => text().nullable()();

  /// Per-field `updated_at` map backing field-level conflict merge (§6.4).
  TextColumn get fieldVersions => text().withDefault(const Constant('{}'))();

  TextColumn get sourceCalendarId => text().nullable()();
  TextColumn get sourceEventId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('TagRow')
class Tags extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().withLength(min: 1, max: 40)();
  IntColumn get colour => integer()();
  TextColumn get ownerId => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('EventTagRow')
class EventTags extends Table {
  TextColumn get eventId => text().references(Events, #id)();
  TextColumn get tagId => text().references(Tags, #id)();

  @override
  Set<Column> get primaryKey => {eventId, tagId};
}

/// Local queue of mutations pending upload (§6.2).
///
/// Failed operations back off exponentially and are retried indefinitely; they
/// are never silently dropped.
@DataClassName('SyncOutboxRow')
class SyncOutbox extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get entityType => text()();
  TextColumn get entityId => text()();
  TextColumn get op => text()();
  TextColumn get payload => text()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  DateTimeColumn get nextAttemptAt => dateTime().nullable()();
  TextColumn get lastError => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
}

@DriftDatabase(tables: [Events, Tags, EventTags, SyncOutbox])
class SoonerDatabase extends _$SoonerDatabase {
  SoonerDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'sooner'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      // The list screen is the hot path and must render 200+ events at
      // 60fps (§5.1).
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_events_next_occurrence '
        'ON events (deleted_at, next_occurrence_utc)',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_event_tags_covering '
        'ON event_tags (tag_id, event_id)',
      );
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
