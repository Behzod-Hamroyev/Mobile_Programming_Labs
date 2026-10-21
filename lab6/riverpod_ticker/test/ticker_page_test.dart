import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod_ticker/main.dart';
import 'package:riverpod_ticker/models/tick.dart';
import 'package:riverpod_ticker/providers/ticker_providers.dart';

void main() {
  testWidgets('app boots inside ProviderScope', (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [
        tickerProvider.overrideWith((ref) => const Stream<List<Tick>>.empty()),
      ],
      child: const TickerApp(),
    ));
    expect(find.text('Live ticker'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
