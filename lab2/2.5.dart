void main() {
  // A dynamic value can hold an object of any type. After an `is` check,
  // Dart promotes it to the checked type inside that branch.
  dynamic value = 'Implicit promotion';

  if (value is String) {
    // `value` is promoted from dynamic to String here.
    print('String: ${value.toUpperCase()} (length: ${value.length})');
  }

  value = 42;
  if (value is int) {
    // `value` is promoted from dynamic to int here.
    print('Integer: ${value + 8}');
  }

  value = <int>[1, 2, 3];
  if (value is List<int>) {
    // `value` is promoted from dynamic to List<int> here.
    print('List<int>: ${value.join(', ')}');
  }
}