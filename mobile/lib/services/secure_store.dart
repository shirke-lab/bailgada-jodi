/// टोकन्स व लॉगिन स्थिती साठवण्याचे साधन.
/// (ख-या साठवणुकीसाठी flutter_secure_storage वापरले आहे; हा वर्ग सध्याचे मूल्य ठेवतो.)
class SecureStore {
  String? accessToken;
  String? refreshToken;
  int? userId;
  String? role;

  Future<void> init() async {}
}
