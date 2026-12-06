import 'package:equatable/equatable.dart';

enum OrderStatus {
  pending('Pending'),
  processing('Processing'),
  completed('Completed'),
  cancelled('Cancelled');

  final String label;
  const OrderStatus(this.label);

  static OrderStatus fromName(String name) =>
      OrderStatus.values.firstWhere((s) => s.name == name);

  /// The order lifecycle: pending -> processing -> completed,
  /// and anything not finished can be cancelled.
  List<OrderStatus> get nextStatuses {
    switch (this) {
      case OrderStatus.pending:
        return const [OrderStatus.processing, OrderStatus.cancelled];
      case OrderStatus.processing:
        return const [OrderStatus.completed, OrderStatus.cancelled];
      case OrderStatus.completed:
      case OrderStatus.cancelled:
        return const [];
    }
  }

  bool canTransitionTo(OrderStatus next) => nextStatuses.contains(next);
}

class Order extends Equatable {
  final int? id;
  final int userId;
  final int serviceId;

  /// Snapshot of the service name and price when the order was placed, so
  /// later price edits don't rewrite order history.
  final String serviceName;
  final int unitPriceCents;
  final int quantity;
  final int totalCents;

  final OrderStatus status;
  final String notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? completedAt;

  /// Filled in when read back (joined from users), for admin views.
  final String? customerName;

  const Order({
    this.id,
    required this.userId,
    required this.serviceId,
    required this.serviceName,
    required this.unitPriceCents,
    required this.quantity,
    required this.totalCents,
    required this.status,
    this.notes = '',
    required this.createdAt,
    required this.updatedAt,
    this.completedAt,
    this.customerName,
  });

  @override
  List<Object?> get props => [
        id,
        userId,
        serviceId,
        serviceName,
        unitPriceCents,
        quantity,
        totalCents,
        status,
        notes,
        createdAt,
        updatedAt,
        completedAt,
        customerName,
      ];
}
