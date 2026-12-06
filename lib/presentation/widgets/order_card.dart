import 'package:flutter/material.dart';

import '../../core/formatters.dart';
import '../../domain/entities/order.dart';
import 'status_chip.dart';

/// One order. [actions] are shown at the bottom (cancel, status changes).
class OrderCard extends StatelessWidget {
  final Order order;
  final bool showCustomer;
  final List<Widget> actions;

  const OrderCard({
    super.key,
    required this.order,
    this.showCustomer = false,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    final details = [
      'Order #${order.id}',
      if (showCustomer && order.customerName != null) order.customerName!,
      formatDateTime(order.createdAt),
    ].join(' · ');

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    '${order.serviceName} × ${order.quantity}',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  formatMoney(order.totalCents),
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(details, style: theme.textTheme.bodySmall?.copyWith(color: muted)),
            if (order.notes.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text('“${order.notes}”', style: theme.textTheme.bodyMedium),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                StatusChip(status: order.status),
                const Spacer(),
                ...actions,
              ],
            ),
          ],
        ),
      ),
    );
  }
}
