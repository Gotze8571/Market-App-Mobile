import 'package:equatable/equatable.dart';

import 'order.dart';

/// Completed-order revenue for one calendar day.
class DailySales extends Equatable {
  final DateTime day;
  final int revenueCents;
  final int orderCount;

  const DailySales({
    required this.day,
    required this.revenueCents,
    required this.orderCount,
  });

  @override
  List<Object?> get props => [day, revenueCents, orderCount];
}

class ServiceSales extends Equatable {
  final int serviceId;
  final String serviceName;
  final int orderCount;
  final int revenueCents;

  const ServiceSales({
    required this.serviceId,
    required this.serviceName,
    required this.orderCount,
    required this.revenueCents,
  });

  @override
  List<Object?> get props => [serviceId, serviceName, orderCount, revenueCents];
}

/// Everything the admin overview shows. "Sales" = completed orders only.
class DashboardStats extends Equatable {
  final int totalOrders;
  final Map<OrderStatus, int> ordersByStatus;
  final int revenueCents;
  final int customerCount;
  final int activeServiceCount;

  /// One entry per day, oldest first, including zero days.
  final List<DailySales> dailySales;
  final List<ServiceSales> topServices;

  const DashboardStats({
    required this.totalOrders,
    required this.ordersByStatus,
    required this.revenueCents,
    required this.customerCount,
    required this.activeServiceCount,
    required this.dailySales,
    required this.topServices,
  });

  int countOf(OrderStatus status) => ordersByStatus[status] ?? 0;

  int get completedOrders => countOf(OrderStatus.completed);

  int get averageOrderCents =>
      completedOrders == 0 ? 0 : revenueCents ~/ completedOrders;

  int get periodRevenueCents =>
      dailySales.fold(0, (sum, d) => sum + d.revenueCents);

  @override
  List<Object?> get props => [
        totalOrders,
        ordersByStatus,
        revenueCents,
        customerCount,
        activeServiceCount,
        dailySales,
        topServices,
      ];
}
