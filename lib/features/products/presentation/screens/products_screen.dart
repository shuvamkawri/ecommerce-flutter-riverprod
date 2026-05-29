import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/products_provider.dart';
import '../widgets/product_card.dart';
import 'product_detail_screen.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../../../cart/presentation/screens/cart_screen.dart';
import '../../../../core/theme/app_theme.dart';

// ProductsScreen — ConsumerStatefulWidget because it owns a TextEditingController.
//
// WHY ConsumerStatefulWidget over ConsumerWidget + StatefulWidget:
//  ConsumerStatefulWidget merges both — you get a State<> (for local controllers
//  and lifecycle) AND ref in build() without nesting extra widgets.

class ProductsScreen extends ConsumerStatefulWidget {
  const ProductsScreen({super.key});

  @override
  ConsumerState<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends ConsumerState<ProductsScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // WHY ref.watch (not ref.read) for productsProvider:
    // We want this widget to rebuild whenever the async state changes
    // (loading → data, data changes after category filter, etc.).
    final productsAsync = ref.watch(productsProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final selectedCategory = ref.watch(selectedCategoryProvider);

    // WHY ref.watch for cartItemCountProvider:
    // The cart badge in the AppBar updates in real time as the user adds products.
    final cartCount = ref.watch(cartItemCountProvider);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('ShopEase'),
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
              if (cartCount > 0)
                Positioned(
                  right: 6,
                  top: 6,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: AppTheme.secondary,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      cartCount > 99 ? '99+' : '$cartCount',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Search bar ─────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: TextField(
              controller: _searchController,
              onChanged: (q) {
                // WHY ref.read in onChanged:
                // We trigger a one-off mutation; we don't need to rebuild here.
                ref.read(searchQueryProvider.notifier).state = q;
              },
              decoration: InputDecoration(
                hintText: 'Search products...',
                prefixIcon: const Icon(Icons.search, color: AppTheme.textSecondary),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          ref.read(searchQueryProvider.notifier).state = '';
                        },
                      )
                    : null,
              ),
            ),
          ),

          // ── Category chips ─────────────────────────────────────────────────
          categoriesAsync.when(
            data: (cats) => _CategoryChips(
              categories: cats,
              selected: selectedCategory,
              onSelect: (cat) {
                ref.read(selectedCategoryProvider.notifier).state = cat;
              },
            ),
            loading: () => const SizedBox(height: 52),
            error: (err, stack) => const SizedBox(),
          ),

          // ── Product grid ───────────────────────────────────────────────────
          Expanded(
            child: _ProductGrid(
              productsAsync: productsAsync,
              onRefresh: () => ref.read(productsProvider.notifier).refresh(),
            ),
          ),
        ],
      ),
    );
  }
}

// ── CategoryChips ──────────────────────────────────────────────────────────────
class _CategoryChips extends StatelessWidget {
  final List<String> categories;
  final String? selected;
  final ValueChanged<String?> onSelect;

  const _CategoryChips({
    required this.categories,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (ctx, i) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final cat = categories[i];
          final isSelected = cat == 'All'
              ? selected == null
              : selected == cat;
          return ChoiceChip(
            label: Text(
              cat == 'All' ? 'All' : cat[0].toUpperCase() + cat.substring(1),
            ),
            selected: isSelected,
            onSelected: (_) => onSelect(cat == 'All' ? null : cat),
            selectedColor: AppTheme.primary,
            labelStyle: TextStyle(
              color: isSelected ? Colors.white : AppTheme.textPrimary,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
            backgroundColor: AppTheme.surface,
            side: const BorderSide(color: AppTheme.divider),
          );
        },
      ),
    );
  }
}

// ── Product Grid ───────────────────────────────────────────────────────────────
class _ProductGrid extends StatelessWidget {
  final AsyncValue<List<dynamic>> productsAsync;
  final Future<void> Function() onRefresh;

  const _ProductGrid({required this.productsAsync, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return productsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline,
                size: 48, color: AppTheme.textSecondary),
            const SizedBox(height: 12),
            Text(err.toString(),
                style: const TextStyle(color: AppTheme.textSecondary)),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: onRefresh,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
      data: (products) {
        if (products.isEmpty) {
          return const Center(
            child: Text('No products found.',
                style: TextStyle(color: AppTheme.textSecondary)),
          );
        }
        return RefreshIndicator(
          onRefresh: onRefresh,
          child: GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.68,
            ),
            itemCount: products.length,
            itemBuilder: (context, i) {
              final product = products[i];
              return ProductCard(
                product: product,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProductDetailScreen(productId: product.id),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
