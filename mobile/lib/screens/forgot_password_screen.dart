import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../providers/app_state.dart';

/// पासवर्ड विसरल्यास — OTP पडताळून नवीन पासवर्ड.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _mobile = TextEditingController();
  final _otp = TextEditingController();
  final _password = TextEditingController();
  bool _otpSent = false;

  Future<void> _sendOtp() async {
    try {
      await context.read<AppState>().requestOtp(_mobile.text.trim(), 'RESET');
      setState(() => _otpSent = true);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('OTP पाठवला')));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> _reset() async {
    try {
      await context.read<AppState>().resetPassword(
          _mobile.text.trim(), _otp.text.trim(), _password.text);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('पासवर्ड बदलला')));
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(t.t('forgot_password'))),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            TextField(
              controller: _mobile, keyboardType: TextInputType.phone, maxLength: 10,
              decoration: InputDecoration(labelText: t.t('mobile'), counterText: ''),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _otpSent ? null : _sendOtp,
              child: Text(t.t('send_otp')),
            ),
            if (_otpSent) ...[
              const SizedBox(height: 16),
              TextField(controller: _otp, keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: t.t('otp'))),
              const SizedBox(height: 12),
              TextField(controller: _password, obscureText: true,
                  decoration: InputDecoration(labelText: t.t('password'))),
              const SizedBox(height: 20),
              ElevatedButton(onPressed: _reset, child: Text(t.t('verify'))),
            ],
          ],
        ),
      ),
    );
  }
}
