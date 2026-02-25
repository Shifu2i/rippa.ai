import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:camera/camera.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme.dart';
import '../notifiers/session_notifier.dart';
import '../notifiers/session_state.dart';
import '../widgets/live_delivery_card.dart';
import '../../analytics/domain/entities/delivery_analytics.dart';
import '../../session/domain/entities/calibration_data.dart';

class RecordingScreen extends ConsumerStatefulWidget {
  const RecordingScreen({super.key});

  @override
  ConsumerState<RecordingScreen> createState() => _RecordingScreenState();
}

class _RecordingScreenState extends ConsumerState<RecordingScreen> {
  CameraController? _controller;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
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
        // Continuous delivery detection logic with functional improvements
        // Processing target: 60fps
        final bytes = image.planes.first.bytes;
        ref.read(sessionNotifierProvider.notifier).processFrame(bytes);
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
    final state = ref.watch(sessionNotifierProvider);

    ref.listen(sessionNotifierProvider, (previous, next) {
      next.maybeWhen(
        complete: () => context.goNamed('analytics', pathParameters: {'sessionId': 'temp_session'}),
        orElse: () {},
      );
    });

    return WillPopScope(
      onWillPop: () async {
        return await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('End Session?'),
            content: const Text('Are you sure you want to stop recording?'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
              TextButton(
                onPressed: () {
                  ref.read(sessionNotifierProvider.notifier).endSession();
                  Navigator.pop(context, true);
                },
                child: const Text('End'),
              ),
            ],
          ),
        ) ?? false;
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Column(
          children: [
            // Top Section: Live Feed
            Expanded(
              flex: 4,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (_isInitialized) 
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
                      child: CameraPreview(_controller!),
                    ),
                  
                  // Live Indicators Overlay
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Net Session',
                                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                                  ),
                                  Text(
                                    '#42  LIVE ANALYTICS',
                                    style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 10, letterSpacing: 1),
                                  ),
                                ],
                              ),
                              _StatusBadge(
                                label: 'AUTO RECORDING',
                                color: Colors.white.withOpacity(0.1),
                              ),
                              IconButton(
                                icon: const Icon(Icons.settings_outlined, color: Colors.white),
                                onPressed: () {},
                              ),
                            ],
                          ),
                          const Spacer(),
                          // Center Focus/Tracking Indicators
                          const _TrackingGrid(),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Bottom Section: Live Feed & Stats
            Expanded(
              flex: 5,
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                decoration: const BoxDecoration(
                  color: Colors.black,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Recent Deliveries',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        Text(
                          'Session 12',
                          style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 12),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Live Feed of Deliveries
                    Expanded(
                      child: ListView.builder(
                        itemCount: 4,
                        itemBuilder: (context, index) {
                          return LiveDeliveryCard(
                            index: 12 - index,
                            analytics: DeliveryAnalytics(
                              deliveryId: 'd$index',
                              speedMph: 138.4 + index,
                              landingPoint: const Point2D(x: 0, y: 0),
                              trajectory: [],
                              line: 'Stumps',
                              length: index % 2 == 0 ? 'Yorker' : 'Full',
                              deviationSeam: 0,
                              deviationSwing: index % 3 == 0 ? 0.5 : -0.2,
                            ),
                          );
                        },
                      ),
                    ),

                    // Active Session Stats
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Row(
                        children: [
                          Expanded(
                            child: _MiniStat(label: 'AVG SPEED', value: '139.6'),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: _MiniStat(label: 'ACCURACY', value: '84%'),
                          ),
                        ],
                      ),
                    ),

                    // End Session Button
                    Padding(
                      padding: const EdgeInsets.only(bottom: 32),
                      child: OutlinedButton(
                        onPressed: () => Navigator.maybePop(context),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white24),
                          minimumSize: const Size(double.infinity, 56),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.stop_circle, size: 18),
                            SizedBox(width: 8),
                            Text('END SESSION', style: TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _StatusBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white12),
      ),
      child: Text(
        label,
        style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 0.5),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;

  const _MiniStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceSecondaryDark,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 9, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

class _TrackingGrid extends StatelessWidget {
  const _TrackingGrid();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 140,
      width: 220,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.white.withOpacity(0.2), width: 1),
      ),
      child: Stack(
        children: [
          // Simulated tracking lines
          Center(
            child: Container(
              height: 1,
              width: 40,
              color: Colors.white.withOpacity(0.3),
            ),
          ),
          Center(
            child: Container(
              height: 40,
              width: 1,
              color: Colors.white.withOpacity(0.3),
            ),
          ),
        ],
      ),
    );
  }
}
