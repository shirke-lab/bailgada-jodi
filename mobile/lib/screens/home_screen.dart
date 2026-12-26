import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import 'admin_screen.dart';
import 'advice_screen.dart';
import 'announcements_screen.dart';
import 'competitions_screen.dart';
import 'matches_screen.dart';
import 'my_bulls_screen.dart';
import 'profile_screen.dart';
import 'sale_screen.dart';
import 'settings_screen.dart';
import 'subscription_screen.dart';
import 'swipe_screen.dart';

/// मुख्यपृष्ठ — RailOne सारखा आयकॉन ग्रिड.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final app = context.watch<AppState>();
    final isAdmin = app.role == 'ADMIN';

    final items = <_HomeItem>[
      _HomeItem(Icons.search, t.t('find_pair'), const SwipeScreen()),
      _HomeItem(Icons.pets, t.t('my_bulls'), const MyBullsScreen()),
      _HomeItem(Icons.favorite, t.t('matches'), const MatchesScreen()),
      _HomeItem(Icons.storefront, t.t('sale'), const SaleScreen()),
      _HomeItem(Icons.workspace_premium, t.t('subscription'), const SubscriptionScreen()),
      _HomeItem(Icons.emoji_events, t.t('competitions'), const CompetitionsScreen()),
      _HomeItem(Icons.medical_services, t.t('advice'), const AdviceScreen()),
      _HomeItem(Icons.campaign, t.t('announcements'), const AnnouncementsScreen()),
      _HomeItem(Icons.person, t.t('profile'), const ProfileScreen()),
      _HomeItem(Icons.settings, t.t('settings'), const SettingsScreen()),
      if (isAdmin) _HomeItem(Icons.admin_panel_settings, 'Admin', const AdminScreen()),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(t.t('app_name')),
        actions: [
          if (app.premium)
            const Padding(
              padding: EdgeInsets.only(right: 12),
              child: Chip(
                avatar: Icon(Icons.star, color: AppTheme.gold, size: 18),
                label: Text('प्रीमियम', style: TextStyle(color: Colors.white)),
                backgroundColor: AppTheme.maroon,
              ),
            ),
        ],
      ),
      body: GridView.count(
        padding: const EdgeInsets.all(16),
        crossAxisCount: 3,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
        children: items.map((e) => _Tile(item: e)).toList(),
      ),
    );
  }
}

class _HomeItem {
  final IconData icon;
  final String label;
  final Widget screen;
  _HomeItem(this.icon, this.label, this.screen);
}

class _Tile extends StatelessWidget {
  final _HomeItem item;
  const _Tile({required this.item});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => item.screen)),
      child: Card(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(item.icon, size: 34, color: AppTheme.maroon),
            const SizedBox(height: 8),
            Text(item.label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13)),
          ],
        ),
      ),
    );
  }
}
