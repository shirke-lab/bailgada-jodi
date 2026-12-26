import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../providers/app_state.dart';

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

  Future<void> _showPrivacy() async {
    try {
      final data = await context.read<AppState>().api.get('/api/public/privacy-policy');
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: Text(data['title'] ?? 'प्रायव्हसी पॉलिसी'),
          content: SingleChildScrollView(child: Text(data['body'] ?? '')),
          actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('ठीक'))],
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
      'bn': 'বাংলা', 'ta': 'தமிழ்', 'te': 'తెలుగు', 'kn': 'ಕನ್ನಡ',
      'gu': 'ગુજરાતી', 'ml': 'മലയാളം', 'pa': 'ਪੰਜਾਬੀ', 'or': 'ଓଡ଼ିଆ',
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
            onTap: _showPrivacy,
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
