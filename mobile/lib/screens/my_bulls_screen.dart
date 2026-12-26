import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../providers/app_state.dart';
import '../services/api_client.dart';

/// माझे बैल — जोडणे, पाहणे व फोटो (१ ते ३).
class MyBullsScreen extends StatefulWidget {
  const MyBullsScreen({super.key});

  @override
  State<MyBullsScreen> createState() => _MyBullsScreenState();
}

class _MyBullsScreenState extends State<MyBullsScreen> {
  List<dynamic> _bulls = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await context.read<AppState>().api.get('/api/bulls/mine');
      setState(() { _bulls = data as List; _loading = false; });
    } catch (e) {
      setState(() => _loading = false);
      _snack(e.toString());
    }
  }

  Future<void> _bullDialog({Map<String, dynamic>? existing}) async {
    final name = TextEditingController(text: existing?['name']?.toString() ?? '');
    final age = TextEditingController(text: existing?['age']?.toString() ?? '3');
    final color = TextEditingController(text: existing?['color']?.toString() ?? '');
    final district = TextEditingController(text: existing?['district']?.toString() ?? '');
    final taluka = TextEditingController(text: existing?['taluka']?.toString() ?? '');
    final village = TextEditingController(text: existing?['village']?.toString() ?? '');
    String side = existing?['side']?.toString() ?? 'LEFT';
    String type = existing?['type']?.toString() ?? 'AADAT';
    bool showNumber = existing?['showNumber'] ?? false;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: Text(existing == null ? 'नवीन बैल' : 'बैल बदला'),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextField(controller: name, decoration: const InputDecoration(labelText: 'नाव')),
              TextField(controller: age, keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'वय')),
              TextField(controller: color, decoration: const InputDecoration(labelText: 'रंग')),
              TextField(controller: district, decoration: const InputDecoration(labelText: 'जिल्हा')),
              TextField(controller: taluka, decoration: const InputDecoration(labelText: 'तालुका')),
              TextField(controller: village, decoration: const InputDecoration(labelText: 'गाव')),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: side, decoration: const InputDecoration(labelText: 'बाजू'),
                items: const [
                  DropdownMenuItem(value: 'LEFT', child: Text('डावी')),
                  DropdownMenuItem(value: 'RIGHT', child: Text('उजवी')),
                ],
                onChanged: (v) => setD(() => side = v!),
              ),
              DropdownButtonFormField<String>(
                value: type, decoration: const InputDecoration(labelText: 'प्रकार'),
                items: const [
                  DropdownMenuItem(value: 'AADAT', child: Text('आदत')),
                  DropdownMenuItem(value: 'DUSA', child: Text('दुसा')),
                  DropdownMenuItem(value: 'KHOND', child: Text('खोंड')),
                ],
                onChanged: (v) => setD(() => type = v!),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('नंबर दाखवण्यास संमती'),
                value: showNumber,
                onChanged: (v) => setD(() => showNumber = v),
              ),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('रद्द')),
            ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('जतन')),
          ],
        ),
      ),
    );

    if (ok != true) return;
    final body = {
      'name': name.text.trim(),
      'age': int.tryParse(age.text) ?? 0,
      'color': color.text.trim(),
      'side': side,
      'type': type,
      'district': district.text.trim(),
      'taluka': taluka.text.trim(),
      'village': village.text.trim(),
      'showNumber': showNumber,
    };
    final api = context.read<AppState>().api;
    try {
      if (existing == null) {
        await api.post('/api/bulls', body);
      } else {
        await api.put('/api/bulls/${existing['id']}', body);
      }
      await _load();
    } catch (e) {
      _snack(e.toString());
    }
  }

  Future<void> _deleteBull(int bullId) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('बैल काढायचा?'),
        content: const Text('हा बैल व त्याचे फोटो काढले जातील.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('नाही')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('हो, काढा')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await context.read<AppState>().api.delete('/api/bulls/$bullId');
      await _load();
    } catch (e) {
      _snack(e.toString());
    }
  }

  Future<void> _addPhotos(int bullId) async {
    final picker = ImagePicker();
    final files = await picker.pickMultiImage(imageQuality: 70);
    if (files.isEmpty) return;
    final app = context.read<AppState>();
    try {
      final req = http.MultipartRequest(
        'POST', Uri.parse('${ApiClient.baseUrl}/api/bulls/$bullId/photos'));
      req.headers['Authorization'] = 'Bearer ${app.store.accessToken ?? ''}';
      for (final f in files.take(3)) {
        req.files.add(await http.MultipartFile.fromPath('files', f.path));
      }
      final res = await req.send();
      if (res.statusCode >= 300) {
        final body = await res.stream.bytesToString();
        throw ApiException(res.statusCode, jsonDecode(body)['message'] ?? 'अपलोड अयशस्वी');
      }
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
      appBar: AppBar(title: Text(t.t('my_bulls'))),
      floatingActionButton: FloatingActionButton(
          onPressed: () => _bullDialog(), child: const Icon(Icons.add)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _bulls.isEmpty
              ? const Center(child: Text('अजून बैल जोडलेले नाहीत.'))
              : ListView.builder(
                  itemCount: _bulls.length,
                  itemBuilder: (_, i) {
                    final b = _bulls[i] as Map<String, dynamic>;
                    final photos = (b['photos'] ?? []) as List;
                    return Card(
                      margin: const EdgeInsets.all(12),
                      child: ListTile(
                        leading: photos.isNotEmpty && photos.first['url'] != null
                            ? Image.network(photos.first['url'], width: 56, height: 56, fit: BoxFit.cover)
                            : const Icon(Icons.pets, size: 40),
                        title: Text(b['name']),
                        subtitle: Text('वय ${b['age']} • ${b['side'] == 'LEFT' ? 'डावी' : 'उजवी'} • फोटो ${photos.length}/3'
                            '${b['showNumber'] == true ? ' • नंबर दिसतो' : ''}'),
                        trailing: PopupMenuButton<String>(
                          onSelected: (v) {
                            if (v == 'photo') _addPhotos(b['id']);
                            if (v == 'edit') _bullDialog(existing: b);
                            if (v == 'delete') _deleteBull(b['id']);
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(value: 'photo', child: Text('फोटो जोडा')),
                            PopupMenuItem(value: 'edit', child: Text('बदला')),
                            PopupMenuItem(value: 'delete', child: Text('काढा')),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
