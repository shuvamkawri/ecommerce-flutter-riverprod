import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/utils/result.dart';

// ── Repository provider ────────────────────────────────────────────────────────
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return AuthRepositoryImpl(prefs);
});

// ── Auth state ─────────────────────────────────────────────────────────────────
// WHY AsyncNotifier:
//  • Initial state check (getCurrentUser) is async — we must await it.
//  • Login / logout are also async mutations — we update state after each.
//  • The UI reads authProvider.when(data, loading, error) and rebuilds on any
//    state change without manual bool flags like isLoading, isLoggedIn.

class AuthNotifier extends AsyncNotifier<User?> {
  @override
  Future<User?> build() async {
    // Check persisted session on startup.
    final repo = ref.read(authRepositoryProvider);
    final result = await repo.getCurrentUser();
    // fold unwraps Result<User?> — on success returns the user (may be null),
    // on failure treats it as "not logged in" rather than an error.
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
        return null; // null = no error
      },
      onFailure: (msg, _) {
        // Restore previous data (null = logged out) while surfacing the error.
        state = AsyncData(state.valueOrNull);
        return msg; // return error message to the screen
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

// Convenient derived provider: true when a user is logged in.
// WHY a separate provider: widgets that only care about login status rebuild
// only when that bool changes, not on every User field update.
final isLoggedInProvider = Provider<bool>((ref) {
  return ref.watch(authProvider).valueOrNull != null;
});
