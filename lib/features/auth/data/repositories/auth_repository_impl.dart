import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/result.dart';

class AuthRepositoryImpl implements AuthRepository {
  final SharedPreferences _prefs;
  final AuthRemoteDatasource _remoteDs;

  const AuthRepositoryImpl(this._prefs, this._remoteDs);

  @override
  Future<Result<User>> login({
    required String email,
    required String password,
  }) async {
    final result = await _remoteDs.login(email: email, password: password);
    final model = result.dataOrNull;
    if (model != null) {
      if (model.token != null) {
        await _prefs.setString(AppConstants.tokenKey, model.token!);
      }
      if (model.refreshToken != null) {
        await _prefs.setString(AppConstants.refreshTokenKey, model.refreshToken!);
      }
      await _prefs.setString(AppConstants.userIdKey, model.id.toString());
      return Success(model);
    }
    return Failure(result.errorOrNull ?? 'Login failed');
  }

  @override
  Future<Result<User>> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    final result = await _remoteDs.register(
      firstName: firstName,
      lastName: lastName,
      email: email,
      password: password,
    );
    final model = result.dataOrNull;
    if (model != null) {
      if (model.token != null) {
        await _prefs.setString(AppConstants.tokenKey, model.token!);
      }
      if (model.refreshToken != null) {
        await _prefs.setString(AppConstants.refreshTokenKey, model.refreshToken!);
      }
      await _prefs.setString(AppConstants.userIdKey, model.id.toString());
      return Success(model);
    }
    return Failure(result.errorOrNull ?? 'Registration failed');
  }

  @override
  Future<Result<void>> logout() async {
    await _prefs.remove(AppConstants.tokenKey);
    await _prefs.remove(AppConstants.refreshTokenKey);
    await _prefs.remove(AppConstants.userIdKey);
    return const Success(null);
  }

  @override
  Future<Result<User?>> getCurrentUser() async {
    final token = _prefs.getString(AppConstants.tokenKey);
    if (token == null || token.isEmpty) return const Success(null);
    final result = await _remoteDs.getProfile();
    return result.fold(
      onSuccess: (user) => Success<User?>(user),
      onFailure: (_, __) => const Success(null),
    );
  }
}
