import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/cart.dart';
import '../services/checkout_api.dart';
import 'cart_event.dart';

bool isUndoable(CartEvent event) => switch (event) {
  CartProductAdded() => true,
  CartProductRemoved() => true,
  CartQtyChanged() => true,
  CartCouponApplied() => true,
  CartCheckoutRequested() => false,
  CartUndone() => false,
};

class CartBloc extends Bloc<CartEvent, CartState> {
  CartBloc(this._api) : super(const CartState()) {
    on<CartProductAdded>((event, emit) =>
        _mutate(event, emit, state.copyWith(lines: state.lines.withProduct(event.product))));
    on<CartProductRemoved>((event, emit) =>
        _mutate(event, emit, state.copyWith(lines: state.lines.without(event.productId))));
    on<CartQtyChanged>((event, emit) => _mutate(
      event,
      emit,
      state.copyWith(lines: state.lines.changeQty(event.productId, event.delta)),
    ));
    on<CartCouponApplied>((event, emit) {
      if (event.code.toUpperCase() == couponCode) {
        _mutate(event, emit, state.copyWith(coupon: couponCode, couponError: ''));
      } else {
        _mutate(event, emit, state.copyWith(coupon: '', couponError: 'Unknown coupon'));
      }
    });
    on<CartUndone>((event, emit) {
      if (state.canUndo) emit(state.history.last);
    });
    on<CartCheckoutRequested>(_onCheckoutRequested, transformer: droppable());
  }

  final CheckoutApi _api;

  void _mutate(CartEvent event, Emitter<CartState> emit, CartState next) {
    if (next == state) return;
    emit(isUndoable(event) ? next.copyWith(history: [...state.history, state]) : next);
  }

  Future<void> _onCheckoutRequested(
    CartCheckoutRequested event,
    Emitter<CartState> emit,
  ) async {
    emit(state.copyWith(status: CheckoutStatus.submitting));
    try {
      final id = await _api.submit(state.total);
      if (emit.isDone) return;
      emit(CartState(status: CheckoutStatus.success, orderId: id));
    } on CheckoutException catch (e) {
      if (emit.isDone) return;
      emit(state.copyWith(status: CheckoutStatus.failure, checkoutError: e.message));
    }
  }
}
