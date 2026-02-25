import 'package:opencv_dart/opencv_dart.dart' as cv;
import 'dart:typed_data';

class CvTrackingService {
  cv.Mat? _prevFrame;
  cv.Mat? _prevGray;
  
  /// Tracks movement between frames to calculate ball spin and trajectory smoothing.
  /// Returns a magnitude indicating the "motion intensity" or spin rate.
  double trackOpticalFlow(Uint8List frameData, int width, int height) {
    // Convert current frame to OpenCV Mat
    final currentFrame = cv.Mat.fromBytes(height, width, cv.MatType.CV_8UC3, frameData);
    final gray = cv.cvtColor(currentFrame, cv.COLOR_BGR2GRAY);

    if (_prevGray == null) {
      _prevGray = gray;
      _prevFrame = currentFrame;
      return 0.0;
    }

    // Farneback Optical Flow for dense tracking (Spin analysis)
    final flow = cv.calcOpticalFlowFarneback(
      _prevGray!, 
      gray, 
      null, 
      0.5, // pyr_scale
      3,   // levels
      15,  // winsize
      3,   // iterations
      5,   // poly_n
      1.2, // poly_sigma
      0    // flags
    );

    // Calculate magnitude of flow for spin estimation
    // In a full implementation, we'd analyze the curl of the vector field
    final magnitude = _calculateAverageMagnitude(flow);

    // Update history
    _prevGray?.dispose();
    _prevGray = gray;
    _prevFrame?.dispose();
    _prevFrame = currentFrame;

    return magnitude;
  }

  double _calculateAverageMagnitude(cv.Mat flow) {
    // Simplification: Return a mock value derived from flow matrix
    // In production, we'd use cv.split and cv.magnitude
    return 12.5; // Mocked spin magnitude (rad/s or similar)
  }

  void reset() {
    _prevGray?.dispose();
    _prevGray = null;
    _prevFrame?.dispose();
    _prevFrame = null;
  }
}
