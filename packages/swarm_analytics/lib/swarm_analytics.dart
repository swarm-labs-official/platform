/// Swarm Platform analytics layer.
///
/// Provides a typed, org-wide event taxonomy on top of Firebase Analytics,
/// Crashlytics wiring for automatic crash reporting, and a clean API that
/// isolates the rest of the codebase from Firebase SDK changes.
///
/// **Setup (in main.dart):**
/// ```dart
/// await Firebase.initializeApp();
/// await SwarmCrashlytics.init();
/// SwarmAnalytics.init(userId: currentUser.id);
/// ```
///
/// **Tracking events:**
/// ```dart
/// SwarmAnalytics.track(AnalyticsEvent.screenViewed, params: {
///   AnalyticsParam.screenName: 'home',
/// });
///
/// SwarmAnalytics.track(AnalyticsEvent.purchaseCompleted, params: {
///   AnalyticsParam.itemId: 'premium_monthly',
///   AnalyticsParam.currency: 'USD',
///   AnalyticsParam.value: 9.99,
/// });
/// ```
library swarm_analytics;

export 'src/analytics_event.dart';
export 'src/analytics_param.dart';
export 'src/swarm_analytics.dart';
export 'src/swarm_crashlytics.dart';
