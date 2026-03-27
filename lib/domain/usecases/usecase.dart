/// Base implementation for Use Cases
/// All use cases inherit from this class

import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';

/// Type parameter [Params] can be [NoParams] for use cases with no parameters
abstract class UseCase<Type, Params> {
  /// Execute the use case
  /// Returns [Either<Failure, Type>] for functional error handling
  Future<Either<Failure, Type>> call(Params params);
}

/// No parameters class - use when use case doesn't require parameters
class NoParams {
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NoParams;
  }

  @override
  int get hashCode => 0;
}
