import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'l10n/app_localizations.dart';
import 'providers/app_state.dart';
import 'screens/home_screen.dart';
import 'screens/language_select_screen.dart';
import 'screens/login_screen.dart';
import 'theme/app_theme.dart';

/// मूळ ॲप — भाषा, थीम व लॉगिन स्थितीनुसार योग्य स्क्रीन दाखवतो.
class BailgadaJodiApp extends StatelessWidget {
  const BailgadaJodiApp({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    return MaterialApp(
      title: 'बैलगाडा जोडी',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      locale: Locale(app.languageCode),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.delegates,
      home: _root(app),
    );
  }

  Widget _root(AppState app) {
    if (!app.languageChosen) return const LanguageSelectScreen();
    if (!app.loggedIn) return const LoginScreen();
    return const HomeScreen();
  }
}
