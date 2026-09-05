import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../../../core/env/env.dart';
import '../../../core/result/result.dart';
import '../domain/entitlement.dart';

/// Stateless wrapper over the RevenueCat SDK.
///
/// The SDK cache is what the client reads for UI gating: instant, and it works
/// offline (technical-design.md §13.1). The webhook remains the source of truth
/// for the `subscriptions` table, which is what RLS consults.
final class EntitlementService {
  EntitlementService();

  bool _configured = false;

  Future<Result<void>> configure({required String? supabaseUid}) async {
    if (_configured) return const Result.ok(null);

    final apiKey = Platform.isIOS
        ? Env.revenueCatApiKeyIos
        : Env.revenueCatApiKeyAndroid;
    if (apiKey.isEmpty) {
      return Result.err(StateError('RevenueCat key missing for this flavour'));
    }

    try {
      await Purchases.setLogLevel(Env.isProd ? LogLevel.warn : LogLevel.debug);
      await Purchases.configure(
        PurchasesConfiguration(apiKey)..appUserID = supabaseUid,
      );
      _configured = true;

      // Without this the entitlement cannot be reconciled server-side: the
      // webhook arrives keyed by RevenueCat's app user id, and the
      // `subscriptions` row is keyed by our auth uid (§13.1).
      if (supabaseUid != null) await Purchases.logIn(supabaseUid);

      return const Result.ok(null);
    } catch (error, stackTrace) {
      return Result.err(error, stackTrace);
    }
  }

  /// Links an anonymous RevenueCat identity to our uid after the user signs in.
  Future<Result<void>> identify(String supabaseUid) async {
    try {
      await Purchases.logIn(supabaseUid);
      return const Result.ok(null);
    } catch (error, stackTrace) {
      return Result.err(error, stackTrace);
    }
  }

  Future<Result<Entitlement>> current() async {
    try {
      return Result.ok(_map(await Purchases.getCustomerInfo()));
    } catch (error, stackTrace) {
      return Result.err(error, stackTrace);
    }
  }

  /// Live entitlement changes, including renewals and expiry handled by the
  /// store rather than by us.
  ///
  /// The controller is closed by its own `onCancel`, which fires when the last
  /// listener detaches.
  // ignore: close_sinks
  Stream<Entitlement> watch() {
    final controller = StreamController<Entitlement>.broadcast();
    void listener(CustomerInfo info) => controller.add(_map(info));

    Purchases.addCustomerInfoUpdateListener(listener);
    controller.onCancel = () async {
      Purchases.removeCustomerInfoUpdateListener(listener);
      await controller.close();
    };
    return controller.stream;
  }

  /// Offerings are configured remotely, so pricing and layout experiments do
  /// not require an app release (§13.1).
  Future<Result<Offering?>> currentOffering() async {
    try {
      final offerings = await Purchases.getOfferings();
      return Result.ok(offerings.current);
    } catch (error, stackTrace) {
      return Result.err(error, stackTrace);
    }
  }

  Future<Result<Entitlement>> purchase(Package package) async {
    try {
      final result = await Purchases.purchase(PurchaseParams.package(package));
      return Result.ok(_map(result.customerInfo));
    } on PlatformException catch (error, stackTrace) {
      if (PurchasesErrorHelper.getErrorCode(error) ==
          PurchasesErrorCode.purchaseCancelledError) {
        // A cancelled purchase is a normal outcome, not a failure to report.
        return current();
      }
      return Result.err(error, stackTrace);
    } catch (error, stackTrace) {
      return Result.err(error, stackTrace);
    }
  }

  /// Must be reachable without an account, per App Store guideline 3.1.1
  /// (§13.1).
  Future<Result<Entitlement>> restore() async {
    try {
      return Result.ok(_map(await Purchases.restorePurchases()));
    } catch (error, stackTrace) {
      return Result.err(error, stackTrace);
    }
  }

  Entitlement _map(CustomerInfo info) {
    final active = info.entitlements.active[premiumEntitlementId];
    if (active == null) return const Entitlement.free();

    return Entitlement(
      isPremium: true,
      isTrial: active.periodType == PeriodType.trial,
      willRenew: active.willRenew,
      productId: active.productIdentifier,
      expiresAt: active.expirationDate == null
          ? null
          : DateTime.tryParse(active.expirationDate!)?.toUtc(),
    );
  }
}
