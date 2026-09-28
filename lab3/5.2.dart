void main() {
  int a = 6;
  int b = 3;

  // Multiply a and b together
  int product = a * b;

  /* Divide the product by b to get
     back the original value of a */
  int result = product ~/ b;

  print('Product: $product, Result: $result');
}
