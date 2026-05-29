import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/api_constants.dart';
import '../utils/result.dart';
import 'network_exception.dart';

// BaseDatasource — abstract base that every remote datasource extends.
//
// WHY this abstraction:
//  • GET / POST / PUT / PATCH / DELETE all share the same try/catch, URL
//    construction, response-status check, and error-conversion logic.
//    Without a base class that block is copied N times — one bug fix needs N edits.
//  • Generic [fromJson] callback lets the base class deserialise any typed object
//    without importing feature-specific models.
//  • Concrete datasources only declare WHAT endpoint to call; the HOW (headers,
//    base URL, error handling) is handled here and in the http.Client interceptor.
//
// Riverpod role:
//  Each concrete datasource is provided via a Riverpod provider (e.g.,
//  productsRemoteDatasourceProvider). The repository reads it via ref.watch(),
//  making test overrides trivial — just override the provider with a mock.

abstract class BaseDatasource {
  final http.Client client;

  const BaseDatasource(this.client);

  // Resolves a path like '/products/42' into a full Uri.
  Uri _uri(String path, {Map<String, dynamic>? queryParameters}) {
    final base = Uri.parse(ApiConstants.baseUrl);
    return base.replace(
      path: '${base.path}$path',
      queryParameters: queryParameters?.map(
        (k, v) => MapEntry(k, v.toString()),
      ),
    );
  }

  // ── Success guard ─────────────────────────────────────────────────────────
  // WHY: http doesn't throw on 4xx/5xx — it returns the response.
  // We throw NetworkException for non-2xx so callers can treat it uniformly.
  Result<T> _handleResponse<T>(
    http.Response response,
    T Function(dynamic json)? fromJson,
  ) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      try {
        final dynamic json = response.body.isNotEmpty
            ? jsonDecode(response.body)
            : null;
        final data = fromJson != null ? fromJson(json) : json as T;
        return Success(data);
      } catch (e) {
        return Failure('Failed to parse response: $e');
      }
    }
    final ex = NetworkException.fromResponse(response);
    return Failure(ex.message, statusCode: ex.statusCode);
  }

  Failure<T> _handleException<T>(Object e) {
    final ex = NetworkException.fromException(e);
    return Failure(ex.message);
  }

  // ── GET ────────────────────────────────────────────────────────────────────
  // Use for: fetching a resource, lists, search results.
  Future<Result<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
    T Function(dynamic json)? fromJson,
  }) async {
    try {
      final response = await client.get(
        _uri(path, queryParameters: queryParameters),
        headers: headers,
      );
      // ignore: avoid_print
      print('← [HTTP] ${response.statusCode} $path');
      return _handleResponse(response, fromJson);
    } catch (e) {
      return _handleException(e);
    }
  }

  // ── POST ───────────────────────────────────────────────────────────────────
  // Use for: creating a resource (login, register, place order).
  Future<Result<T>> post<T>(
    String path, {
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
    T Function(dynamic json)? fromJson,
  }) async {
    try {
      final response = await client.post(
        _uri(path, queryParameters: queryParameters),
        headers: {'Content-Type': 'application/json', ...?headers},
        body: body != null ? jsonEncode(body) : null,
      );
      // ignore: avoid_print
      print('← [HTTP] ${response.statusCode} $path');
      return _handleResponse(response, fromJson);
    } catch (e) {
      return _handleException(e);
    }
  }

  // ── PUT ────────────────────────────────────────────────────────────────────
  // Use for: full replacement of a resource (replace entire user profile).
  // Sends ALL fields — server resets any field not included.
  Future<Result<T>> put<T>(
    String path, {
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
    T Function(dynamic json)? fromJson,
  }) async {
    try {
      final response = await client.put(
        _uri(path, queryParameters: queryParameters),
        headers: {'Content-Type': 'application/json', ...?headers},
        body: body != null ? jsonEncode(body) : null,
      );
      // ignore: avoid_print
      print('← [HTTP] ${response.statusCode} $path');
      return _handleResponse(response, fromJson);
    } catch (e) {
      return _handleException(e);
    }
  }

  // ── PATCH ──────────────────────────────────────────────────────────────────
  // Use for: partial update — only the changed fields (e.g., update cart qty).
  // Server merges the provided fields; untouched fields remain unchanged.
  Future<Result<T>> patch<T>(
    String path, {
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
    T Function(dynamic json)? fromJson,
  }) async {
    try {
      final response = await client.patch(
        _uri(path, queryParameters: queryParameters),
        headers: {'Content-Type': 'application/json', ...?headers},
        body: body != null ? jsonEncode(body) : null,
      );
      // ignore: avoid_print
      print('← [HTTP] ${response.statusCode} $path');
      return _handleResponse(response, fromJson);
    } catch (e) {
      return _handleException(e);
    }
  }

  // ── DELETE ─────────────────────────────────────────────────────────────────
  // Use for: removing a resource (remove cart item, cancel order, delete address).
  Future<Result<T>> delete<T>(
    String path, {
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
    T Function(dynamic json)? fromJson,
  }) async {
    try {
      final response = await client.delete(
        _uri(path, queryParameters: queryParameters),
        headers: headers,
        body: body != null ? jsonEncode(body) : null,
      );
      // ignore: avoid_print
      print('← [HTTP] ${response.statusCode} $path');
      return _handleResponse(response, fromJson);
    } catch (e) {
      return _handleException(e);
    }
  }
}
