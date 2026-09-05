import 'dart:convert';

/// Per-field `updated_at` timestamps, backing field-level conflict merge.
///
/// Whole-row last-write-wins would let a title edit on the phone silently
/// discard a colour change on the tablet. Field-level merge avoids the most
/// common and most annoying class of loss (technical-design.md §6.4).
///
/// Keys are the wire column names, so this map is directly comparable with the
/// `field_versions` jsonb column.
extension type const FieldVersions(Map<String, DateTime> _versions) {
  static const FieldVersions empty = FieldVersions(<String, DateTime>{});

  factory FieldVersions.fromJson(Map<String, dynamic> json) => FieldVersions({
    for (final entry in json.entries)
      if (DateTime.tryParse('${entry.value}') case final DateTime parsed)
        entry.key: parsed.toUtc(),
  });

  factory FieldVersions.decode(String? source) {
    if (source == null || source.isEmpty) return FieldVersions.empty;
    final decoded = jsonDecode(source);
    return decoded is Map<String, dynamic>
        ? FieldVersions.fromJson(decoded)
        : FieldVersions.empty;
  }

  /// Stamps every field in [fields] with [at]. Used when a local mutation is
  /// written, since the client cannot know which individual fields the user
  /// touched without diffing.
  FieldVersions stampAll(Iterable<String> fields, DateTime at) => FieldVersions(
    {..._versions, for (final field in fields) field: at.toUtc()},
  );

  /// The version of [field], falling back to [ifAbsent] for a row written
  /// before field versions existed.
  DateTime versionOf(String field, DateTime ifAbsent) =>
      _versions[field] ?? ifAbsent;

  Map<String, dynamic> toJson() => {
    for (final entry in _versions.entries)
      entry.key: entry.value.toIso8601String(),
  };

  String encode() => jsonEncode(toJson());
}
