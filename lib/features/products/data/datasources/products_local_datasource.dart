import '../models/product_model.dart';
import '../../../../core/utils/result.dart';

// ProductsLocalDatasource — returns static mock data.
//
// WHY a dedicated local datasource:
//  • Static data mirrors the EXACT same method signatures as the remote datasource.
//    The repository impl (products_repository_impl.dart) decides which to call —
//    so toggling from static → live API is a one-line change in the provider, not
//    a refactor across the codebase.
//  • In production this datasource can serve as the offline/cache layer:
//    store API responses in SharedPreferences or SQLite and serve them here when
//    there is no connectivity.
//
// TO SWITCH TO API: in productsRepositoryProvider (products_provider.dart),
// swap ProductsLocalDatasource for ProductsRemoteDatasource.

class ProductsLocalDatasource {
  const ProductsLocalDatasource();

  Future<Result<List<ProductModel>>> getProducts({String? category}) async {
    // Simulate network latency so the loading state is visible during development.
    await Future.delayed(const Duration(milliseconds: 400));

    final all = ProductModel.mockProducts;
    if (category == null || category == 'All') {
      return Success(all);
    }
    return Success(all.where((p) => p.category == category).toList());
  }

  Future<Result<ProductModel>> getProductById(int id) async {
    await Future.delayed(const Duration(milliseconds: 200));

    final product = ProductModel.mockProducts
        .where((p) => p.id == id)
        .firstOrNull;

    if (product == null) {
      return const Failure('Product not found.', statusCode: 404);
    }
    return Success(product);
  }

  Future<Result<List<ProductModel>>> searchProducts(String query) async {
    await Future.delayed(const Duration(milliseconds: 300));

    final q = query.toLowerCase();
    final results = ProductModel.mockProducts
        .where((p) =>
            p.title.toLowerCase().contains(q) ||
            p.description.toLowerCase().contains(q) ||
            p.brand.toLowerCase().contains(q) ||
            p.category.toLowerCase().contains(q))
        .toList();

    return Success(results);
  }

  Future<Result<List<String>>> getCategories() async {
    await Future.delayed(const Duration(milliseconds: 100));
    return Success(ProductModel.mockCategories);
  }
}
