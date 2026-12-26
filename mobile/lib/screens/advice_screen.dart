import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../providers/app_state.dart';

/// डॉक्टर सल्ले / आरोग्य टिप्स — सर्व मालक वाचू शकतात; डॉक्टर जोडू शकतात.
class AdviceScreen extends StatefulWidget {
  const AdviceScreen({super.key});

  @override
  State<AdviceScreen> createState() => _AdviceScreenState();
}

class _AdviceScreenState extends State<AdviceScreen> {
  List<DoctorAdvice> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await context.read<AppState>().api.get('/api/public/advice') as List;
      setState(() {
        _items = data.map((e) => DoctorAdvice.fromJson(e)).toList();
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      _snack(e.toString());
    }
  }

  Future<void> _add() async {
    final title = TextEditingController();
    final body = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('नवीन सल्ला'),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: title, decoration: const InputDecoration(labelText: 'शीर्षक')),
            TextField(controller: body, maxLines: 4,
                decoration: const InputDecoration(labelText: 'सल्ला / माहिती')),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('रद्द')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('प्रकाशित')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await context.read<AppState>().api.post('/api/doctor/advice',
          {'title': title.text.trim(), 'body': body.text.trim()});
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
    final isDoctor = context.watch<AppState>().role == 'DOCTOR';
    return Scaffold(
      appBar: AppBar(title: Text(t.t('advice'))),
      floatingActionButton: isDoctor
          ? FloatingActionButton(onPressed: _add, child: const Icon(Icons.add))
          : null,
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _items.isEmpty
              ? const Center(child: Text('सध्या सल्ले उपलब्ध नाहीत.'))
              : ListView.builder(
                  itemCount: _items.length,
                  itemBuilder: (_, i) {
                    final a = _items[i];
                    return Card(
                      margin: const EdgeInsets.all(12),
                      child: ListTile(
                        leading: const Icon(Icons.medical_services, color: Colors.teal),
                        title: Text(a.title),
                        subtitle: Text('${a.body}\n— ${a.doctorName ?? 'डॉक्टर'}'),
                        isThreeLine: true,
                      ),
                    );
                  },
                ),
    );
  }
}
