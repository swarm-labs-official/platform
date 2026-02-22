/// Org-wide analytics event taxonomy.
///
/// Every event tracked across all Swarm apps must be defined here. This
/// ensures consistent naming across platforms and makes cross-app funnel
/// analysis possible in Firebase Analytics.
///
/// **Adding a new event:**
/// 1. Add a value to this enum with a descriptive name.
/// 2. Give it a [firebaseName] following snake_case, max 40 chars.
/// 3. Document the expected parameters in the dartdoc comment.
/// 4. Open a PR — event taxonomy changes require Architect review.
enum AnalyticsEvent {
  // ── Session ──────────────────────────────────────────────────────────────

  /// User opened the app.
  ///
  /// Params: none (Firebase records session_start automatically).
  appOpened('app_opened'),

  /// User viewed a screen.
  ///
  /// Params: [AnalyticsParam.screenName], [AnalyticsParam.screenClass].
  screenViewed('screen_view'),

  // ── Auth ──────────────────────────────────────────────────────────────────

  /// User signed up for a new account.
  ///
  /// Params: [AnalyticsParam.method] (e.g. 'email', 'google', 'apple').
  signUpCompleted('sign_up'),

  /// User signed in to an existing account.
  ///
  /// Params: [AnalyticsParam.method].
  signInCompleted('login'),

  /// User signed out.
  ///
  /// Params: none.
  signedOut('sign_out'),

  // ── Onboarding ────────────────────────────────────────────────────────────

  /// User started the onboarding flow (first launch).
  ///
  /// Params: none.
  onboardingStarted('onboarding_started'),

  /// User completed the onboarding flow.
  ///
  /// Params: [AnalyticsParam.durationSeconds].
  onboardingCompleted('onboarding_completed'),

  /// User skipped the onboarding flow.
  ///
  /// Params: [AnalyticsParam.stepNumber] (step they were on when they skipped).
  onboardingSkipped('onboarding_skipped'),

  // ── Monetization ─────────────────────────────────────────────────────────

  /// User viewed the paywall.
  ///
  /// Params: [AnalyticsParam.source] (which trigger showed the paywall).
  paywallViewed('paywall_viewed'),

  /// User dismissed the paywall without purchasing.
  ///
  /// Params: [AnalyticsParam.source].
  paywallDismissed('paywall_dismissed'),

  /// User initiated a purchase.
  ///
  /// Params: [AnalyticsParam.itemId], [AnalyticsParam.currency],
  ///   [AnalyticsParam.value].
  purchaseInitiated('purchase_initiated'),

  /// User completed a purchase successfully.
  ///
  /// Params: [AnalyticsParam.itemId], [AnalyticsParam.currency],
  ///   [AnalyticsParam.value], [AnalyticsParam.transactionId].
  purchaseCompleted('purchase'),

  /// A purchase failed.
  ///
  /// Params: [AnalyticsParam.itemId], [AnalyticsParam.errorMessage].
  purchaseFailed('purchase_failed'),

  /// User restored previous purchases.
  ///
  /// Params: [AnalyticsParam.success] (bool).
  purchasesRestored('purchases_restored'),

  // ── Engagement ────────────────────────────────────────────────────────────

  /// User shared content.
  ///
  /// Params: [AnalyticsParam.contentType], [AnalyticsParam.itemId],
  ///   [AnalyticsParam.method].
  contentShared('share'),

  /// User rated the app (e.g. after in-app review prompt).
  ///
  /// Params: [AnalyticsParam.rating] (int, 1-5).
  appRated('app_rated'),

  /// User submitted feedback.
  ///
  /// Params: none.
  feedbackSubmitted('feedback_submitted'),

  // ── Errors ───────────────────────────────────────────────────────────────

  /// A non-fatal error occurred that was shown to the user.
  ///
  /// Params: [AnalyticsParam.errorMessage], [AnalyticsParam.screenName].
  errorDisplayed('error_displayed');

  const AnalyticsEvent(this.firebaseName);

  /// The Firebase Analytics event name.
  ///
  /// Max 40 characters, snake_case, no spaces or special characters.
  final String firebaseName;
}
