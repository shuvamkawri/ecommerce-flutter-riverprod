import '../entities/user.dart';
import '../../../../core/utils/result.dart';

abstract class AuthRepository {
  Future<Result<User>> login({required String email, required String password});
  Future<Result<User>> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  });
  Future<Result<void>> logout();
  Future<Result<User?>> getCurrentUser();
}
