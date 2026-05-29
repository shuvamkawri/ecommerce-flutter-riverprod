import '../../domain/entities/product.dart';
import '../../domain/repositories/products_repository.dart';
import '../datasources/products_local_datasource.dart';
import '../datasources/products_remote_datasource.dart';
import '../../../../core/utils/result.dart';

// ProductsRepositoryImpl — bridges datasource(s) to the domain layer.
//
// WHY this class:
//  • Domain/presentation only knows about ProductsRepository (abstract).
//    This impl decides: local mock or remote API? Cache-first or network-first?
//  • Maps data models (ProductModel) → domain entities (Product) so the domain
//    layer never imports data-layer types.
//
// Current strategy: LOCAL only (static mock).
// TO SWITCH TO API:
//   1. Comment out localDs usage, uncomment remoteDs usage.
//   2. No other file changes needed.

class ProductsRepositoryImpl implements ProductsRepository {
  final ProductsLocalDatasource localDs;
  final ProductsRemoteDatasource? remoteDs; // null until API is ready

  const ProductsRepositoryImpl({
    required this.localDs,
    this.remoteDs,
  });

  @override
  Future<Result<List<Product>>> getProducts({String? category}) async {
    // ── STATIC PHASE ──────────────────────────────────────────────────────────
    final result = await localDs.getProducts(category: category);
    // ── API PHASE (uncomment when ready) ──────────────────────────────────────
    // final result = await remoteDs!.getProducts(category: category);

    return result.fold(
      onSuccess: (models) => Success(List<Product>.from(models)),
      onFailure: (msg, code) => Failure(msg, statusCode: code),
    );
  }

  @override
  Future<Result<Product>> getProductById(int id) async {
    final result = await localDs.getProductById(id);
    // final result = await remoteDs!.getProductById(id);

    return result.fold(
      onSuccess: Success.new,
      onFailure: (msg, code) => Failure(msg, statusCode: code),
    );
  }

  @override
  Future<Result<List<Product>>> searchProducts(String query) async {
    final result = await localDs.searchProducts(query);
    // final result = await remoteDs!.searchProducts(query);

    return result.fold(
      onSuccess: (models) => Success(List<Product>.from(models)),
      onFailure: (msg, code) => Failure(msg, statusCode: code),
    );
  }

  @override
  Future<Result<List<String>>> getCategories() async {
    final result = await localDs.getCategories();
    // final result = await remoteDs!.getCategories();

    return result.fold(
      onSuccess: Success.new,
      onFailure: (msg, code) => Failure(msg, statusCode: code),
    );
  }
}
