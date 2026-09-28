import 'dart:async';

void main() {
  final controller = StreamController<int>();

  controller.stream.handleError((error) {
    print('Caught error: $error');
  }).listen((value) {
    print('Value: $value');
  });

  controller.add(1);
  controller.addError('Something went wrong');
  controller.add(2);
  controller.close();
}
