import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../providers/app_state.dart';

/// Admin पॅनेल — अहवाल, प्रीमियम, ब्लॉक, घोषणा, स्पर्धा.
class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  AdminReport? _report;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadReport();
  }

  Future<void> _loadReport() async {
    try {
      final data = await context.read<AppState>().api.get('/api/admin/reports');
      setState(() { _report = AdminReport.fromJson(data); _loading = false; });
    } catch (e) {
      setState(() => _loading = false);
      _snack(e.toString());
    }
  }

  void _snack(String m) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  Future<void> _grantPremium() async {
    final userId = TextEditingController();
    final days = TextEditingController(text: '31');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('प्रीमियम देणे'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: userId, keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'युजर ID')),
          TextField(controller: days, keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'दिवस')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('रद्द')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('द्या')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await context.read<AppState>().api.post('/api/admin/premium', {
        'userId': int.parse(userId.text),
        'days': int.parse(days.text),
      });
      _snack('प्रीमियम दिले');
    } catch (e) {
      _snack(e.toString());
    }
  }

  Future<void> _announce() async {
    final title = TextEditingController();
    final body = TextEditingController();
    bool notifyAll = true;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: const Text('घोषणा'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: title, decoration: const InputDecoration(labelText: 'शीर्षक')),
            TextField(controller: body, decoration: const InputDecoration(labelText: 'मजकूर')),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('सर्वांना नोटिफिकेशन'),
              value: notifyAll,
              onChanged: (v) => setD(() => notifyAll = v),
            ),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('रद्द')),
            ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('प्रकाशित')),
          ],
        ),
      ),
    );
    if (ok != true) return;
    try {
      await context.read<AppState>().api.post('/api/admin/announcements',
          {'title': title.text, 'body': body.text, 'notifyAllUsers': notifyAll});
      _snack('घोषणा प्रकाशित');
    } catch (e) {
      _snack(e.toString());
    }
  }

  Future<void> _addCompetition() async {
    final title = TextEditingController();
    final venue = TextEditingController();
    final district = TextEditingController();
    final date = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('नवीन स्पर्धा'),
        content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: title, decoration: const InputDecoration(labelText: 'नाव')),
          TextField(controller: venue, decoration: const InputDecoration(labelText: 'ठिकाण')),
          TextField(controller: district, decoration: const InputDecoration(labelText: 'जिल्हा')),
          TextField(controller: date, decoration: const InputDecoration(labelText: 'तारीख (YYYY-MM-DD)')),
        ])),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('रद्द')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('जोडा')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await context.read<AppState>().api.post('/api/admin/competitions', {
        'title': title.text, 'venue': venue.text,
        'district': district.text, 'eventDate': date.text,
      });
      _snack('स्पर्धा जोडली');
    } catch (e) {
      _snack(e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadReport,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (_report != null) _reportCard(_report!),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                      onPressed: _grantPremium,
                      icon: const Icon(Icons.workspace_premium), label: const Text('प्रीमियम देणे')),
                  const SizedBox(height: 8),
                  ElevatedButton.icon(
                      onPressed: _announce,
                      icon: const Icon(Icons.campaign), label: const Text('घोषणा पाठवा')),
                  const SizedBox(height: 8),
                  ElevatedButton.icon(
                      onPressed: _addCompetition,
                      icon: const Icon(Icons.emoji_events), label: const Text('स्पर्धा जोडा')),
                ],
              ),
            ),
    );
  }

  Widget _reportCard(AdminReport r) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('अहवाल', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              _row('एकूण युजर', r.totalUsers),
              _row('नवीन (३० दिवस)', r.newUsers30d),
              _row('प्रीमियम युजर', r.premiumUsers),
              _row('पसंत', r.likes),
              _row('नापसंत', r.dislikes),
              _row('संपर्क', r.contacts),
              _row('पेज दृश्ये', r.pageViews),
              _row('आजचे यशस्वी पेमेंट', r.paymentsSuccessToday),
              _row('आजचे अयशस्वी प्रयत्न', r.paymentsFailedToday),
            ],
          ),
        ),
      );

  Widget _row(String label, num value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [Text(label), Text('$value', style: const TextStyle(fontWeight: FontWeight.bold))]),
      );
}
