void main() {
  final stream = Stream.fromIterable([1, 2, 2, 3, 4, 4, 5]);

  stream
      .where((n) => n % 2 != 0)
      .map((n) => n * 10)
      .distinct()
      .listen((value) => print(value));
}
