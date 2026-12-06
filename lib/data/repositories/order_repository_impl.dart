import '../../domain/entities/order.dart';
import '../../domain/repositories/order_repository.dart';
import '../datasources/order_local_data_source.dart';

class OrderRepositoryImpl implements OrderRepository {
  final OrderLocalDataSource dataSource;

  OrderRepositoryImpl(this.dataSource);

  @override
  Future<int> createOrder(Order order) => dataSource.insert(order);

  @override
  Future<Order?> getOrder(int id) => dataSource.getOrder(id);

  @override
  Future<List<Order>> getOrdersForUser(int userId) =>
      dataSource.getOrdersForUser(userId);

  @override
  Future<List<Order>> getAllOrders({OrderStatus? status}) =>
      dataSource.getAllOrders(status: status);

  @override
  Future<void> updateStatus(int orderId, OrderStatus status, DateTime at) =>
      dataSource.updateStatus(orderId, status, at);
}
