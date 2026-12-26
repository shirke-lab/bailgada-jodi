import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// संपर्क-संबंधित क्रिया: कॉल, नकाशा व शेअर (WhatsApp).
class ContactActions {
  ContactActions._();

  /// दिलेल्या क्रमांकावर कॉल करणे.
  static Future<void> call(BuildContext context, String? mobile) async {
    final number = mobile?.trim() ?? '';
    if (number.isEmpty) {
      _snack(context, 'मालकाने संपर्क क्रमांक दिलेला नाही');
      return;
    }
    await _launch(context, Uri(scheme: 'tel', path: number));
  }

  /// नेमके ठिकाण नकाशावर उघडणे (Google Maps).
  static Future<void> openMap(BuildContext context, num? lat, num? lng) async {
    if (lat == null || lng == null) {
      _snack(context, 'नेमके ठिकाण उपलब्ध नाही');
      return;
    }
    await _launch(
      context,
      Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng'),
    );
  }

  /// माहिती शेअर करणे (WhatsApp द्वारे).
  static Future<void> share(BuildContext context, String text) async {
    await _launch(
      context,
      Uri.parse('https://wa.me/?text=${Uri.encodeComponent(text)}'),
    );
  }

  static Future<void> _launch(BuildContext context, Uri uri) async {
    bool ok = false;
    try {
      ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      ok = false;
    }
    if (!ok) _snack(context, 'उघडता आले नाही');
  }

  static void _snack(BuildContext context, String msg) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }
}
