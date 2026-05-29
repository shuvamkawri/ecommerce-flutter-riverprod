import 'dart:convert';
import 'package:http/http.dart' as http;

// NetworkException — translates raw HTTP errors into domain-readable messages.
//
// WHY a custom exception class:
//  • http.Response is a data-layer detail. Domain and presentation layers must
//    never import the http package directly. By converting response errors →
//    NetworkException here, swapping the HTTP client later only touches this file.
//  • Status-code-to-message mapping lives in one place — no duplicated switch
//    statements across datasources.

class NetworkException implements Exception {
  final String message;
  final int? statusCode;
  final String? errorCode;

  const NetworkException({
    required this.message,
    this.statusCode,
    this.errorCode,
  });

  // ── Build from a non-2xx http.Response ────────────────────────────────────
  factory NetworkException.fromResponse(http.Response response) {
    Map<String, dynamic>? body;
    try {
      body = jsonDecode(response.body) as Map<String, dynamic>?;
    } catch (_) {
      // Response body is not JSON — ignore.
    }

    final code = response.statusCode;
    final serverMessage = body?['message']?.toString();

    final message = switch (code) {
      400 => serverMessage ?? 'Bad request.',
      401 => 'Session expired. Please log in again.',
      403 => 'You do not have permission for this action.',
      404 => 'Resource not found.',
      409 => serverMessage ?? 'Conflict error.',
      422 => serverMessage ?? 'Validation failed.',
      429 => 'Too many requests. Please slow down.',
      500 => 'Server error. Please try again later.',
      503 => 'Service temporarily unavailable.',
      _   => serverMessage ?? 'Unexpected error (HTTP $code).',
    };

    return NetworkException(
      message: message,
      statusCode: code,
      errorCode: body?['code']?.toString(),
    );
  }

  // ── Build from a socket / timeout / other exception ───────────────────────
  factory NetworkException.fromException(Object e) {
    final msg = e.toString().toLowerCase();
    if (msg.contains('socketexception') || msg.contains('connection refused')) {
      return const NetworkException(
        message: 'No internet connection.',
        errorCode: 'NO_INTERNET',
      );
    }
    if (msg.contains('timeout') || msg.contains('timeoutexception')) {
      return const NetworkException(
        message: 'Connection timed out. Please check your internet.',
        errorCode: 'TIMEOUT',
      );
    }
    return NetworkException(
      message: 'An unexpected error occurred.',
      errorCode: 'UNKNOWN',
    );
  }

  @override
  String toString() =>
      'NetworkException(status=$statusCode, code=$errorCode): $message';
}
