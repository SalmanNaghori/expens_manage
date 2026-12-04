/// Base typed exception for all domain and data failures in Expense Manager.
///
/// Repositories and use cases return plain [Future] values and throw a concrete
/// subclass of [AppException] instead of wrapping results in `Either`.
sealed class AppException implements Exception {
  /// Creates an [AppException] with a user-safe [message] and optional [cause].
  const AppException(this.message, {this.cause});

  /// Human-readable description suitable for UI presentation or logging.
  final String message;

  /// Underlying error object when available; never exposed directly to UI.
  final Object? cause;

  @override
  String toString() => '$runtimeType: $message';
}

/// Thrown when an imported file, date, or numeric value cannot be parsed.
final class ParseException extends AppException {
  /// Creates a [ParseException].
  const ParseException(super.message, {super.cause});
}

/// Thrown when an operation violates a uniqueness or deduplication constraint.
final class DuplicateException extends AppException {
  /// Creates a [DuplicateException].
  const DuplicateException(super.message, {super.cause});
}

/// Thrown when local persistence (ObjectBox, SharedPreferences, file I/O) fails.
final class StorageException extends AppException {
  /// Creates a [StorageException].
  const StorageException(super.message, {super.cause});
}

/// Thrown when domain or input validation fails.
final class ValidationException extends AppException {
  /// Creates a [ValidationException].
  const ValidationException(super.message, {super.cause});
}

/// Thrown when a requested entity cannot be found or has been soft-deleted.
final class NotFoundException extends AppException {
  /// Creates a [NotFoundException].
  const NotFoundException(super.message, {super.cause});
}
