// Result pattern for clean error handling in services
//
// Use this instead of returning null or throwing raw exceptions.
// Enables type-safe error handling throughout the app.
//
// Usage:
// final result = await WeatherService.getDashboardWeather(city: 'Delhi');
// result.when(
//   success: (data) => print('Weather: ${data.current.temp}°C'),
//   failure: (error) => print('Error: ${error.message}'),
// );

/// Base class for service errors
class ServiceException implements Exception {
  final String message;
  final String? code;
  final dynamic originalError;
  final StackTrace? stackTrace;

  const ServiceException({
    required this.message,
    this.code,
    this.originalError,
    this.stackTrace,
  });

  @override
  String toString() => 'ServiceException: $message${code != null ? ' ($code)' : ''}';
}

/// Network-related errors
class NetworkException extends ServiceException {
  const NetworkException({
    required super.message,
    super.code = 'NETWORK_ERROR',
    super.originalError,
    super.stackTrace,
  });

  factory NetworkException.noConnection() => const NetworkException(
        message: 'No internet connection. Please check your network.',
        code: 'NO_CONNECTION',
      );

  factory NetworkException.timeout() => const NetworkException(
        message: 'Request timed out. Please try again.',
        code: 'TIMEOUT',
      );

  factory NetworkException.serverError(int statusCode) => NetworkException(
        message: 'Server error occurred. Please try again later.',
        code: 'SERVER_$statusCode',
      );
}

/// Authentication-related errors (named HeatAuthException to avoid conflict with Supabase)
class HeatAuthException extends ServiceException {
  const HeatAuthException({
    required super.message,
    super.code = 'AUTH_ERROR',
    super.originalError,
    super.stackTrace,
  });

  factory HeatAuthException.invalidCredentials() => const HeatAuthException(
        message: 'Invalid email or password.',
        code: 'INVALID_CREDENTIALS',
      );

  factory HeatAuthException.sessionExpired() => const HeatAuthException(
        message: 'Your session has expired. Please log in again.',
        code: 'SESSION_EXPIRED',
      );

  factory HeatAuthException.notAuthenticated() => const HeatAuthException(
        message: 'Please log in to continue.',
        code: 'NOT_AUTHENTICATED',
      );

  factory HeatAuthException.emailNotConfirmed() => const HeatAuthException(
        message: 'Please verify your email address.',
        code: 'EMAIL_NOT_CONFIRMED',
      );
}

/// Database-related errors
class DatabaseException extends ServiceException {
  const DatabaseException({
    required super.message,
    super.code = 'DATABASE_ERROR',
    super.originalError,
    super.stackTrace,
  });

  factory DatabaseException.notFound(String resource) => DatabaseException(
        message: '$resource not found.',
        code: 'NOT_FOUND',
      );

  factory DatabaseException.operationFailed(String operation) => DatabaseException(
        message: 'Failed to $operation. Please try again.',
        code: 'OPERATION_FAILED',
      );
}

/// Cache-related errors
class CacheException extends ServiceException {
  const CacheException({
    required super.message,
    super.code = 'CACHE_ERROR',
    super.originalError,
    super.stackTrace,
  });

  factory CacheException.expired() => const CacheException(
        message: 'Cached data has expired.',
        code: 'CACHE_EXPIRED',
      );

  factory CacheException.notFound() => const CacheException(
        message: 'No cached data available.',
        code: 'CACHE_MISS',
      );
}

/// API-related errors
class ApiException extends ServiceException {
  final int? statusCode;

  const ApiException({
    required super.message,
    super.code = 'API_ERROR',
    this.statusCode,
    super.originalError,
    super.stackTrace,
  });

  factory ApiException.fromStatusCode(int statusCode, [String? message]) {
    switch (statusCode) {
      case 400:
        return ApiException(
          message: message ?? 'Invalid request.',
          code: 'BAD_REQUEST',
          statusCode: statusCode,
        );
      case 401:
        return ApiException(
          message: message ?? 'Unauthorized. Please check your API key.',
          code: 'UNAUTHORIZED',
          statusCode: statusCode,
        );
      case 403:
        return ApiException(
          message: message ?? 'Access forbidden.',
          code: 'FORBIDDEN',
          statusCode: statusCode,
        );
      case 404:
        return ApiException(
          message: message ?? 'Resource not found.',
          code: 'NOT_FOUND',
          statusCode: statusCode,
        );
      case 429:
        return ApiException(
          message: message ?? 'Too many requests. Please wait and try again.',
          code: 'RATE_LIMITED',
          statusCode: statusCode,
        );
      case >= 500:
        return ApiException(
          message: message ?? 'Server error. Please try again later.',
          code: 'SERVER_ERROR',
          statusCode: statusCode,
        );
      default:
        return ApiException(
          message: message ?? 'An unexpected error occurred.',
          code: 'UNKNOWN',
          statusCode: statusCode,
        );
    }
  }
}

/// Generic Result type for service operations
/// 
/// Provides a type-safe way to handle success and failure cases.
sealed class Result<T> {
  const Result();

  /// Create a successful result
  factory Result.success(T data) = Success<T>;

  /// Create a failure result
  factory Result.failure(ServiceException error) = Failure<T>;

  /// Check if the result is successful
  bool get isSuccess => this is Success<T>;

  /// Check if the result is a failure
  bool get isFailure => this is Failure<T>;

  /// Get the data if successful, null otherwise
  T? get dataOrNull => switch (this) {
        Success(data: final data) => data,
        Failure() => null,
      };

  /// Get the error if failed, null otherwise
  ServiceException? get errorOrNull => switch (this) {
        Success() => null,
        Failure(error: final error) => error,
      };

  /// Get data or throw the error
  T get dataOrThrow => switch (this) {
        Success(data: final data) => data,
        Failure(error: final error) => throw error,
      };

  /// Get data or return a default value
  T dataOr(T defaultValue) => switch (this) {
        Success(data: final data) => data,
        Failure() => defaultValue,
      };

  /// Pattern match on the result
  R when<R>({
    required R Function(T data) success,
    required R Function(ServiceException error) failure,
  }) =>
      switch (this) {
        Success(data: final data) => success(data),
        Failure(error: final error) => failure(error),
      };

  /// Map the success value
  Result<R> map<R>(R Function(T data) transform) => switch (this) {
        Success(data: final data) => Result.success(transform(data)),
        Failure(error: final error) => Result.failure(error),
      };

  /// FlatMap for chaining results
  Result<R> flatMap<R>(Result<R> Function(T data) transform) => switch (this) {
        Success(data: final data) => transform(data),
        Failure(error: final error) => Result.failure(error),
      };
}

/// Successful result containing data
final class Success<T> extends Result<T> {
  final T data;

  const Success(this.data);

  @override
  String toString() => 'Success($data)';
}

/// Failed result containing an error
final class Failure<T> extends Result<T> {
  final ServiceException error;

  const Failure(this.error);

  @override
  String toString() => 'Failure(${error.message})';
}

/// Extension for async Result operations
extension ResultFuture<T> on Future<Result<T>> {
  /// Map the success value asynchronously
  Future<Result<R>> mapAsync<R>(Future<R> Function(T data) transform) async {
    final result = await this;
    return switch (result) {
      Success(data: final data) => Result.success(await transform(data)),
      Failure(error: final error) => Result.failure(error),
    };
  }
}

