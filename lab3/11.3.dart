Future<int> taskOne() async {
  await Future.delayed(const Duration(seconds: 1));
  return 1;
}

Future<int> taskTwo() async {
  await Future.delayed(const Duration(seconds: 1));
  return 2;
}

Future<int> taskThree() async {
  await Future.delayed(const Duration(seconds: 1));
  return 3;
}

void main() async {
  final results = await Future.wait([taskOne(), taskTwo(), taskThree()]);
  final total = results.reduce((a, b) => a + b);
  print('Results: $results, Total: $total');
}
