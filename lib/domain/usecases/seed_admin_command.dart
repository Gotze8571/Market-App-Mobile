import '../entities/user.dart';
import '../repositories/auth_repository.dart';

/// Creates the first admin account if none exists yet. Sign-up only ever
/// creates customers, so without this nobody could reach the dashboard.
class SeedAdminCommand {
  final AuthRepository repository;

  SeedAdminCommand(this.repository);

  /// Returns true if an admin was created.
  Future<bool> execute({
    required String username,
    required String email,
    required String password,
  }) async {
    if (await repository.adminExists()) return false;
    if (await repository.userExists(email)) return false;

    await repository.signup(User(
      username: username,
      email: email.trim().toLowerCase(),
      password: password,
      role: UserRole.admin,
    ));
    return true;
  }
}
