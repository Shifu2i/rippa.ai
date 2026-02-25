import 'package:freezed_annotation/freezed_annotation.dart';

part 'calibration_data.freezed.dart';
part 'calibration_data.g.dart';

@freezed
class CalibrationData with _$CalibrationData {
  const factory CalibrationData({
    required List<double> homographyMatrix,
    required List<Point2D> stumpPositions,
    required double confidence,
    required DateTime createdAt,
  }) = _CalibrationData;

  factory CalibrationData.fromJson(Map<String, dynamic> json) => _$CalibrationDataFromJson(json);
}

@freezed
class Point2D with _$Point2D {
  const factory Point2D({
    required double x,
    required double y,
  }) = _Point2D;

  factory Point2D.fromJson(Map<String, dynamic> json) => _$Point2DFromJson(json);
}
