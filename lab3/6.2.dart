class Person {
  String name;
  int age;

  Person(this.name, this.age);
}

void main() {
  final person = Person('Behzod', 20);
  print('${person.name} is ${person.age} years old');
}
