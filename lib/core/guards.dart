import '../domain/entities/user.dart';
import 'auth_exception.dart';

/// Use cases call this so admin-only actions are enforced in the domain
/// layer, not just hidden in the UI.
void requireAdmin(User actor) {
  if (!actor.isAdmin) {
    throw const PermissionException('Only admins can do that');
  }
}

/// Every action on behalf of a user needs a persisted user.
int requireUserId(User actor) {
  final id = actor.id;
  if (id == null) {
    throw const PermissionException('You need to be logged in');
  }
  return id;
}
