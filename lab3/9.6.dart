abstract class Swimmer {
  void swim();
}

class Fish implements Swimmer {
  @override
  void swim() {
    print('Fish swims by moving its fins');
  }
}

mixin SwimMixin {
  void swim() {
    print('Swimming using shared mixin logic');
  }
}

class Human with SwimMixin {}

void main() {
  final fish = Fish();
  fish.swim();

  final human = Human();
  human.swim();
}
