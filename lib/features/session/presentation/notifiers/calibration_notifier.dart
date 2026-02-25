import 'dart:async';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sensors_plus/sensors_plus.dart';
import '../../domain/entities/calibration_data.dart';
import '../../domain/repositories/session_repository.dart';
import '../notifiers/calibration_state.dart';
import '../../data/repositories/session_repository_impl.dart';

part 'calibration_notifier.g.dart';

@riverpod
SessionRepository sessionRepository(SessionRepositoryRef ref) {
  return SessionRepositoryImpl();
}

@riverpod
class CalibrationNotifier extends _$CalibrationNotifier {
  StreamSubscription<AccelerometerEvent>? _accelerometerSubscription;
  double _currentStability = 1.0;

  @override
  CalibrationState build() {
    _initSensors();
    ref.onDispose(() => _accelerometerSubscription?.cancel());
    return const CalibrationState.searching();
  }

  void _initSensors() {
    _accelerometerSubscription = accelerometerEventStream().listen((event) {
      // 1. Stability Check
      final totalMovement = (event.x.abs() + event.y.abs() + event.z.abs() - 9.81).abs();
      _currentStability = (1.0 - (totalMovement * 0.5)).clamp(0.0, 1.0);
      
      // 2. Orientation (Level) Check
      // Standard gravity is ~9.8 on Z when flat, or Y when upright.
      // We want the phone upright for tripod recording.
      final tilt = event.z.abs(); // If phone is perfectly upright, Z should be near 0
      final roll = event.x.abs(); // If phone is level horizontally, X should be near 0
      final isLevel = tilt < 1.0 && roll < 1.0; 
      
      _updateSensorDataInState(isLevel);
    });
  }

  void _updateSensorDataInState(bool isLevel) {
    state = state.maybeWhen(
      searching: (score, _) => CalibrationState.searching(
        stabilityScore: _currentStability,
        isLevel: isLevel,
      ),
      detecting: (conf, msg, score, _) => CalibrationState.detecting(
        confidence: conf,
        message: msg,
        stabilityScore: _currentStability,
        isLevel: isLevel,
      ),
      ready: (stumps, conf, score, _) => CalibrationState.ready(
        stumps: stumps,
        confidence: conf,
        stabilityScore: _currentStability,
        isLevel: isLevel,
      ),
      orElse: () => state,
    );
  }

  void onDetectionUpdate(double confidence, List<Point2D> stumps) {
    if (confidence > 0.85 && _currentStability > 0.9) {
      state = CalibrationState.ready(
        stumps: stumps,
        confidence: confidence,
        stabilityScore: _currentStability,
      );
    } else {
      state = CalibrationState.detecting(
        confidence: confidence,
        message: _getInstructionMessage(confidence),
        stabilityScore: _currentStability,
      );
    }
  }

  String _getInstructionMessage(double confidence) {
    if (_currentStability < 0.7) return 'Phone is shaking. Please mount on a tripod.';
    if (confidence < 0.5) return 'Ensure stumps are clearly visible in the frame.';
    if (confidence < 0.85) return 'Align the camera more precisely with the stumps.';
    return 'Hold steady, detecting stumps...';
  }

  Future<void> confirmCalibration(String sessionId, List<double> matrix) async {
    final bool isLevel = state.maybeWhen(
      searching: (_, level) => level,
      detecting: (_, __, ___, level) => level,
      ready: (_, __, ___, level) => level,
      orElse: () => false,
    );

    if (_currentStability < 0.9 || !isLevel) {
      state = CalibrationState.failed(
        !isLevel ? 'Phone must be level and upright.' : 'Phone must be perfectly stable.'
      );
      return;
    }
    
    state = const CalibrationState.submitting();
    final calibration = CalibrationData(
      homographyMatrix: matrix,
      stumpPositions: state.maybeWhen(
        ready: (stumps, _, __) => stumps,
        orElse: () => [],
      ),
      confidence: 1.0,
      createdAt: DateTime.now(),
    );

    final result = await ref.read(sessionRepositoryProvider).saveCalibration(sessionId, calibration);
    
    result.fold(
      (failure) => state = CalibrationState.failed(failure.message),
      (_) => state = const CalibrationState.success(),
    );
  }
}
