import 'package:firebase_messaging/firebase_messaging.dart';

import 'api_client.dart';

/// पुश नोटिफिकेशन नोंदणी — FCM टोकन सर्व्हरला पाठवणे व परवानगी मागणे.
/// Firebase कॉन्फिगर नसल्यास हे शांतपणे वगळले जाते.
class PushService {
  PushService._();

  static bool _listening = false;

  static Future<void> register(ApiClient api) async {
    try {
      final messaging = FirebaseMessaging.instance;
      // Android 13+ साठी नोटिफिकेशन परवानगी.
      await messaging.requestPermission();
      final token = await messaging.getToken();
      if (token != null && token.isNotEmpty) {
        await api.post('/api/users/me/fcm-token', {'token': token});
      }
      if (!_listening) {
        _listening = true;
        messaging.onTokenRefresh.listen((t) {
          if (t.isNotEmpty) {
            api.post('/api/users/me/fcm-token', {'token': t}).catchError((_) => null);
          }
        });
      }
    } catch (_) {
      // google-services.json नसल्यास Firebase उपलब्ध नाही — वगळा
    }
  }
}
