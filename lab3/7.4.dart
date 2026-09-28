abstract class Describable {
  String describe();
}

enum Planet implements Describable {
  mercury(mass: 3.3e23),
  earth(mass: 5.97e24);

  final double mass;
  const Planet({required this.mass});

  @override
  String describe() => '${name[0].toUpperCase()}${name.substring(1)} has a mass of $mass kg';
}

void main() {
  print(Planet.earth.describe());
}
