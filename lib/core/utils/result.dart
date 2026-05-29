// Result<T> — a sealed class representing either success or failure.
//
// WHY use Result instead of throwing exceptions:
//  • Exceptions are invisible in function signatures — a caller has no idea
//    a function can fail unless they read docs or source.
//  • Result<T> makes failure an explicit part of the contract. The compiler
//    forces every caller to handle both cases.
//  • Repositories return Result<T>; Riverpod providers map Result to AsyncValue,
//    giving the UI loading/error/data states for free.
//
// Pattern:
//   datasource  →  Result<ProductModel>
//   repository  →  Result<Product>          (maps Model → Entity)
//   provider    →  AsyncValue<Product>      (maps Result → AsyncValue)

sealed class Result<T> {
  const Result();
}

final class Success<T> extends Result<T> {
  final T data;
  const Success(this.data);
}

final class Failure<T> extends Result<T> {
  final String message;
  final int? statusCode;
  const Failure(this.message, {this.statusCode});
}

extension ResultX<T> on Result<T> {
  bool get isSuccess => this is Success<T>;
  bool get isFailure => this is Failure<T>;

  T? get dataOrNull => switch (this) {
        Success(:final data) => data,
        Failure()            => null,
      };

  String? get errorOrNull => switch (this) {
        Failure(:final message) => message,
        Success()               => null,
      };

  /// Transforms both branches into a single value.
  R fold<R>({
    required R Function(T data) onSuccess,
    required R Function(String message, int? statusCode) onFailure,
  }) =>
      switch (this) {
        Success(:final data)                             => onSuccess(data),
        Failure(:final message, :final statusCode)       =>
          onFailure(message, statusCode),
      };

  /// Converts to a throwing style — use only at provider boundaries where
  /// AsyncValue.guard() will catch the exception and surface it as an error state.
  T getOrThrow() => switch (this) {
        Success(:final data)       => data,
        Failure(:final message, :final statusCode) =>
          throw Exception('[$statusCode] $message'),
      };
}
