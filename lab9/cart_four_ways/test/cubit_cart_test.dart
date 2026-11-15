import 'package:bloc_test/bloc_test.dart';
import 'package:cart_four_ways/cubit/cart_cubit.dart';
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

  blocTest<CartCubit, CartState>(
    'two keyboards and SAVE10 emit three states',
    build: () => CartCubit(api),
    act: (cubit) {
      cubit.add(keyboard);
      cubit.add(keyboard);
      cubit.applyCoupon('SAVE10');
    },
    expect: () => [
      CartState(lines: oneKeyboard),
      CartState(lines: twoKeyboards),
      CartState(lines: twoKeyboards, coupon: couponCode),
    ],
  );

  blocTest<CartCubit, CartState>(
    'a declined checkout emits submitting then failure',
    build: () {
      when(() => api.submit(any())).thenThrow(const CheckoutException('Card declined'));
      return CartCubit(api);
    },
    act: (cubit) async {
      cubit.add(keyboard);
      await cubit.checkout();
    },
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
}
