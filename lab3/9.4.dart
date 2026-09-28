mixin Walker {
  void walk() {
    print('Walking on land');
  }
}

mixin Swimmer {
  void swim() {
    print('Swimming in water');
  }
}

mixin Flyable {
  void fly() {
    print('Flying through the sky');
  }
}

class Duck with Walker, Swimmer, Flyable {}

void main() {
  final duck = Duck();
  duck.walk();
  duck.swim();
  duck.fly();
}
