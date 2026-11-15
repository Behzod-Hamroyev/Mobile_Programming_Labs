import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/cart.dart';
import '../services/checkout_api.dart';

class CartCubit extends Cubit<CartState> {
  CartCubit(this._api) : super(const CartState());

  final CheckoutApi _api;

  void _mutate(CartState next) {
    if (next == state) return;
    emit(next.copyWith(history: [...state.history, state]));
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
    if (!state.canUndo) return;
    emit(state.history.last);
  }

  Future<void> checkout() async {
    emit(state.copyWith(status: CheckoutStatus.submitting));
    try {
      final id = await _api.submit(state.total);
      if (isClosed) return;
      emit(CartState(status: CheckoutStatus.success, orderId: id));
    } on CheckoutException catch (e) {
      if (isClosed) return;
      emit(state.copyWith(status: CheckoutStatus.failure, checkoutError: e.message));
    }
  }

  @override
  void onChange(Change<CartState> change) {
    super.onChange(change);
    debugPrint('cubit onChange: ${change.nextState}');
  }
}
