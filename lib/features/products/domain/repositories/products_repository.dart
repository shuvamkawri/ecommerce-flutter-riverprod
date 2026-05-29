import '../entities/product.dart';
import '../../../../core/utils/result.dart';

// ProductsRepository — abstract contract for the products data layer.
//
// WHY an abstract repository:
//  • Presentation and domain layers depend on this interface, not the concrete
//    implementation. Swapping from static → real API only changes the impl class.
//  • Tests can implement this interface with a fake that returns predetermined
//    data — no network, no http.Client, no mocking framework needed.

abstract class ProductsRepository {
  /// Returns all products, optionally filtered by [category].
  Future<Result<List<Product>>> getProducts({String? category});

  /// Returns a single product by [id].
  Future<Result<Product>> getProductById(int id);

  /// Returns products matching the [query] string.
  Future<Result<List<Product>>> searchProducts(String query);

  /// Returns all available categories.
  Future<Result<List<String>>> getCategories();
}
