import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/user.dart';
import '../../../injection_container.dart';
import '../../cubit/admin_orders_cubit.dart';
import '../../cubit/admin_services_cubit.dart';
import '../../cubit/dashboard_cubit.dart';
import '../logout.dart';
import 'orders_tab.dart';
import 'overview_tab.dart';
import 'services_tab.dart';

/// Admin-only area. The page is only reachable after an admin login, and
/// every use case behind it re-checks the role.
class AdminDashboardPage extends StatelessWidget {
  final User user;

  const AdminDashboardPage({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<DashboardCubit>(param1: user)..load()),
        BlocProvider(create: (_) => sl<AdminOrdersCubit>(param1: user)..load()),
        BlocProvider(
          create: (_) => sl<AdminServicesCubit>(param1: user)..load(),
        ),
      ],
      child: AdminDashboardView(user: user),
    );
  }
}

class AdminDashboardView extends StatefulWidget {
  final User user;

  const AdminDashboardView({super.key, required this.user});

  @override
  State<AdminDashboardView> createState() => _AdminDashboardViewState();
}

class _AdminDashboardViewState extends State<AdminDashboardView> {
  static const _destinations = [
    (icon: Icons.dashboard_outlined, selected: Icons.dashboard, label: 'Overview'),
    (icon: Icons.receipt_long_outlined, selected: Icons.receipt_long, label: 'Orders'),
    (icon: Icons.storefront_outlined, selected: Icons.storefront, label: 'Services'),
  ];

  int _index = 0;

  void _select(int i) {
    setState(() => _index = i);
    // Keep each tab fresh when the admin switches to it.
    switch (i) {
      case 0:
        context.read<DashboardCubit>().load();
      case 1:
        context.read<AdminOrdersCubit>().load();
      case 2:
        context.read<AdminServicesCubit>().load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final tabs = IndexedStack(
      index: _index,
      children: const [OverviewTab(), OrdersTab(), ServicesTab()],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 840;
        return Scaffold(
          appBar: AppBar(
            title: Text('Dashboard · ${_destinations[_index].label}'),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Center(
                  child: Chip(
                    avatar: const Icon(Icons.admin_panel_settings, size: 18),
                    label: Text(widget.user.username),
                  ),
                ),
              ),
              const LogoutButton(),
            ],
          ),
          body: wide
              ? Row(
                  children: [
                    NavigationRail(
                      selectedIndex: _index,
                      onDestinationSelected: _select,
                      labelType: NavigationRailLabelType.all,
                      destinations: [
                        for (final d in _destinations)
                          NavigationRailDestination(
                            icon: Icon(d.icon),
                            selectedIcon: Icon(d.selected),
                            label: Text(d.label),
                          ),
                      ],
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(child: tabs),
                  ],
                )
              : tabs,
          bottomNavigationBar: wide
              ? null
              : NavigationBar(
                  selectedIndex: _index,
                  onDestinationSelected: _select,
                  destinations: [
                    for (final d in _destinations)
                      NavigationDestination(
                        icon: Icon(d.icon),
                        selectedIcon: Icon(d.selected),
                        label: d.label,
                      ),
                  ],
                ),
        );
      },
    );
  }
}
