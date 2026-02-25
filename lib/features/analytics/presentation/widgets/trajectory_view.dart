import 'package:flutter/material.dart';
import '../domain/entities/delivery_analytics.dart';
import '../../../app/theme.dart';

class TrajectoryView extends StatefulWidget {
  final DeliveryAnalytics analytics;
  
  const TrajectoryView({super.key, required this.analytics});

  @override
  State<TrajectoryView> createState() => _TrajectoryViewState();
}

class _TrajectoryViewState extends State<TrajectoryView> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.5,
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.surfaceSecondaryDark,
          borderRadius: BorderRadius.circular(16),
        ),
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return CustomPaint(
              painter: TrajectoryPainter(
                trajectory: widget.analytics.trajectory,
                progress: _controller.value,
              ),
            );
          },
        ),
      ),
    );
  }
}

class TrajectoryPainter extends CustomPainter {
  final List<Point3D> trajectory;
  final double progress;

  TrajectoryPainter({required this.trajectory, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    if (trajectory.isEmpty) return;

    final paintLine = Paint()
      ..color = AppTheme.accent.withOpacity(0.5)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final path = Path();
    final visibleCount = (trajectory.length * progress).toInt();

    for (int i = 0; i < visibleCount; i++) {
      final point = trajectory[i];
      // Basic 3D to 2D projection for visualization
      final x = size.width * 0.5 + (point.x * 50);
      final y = size.height * 0.8 - (point.y * 10);
      
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(path, paintLine);

    // Draw the ball at the current position
    if (visibleCount > 0) {
      final currentPoint = trajectory[visibleCount - 1];
      final x = size.width * 0.5 + (currentPoint.x * 50);
      final y = size.height * 0.8 - (currentPoint.y * 10);
      
      final ballPaint = Paint()..color = Colors.white;
      canvas.drawCircle(Offset(x, y), 4, ballPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
