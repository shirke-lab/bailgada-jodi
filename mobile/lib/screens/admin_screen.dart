import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../providers/app_state.dart';

/// Admin पॅनेल — अहवाल, युजर/ब्लॉक, मंजुरी, विक्री मंजुरी, तक्रारी,
/// प्रीमियम, घोषणा, स्पर्धा, प्लॅन व संपर्क अहवाल.
class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  AdminReport? _report;
  List<AdminUser> _users = [];
  List<PendingApproval> _approvals = [];
  List<SaleItem> _sales = [];
  List<UserReport> _reports = [];
  List<ContactLog> _contacts = [];
  List<AdminPlan> _plans = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    final api = context.read<AppState>().api;
    try {
      final results = await Future.wait([
        api.get('/api/admin/reports'),
        api.get('/api/admin/users'),
        api.get('/api/admin/approvals'),
        api.get('/api/admin/sales?status=PENDING'),
        api.get('/api/admin/user-reports?status=OPEN'),
        api.get('/api/admin/contact-logs'),
        api.get('/api/admin/plans'),
      ]);
      setState(() {
        _report = AdminReport.fromJson(results[0] as Map<String, dynamic>);
        _users = (results[1] as List).map((e) => AdminUser.fromJson(e)).toList();
        _approvals = (results[2] as List).map((e) => PendingApproval.fromJson(e)).toList();
        _sales = (results[3] as List).map((e) => SaleItem.fromJson(e)).toList();
        _reports = (results[4] as List).map((e) => UserReport.fromJson(e)).toList();
        _contacts = (results[5] as List).map((e) => ContactLog.fromJson(e)).toList();
        _plans = (results[6] as List).map((e) => AdminPlan.fromJson(e)).toList();
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      _snack(e.toString());
    }
  }

  void _snack(String m) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  // ── प्रीमियम ────────────────────────────────────────────────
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
      await _loadAll();
    } catch (e) {
      _snack(e.toString());
    }
  }

  Future<void> _revokePremium() async {
    final userId = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('प्रीमियम काढणे'),
        content: TextField(controller: userId, keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'युजर ID')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('रद्द')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('काढा')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await context.read<AppState>().api.delete('/api/admin/premium/${userId.text.trim()}');
      _snack('प्रीमियम काढले');
      await _loadAll();
    } catch (e) {
      _snack(e.toString());
    }
  }

  // ── युजर ब्लॉक ──────────────────────────────────────────────
  Future<void> _toggleBlock(AdminUser u) async {
    try {
      await context.read<AppState>().api.post(
          '/api/admin/users/${u.id}/block', {'blocked': !u.blocked});
      _snack(u.blocked ? 'अनब्लॉक केले' : 'ब्लॉक केले');
      await _loadAll();
    } catch (e) {
      _snack(e.toString());
    }
  }

  // ── खाते मंजुरी ─────────────────────────────────────────────
  Future<void> _setApproval(int userId, bool approved) async {
    try {
      await context.read<AppState>().api.post(
          '/api/admin/users/$userId/approval', {'approved': approved});
      _snack(approved ? 'मंजूर केले' : 'मंजुरी रद्द केली');
      await _loadAll();
    } catch (e) {
      _snack(e.toString());
    }
  }

  // ── विक्री मंजुरी ───────────────────────────────────────────
  Future<void> _reviewSale(SaleItem item, bool approved) async {
    try {
      await context.read<AppState>().api.post(
          '/api/admin/sales/${item.id}/approval', {'approved': approved});
      _snack(approved ? 'जाहिरात मंजूर केली' : 'जाहिरात नाकारली');
      await _loadAll();
    } catch (e) {
      _snack(e.toString());
    }
  }

  // ── तक्रार ─────────────────────────────────────────────────
  Future<void> _resolveReport(UserReport r, String status) async {
    try {
      await context.read<AppState>().api.post(
          '/api/admin/user-reports/${r.id}/resolve', {'status': status});
      _snack('तक्रार अद्ययावत केली');
      await _loadAll();
    } catch (e) {
      _snack(e.toString());
    }
  }

  // ── घोषणा ──────────────────────────────────────────────────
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

  // ── स्पर्धा ─────────────────────────────────────────────────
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

  // ── प्लॅन व्यवस्थापन ─────────────────────────────────────────
  Future<void> _planDialog({AdminPlan? existing}) async {
    final code = TextEditingController(text: existing?.code ?? '');
    final title = TextEditingController(text: existing?.title ?? '');
    final price = TextEditingController(
        text: existing == null ? '' : (existing.pricePaise / 100).toStringAsFixed(0));
    final days = TextEditingController(text: existing?.durationDays.toString() ?? '31');
    bool active = existing?.active ?? true;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: Text(existing == null ? 'नवीन प्लॅन' : 'प्लॅन बदला'),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextField(controller: code, enabled: existing == null,
                  decoration: const InputDecoration(labelText: 'कोड (MONTHLY इ.)')),
              TextField(controller: title, decoration: const InputDecoration(labelText: 'शीर्षक')),
              TextField(controller: price, keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'किंमत (₹)')),
              TextField(controller: days, keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'मुदत (दिवस)')),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('सक्रिय'),
                value: active,
                onChanged: (v) => setD(() => active = v),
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
      'code': code.text.trim(),
      'title': title.text.trim(),
      'pricePaise': ((double.tryParse(price.text.trim()) ?? 0) * 100).round(),
      'durationDays': int.tryParse(days.text.trim()) ?? 0,
      'active': active,
    };
    final api = context.read<AppState>().api;
    try {
      if (existing == null) {
        await api.post('/api/admin/plans', body);
      } else {
        await api.put('/api/admin/plans/${existing.id}', body);
      }
      _snack('प्लॅन जतन केला');
      await _loadAll();
    } catch (e) {
      _snack(e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 6,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Admin'),
          bottom: const TabBar(isScrollable: true, tabs: [
            Tab(text: 'अहवाल'),
            Tab(text: 'युजर'),
            Tab(text: 'मंजुरी'),
            Tab(text: 'विक्री'),
            Tab(text: 'तक्रारी'),
            Tab(text: 'संपर्क'),
          ]),
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(children: [
                _reportTab(),
                _usersTab(),
                _approvalsTab(),
                _salesTab(),
                _reportsTab(),
                _contactsTab(),
              ]),
      ),
    );
  }

  // ── अहवाल टॅब ───────────────────────────────────────────────
  Widget _reportTab() => RefreshIndicator(
        onRefresh: _loadAll,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (_report != null) _reportCard(_report!),
            const SizedBox(height: 12),
            ElevatedButton.icon(onPressed: _grantPremium,
                icon: const Icon(Icons.workspace_premium), label: const Text('प्रीमियम देणे')),
            const SizedBox(height: 8),
            ElevatedButton.icon(onPressed: _revokePremium,
                icon: const Icon(Icons.remove_circle_outline), label: const Text('प्रीमियम काढणे')),
            const SizedBox(height: 8),
            ElevatedButton.icon(onPressed: _announce,
                icon: const Icon(Icons.campaign), label: const Text('घोषणा पाठवा')),
            const SizedBox(height: 8),
            ElevatedButton.icon(onPressed: _addCompetition,
                icon: const Icon(Icons.emoji_events), label: const Text('स्पर्धा जोडा')),
            const SizedBox(height: 20),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('सदस्यता प्लॅन', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              TextButton.icon(onPressed: () => _planDialog(),
                  icon: const Icon(Icons.add), label: const Text('नवीन')),
            ]),
            ..._plans.map((p) => Card(
                  child: ListTile(
                    title: Text('${p.title} (${p.code})'),
                    subtitle: Text('₹${(p.pricePaise / 100).toStringAsFixed(0)} • ${p.durationDays} दिवस'
                        '${p.active ? '' : ' • बंद'}'),
                    onTap: () => _planDialog(existing: p),
                  ),
                )),
          ],
        ),
      );

  Widget _reportCard(AdminReport r) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('अहवाल', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              _row('एकूण युजर', r.totalUsers),
              _row('आज नवीन', r.newUsersToday),
              _row('नवीन (३० दिवस)', r.newUsers30d),
              _row('प्रीमियम युजर', r.premiumUsers),
              _row('पसंत', r.likes),
              _row('नापसंत', r.dislikes),
              _row('संपर्क', r.contacts),
              _row('पेज दृश्ये', r.pageViews),
              _row('पेजवरील सरासरी वेळ (से)', r.avgPageSeconds),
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

  // ── युजर टॅब ────────────────────────────────────────────────
  Widget _usersTab() {
    if (_users.isEmpty) return const Center(child: Text('युजर नाहीत.'));
    return RefreshIndicator(
      onRefresh: _loadAll,
      child: ListView.builder(
        itemCount: _users.length,
        itemBuilder: (_, i) {
          final u = _users[i];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: ListTile(
              title: Text('${u.fullName ?? ''} • ${u.mobile}'),
              subtitle: Text('${u.role} • #${u.id}'
                  '${u.approved ? '' : ' • मंजुरी बाकी'}${u.blocked ? ' • ब्लॉक' : ''}'),
              trailing: u.role == 'ADMIN'
                  ? null
                  : IconButton(
                      icon: Icon(u.blocked ? Icons.lock_open : Icons.block,
                          color: u.blocked ? Colors.green : Colors.red),
                      tooltip: u.blocked ? 'अनब्लॉक' : 'ब्लॉक',
                      onPressed: () => _toggleBlock(u),
                    ),
            ),
          );
        },
      ),
    );
  }

  // ── मंजुरी टॅब ──────────────────────────────────────────────
  Widget _approvalsTab() {
    if (_approvals.isEmpty) return const Center(child: Text('मंजुरीच्या प्रतीक्षेत काही नाही.'));
    return RefreshIndicator(
      onRefresh: _loadAll,
      child: ListView.builder(
        itemCount: _approvals.length,
        itemBuilder: (_, i) {
          final a = _approvals[i];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: ListTile(
              title: Text('${a.fullName ?? ''} • ${a.mobile}'),
              subtitle: Text('${a.role} • #${a.id}'),
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                IconButton(icon: const Icon(Icons.check, color: Colors.green),
                    tooltip: 'मंजूर', onPressed: () => _setApproval(a.id, true)),
                IconButton(icon: const Icon(Icons.close, color: Colors.red),
                    tooltip: 'नाकार', onPressed: () => _setApproval(a.id, false)),
              ]),
            ),
          );
        },
      ),
    );
  }

  // ── विक्री मंजुरी टॅब ───────────────────────────────────────
  Widget _salesTab() {
    if (_sales.isEmpty) return const Center(child: Text('मंजुरीसाठी जाहिरात नाही.'));
    return RefreshIndicator(
      onRefresh: _loadAll,
      child: ListView.builder(
        itemCount: _sales.length,
        itemBuilder: (_, i) {
          final s = _sales[i];
          final card = s.card;
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: ListTile(
              title: Text('#${s.id} • ${card?.priceText ?? ''}'),
              subtitle: Text(card == null
                  ? ''
                  : 'वय ${card.age} • ${card.type} • ${card.side == 'LEFT' ? 'डावी' : 'उजवी'}'),
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                IconButton(icon: const Icon(Icons.check, color: Colors.green),
                    tooltip: 'मंजूर', onPressed: () => _reviewSale(s, true)),
                IconButton(icon: const Icon(Icons.close, color: Colors.red),
                    tooltip: 'नाकार', onPressed: () => _reviewSale(s, false)),
              ]),
            ),
          );
        },
      ),
    );
  }

  // ── तक्रार टॅब ──────────────────────────────────────────────
  Widget _reportsTab() {
    if (_reports.isEmpty) return const Center(child: Text('खुल्या तक्रारी नाहीत.'));
    return RefreshIndicator(
      onRefresh: _loadAll,
      child: ListView.builder(
        itemCount: _reports.length,
        itemBuilder: (_, i) {
          final r = _reports[i];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: ListTile(
              title: Text('${r.reason} (#${r.id})'),
              subtitle: Text('${r.targetType} #${r.targetId}'
                  '${r.details == null || r.details!.isEmpty ? '' : '\n${r.details}'}'),
              isThreeLine: r.details != null && r.details!.isNotEmpty,
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                IconButton(icon: const Icon(Icons.check, color: Colors.green),
                    tooltip: 'हाताळले', onPressed: () => _resolveReport(r, 'RESOLVED')),
                IconButton(icon: const Icon(Icons.close, color: Colors.grey),
                    tooltip: 'फेटाळले', onPressed: () => _resolveReport(r, 'DISMISSED')),
              ]),
            ),
          );
        },
      ),
    );
  }

  // ── संपर्क टॅब ──────────────────────────────────────────────
  Widget _contactsTab() {
    if (_contacts.isEmpty) return const Center(child: Text('संपर्क नोंदी नाहीत.'));
    return RefreshIndicator(
      onRefresh: _loadAll,
      child: ListView.builder(
        itemCount: _contacts.length,
        itemBuilder: (_, i) {
          final c = _contacts[i];
          return ListTile(
            leading: const Icon(Icons.phone, color: Colors.teal),
            title: Text(c.mobile ?? 'युजर #${c.userId}'),
            subtitle: Text('बैल #${c.targetBullId} • ${c.createdAt ?? ''}'),
          );
        },
      ),
    );
  }
}
