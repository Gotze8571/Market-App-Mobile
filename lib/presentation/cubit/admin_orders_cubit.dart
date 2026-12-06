import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/error_message.dart';
import '../../domain/entities/order.dart';
import '../../domain/entities/user.dart';
import '../../domain/usecases/get_all_orders_query.dart';
import '../../domain/usecases/update_order_status_command.dart';
import 'data_state.dart';

class AdminOrdersCubit extends Cubit<DataState<List<Order>>> {
  final User user;
  final GetAllOrdersQuery getAllOrders;
  final UpdateOrderStatusCommand updateStatus;

  /// null = all statuses.
  OrderStatus? _filter;
  OrderStatus? get filter => _filter;

  AdminOrdersCubit({
    required this.user,
    required this.getAllOrders,
    required this.updateStatus,
  }) : super(const DataState());

  Future<void> load() async {
    emit(state.toLoading());
    try {
      emit(state.toData(await getAllOrders.execute(user, status: _filter)));
    } catch (e) {
      emit(state.toError(userMessageFor(e)));
    }
  }

  Future<void> setFilter(OrderStatus? status) async {
    _filter = status;
    await load();
  }

  /// Returns true on success so callers can refresh dependent views.
  Future<bool> changeStatus(Order order, OrderStatus next) async {
    try {
      await updateStatus.execute(user, order.id!, next);
      await load();
      emit(state.withNotice('Order #${order.id} is now ${next.label.toLowerCase()}'));
      return true;
    } catch (e) {
      emit(state.withNotice(userMessageFor(e)));
      return false;
    }
  }
}
