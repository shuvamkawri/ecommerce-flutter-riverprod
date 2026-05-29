import 'package:http/http.dart' as http;
import '../models/product_model.dart';
import '../../../../core/network/base_datasource.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/utils/result.dart';

// ProductsRemoteDatasource — calls real API endpoints.
//
// WHY extends BaseDatasource:
//  • GET/POST/PUT/PATCH/DELETE methods with error handling are inherited.
//    This class only declares WHAT endpoint to hit and HOW to parse the response.
//
// CURRENTLY UNUSED — the repository uses ProductsLocalDatasource.
// TO ACTIVATE: in productsRepositoryProvider, replace localDs with remoteDs.
// No other change needed — the repository interface is identical.

class ProductsRemoteDatasource extends BaseDatasource {
  const ProductsRemoteDatasource(super.client);

  Future<Result<List<ProductModel>>> getProducts({
    String? category,
    int limit = 20,
    int skip = 0,
  }) async {
    final path = category != null
        ? ApiConstants.buildPath(
            ApiConstants.productsByCategory, {'category': category})
        : ApiConstants.products;

    return get<List<ProductModel>>(
      path,
      queryParameters: {
        ApiConstants.limitParam: limit,
        ApiConstants.skipParam: skip,
      },
      // dummyjson wraps the list: { "products": [...], "total": N }
      fromJson: (json) => (json['products'] as List)
          .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<Result<ProductModel>> getProductById(int id) async {
    return get<ProductModel>(
      ApiConstants.buildPath(ApiConstants.productDetail, {'id': id.toString()}),
      fromJson: (json) => ProductModel.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<Result<List<ProductModel>>> searchProducts(String query) async {
    return get<List<ProductModel>>(
      ApiConstants.productSearch,
      queryParameters: {ApiConstants.searchParam: query},
      fromJson: (json) => (json['products'] as List)
          .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<Result<List<String>>> getCategories() async {
    return get<List<String>>(
      ApiConstants.categories,
      // dummyjson returns a list of category objects: [{"slug":"...","name":"..."}]
      fromJson: (json) => (json as List)
          .map((e) => e['slug'] as String)
          .toList(),
    );
  }
}

// ── Provider factory helper ────────────────────────────────────────────────────
// Used by the repository provider to construct this datasource.
ProductsRemoteDatasource makeProductsRemoteDatasource(http.Client client) =>
    ProductsRemoteDatasource(client);
