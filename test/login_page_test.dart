import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:market_mobile/core/password_hasher.dart';
import 'package:market_mobile/domain/entities/user.dart';
import 'package:market_mobile/domain/repositories/auth_repository.dart';
import 'package:market_mobile/domain/usecases/login_query.dart';
import 'package:market_mobile/domain/usecases/signup_command.dart';
import 'package:market_mobile/injection_container.dart';
import 'package:market_mobile/presentation/bloc/auth_bloc.dart';
import 'package:market_mobile/presentation/pages/login_page.dart';

/// In-memory repository so the widget test needs no real database.
class FakeAuthRepository implements AuthRepository {
  final _hasher = PasswordHasher(iterations: 1);
  final _users = <String, User>{};

  @override
  Future<User?> login(String email, String password) async {
    final u = _users[email];
    if (u == null || !_hasher.verify(password, u.password)) return null;
    return u;
  }

  @override
  Future<int> signup(User user) async {
    _users[user.email] = User(
      id: _users.length + 1,
      username: user.username,
      email: user.email,
      password: _hasher.hash(user.password),
    );
    return _users.length;
  }

  @override
  Future<bool> userExists(String email) async => _users.containsKey(email);
}

void main() {
  setUp(() async {
    await sl.reset();
    final repo = FakeAuthRepository();
    await SignupCommand(repo).execute(const User(
      username: 'alice',
      email: 'alice@example.com',
      password: 'secret123',
    ));
    sl.registerFactory(() => AuthBloc(
          loginQuery: LoginQuery(repo),
          signupCommand: SignupCommand(repo),
        ));
  });

  Future<void> login(WidgetTester tester, String email, String password) async {
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));
    await tester.enterText(find.byKey(const Key('login_email')), email);
    await tester.enterText(find.byKey(const Key('login_password')), password);
    await tester.tap(find.byKey(const Key('login_button')));
    await tester.pumpAndSettle();
  }

  testWidgets('correct credentials open the home page', (tester) async {
    await login(tester, 'alice@example.com', 'secret123');
    expect(find.text('Welcome, alice!'), findsOneWidget);
    expect(find.byKey(const Key('login_button')), findsNothing);
  });

  testWidgets('wrong password shows one clean error', (tester) async {
    await login(tester, 'alice@example.com', 'wrong');
    expect(find.text('Invalid email or password'), findsOneWidget);
    expect(find.textContaining('Exception'), findsNothing);
    expect(find.byKey(const Key('login_button')), findsOneWidget);
  });

  testWidgets('logout returns to the login page', (tester) async {
    await login(tester, 'alice@example.com', 'secret123');
    await tester.tap(find.byKey(const Key('logout_button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('login_button')), findsOneWidget);
  });
}
