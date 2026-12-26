import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../providers/app_state.dart';
import 'policy_screen.dart';

/// सेटिंग्ज — भाषा, संमती, प्रायव्हसी, खाते हटवणे, लॉगआउट.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _consent = false;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _loadConsent();
  }

  Future<void> _loadConsent() async {
    try {
      final data = await context.read<AppState>().api.get('/api/users/me/consent');
      setState(() { _consent = data['analyticsConsent'] ?? false; _loaded = true; });
    } catch (_) {
      setState(() => _loaded = true);
    }
  }

  Future<void> _setConsent(bool v) async {
    setState(() => _consent = v);
    try {
      await context.read<AppState>().api.put('/api/users/me/consent', {'analyticsConsent': v});
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> _checkUpdate() async {
    try {
      final data = await context.read<AppState>().api.get('/api/public/app-update');
      final info = AppUpdateInfo.fromJson(data as Map<String, dynamic>);
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text('अपडेट ${info.latestVersion}'),
          content: Text(info.notes == null || info.notes!.isEmpty
              ? 'तुमच्याकडे नवीनतम आवृत्ती आहे.'
              : info.notes!),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('ठीक')),
            if (info.url != null && info.url!.isNotEmpty)
              ElevatedButton(
                onPressed: () => launchUrl(Uri.parse(info.url!)),
                child: const Text('डाउनलोड'),
              ),
          ],
        ),
      );
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> _deleteAccount() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('खाते हटवायचे?'),
        content: const Text('तुमचा सर्व डेटा कायमचा हटवला जाईल.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('नाही')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('हो, हटवा')),
        ],
      ),
    );
    if (ok != true) return;
    final app = context.read<AppState>();
    try {
      await app.api.delete('/api/users/me');
      await app.logout();
      if (mounted) Navigator.popUntil(context, (r) => r.isFirst);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final app = context.watch<AppState>();
    const langs = {
      'mr': 'मराठी', 'hi': 'हिंदी', 'en': 'English',
      'ta': 'தமிழ்', 'te': 'తెలుగు', 'kn': 'ಕನ್ನಡ', 'gu': 'ગુજરાતી',
      'bn': 'বাংলা', 'pa': 'ਪੰਜਾਬੀ', 'ml': 'മലയാളം',
    };
    return Scaffold(
      appBar: AppBar(title: Text(t.t('settings'))),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.language),
            title: Text(t.t('language')),
            trailing: DropdownButton<String>(
              value: app.languageCode,
              items: langs.entries
                  .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
                  .toList(),
              onChanged: (v) => app.chooseLanguage(v!),
            ),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.analytics),
            title: Text(t.t('analytics_consent')),
            value: _consent,
            onChanged: _loaded ? _setConsent : null,
          ),
          ListTile(
            leading: const Icon(Icons.privacy_tip),
            title: Text(t.t('privacy_policy')),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => const PolicyScreen())),
          ),
          ListTile(
            leading: const Icon(Icons.description),
            title: Text(t.t('terms')),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => const PolicyScreen())),
          ),
          ListTile(
            leading: const Icon(Icons.system_update),
            title: Text(t.t('check_update')),
            trailing: const Icon(Icons.chevron_right),
            onTap: _checkUpdate,
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.delete_forever, color: Colors.red),
            title: Text(t.t('delete_account'), style: const TextStyle(color: Colors.red)),
            onTap: _deleteAccount,
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: Text(t.t('logout')),
            onTap: () async {
              await context.read<AppState>().logout();
              if (mounted) Navigator.popUntil(context, (r) => r.isFirst);
            },
          ),
        ],
      ),
    );
  }
}
