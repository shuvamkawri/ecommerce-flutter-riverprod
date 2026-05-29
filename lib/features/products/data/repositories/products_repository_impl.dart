import '../../domain/entities/product.dart';
import '../../domain/repositories/products_repository.dart';
import '../datasources/products_local_datasource.dart';
import '../datasources/products_remote_datasource.dart';
import '../../../../core/utils/result.dart';

class ProductsRepositoryImpl implements ProductsRepository {
  final ProductsLocalDatasource localDs;
  final ProductsRemoteDatasource? remoteDs;

  const ProductsRepositoryImpl({
    required this.localDs,
    this.remoteDs,
  });

  @override
  Future<Result<List<Product>>> getProducts({String? category}) async {
    final result = await remoteDs!.getProducts(category: category);
    return result.fold(
      onSuccess: (models) => Success(List<Product>.from(models)),
      onFailure: (msg, code) => Failure(msg, statusCode: code),
    );
  }

  @override
  Future<Result<Product>> getProductById(int id) async {
    final result = await remoteDs!.getProductById(id);
    return result.fold(
      onSuccess: Success.new,
      onFailure: (msg, code) => Failure(msg, statusCode: code),
    );
  }

  @override
  Future<Result<List<Product>>> searchProducts(String query) async {
    final result = await remoteDs!.searchProducts(query);
    return result.fold(
      onSuccess: (models) => Success(List<Product>.from(models)),
      onFailure: (msg, code) => Failure(msg, statusCode: code),
    );
  }

  @override
  Future<Result<List<String>>> getCategories() async {
    final result = await remoteDs!.getCategories();
    return result.fold(
      onSuccess: Success.new,
      onFailure: (msg, code) => Failure(msg, statusCode: code),
    );
  }
}
