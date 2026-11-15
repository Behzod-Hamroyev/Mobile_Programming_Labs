import 'package:flutter/material.dart';
import '../models/cart.dart';
import '../services/checkout_api.dart';
import '../widgets/cart_body.dart';
import '../widgets/summary_card.dart';

class SetStateCartPage extends StatefulWidget {
  const SetStateCartPage({super.key});

  @override
  State<SetStateCartPage> createState() => _SetStateCartPageState();
}

class _SetStateCartPageState extends State<SetStateCartPage> {
  final _api = CheckoutApi();
  final List<CartState> _history = [];
  CartState _state = const CartState();

  void _mutate(CartState next) {
    if (next == _state) return;
    setState(() {
      _history.add(_state);
      _state = next;
    });
  }

  void _add(Product p) => _mutate(_state.copyWith(lines: _state.lines.withProduct(p)));

  void _changeQty(String id, int delta) =>
      _mutate(_state.copyWith(lines: _state.lines.changeQty(id, delta)));

  void _applyCoupon(String code) {
    if (code.toUpperCase() == couponCode) {
      _mutate(_state.copyWith(coupon: couponCode, couponError: ''));
    } else {
      _mutate(_state.copyWith(coupon: '', couponError: 'Unknown coupon'));
    }
  }

  void _undo() {
    if (_history.isEmpty) return;
    setState(() => _state = _history.removeLast());
  }

  Future<void> _checkout() async {
    setState(() => _state = _state.copyWith(status: CheckoutStatus.submitting));
    try {
      final id = await _api.submit(_state.total);
      if (!mounted) return;
      setState(() {
        _history.clear();
        _state = CartState(status: CheckoutStatus.success, orderId: id);
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Order $id placed')));
    } on CheckoutException catch (e) {
      if (!mounted) return;
      setState(() => _state = _state.copyWith(
        status: CheckoutStatus.failure,
        checkoutError: e.message,
      ));
      ScaffoldMessenger.of(context).showMaterialBanner(MaterialBanner(
        content: Text(e.message),
        actions: [
          TextButton(
            onPressed: ScaffoldMessenger.of(context).hideCurrentMaterialBanner,
            child: const Text('Dismiss'),
          ),
        ],
      ));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Cart · setState'),
      actions: [
        IconButton(
          icon: const Icon(Icons.undo),
          tooltip: 'Undo',
          onPressed: _history.isEmpty ? null : _undo,
        ),
      ],
    ),
    body: CartBody(
      lines: _state.lines,
      couponError: _state.couponError,
      submitting: _state.status == CheckoutStatus.submitting,
      summary: SummaryCard(
        itemCount: _state.itemCount,
        subtotal: _state.subtotal,
        discount: _state.discount,
        total: _state.total,
      ),
      onAdd: _add,
      onQtyChanged: _changeQty,
      onApplyCoupon: _applyCoupon,
      onCheckout: _checkout,
    ),
  );
}
