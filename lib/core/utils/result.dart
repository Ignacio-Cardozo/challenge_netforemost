import 'package:challenge_netforemost/core/error/failures.dart';
import 'package:equatable/equatable.dart';

/// Outcome of an operation that can either succeed with a value of type [T]
/// or fail with a typed [Failure].
///
/// Repositories return [Result] instead of throwing, so callers must handle
/// both branches explicitly (for example with an exhaustive `switch` or
/// [fold]).
sealed class Result<T> extends Equatable {
  /// Base constructor for the [Success] and [Failed] variants.
  const Result();

  /// Whether this result holds a value.
  bool get isSuccess => this is Success<T>;

  /// Collapses both branches into a single value of type [R].
  ///
  /// Calls [onSuccess] with the value or [onFailure] with the failure.
  R fold<R>({
    required R Function(T data) onSuccess,
    required R Function(Failure failure) onFailure,
  }) => switch (this) {
    Success<T>(:final data) => onSuccess(data),
    Failed<T>(:final failure) => onFailure(failure),
  };
}

/// Successful [Result] carrying [data].
final class Success<T> extends Result<T> {
  /// Creates a successful result holding [data].
  const Success(this.data);

  /// Value produced by the operation.
  final T data;

  @override
  List<Object?> get props => [data];
}

/// Failed [Result] carrying a typed [failure].
final class Failed<T> extends Result<T> {
  /// Creates a failed result holding [failure].
  const Failed(this.failure);

  /// Reason why the operation failed.
  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
