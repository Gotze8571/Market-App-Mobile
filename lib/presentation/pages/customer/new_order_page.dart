import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/formatters.dart';
import '../../../domain/entities/user.dart';
import '../../../domain/usecases/create_order_command.dart';
import '../../../injection_container.dart';
import '../../cubit/new_order_cubit.dart';
import '../../widgets/state_views.dart';

/// Pops with `true` when an order was placed.
class NewOrderPage extends StatelessWidget {
  final User user;

  const NewOrderPage({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<NewOrderCubit>(param1: user)..load(),
      child: const NewOrderView(),
    );
  }
}

class NewOrderView extends StatefulWidget {
  const NewOrderView({super.key});

  @override
  State<NewOrderView> createState() => _NewOrderViewState();
}

class _NewOrderViewState extends State<NewOrderView> {
  final _notesController = TextEditingController();

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New order')),
      body: BlocConsumer<NewOrderCubit, NewOrderState>(
        listenWhen: (a, b) => (!a.created && b.created) || a.error != b.error,
        listener: (context, state) {
          if (state.created) {
            Navigator.of(context).pop(true);
          } else if (state.error != null && state.services.isNotEmpty) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(state.error!)));
          }
        },
        builder: (context, state) {
          final cubit = context.read<NewOrderCubit>();
          if (state.loading) return const LoadingView();
          if (state.services.isEmpty) {
            if (state.error != null) {
              return ErrorView(message: state.error!, onRetry: cubit.load);
            }
            return const EmptyView(
              icon: Icons.storefront_outlined,
              title: 'No services available',
              message: 'Please check back later.',
            );
          }

          final theme = Theme.of(context);
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text('Choose a service', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Card(
                    margin: EdgeInsets.zero,
                    child: RadioGroup<int>(
                      groupValue: state.selectedServiceId,
                      onChanged: (id) {
                        if (id != null) cubit.selectService(id);
                      },
                      child: Column(
                        children: [
                          for (final s in state.services)
                            RadioListTile<int>(
                              key: Key('service_${s.id}'),
                              value: s.id!,
                              title: Text(s.name),
                              subtitle: s.description.isEmpty
                                  ? null
                                  : Text(s.description),
                              secondary: Text(
                                formatMoney(s.priceCents),
                                style: theme.textTheme.titleSmall,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Text('Quantity', style: theme.textTheme.titleMedium),
                      const Spacer(),
                      IconButton.outlined(
                        key: const Key('qty_minus'),
                        tooltip: 'Decrease',
                        onPressed: state.quantity > 1
                            ? () => cubit.setQuantity(state.quantity - 1)
                            : null,
                        icon: const Icon(Icons.remove),
                      ),
                      SizedBox(
                        width: 48,
                        child: Text(
                          '${state.quantity}',
                          key: const Key('qty_value'),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                      IconButton.outlined(
                        key: const Key('qty_plus'),
                        tooltip: 'Increase',
                        onPressed:
                            state.quantity < CreateOrderCommand.maxQuantity
                                ? () => cubit.setQuantity(state.quantity + 1)
                                : null,
                        icon: const Icon(Icons.add),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    key: const Key('order_notes'),
                    controller: _notesController,
                    maxLength: CreateOrderCommand.maxNotesLength,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Notes (optional)',
                      hintText: 'Address details, preferred time…',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Text('Total', style: theme.textTheme.titleMedium),
                      const Spacer(),
                      Text(
                        formatMoney(state.totalCents),
                        key: const Key('order_total'),
                        style: theme.textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    key: const Key('place_order_button'),
                    onPressed: state.submitting || state.selected == null
                        ? null
                        : () => cubit.submit(notes: _notesController.text),
                    icon: state.submitting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.shopping_bag_outlined),
                    label: const Text('Place order'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
