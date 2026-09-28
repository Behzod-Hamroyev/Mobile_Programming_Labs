void main() {
  Object value = 'Hello Dart';

  if (value is String) {
    print('Length: ${value.length}');
  }

  Object number = 42;
  int castNumber = number as int;
  print('Casted number: $castNumber');
}
