import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../providers/app_state.dart';
import '../services/api_client.dart';

const int _maxPhotos = 3;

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

  /// नवीन बैल जोडणे / असलेला बैल बदलणे — पूर्ण पानावर उघडते.
  Future<void> _openForm({Map<String, dynamic>? existing}) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => BullFormScreen(existing: existing)),
    );
    if (saved == true) await _load();
  }

  Future<void> _addPhotos(int bullId, int existingCount) async {
    final remaining = _maxPhotos - existingCount;
    if (remaining <= 0) {
      _snack('जास्तीत जास्त $_maxPhotos फोटो');
      return;
    }
    final files = await _pickPhotos(context, remaining);
    if (files.isEmpty) return;
    final app = context.read<AppState>();
    try {
      await _uploadBullPhotos(app, bullId, files);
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

  void _snack(String m) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(t.t('my_bulls'))),
      floatingActionButton: FloatingActionButton(
          onPressed: () => _openForm(), child: const Icon(Icons.add)),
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
                        subtitle: Text('वय ${b['age']} • ${b['side'] == 'LEFT' ? 'डावी' : 'उजवी'} • फोटो ${photos.length}/$_maxPhotos'
                            '${b['showNumber'] == true ? ' • नंबर दिसतो' : ''}'),
                        trailing: PopupMenuButton<String>(
                          onSelected: (v) {
                            if (v == 'photo') _addPhotos(b['id'] as int, photos.length);
                            if (v == 'edit') _openForm(existing: b);
                            if (v == 'delete') _deleteBull(b['id'] as int);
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

/// बैल जोडणे/बदलणे — पूर्ण पान. वरच्या डाव्या कोपऱ्यात back arrow (AppBar स्वयंचलित).
class BullFormScreen extends StatefulWidget {
  final Map<String, dynamic>? existing;
  const BullFormScreen({super.key, this.existing});

  @override
  State<BullFormScreen> createState() => _BullFormScreenState();
}

class _BullFormScreenState extends State<BullFormScreen> {
  late final TextEditingController _name;
  late final TextEditingController _age;
  late final TextEditingController _color;
  late final TextEditingController _district;
  late final TextEditingController _taluka;
  String _side = 'LEFT';
  String _type = 'AADAT';
  bool _showNumber = false;
  late final List<String> _existingPhotos;
  final List<XFile> _picked = [];
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _name = TextEditingController(text: e?['name']?.toString() ?? '');
    _age = TextEditingController(text: e?['age']?.toString() ?? '3');
    _color = TextEditingController(text: e?['color']?.toString() ?? '');
    _district = TextEditingController(text: e?['district']?.toString() ?? '');
    _taluka = TextEditingController(text: e?['taluka']?.toString() ?? '');
    _side = e?['side']?.toString() ?? 'LEFT';
    _type = e?['type']?.toString() ?? 'AADAT';
    _showNumber = e?['showNumber'] == true;
    _existingPhotos = ((e?['photos'] ?? []) as List)
        .map((p) => (p as Map)['url']?.toString())
        .whereType<String>()
        .toList();
  }

  @override
  void dispose() {
    _name.dispose();
    _age.dispose();
    _color.dispose();
    _district.dispose();
    _taluka.dispose();
    super.dispose();
  }

  Future<void> _pickPhotos() async {
    final remaining = _maxPhotos - (_existingPhotos.length + _picked.length);
    if (remaining <= 0) return;
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (sheetCtx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            leading: const Icon(Icons.camera_alt),
            title: const Text('कॅमेऱ्याने फोटो घ्या'),
            onTap: () => Navigator.pop(sheetCtx, ImageSource.camera),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library),
            title: const Text('गॅलरीतून निवडा'),
            onTap: () => Navigator.pop(sheetCtx, ImageSource.gallery),
          ),
        ]),
      ),
    );
    if (source == null) return;
    final picker = ImagePicker();
    try {
      if (source == ImageSource.camera) {
        final f = await picker.pickImage(source: ImageSource.camera, imageQuality: 70);
        if (f != null) setState(() => _picked.add(f));
      } else {
        final files = await picker.pickMultiImage(imageQuality: 70);
        setState(() => _picked.addAll(files.take(remaining)));
      }
    } catch (e) {
      _snack('फोटो निवडता आला नाही: $e');
    }
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final body = {
      'name': _name.text.trim(),
      'age': int.tryParse(_age.text) ?? 0,
      'color': _color.text.trim(),
      'side': _side,
      'type': _type,
      'district': _district.text.trim(),
      'taluka': _taluka.text.trim(),
      'showNumber': _showNumber,
    };
    final app = context.read<AppState>();
    try {
      int bullId;
      if (widget.existing == null) {
        final res = await app.api.post('/api/bulls', body) as Map;
        bullId = res['id'] as int;
      } else {
        bullId = widget.existing!['id'] as int;
        await app.api.put('/api/bulls/$bullId', body);
      }
      if (_picked.isNotEmpty) {
        await _uploadBullPhotos(app, bullId, _picked);
      }
      _snack(widget.existing == null ? 'बैल जोडला' : 'बैल बदलला');
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      _snack(e.toString());
      if (mounted) setState(() => _saving = false);
    }
  }

  void _snack(String m) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  @override
  Widget build(BuildContext context) {
    final total = _existingPhotos.length + _picked.length;
    return Scaffold(
      appBar: AppBar(title: Text(widget.existing == null ? 'नवीन बैल' : 'बैल बदला')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          TextField(controller: _name, decoration: const InputDecoration(labelText: 'नाव')),
          const SizedBox(height: 12),
          TextField(controller: _age, keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'वय')),
          const SizedBox(height: 12),
          TextField(controller: _color, decoration: const InputDecoration(labelText: 'रंग')),
          const SizedBox(height: 12),
          TextField(controller: _district, decoration: const InputDecoration(labelText: 'जिल्हा')),
          const SizedBox(height: 12),
          TextField(controller: _taluka, decoration: const InputDecoration(labelText: 'तालुका')),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _side, decoration: const InputDecoration(labelText: 'बाजू'),
            items: const [
              DropdownMenuItem(value: 'LEFT', child: Text('डावी')),
              DropdownMenuItem(value: 'RIGHT', child: Text('उजवी')),
            ],
            onChanged: (v) => setState(() => _side = v!),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _type, decoration: const InputDecoration(labelText: 'प्रकार'),
            items: const [
              DropdownMenuItem(value: 'AADAT', child: Text('आदत')),
              DropdownMenuItem(value: 'DUSA', child: Text('दुसा')),
              DropdownMenuItem(value: 'KHOND', child: Text('खोंड')),
            ],
            onChanged: (v) => setState(() => _type = v!),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('नंबर दाखवण्यास संमती'),
            value: _showNumber,
            onChanged: (v) => setState(() => _showNumber = v),
          ),
          const SizedBox(height: 8),
          Text('फोटो (कमाल $_maxPhotos) • $total/$_maxPhotos',
              style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerLeft,
            child: Wrap(spacing: 8, runSpacing: 8, children: [
              for (final u in _existingPhotos) _Thumb(NetworkImage(u)),
              for (final f in _picked) _Thumb(FileImage(File(f.path))),
              if (total < _maxPhotos)
                InkWell(
                  onTap: _pickPhotos,
                  child: Container(
                    width: 64, height: 64,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.add_a_photo),
                  ),
                ),
            ]),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(height: 22, width: 22,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Text('जतन'),
          ),
        ]),
      ),
    );
  }
}

