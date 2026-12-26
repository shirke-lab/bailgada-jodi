import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'providers/app_state.dart';
import 'services/secure_store.dart';

/// ॲपचा प्रवेश बिंदू. Firebase उपलब्ध नसल्यास ॲप तरीही चालतो.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (_) {
    // google-services.json न दिल्यास Firebase वगळले जाते
  }
  final store = SecureStore();
  await store.init();
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState(store)..bootstrap(),
      child: const BailgadaJodiApp(),
    ),
  );
}
