abstract class Shape {
  double area();

  void printArea() {
    print('Area: ${area()}');
  }
}

class Square extends Shape {
  final double side;
  Square(this.side);

  @override
  double area() => side * side;
}

void main() {
  final square = Square(4);
  square.printArea();
}
