/// The outcome of an operation that is expected to fail sometimes.
///
/// Used at layer boundaries — services return it, repositories translate it —
/// so that a failed network call is a value the caller must handle rather than
/// an exception that escapes into the widget tree.
sealed class Result<T> {
  const Result();

  const factory Result.ok(T value) = Ok<T>;
  const factory Result.err(Object error, [StackTrace? stackTrace]) = Err<T>;

  bool get isOk => this is Ok<T>;

  T? get valueOrNull => switch (this) {
    Ok<T>(:final value) => value,
    Err<T>() => null,
  };

  R fold<R>({
    required R Function(T value) ok,
    required R Function(Err<T> err) err,
  }) => switch (this) {
    Ok<T>(value: final v) => ok(v),
    final Err<T> e => err(e),
  };
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);
  final T value;
}

final class Err<T> extends Result<T> {
  const Err(this.error, [this.stackTrace]);
  final Object error;
  final StackTrace? stackTrace;
}
