import 'package:shared_preferences/shared_preferences.dart';

/// The per-device delta-pull cursor: the highest `updated_at` we have observed
/// (technical-design.md §6.3).
///
/// Stored per device rather than per user, because two devices on the same
/// account converge independently.
abstract interface class SyncCursorStore {
  Future<DateTime?> read(String entityType);
  Future<void> write(String entityType, DateTime cursor);
  Future<void> clear();
}

final class PreferencesSyncCursorStore implements SyncCursorStore {
  const PreferencesSyncCursorStore();

  static const String _prefix = 'sync_cursor_';

  @override
  Future<DateTime?> read(String entityType) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('$_prefix$entityType');
    return raw == null ? null : DateTime.tryParse(raw)?.toUtc();
  }

  @override
  Future<void> write(String entityType, DateTime cursor) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      '$_prefix$entityType',
      cursor.toUtc().toIso8601String(),
    );
  }

  @override
  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    for (final key in prefs.getKeys().where((k) => k.startsWith(_prefix))) {
      await prefs.remove(key);
    }
  }
}

/// In-memory cursor store for tests.
final class MemorySyncCursorStore implements SyncCursorStore {
  final Map<String, DateTime> _cursors = {};

  @override
  Future<DateTime?> read(String entityType) async => _cursors[entityType];

  @override
  Future<void> write(String entityType, DateTime cursor) async =>
      _cursors[entityType] = cursor.toUtc();

  @override
  Future<void> clear() async => _cursors.clear();
}
