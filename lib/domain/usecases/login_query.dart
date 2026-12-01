import '../../core/auth_exception.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class LoginQuery {
  final AuthRepository repository;

  LoginQuery(this.repository);

  Future<User> execute(String email, String password) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail.isEmpty || password.isEmpty) {
      throw const AuthException('Please enter your email and password');
    }

    final user = await repository.login(normalizedEmail, password);
    if (user == null) {
      throw const AuthException('Invalid email or password');
    }
    return user;
  }
}
