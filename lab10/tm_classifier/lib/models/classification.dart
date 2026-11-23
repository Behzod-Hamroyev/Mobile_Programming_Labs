import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../services/classifier.dart';

enum ImageSource {
  camera('Camera', Icons.photo_camera_outlined),
  gallery('Gallery', Icons.photo_library_outlined),
  download('Download', Icons.cloud_download_outlined);

  const ImageSource(this.label, this.icon);
  final String label;
  final IconData icon;
}

class Classification {
  Classification({
    required this.bytes,
    required this.predictions,
    required this.source,
    required this.takenAt,
    required this.elapsed,
  });

  final Uint8List bytes;
  final List<Prediction> predictions;
  final ImageSource source;
  final DateTime takenAt;
  final Duration elapsed;

  Prediction get top => predictions.first;
}

class HistoryStore extends ChangeNotifier {
  final _entries = <Classification>[];

  List<Classification> get entries => List.unmodifiable(_entries);

  void add(Classification entry) {
    _entries.insert(0, entry);
    notifyListeners();
  }
}
