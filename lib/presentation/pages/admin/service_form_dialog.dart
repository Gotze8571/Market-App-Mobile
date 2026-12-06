import 'package:flutter/material.dart';

import '../../../core/formatters.dart';
import '../../../domain/entities/market_service.dart';

/// Add/edit a service. [onSave] returns null on success or an error message.
class ServiceFormDialog extends StatefulWidget {
  final MarketService? initial;
  final Future<String?> Function(MarketService service) onSave;

  const ServiceFormDialog({super.key, this.initial, required this.onSave});

  @override
  State<ServiceFormDialog> createState() => _ServiceFormDialogState();
}

class _ServiceFormDialogState extends State<ServiceFormDialog> {
  late final _name = TextEditingController(text: widget.initial?.name ?? '');
  late final _description =
      TextEditingController(text: widget.initial?.description ?? '');
  late final _price = TextEditingController(
    text: widget.initial == null
        ? ''
        : (widget.initial!.priceCents / 100).toStringAsFixed(2),
  );
  late bool _active = widget.initial?.active ?? true;

  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _price.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final cents = parseMoneyToCents(_price.text);
    if (cents == null) {
      setState(() => _error = 'Enter a price like 25 or 25.50');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });

    final service = MarketService(
      id: widget.initial?.id,
      name: _name.text,
      description: _description.text,
      priceCents: cents,
      active: _active,
    );
    final error = await widget.onSave(service);
    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop();
    } else {
      setState(() {
        _saving = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.initial != null;
    return AlertDialog(
      title: Text(editing ? 'Edit service' : 'Add service'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                key: const Key('service_name'),
                controller: _name,
                autofocus: !editing,
                decoration: const InputDecoration(labelText: 'Name'),
                textInputAction: TextInputAction.next,
              ),
              TextField(
                key: const Key('service_description'),
                controller: _description,
                decoration:
                    const InputDecoration(labelText: 'Description (optional)'),
                textInputAction: TextInputAction.next,
              ),
              TextField(
                key: const Key('service_price'),
                controller: _price,
                decoration: const InputDecoration(
                  labelText: 'Price',
                  prefixText: '\$ ',
                ),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Available to customers'),
                value: _active,
                onChanged: (v) => setState(() => _active = v),
              ),
              if (_error != null)
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    _error!,
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const Key('save_service_button'),
          onPressed: _saving ? null : _submit,
          child: Text(editing ? 'Save' : 'Add'),
        ),
      ],
    );
  }
}
