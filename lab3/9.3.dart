mixin Flyable {
  void fly() {
    print('Flying through the sky');
  }
}

class Bird with Flyable {}

void main() {
  final bird = Bird();
  bird.fly();
}
