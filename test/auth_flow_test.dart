import 'package:flutter_test/flutter_test.dart';
import 'package:market_mobile/core/auth_exception.dart';
import 'package:market_mobile/core/password_hasher.dart';
import 'package:market_mobile/data/datasources/local_database.dart';
import 'package:market_mobile/data/repositories/auth_repository_impl.dart';
import 'package:market_mobile/domain/entities/user.dart';
import 'package:market_mobile/domain/usecases/login_query.dart';
import 'package:market_mobile/domain/usecases/signup_command.dart';
import 'package:market_mobile/presentation/bloc/auth_bloc.dart';
import 'package:market_mobile/presentation/bloc/auth_event.dart';
import 'package:market_mobile/presentation/bloc/auth_state.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  late LocalDatabase db;
  late LoginQuery login;
  late SignupCommand signup;

  const alice = User(
    username: 'alice',
    email: 'Alice@Example.com',
    password: 'secret123',
  );

  setUp(() {
    db = LocalDatabase(name: inMemoryDatabasePath, factory: databaseFactoryFfi);
    final repo = AuthRepositoryImpl(db, PasswordHasher(iterations: 1000));
    login = LoginQuery(repo);
    signup = SignupCommand(repo);
  });

  tearDown(() => db.close());

  group('login', () {
    test('succeeds with the right credentials after signup', () async {
      await signup.execute(alice);
      final user = await login.execute('alice@example.com', 'secret123');
      expect(user.username, 'alice');
    });

    test('ignores email case and surrounding spaces', () async {
      await signup.execute(alice);
      final user = await login.execute('  ALICE@example.COM ', 'secret123');
      expect(user.username, 'alice');
    });

    test('fails with a wrong password', () async {
      await signup.execute(alice);
      expect(
        () => login.execute('alice@example.com', 'wrong-pass'),
        throwsA(isA<AuthException>().having(
            (e) => e.message, 'message', 'Invalid email or password')),
      );
    });

    test('fails for an unknown email', () async {
      expect(
        () => login.execute('nobody@example.com', 'secret123'),
        throwsA(isA<AuthException>()),
      );
    });

    test('rejects empty fields', () async {
      expect(() => login.execute('', ''), throwsA(isA<AuthException>()));
    });
  });

  group('signup', () {
    test('does not store the password in plain text', () async {
      await signup.execute(alice);
      final stored = await db.getUserByEmail('alice@example.com');
      expect(stored, isNotNull);
      expect(stored!.password, isNot(contains('secret123')));
      expect(stored.password, startsWith(r'pbkdf2$'));
    });

    test('rejects a duplicate email', () async {
      await signup.execute(alice);
      expect(() => signup.execute(alice), throwsA(isA<AuthException>()));
    });

    test('validates input', () async {
      expect(
        () => signup.execute(const User(
            username: ' ', email: 'a@b.com', password: 'secret123')),
        throwsA(isA<AuthException>()),
      );
      expect(
        () => signup.execute(const User(
            username: 'bob', email: 'not-an-email', password: 'secret123')),
        throwsA(isA<AuthException>()),
      );
      expect(
        () => signup.execute(
            const User(username: 'bob', email: 'a@b.com', password: '123')),
        throwsA(isA<AuthException>()),
      );
    });
  });

  group('AuthBloc', () {
    test('emits Loading then Authenticated on good login', () async {
      await signup.execute(alice);
      final bloc = AuthBloc(loginQuery: login, signupCommand: signup);
      final states = bloc.stream.take(2).toList();
      bloc.add(const LoginSubmitted('alice@example.com', 'secret123'));
      final result = await states;
      expect(result[0], isA<AuthLoading>());
      expect(result[1], isA<Authenticated>());
      await bloc.close();
    });

    test('emits a clean error message on bad login', () async {
      final bloc = AuthBloc(loginQuery: login, signupCommand: signup);
      final states = bloc.stream.take(2).toList();
      bloc.add(const LoginSubmitted('alice@example.com', 'nope'));
      final result = await states;
      expect(result[1], const AuthError('Invalid email or password'));
      await bloc.close();
    });
  });
}
