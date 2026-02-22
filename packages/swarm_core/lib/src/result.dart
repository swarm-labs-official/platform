/// A type-safe result type with [Ok] and [Err] variants.
///
/// Use [Result] to represent operations that may succeed or fail without
/// throwing exceptions. This makes error handling explicit and composable.
///
/// ```dart
/// Result<User, AppException> fetchUser(String id) {
///   try {
///     return Ok(repository.getUser(id));
///   } catch (e) {
///     return Err(AppException('Failed to fetch user: $e'));
///   }
/// }
///
/// final result = fetchUser('123');
/// switch (result) {
///   case Ok(:final value):
///     showUser(value);
///   case Err(:final error):
///     showError(error);
/// }
/// ```
sealed class Result<T, E> {
  const Result();

  /// Returns `true` if this result is [Ok].
  bool get isOk => this is Ok<T, E>;

  /// Returns `true` if this result is [Err].
  bool get isErr => this is Err<T, E>;

  /// Returns the contained [Ok] value, or `null` if [Err].
  T? get valueOrNull => switch (this) {
        Ok(:final value) => value,
        Err() => null,
      };

  /// Returns the contained [Err] value, or `null` if [Ok].
  E? get errorOrNull => switch (this) {
        Ok() => null,
        Err(:final error) => error,
      };

  /// Returns the contained [Ok] value, or [fallback] if [Err].
  T valueOr(T fallback) => switch (this) {
        Ok(:final value) => value,
        Err() => fallback,
      };

  /// Maps the [Ok] value using [transform], leaving [Err] unchanged.
  Result<U, E> map<U>(U Function(T value) transform) => switch (this) {
        Ok(:final value) => Ok(transform(value)),
        Err(:final error) => Err(error),
      };

  /// Maps the [Err] error using [transform], leaving [Ok] unchanged.
  Result<T, F> mapErr<F>(F Function(E error) transform) => switch (this) {
        Ok(:final value) => Ok(value),
        Err(:final error) => Err(transform(error)),
      };

  /// Flat-maps the [Ok] value, allowing chaining of [Result]-returning
  /// operations.
  Result<U, E> flatMap<U>(Result<U, E> Function(T value) transform) =>
      switch (this) {
        Ok(:final value) => transform(value),
        Err(:final error) => Err(error),
      };

  /// Calls [onOk] if this is [Ok], or [onErr] if this is [Err].
  R fold<R>(
    R Function(T value) onOk,
    R Function(E error) onErr,
  ) =>
      switch (this) {
        Ok(:final value) => onOk(value),
        Err(:final error) => onErr(error),
      };
}

/// The success variant of [Result].
///
/// ```dart
/// final result = Ok<int, String>(42);
/// ```
final class Ok<T, E> extends Result<T, E> {
  /// Creates a successful [Result] containing [value].
  const Ok(this.value);

  /// The contained success value.
  final T value;

  @override
  String toString() => 'Ok($value)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Ok<T, E> && other.value == value);

  @override
  int get hashCode => value.hashCode;
}

/// The failure variant of [Result].
///
/// ```dart
/// final result = Err<int, String>('Something went wrong');
/// ```
final class Err<T, E> extends Result<T, E> {
  /// Creates a failed [Result] containing [error].
  const Err(this.error);

  /// The contained error value.
  final E error;

  @override
  String toString() => 'Err($error)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Err<T, E> && other.error == error);

  @override
  int get hashCode => error.hashCode;
}
