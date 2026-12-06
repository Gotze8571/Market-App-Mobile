import 'auth_exception.dart';

/// Turns any thrown error into text that is safe to show users: expected
/// [AppException]s keep their message; anything else becomes generic.
String userMessageFor(Object error) {
  if (error is AppException) return error.message;
  return 'Something went wrong. Please try again.';
}
