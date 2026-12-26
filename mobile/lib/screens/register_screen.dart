import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../providers/app_state.dart';

/// नवीन खाते — OTP पडताळणीनंतर. Admin role निवडता येत नाही.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _mobile = TextEditingController();
  final _otp = TextEditingController();
  final _password = TextEditingController();
  final _name = TextEditingController();
  final _village = TextEditingController();
  final _district = TextEditingController();
  final _taluka = TextEditingController();
  final _pincode = TextEditingController();
  final _address = TextEditingController();
  String _role = 'OWNER';
  bool _otpSent = false;

  Future<void> _sendOtp() async {
    try {
      await context.read<AppState>().requestOtp(_mobile.text.trim(), 'REGISTER');
      setState(() => _otpSent = true);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('OTP पाठवला (डेव्ह मोडमध्ये सर्व्हर लॉगमध्ये)')));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> _register() async {
    try {
      await context.read<AppState>().register({
        'mobile': _mobile.text.trim(),
        'otp': _otp.text.trim(),
        'password': _password.text,
        'role': _role,
        'fullName': _name.text.trim(),
        'preferredLanguage': context.read<AppState>().languageCode,
        'name': _name.text.trim(),
        'village': _village.text.trim(),
        'district': _district.text.trim(),
        'taluka': _taluka.text.trim(),
        'pincode': _pincode.text.trim(),
        'address': _address.text.trim(),
      });
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(t.t('new_account'))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(controller: _mobile, keyboardType: TextInputType.phone, maxLength: 10,
                decoration: InputDecoration(labelText: t.t('mobile'), counterText: '')),
            const SizedBox(height: 8),
            ElevatedButton(onPressed: _otpSent ? null : _sendOtp, child: Text(t.t('send_otp'))),
            if (_otpSent) ...[
              const SizedBox(height: 16),
              TextField(controller: _otp, keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: t.t('otp'))),
              TextField(controller: _password, obscureText: true,
                  decoration: InputDecoration(labelText: t.t('password'))),
              const SizedBox(height: 12),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'OWNER', label: Text('मालक')),
                  ButtonSegment(value: 'DOCTOR', label: Text('डॉक्टर')),
                ],
                selected: {_role},
                onSelectionChanged: (s) => setState(() => _role = s.first),
              ),
              const SizedBox(height: 12),
              TextField(controller: _name, decoration: const InputDecoration(labelText: 'नाव')),
              TextField(controller: _village, decoration: const InputDecoration(labelText: 'गाव')),
              TextField(controller: _district, decoration: const InputDecoration(labelText: 'जिल्हा')),
              TextField(controller: _taluka, decoration: const InputDecoration(labelText: 'तालुका')),
              TextField(controller: _pincode, keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'पिनकोड')),
              TextField(controller: _address, decoration: const InputDecoration(labelText: 'पत्ता')),
              const SizedBox(height: 20),
              ElevatedButton(onPressed: _register, child: Text(t.t('register'))),
            ],
          ],
        ),
      ),
    );
  }
}
