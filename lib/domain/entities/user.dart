import 'package:equatable/equatable.dart';

enum UserRole {
  customer,
  admin;

  static UserRole fromName(String? name) => UserRole.values.firstWhere(
        (r) => r.name == name,
        orElse: () => UserRole.customer,
      );
}

class User extends Equatable {
  final int? id;
  final String username;
  final String email;
  final String password;
  final UserRole role;

  const User({
    this.id,
    required this.username,
    required this.email,
    required this.password,
    this.role = UserRole.customer,
  });

  bool get isAdmin => role == UserRole.admin;

  @override
  List<Object?> get props => [id, username, email, password, role];
}
