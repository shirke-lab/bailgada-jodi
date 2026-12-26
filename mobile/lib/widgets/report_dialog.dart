import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../providers/app_state.dart';

/// अनुचित बैल/वापरकर्त्याची तक्रार नोंदवण्याचा संवाद.
Future<void> showReportDialog(BuildContext context, String targetType, int targetId) async {
  final t = AppLocalizations.of(context);
  final app = context.read<AppState>();
  final reasons = <String>[
    'अनुचित / अश्लील फोटो',
    'फसवणूक किंवा खोटी माहिती',
    'गैरवर्तन / धमकी',
    'इतर',
  ];
  String reason = reasons.first;
  final details = TextEditingController();

  final submitted = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(t.t('report_title')),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(t.t('report_reason'), style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              value: reason,
              items: reasons
                  .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                  .toList(),
              onChanged: (v) => reason = v ?? reasons.first,
            ),
            const SizedBox(height: 14),
            TextField(
              controller: details,
              maxLines: 3,
              maxLength: 1000,
              decoration: InputDecoration(
                labelText: t.t('report_details'),
                border: const OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(t.t('cancel'))),
        ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: Text(t.t('submit'))),
      ],
    ),
  );

  if (submitted != true) return;
  try {
    await app.api.post('/api/reports', {
      'targetType': targetType,
      'targetId': targetId,
      'reason': reason,
      'details': details.text.trim().isEmpty ? null : details.text.trim(),
    });
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('तक्रार नोंदवली. आम्ही तपास करू.')),
      );
    }
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }
}
