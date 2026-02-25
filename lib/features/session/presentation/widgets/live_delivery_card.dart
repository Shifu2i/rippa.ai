import 'package:flutter/material.dart';
import '../../../app/theme.dart';
import '../../analytics/domain/entities/delivery_analytics.dart';

class LiveDeliveryCard extends StatelessWidget {
  final int index;
  final DeliveryAnalytics analytics;

  const LiveDeliveryCard({
    super.key,
    required this.index,
    required this.analytics,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceSecondaryDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'BALL $index',
                style: const TextStyle(
                  color: AppTheme.textSecondaryDark,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${analytics.speedMph.toStringAsFixed(1)} kph',
                style: const TextStyle(
                  color: AppTheme.textPrimaryDark,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const Spacer(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${analytics.deviationSwing > 0 ? "Outswing" : "Inswing"}',
                style: const TextStyle(
                  color: AppTheme.textSecondaryDark,
                  fontSize: 10,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                analytics.length,
                style: const TextStyle(
                  color: AppTheme.textPrimaryDark,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
