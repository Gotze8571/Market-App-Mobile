/// An expected, user-facing authentication failure (bad credentials,
/// invalid input, duplicate account). [message] is safe to show in the UI.
class AuthException implements Exception {
  final String message;

  const AuthException(this.message);

  @override
  String toString() => message;
}
