import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/error_message.dart';
import '../../domain/entities/market_service.dart';
import '../../domain/entities/user.dart';
import '../../domain/usecases/get_services_query.dart';
import '../../domain/usecases/save_service_command.dart';
import 'data_state.dart';

class AdminServicesCubit extends Cubit<DataState<List<MarketService>>> {
  final User user;
  final GetServicesQuery getServices;
  final SaveServiceCommand saveService;

  AdminServicesCubit({
    required this.user,
    required this.getServices,
    required this.saveService,
  }) : super(const DataState());

  Future<void> load() async {
    emit(state.toLoading());
    try {
      emit(state.toData(
        await getServices.execute(user, includeInactive: true),
      ));
    } catch (e) {
      emit(state.toError(userMessageFor(e)));
    }
  }

  /// Returns null on success, or an error message for the form to show.
  Future<String?> save(MarketService service) async {
    try {
      await saveService.execute(user, service);
      await load();
      emit(state.withNotice(
        service.id == null ? 'Service added' : 'Service updated',
      ));
      return null;
    } catch (e) {
      return userMessageFor(e);
    }
  }

  Future<void> setActive(MarketService service, bool active) async {
    final error = await save(service.copyWith(active: active));
    if (error != null) emit(state.withNotice(error));
  }
}
