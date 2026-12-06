/// Base class for expected, user-facing failures. [message] is safe to
/// show in the UI as-is.
class AppException implements Exception {
  final String message;

  const AppException(this.message);

  @override
  String toString() => message;
}

/// Bad credentials, invalid sign-up input, duplicate account.
class AuthException extends AppException {
  const AuthException(super.message);
}

/// Input that breaks a business rule (bad quantity, empty name...).
class ValidationException extends AppException {
  const ValidationException(super.message);
}

/// The acting user is not allowed to do this.
class PermissionException extends AppException {
  const PermissionException([
    super.message = 'You do not have permission to do that',
  ]);
}

/// The thing being acted on does not exist (or is not visible to the actor).
class NotFoundException extends AppException {
  const NotFoundException(super.message);
}
