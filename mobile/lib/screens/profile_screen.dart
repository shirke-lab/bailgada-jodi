import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../providers/app_state.dart';

/// प्रोफाइल पाहणे व बदलणे.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _name = TextEditingController();
  final _village = TextEditingController();
  final _taluka = TextEditingController();
  final _district = TextEditingController();
  final _pincode = TextEditingController();
  final _address = TextEditingController();
  bool _filled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_filled) {
      final p = context.read<AppState>().profile;
      if (p != null) {
        _name.text = p.name ?? p.fullName ?? '';
        _village.text = p.village ?? '';
        _taluka.text = p.taluka ?? '';
        _district.text = p.district ?? '';
        _pincode.text = p.pincode ?? '';
        _address.text = p.address ?? '';
        _filled = true;
      }
    }
  }

  Future<void> _save() async {
    try {
      await context.read<AppState>().api.put('/api/users/me', {
        'fullName': _name.text.trim(),
        'name': _name.text.trim(),
        'village': _village.text.trim(),
        'taluka': _taluka.text.trim(),
        'district': _district.text.trim(),
        'pincode': _pincode.text.trim(),
        'address': _address.text.trim(),
      });
      await context.read<AppState>().loadProfile();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('जतन केले')));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = context.watch<AppState>().profile;
    return Scaffold(
      appBar: AppBar(title: Text(t.t('profile'))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            CircleAvatar(
              radius: 44,
              backgroundColor: const Color(0xFF7B1E1E),
              child: Text(
                (p?.mobile.isNotEmpty ?? false) ? p!.mobile.substring(0, 1) : '?',
                style: const TextStyle(color: Colors.white, fontSize: 32),
              ),
            ),
            const SizedBox(height: 8),
            Text('मोबाईल: ${p?.mobile ?? ''}  •  ${p?.role ?? ''}'),
            const SizedBox(height: 20),
            TextField(controller: _name, decoration: const InputDecoration(labelText: 'नाव')),
            TextField(controller: _village, decoration: const InputDecoration(labelText: 'गाव')),
            TextField(controller: _taluka, decoration: const InputDecoration(labelText: 'तालुका')),
            TextField(controller: _district, decoration: const InputDecoration(labelText: 'जिल्हा')),
            TextField(controller: _pincode, keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'पिनकोड')),
            TextField(controller: _address, decoration: const InputDecoration(labelText: 'पत्ता')),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: _save, child: const Text('जतन करा')),
          ],
        ),
      ),
    );
  }
}
