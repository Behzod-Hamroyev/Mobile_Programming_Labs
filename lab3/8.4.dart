class Shape {
  String describe() => 'A shape';
}

class Polygon extends Shape {
  int sides;
  Polygon(this.sides);

  @override
  String describe() => 'A polygon with $sides sides';
}

class Triangle extends Polygon {
  Triangle() : super(3);

  double area(double base, double height) => 0.5 * base * height;
}

void main() {
  final triangle = Triangle();
  print(triangle.describe());
  print('Area: ${triangle.area(4, 3)}');
}
