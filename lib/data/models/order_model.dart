import '../../domain/entities/order.dart';

class OrderModel {
  static Map<String, dynamic> toMap(Order o) {
    return {
      'user_id': o.userId,
      'service_id': o.serviceId,
      'service_name': o.serviceName,
      'unit_price_cents': o.unitPriceCents,
      'quantity': o.quantity,
      'total_cents': o.totalCents,
      'status': o.status.name,
      'notes': o.notes,
      'created_at': o.createdAt.millisecondsSinceEpoch,
      'updated_at': o.updatedAt.millisecondsSinceEpoch,
      'completed_at': o.completedAt?.millisecondsSinceEpoch,
    };
  }

  static Order fromMap(Map<String, dynamic> map) {
    final completedAt = map['completed_at'] as int?;
    return Order(
      id: map['id'] as int,
      userId: map['user_id'] as int,
      serviceId: map['service_id'] as int,
      serviceName: map['service_name'] as String,
      unitPriceCents: map['unit_price_cents'] as int,
      quantity: map['quantity'] as int,
      totalCents: map['total_cents'] as int,
      status: OrderStatus.fromName(map['status'] as String),
      notes: map['notes'] as String? ?? '',
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updated_at'] as int),
      completedAt: completedAt == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(completedAt),
      customerName: map['customer_name'] as String?,
    );
  }
}
