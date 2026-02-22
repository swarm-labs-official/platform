/// Represents an in-app entitlement — a capability the user has unlocked
/// through a purchase or subscription.
///
/// Entitlements are the source of truth for what premium features a user
/// can access. They come from RevenueCat and are cached locally.
///
/// ```dart
/// final entitlement = Entitlement(
///   identifier: 'premium',
///   isActive: true,
///   productIdentifier: 'premium_monthly',
///   expiresAt: DateTime.now().add(const Duration(days: 30)),
/// );
/// if (entitlement.isActive) { unlockPremiumFeature(); }
/// ```
class Entitlement {
  /// Creates an [Entitlement].
  const Entitlement({
    required this.identifier,
    required this.isActive,
    required this.productIdentifier,
    this.expiresAt,
    this.willRenew = false,
    this.periodType = EntitlementPeriodType.normal,
  });

  /// The RevenueCat entitlement identifier (e.g. `"premium"`).
  final String identifier;

  /// Whether the entitlement is currently active.
  ///
  /// This is the primary flag to check for feature access. An inactive
  /// entitlement means the subscription has lapsed or was refunded.
  final bool isActive;

  /// The product identifier that granted this entitlement.
  ///
  /// Examples: `"premium_monthly"`, `"premium_annual"`.
  final String productIdentifier;

  /// The date/time when this entitlement expires. `null` for lifetime purchases.
  final DateTime? expiresAt;

  /// Whether the subscription is set to auto-renew.
  final bool willRenew;

  /// The billing period type for this entitlement.
  final EntitlementPeriodType periodType;

  /// Whether this entitlement is expired (even if [isActive] is cached as true).
  bool get isExpired {
    if (expiresAt == null) return false;
    return expiresAt!.isBefore(DateTime.now());
  }

  /// Whether this is a lifetime (one-time) purchase rather than a subscription.
  bool get isLifetime => expiresAt == null;

  /// Creates a copy of this entitlement with the given field overrides.
  Entitlement copyWith({
    String? identifier,
    bool? isActive,
    String? productIdentifier,
    DateTime? expiresAt,
    bool? willRenew,
    EntitlementPeriodType? periodType,
  }) {
    return Entitlement(
      identifier: identifier ?? this.identifier,
      isActive: isActive ?? this.isActive,
      productIdentifier: productIdentifier ?? this.productIdentifier,
      expiresAt: expiresAt ?? this.expiresAt,
      willRenew: willRenew ?? this.willRenew,
      periodType: periodType ?? this.periodType,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Entitlement &&
          other.identifier == identifier &&
          other.isActive == isActive &&
          other.productIdentifier == productIdentifier &&
          other.expiresAt == expiresAt &&
          other.willRenew == willRenew &&
          other.periodType == periodType;

  @override
  int get hashCode => Object.hash(
        identifier,
        isActive,
        productIdentifier,
        expiresAt,
        willRenew,
        periodType,
      );

  @override
  String toString() => 'Entitlement('
      'id: $identifier, '
      'active: $isActive, '
      'product: $productIdentifier, '
      'expires: $expiresAt'
      ')';
}

/// Billing period type for an entitlement.
enum EntitlementPeriodType {
  /// Standard recurring billing (monthly, annual, etc.).
  normal,

  /// A free trial period.
  trial,

  /// An introductory offer period.
  intro,
}
