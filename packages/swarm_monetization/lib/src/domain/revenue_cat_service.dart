import 'entitlement.dart';

/// Abstract interface for the RevenueCat service.
///
/// Implement this against `purchases_flutter` in production.
/// Provide a fake via [RevenueCatServiceFake] in tests.
abstract interface class RevenueCatService {
  /// Initialise the SDK. Must be called once after Firebase init.
  Future<void> init({
    required String androidApiKey,
    required String iosApiKey,
    String? userId,
  });

  /// Log in (or switch) to a RevenueCat user.
  Future<void> logIn(String userId);

  /// Log out the current user (returns to anonymous).
  Future<void> logOut();

  /// Fetch current entitlements for the active customer.
  Future<List<Entitlement>> getEntitlements();

  /// Returns `true` if the active customer holds [entitlementIdentifier].
  Future<bool> hasEntitlement(String entitlementIdentifier);

  /// Trigger the native purchase flow for [productIdentifier].
  ///
  /// Throws [PurchaseException] on failure.
  Future<void> purchase(String productIdentifier);

  /// Restore previous purchases (e.g. after reinstall).
  Future<List<Entitlement>> restorePurchases();
}

/// Thrown when a purchase cannot be completed.
class PurchaseException implements Exception {
  /// Creates a [PurchaseException].
  const PurchaseException(this.message, {this.underlyingError});

  /// Human-readable description of the failure.
  final String message;

  /// The underlying platform error, if available.
  final Object? underlyingError;

  @override
  String toString() => 'PurchaseException: $message';
}
