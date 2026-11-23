import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:tm_classifier/models/classification.dart';
import 'package:tm_classifier/screens/history_screen.dart';
import 'package:tm_classifier/screens/result_screen.dart';
import 'package:tm_classifier/screens/welcome_screen.dart';
import 'package:tm_classifier/services/classifier.dart';
import 'package:tm_classifier/theme/app_theme.dart';

const labels = ['Mug', 'Bottle', 'Keys', 'Pen', 'Phone', 'Nothing'];

Uint8List samplePng() {
  final picture = img.Image(width: 8, height: 8);
  img.fill(picture, color: img.ColorRgb8(120, 80, 200));
  return Uint8List.fromList(img.encodePng(picture));
}

Classification sampleClassification() => Classification(
  bytes: samplePng(),
  predictions: const [
    Prediction('Mug', 0.864),
    Prediction('Bottle', 0.079),
    Prediction('Keys', 0.031),
    Prediction('Pen', 0.015),
    Prediction('Phone', 0.008),
    Prediction('Nothing', 0.003),
  ],
  source: ImageSource.camera,
  takenAt: DateTime(2026, 11, 16),
  elapsed: const Duration(milliseconds: 120),
);

Widget wrap(Widget child) => MaterialApp(theme: buildAppTheme(), home: child);

void main() {
  testWidgets('welcome waits, fails and gets ready', (tester) async {
    await tester.pumpWidget(wrap(WelcomeScreen(
      labels: null,
      error: null,
      onStart: () {},
      onRetry: () {},
    )));
    expect(find.text('Loading the model…'), findsOneWidget);
    expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed, isNull);

    await tester.pumpWidget(wrap(WelcomeScreen(
      labels: null,
      error: 'Model not found at assets/model/model_unquant.tflite',
      onStart: () {},
      onRetry: () {},
    )));
    expect(find.text('The model did not load'), findsOneWidget);
    expect(find.textContaining('assets/model/model_unquant.tflite'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Try again'), findsOneWidget);

    await tester.pumpWidget(wrap(WelcomeScreen(
      labels: labels,
      error: null,
      onStart: () {},
      onRetry: () {},
    )));
    for (final label in labels) {
      expect(find.widgetWithText(Chip, label), findsOneWidget);
    }
    expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed, isNotNull);
  });

  testWidgets('result shows every label, sorted, adding up to 100', (tester) async {
    await tester.pumpWidget(wrap(ResultScreen(classification: sampleClassification())));
    await tester.pump();

    final image = find.byType(Image, skipOffstage: false);
    expect(image, findsOneWidget);
    expect(tester.widget<Image>(image).fit, BoxFit.contain);
    final cap = tester.widgetList<ConstrainedBox>(
      find.ancestor(of: image, matching: find.byType(ConstrainedBox, skipOffstage: false)),
    ).first;
    expect(cap.constraints.maxHeight, tester.view.physicalSize.height / tester.view.devicePixelRatio / 2);

    for (final label in labels) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.text('86.4 %'), findsOneWidget);
    expect(find.text('0.3 %'), findsOneWidget);
    expect(find.widgetWithText(Chip, 'Camera'), findsOneWidget);

    final percentages = tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data)
        .whereType<String>()
        .where((t) => t.endsWith(' %'))
        .map((t) => double.parse(t.replaceAll(' %', '')))
        .toList();
    expect(percentages, hasLength(labels.length));
    expect(percentages.reduce((a, b) => a + b), closeTo(100, 0.2));
    final sorted = [...percentages]..sort((a, b) => b.compareTo(a));
    expect(percentages, sorted);
  });

  testWidgets('history goes from empty state to an entry', (tester) async {
    final history = HistoryStore();
    addTearDown(history.dispose);
    await tester.pumpWidget(wrap(HistoryScreen(history: history)));
    expect(find.text('Nothing recognised yet'), findsOneWidget);

    history.add(sampleClassification());
    await tester.pump();
    expect(find.text('Nothing recognised yet'), findsNothing);
    expect(find.text('Mug'), findsOneWidget);
    expect(find.text('86.4 %'), findsOneWidget);
    expect(find.byIcon(ImageSource.camera.icon), findsOneWidget);
  });
}
