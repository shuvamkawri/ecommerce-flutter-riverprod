import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/utils/result.dart';

final authRemoteDatasourceProvider = Provider<AuthRemoteDatasource>((ref) {
  return AuthRemoteDatasource(ref.watch(httpClientProvider));
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    ref.watch(sharedPreferencesProvider),
    ref.watch(authRemoteDatasourceProvider),
  );
});

class AuthNotifier extends AsyncNotifier<User?> {
  @override
  Future<User?> build() async {
    final repo = ref.read(authRepositoryProvider);
    final result = await repo.getCurrentUser();
    return result.fold(
      onSuccess: (user) => user,
      onFailure: (msg, code) => null,
    );
  }

  Future<String?> login({
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    final repo = ref.read(authRepositoryProvider);
    final result = await repo.login(email: email, password: password);

    return result.fold(
      onSuccess: (user) {
        state = AsyncData(user);
        return null;
      },
      onFailure: (msg, _) {
        state = AsyncData(state.valueOrNull);
        return msg;
      },
    );
  }

  Future<String?> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    final repo = ref.read(authRepositoryProvider);
    final result = await repo.register(
      firstName: firstName,
      lastName: lastName,
      email: email,
      password: password,
    );
    return result.fold(
      onSuccess: (user) {
        state = AsyncData(user);
        return null;
      },
      onFailure: (msg, _) {
        state = AsyncData(state.valueOrNull);
        return msg;
      },
    );
  }

  Future<void> logout() async {
    final repo = ref.read(authRepositoryProvider);
    await repo.logout();
    state = const AsyncData(null);
  }
}

final authProvider = AsyncNotifierProvider<AuthNotifier, User?>(
  AuthNotifier.new,
);

final isLoggedInProvider = Provider<bool>((ref) {
  return ref.watch(authProvider).valueOrNull != null;
});
