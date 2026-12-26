import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../models/models.dart';
import '../theme/app_theme.dart';

/// मास्क केलेले बैल कार्ड — सदस्यता-पूर्वी फक्त फोटो, वय, रंग, बाजू, प्रकार, अंतर.
class BullCardView extends StatelessWidget {
  final BullCard card;
  const BullCardView({super.key, required this.card});

  @override
  Widget build(BuildContext context) {
    final photo = card.photos.isNotEmpty ? card.photos.first.url : null;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: photo == null
                ? Container(color: Colors.grey.shade200,
                    child: const Icon(Icons.pets, size: 80, color: AppTheme.maroon))
                : CachedNetworkImage(
                    imageUrl: photo,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Container(color: Colors.grey.shade200),
                    errorWidget: (_, __, ___) => const Icon(Icons.broken_image),
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                _chip('वय ${card.age}'),
                if (card.color != null) _chip(card.color!),
                _chip(card.side == 'LEFT' ? 'डावी' : 'उजवी'),
                _chip(_typeText(card.type)),
                if (card.approxDistanceKm != null)
                  _chip('~${card.approxDistanceKm} किमी'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String text) => Chip(
        label: Text(text),
        backgroundColor: AppTheme.cream,
        labelStyle: const TextStyle(color: AppTheme.maroon),
        visualDensity: VisualDensity.compact,
      );

  String _typeText(String type) {
    switch (type) {
      case 'AADAT': return 'आदत';
      case 'DUSA': return 'दुसा';
      case 'KHOND': return 'खोंड';
      default: return type;
    }
  }
}
