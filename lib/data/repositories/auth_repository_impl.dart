import '../../core/password_hasher.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/local_database.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final LocalDatabase localDatabase;
  final PasswordHasher hasher;

  AuthRepositoryImpl(this.localDatabase, this.hasher);

  @override
  Future<User?> login(String email, String password) async {
    final stored = await localDatabase.getUserByEmail(email);
    if (stored == null || !hasher.verify(password, stored.password)) {
      return null;
    }
    return stored;
  }

  @override
  Future<int> signup(User user) {
    return localDatabase.createUser(UserModel(
      username: user.username,
      email: user.email,
      password: hasher.hash(user.password),
      role: user.role,
    ));
  }

  @override
  Future<bool> userExists(String email) => localDatabase.userExists(email);

  @override
  Future<bool> adminExists() => localDatabase.adminExists();
}
