import 'exceptions.dart';

/// Base failure class for error handling across the app
/// Using sealed class for exhaustive switching (Dart 3.0+)
sealed class Failure {
  final String message;
  Failure({required this.message});
}

/// Server/API related failures
class ServerFailure extends Failure {
  ServerFailure({required super.message});
}

/// Network/connectivity failures
class NetworkFailure extends Failure {
  NetworkFailure({required super.message});
}

/// Cache/local storage failures
class CacheFailure extends Failure {
  CacheFailure({required super.message});
}

/// Validation failures
class ValidationFailure extends Failure {
  ValidationFailure({required super.message});
}

/// Resource not found failures
class NotFoundFailure extends Failure {
  NotFoundFailure({required super.message});
}

/// Unknown/unexpected failures
class UnknownFailure extends Failure {
  UnknownFailure({required super.message});
}

/// Exception to Failure mapping utility
Failure mapExceptionToFailure(Exception exception) {
  if (exception is ServerException) {
    return ServerFailure(message: exception.message);
  } else if (exception is NetworkException) {
    return NetworkFailure(message: exception.message);
  } else if (exception is CacheException) {
    return CacheFailure(message: exception.message);
  } else if (exception is ValidationException) {
    return ValidationFailure(message: exception.message);
  } else {
    return UnknownFailure(message: exception.toString());
  }
}
