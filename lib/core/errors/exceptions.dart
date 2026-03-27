/// Base exception class for error handling
/// Custom exceptions thrown from data layer

sealed class AppException implements Exception {
  final String message;
  AppException({required this.message});

  @override
  String toString() => message;
}

/// Server/API related exceptions
class ServerException extends AppException {
  ServerException({required super.message});
}

/// Network/connectivity exceptions
class NetworkException extends AppException {
  NetworkException({required super.message});
}

/// Cache/local storage exceptions
class CacheException extends AppException {
  CacheException({required super.message});
}

/// Validation exceptions
class ValidationException extends AppException {
  ValidationException({required super.message});
}

/// Resource not found exceptions
class NotFoundException extends AppException {
  NotFoundException({required super.message});
}

/// Unauthorized access exceptions
class UnauthorizedException extends AppException {
  UnauthorizedException({required super.message});
}
