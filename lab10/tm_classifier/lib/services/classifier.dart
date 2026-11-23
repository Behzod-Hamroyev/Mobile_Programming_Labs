import 'dart:typed_data';
import 'package:flutter/services.dart' show rootBundle;
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

const modelAsset = 'assets/model/model_unquant.tflite';
const labelsAsset = 'assets/model/labels.txt';

class Prediction {
  const Prediction(this.label, this.confidence);
  final String label;
  final double confidence;

  String get percent => '${(confidence * 100).toStringAsFixed(1)} %';
}

class ClassifierException implements Exception {
  const ClassifierException(this.message);
  final String message;
  @override
  String toString() => message;
}

List<String> parseLabels(String raw) => [
  for (final line in raw.split('\n'))
    if (line.trim().isNotEmpty) line.trim().replaceFirst(RegExp(r'^\d+\s+'), ''),
];

class Classifier {
  Classifier._(this._interpreter, this.labels);
  final Interpreter _interpreter;
  final List<String> labels;
  static const inputSize = 224;

  static Future<Classifier> load() async {
    final Interpreter interpreter;
    try {
      interpreter = await Interpreter.fromAsset(modelAsset);
    } catch (e) {
      throw ClassifierException('Model not found at $modelAsset. Export it from '
          'Teachable Machine and put model_unquant.tflite in that folder.');
    }
    final String raw;
    try {
      raw = await rootBundle.loadString(labelsAsset);
    } catch (e) {
      interpreter.close();
      throw ClassifierException('Labels not found at $labelsAsset. It belongs '
          'next to the model, one "0 Name" line per class.');
    }
    final labels = parseLabels(raw);
    if (labels.isEmpty) {
      interpreter.close();
      throw ClassifierException('$labelsAsset is empty, so there are no classes to show.');
    }
    return Classifier._(interpreter, labels);
  }

  List<Prediction> classify(Uint8List bytes) {
    img.Image? decoded;
    try {
      decoded = img.decodeImage(bytes);
    } catch (_) {
      decoded = null;
    }
    if (decoded == null) {
      throw const ClassifierException('That file is not a readable image.');
    }
    final square = img.copyResizeCropSquare(img.bakeOrientation(decoded), size: inputSize);

    final input = [
      List.generate(inputSize, (y) => List.generate(inputSize, (x) {
        final p = square.getPixel(x, y);
        return [p.r / 127.5 - 1, p.g / 127.5 - 1, p.b / 127.5 - 1];
      })),
    ];
    final output = [List<double>.filled(labels.length, 0)];
    _interpreter.run(input, output);

    return [for (var i = 0; i < labels.length; i++) Prediction(labels[i], output.first[i])]
      ..sort((a, b) => b.confidence.compareTo(a.confidence));
  }

  void close() => _interpreter.close();
}
