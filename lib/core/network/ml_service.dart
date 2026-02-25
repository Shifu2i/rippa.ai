import 'dart:isolate';
import 'package:tflite_flutter/tflite_flutter.dart';

abstract class MLService {
  late Interpreter _interpreter;
  late Isolate _isolate;
  
  Future<void> initialize(String modelPath) async {
    // Load model
    _interpreter = await Interpreter.fromAsset(modelPath);
    // Setup isolate for background processing
  }

  Future<dynamic> runInference(dynamic input);

  void dispose() {
    _interpreter.close();
    // Signal isolate to stop
  }
}

class DetectionResult {
  final double confidence;
  final List<double> boundingBox;
  final String label;
  final Map<String, dynamic> extra;

  DetectionResult({
    required this.confidence,
    required this.boundingBox,
    required this.label,
    this.extra = const {},
  });
}
