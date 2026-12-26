import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'l10n/app_localizations.dart';
import 'providers/app_state.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'theme/app_theme.dart';

/// मूळ ॲप — थीम व स्थानिकीकरणासह.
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
      home: const RootGate(),
    );
  }
}

/// लॉगिन स्थितीनुसार योग्य स्क्रीन दाखवणारा स्थिर द्वार.
/// (MaterialApp चा `home` वारंवार बदलण्याऐवजी हा एकच widget ठेवला आहे,
/// ज्यामुळे भाषा/लॉगिन बदलल्यावर पान विश्वासार्हपणे बदलते.)
class RootGate extends StatelessWidget {
  const RootGate({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    if (!app.loggedIn) return const LoginScreen();
    return const HomeScreen();
  }
}
