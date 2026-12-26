import 'package:flutter/material.dart';

/// हलकी स्थानिकीकरण प्रणाली — मराठी, हिंदी, इंग्रजी.
/// (कोड-जनरेशन शिवाय सोपी अंमलबजावणी)
class AppLocalizations {
  final Locale locale;
  AppLocalizations(this.locale);

  static const supportedLocales = <Locale>[
    Locale('mr'), Locale('hi'), Locale('en'),
  ];

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  static List<LocalizationsDelegate<dynamic>> get delegates =>
      [delegate, DefaultMaterialLocalizations.delegate, DefaultWidgetsLocalizations.delegate];

  static AppLocalizations of(BuildContext context) =>
      Localizations.of<AppLocalizations>(context, AppLocalizations)!;

  String t(String key) {
    final table = _data[locale.languageCode] ?? _data['en']!;
    return table[key] ?? _data['en']![key] ?? key;
  }

  static const Map<String, Map<String, String>> _data = {
    'mr': {
      'app_name': 'बैलगाडा जोडी',
      'choose_language': 'भाषा निवडा',
      'login': 'लॉगिन',
      'mobile': 'मोबाईल क्रमांक',
      'password': 'पासवर्ड',
      'new_account': 'नवीन खाते',
      'forgot_password': 'पासवर्ड विसरलात?',
      'otp': 'OTP',
      'verify': 'पडताळा',
      'send_otp': 'OTP पाठवा',
      'register': 'नोंदणी',
      'home': 'मुख्यपृष्ठ',
      'find_pair': 'जोडी शोधा',
      'my_bulls': 'माझे बैल',
      'matches': 'जोड्या',
      'subscription': 'सदस्यता',
      'settings': 'सेटिंग्ज',
      'profile': 'प्रोफाइल',
      'competitions': 'स्पर्धा',
      'logout': 'बाहेर पडा',
      'matched': 'जोडी जमली!',
      'like': 'पसंत',
      'dislike': 'नापसंत',
      'age': 'वय',
      'color': 'रंग',
      'side': 'बाजू',
      'type': 'प्रकार',
      'distance': 'अंतर',
      'buy_subscription': 'सदस्यता घ्या',
      'language': 'भाषा',
      'delete_account': 'खाते हटवा',
      'analytics_consent': 'वापर माहितीसाठी संमती',
      'privacy_policy': 'प्रायव्हसी पॉलिसी',
      'terms': 'नियम व अटी',
      'call': 'कॉल करा',
      'map': 'नकाशावर पहा',
      'share': 'शेअर करा',
      'report': 'तक्रार करा',
      'report_title': 'तक्रार नोंदवा',
      'report_reason': 'कारण',
      'report_details': 'अधिक तपशील (पर्यायी)',
      'submit': 'पाठवा',
      'cancel': 'रद्द',
      'contact_unavailable': 'मालकाने संमती दिली नाही',
      'location_unavailable': 'नेमके ठिकाण उपलब्ध नाही',
    },
    'hi': {
      'app_name': 'बैलगाड़ी जोड़ी',
      'choose_language': 'भाषा चुनें',
      'login': 'लॉगिन',
      'mobile': 'मोबाइल नंबर',
      'password': 'पासवर्ड',
      'new_account': 'नया खाता',
      'forgot_password': 'पासवर्ड भूल गए?',
      'otp': 'ओटीपी',
      'verify': 'सत्यापित करें',
      'send_otp': 'ओटीपी भेजें',
      'register': 'पंजीकरण',
      'home': 'होम',
      'find_pair': 'जोड़ी खोजें',
      'my_bulls': 'मेरे बैल',
      'matches': 'जोड़ियाँ',
      'subscription': 'सदस्यता',
      'settings': 'सेटिंग्स',
      'profile': 'प्रोफाइल',
      'competitions': 'प्रतियोगिताएँ',
      'logout': 'लॉग आउट',
      'matched': 'जोड़ी बन गई!',
      'like': 'पसंद',
      'dislike': 'नापसंद',
      'age': 'उम्र',
      'color': 'रंग',
      'side': 'तरफ',
      'type': 'प्रकार',
      'distance': 'दूरी',
      'buy_subscription': 'सदस्यता लें',
      'language': 'भाषा',
      'delete_account': 'खाता हटाएँ',
      'analytics_consent': 'उपयोग जानकारी के लिए सहमति',
      'privacy_policy': 'प्राइवेसी पॉलिसी',
      'terms': 'नियम व शर्तें',
      'call': 'कॉल करें',
      'map': 'नक्शे पर देखें',
      'share': 'साझा करें',
      'report': 'शिकायत करें',
      'report_title': 'शिकायत दर्ज करें',
      'report_reason': 'कारण',
      'report_details': 'अधिक विवरण (वैकल्पिक)',
      'submit': 'भेजें',
      'cancel': 'रद्द करें',
      'contact_unavailable': 'मालिक ने सहमति नहीं दी',
      'location_unavailable': 'सटीक स्थान उपलब्ध नहीं',
    },
    'en': {
      'app_name': 'Bailgada Jodi',
      'choose_language': 'Choose Language',
      'login': 'Login',
      'mobile': 'Mobile Number',
      'password': 'Password',
      'new_account': 'New Account',
      'forgot_password': 'Forgot Password?',
      'otp': 'OTP',
      'verify': 'Verify',
      'send_otp': 'Send OTP',
      'register': 'Register',
      'home': 'Home',
      'find_pair': 'Find Pair',
      'my_bulls': 'My Bulls',
      'matches': 'Matches',
      'subscription': 'Subscription',
      'settings': 'Settings',
      'profile': 'Profile',
      'competitions': 'Competitions',
      'logout': 'Logout',
      'matched': 'It\'s a match!',
      'like': 'Like',
      'dislike': 'Dislike',
      'age': 'Age',
      'color': 'Color',
      'side': 'Side',
      'type': 'Type',
      'distance': 'Distance',
      'buy_subscription': 'Buy Subscription',
      'language': 'Language',
      'delete_account': 'Delete Account',
      'analytics_consent': 'Usage Analytics Consent',
      'privacy_policy': 'Privacy Policy',
      'terms': 'Terms & Conditions',
      'call': 'Call',
      'map': 'View on Map',
      'share': 'Share',
      'report': 'Report',
      'report_title': 'File a Report',
      'report_reason': 'Reason',
      'report_details': 'More details (optional)',
      'submit': 'Submit',
      'cancel': 'Cancel',
      'contact_unavailable': 'Owner has not shared',
      'location_unavailable': 'Exact location unavailable',
    },
  };
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      AppLocalizations.supportedLocales.any((l) => l.languageCode == locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async => AppLocalizations(locale);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
