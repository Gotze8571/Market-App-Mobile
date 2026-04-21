import '../../domain/entities/user.dart';

class UserModel extends User {
  const UserModel({
    int? id,
    required String username,
    required String email,
    required String password,
  }) : super(id: id, username: username, email: email, password: password);

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'password': password,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'],
      username: map['username'],
      email: map['email'],
      password: map['password'],
    );
  }
}
