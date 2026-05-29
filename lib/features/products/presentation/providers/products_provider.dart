import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/products_repository.dart';
import '../../data/datasources/products_local_datasource.dart';
import '../../data/datasources/products_remote_datasource.dart';
import '../../data/repositories/products_repository_impl.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/utils/result.dart';

// ══════════════════════════════════════════════════════════════════════════════
// DEPENDENCY PROVIDERS
// WHY: Riverpod's dependency graph — each provider only knows about the layer
// directly below it. Tests override leaf providers; everything above adapts.
// ══════════════════════════════════════════════════════════════════════════════

// Datasource providers — the lowest layer Riverpod manages.
// WHY ref.onDispose is not needed here: ProductsLocalDatasource is stateless.
final productsLocalDatasourceProvider =
    Provider<ProductsLocalDatasource>((ref) {
  return const ProductsLocalDatasource();
});

final productsRemoteDatasourceProvider =
    Provider<ProductsRemoteDatasource>((ref) {
  final client = ref.watch(httpClientProvider);
  return ProductsRemoteDatasource(client);
});

// Repository provider — wires datasources into the impl.
// WHY Provider<ProductsRepository> (abstract type):
//  Tests override this with a FakeProductsRepository — providers, screens,
//  and use-cases above never see the concrete class.
final productsRepositoryProvider = Provider<ProductsRepository>((ref) {
  return ProductsRepositoryImpl(
    localDs: ref.watch(productsLocalDatasourceProvider),
    remoteDs: ref.watch(productsRemoteDatasourceProvider),
  );
});

// ══════════════════════════════════════════════════════════════════════════════
// STATE PROVIDERS
// ══════════════════════════════════════════════════════════════════════════════

// Selected category filter — simple StateProvider because it's a single value.
// WHY StateProvider: no async, no complex logic — just a piece of UI state.
// Any widget reads ref.watch(selectedCategoryProvider) and rebuilds on change.
final selectedCategoryProvider = StateProvider<String?>((ref) => null);

// Products list — AsyncNotifierProvider because fetching is asynchronous.
//
// WHY AsyncNotifier over FutureProvider:
//  • FutureProvider is read-only — can't trigger refresh or category changes.
//  • AsyncNotifier exposes a build() that auto-fetches on first watch, AND
//    provides methods (refresh, filterByCategory) that mutate state explicitly.
//  • The UI gets AsyncValue<List<Product>> for free — .when(data, loading, error)
//    handles all states without manual bool flags.
class ProductsNotifier extends AsyncNotifier<List<Product>> {
  @override
  Future<List<Product>> build() async {
    // WHY ref.watch inside build():
    // Riverpod auto-reruns build() whenever selectedCategoryProvider changes,
    // so filtering is reactive — no manual listener setup needed.
    final category = ref.watch(selectedCategoryProvider);
    return _fetch(category);
  }

  Future<List<Product>> _fetch(String? category) async {
    final repo = ref.read(productsRepositoryProvider);
    final result = await repo.getProducts(category: category);
    return result.fold(
      onSuccess: (data) => data,
      onFailure: (msg, _) => throw Exception(msg),
    );
  }

  Future<void> refresh() async {
    // WHY AsyncValue.guard: wraps the future and catches exceptions automatically,
    // setting state to AsyncError on failure instead of crashing.
    state = const AsyncLoading();
    final category = ref.read(selectedCategoryProvider);
    state = await AsyncValue.guard(() => _fetch(category));
  }
}

final productsProvider =
    AsyncNotifierProvider<ProductsNotifier, List<Product>>(
  ProductsNotifier.new,
);

// ── Product detail — auto-disposed when the detail screen pops ────────────────
// WHY .family: each product id gets its own isolated provider instance.
// WHY .autoDispose: when the detail screen is dismissed, Riverpod drops the
// cached value — no stale data if the user navigates back then to a different product.
final productDetailProvider = FutureProvider.autoDispose
    .family<Product, int>((ref, productId) async {
  final repo = ref.read(productsRepositoryProvider);
  final result = await repo.getProductById(productId);
  return result.fold(
    onSuccess: (p) => p,
    onFailure: (msg, _) => throw Exception(msg),
  );
});

// ── Categories ─────────────────────────────────────────────────────────────────
// WHY FutureProvider: categories are read-only and fetched once.
// No mutation needed — FutureProvider is the simplest right tool.
final categoriesProvider = FutureProvider<List<String>>((ref) async {
  final repo = ref.read(productsRepositoryProvider);
  final result = await repo.getCategories();
  return result.fold(
    onSuccess: (cats) => cats,
    onFailure: (msg, _) => throw Exception(msg),
  );
});

// ── Search ─────────────────────────────────────────────────────────────────────
final searchQueryProvider = StateProvider<String>((ref) => '');

final searchResultsProvider =
    FutureProvider.autoDispose<List<Product>>((ref) async {
  final query = ref.watch(searchQueryProvider);
  if (query.trim().isEmpty) return [];

  final repo = ref.read(productsRepositoryProvider);
  final result = await repo.searchProducts(query);
  return result.fold(
    onSuccess: (products) => products,
    onFailure: (msg, _) => throw Exception(msg),
  );
});
