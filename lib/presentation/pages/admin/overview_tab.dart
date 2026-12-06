import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/formatters.dart';
import '../../../domain/entities/dashboard_stats.dart';
import '../../../domain/entities/order.dart';
import '../../cubit/dashboard_cubit.dart';
import '../../cubit/data_state.dart';
import '../../widgets/kpi_card.dart';
import '../../widgets/sales_bar_chart.dart';
import '../../widgets/state_views.dart';
import '../../widgets/status_chip.dart';

class OverviewTab extends StatelessWidget {
  const OverviewTab({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DashboardCubit, DataState<DashboardStats>>(
      builder: (context, state) {
        final cubit = context.read<DashboardCubit>();
        final stats = state.data;
        if (stats == null) {
          if (state.error != null) {
            return ErrorView(message: state.error!, onRetry: cubit.load);
          }
          return const LoadingView();
        }
        return RefreshIndicator(
          onRefresh: cubit.load,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _KpiGrid(stats: stats),
              const SizedBox(height: 16),
              _Section(
                title: 'Sales, last ${DashboardCubit.days} days',
                trailing: Text(
                  formatMoney(stats.periodRevenueCents),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                child: SalesBarChart(days: stats.dailySales),
              ),
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (context, c) {
                  final byStatus = _Section(
                    title: 'Orders by status',
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final s in OrderStatus.values)
                          StatusChip(status: s, count: stats.countOf(s)),
                      ],
                    ),
                  );
                  final top = _Section(
                    title: 'Top services by sales',
                    child: _TopServices(services: stats.topServices),
                  );
                  if (c.maxWidth < 760) {
                    return Column(
                      children: [byStatus, const SizedBox(height: 16), top],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: byStatus),
                      const SizedBox(width: 16),
                      Expanded(flex: 2, child: top),
                    ],
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _KpiGrid extends StatelessWidget {
  final DashboardStats stats;

  const _KpiGrid({required this.stats});

  @override
  Widget build(BuildContext context) {
    final cards = [
      KpiCard(
        key: const Key('kpi_revenue'),
        label: 'Revenue',
        value: formatMoney(stats.revenueCents),
        icon: Icons.payments_outlined,
        caption: 'From ${stats.completedOrders} completed orders',
      ),
      KpiCard(
        key: const Key('kpi_orders'),
        label: 'Orders',
        value: '${stats.totalOrders}',
        icon: Icons.receipt_long_outlined,
        caption: 'All time, every status',
      ),
      KpiCard(
        key: const Key('kpi_pending'),
        label: 'Awaiting action',
        value: '${stats.countOf(OrderStatus.pending)}',
        icon: Icons.schedule,
        caption: '${stats.countOf(OrderStatus.processing)} in progress',
      ),
      KpiCard(
        label: 'Average sale',
        value: formatMoney(stats.averageOrderCents),
        icon: Icons.trending_up,
        caption: 'Per completed order',
      ),
      KpiCard(
        label: 'Customers',
        value: '${stats.customerCount}',
        icon: Icons.people_outline,
        caption: 'Registered accounts',
      ),
      KpiCard(
        label: 'Active services',
        value: '${stats.activeServiceCount}',
        icon: Icons.storefront_outlined,
        caption: 'Available to order',
      ),
    ];

    return LayoutBuilder(
      builder: (context, c) {
        const gap = 12.0;
        final columns = c.maxWidth >= 900
            ? 3
            : c.maxWidth >= 520
                ? 2
                : 1;
        final width = (c.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final card in cards) SizedBox(width: width, child: card),
          ],
        );
      },
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final Widget? trailing;
  final Widget child;

  const _Section({required this.title, required this.child, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                if (trailing != null) trailing!,
              ],
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}

/// Ranked list with a thin proportional bar per row (single hue).
class _TopServices extends StatelessWidget {
  final List<ServiceSales> services;

  const _TopServices({required this.services});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    if (services.isEmpty) {
      return Text(
        'Complete some orders to see which services sell best.',
        style: theme.textTheme.bodyMedium?.copyWith(color: muted),
      );
    }
    final max = services.first.revenueCents;
    return Column(
      children: [
        for (final s in services)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(s.serviceName)),
                    Text(
                      '${s.orderCount} order${s.orderCount == 1 ? '' : 's'}',
                      style: theme.textTheme.bodySmall?.copyWith(color: muted),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 96,
                      child: Text(
                        formatMoney(s.revenueCents),
                        textAlign: TextAlign.right,
                        style: theme.textTheme.titleSmall,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: max == 0 ? 0 : s.revenueCents / max,
                    minHeight: 6,
                    backgroundColor:
                        theme.colorScheme.surfaceContainerHighest,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
