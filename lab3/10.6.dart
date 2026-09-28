abstract class DiscountStrategy {
  double apply(double price);
}

class NoDiscount implements DiscountStrategy {
  @override
  double apply(double price) => price;
}

class PercentageDiscount implements DiscountStrategy {
  final double percentage;
  PercentageDiscount(this.percentage);

  @override
  double apply(double price) => price - (price * percentage / 100);
}

class Checkout {
  final DiscountStrategy strategy;
  Checkout(this.strategy);

  double total(double price) => strategy.apply(price);
}

void main() {
  final checkout = Checkout(PercentageDiscount(10));
  print(checkout.total(100));
}
