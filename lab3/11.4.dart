import 'dart:async';

void main() {
  int count = 0;
  late StreamSubscription<int> subscription;

  final stream = Stream.periodic(const Duration(milliseconds: 200), (i) => i);

  subscription = stream.listen((tick) {
    count++;
    print('Tick: $tick');
    if (count == 5) {
      subscription.cancel();
    }
  });
}
