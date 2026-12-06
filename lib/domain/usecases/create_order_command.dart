import '../../core/auth_exception.dart';
import '../../core/guards.dart';
import '../entities/order.dart';
import '../entities/user.dart';
import '../repositories/order_repository.dart';
import '../repositories/service_repository.dart';

class CreateOrderCommand {
  static const maxQuantity = 100;
  static const maxNotesLength = 500;

  final OrderRepository orders;
  final ServiceRepository services;
  final DateTime Function() now;

  CreateOrderCommand(this.orders, this.services, {DateTime Function()? now})
      : now = now ?? DateTime.now;

  /// Places a pending order for [actor]. Price is taken from the stored
  /// service, never from the client.
  Future<int> execute(
    User actor, {
    required int serviceId,
    required int quantity,
    String notes = '',
  }) async {
    final userId = requireUserId(actor);

    if (quantity < 1 || quantity > maxQuantity) {
      throw const ValidationException(
        'Quantity must be between 1 and $maxQuantity',
      );
    }
    final trimmedNotes = notes.trim();
    if (trimmedNotes.length > maxNotesLength) {
      throw const ValidationException(
        'Notes must be $maxNotesLength characters or fewer',
      );
    }

    final service = await services.getService(serviceId);
    if (service == null || !service.active) {
      throw const ValidationException('That service is not available');
    }

    final timestamp = now();
    return orders.createOrder(Order(
      userId: userId,
      serviceId: serviceId,
      serviceName: service.name,
      unitPriceCents: service.priceCents,
      quantity: quantity,
      totalCents: service.priceCents * quantity,
      status: OrderStatus.pending,
      notes: trimmedNotes,
      createdAt: timestamp,
      updatedAt: timestamp,
    ));
  }
}
