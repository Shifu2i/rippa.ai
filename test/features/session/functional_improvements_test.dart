import 'package:flutter_test/flutter_test.dart';
import '../../lib/features/analytics/domain/entities/delivery_analytics.dart';
import '../../lib/session/domain/entities/calibration_data.dart';
import '../../lib/core/utils/frame_buffer.dart';
import 'dart:typed_data';

void main() {
  group('DeliveryAnalytics Speed Correction', () {
    test('Fast bowler speed should be corrected by 0.95', () {
      final analytics = DeliveryAnalytics(
        deliveryId: '1',
        speedMph: 100.0,
        landingPoint: const Point2D(x: 0, y: 0),
        trajectory: [],
        line: 'Stumps',
        length: 'Good',
        deviationSeam: 0,
        deviationSwing: 0,
        bowlerType: 'Fast',
      );
      
      expect(analytics.speedMph, 95.0);
    });

    test('Spin bowler speed should be corrected by 0.98', () {
      final analytics = DeliveryAnalytics(
        deliveryId: '2',
        speedMph: 100.0,
        landingPoint: const Point2D(x: 0, y: 0),
        trajectory: [],
        line: 'Stumps',
        length: 'Good',
        deviationSeam: 0,
        deviationSwing: 0,
        bowlerType: 'Spin',
      );
      
      expect(analytics.speedMph, 98.0);
    });
  });

  group('FrameBuffer', () {
    test('should maintain circular buffer size', () {
      final buffer = FrameBuffer(maxFrames: 3);
      buffer.addFrame(Uint8List(1));
      buffer.addFrame(Uint8List(2));
      buffer.addFrame(Uint8List(3));
      buffer.addFrame(Uint8List(4));

      expect(buffer.length, 3);
      expect(buffer.getFrames().length, 3);
    });
  });
}
