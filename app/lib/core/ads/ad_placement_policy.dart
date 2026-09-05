/// Where the user currently is, as far as ad eligibility is concerned.
enum AppSurface {
  eventList,
  eventDetail,

  /// Creating or editing an event, including the save that ends it.
  ///
  /// No ad may appear in, interrupt, or follow this flow. This is the top-cited
  /// complaint against every Android competitor in the category and is a
  /// release-blocking bug, not a tuning parameter (technical-design.md §13.2).
  eventEditor,

  settings,
  paywall,
  onboarding,
}

/// Session facts the policy needs. Passed in rather than read, so every rule
/// below is testable without a running app.
final class AdSessionState {
  const AdSessionState({
    required this.hasPremium,
    required this.surface,
    required this.sessionsToday,
    required this.interstitialsThisSession,
    required this.consentResolved,
    required this.justLeftEditor,
  });

  final bool hasPremium;
  final AppSurface surface;

  /// Including the current one, so the first session of the day is 1.
  final int sessionsToday;
  final int interstitialsThisSession;

  /// UMP consent has been gathered (or established as unnecessary).
  final bool consentResolved;

  /// The user reached the current surface by saving or cancelling an edit.
  /// Suppresses the interstitial that would otherwise "follow" the flow.
  final bool justLeftEditor;
}

/// The rules from §13.2, in one place, as pure predicates.
final class AdPlacementPolicy {
  const AdPlacementPolicy();

  /// Rows between native inline ads in the event list.
  static const int nativeAdEveryRows = 6;

  /// Never in the first screenful.
  static const int firstScreenfulRows = 6;

  static const int maxInterstitialsPerSession = 1;

  /// The ad SDK is not initialised at all for entitled users — no
  /// initialisation, no requests, no data collection (§13.2).
  bool shouldInitialiseSdk(AdSessionState state) =>
      !state.hasPremium && state.consentResolved;

  bool allowsAnyAd(AdSessionState state) {
    if (state.hasPremium) return false;
    if (!state.consentResolved) return false;
    if (state.surface == AppSurface.eventEditor) return false;
    if (state.surface == AppSurface.paywall) return false;
    if (state.surface == AppSurface.onboarding) return false;
    return true;
  }

  /// Native inline ads in the list: every ~6 rows, never in the first
  /// screenful.
  bool allowsNativeAdAtRow(int rowIndex, AdSessionState state) {
    if (!allowsAnyAd(state)) return false;
    if (state.surface != AppSurface.eventList) return false;
    if (rowIndex < firstScreenfulRows) return false;
    return (rowIndex - firstScreenfulRows) % nativeAdEveryRows == 0;
  }

  /// Interstitial: at most one per session, on return to the list, never after
  /// the first session of the day, and never following the editor.
  bool allowsInterstitial(AdSessionState state) {
    if (!allowsAnyAd(state)) return false;
    if (state.surface != AppSurface.eventList) return false;
    if (state.justLeftEditor) return false;
    if (state.sessionsToday <= 1) return false;
    return state.interstitialsThisSession < maxInterstitialsPerSession;
  }

  /// Rewarded video is user-initiated only, so the policy answers whether we
  /// may *offer* it — never whether to show it unprompted.
  bool allowsRewardedOffer(AdSessionState state) =>
      allowsAnyAd(state) && state.surface != AppSurface.eventList;
}
