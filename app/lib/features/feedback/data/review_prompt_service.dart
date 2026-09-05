import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/time/clock.dart';

/// The smart review prompt (technical-design.md §14.4).
///
/// Asks in-app first. Positive responses route to the store review sheet;
/// negative responses route to the feedback form instead, which is the whole
/// point — we would rather have a debuggable ticket than a one-star review.
final class ReviewPromptService {
  ReviewPromptService({required Clock clock, InAppReview? review})
    : _clock = clock,
      _review = review ?? InAppReview.instance;

  final Clock _clock;
  final InAppReview _review;

  static const String _lastAskedKey = 'review_prompt_last_asked';
  static const String _sessionCountKey = 'review_prompt_sessions';

  /// Gated on ≥ 3 sessions and ≥ 1 event created, at most once per 120 days.
  static const int minSessions = 3;
  static const int minEvents = 1;
  static const Duration minInterval = Duration(days: 120);

  Future<void> recordSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(
      _sessionCountKey,
      (prefs.getInt(_sessionCountKey) ?? 0) + 1,
    );
  }

  Future<bool> shouldAsk({required int eventCount}) async {
    final prefs = await SharedPreferences.getInstance();

    if ((prefs.getInt(_sessionCountKey) ?? 0) < minSessions) return false;
    if (eventCount < minEvents) return false;

    final lastRaw = prefs.getString(_lastAskedKey);
    if (lastRaw != null) {
      final last = DateTime.tryParse(lastRaw);
      if (last != null && _clock.nowUtc().difference(last) < minInterval) {
        return false;
      }
    }

    return _review.isAvailable();
  }

  /// Called once the user has answered the in-app question positively.
  Future<void> requestStoreReview() async {
    await _markAsked();
    if (await _review.isAvailable()) await _review.requestReview();
  }

  /// Called when the user answered negatively. Records the ask so we do not
  /// pester them again for 120 days, and lets the caller route to feedback.
  Future<void> declineToFeedback() => _markAsked();

  Future<void> _markAsked() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastAskedKey, _clock.nowUtc().toIso8601String());
  }
}
