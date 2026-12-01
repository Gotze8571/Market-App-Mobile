import '../../core/auth_exception.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class SignupCommand {
  static const minPasswordLength = 6;
  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  final AuthRepository repository;

  SignupCommand(this.repository);

  Future<int> execute(User user) async {
    final username = user.username.trim();
    final email = user.email.trim().toLowerCase();

    if (username.isEmpty) {
      throw const AuthException('Please enter a username');
    }
    if (!_emailPattern.hasMatch(email)) {
      throw const AuthException('Please enter a valid email address');
    }
    if (user.password.length < minPasswordLength) {
      throw const AuthException(
        'Password must be at least $minPasswordLength characters',
      );
    }
    if (await repository.userExists(email)) {
      throw const AuthException('An account with this email already exists');
    }

    return repository.signup(
      User(username: username, email: email, password: user.password),
    );
  }
}
