import '../entities/user.dart';

abstract class AuthRepository {
  Future<User?> login(String email, String password);
  Future<int> signup(User user);
  Future<bool> userExists(String email);
}
