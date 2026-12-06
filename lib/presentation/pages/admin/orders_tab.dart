import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/order.dart';
import '../../cubit/admin_orders_cubit.dart';
import '../../cubit/dashboard_cubit.dart';
import '../../cubit/data_state.dart';
import '../../widgets/order_card.dart';
import '../../widgets/state_views.dart';

class OrdersTab extends StatelessWidget {
  const OrdersTab({super.key});

  static String actionLabel(OrderStatus next) {
    switch (next) {
      case OrderStatus.processing:
        return 'Start';
      case OrderStatus.completed:
        return 'Complete';
      case OrderStatus.cancelled:
        return 'Cancel';
      case OrderStatus.pending:
        return 'Reopen';
    }
  }

  Future<void> _change(
    BuildContext context,
    Order order,
    OrderStatus next,
  ) async {
    final orders = context.read<AdminOrdersCubit>();
    final dashboard = context.read<DashboardCubit>();
    if (next == OrderStatus.cancelled) {
      final ok = await confirmDialog(
        context,
        title: 'Cancel order #${order.id}?',
        message: '${order.customerName ?? 'The customer'}’s order for '
            '${order.serviceName} × ${order.quantity} will be cancelled.',
        confirmLabel: 'Cancel order',
      );
      if (!ok) return;
    }
    if (await orders.changeStatus(order, next)) {
      await dashboard.load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AdminOrdersCubit>();
    return BlocConsumer<AdminOrdersCubit, DataState<List<Order>>>(
      listenWhen: (a, b) => a.noticeId != b.noticeId,
      listener: (context, state) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(state.notice!)));
      },
      builder: (context, state) {
        final filterBar = SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            children: [
              for (final f in <OrderStatus?>[null, ...OrderStatus.values])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    key: Key('filter_${f?.name ?? 'all'}'),
                    label: Text(f?.label ?? 'All'),
                    selected: cubit.filter == f,
                    onSelected: (_) => cubit.setFilter(f),
                  ),
                ),
            ],
          ),
        );

        final orders = state.data;
        Widget body;
        if (orders == null) {
          body = state.error != null
              ? ErrorView(message: state.error!, onRetry: cubit.load)
              : const LoadingView();
        } else if (orders.isEmpty) {
          body = EmptyView(
            icon: Icons.inbox_outlined,
            title: cubit.filter == null
                ? 'No orders yet'
                : 'No ${cubit.filter!.label.toLowerCase()} orders',
          );
        } else {
          body = RefreshIndicator(
            onRefresh: cubit.load,
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              itemCount: orders.length,
              itemBuilder: (context, i) {
                final order = orders[i];
                return OrderCard(
                  key: ValueKey(order.id),
                  order: order,
                  showCustomer: true,
                  actions: [
                    for (final next in order.status.nextStatuses)
                      Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: next == OrderStatus.cancelled
                            ? TextButton(
                                key: Key('order_${order.id}_${next.name}'),
                                onPressed: () =>
                                    _change(context, order, next),
                                child: Text(actionLabel(next)),
                              )
                            : FilledButton.tonal(
                                key: Key('order_${order.id}_${next.name}'),
                                onPressed: () =>
                                    _change(context, order, next),
                                child: Text(actionLabel(next)),
                              ),
                      ),
                  ],
                );
              },
            ),
          );
        }

        return Column(
          children: [
            filterBar,
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 900),
                  child: body,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
