import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/products_provider.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../../../cart/presentation/screens/cart_screen.dart';
import '../../../../core/theme/app_theme.dart';

class ProductDetailScreen extends ConsumerWidget {
  final int productId;
  const ProductDetailScreen({super.key, required this.productId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // WHY productDetailProvider.family(productId):
    // Each productId gets its own autoDisposed provider instance — data is cached
    // while the screen is open and released when the user navigates away.
    final productAsync = ref.watch(productDetailProvider(productId));

    // WHY ref.watch for isInCart (not read):
    // The Add-to-Cart button animates between "Add" and "In Cart" in real time.
    final isInCart =
        ref.watch(cartProvider).any((item) => item.product.id == productId);

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: productAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text(err.toString())),
        data: (product) => CustomScrollView(
          slivers: [
            // ── App bar with hero image ──────────────────────────────────────
            SliverAppBar(
              expandedHeight: 300,
              pinned: true,
              backgroundColor: AppTheme.surface,
              foregroundColor: AppTheme.textPrimary,
              flexibleSpace: FlexibleSpaceBar(
                background: Image.network(
                  product.thumbnail,
                  fit: BoxFit.contain,
                  errorBuilder: (ctx, err, stack) => Container(
                    color: AppTheme.background,
                    child: const Icon(Icons.image_not_supported_outlined,
                        size: 80, color: AppTheme.textSecondary),
                  ),
                ),
              ),
              actions: [
                Stack(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.shopping_bag_outlined),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const CartScreen()),
                      ),
                    ),
                    if (ref.watch(cartItemCountProvider) > 0)
                      Positioned(
                        right: 6,
                        top: 6,
                        child: Container(
                          width: 16,
                          height: 16,
                          decoration: const BoxDecoration(
                            color: AppTheme.secondary,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              '${ref.watch(cartItemCountProvider)}',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),

            // ── Product details ────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Category chip
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        product.category.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.primary,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Title
                    Text(product.title,
                        style: Theme.of(context).textTheme.headlineMedium),
                    const SizedBox(height: 4),

                    // Brand
                    if (product.brand.isNotEmpty)
                      Text('by ${product.brand}',
                          style: const TextStyle(
                              color: AppTheme.textSecondary, fontSize: 13)),
                    const SizedBox(height: 16),

                    // Price row
                    Row(
                      children: [
                        Text(
                          '\$${product.discountedPrice.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.primary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        if (product.hasDiscount) ...[
                          Text(
                            '\$${product.price.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 16,
                              color: AppTheme.textSecondary,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppTheme.secondary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '${product.discountPercentage.toInt()}% OFF',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.secondary,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Rating + stock
                    Row(
                      children: [
                        ...List.generate(
                          5,
                          (i) => Icon(
                            i < product.rating.round()
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            size: 18,
                            color: Colors.amber,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${product.rating} · ${product.stock} in stock',
                          style: const TextStyle(
                              fontSize: 13, color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    const Divider(color: AppTheme.divider),
                    const SizedBox(height: 16),

                    // Description
                    const Text('Description',
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary)),
                    const SizedBox(height: 8),
                    Text(
                      product.description,
                      style: const TextStyle(
                          fontSize: 14,
                          color: AppTheme.textSecondary,
                          height: 1.6),
                    ),
                    const SizedBox(height: 100), // Space for bottom bar
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      // ── Add to Cart bottom bar ─────────────────────────────────────────────
      bottomNavigationBar: productAsync.whenData((product) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      // WHY ref.read in button handler (not ref.watch):
                      // We only need the notifier to call a method.
                      // Reading inside the handler avoids creating a subscription.
                      ref.read(cartProvider.notifier).addItem(product);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                              isInCart
                                  ? '${product.title} qty updated!'
                                  : '${product.title} added to cart!'),
                          duration: const Duration(seconds: 2),
                          behavior: SnackBarBehavior.floating,
                          backgroundColor: AppTheme.primary,
                        ),
                      );
                    },
                    icon: Icon(
                        isInCart ? Icons.shopping_bag : Icons.add_shopping_cart),
                    label: Text(isInCart ? 'Add More' : 'Add to Cart'),
                  ),
                ),
              ],
            ),
          ),
        );
      }).valueOrNull ??
          const SizedBox(),
    );
  }
}
