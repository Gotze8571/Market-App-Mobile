import 'package:get_it/get_it.dart';
import 'data/datasources/local_database.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'domain/repositories/auth_repository.dart';
import 'domain/usecases/login_query.dart';
import 'domain/usecases/signup_command.dart';
import 'presentation/bloc/auth_bloc.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // BLoC
  sl.registerFactory(
    () => AuthBloc(
      loginQuery: sl(),
      signupCommand: sl(),
    ),
  );

  // Use cases
  sl.registerLazySingleton(() => LoginQuery(sl()));
  sl.registerLazySingleton(() => SignupCommand(sl()));

  // Repository
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(sl()),
  );

  // Data sources
  sl.registerLazySingleton(() => LocalDatabase.instance);
}
