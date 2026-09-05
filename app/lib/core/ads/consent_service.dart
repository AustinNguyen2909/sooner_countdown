import 'dart:async';
import 'dart:io';

import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../result/result.dart';

/// Gathers consent in the one order that is policy-compliant
/// (technical-design.md §13.2).
///
/// **UMP first, then ATT, then the SDK.** Initialising before consent resolves
/// is a policy violation, and ATT must follow UMP rather than precede it.
/// Getting this order wrong is not a bug that shows up in testing — it shows up
/// as a store rejection or a compliance notice.
final class ConsentService {
  ConsentService();

  bool _resolved = false;
  bool get isResolved => _resolved;

  /// Runs the full sequence. Returns whether the ad SDK may now be initialised.
  Future<Result<bool>> gather() async {
    try {
      // 1. UMP: refresh consent info, then present the form where required
      //    (EEA, UK, and increasingly elsewhere).
      await _requestConsentInfoUpdate();
      await _showFormIfRequired();

      // 2. ATT, only after UMP has resolved.
      if (Platform.isIOS) await _requestTrackingAuthorization();

      _resolved = true;
      return const Result.ok(true);
    } catch (error, stackTrace) {
      // A consent failure means no ads, not ads without consent.
      _resolved = false;
      return Result.err(error, stackTrace);
    }
  }

  Future<void> _requestConsentInfoUpdate() {
    final params = ConsentRequestParameters();
    return _completed<void>((complete, fail) {
      ConsentInformation.instance.requestConsentInfoUpdate(
        params,
        () => complete(null),
        (error) => fail(StateError('UMP update failed: ${error.message}')),
      );
    });
  }

  Future<void> _showFormIfRequired() {
    return _completed<void>((complete, fail) {
      ConsentForm.loadAndShowConsentFormIfRequired((error) {
        if (error != null) {
          fail(StateError('UMP form failed: ${error.message}'));
        } else {
          complete(null);
        }
      });
    });
  }

  Future<void> _requestTrackingAuthorization() async {
    final status = await AppTrackingTransparency.trackingAuthorizationStatus;
    if (status == TrackingStatus.notDetermined) {
      await AppTrackingTransparency.requestTrackingAuthorization();
    }
  }

  /// Bridges the SDK's callback pairs into a future.
  Future<T> _completed<T>(
    void Function(void Function(T) complete, void Function(Object) fail) run,
  ) {
    final completer = Completer<T>();
    run(
      (value) {
        if (!completer.isCompleted) completer.complete(value);
      },
      (error) {
        if (!completer.isCompleted) completer.completeError(error);
      },
    );
    return completer.future;
  }
}
