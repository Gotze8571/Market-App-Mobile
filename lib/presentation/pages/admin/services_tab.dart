import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/formatters.dart';
import '../../../domain/entities/market_service.dart';
import '../../cubit/admin_services_cubit.dart';
import '../../cubit/data_state.dart';
import '../../widgets/state_views.dart';
import 'service_form_dialog.dart';

class ServicesTab extends StatelessWidget {
  const ServicesTab({super.key});

  Future<void> _edit(BuildContext context, [MarketService? service]) {
    final cubit = context.read<AdminServicesCubit>();
    return showDialog<void>(
      context: context,
      builder: (_) => ServiceFormDialog(initial: service, onSave: cubit.save),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AdminServicesCubit>();
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add_service_button'),
        onPressed: () => _edit(context),
        icon: const Icon(Icons.add),
        label: const Text('Add service'),
      ),
      body: BlocConsumer<AdminServicesCubit, DataState<List<MarketService>>>(
        listenWhen: (a, b) => a.noticeId != b.noticeId,
        listener: (context, state) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.notice!)));
        },
        builder: (context, state) {
          final services = state.data;
          if (services == null) {
            return state.error != null
                ? ErrorView(message: state.error!, onRetry: cubit.load)
                : const LoadingView();
          }
          if (services.isEmpty) {
            return const EmptyView(
              icon: Icons.storefront_outlined,
              title: 'No services yet',
              message: 'Add the first service customers can order.',
            );
          }
          final theme = Theme.of(context);
          final muted = theme.colorScheme.onSurfaceVariant;
          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                itemCount: services.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, i) {
                  final s = services[i];
                  return Card(
                    key: ValueKey(s.id),
                    margin: EdgeInsets.zero,
                    child: ListTile(
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      title: Text(
                        s.name,
                        style: s.active
                            ? null
                            : TextStyle(color: muted),
                      ),
                      subtitle: Text(
                        [
                          formatMoney(s.priceCents),
                          if (!s.active) 'Hidden from customers',
                          if (s.description.isNotEmpty) s.description,
                        ].join(' · '),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Tooltip(
                            message: s.active
                                ? 'Available — tap to hide'
                                : 'Hidden — tap to make available',
                            child: Switch(
                              key: Key('service_active_${s.id}'),
                              value: s.active,
                              onChanged: (v) => cubit.setActive(s, v),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Edit',
                            icon: const Icon(Icons.edit_outlined),
                            onPressed: () => _edit(context, s),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
