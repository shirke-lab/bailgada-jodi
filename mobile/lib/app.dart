import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'l10n/app_localizations.dart';
import 'providers/app_state.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'theme/app_theme.dart';

/// मूळ ॲप — थीम, स्थानिकीकरण व सेशन-मुदत (निष्क्रियतेनंतर पुन्हा लॉगिन) यासह.
class BailgadaJodiApp extends StatefulWidget {
  const BailgadaJodiApp({super.key});

  @override
  State<BailgadaJodiApp> createState() => _BailgadaJodiAppState();
}

class _BailgadaJodiAppState extends State<BailgadaJodiApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) return;
    final app = context.read<AppState>();
    if (state == AppLifecycleState.resumed) {
      // ॲप पुन्हा उघडला — निष्क्रियता-मुदत संपली असल्यास पुन्हा लॉगिन मागितले जाईल.
      app.checkSessionTimeout();
      app.markActive();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden) {
      // ॲप सोडताना/पडदा बंद होताना शेवटची सक्रिय वेळ नोंदवा.
      app.markActive();
    }
  }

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
