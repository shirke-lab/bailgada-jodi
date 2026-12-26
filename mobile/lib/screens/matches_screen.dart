import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../providers/app_state.dart';
import '../services/contact_actions.dart';
import '../widgets/report_dialog.dart';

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
                    final d = m.detail;
                    return Card(
                      margin: const EdgeInsets.all(12),
                      child: Column(
                        children: [
                          ListTile(
                            leading: const Icon(Icons.favorite, color: Colors.red, size: 36),
                            title: Text('जोडी जमली! (बैल #${m.otherBullId})'),
                            subtitle: d != null
                                ? Text('मालक: ${d.ownerName ?? ''}\n'
                                    'मोबाईल: ${d.mobile ?? t.t('contact_unavailable')}\n'
                                    'पत्ता: ${d.address ?? ''}')
                                : Text(premium ? 'तपशील लोड होत आहे' : 'संपूर्ण माहितीसाठी सदस्यता घ्या'),
                            isThreeLine: true,
                          ),
                          if (d != null)
                            OverflowBar(
                              alignment: MainAxisAlignment.end,
                              children: [
                                TextButton.icon(
                                  icon: const Icon(Icons.call),
                                  label: Text(t.t('call')),
                                  onPressed: () => ContactActions.call(context, d.mobile),
                                ),
                                TextButton.icon(
                                  icon: const Icon(Icons.map),
                                  label: Text(t.t('map')),
                                  onPressed: () =>
                                      ContactActions.openMap(context, d.exactLat, d.exactLng),
                                ),
                                TextButton.icon(
                                  icon: const Icon(Icons.share),
                                  label: Text(t.t('share')),
                                  onPressed: () => ContactActions.share(context, _shareText(m)),
                                ),
                              ],
                            ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              icon: const Icon(Icons.flag_outlined, size: 18, color: Colors.grey),
                              label: Text(t.t('report'), style: const TextStyle(color: Colors.grey)),
                              onPressed: () => showReportDialog(context, 'BULL', m.otherBullId),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }

  String _shareText(MatchView m) {
    final d = m.detail;
    final b = StringBuffer('बैलगाडा जोडी — जोडी जमली!\nबैल #${m.otherBullId}');
    if (d?.ownerName != null) b.write('\nमालक: ${d!.ownerName}');
    if (d?.mobile != null) b.write('\nमोबाईल: ${d!.mobile}');
    if (d?.address != null) b.write('\nपत्ता: ${d!.address}');
    return b.toString();
  }
}
