import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../providers/app_state.dart';

/// जोड्या — जमलेल्या जोड्या व संपर्क (सदस्यता-नंतर).
class MatchesScreen extends StatefulWidget {
  const MatchesScreen({super.key});

  @override
  State<MatchesScreen> createState() => _MatchesScreenState();
}

class _MatchesScreenState extends State<MatchesScreen> {
  List<MatchView> _matches = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await context.read<AppState>().api.get('/api/matching/matches') as List;
      setState(() {
        _matches = data.map((e) => MatchView.fromJson(e)).toList();
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final premium = context.watch<AppState>().premium;
    return Scaffold(
      appBar: AppBar(title: Text(t.t('matches'))),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _matches.isEmpty
              ? const Center(child: Text('अजून जोडी जमलेली नाही.'))
              : ListView.builder(
                  itemCount: _matches.length,
                  itemBuilder: (_, i) {
                    final m = _matches[i];
                    return Card(
                      margin: const EdgeInsets.all(12),
                      child: ListTile(
                        leading: const Icon(Icons.favorite, color: Colors.red, size: 36),
                        title: Text('जोडी जमली! (बैल #${m.otherBullId})'),
                        subtitle: m.detail != null
                            ? Text('मालक: ${m.detail!.ownerName ?? ''}\n'
                                'मोबाईल: ${m.detail!.mobile ?? '—'}\n'
                                'पत्ता: ${m.detail!.address ?? ''}')
                            : Text(premium ? 'तपशील लोड होत आहे' : 'संपूर्ण माहितीसाठी सदस्यता घ्या'),
                        isThreeLine: true,
                      ),
                    );
                  },
                ),
    );
  }
}
