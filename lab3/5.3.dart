/// Provides basic validation utilities for user input.
class Validator {
  /// Checks whether [input] is a non-empty string.
  ///
  /// Returns `true` if [input] is not empty after trimming.
  /// Throws an [ArgumentError] if [input] is null.
  static bool isNotEmpty(String? input) {
    if (input == null) throw ArgumentError('input cannot be null');
    return input.trim().isNotEmpty;
  }
}

void main() {
  print(Validator.isNotEmpty('Hello'));
  print(Validator.isNotEmpty(''));
}
