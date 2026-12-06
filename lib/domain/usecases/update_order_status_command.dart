import '../../core/auth_exception.dart';
import '../../core/guards.dart';
import '../entities/order.dart';
import '../entities/user.dart';
import '../repositories/order_repository.dart';

/// Admin: move an order along its lifecycle (see [OrderStatus.nextStatuses]).
class UpdateOrderStatusCommand {
  final OrderRepository repository;
  final DateTime Function() now;

  UpdateOrderStatusCommand(this.repository, {DateTime Function()? now})
      : now = now ?? DateTime.now;

  Future<void> execute(User actor, int orderId, OrderStatus next) async {
    requireAdmin(actor);

    final order = await repository.getOrder(orderId);
    if (order == null) throw const NotFoundException('Order not found');

    if (!order.status.canTransitionTo(next)) {
      throw ValidationException(
        'Cannot change a ${order.status.label.toLowerCase()} order '
        'to ${next.label.toLowerCase()}',
      );
    }
    await repository.updateStatus(orderId, next, now());
  }
}
