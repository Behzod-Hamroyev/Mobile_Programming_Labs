import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/cart.dart';
import '../services/checkout_api.dart';

final checkoutApiProvider = Provider((ref) => CheckoutApi());

final cartProvider = NotifierProvider<CartNotifier, CartState>(CartNotifier.new);

final canUndoProvider = Provider((ref) {
  ref.watch(cartProvider);
  return ref.read(cartProvider.notifier).canUndo;
});

class CartNotifier extends Notifier<CartState> {
  final _history = <CartState>[];

  @override
  CartState build() => const CartState();

  bool get canUndo => _history.isNotEmpty;

  void _mutate(CartState next) {
    if (next == state) return;
    _history.add(state);
    state = next;
  }

  void add(Product p) => _mutate(state.copyWith(lines: state.lines.withProduct(p)));

  void remove(String id) => _mutate(state.copyWith(lines: state.lines.without(id)));

  void changeQty(String id, int delta) =>
      _mutate(state.copyWith(lines: state.lines.changeQty(id, delta)));

  void applyCoupon(String code) {
    if (code.toUpperCase() == couponCode) {
      _mutate(state.copyWith(coupon: couponCode, couponError: ''));
    } else {
      _mutate(state.copyWith(coupon: '', couponError: 'Unknown coupon'));
    }
  }

  void undo() {
    if (_history.isEmpty) return;
    state = _history.removeLast();
  }

  Future<void> checkout() async {
    final api = ref.read(checkoutApiProvider);
    state = state.copyWith(status: CheckoutStatus.submitting);
    try {
      final id = await api.submit(state.total);
      _history.clear();
      state = CartState(status: CheckoutStatus.success, orderId: id);
    } on CheckoutException catch (e) {
      state = state.copyWith(status: CheckoutStatus.failure, checkoutError: e.message);
    }
  }
}
