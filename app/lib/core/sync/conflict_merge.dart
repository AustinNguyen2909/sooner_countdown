import '../../features/events/domain/event.dart';
import 'field_versions.dart';

/// The scalar fields that merge independently (technical-design.md §6.4).
///
/// Names are wire column names, matching both `Event.toJson()` and the Postgres
/// schema, so a field cannot be renamed on one side without the other noticing.
const Set<String> mergeableEventFields = {
  'title',
  'emoji',
  'colour',
  'notes',
  'display_format',
  'working_days_only',
  'workweek',
  'reminders',
  'is_pinned',
};

/// Field groups that merge as a unit, all-or-nothing from one side.
///
/// Merging their members independently can synthesise a value that neither
/// device ever held (backend-design.md §7.3):
///
/// - **`time_shape`** — `kind`, `local_date`, `instant_utc` and `time_zone` are
///   coupled by the `events_time_shape` constraint. Taking `kind` from one side
///   and `local_date` from the other produces a row Postgres refuses outright,
///   so the sync would fail forever rather than converge.
/// - **`recurrence`** — a `yearly` frequency carrying a `byWeekday` from a
///   `weekly` rule is not a rule anyone chose.
const Map<String, Set<String>> atomicEventFieldGroups = {
  'time_shape': {'kind', 'local_date', 'instant_utc', 'time_zone'},
  'recurrence': {'recurrence'},
};

/// Every field the merge is responsible for, independent or grouped.
Set<String> get allMergedEventFields => {
  ...mergeableEventFields,
  for (final group in atomicEventFieldGroups.values) ...group,
};

/// The outcome of reconciling a local row with the server's version of it.
final class EventMergeResult {
  const EventMergeResult({
    required this.event,
    required this.versions,
    required this.tookRemoteFields,
  });

  final Event event;
  final FieldVersions versions;

  /// Which fields the server's value won. Empty means the local row was
  /// already current and no write-back is needed.
  final Set<String> tookRemoteFields;

  bool get changed => tookRemoteFields.isNotEmpty;
}

/// Reconciles two versions of the same event.
///
/// Last-write-wins on `updated_at`, at field granularity for scalar fields,
/// with three deliberate exclusions (§6.4, backend-design.md §7.3):
///
/// - **Deletion always wins over edit.** A user who deleted an event on one
///   device does not want it resurrected by a stale edit on another.
/// - **The time shape merges as one field, never four.** See
///   [atomicEventFieldGroups].
/// - **`recurrence` merges whole.** Merging individual recurrence sub-fields
///   can produce a rule that neither device ever specified.
///
/// Ties go to the remote value: the server stamps `updated_at` for any row that
/// reaches it, so an exact tie means both sides are describing the same server
/// write and the server's copy is canonical.
DateTime _newestVersion(
  Set<String> group,
  FieldVersions versions,
  DateTime fallback,
) {
  var newest = versions.versionOf(group.first, fallback);
  for (final field in group.skip(1)) {
    final at = versions.versionOf(field, fallback);
    if (at.isAfter(newest)) newest = at;
  }
  return newest;
}

EventMergeResult mergeEvent({
  required Event local,
  required FieldVersions localVersions,
  required Event remote,
  required FieldVersions remoteVersions,
}) {
  assert(local.id == remote.id, 'merge is per-event; ids must match');

  if (remote.isDeleted) {
    return EventMergeResult(
      event: remote,
      versions: remoteVersions,
      tookRemoteFields: local.isDeleted ? const {} : const {'deleted_at'},
    );
  }
  if (local.isDeleted) {
    // Our tombstone stands. The outbox still carries it to the server.
    return EventMergeResult(
      event: local,
      versions: localVersions,
      tookRemoteFields: const {},
    );
  }

  final localRow = local.toJson();
  final remoteRow = remote.toJson();
  final merged = Map<String, dynamic>.of(localRow);
  final versions = <String, DateTime>{};
  final tookRemote = <String>{};

  for (final field in mergeableEventFields) {
    final localAt = localVersions.versionOf(field, local.updatedAt);
    final remoteAt = remoteVersions.versionOf(field, remote.updatedAt);

    if (!localAt.isAfter(remoteAt)) {
      merged[field] = remoteRow[field];
      versions[field] = remoteAt;
      if (localRow[field]?.toString() != remoteRow[field]?.toString()) {
        tookRemote.add(field);
      }
    } else {
      versions[field] = localAt;
    }
  }

  // Atomic groups: the newest version among the group's members decides for the
  // whole group, and every member is copied from the winning side — including
  // the members that are null there. Mixing them is what produces a row the
  // schema rejects.
  for (final group in atomicEventFieldGroups.values) {
    final localAt = _newestVersion(group, localVersions, local.updatedAt);
    final remoteAt = _newestVersion(group, remoteVersions, remote.updatedAt);
    final takeRemote = !localAt.isAfter(remoteAt);

    for (final field in group) {
      merged[field] = takeRemote ? remoteRow[field] : localRow[field];
      versions[field] = takeRemote ? remoteAt : localAt;
      if (takeRemote &&
          localRow[field]?.toString() != remoteRow[field]?.toString()) {
        tookRemote.add(field);
      }
    }
  }

  // Identity and ownership are never merged — they are assigned once, and the
  // server is authoritative for share membership.
  merged['id'] = remoteRow['id'];
  merged['created_at'] = remoteRow['created_at'];
  merged['owner_id'] = remoteRow['owner_id'];
  merged['share_id'] = remoteRow['share_id'];
  if (remoteRow['share_id']?.toString() != localRow['share_id']?.toString()) {
    tookRemote.add('share_id');
  }

  // Tags travel as their own delta-synced rows (§4.2), so the merge keeps
  // whatever the local join table already holds.
  merged['tag_ids'] = localRow['tag_ids'];

  final updatedAt = local.updatedAt.isAfter(remote.updatedAt)
      ? local.updatedAt
      : remote.updatedAt;
  merged['updated_at'] = updatedAt.toIso8601String();

  return EventMergeResult(
    event: Event.fromJson(merged),
    versions: FieldVersions(versions),
    tookRemoteFields: tookRemote,
  );
}
