import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/user_model.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/result.dart';

class AuthRepositoryImpl implements AuthRepository {
  final SharedPreferences _prefs;

  const AuthRepositoryImpl(this._prefs);

  @override
  Future<Result<User>> login({
    required String email,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 600)); // Simulated delay

    // ── STATIC PHASE ──────────────────────────────────────────────────────────
    // Accept any non-empty credentials for dev convenience.
    if (email.isEmpty || password.isEmpty) {
      return const Failure('Email and password are required.');
    }

    final user = UserModel.mockUser;
    // Persist token so AuthInterceptor in _AppHttpClient picks it up.
    await _prefs.setString(AppConstants.tokenKey, user.token!);
    await _prefs.setString(AppConstants.userIdKey, user.id.toString());

    return Success(user);

    // ── API PHASE (uncomment when ready) ──────────────────────────────────────
    // final result = await remoteDs.login(email: email, password: password);
    // return result.fold(
    //   onSuccess: (model) async {
    //     if (model.token != null) {
    //       await _prefs.setString(AppConstants.tokenKey, model.token!);
    //     }
    //     return Success(model);
    //   },
    //   onFailure: Failure.new,
    // );
  }

  @override
  Future<Result<void>> logout() async {
    await _prefs.remove(AppConstants.tokenKey);
    await _prefs.remove(AppConstants.userIdKey);
    return const Success(null);
  }

  @override
  Future<Result<User?>> getCurrentUser() async {
    final token = _prefs.getString(AppConstants.tokenKey);
    if (token == null || token.isEmpty) return const Success(null);
    return Success(UserModel.mockUser);
  }
}
