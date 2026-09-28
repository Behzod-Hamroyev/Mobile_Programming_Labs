void main() {
  try {
    throw Exception('Something failed');
  } catch (e, stackTrace) {
    print('Error: $e');
    print('Stack trace:\n$stackTrace');
  }
}
