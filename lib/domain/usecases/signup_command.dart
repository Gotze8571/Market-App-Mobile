import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class SignupCommand {
  final AuthRepository repository;

  SignupCommand(this.repository);

  Future<int> execute(User user) async {
    if (await repository.userExists(user.email)) {
      throw Exception('User already exists');
    }
    return await repository.signup(user);
  }
}
