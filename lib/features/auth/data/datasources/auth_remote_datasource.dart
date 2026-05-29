import 'package:http/http.dart' as http;
import '../models/user_model.dart';
import '../../../../core/network/base_datasource.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/utils/result.dart';

// AuthRemoteDatasource — currently unused; repository uses local mock.
// TO ACTIVATE: swap in auth_repository_impl.dart.

class AuthRemoteDatasource extends BaseDatasource {
  const AuthRemoteDatasource(super.client);

  Future<Result<UserModel>> login({
    required String email,
    required String password,
  }) async {
    return post<UserModel>(
      ApiConstants.login,
      body: {'username': email, 'password': password},
      fromJson: (json) => UserModel.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<Result<UserModel>> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    return post<UserModel>(
      ApiConstants.register,
      body: {
        'firstName': firstName,
        'lastName': lastName,
        'email': email,
        'password': password,
      },
      fromJson: (json) => UserModel.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<Result<UserModel>> getProfile() async {
    return get<UserModel>(
      ApiConstants.me,
      fromJson: (json) => UserModel.fromJson(json as Map<String, dynamic>),
    );
  }
}

AuthRemoteDatasource makeAuthRemoteDatasource(http.Client client) =>
    AuthRemoteDatasource(client);
