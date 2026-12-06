import '../entities/order.dart';

abstract class OrderRepository {
  Future<int> createOrder(Order order);
  Future<Order?> getOrder(int id);

  /// Newest first.
  Future<List<Order>> getOrdersForUser(int userId);

  /// Newest first; all statuses when [status] is null.
  Future<List<Order>> getAllOrders({OrderStatus? status});

  Future<void> updateStatus(int orderId, OrderStatus status, DateTime at);
}
