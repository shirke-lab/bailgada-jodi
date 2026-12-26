import 'package:firebase_analytics/firebase_analytics.dart';

/// Firebase Analytics चा हलका आवरण. Firebase नसल्यास शांतपणे वगळले जाते.
class AnalyticsService {
  AnalyticsService._();

  static final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

  /// घटना नोंदवणे (उदा. PAGE_VIEW, LIKE, CONTACT).
  static Future<void> log(String name, [Map<String, Object>? params]) async {
    try {
      await _analytics.logEvent(name: name, parameters: params);
    } catch (_) {
      // Firebase कॉन्फिगर नसल्यास वगळा
    }
  }

  /// स्क्रीन पाहाणी नोंदवणे.
  static Future<void> screen(String screenName) async {
    try {
      await _analytics.logScreenView(screenName: screenName);
    } catch (_) {
      // वगळा
    }
  }
}