/// कॅमेरा किंवा गॅलरी — जास्तीत जास्त [remaining] फोटो निवडण्यासाठी खालील पत्रा.
Future<List<XFile>> _pickPhotos(BuildContext ctx, int remaining) async {
  if (remaining <= 0) return [];
  final source = await showModalBottomSheet<ImageSource>(
    context: ctx,
    builder: (sheetCtx) => SafeArea(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        ListTile(
          leading: const Icon(Icons.camera_alt),
          title: const Text('कॅमेऱ्याने फोटो घ्या'),
          onTap: () => Navigator.pop(sheetCtx, ImageSource.camera),
        ),
        ListTile(
          leading: const Icon(Icons.photo_library),
          title: const Text('गॅलरीतून निवडा'),
          onTap: () => Navigator.pop(sheetCtx, ImageSource.gallery),
        ),
      ]),
    ),
  );
  if (source == null) return [];
  final picker = ImagePicker();
  try {
    if (source == ImageSource.camera) {
      final f = await picker.pickImage(source: ImageSource.camera, imageQuality: 70);
      return f == null ? [] : [f];
    }
    final files = await picker.pickMultiImage(imageQuality: 70);
    return files.take(remaining).toList();
  } catch (_) {
    return [];
  }
}

/// निवडलेले फोटो सर्व्हरवर पाठवणे.
Future<void> _uploadBullPhotos(AppState app, int bullId, List<XFile> files) async {
  final req = http.MultipartRequest(
      'POST', Uri.parse('${ApiClient.baseUrl}/api/bulls/$bullId/photos'));
  req.headers['Authorization'] = 'Bearer ${app.store.accessToken ?? ''}';
  for (final f in files) {
    req.files.add(await http.MultipartFile.fromPath('files', f.path));
  }
  final res = await req.send();
  if (res.statusCode >= 300) {
    final body = await res.stream.bytesToString();
    final decoded = jsonDecode(body);
    throw ApiException(res.statusCode,
        (decoded is Map ? decoded['message'] : 'फोटो अपलोड अयशस्वी').toString());
  }
}

/// ६४x६४ फोटो थंबनेल.
class _Thumb extends StatelessWidget {
  final ImageProvider image;
  const _Thumb(this.image);

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image(image: image, width: 64, height: 64, fit: BoxFit.cover),
      );
}
