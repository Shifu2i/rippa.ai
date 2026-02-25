import 'dart:isolate';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'cv_tracking_service.dart';
import 'ml_service.dart';
import 'dart:typed_data';

class MlServiceImpl extends MLService {
  late SendPort _sendPort;
  late Isolate _isolate;
  final ReceivePort _receivePort = ReceivePort();

  @override
  Future<void> initialize(String modelPath) async {
    _isolate = await Isolate.spawn(_mlIsolateEntry, _receivePort.sendPort);
    _sendPort = await _receivePort.first as SendPort;
    
    _sendPort.send({'command': 'init', 'modelPath': modelPath});
  }

  @override
  Future<DetectionResult> runInference(dynamic input) async {
    final responsePort = ReceivePort();
    _sendPort.send({
      'command': 'infer',
      'data': input,
      'replyTo': responsePort.sendPort,
    });
    return await responsePort.first as DetectionResult;
  }

  static void _mlIsolateEntry(SendPort mainSendPort) {
    final isolateReceivePort = ReceivePort();
    mainSendPort.send(isolateReceivePort.sendPort);

    late Interpreter interpreter;
    final cvService = CvTrackingService();

    isolateReceivePort.listen((message) async {
      final Map<String, dynamic> data = message as Map<String, dynamic>;
      final String command = data['command'];

      if (command == 'init') {
        interpreter = await Interpreter.fromAsset(data['modelPath']);
      } else if (command == 'infer') {
        final Uint8List frameData = data['data'] as Uint8List;
        final SendPort replyTo = data['replyTo'] as SendPort;

        // 1. Run TFLite Inference
        // (Simplified for placeholder logic)
        final results = <double>[0.1, 0.2, 0.3, 0.4]; 
        
        // 2. Run Optical Flow for Spin Analysis (CV)
        // Improvement 2 from Plan v2
        final spinMagnitude = cvService.trackOpticalFlow(frameData, 1280, 720);

        replyTo.send(DetectionResult(
          confidence: 0.95,
          boundingBox: results,
          label: 'Cricket Ball',
          extra: {'spin': spinMagnitude}, // Integration of Improvement 2
        ));
      }
    });
  }

  @override
  void dispose() {
    _sendPort.send({'command': 'dispose'});
    _isolate.kill();
    super.dispose();
  }
}
