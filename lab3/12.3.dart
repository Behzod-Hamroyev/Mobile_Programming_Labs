void validateName(String? name) {
  if (name == null || name.isEmpty) {
    throw ArgumentError('name cannot be null or empty');
  }
  print('Valid name: $name');
}

void main() {
  try {
    validateName('');
  } on ArgumentError catch (e) {
    print('Caught: $e');
  }
}
