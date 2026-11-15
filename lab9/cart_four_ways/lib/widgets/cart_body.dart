import 'package:flutter/material.dart';
import '../models/cart.dart';

class CartBody extends StatefulWidget {
  const CartBody({
    super.key,
    required this.lines,
    required this.couponError,
    required this.submitting,
    required this.summary,
    required this.onAdd,
    required this.onQtyChanged,
    required this.onApplyCoupon,
    required this.onCheckout,
  });

  final List<CartLine> lines;
  final String couponError;
  final bool submitting;
  final Widget summary;
  final void Function(Product) onAdd;
  final void Function(String productId, int delta) onQtyChanged;
  final void Function(String code) onApplyCoupon;
  final VoidCallback onCheckout;

  @override
  State<CartBody> createState() => _CartBodyState();
}

class _CartBodyState extends State<CartBody> {
  final _coupon = TextEditingController();

  @override
  void dispose() {
    _coupon.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(children: [
    Padding(
      padding: const EdgeInsets.all(12),
      child: Wrap(spacing: 8, children: [
        for (final p in catalog)
          ActionChip(
            label: Text('${p.name} · ${p.price.toStringAsFixed(0)}'),
            onPressed: () => widget.onAdd(p),
          ),
      ]),
    ),
    Expanded(
      child: widget.lines.isEmpty
          ? const Center(child: Text('Cart is empty'))
          : ListView(children: [
              for (final l in widget.lines)
                ListTile(
                  key: ValueKey(l.product.id),
                  title: Text(l.product.name),
                  subtitle: Text('× ${l.qty}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove),
                        onPressed: () => widget.onQtyChanged(l.product.id, -1),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add),
                        onPressed: () => widget.onQtyChanged(l.product.id, 1),
                      ),
                    ],
                  ),
                ),
            ]),
    ),
    Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(children: [
        Expanded(
          child: TextField(
            controller: _coupon,
            decoration: InputDecoration(
              labelText: 'Coupon code',
              errorText: widget.couponError.isEmpty ? null : widget.couponError,
            ),
          ),
        ),
        const SizedBox(width: 8),
        OutlinedButton(
          onPressed: () => widget.onApplyCoupon(_coupon.text.trim()),
          child: const Text('Apply'),
        ),
      ]),
    ),
    widget.summary,
    Padding(
      padding: const EdgeInsets.all(12),
      child: FilledButton(
        onPressed: widget.submitting ? null : widget.onCheckout,
        child: widget.submitting
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Text('Checkout'),
      ),
    ),
  ]);
}
