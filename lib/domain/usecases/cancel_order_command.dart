import '../../core/auth_exception.dart';
import '../../core/guards.dart';
import '../entities/order.dart';
import '../entities/user.dart';
import '../repositories/order_repository.dart';

/// A customer cancelling their own order, allowed only while it is pending.
class CancelOrderCommand {
  final OrderRepository repository;
  final DateTime Function() now;

  CancelOrderCommand(this.repository, {DateTime Function()? now})
      : now = now ?? DateTime.now;

  Future<void> execute(User actor, int orderId) async {
    final userId = requireUserId(actor);
    final order = await repository.getOrder(orderId);

    // Same message for "missing" and "someone else's" so ids can't be probed.
    if (order == null || order.userId != userId) {
      throw const NotFoundException('Order not found');
    }
    if (order.status != OrderStatus.pending) {
      throw const ValidationException('Only pending orders can be cancelled');
    }
    await repository.updateStatus(orderId, OrderStatus.cancelled, now());
  }
}
