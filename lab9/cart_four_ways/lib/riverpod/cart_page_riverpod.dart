import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/cart.dart';
import '../widgets/cart_body.dart';
import '../widgets/summary_card.dart';
import 'cart_notifier.dart';

class RiverpodCartPage extends ConsumerWidget {
  const RiverpodCartPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(cartProvider);
    final cart = ref.read(cartProvider.notifier);
    final canUndo = ref.watch(canUndoProvider);

    ref.listen(cartProvider.select((s) => s.status), (previous, next) {
      final messenger = ScaffoldMessenger.of(context);
      if (next == CheckoutStatus.success) {
        messenger.showSnackBar(
          SnackBar(content: Text('Order ${ref.read(cartProvider).orderId} placed')),
        );
      }
      if (next == CheckoutStatus.failure) {
        messenger.showMaterialBanner(MaterialBanner(
          content: Text(ref.read(cartProvider).checkoutError),
          actions: [
            TextButton(
              onPressed: messenger.hideCurrentMaterialBanner,
              child: const Text('Dismiss'),
            ),
          ],
        ));
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cart · Riverpod'),
        actions: [
          IconButton(
            icon: const Icon(Icons.undo),
            tooltip: 'Undo',
            onPressed: canUndo ? cart.undo : null,
          ),
        ],
      ),
      body: CartBody(
        lines: state.lines,
        couponError: state.couponError,
        submitting: state.status == CheckoutStatus.submitting,
        summary: const RiverpodSummaryCard(),
        onAdd: cart.add,
        onQtyChanged: cart.changeQty,
        onApplyCoupon: cart.applyCoupon,
        onCheckout: cart.checkout,
      ),
    );
  }
}

class RiverpodSummaryCard extends ConsumerWidget {
  const RiverpodSummaryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (itemCount, subtotal, discount, total) = ref.watch(
      cartProvider.select((s) => (s.itemCount, s.subtotal, s.discount, s.total)),
    );
    debugPrint('riverpod summary rebuild: total $total');
    return SummaryCard(
      itemCount: itemCount,
      subtotal: subtotal,
      discount: discount,
      total: total,
    );
  }
}
