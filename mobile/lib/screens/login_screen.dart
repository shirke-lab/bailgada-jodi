import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../providers/app_state.dart';
import 'forgot_password_screen.dart';
import 'register_screen.dart';

/// मोबाईल व पासवर्डने लॉगिन.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _mobile = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;

  Future<void> _login() async {
    setState(() => _busy = true);
    try {
      await context.read<AppState>().login(_mobile.text.trim(), _password.text);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    // लॉगिन यशस्वी → app.dart मूळ स्क्रीन बदलेल
    if (mounted) FocusScope.of(context).unfocus();
    if (mounted) TextInput.finishAutofillContext();
  }

  /// भाषा बदलण्यासाठी खालील पत्रा उघडतो.
  Future<void> _pickLanguage(BuildContext context) async {
    const langs = {
      'mr': 'मराठी', 'hi': 'हिंदी', 'en': 'English',
      'ta': 'தமிழ்', 'te': 'తెలుగు', 'kn': 'ಕನ್ನಡ', 'gu': 'ગુજરાતી',
      'bn': 'বাংলা', 'pa': 'ਪੰਜਾਬੀ', 'ml': 'മലയാളം',
    };
    final app = context.read<AppState>();
    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: langs.entries
              .map((e) => ListTile(
                    title: Text(e.value),
                    trailing: app.languageCode == e.key ? const Icon(Icons.check) : null,
                    onTap: () {
                      app.chooseLanguage(e.key);
                      Navigator.pop(ctx);
                    },
                  ))
              .toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(t.t('app_name')),
        actions: [
          IconButton(
            tooltip: t.t('language'),
            icon: const Icon(Icons.language),
            onPressed: () => _pickLanguage(context),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 24),
              const Icon(Icons.pets, size: 64, color: Color(0xFF7B1E1E)),
              const SizedBox(height: 8),
              Text(t.t('app_name'),
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF7B1E1E))),
              const SizedBox(height: 32),
              TextField(
                controller: _mobile,
                keyboardType: TextInputType.phone,
                maxLength: 10,
                decoration: InputDecoration(labelText: t.t('mobile'), counterText: ''),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _password,
                obscureText: true,
                decoration: InputDecoration(labelText: t.t('password')),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _busy ? null : _login,
                child: _busy
                    ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : Text(t.t('login')),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const RegisterScreen())),
                child: Text(t.t('new_account')),
              ),
              TextButton(
                onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const ForgotPasswordScreen())),
                child: Text(t.t('forgot_password')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
