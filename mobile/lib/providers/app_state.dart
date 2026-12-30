import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';
import '../services/api_client.dart';
import '../services/push_service.dart';
import '../services/secure_store.dart';

/// संपूर्ण ॲप स्थिती: भाषा, लॉगिन, प्रीमियम, प्रोफाइल.
///
/// **स्थिती जतन (state persistence):** लॉगिन स्थिती (logged_in, role, premium,
/// प्रोफाइल) SharedPreferences मध्ये जतन केली जाते व JWT टोकन सुरक्षित
/// साठवणुकीत. ॲप बंद करून पुन्हा उघडल्यावर वापरकर्ता लॉगिन राहतो — पण केवळ
/// निष्क्रियता-मुदतीपर्यंत (३० मिनिटे); ती संपल्यास पुन्हा लॉगिन लागते.
class AppState extends ChangeNotifier {
  static const _secure = FlutterSecureStorage();

  /// हार्डकोडेड Admin खाते — बॅकएंड उपलब्ध नसतानाही या क्रमांकाने Admin म्हणून लॉगिन होते.
  static const adminMobile = '7774998824';
  static const adminPassword = 'Shirke@96';
  static const adminName = 'Admin';

  /// निष्क्रियता-मुदत — शेवटच्या हालचालीनंतर ३० मिनिटांनी सेशन संपते व पुन्हा लॉगिन लागते.
  static const sessionTtl = Duration(minutes: 30);
  static const _kLastActive = 'last_active_ms';

  final ApiClient api = ApiClient();
  final SecureStore store;

  AppState(this.store);

  String languageCode = 'mr';
  bool loggedIn = false;
  bool premium = false;
  String role = 'OWNER';
  Profile? profile;

  /// शेवटच्या सक्रिय क्षणाची वेळ (सेशन-मुदतीसाठी).
  DateTime? _lastActive;

  /// ॲप सुरू होताना जतन केलेली स्थिती लोड करणे.
  Future<void> bootstrap() async {
    final prefs = await SharedPreferences.getInstance();
    languageCode = prefs.getString('lang') ?? 'mr';
    role = prefs.getString('role') ?? 'OWNER';
    premium = prefs.getBool('premium') ?? false;

    final lastActiveMs = prefs.getInt(_kLastActive);
    _lastActive = lastActiveMs == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(lastActiveMs);

    // सुरक्षित साठवणुकीतून टोकन (उपलब्ध असल्यास).
    final token = await _readSecure('access_token');
    if (token != null && token.isNotEmpty) {
      api.setToken(token);
      store.accessToken = token;
    }

    loggedIn = (prefs.getBool('logged_in') ?? false) ||
        (token != null && token.isNotEmpty);

    // ॲप बंद असताना निष्क्रियता-मुदत (३० मिनिटे) संपली असल्यास पुन्हा लॉगिन लागेल.
    if (loggedIn && _expired()) {
      await logout();
      return;
    }

    if (loggedIn) {
      profile = _profileFromPrefs(prefs);
      await markActive();
      notifyListeners();
      // टोकन असेल तरच बॅकग्राउंडमध्ये प्रोफाइल/प्रीमियम ताजे करा.
      // (नेटवर्क त्रुटीमुळे जतन केलेले लॉगिन पुसले जात नाही.)
      if (token != null && token.isNotEmpty) {
        unawaited(_refreshQuietly());
      }
    } else {
      notifyListeners();
    }
  }

