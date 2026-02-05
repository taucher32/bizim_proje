import 'package:tflite_flutter/tflite_flutter.dart';

class TFliteService {
  Interpreter? _interpreter;

  Future<void> loadModel(String modelPath) async {
    try {
      _interpreter = await Interpreter.fromAsset(modelPath);
      print('Model loaded successfully');
    } catch (e) {
      print('Failed to load model: $e');
    }
  }

  Future<List<dynamic>> runInference(List<dynamic> input) async {
    if (_interpreter == null) {
      print('Interpreter not initialized');
      return [];
    }

    // Adjust output shape based on your model
    var output = List.filled(1 * 10, 0).reshape([1, 10]); 
    _interpreter!.run(input, output);
    return output;
  }

  void close() {
    _interpreter?.close();
  }
}
