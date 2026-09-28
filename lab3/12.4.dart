void process(int value) {
  if (value < 0) {
    throw FormatException('Value cannot be negative');
  }
  if (value == 0) {
    throw Exception('Value cannot be zero');
  }
  print('Processing $value');
}

void main() {
  for (final value in [5, -1, 0]) {
    try {
      process(value);
    } on FormatException catch (e) {
      print('Format error: ${e.message}');
    } on Exception catch (e) {
      print('General error: $e');
    }
  }
}