  /// शेवटचा सक्रिय क्षण नोंदवा (लॉगिन, ॲप पुन्हा उघडणे, ॲप सोडणे इ.).
  Future<void> markActive() async {
    _lastActive = DateTime.now();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kLastActive, _lastActive!.millisecondsSinceEpoch);
  }

  /// निष्क्रियता-मुदत संपली असल्यास लॉगआउट करा (पुन्हा लॉगिन लागेल).
  Future<void> checkSessionTimeout() async {
    if (!loggedIn) return;
    if (_expired()) await logout();
  }

  bool _expired() {
    final last = _lastActive;
    if (last == null) return false;
    return DateTime.now().difference(last) > sessionTtl;
  }

  Future<void> chooseLanguage(String code) async {
    languageCode = code;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('lang', code);
    if (loggedIn) {
      try { await api.put('/api/users/me/language', {'language': code}); } catch (_) {}
    }
    notifyListeners();
  }

  Future<void> login(String mobile, String password) async {
    // हार्डकोडेड Admin खाते — बॅकएंड नसतानाही त्वरित Admin म्हणून लॉगिन.
    if (mobile == adminMobile && password == adminPassword) {
      await _loginLocalAdmin();
      return;
    }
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

  /// हार्डकोडेड Admin लॉगिन — स्थानिक (ऑफलाइन) पद्धत.
  Future<void> _loginLocalAdmin() async {
    role = 'ADMIN';
    premium = false;
    loggedIn = true;
    profile = Profile(
      id: 0,
      mobile: adminMobile,
      role: 'ADMIN',
      fullName: adminName,
      preferredLanguage: languageCode,
    );
    await _persistSession();
    await markActive();
    notifyListeners();
  }

  Future<void> _applyAuth(dynamic data) async {
    final access = data['accessToken'];
    final refresh = data['refreshToken'];
    api.setToken(access);
    store.accessToken = access;
    store.refreshToken = refresh;
    role = data['role'] ?? 'OWNER';
    premium = data['premium'] ?? false;
    loggedIn = true;
    await _writeSecure('access_token', access);
    await _writeSecure('refresh_token', refresh);
    await _persistSession();
    await markActive();
    notifyListeners();
    try {
      await loadProfile();
    } catch (_) {
      // प्रोफाइल मिळाली नाही तरी लॉगिन स्थिती कायम.
    }
    await PushService.register(api);
  }

  Future<void> loadProfile() async {
    final data = await api.get('/api/users/me');
    profile = Profile.fromJson(data);
    try {
      final status = await api.get('/api/billing/status');
      premium = status['premium'] ?? premium;
    } catch (_) {
      // प्रीमियम माहिती न मिळाली तरी प्रोफाइल ठीक.
    }
    await _persistSession();
    notifyListeners();
  }

  /// बॅकग्राउंड रीफ्रेश — केवळ अवैध टोकन (401) असल्यासच लॉगआउट करा.
  Future<void> _refreshQuietly() async {
    try {
      await loadProfile();
      await PushService.register(api);
    } on ApiException catch (e) {
      if (e.status == 401) await logout();
    } catch (_) {
      // नेटवर्क त्रुटी — जतन केलेली स्थिती कायम ठेवा.
    }
  }

  Future<void> logout() async {
    await _deleteSecure('access_token');
    await _deleteSecure('refresh_token');
    api.setToken(null);
    store.accessToken = null;
    store.refreshToken = null;
    loggedIn = false;
    premium = false;
    role = 'OWNER';
    profile = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('logged_in');
    await prefs.remove('role');
    await prefs.remove('premium');
    await prefs.remove('user_id');
    await prefs.remove('user_mobile');
    await prefs.remove('full_name');
    notifyListeners();
  }

  // ── जतन / पुनर्प्राप्ती सहाय्यक ──────────────────────────────

  Future<void> _persistSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('logged_in', loggedIn);
    await prefs.setString('role', role);
    await prefs.setBool('premium', premium);
    await prefs.setInt('user_id', profile?.id ?? 0);
    await prefs.setString('user_mobile', profile?.mobile ?? '');
    await prefs.setString('full_name', profile?.fullName ?? '');
  }

  Profile _profileFromPrefs(SharedPreferences prefs) => Profile(
        id: prefs.getInt('user_id') ?? 0,
        mobile: prefs.getString('user_mobile') ?? '',
        role: prefs.getString('role') ?? 'OWNER',
        fullName: prefs.getString('full_name'),
        preferredLanguage: languageCode,
      );

  Future<String?> _readSecure(String key) async {
    try {
      // सुरक्षित साठवणूक अडकल्यास (उदा. चाचणी वातावरण) ॲप सुरू होणे थांबू नये म्हणून मुदत.
      return await _secure.read(key: key).timeout(const Duration(seconds: 3));
    } catch (_) {
      return null;
    }
  }

  Future<void> _writeSecure(String key, String? value) async {
    if (value == null) return;
    try {
      await _secure.write(key: key, value: value);
    } catch (_) {
      // सुरक्षित साठवणूक अनुपलब्ध (उदा. चाचणी वातावरण) — वगळा.
    }
  }

  Future<void> _deleteSecure(String key) async {
    try {
      await _secure.delete(key: key);
    } catch (_) {
      // वगळा.
    }
  }
}
