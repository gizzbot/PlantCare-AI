
import 'dart:convert';


import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;

class PredictionResult {
  final String disease;
  final double confidence;
  final Map<String, double> scores;

  PredictionResult({
    required this.disease,
    required this.confidence,
    required this.scores,
  });
}

class PredictionService {
  Interpreter? _interpreter;
  List<String> _classNames = [];

  static const int imageSize = 224;

  Future<void> loadModel() async {
    _interpreter = await Interpreter.fromAsset(
      'assets/models/plant_disease_model_float16.tflite',
    );

    final jsonString = await rootBundle.loadString(
      'assets/data/class_names.json',
    );

    _classNames = List<String>.from(jsonDecode(jsonString));

    final inputShape = _interpreter!.getInputTensor(0).shape;
    final outputShape = _interpreter!.getOutputTensor(0).shape;

    if (inputShape.length != 4 ||
        inputShape[1] != imageSize ||
        inputShape[2] != imageSize ||
        inputShape[3] != 3) {
      throw Exception('Unexpected model input shape: $inputShape');
    }

    if (outputShape.length != 2 ||
        outputShape[1] != _classNames.length) {
      throw Exception('Model output does not match class names.');
    }
  }

  Future<PredictionResult> predict(Uint8List imageBytes) async {
    if (_interpreter == null || _classNames.isEmpty) {
      throw Exception('Model is not loaded. Call loadModel() first.');
    }

    final decodedImage = img.decodeImage(imageBytes);

    if (decodedImage == null) {
      throw Exception('Could not read the selected image.');
    }

    final resizedImage = img.copyResize(
      decodedImage,
      width: imageSize,
      height: imageSize,
    );

    // Model expects RGB pixel values in the 0–255 range.
    // Preprocessing is already included inside the trained model.
    final input = [
      List.generate(
        imageSize,
        (y) => List.generate(
          imageSize,
          (x) {
            final pixel = resizedImage.getPixel(x, y);

            return [
              pixel.r.toDouble(),
              pixel.g.toDouble(),
              pixel.b.toDouble(),
            ];
          },
        ),
      ),
    ];

    final output = [
      List<double>.filled(_classNames.length, 0.0),
    ];

    _interpreter!.run(input, output);

    final probabilities = output[0];

    int bestIndex = 0;

    for (int i = 1; i < probabilities.length; i++) {
      if (probabilities[i] > probabilities[bestIndex]) {
        bestIndex = i;
      }
    }

    final scores = <String, double>{};

    for (int i = 0; i < _classNames.length; i++) {
      scores[_classNames[i]] = probabilities[i] * 100;
    }

    return PredictionResult(
      disease: _classNames[bestIndex],
      confidence: probabilities[bestIndex] * 100,
      scores: scores,
    );
  }

  void close() {
    _interpreter?.close();
    _interpreter = null;
  }
}
