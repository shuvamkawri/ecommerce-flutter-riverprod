import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../network/api_client.dart';

// core_providers.dart — app-level Riverpod providers for infrastructure singletons.
//
// WHY providers for SharedPreferences and http.Client:
//  • They are heavy singletons — creating them once and sharing via Riverpod
//    avoids the global-variable anti-pattern while keeping them accessible anywhere.
//  • Any datasource that needs the http.Client reads ref.watch(httpClientProvider).
//    Tests override httpClientProvider with http.MockClient — ZERO extra DI setup.
//  • SharedPreferences requires async init; we override sharedPreferencesProvider
//    at the ProviderScope level in main.dart after awaiting the init.

// ── SharedPreferences ──────────────────────────────────────────────────────────
// Overridden in main.dart:
//   ProviderScope(
//     overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
//     ...
//   )
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  // Throws at runtime if main.dart forgot to override — fail-fast is intentional.
  throw UnimplementedError(
    'sharedPreferencesProvider must be overridden in ProviderScope with the '
    'awaited SharedPreferences instance.',
  );
});

// ── HTTP Client ────────────────────────────────────────────────────────────────
// WHY depend on sharedPreferencesProvider:
// The _AppHttpClient subclass reads the auth token from SharedPrefs on each
// request — so the provider must depend on prefs being available first.
final httpClientProvider = Provider<http.Client>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);

  // ApiClient.create() returns our custom BaseClient that injects auth headers
  // and logs requests — all datasources share this single configured instance.
  final client = ApiClient.create(prefs: prefs);

  // WHY ref.onDispose: http.Client holds a connection pool.
  // Riverpod calls close() when the provider is disposed (e.g., in tests),
  // preventing socket leaks.
  ref.onDispose(client.close);

  return client;
});
