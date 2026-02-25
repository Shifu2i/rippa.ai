import 'dart:typed_data';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/session.dart';
import '../../domain/repositories/session_repository.dart';
import '../notifiers/session_state.dart';
import '../../data/repositories/session_repository_impl.dart';
import '../../../../core/network/ml_service.dart';
import '../../../../core/network/ml_service_impl.dart';
import '../../../../core/utils/frame_buffer.dart';

part 'session_notifier.g.dart';

@riverpod
class SessionNotifier extends _$SessionNotifier {
  late MLService _mlService;
  late FrameBuffer _frameBuffer;
  bool _isProcessingFrame = false;

  @override
  SessionState build() {
    _mlService = MlServiceImpl();
    _frameBuffer = FrameBuffer(maxFrames: 60); // ~1 second @ 60fps
    
    ref.onDispose(() {
      _mlService.dispose();
      _frameBuffer.clear();
    });

    return const SessionState.initial();
  }

  Future<void> startSession(String playerId) async {
    state = const SessionState.loading();
    await _mlService.initialize('assets/models/ball_detection.tflite');
    
    final result = await ref.read(sessionRepositoryProvider).createSession(playerId);
    
    result.fold(
      (failure) => state = SessionState.failure(failure),
      (session) => state = SessionState.recording(session: session),
    );
  }

  /// Called for every frame from the camera feed (60fps target)
  void processFrame(Uint8List frameData) async {
    _frameBuffer.addFrame(frameData);

    if (_isProcessingFrame || !state.maybeWhen(recording: (_, __, ___) => true, orElse: () => false)) {
      return;
    }

    _isProcessingFrame = true;
    try {
      final result = await _mlService.runInference(frameData);
      
      if (result.confidence > 0.8) {
        // Ball detected! 
        // Improvement 5: Buffer allows us to capture the pre-release moment
        final recentFrames = _frameBuffer.getFrames();
        _handleDeliveryDetected(result, recentFrames);
      }
    } finally {
      _isProcessingFrame = false;
    }
  }

  void _handleDeliveryDetected(DetectionResult result, List<Uint8List> preRoll) {
    state.maybeWhen(
      recording: (session, count, isLocked) {
        state = SessionState.recording(
          session: session,
          deliveryCount: count + 1,
          isLocked: isLocked,
        );
        // Logic to trigger FFmpeg clipping with pre-roll would go here
      },
      orElse: () {},
    );
  }

  Future<void> endSession() async {
    state.maybeWhen(
      recording: (session, _, __) async {
        state = const SessionState.processing();
        await ref.read(sessionRepositoryProvider).completeSession(session.id);
        state = const SessionState.complete();
      },
      orElse: () {},
    );
  }
}
