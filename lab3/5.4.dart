/// Represents a simple shopping cart.
///
/// **Features:**
/// - Add items
/// - Calculate total price
///
/// Example:
/// ```dart
/// var cart = Cart();
/// cart.addItem(10.0);
/// ```
class Cart {
  final List<double> _items = [];

  void addItem(double price) => _items.add(price);

  double get total => _items.fold(0.0, (sum, price) => sum + price);
}

void main() {
  final cart = Cart();
  cart.addItem(10.0);
  cart.addItem(25.5);
  print('Total: ${cart.total}');
}
