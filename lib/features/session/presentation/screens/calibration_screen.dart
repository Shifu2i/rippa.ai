import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:camera/camera.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme.dart';
import '../notifiers/calibration_notifier.dart';
import '../notifiers/calibration_state.dart';
import '../widgets/calibration_toggle.dart';
import '../widgets/player_switcher.dart';
import '../../player/domain/entities/player.dart';

class CalibrationScreen extends ConsumerStatefulWidget {
  final String sessionId;
  const CalibrationScreen({super.key, required this.sessionId});

  @override
  ConsumerState<CalibrationScreen> createState() => _CalibrationScreenState();
}

class _CalibrationScreenState extends ConsumerState<CalibrationScreen> {
  CameraController? _controller;
  bool _isInitialized = false;
  String _bowlerType = 'Fast';
  String _bowlingHand = 'Right';

  final List<Player> _mockPlayers = [
    const Player(id: '1', name: 'Magnus Carlsen'),
    const Player(id: '2', name: 'Joe Root'),
    const Player(id: '3', name: 'Ben Stokes'),
  ];
  late Player _selectedPlayer;

  @override
  void initState() {
    super.initState();
    _selectedPlayer = _mockPlayers.first;
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    final cameras = await availableCameras();
    if (cameras.isEmpty) return;
    
    _controller = CameraController(
      cameras.first,
      ResolutionPreset.high,
      enableAudio: false,
    );

    try {
      await _controller!.initialize();
      setState(() => _isInitialized = true);
      _controller!.startImageStream((image) {
        // Mocking detection update - in production this goes to MLService Isolate
        ref.read(calibrationNotifierProvider.notifier).onDetectionUpdate(0.92, []);
      });
    } catch (e) {
      // Handle error
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(calibrationNotifierProvider);

    ref.listen(calibrationNotifierProvider, (previous, next) {
      next.maybeWhen(
        success: () => context.goNamed('recording'),
        orElse: () {},
      );
    });

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.pop(),
        ),
        title: const Text('Setup & Calibration', style: TextStyle(fontSize: 16)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      extendBodyBehindAppBar: true,
      body: Column(
        children: [
          // Camera Feed with Overlay
          Expanded(
            flex: 3,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (_isInitialized) 
                   ClipRRect(
                    borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
                    child: CameraPreview(_controller!),
                  ),
                
                // Detection Overlay
                const CalibrationOverlay(),

                // Live status indicators
                Positioned(
                  top: 100,
                  left: 20,
                  right: 20,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _StatusChip(
                        icon: Icons.circle,
                        label: 'LIVE',
                        color: Colors.red.withOpacity(0.8),
                      ),
                      const _StatusChip(
                        icon: Icons.check_circle,
                        label: 'PHONE STABLE',
                        color: Colors.black54,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Controls Panel
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              color: Colors.black,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Active Player Switcher
                    const Text(
                      'ACTIVE PLAYER',
                      style: TextStyle(
                        color: AppTheme.textSecondaryDark,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    PlayerSwitcher(
                      players: _mockPlayers,
                      selectedPlayer: _selectedPlayer,
                      onSelect: (p) => setState(() => _selectedPlayer = p),
                    ),
                    const SizedBox(height: 24),

                    // Calibration Instructions
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.info_outline, color: AppTheme.textSecondaryDark, size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'CALIBRATION GUIDE',
                                style: TextStyle(
                                  color: AppTheme.textPrimaryDark,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Place your phone on a tripod at roughly 1.5m height. Align the stumps with the dashed guide.',
                                style: TextStyle(
                                  color: AppTheme.textSecondaryDark,
                                  fontSize: 12,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Toggles
                    Row(
                      children: [
                        Expanded(
                          child: CalibrationToggle(
                            label: 'BOWLER TYPE',
                            options: const ['Fast', 'Spin'],
                            selectedOption: _bowlerType,
                            onSelect: (val) => setState(() => _bowlerType = val),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: CalibrationToggle(
                            label: 'BOWLING HAND',
                            options: const ['Right', 'Left'],
                            selectedOption: _bowlingHand,
                            onSelect: (val) => setState(() => _bowlingHand = val),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Stability Score
                    _StabilityScore(score: state.maybeWhen(
                      searching: (score) => score,
                      detecting: (_, __, score) => score,
                      ready: (_, __, score) => score,
                      orElse: () => 1.0,
                    )),
                    const SizedBox(height: 32),

                    // Action Button
                    state.maybeWhen(
                      ready: (stumps, conf, score) => ElevatedButton(
                        onPressed: () {
                          ref.read(calibrationNotifierProvider.notifier).confirmCalibration(
                            widget.sessionId,
                            [1, 0, 0, 0, 1, 0, 0, 0, 1],
                          );
                        },
                        child: const Text('START SESSION'),
                      ),
                      orElse: () => ElevatedButton(
                        onPressed: null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.surfaceSecondaryDark,
                        ),
                        child: const Text('DETECTING STUMPS...'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _StatusChip({required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: Colors.white),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _StabilityScore extends StatelessWidget {
  final double score;
  const _StabilityScore({required this.score});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Row(
              children: [
                Icon(Icons.vibration, color: AppTheme.textSecondaryDark, size: 16),
                SizedBox(width: 8),
                Text('Stability Score', style: TextStyle(color: AppTheme.textSecondaryDark, fontSize: 13)),
              ],
            ),
            Text('${(score * 100).toInt()}%', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: score,
          backgroundColor: AppTheme.surfaceSecondaryDark,
          valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.accent),
          minHeight: 4,
          borderRadius: BorderRadius.circular(2),
        ),
      ],
    );
  }
}

class CalibrationOverlay extends StatelessWidget {
  final double animationValue;
  const CalibrationOverlay({super.key, required this.animationValue});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: CalibrationPainter(animationValue: animationValue));
  }
}

class CalibrationPainter extends CustomPainter {
  final double animationValue;
  CalibrationPainter({required this.animationValue});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final dashPaint = Paint()
      ..color = Colors.white.withOpacity(0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    // Draw horizon / ground line
    canvas.drawLine(
      Offset(0, size.height * 0.75),
      Offset(size.width, size.height * 0.75),
      paint,
    );

    // Draw central guide box (stump area)
    final centerX = size.width / 2;
    final centerY = size.height * 0.65;
    
    _drawAnimatedDashedRect(
      canvas,
      Rect.fromCenter(center: Offset(centerX, centerY), width: 80, height: 160),
      dashPaint,
    );
  }

  void _drawAnimatedDashedRect(Canvas canvas, Rect rect, Paint paint) {
    final path = Path()..addRect(rect);
    final dashPath = Path();
    
    const dashWidth = 8.0;
    const dashSpace = 4.0;
    final totalDashLength = dashWidth + dashSpace;
    
    // Animate the dash offset based on animationValue
    final offset = animationValue * totalDashLength;

    for (final metric in path.computeMetrics()) {
      double distance = offset;
      while (distance < metric.length) {
        dashPath.addPath(
          metric.extractPath(distance, distance + dashWidth),
          Offset.zero,
        );
        distance += totalDashLength;
      }
    }
    
    canvas.drawPath(dashPath, paint);
  }

  @override
  bool shouldRepaint(covariant CalibrationPainter oldDelegate) => 
    oldDelegate.animationValue != animationValue;
}
