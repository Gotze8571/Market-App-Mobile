import 'package:flutter/material.dart';

import '../../domain/entities/order.dart';

/// Order status shown as icon + label + color, never color alone.
/// Colors are picked per brightness so they read in light and dark mode.
class StatusChip extends StatelessWidget {
  final OrderStatus status;
  final int? count;

  const StatusChip({super.key, required this.status, this.count});

  static IconData iconFor(OrderStatus s) {
    switch (s) {
      case OrderStatus.pending:
        return Icons.schedule;
      case OrderStatus.processing:
        return Icons.autorenew;
      case OrderStatus.completed:
        return Icons.check_circle;
      case OrderStatus.cancelled:
        return Icons.cancel;
    }
  }

  /// (background, foreground)
  static (Color, Color) colorsFor(OrderStatus s, BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    switch (s) {
      case OrderStatus.pending: // warning
        return dark
            ? (const Color(0xFF4A3A0A), const Color(0xFFFFD970))
            : (const Color(0xFFFFF1C7), const Color(0xFF7A5200));
      case OrderStatus.processing: // in progress, not a severity
        return (scheme.primaryContainer, scheme.onPrimaryContainer);
      case OrderStatus.completed: // good
        return dark
            ? (const Color(0xFF123D24), const Color(0xFF8FE0A9))
            : (const Color(0xFFDDF5E4), const Color(0xFF1B6B36));
      case OrderStatus.cancelled: // neutral, a cancellation is not an error
        return (scheme.surfaceContainerHighest, scheme.onSurfaceVariant);
    }
  }

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = colorsFor(status, context);
    final text = count == null ? status.label : '${status.label}  $count';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(iconFor(status), size: 14, color: fg),
          const SizedBox(width: 4),
          Text(
            text,
            style: Theme.of(context)
                .textTheme
                .labelMedium
                ?.copyWith(color: fg, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
