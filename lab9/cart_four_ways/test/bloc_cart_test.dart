import 'package:bloc_test/bloc_test.dart';
import 'package:cart_four_ways/bloc/cart_bloc.dart';
import 'package:cart_four_ways/bloc/cart_event.dart';
import 'package:cart_four_ways/models/cart.dart';
import 'package:cart_four_ways/services/checkout_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCheckoutApi extends Mock implements CheckoutApi {}

final keyboard = catalog.first;
final oneKeyboard = [CartLine(product: keyboard, qty: 1)];
final twoKeyboards = [CartLine(product: keyboard, qty: 2)];

void main() {
  late MockCheckoutApi api;

  setUp(() => api = MockCheckoutApi());

  blocTest<CartBloc, CartState>(
    'two keyboards and SAVE10 emit three states',
    build: () => CartBloc(api),
    act: (bloc) => bloc
      ..add(CartProductAdded(keyboard))
      ..add(CartProductAdded(keyboard))
      ..add(const CartCouponApplied('SAVE10')),
    expect: () => [
      CartState(lines: oneKeyboard),
      CartState(lines: twoKeyboards),
      CartState(lines: twoKeyboards, coupon: couponCode),
    ],
  );

  blocTest<CartBloc, CartState>(
    'a declined checkout emits submitting then failure',
    build: () {
      when(() => api.submit(any())).thenThrow(const CheckoutException('Card declined'));
      return CartBloc(api);
    },
    act: (bloc) => bloc
      ..add(CartProductAdded(keyboard))
      ..add(const CartCheckoutRequested()),
    expect: () => [
      CartState(lines: oneKeyboard),
      CartState(lines: oneKeyboard, status: CheckoutStatus.submitting),
      CartState(
        lines: oneKeyboard,
        status: CheckoutStatus.failure,
        checkoutError: 'Card declined',
      ),
    ],
  );

  blocTest<CartBloc, CartState>(
    'droppable keeps the second checkout request from submitting',
    build: () {
      when(() => api.submit(any())).thenAnswer((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 100));
        return 'ORD-1';
      });
      return CartBloc(api);
    },
    act: (bloc) => bloc
      ..add(const CartCheckoutRequested())
      ..add(const CartCheckoutRequested()),
    wait: const Duration(milliseconds: 300),
    expect: () => [
      const CartState(status: CheckoutStatus.submitting),
      const CartState(status: CheckoutStatus.success, orderId: 'ORD-1'),
    ],
  );
}
