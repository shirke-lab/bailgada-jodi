import 'dart:async';
import 'package:flutter/material.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';

/// सदस्यता — Google Play Billing; खरेदी सर्व्हरवर पडताळली जाते.
class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  final _iap = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _sub;
  List<Plan> _plans = [];
  Map<String, ProductDetails> _products = {};
  bool _loading = true;
  String? _premiumEndAt;

  @override
  void initState() {
    super.initState();
    _sub = _iap.purchaseStream.listen(_onPurchase);
    _init();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Future<void> _init() async {
    final app = context.read<AppState>();
    try {
      final plansData = await app.api.get('/api/billing/plans') as List;
      _plans = plansData.map((e) => Plan.fromJson(e)).toList();

      final available = await _iap.isAvailable();
      if (available) {
        final ids = _plans.map((p) => p.code).toSet();
        final resp = await _iap.queryProductDetails(ids);
        _products = {for (final p in resp.productDetails) p.id: p};
      }
      final status = await app.api.get('/api/billing/status');
      _premiumEndAt = status['endAt'];
    } catch (e) {
      _snack(e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _onPurchase(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      if (purchase.status == PurchaseStatus.purchased ||
          purchase.status == PurchaseStatus.restored) {
        await _verifyOnServer(purchase);
      } else if (purchase.status == PurchaseStatus.error) {
        _snack(purchase.error?.message ?? 'खरेदी अयशस्वी');
      }
      if (purchase.pendingCompletePurchase) {
        await _iap.completePurchase(purchase);
      }
    }
  }

  Future<void> _verifyOnServer(PurchaseDetails purchase) async {
    final app = context.read<AppState>();
    try {
      await app.api.post('/api/billing/verify', {
        'planCode': purchase.productID,
        'productId': purchase.productID,
        'purchaseToken': purchase.verificationData.serverVerificationData,
      });
      await app.loadProfile();
      _snack('सदस्यता यशस्वीपणे सुरू झाली');
    } catch (e) {
      _snack('पडताळणी अयशस्वी: $e');
    }
  }

  void _buy(Plan plan) {
    final product = _products[plan.code];
    if (product == null) {
      _snack('Play Console मध्ये "${plan.code}" उत्पादन जोडा');
      return;
    }
    _iap.buyNonConsumable(purchaseParam: PurchaseParam(productDetails: product));
  }

  void _snack(String m) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final premium = context.watch<AppState>().premium;
    return Scaffold(
      appBar: AppBar(title: Text(t.t('subscription'))),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  color: premium ? AppTheme.maroon : Colors.white,
                  child: ListTile(
                    leading: Icon(Icons.star, color: premium ? AppTheme.gold : AppTheme.saffron),
                    title: Text(premium ? 'प्रीमियम सक्रिय' : 'प्रीमियम नाही',
                        style: TextStyle(color: premium ? Colors.white : Colors.black)),
                    subtitle: Text(
                      premium
                          ? 'समाप्ती: ${_premiumEndAt ?? ''}'
                          : 'संपूर्ण माहिती, कॉल व मॅपसाठी सदस्यता घ्या',
                      style: TextStyle(color: premium ? Colors.white70 : Colors.black54),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                ..._plans.map((p) => Card(
                      child: ListTile(
                        leading: const Icon(Icons.card_membership, color: AppTheme.saffron),
                        title: Text(p.title),
                        subtitle: Text('${p.durationDays} दिवस'),
                        trailing: ElevatedButton(
                          style: ElevatedButton.styleFrom(minimumSize: const Size(90, 40)),
                          onPressed: () => _buy(p),
                          child: Text(p.priceText),
                        ),
                      ),
                    )),
                const SizedBox(height: 16),
                const Text('टीप: खरेदी नंतर सर्व्हरवर पडताळणी होते; ती यशस्वी झाल्यावरच प्रीमियम सुरू होते.',
                    style: TextStyle(fontSize: 12, color: Colors.black54)),
              ],
            ),
    );
  }
}
