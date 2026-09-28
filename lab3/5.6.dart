/// Represents a single item in an online store.
class Product {
  /// The unique identifier of the product.
  final int id;

  /// The display name of the product.
  final String name;

  /// The price of the product in USD.
  final double price;

  /// Creates a [Product] with the given [id], [name], and [price].
  Product(this.id, this.name, this.price);

  /// Returns the price formatted as a currency string.
  String get formattedPrice => '\$${price.toStringAsFixed(2)}';
}

void main() {
  final product = Product(1, 'Keyboard', 49.99);
  print('${product.name}: ${product.formattedPrice}');
}
