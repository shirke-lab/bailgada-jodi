import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../providers/app_state.dart';
import '../services/contact_actions.dart';
import '../theme/app_theme.dart';

/// खरेदी-विक्री — सर्वांना फोटो/किंमत/वय/प्रकार; सब्सक्राइबरला संपर्क.
/// ॲपमधून पैसे घेतले जात नाहीत.
class SaleScreen extends StatefulWidget {
  const SaleScreen({super.key});

  @override
  State<SaleScreen> createState() => _SaleScreenState();
}

class _SaleScreenState extends State<SaleScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 2, vsync: this);
  List<SaleItem> _browse = [];
  List<SaleItem> _mine = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final api = context.read<AppState>().api;
    try {
      final b = await api.get('/api/sales') as List;
      final m = await api.get('/api/sales/mine') as List;
      setState(() {
        _browse = b.map((e) => SaleItem.fromJson(e)).toList();
        _mine = m.map((e) => SaleItem.fromJson(e)).toList();
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      _snack(e.toString());
    }
  }

  /// नवीन विक्री-जाहिरात — पूर्ण पानावर उघडते (वरच्या डाव्या कोपऱ्यात back arrow).
  Future<void> _create() async {
    final api = context.read<AppState>().api;
    List<dynamic> bulls;
    try {
      bulls = await api.get('/api/bulls/mine') as List;
    } catch (e) {
      _snack(e.toString());
      return;
    }
    if (bulls.isEmpty) {
      _snack('आधी "माझे बैल" मध्ये बैल जोडा');
      return;
    }
    final created = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => SaleFormScreen(bulls: bulls)),
    );
    if (created == true) {
      _snack('जाहिरात Admin मंजुरीसाठी पाठवली');
      await _load();
      _tabs.animateTo(1);
    }
  }

  Future<void> _markSold(SaleItem item, bool sold) async {
    try {
      await context.read<AppState>().api.post('/api/sales/${item.id}/sold?sold=$sold');
      await _load();
    } catch (e) {
      _snack(e.toString());
    }
  }

  Future<void> _delete(SaleItem item) async {
    try {
      await context.read<AppState>().api.delete('/api/sales/${item.id}');
      await _load();
    } catch (e) {
      _snack(e.toString());
    }
  }

  void _snack(String m) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(t.t('sale')),
        bottom: TabBar(controller: _tabs, tabs: const [
          Tab(text: 'उपलब्ध'), Tab(text: 'माझ्या'),
        ]),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _create,
        icon: const Icon(Icons.sell),
        label: const Text('जाहिरात'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(controller: _tabs, children: [
              _browseTab(),
              _mineTab(),
            ]),
    );
  }

  Widget _browseTab() {
    if (_browse.isEmpty) return const Center(child: Text('सध्या विक्रीसाठी बैल नाहीत.'));
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        itemCount: _browse.length,
        itemBuilder: (_, i) => _card(_browse[i]),
      ),
    );
  }

  Widget _mineTab() {
    if (_mine.isEmpty) return const Center(child: Text('अजून जाहिरात केलेली नाही.'));
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        itemCount: _mine.length,
        itemBuilder: (_, i) {
          final item = _mine[i];
          return Card(
            margin: const EdgeInsets.all(12),
            child: ListTile(
              leading: _thumb(item),
              title: Text(item.card == null ? 'बैल #${item.id}' : item.card!.priceText),
              subtitle: Text(_statusText(item.status) +
                  (item.card?.sold == true ? ' • विकला गेला' : '')),
              trailing: PopupMenuButton<String>(
                onSelected: (v) {
                  if (v == 'sold') _markSold(item, true);
                  if (v == 'available') _markSold(item, false);
                  if (v == 'delete') _delete(item);
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'sold', child: Text('विकला गेला')),
                  PopupMenuItem(value: 'available', child: Text('पुन्हा उपलब्ध')),
                  PopupMenuItem(value: 'delete', child: Text('काढा')),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _card(SaleItem item) {
    final card = item.card;
    final detail = item.detail;
    return Card(
      margin: const EdgeInsets.all(12),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: 200, child: _photo(card)),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(card?.priceText ?? '',
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold,
                            color: AppTheme.maroon)),
                    if (card?.approxDistanceKm != null)
                      Chip(label: Text('~${card!.approxDistanceKm} किमी'),
                          backgroundColor: AppTheme.cream),
                  ],
                ),
                if (card != null)
                  Text('वय ${card.age} • ${card.type} • ${card.side == 'LEFT' ? 'डावी' : 'उजवी'}'),
                const SizedBox(height: 6),
                if (detail != null) ...[
                  Text('मालक: ${detail.ownerName ?? ''}'),
                  Text('मोबाईल: ${detail.mobile ?? 'संमती नाही'}'),
                  Text('पत्ता: ${detail.address ?? ''} ${detail.road ?? ''}'),
                  const SizedBox(height: 6),
                  Row(children: [
                    IconButton(
                      icon: const Icon(Icons.call, color: Colors.green),
                      onPressed: () => ContactActions.call(context, detail.mobile),
                    ),
                    IconButton(
                      icon: const Icon(Icons.map, color: Colors.blue),
                      onPressed: () => ContactActions.openMap(context, detail.exactLat, detail.exactLng),
                    ),
                  ]),
                ] else
                  const Text('संपर्क व नाव पाहण्यासाठी सदस्यता घ्या.',
                      style: TextStyle(color: Colors.black54)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _thumb(SaleItem item) {
    final url = item.card?.photos.isNotEmpty == true ? item.card!.photos.first.url : null;
    if (url == null) return const Icon(Icons.pets, size: 40);
    return SizedBox(width: 56, height: 56,
        child: CachedNetworkImage(imageUrl: url, fit: BoxFit.cover));
  }

  Widget _photo(SaleCard? card) {
    final url = card != null && card.photos.isNotEmpty ? card.photos.first.url : null;
    if (url == null) {
      return Container(color: Colors.grey.shade200,
          child: const Icon(Icons.pets, size: 72, color: AppTheme.maroon));
    }
    return CachedNetworkImage(
      imageUrl: url, fit: BoxFit.cover,
      placeholder: (_, __) => Container(color: Colors.grey.shade200),
      errorWidget: (_, __, ___) => const Icon(Icons.broken_image),
    );
  }

  String _statusText(String s) {
    switch (s) {
      case 'APPROVED': return 'मंजूर';
      case 'REJECTED': return 'नाकारली';
      default: return 'मंजुरीच्या प्रतीक्षेत';
    }
  }
}

/// नवीन विक्री-जाहिरात — पूर्ण पान. वरच्या डाव्या कोपऱ्यात back arrow (AppBar स्वयंचलित).
class SaleFormScreen extends StatefulWidget {
  final List<dynamic> bulls;
  const SaleFormScreen({super.key, required this.bulls});

  @override
  State<SaleFormScreen> createState() => _SaleFormScreenState();
}

class _SaleFormScreenState extends State<SaleFormScreen> {
  late int _bullId;
  final _price = TextEditingController();
  final _road = TextEditingController();
  final _note = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _bullId = widget.bulls.first['id'] as int;
  }

  @override
  void dispose() {
    _price.dispose();
    _road.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() => _saving = true);
    final rupees = double.tryParse(_price.text.trim()) ?? 0;
    try {
      await context.read<AppState>().api.post('/api/sales', {
        'bullId': _bullId,
        'pricePaise': (rupees * 100).round(),
        'road': _road.text.trim(),
        'note': _note.text.trim(),
      });
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('नवीन विक्री-जाहिरात')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          DropdownButtonFormField<int>(
            value: _bullId,
            decoration: const InputDecoration(labelText: 'बैल'),
            items: widget.bulls
                .map((b) => DropdownMenuItem<int>(
                      value: b['id'] as int,
                      child: Text('${b['name']} (वय ${b['age']})'),
                    ))
                .toList(),
            onChanged: (v) => setState(() => _bullId = v!),
          ),
          const SizedBox(height: 12),
          TextField(controller: _price, keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'किंमत (₹)')),
          const SizedBox(height: 12),
          TextField(controller: _road, decoration: const InputDecoration(labelText: 'रस्ता')),
          const SizedBox(height: 12),
          TextField(controller: _note, decoration: const InputDecoration(labelText: 'टिप्पणी (पर्यायी)')),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _saving ? null : _send,
            child: _saving
                ? const SizedBox(height: 22, width: 22,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Text('पाठवा'),
          ),
        ]),
      ),
    );
  }
}
