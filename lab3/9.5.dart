class Animal {
  String name = 'Animal';
}

mixin Runner on Animal {
  void run() {
    print('$name is running');
  }
}

class Dog extends Animal with Runner {}

void main() {
  final dog = Dog();
  dog.name = 'Dog';
  dog.run();
}
