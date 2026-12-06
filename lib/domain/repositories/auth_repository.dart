import '../entities/user.dart';

abstract class AuthRepository {
  Future<User?> login(String email, String password);

  /// Persists [user] (password is hashed by the implementation), keeping
  /// its role. Returns the new id.
  Future<int> signup(User user);
  Future<bool> userExists(String email);
  Future<bool> adminExists();
}
