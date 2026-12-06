import '../../core/guards.dart';
import '../entities/order.dart';
import '../entities/user.dart';
import '../repositories/order_repository.dart';

/// Admin: every customer's orders, optionally filtered by status.
class GetAllOrdersQuery {
  final OrderRepository repository;

  GetAllOrdersQuery(this.repository);

  Future<List<Order>> execute(User actor, {OrderStatus? status}) async {
    requireAdmin(actor);
    return repository.getAllOrders(status: status);
  }
}
