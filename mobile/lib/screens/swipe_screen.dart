import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../providers/app_state.dart';
import '../services/analytics_service.dart';
import '../services/contact_actions.dart';
import '../widgets/bull_card_view.dart';
import '../widgets/report_dialog.dart';

/// जोडीदार शोध — Tinder सारखे कार्ड स्वाइप.
class SwipeScreen extends StatefulWidget {
  const SwipeScreen({super.key});

  @override
  State<SwipeScreen> createState() => _SwipeScreenState();
}

class _SwipeScreenState extends State<SwipeScreen> {
  List<BullCard> _deck = [];
  int _index = 0;
  bool _loading = true;
  int? _viewerBullId;

  @override
  void initState() {
    super.initState();
    _pickBull();
  }

  Future<void> _pickBull() async {
    final app = context.read<AppState>();
    try {
      final bulls = (await app.api.get('/api/bulls/mine')) as List;
      if (bulls.isEmpty) {
        setState(() => _loading = false);
        return;
      }
      _viewerBullId = bulls.first['id'];
      await _loadDeck();
    } catch (e) {
      setState(() => _loading = false);
      _snack(e.toString());
    }
  }

  Future<void> _loadDeck() async {
    final app = context.read<AppState>();
    try {
      final data = await app.api.get('/api/matching/deck?viewerBullId=$_viewerBullId');
      setState(() {
        _deck = ((data['cards'] ?? []) as List).map((e) => BullCard.fromJson(e)).toList();
        _index = 0;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      _snack(e.toString());
    }
  }

  Future<void> _swipe(bool liked) async {
    if (_index >= _deck.length) return;
    final card = _deck[_index];
    try {
      final res = await context.read<AppState>().api.post('/api/matching/swipe', {
        'fromBullId': _viewerBullId,
        'toBullId': card.id,
        'liked': liked,
      });
      final result = SwipeResult.fromJson(res);
      AnalyticsService.log('swipe', {'liked': liked ? 1 : 0});
      if (result.matched && mounted) {
        AnalyticsService.log('match');
        _showMatchDialog(result);
      }
    } catch (e) {
      _snack(e.toString());
    }
    setState(() => _index++);
  }

  void _showMatchDialog(SwipeResult r) {
    final t = AppLocalizations.of(context);
    final d = r.detail;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Row(children: [
          Icon(Icons.celebration, color: Colors.orange), SizedBox(width: 8),
          Text('जोडी जमली!'),
        ]),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(d == null
                  ? 'दोघांची पसंती जुळली. संपूर्ण माहिती व संपर्कासाठी सदस्यता घ्या.'
                  : 'मालक: ${d.ownerName ?? ''}\n'
                    'मोबाईल: ${d.mobile ?? t.t('contact_unavailable')}\n'
                    'पत्ता: ${d.address ?? ''}'),
              if (d != null) ...[
                const SizedBox(height: 12),
                Row(children: [
                  IconButton(
                    icon: const Icon(Icons.call, color: Colors.green),
                    tooltip: t.t('call'),
                    onPressed: () => ContactActions.call(context, d.mobile),
                  ),
                  IconButton(
                    icon: const Icon(Icons.map, color: Colors.blue),
                    tooltip: t.t('map'),
                    onPressed: () => ContactActions.openMap(context, d.exactLat, d.exactLng),
                  ),
                  IconButton(
                    icon: const Icon(Icons.share, color: Colors.teal),
                    tooltip: t.t('share'),
                    onPressed: () => ContactActions.share(context,
                        'बैलगाडा जोडी — जोडी जमली! बैल #${d.id}'),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.flag_outlined, color: Colors.grey, size: 20),
                    tooltip: t.t('report'),
                    onPressed: () => showReportDialog(context, 'BULL', d.id),
                  ),
                ]),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(t.t('cancel'))),
        ],
      ),
    );
  }

  void _snack(String msg) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    Widget body;
    if (_loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (_viewerBullId == null) {
      body = const Center(child: Text('आधी "माझे बैल" मध्ये बैल जोडा.'));
    } else if (_index >= _deck.length) {
      body = const Center(child: Text('सध्या नवीन जोडीदार नाहीत.'));
    } else {
      final card = _deck[_index];
      body = Stack(
        alignment: Alignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
            child: Dismissible(
              key: ValueKey(card.id),
              onDismissed: (dir) => _swipe(dir == DismissDirection.startToEnd),
              background: _bg(Colors.green, Icons.favorite, Alignment.centerLeft),
              secondaryBackground: _bg(Colors.red, Icons.close, Alignment.centerRight),
              child: BullCardView(card: card),
            ),
          ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(t.t('find_pair'))),
      body: body,
      bottomNavigationBar: (_index < _deck.length && _viewerBullId != null)
          ? Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _circleBtn(Colors.red, Icons.close, () => _swipe(false)),
                  _circleBtn(Colors.green, Icons.favorite, () => _swipe(true)),
                ],
              ),
            )
          : null,
    );
  }

  Widget _bg(Color color, IconData icon, Alignment align) => Container(
        decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(18)),
        alignment: align,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Icon(icon, color: color, size: 48),
      );

  Widget _circleBtn(Color color, IconData icon, VoidCallback onTap) => Material(
        color: color,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Padding(padding: const EdgeInsets.all(16), child: Icon(icon, color: Colors.white, size: 32)),
        ),
      );
}
