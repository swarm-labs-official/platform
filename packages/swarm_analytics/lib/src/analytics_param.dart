/// Org-wide analytics parameter name constants.
///
/// Use these as keys when passing `params` to [SwarmAnalytics.track] to
/// ensure consistent parameter naming across all apps.
///
/// ```dart
/// SwarmAnalytics.track(AnalyticsEvent.purchaseCompleted, params: {
///   AnalyticsParam.itemId: 'premium_monthly',
///   AnalyticsParam.currency: 'USD',
///   AnalyticsParam.value: 9.99,
/// });
/// ```
abstract final class AnalyticsParam {
  // ── Standard Firebase Analytics params ────────────────────────────────────

  /// The screen name (maps to Firebase's `screen_name`).
  static const String screenName = 'screen_name';

  /// The screen class name (maps to Firebase's `screen_class`).
  static const String screenClass = 'screen_class';

  /// Authentication method (e.g. 'email', 'google', 'apple').
  static const String method = 'method';

  /// Unique identifier for an item (product, content, etc.).
  static const String itemId = 'item_id';

  /// ISO 4217 currency code (e.g. 'USD', 'EUR').
  static const String currency = 'currency';

  /// Monetary value associated with the event.
  static const String value = 'value';

  /// Content type (e.g. 'image', 'article', 'video').
  static const String contentType = 'content_type';

  /// Transaction ID for purchase events.
  static const String transactionId = 'transaction_id';

  // ── Swarm custom params ────────────────────────────────────────────────────

  /// The feature or context that triggered the paywall.
  ///
  /// Examples: 'feature_gate', 'settings', 'onboarding'.
  static const String source = 'source';

  /// Duration in seconds (used for timing events).
  static const String durationSeconds = 'duration_seconds';

  /// Step number in a multi-step flow (1-indexed).
  static const String stepNumber = 'step_number';

  /// Star rating (int, 1–5).
  static const String rating = 'rating';

  /// Human-readable error message (truncated to 100 chars before logging).
  static const String errorMessage = 'error_message';

  /// Success flag for operations that can partially succeed.
  static const String success = 'success';
}
