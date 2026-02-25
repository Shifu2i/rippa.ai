import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/calibration_data.dart';

part 'calibration_state.freezed.dart';

@freezed
class CalibrationState with _$CalibrationState {
  const factory CalibrationState.searching({
    @Default(1.0) double stabilityScore,
    @Default(false) bool isLevel,
  }) = _Searching;
  const factory CalibrationState.detecting({
    required double confidence,
    required String message,
    @Default(1.0) double stabilityScore,
    @Default(false) bool isLevel,
  }) = _Detecting;
  const factory CalibrationState.ready({
    required List<Point2D> stumps,
    required double confidence,
    @Default(1.0) double stabilityScore,
    @Default(false) bool isLevel,
  }) = _Ready;
  const factory CalibrationState.submitting() = _Submitting;
  const factory CalibrationState.success() = _Success;
  const factory CalibrationState.failed(String message) = _Failed;
}
