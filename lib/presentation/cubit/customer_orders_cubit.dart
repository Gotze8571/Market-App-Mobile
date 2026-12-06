import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/error_message.dart';
import '../../domain/entities/order.dart';
import '../../domain/entities/user.dart';
import '../../domain/usecases/cancel_order_command.dart';
import '../../domain/usecases/get_my_orders_query.dart';
import 'data_state.dart';

class CustomerOrdersCubit extends Cubit<DataState<List<Order>>> {
  final User user;
  final GetMyOrdersQuery getMyOrders;
  final CancelOrderCommand cancelOrder;

  CustomerOrdersCubit({
    required this.user,
    required this.getMyOrders,
    required this.cancelOrder,
  }) : super(const DataState());

  Future<void> load() async {
    emit(state.toLoading());
    try {
      emit(state.toData(await getMyOrders.execute(user)));
    } catch (e) {
      emit(state.toError(userMessageFor(e)));
    }
  }

  Future<void> cancel(int orderId) async {
    try {
      await cancelOrder.execute(user, orderId);
      await load();
      emit(state.withNotice('Order cancelled'));
    } catch (e) {
      emit(state.withNotice(userMessageFor(e)));
    }
  }
}
