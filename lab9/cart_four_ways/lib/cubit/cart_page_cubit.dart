import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/cart.dart';
import '../services/checkout_api.dart';
import '../widgets/cart_body.dart';
import '../widgets/summary_card.dart';
import 'cart_cubit.dart';

class CubitCartPage extends StatelessWidget {
  const CubitCartPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => CartCubit(CheckoutApi()),
    child: const CubitCartView(),
  );
}

class CubitCartView extends StatelessWidget {
  const CubitCartView({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.read<CartCubit>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cart · Cubit'),
        actions: [
          BlocSelector<CartCubit, CartState, bool>(
            selector: (state) => state.canUndo,
            builder: (context, canUndo) => IconButton(
              icon: const Icon(Icons.undo),
              tooltip: 'Undo',
              onPressed: canUndo ? cart.undo : null,
            ),
          ),
        ],
      ),
      body: BlocListener<CartCubit, CartState>(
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
        child: BlocBuilder<CartCubit, CartState>(
          builder: (context, state) => CartBody(
            lines: state.lines,
            couponError: state.couponError,
            submitting: state.status == CheckoutStatus.submitting,
            summary: const CubitSummaryCard(),
            onAdd: cart.add,
            onQtyChanged: cart.changeQty,
            onApplyCoupon: cart.applyCoupon,
            onCheckout: cart.checkout,
          ),
        ),
      ),
    );
  }
}

class CubitSummaryCard extends StatelessWidget {
  const CubitSummaryCard({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocSelector<CartCubit, CartState, (int, double, double, double)>(
        selector: (state) => (state.itemCount, state.subtotal, state.discount, state.total),
        builder: (context, totals) {
          final (itemCount, subtotal, discount, total) = totals;
          debugPrint('cubit summary rebuild: total $total');
          return SummaryCard(
            itemCount: itemCount,
            subtotal: subtotal,
            discount: discount,
            total: total,
          );
        },
      );
}
