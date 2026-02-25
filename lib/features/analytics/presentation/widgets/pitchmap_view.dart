import 'package:flutter/material.dart';
import '../domain/entities/delivery_analytics.dart';
import '../../../app/theme.dart';

class PitchmapView extends StatelessWidget {
  final List<DeliveryAnalytics> deliveries;
  
  const PitchmapView({super.key, required this.deliveries});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 400,
      decoration: BoxDecoration(
        color: AppTheme.surfaceSecondaryDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            CustomPaint(
              size: Size.infinite,
              painter: PitchmapPainter(deliveries: deliveries),
            ),
            Positioned(
              bottom: 12,
              left: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'VISUALIZATION',
                    style: TextStyle(color: Colors.white24, fontSize: 8, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '3D IMPACT ANALYSIS',
                    style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PitchmapPainter extends CustomPainter {
  final List<DeliveryAnalytics> deliveries;

  PitchmapPainter({required this.deliveries});

  @override
  void paint(Canvas canvas, Size size) {
    final pitchPaint = Paint()
      ..color = const Color(0xFF161618)
      ..style = PaintingStyle.fill;

    // Draw pitch background
    canvas.drawRect(Offset.zero & size, pitchPaint);

    // Draw central lane
    final lanePaint = Paint()
      ..color = Colors.white.withOpacity(0.05)
      ..style = PaintingStyle.fill;
    
    final laneWidth = size.width * 0.4;
    canvas.drawRect(
      Rect.fromLTWH((size.width - laneWidth) / 2, 0, laneWidth, size.height),
      lanePaint,
    );

    // Draw markers / lines
    final linePaint = Paint()
      ..color = Colors.white.withOpacity(0.2)
      ..strokeWidth = 1;

    // Top crease
    canvas.drawLine(Offset(0, size.height * 0.1), Offset(size.width, size.height * 0.1), linePaint);
    // Bottom crease
    canvas.drawLine(Offset(0, size.height * 0.9), Offset(size.width, size.height * 0.9), linePaint);

    // Draw landing dots with glow
    for (final delivery in deliveries) {
      final color = _getLandingColor(delivery.length);
      
      // Glow effect
      final glowPaint = Paint()
        ..color = color.withOpacity(0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
      
      final docPaint = Paint()
        ..color = color
        ..style = PaintingStyle.fill;

      final innerPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.fill;

      // Adjusting coordinate systems to vertical
      final x = size.width / 2 + (delivery.landingPoint.x * 20); // Center relative
      final y = size.height * 0.9 - (delivery.landingPoint.y * (size.height * 0.8) / 20.12);

      canvas.drawCircle(Offset(x, y), 8, glowPaint);
      canvas.drawCircle(Offset(x, y), 4, docPaint);
      canvas.drawCircle(Offset(x, y), 2, innerPaint);
    }
  }

  Color _getLandingColor(String length) {
    switch (length.toLowerCase()) {
      case 'good': return AppTheme.success;
      case 'full': return Colors.blue;
      case 'short': return AppTheme.warning;
      case 'yorker': return const Color(0xFF0A84FF);
      default: return AppTheme.destructive;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
