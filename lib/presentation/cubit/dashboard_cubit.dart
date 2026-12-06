import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/error_message.dart';
import '../../domain/entities/dashboard_stats.dart';
import '../../domain/entities/user.dart';
import '../../domain/usecases/get_dashboard_stats_query.dart';
import 'data_state.dart';

class DashboardCubit extends Cubit<DataState<DashboardStats>> {
  static const days = 7;

  final User user;
  final GetDashboardStatsQuery getStats;

  DashboardCubit({required this.user, required this.getStats})
      : super(const DataState());

  Future<void> load() async {
    emit(state.toLoading());
    try {
      emit(state.toData(await getStats.execute(user, days: days)));
    } catch (e) {
      emit(state.toError(userMessageFor(e)));
    }
  }
}
