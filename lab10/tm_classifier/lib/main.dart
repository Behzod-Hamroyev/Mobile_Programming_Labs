import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'models/classification.dart';
import 'screens/root_screen.dart';
import 'screens/welcome_screen.dart';
import 'services/classifier.dart';
import 'services/image_sources.dart';
import 'theme/app_theme.dart';

void main() => runApp(const TeachItApp());

class TeachItApp extends StatefulWidget {
  const TeachItApp({super.key});

  @override
  State<TeachItApp> createState() => _TeachItAppState();
}

class _TeachItAppState extends State<TeachItApp> {
  final _history = HistoryStore();
  final _sources = ImageSources();
  Classifier? _classifier;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _classifier?.close();
    _history.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final classifier = await Classifier.load();
      if (kDebugMode) await _smokeTest(classifier);
      if (mounted) setState(() => _classifier = classifier);
    } on ClassifierException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    }
  }

  Future<void> _smokeTest(Classifier classifier) async {
    try {
      final sample = await rootBundle.load('assets/model/sample.jpg');
      final watch = Stopwatch()..start();
      final predictions = classifier.classify(sample.buffer.asUint8List());
      watch.stop();
      for (final p in predictions) {
        debugPrint('smoke ${p.label}: ${p.percent}');
      }
      final sum = predictions.fold(0.0, (s, p) => s + p.confidence);
      debugPrint('smoke ${predictions.length} labels, sum ${sum.toStringAsFixed(4)}, '
          '${watch.elapsedMilliseconds} ms');

      final text = utf8.encode(await rootBundle.loadString(labelsAsset));
      classifier.classify(Uint8List.fromList(text));
    } on ClassifierException catch (e) {
      debugPrint('smoke text file: $e');
    } catch (e) {
      debugPrint('smoke failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Teach It, Ship It',
    debugShowCheckedModeBanner: false,
    theme: buildAppTheme(),
    home: Builder(
      builder: (context) => WelcomeScreen(
        labels: _classifier?.labels,
        error: _error,
        onRetry: _load,
        onStart: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => RootScreen(
              classifier: _classifier!,
              sources: _sources,
              history: _history,
            ),
          ),
        ),
      ),
    ),
  );
}
