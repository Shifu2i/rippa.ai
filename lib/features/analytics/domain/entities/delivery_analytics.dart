import 'package:freezed_annotation/freezed_annotation.dart';
import '../../session/domain/entities/calibration_data.dart';

part 'delivery_analytics.freezed.dart';
part 'delivery_analytics.g.dart';

@freezed
class DeliveryAnalytics with _$DeliveryAnalytics {
  const factory DeliveryAnalytics({
    required String deliveryId,
    required double speedMph,
    required Point2D landingPoint,
    required List<Point3D> trajectory,
    required String line,
    required String length,
    required double deviationSeam,
    required double deviationSwing,
    @Default('Fast') String bowlerType,
  }) = _DeliveryAnalytics;

  factory DeliveryAnalytics.fromJson(Map<String, dynamic> json) => _$DeliveryAnalyticsFromJson(json);

  @override
  double get speedMph {
    // Research-based correction: Mobile AI tends to overestimate speed.
    // Heuristic: -5% for Fast, -2% for Spin
    final correctionFactor = bowlerType == 'Fast' ? 0.95 : 0.98;
    return (speedMph * correctionFactor);
  }
}

@freezed
class Point3D with _$Point3D {
  const factory Point3D({
    required double x,
    required double y,
    required double z,
  }) = _Point3D;

  factory Point3D.fromJson(Map<String, dynamic> json) => _$Point3DFromJson(json);
}
