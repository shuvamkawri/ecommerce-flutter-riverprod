import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/cart_provider.dart';
import '../../../../core/theme/app_theme.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // WHY ref.watch: cart list, total, and empty state all need to rebuild
    // the UI when any item is added, removed, or quantity changed.
    final cartItems  = ref.watch(cartProvider);
    final total      = ref.watch(cartTotalProvider);
    final isEmpty    = ref.watch(cartIsEmptyProvider);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text('Cart (${ref.watch(cartItemCountProvider)})'),
        actions: [
          if (!isEmpty)
            TextButton(
              onPressed: () => ref.read(cartProvider.notifier).clearCart(),
              child: const Text('Clear all',
                  style: TextStyle(color: AppTheme.secondary)),
            ),
        ],
      ),
      body: isEmpty
          ? _EmptyCart(onShop: () => Navigator.pop(context))
          : Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: cartItems.length,
                    separatorBuilder: (ctx, i) => const SizedBox(height: 12),
                    itemBuilder: (_, i) {
                      final item = cartItems[i];
                      return _CartItemTile(
                        product: item.product,
                        quantity: item.quantity,
                        onRemove: () => ref
                            .read(cartProvider.notifier)
                            .removeItem(item.product.id),
                        onQtyChanged: (qty) => ref
                            .read(cartProvider.notifier)
                            .updateQuantity(item.product.id, qty),
                      );
                    },
                  ),
                ),

                // ── Order summary ──────────────────────────────────────────
                _OrderSummary(total: total),
              ],
            ),
    );
  }
}

// ── CartItemTile ──────────────────────────────────────────────────────────────
class _CartItemTile extends StatelessWidget {
  final dynamic product;
  final int quantity;
  final VoidCallback onRemove;
  final ValueChanged<int> onQtyChanged;

  const _CartItemTile({
    required this.product,
    required this.quantity,
    required this.onRemove,
    required this.onQtyChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.divider),
      ),
      child: Row(
        children: [
          // Thumbnail
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              product.thumbnail,
              width: 72,
              height: 72,
              fit: BoxFit.cover,
              errorBuilder: (ctx, err, stack) => Container(
                width: 72,
                height: 72,
                color: AppTheme.background,
                child: const Icon(Icons.image_not_supported_outlined,
                    color: AppTheme.textSecondary),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.title,
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  '\$${product.discountedPrice.toStringAsFixed(2)}',
                  style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primary),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),

          // Quantity stepper
          Column(
            children: [
              IconButton(
                onPressed: onRemove,
                icon: const Icon(Icons.delete_outline,
                    size: 18, color: AppTheme.secondary),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _QtyButton(
                    icon: Icons.remove,
                    onTap: () => onQtyChanged(quantity - 1),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      '$quantity',
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w700),
                    ),
                  ),
                  _QtyButton(
                    icon: Icons.add,
                    onTap: () => onQtyChanged(quantity + 1),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QtyButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _QtyButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: AppTheme.divider),
          color: AppTheme.background,
        ),
        child: Icon(icon, size: 16, color: AppTheme.primary),
      ),
    );
  }
}

// ── Order Summary ─────────────────────────────────────────────────────────────
class _OrderSummary extends StatelessWidget {
  final double total;
  const _OrderSummary({required this.total});

  @override
  Widget build(BuildContext context) {
    const shipping = 5.99;
    final grandTotal = total + shipping;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        border: Border(top: BorderSide(color: AppTheme.divider)),
      ),
      child: Column(
        children: [
          _SummaryRow('Subtotal', '\$${total.toStringAsFixed(2)}'),
          const SizedBox(height: 6),
          _SummaryRow('Shipping', '\$${shipping.toStringAsFixed(2)}'),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(color: AppTheme.divider),
          ),
          _SummaryRow(
            'Total',
            '\$${grandTotal.toStringAsFixed(2)}',
            isBold: true,
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                // TODO: Navigate to checkout screen / call POST /orders/place
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Checkout coming soon!'),
                    behavior: SnackBarBehavior.floating,
                    backgroundColor: AppTheme.primary,
                  ),
                );
              },
              child: Text(
                  'Proceed to Checkout · \$${grandTotal.toStringAsFixed(2)}'),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;
  const _SummaryRow(this.label, this.value, {this.isBold = false});

  @override
  Widget build(BuildContext context) {
    final style = isBold
        ? const TextStyle(
            fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)
        : const TextStyle(fontSize: 14, color: AppTheme.textSecondary);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [Text(label, style: style), Text(value, style: style)],
    );
  }
}

// ── Empty Cart ─────────────────────────────────────────────────────────────────
class _EmptyCart extends StatelessWidget {
  final VoidCallback onShop;
  const _EmptyCart({required this.onShop});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.shopping_bag_outlined,
              size: 80, color: AppTheme.textSecondary),
          const SizedBox(height: 16),
          const Text('Your cart is empty',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary)),
          const SizedBox(height: 8),
          const Text('Add products to get started',
              style: TextStyle(color: AppTheme.textSecondary)),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: onShop,
            child: const Text('Start Shopping'),
          ),
        ],
      ),
    );
  }
}
