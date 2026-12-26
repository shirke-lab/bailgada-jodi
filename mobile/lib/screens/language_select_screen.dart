import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';

/// सुरुवातीची भाषा निवड स्क्रीन.
class LanguageSelectScreen extends StatelessWidget {
  const LanguageSelectScreen({super.key});

  static const _languages = [
    ['mr', 'मराठी'], ['hi', 'हिंदी'], ['en', 'English'],
    ['bn', 'বাংলা'], ['ta', 'தமிழ்'], ['te', 'తెలుగు'],
    ['kn', 'ಕನ್ನಡ'], ['gu', 'ગુજરાતી'], ['ml', 'മലയാളം'],
    ['pa', 'ਪੰਜਾਬੀ'], ['or', 'ଓଡ଼ିଆ'],
  ];

  @override
  Widget build(BuildContext context) {
    final app = context.read<AppState>();
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 24),
              const Icon(Icons.pets, size: 72, color: AppTheme.maroon),
              const SizedBox(height: 12),
              const Text('बैलगाडा जोडी',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: AppTheme.maroon)),
              const SizedBox(height: 16),
              const Text('भाषा निवडा / भाषा चुनें / Choose Language',
                  style: TextStyle(fontSize: 16, color: AppTheme.saffron)),
              const SizedBox(height: 20),
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  childAspectRatio: 2.6,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  children: _languages.map((l) {
                    return ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.white,
                          foregroundColor: AppTheme.maroon),
                      onPressed: () => app.chooseLanguage(l[0]),
                      child: Text(l[1], style: const TextStyle(fontSize: 16)),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// लहान सहाय्यक — Localizations चा वापर करण्यासाठी.
AppLocalizations tr(BuildContext c) => AppLocalizations.of(c);
