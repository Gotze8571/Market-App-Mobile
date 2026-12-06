import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/order.dart';
import '../../../domain/entities/user.dart';
import '../../../injection_container.dart';
import '../../cubit/customer_orders_cubit.dart';
import '../../cubit/data_state.dart';
import '../../widgets/order_card.dart';
import '../../widgets/state_views.dart';
import '../logout.dart';
import 'new_order_page.dart';

class CustomerHomePage extends StatelessWidget {
  final User user;

  const CustomerHomePage({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<CustomerOrdersCubit>(param1: user)..load(),
      child: CustomerHomeView(user: user),
    );
  }
}

class CustomerHomeView extends StatelessWidget {
  final User user;

  const CustomerHomeView({super.key, required this.user});

  Future<void> _newOrder(BuildContext context) async {
    final cubit = context.read<CustomerOrdersCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => NewOrderPage(user: user)),
    );
    if (created == true) {
      await cubit.load();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Order placed')));
    }
  }

  Future<void> _cancel(BuildContext context, Order order) async {
    final cubit = context.read<CustomerOrdersCubit>();
    final ok = await confirmDialog(
      context,
      title: 'Cancel order #${order.id}?',
      message: '${order.serviceName} × ${order.quantity} will be cancelled.',
      confirmLabel: 'Cancel order',
    );
    if (ok) await cubit.cancel(order.id!);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My orders'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: Center(child: Text(user.username)),
          ),
          const LogoutButton(),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('new_order_button'),
        onPressed: () => _newOrder(context),
        icon: const Icon(Icons.add),
        label: const Text('New order'),
      ),
      body: BlocConsumer<CustomerOrdersCubit, DataState<List<Order>>>(
        listenWhen: (a, b) => a.noticeId != b.noticeId,
        listener: (context, state) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.notice!)));
        },
        builder: (context, state) {
          final orders = state.data;
          if (orders == null) {
            if (state.error != null) {
              return ErrorView(
                message: state.error!,
                onRetry: context.read<CustomerOrdersCubit>().load,
              );
            }
            return const LoadingView();
          }
          if (orders.isEmpty) {
            return const EmptyView(
              icon: Icons.receipt_long_outlined,
              title: 'No orders yet',
              message: 'Tap “New order” to book a service.',
            );
          }
          return RefreshIndicator(
            onRefresh: context.read<CustomerOrdersCubit>().load,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  itemCount: orders.length,
                  itemBuilder: (context, i) {
                    final order = orders[i];
                    return OrderCard(
                      key: ValueKey(order.id),
                      order: order,
                      actions: [
                        if (order.status == OrderStatus.pending)
                          TextButton(
                            onPressed: () => _cancel(context, order),
                            child: const Text('Cancel'),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
