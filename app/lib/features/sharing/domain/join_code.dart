/// A share's six-character join code (technical-design.md §12.3).
///
/// Drawn from an unambiguous alphabet — no `0`/`O`, no `1`/`I`/`L` — because
/// these codes get read aloud, typed from a screenshot, and transcribed from a
/// group chat.
extension type const JoinCode._(String value) {
  /// 23 letters and 8 digits: ~887 million combinations at six characters.
  ///
  /// This mirrors the `shares.join_code` check constraint exactly
  /// (`^[A-HJKMNP-Z2-9]{6}$`). `L` is excluded along with `I` — both are
  /// misread as `1`, which is the whole reason for the reduced alphabet.
  /// See backend-design.md §10.2.1: this string, the check constraint and the
  /// server's generator disagreed for a while, and 31 symbols is the
  /// resolution.
  ///
  /// Entropy alone is not the defence — the join endpoint is rate-limited to 10
  /// attempts per user per hour, which is what makes enumeration impractical.
  static const String alphabet = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';

  static const int length = 6;

  /// Parses user input, accepting lowercase and surrounding whitespace.
  ///
  /// Returns null rather than throwing: a mistyped code is an expected input,
  /// not an exceptional one.
  static JoinCode? tryParse(String input) {
    final normalised = input.trim().toUpperCase().replaceAll('-', '');
    if (normalised.length != length) return null;
    for (final unit in normalised.split('')) {
      if (!alphabet.contains(unit)) return null;
    }
    return JoinCode._(normalised);
  }

  static bool isValid(String input) => tryParse(input) != null;

  /// Grouped for display: `ABC-123`.
  String get formatted => '${value.substring(0, 3)}-${value.substring(3)}';

  String get raw => value;
}
