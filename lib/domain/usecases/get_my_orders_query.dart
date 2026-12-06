import '../../core/guards.dart';
import '../entities/order.dart';
import '../entities/user.dart';
import '../repositories/order_repository.dart';

class GetMyOrdersQuery {
  final OrderRepository repository;

  GetMyOrdersQuery(this.repository);

  Future<List<Order>> execute(User actor) {
    return repository.getOrdersForUser(requireUserId(actor));
  }
}
