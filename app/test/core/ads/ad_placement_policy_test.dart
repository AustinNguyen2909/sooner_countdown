import 'package:flutter_test/flutter_test.dart';
import 'package:sooner/core/ads/ad_placement_policy.dart';

void main() {
  const policy = AdPlacementPolicy();

  AdSessionState state({
    bool hasPremium = false,
    AppSurface surface = AppSurface.eventList,
    int sessionsToday = 2,
    int interstitialsThisSession = 0,
    bool consentResolved = true,
    bool justLeftEditor = false,
  }) => AdSessionState(
    hasPremium: hasPremium,
    surface: surface,
    sessionsToday: sessionsToday,
    interstitialsThisSession: interstitialsThisSession,
    consentResolved: consentResolved,
    justLeftEditor: justLeftEditor,
  );

  group('the release-blocking rule: nothing around the editor', () {
    test('no ad of any kind may appear in the editor', () {
      final editing = state(surface: AppSurface.eventEditor);

      expect(policy.allowsAnyAd(editing), isFalse);
      expect(policy.allowsNativeAdAtRow(20, editing), isFalse);
      expect(policy.allowsInterstitial(editing), isFalse);
      expect(policy.allowsRewardedOffer(editing), isFalse);
    });

    test('no interstitial follows the editor on the way back to the list', () {
      expect(
        policy.allowsInterstitial(state(justLeftEditor: true)),
        isFalse,
        reason:
            'an ad that follows the save flow is the top-cited complaint '
            'against every competitor in the category',
      );
    });
  });

  group('premium users', () {
    test('never see an ad', () {
      expect(policy.allowsAnyAd(state(hasPremium: true)), isFalse);
      expect(policy.allowsInterstitial(state(hasPremium: true)), isFalse);
      expect(policy.allowsNativeAdAtRow(20, state(hasPremium: true)), isFalse);
    });

    test('do not even cause the SDK to initialise', () {
      expect(policy.shouldInitialiseSdk(state(hasPremium: true)), isFalse);
      expect(policy.shouldInitialiseSdk(state()), isTrue);
    });
  });

  group('consent', () {
    test(
      'gates the SDK entirely — initialising first is a policy violation',
      () {
        expect(
          policy.shouldInitialiseSdk(state(consentResolved: false)),
          isFalse,
        );
        expect(policy.allowsAnyAd(state(consentResolved: false)), isFalse);
      },
    );
  });

  group('native inline ads in the list', () {
    test('never appear in the first screenful', () {
      for (var row = 0; row < AdPlacementPolicy.firstScreenfulRows; row++) {
        expect(policy.allowsNativeAdAtRow(row, state()), isFalse);
      }
    });

    test('appear roughly every six rows after that', () {
      expect(policy.allowsNativeAdAtRow(6, state()), isTrue);
      expect(policy.allowsNativeAdAtRow(7, state()), isFalse);
      expect(policy.allowsNativeAdAtRow(12, state()), isTrue);
      expect(policy.allowsNativeAdAtRow(18, state()), isTrue);
    });

    test('do not appear on the detail screen', () {
      expect(
        policy.allowsNativeAdAtRow(12, state(surface: AppSurface.eventDetail)),
        isFalse,
      );
    });
  });

  group('interstitials', () {
    test('never on the first session of the day', () {
      expect(policy.allowsInterstitial(state(sessionsToday: 1)), isFalse);
      expect(policy.allowsInterstitial(state(sessionsToday: 2)), isTrue);
    });

    test('at most one per session', () {
      expect(
        policy.allowsInterstitial(state(interstitialsThisSession: 0)),
        isTrue,
      );
      expect(
        policy.allowsInterstitial(state(interstitialsThisSession: 1)),
        isFalse,
      );
    });

    test('only on return to the list', () {
      expect(
        policy.allowsInterstitial(state(surface: AppSurface.eventDetail)),
        isFalse,
      );
      expect(
        policy.allowsInterstitial(state(surface: AppSurface.settings)),
        isFalse,
      );
    });
  });

  group('onboarding and paywall', () {
    test('are never interrupted', () {
      expect(
        policy.allowsAnyAd(state(surface: AppSurface.onboarding)),
        isFalse,
      );
      expect(policy.allowsAnyAd(state(surface: AppSurface.paywall)), isFalse);
    });
  });
}
