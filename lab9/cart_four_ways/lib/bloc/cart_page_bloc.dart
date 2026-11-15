import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/cart.dart';
import '../services/checkout_api.dart';
import '../widgets/cart_body.dart';
import '../widgets/summary_card.dart';
import 'cart_bloc.dart';
import 'cart_event.dart';

class BlocCartPage extends StatelessWidget {
  const BlocCartPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => CartBloc(CheckoutApi()),
    child: const BlocCartView(),
  );
}

class BlocCartView extends StatelessWidget {
  const BlocCartView({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.read<CartBloc>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cart · Bloc'),
        actions: [
          BlocSelector<CartBloc, CartState, bool>(
            selector: (state) => state.canUndo,
            builder: (context, canUndo) => IconButton(
              icon: const Icon(Icons.undo),
              tooltip: 'Undo',
              onPressed: canUndo ? () => cart.add(const CartUndone()) : null,
            ),
          ),
        ],
      ),
      body: BlocListener<CartBloc, CartState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: (context, state) {
          final messenger = ScaffoldMessenger.of(context);
          if (state.status == CheckoutStatus.success) {
            messenger.showSnackBar(SnackBar(content: Text('Order ${state.orderId} placed')));
          }
          if (state.status == CheckoutStatus.failure) {
            messenger.showMaterialBanner(MaterialBanner(
              content: Text(state.checkoutError),
              actions: [
                TextButton(
                  onPressed: messenger.hideCurrentMaterialBanner,
                  child: const Text('Dismiss'),
                ),
              ],
            ));
          }
        },
        child: BlocBuilder<CartBloc, CartState>(
          builder: (context, state) => CartBody(
            lines: state.lines,
            couponError: state.couponError,
            submitting: state.status == CheckoutStatus.submitting,
            summary: const BlocSummaryCard(),
            onAdd: (product) => cart.add(CartProductAdded(product)),
            onQtyChanged: (id, delta) => cart.add(CartQtyChanged(id, delta)),
            onApplyCoupon: (code) => cart.add(CartCouponApplied(code)),
            onCheckout: () => cart.add(const CartCheckoutRequested()),
          ),
        ),
      ),
    );
  }
}

class BlocSummaryCard extends StatelessWidget {
  const BlocSummaryCard({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocSelector<CartBloc, CartState, (int, double, double, double)>(
        selector: (state) => (state.itemCount, state.subtotal, state.discount, state.total),
        builder: (context, totals) {
          final (itemCount, subtotal, discount, total) = totals;
          debugPrint('bloc summary rebuild: total $total');
          return SummaryCard(
            itemCount: itemCount,
            subtotal: subtotal,
            discount: discount,
            total: total,
          );
        },
      );
}
