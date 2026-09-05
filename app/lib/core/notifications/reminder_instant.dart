import '../../features/events/domain/event.dart';

/// One reminder that wants to fire at one moment.
///
/// Every event expands to one of these per reminder offset per upcoming
/// occurrence, which is how a modest number of events becomes far more pending
/// notifications than iOS will accept (technical-design.md §8.3).
final class ReminderInstant implements Comparable<ReminderInstant> {
  const ReminderInstant({
    required this.eventId,
    required this.eventTitle,
    required this.kind,
    required this.instantUtc,
    required this.occurrence,
  });

  final String eventId;
  final String eventTitle;
  final ReminderKind kind;
  final DateTime instantUtc;

  /// Which occurrence of a recurring event this belongs to, counting from the
  /// next one. Zero for a one-off.
  final int occurrence;

  /// A stable, platform-safe notification id.
  ///
  /// Must be deterministic: rescheduling the window has to overwrite the same
  /// pending notification rather than add a duplicate. Masked to 31 bits
  /// because Android notification ids are signed 32-bit ints.
  int get notificationId {
    final seed = '$eventId|${kind.name}|$occurrence';
    var hash = 0x811c9dc5;
    for (final unit in seed.codeUnits) {
      hash = (hash ^ unit) * 0x01000193;
      hash &= 0x7fffffff;
    }
    return hash;
  }

  @override
  int compareTo(ReminderInstant other) =>
      instantUtc.compareTo(other.instantUtc);

  @override
  bool operator ==(Object other) =>
      other is ReminderInstant &&
      other.eventId == eventId &&
      other.kind == kind &&
      other.occurrence == occurrence &&
      other.instantUtc == instantUtc;

  @override
  int get hashCode => Object.hash(eventId, kind, occurrence, instantUtc);

  @override
  String toString() =>
      'ReminderInstant($eventTitle, ${kind.name}, $instantUtc)';
}
