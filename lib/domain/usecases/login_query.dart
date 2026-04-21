import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class LoginQuery {
  final AuthRepository repository;

  LoginQuery(this.repository);

  Future<User?> execute(String email, String password) async {
    final user = await repository.login(email, password);
    if (user == null) {
      throw Exception('Invalid email or password');
    }
    return user;
  }
}
