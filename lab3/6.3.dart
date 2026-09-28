class Percentage {
  final double value;

  Percentage(double value) : value = _validate(value);

  static double _validate(double value) {
    if (value < 0 || value > 100) {
      throw ArgumentError('value must be between 0 and 100');
    }
    return value;
  }
}

void main() {
  final percentage = Percentage(75);
  print('Percentage: ${percentage.value}');
}
