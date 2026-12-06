import 'package:get_it/get_it.dart';

import 'core/password_hasher.dart';
import 'data/datasources/local_database.dart';
import 'data/datasources/order_local_data_source.dart';
import 'data/datasources/service_local_data_source.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'data/repositories/dashboard_repository_impl.dart';
import 'data/repositories/order_repository_impl.dart';
import 'data/repositories/service_repository_impl.dart';
import 'domain/entities/user.dart';
import 'domain/repositories/auth_repository.dart';
import 'domain/repositories/dashboard_repository.dart';
import 'domain/repositories/order_repository.dart';
import 'domain/repositories/service_repository.dart';
import 'domain/usecases/cancel_order_command.dart';
import 'domain/usecases/create_order_command.dart';
import 'domain/usecases/get_all_orders_query.dart';
import 'domain/usecases/get_dashboard_stats_query.dart';
import 'domain/usecases/get_my_orders_query.dart';
import 'domain/usecases/get_services_query.dart';
import 'domain/usecases/login_query.dart';
import 'domain/usecases/save_service_command.dart';
import 'domain/usecases/seed_admin_command.dart';
import 'domain/usecases/signup_command.dart';
import 'domain/usecases/update_order_status_command.dart';
import 'presentation/bloc/auth_bloc.dart';
import 'presentation/cubit/admin_orders_cubit.dart';
import 'presentation/cubit/admin_services_cubit.dart';
import 'presentation/cubit/customer_orders_cubit.dart';
import 'presentation/cubit/dashboard_cubit.dart';
import 'presentation/cubit/new_order_cubit.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // ---- Presentation: a fresh instance per screen ----
  sl.registerFactory(
    () => AuthBloc(loginQuery: sl(), signupCommand: sl()),
  );
  // Screen state that belongs to the logged-in user takes it as param1.
  sl.registerFactoryParam<CustomerOrdersCubit, User, void>(
    (user, _) => CustomerOrdersCubit(
      user: user,
      getMyOrders: sl(),
      cancelOrder: sl(),
    ),
  );
  sl.registerFactoryParam<NewOrderCubit, User, void>(
    (user, _) => NewOrderCubit(
      user: user,
      getServices: sl(),
      createOrder: sl(),
    ),
  );
  sl.registerFactoryParam<DashboardCubit, User, void>(
    (user, _) => DashboardCubit(user: user, getStats: sl()),
  );
  sl.registerFactoryParam<AdminOrdersCubit, User, void>(
    (user, _) => AdminOrdersCubit(
      user: user,
      getAllOrders: sl(),
      updateStatus: sl(),
    ),
  );
  sl.registerFactoryParam<AdminServicesCubit, User, void>(
    (user, _) => AdminServicesCubit(
      user: user,
      getServices: sl(),
      saveService: sl(),
    ),
  );

  // ---- Domain: use cases ----
  sl.registerLazySingleton(() => LoginQuery(sl()));
  sl.registerLazySingleton(() => SignupCommand(sl()));
  sl.registerLazySingleton(() => SeedAdminCommand(sl()));
  sl.registerLazySingleton(() => GetServicesQuery(sl()));
  sl.registerLazySingleton(() => SaveServiceCommand(sl()));
  sl.registerLazySingleton(() => CreateOrderCommand(sl(), sl()));
  sl.registerLazySingleton(() => GetMyOrdersQuery(sl()));
  sl.registerLazySingleton(() => CancelOrderCommand(sl()));
  sl.registerLazySingleton(() => GetAllOrdersQuery(sl()));
  sl.registerLazySingleton(() => UpdateOrderStatusCommand(sl()));
  sl.registerLazySingleton(() => GetDashboardStatsQuery(sl()));

  // ---- Data: repositories ----
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<ServiceRepository>(
    () => ServiceRepositoryImpl(sl()),
  );
  sl.registerLazySingleton<OrderRepository>(() => OrderRepositoryImpl(sl()));
  sl.registerLazySingleton<DashboardRepository>(
    () => DashboardRepositoryImpl(sl()),
  );

  // ---- Data: sources & core ----
  sl.registerLazySingleton(() => LocalDatabase());
  sl.registerLazySingleton(() => ServiceLocalDataSource(sl()));
  sl.registerLazySingleton(() => OrderLocalDataSource(sl()));
  sl.registerLazySingleton(() => PasswordHasher());
}
