import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';
import '../services/api_client.dart';
import '../services/push_service.dart';
import '../services/secure_store.dart';

/// संपूर्ण ॲप स्थिती: भाषा, लॉगिन, प्रीमियम, प्रोफाइल.
class AppState extends ChangeNotifier {
  static const _prefs = FlutterSecureStorage();

  final ApiClient api = ApiClient();
  final SecureStore store;

  AppState(this.store);

  String languageCode = 'mr';
  bool languageChosen = false;
  bool loggedIn = false;
  bool premium = false;
  String role = 'OWNER';
  Profile? profile;

  /// ॲप सुरू होताना जतन केलेली स्थिती लोड करणे.
  Future<void> bootstrap() async {
    final prefs = await SharedPreferences.getInstance();
    languageChosen = prefs.getBool('lang_chosen') ?? false;
    languageCode = prefs.getString('lang') ?? 'mr';
    final token = await _prefs.read(key: 'access_token');
    if (token != null) {
      api.setToken(token);
      store.accessToken = token;
      loggedIn = true;
      try {
        await loadProfile();
        await PushService.register(api);
      } catch (_) {
        await logout();
      }
    }
    notifyListeners();
  }

  Future<void> chooseLanguage(String code) async {
    languageCode = code;
    languageChosen = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('lang_chosen', true);
    await prefs.setString('lang', code);
    if (loggedIn) {
      try { await api.put('/api/users/me/language', {'language': code}); } catch (_) {}
    }
    notifyListeners();
  }

  Future<void> login(String mobile, String password) async {
    final data = await api.post('/api/auth/login', {'mobile': mobile, 'password': password});
    await _applyAuth(data);
  }

  Future<void> register(Map<String, dynamic> body) async {
    final data = await api.post('/api/auth/register', body);
    await _applyAuth(data);
  }

  Future<void> requestOtp(String mobile, String purpose) async {
    await api.post('/api/auth/otp', {'mobile': mobile, 'purpose': purpose});
  }

  Future<void> resetPassword(String mobile, String otp, String newPassword) async {
    await api.post('/api/auth/reset-password',
        {'mobile': mobile, 'otp': otp, 'newPassword': newPassword});
  }

  Future<void> _applyAuth(dynamic data) async {
    final access = data['accessToken'];
    final refresh = data['refreshToken'];
    api.setToken(access);
    store.accessToken = access;
    store.refreshToken = refresh;
    role = data['role'] ?? 'OWNER';
    premium = data['premium'] ?? false;
    await _prefs.write(key: 'access_token', value: access);
    await _prefs.write(key: 'refresh_token', value: refresh);
    loggedIn = true;
    await loadProfile();
    await PushService.register(api);
    notifyListeners();
  }

  Future<void> loadProfile() async {
    final data = await api.get('/api/users/me');
    profile = Profile.fromJson(data);
    final status = await api.get('/api/billing/status');
    premium = status['premium'] ?? false;
    notifyListeners();
  }

  Future<void> logout() async {
    await _prefs.delete(key: 'access_token');
    await _prefs.delete(key: 'refresh_token');
    api.setToken(null);
    store.accessToken = null;
    store.refreshToken = null;
    loggedIn = false;
    premium = false;
    profile = null;
    notifyListeners();
  }
}
