import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../providers/app_state.dart';

/// प्रायव्हसी पॉलिसी व नियम-अटी या स्क्रीनवर दाखवणे (सर्व्हरवरून मजकूर).
class PolicyScreen extends StatefulWidget {
  const PolicyScreen({super.key});

  @override
  State<PolicyScreen> createState() => _PolicyScreenState();
}

class _PolicyScreenState extends State<PolicyScreen> {
  String? _privacy;
  String? _terms;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final api = context.read<AppState>().api;
    try {
      final privacy = await api.get('/api/public/privacy-policy');
      final terms = await api.get('/api/public/terms');
      setState(() {
        _privacy = privacy['body'];
        _terms = terms['body'];
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(t.t('privacy_policy'))),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(t.t('privacy_policy'),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(_privacy ?? 'मजकूर उपलब्ध नाही'),
                const Divider(height: 32),
                Text(t.t('terms'),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(_terms ?? 'मजकूर उपलब्ध नाही'),
              ],
            ),
    );
  }
}
