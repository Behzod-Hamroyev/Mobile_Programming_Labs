import 'package:flutter_test/flutter_test.dart';
import 'package:tm_classifier/services/classifier.dart';

void main() {
  test('parses the normal export', () {
    expect(parseLabels('0 Mug\n1 Bottle\n'), ['Mug', 'Bottle']);
  });

  test('parses windows line endings, blank lines and labels with spaces', () {
    const raw = '0 Mug\r\n1 Bottle\r\n2 Car keys\r\n\r\n';
    expect(parseLabels(raw), ['Mug', 'Bottle', 'Car keys']);
  });
}
