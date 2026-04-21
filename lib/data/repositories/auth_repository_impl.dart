import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/local_database.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final LocalDatabase localDatabase;

  AuthRepositoryImpl(this.localDatabase);

  @override
  Future<User?> login(String email, String password) async {
    return await localDatabase.getUser(email, password);
  }

  @override
  Future<int> signup(User user) async {
    final userModel = UserModel(
      username: user.username,
      email: user.email,
      password: user.password,
    );
    return await localDatabase.createUser(userModel);
  }

  @override
  Future<bool> userExists(String email) async {
    return await localDatabase.userExists(email);
  }
}
