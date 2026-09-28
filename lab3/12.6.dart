void riskyOperation() {
  try {
    throw Exception('Operation failed');
  } catch (e) {
    print('Logging error: $e');
    rethrow;
  }
}

void main() {
  try {
    riskyOperation();
  } catch (e) {
    print('Caught in main: $e');
  }
}
