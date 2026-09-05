import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../result/result.dart';
import 'ad_placement_policy.dart';
import 'consent_service.dart';

/// Owns the ad SDK lifecycle and every decision about whether an ad may load.
///
/// The SDK is not initialised at all for entitled users — no initialisation, no
/// requests, no data collection (technical-design.md §13.2). "Initialised but
/// never asked for an ad" is not the same thing and is not what we ship.
final class AdsService {
  AdsService({
    required ConsentService consent,
    AdPlacementPolicy policy = const AdPlacementPolicy(),
  }) : _consent = consent,
       _policy = policy;

  final ConsentService _consent;
  final AdPlacementPolicy _policy;

  bool _initialised = false;
  bool get isInitialised => _initialised;

  AdPlacementPolicy get policy => _policy;

  /// Call once per session, after entitlement is known.
  ///
  /// Returns without touching the SDK for premium users, and without touching
  /// it before consent has resolved.
  Future<Result<bool>> initialiseIfPermitted({required bool hasPremium}) async {
    if (hasPremium) return const Result.ok(false);
    if (_initialised) return const Result.ok(true);

    final consent = await _consent.gather();
    if (consent case Err<bool>(:final error, :final stackTrace)) {
      return Result.err(error, stackTrace);
    }
    if (!_consent.isResolved) return const Result.ok(false);

    try {
      await MobileAds.instance.initialize();
      _initialised = true;
      return const Result.ok(true);
    } catch (error, stackTrace) {
      return Result.err(error, stackTrace);
    }
  }

  /// Tears the SDK down when a user upgrades mid-session, so a paying user
  /// stops seeing requests immediately rather than at next launch.
  void disableForPremium() => _initialised = false;

  bool allowsNativeAdAtRow(int rowIndex, AdSessionState state) =>
      _initialised && _policy.allowsNativeAdAtRow(rowIndex, state);

  bool allowsInterstitial(AdSessionState state) =>
      _initialised && _policy.allowsInterstitial(state);

  bool allowsRewardedOffer(AdSessionState state) =>
      _initialised && _policy.allowsRewardedOffer(state);
}
