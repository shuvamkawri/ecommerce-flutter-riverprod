import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/api_constants.dart';
import '../constants/app_constants.dart';

// ApiClient — factory that creates a configured http.Client for the app.
//
// WHY a custom BaseClient:
//  • http.BaseClient lets you intercept every request in send() — exactly like
//    Dio interceptors but without additional dependencies.
//  • Auth token injection and logging happen ONCE here; every datasource that
//    receives this client automatically gets those behaviours.
//  • Riverpod's httpClientProvider wraps this so tests can override the provider
//    with a MockClient (from the http package's test library) — zero test setup.

class ApiClient {
  ApiClient._();

  static http.Client create({SharedPreferences? prefs}) {
    return _AppHttpClient(
      http.Client(), // inner real network client
      prefs: prefs,
    );
  }
}

// ── _AppHttpClient ─────────────────────────────────────────────────────────────
// Chains two behaviours on every outgoing request:
//   1. Injects Authorization header when a token exists in SharedPreferences.
//   2. Logs method + URL in debug mode.
class _AppHttpClient extends http.BaseClient {
  final http.Client _inner;
  final SharedPreferences? _prefs;

  _AppHttpClient(this._inner, {SharedPreferences? prefs}) : _prefs = prefs;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    // ── Auth token injection ──────────────────────────────────────────────────
    // WHY here and not in each datasource method:
    // If we add the header per-call, a future developer will inevitably forget
    // it on a new endpoint. One central place — zero forgotten tokens.
    final token = _prefs?.getString(AppConstants.tokenKey);
    if (token != null && token.isNotEmpty) {
      request.headers[ApiConstants.authHeader] = 'Bearer $token';
    }

    // Default content-type for all requests (datasources can override per-call).
    request.headers.putIfAbsent('Content-Type', () => ApiConstants.contentTypeJson);
    request.headers.putIfAbsent('Accept', () => ApiConstants.acceptJson);

    // ── Debug logging ─────────────────────────────────────────────────────────
    // TODO: gate behind kDebugMode and swap print for a logger package before prod.
    // ignore: avoid_print
    print('→ [HTTP] ${request.method} ${request.url}');

    return _inner.send(request);
  }

  @override
  void close() {
    _inner.close();
    super.close();
  }
}
