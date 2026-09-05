/// Whether the user currently holds the `premium` entitlement.
///
/// RevenueCat's term: a granted capability, decoupled from which product
/// granted it (technical-design.md §23). One identifier, three products.
final class Entitlement {
  const Entitlement({
    required this.isPremium,
    this.isTrial = false,
    this.willRenew = false,
    this.productId,
    this.expiresAt,
  });

  const Entitlement.free() : this(isPremium: false);

  final bool isPremium;
  final bool isTrial;
  final bool willRenew;
  final String? productId;

  /// Null for the lifetime product, which never expires.
  final DateTime? expiresAt;

  bool get isLifetime => isPremium && expiresAt == null;
}

/// The three products that grant `premium` (§13.1).
enum PremiumProduct {
  monthly('sooner_premium_monthly'),
  annual('sooner_premium_annual'),
  lifetime('sooner_premium_lifetime');

  const PremiumProduct(this.storeIdentifier);
  final String storeIdentifier;
}

/// The single entitlement identifier. Never spelled inline anywhere else.
const String premiumEntitlementId = 'premium';

/// What each feature gate checks.
///
/// These are UI affordances only. Anything that costs us money — sync,
/// sharing — is enforced server-side by Postgres RLS, because a client-side
/// check is a suggestion (§2.2, §11.2).
enum PremiumFeature {
  sync,
  sharing,
  customDisplayFormat,
  widgetStyles,
  liveActivity,
  customReminderOffset,
  calendarImport,
  unlimitedTags,
}
