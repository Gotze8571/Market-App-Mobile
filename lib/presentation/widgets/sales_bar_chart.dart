import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/formatters.dart';
import '../../domain/entities/dashboard_stats.dart';

/// Daily completed-sales bars. Single series, so one hue and no legend
/// (the card title names it). Thin bars with 4px rounded tops anchored to
/// the baseline, a recessive grid, and a hover/long-press tooltip whose hit
/// target is the whole day column, not just the bar.
class SalesBarChart extends StatelessWidget {
  final List<DailySales> days;

  const SalesBarChart({super.key, required this.days});

  static const _plotHeight = 180.0;
  static const _axisWidth = 52.0;
  static const _labelHeight = 28.0;
  static const _topPad = 8.0;
  static const _ticks = 4;

  /// Rounds up to a 1/2/5 x 10^n step so axis labels are tidy.
  static int niceMax(int maxCents) {
    if (maxCents <= 0) return 10000; // $100 empty-state axis
    final rawStep = maxCents / _ticks;
    final magnitude = math.pow(10, (math.log(rawStep) / math.ln10).floor());
    final norm = rawStep / magnitude;
    final step = (norm <= 1
            ? 1
            : norm <= 2
                ? 2
                : norm <= 5
                    ? 5
                    : 10) *
        magnitude;
    return (step * _ticks).round();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = scheme.onSurfaceVariant;
    final labelStyle = theme.textTheme.labelSmall?.copyWith(color: muted);

    final maxValue = days.fold<int>(0, (m, d) => math.max(m, d.revenueCents));
    final top = niceMax(maxValue);
    final empty = maxValue == 0;

    return SizedBox(
      height: _topPad + _plotHeight + _labelHeight,
      child: Stack(
        children: [
          // Grid lines + y labels.
          for (var i = 0; i <= _ticks; i++) ...[
            Positioned(
              left: _axisWidth,
              right: 0,
              bottom: _labelHeight + _plotHeight * i / _ticks,
              child: Container(
                height: 1,
                color: i == 0
                    ? scheme.outline
                    : scheme.outlineVariant.withValues(alpha: 0.5),
              ),
            ),
            Positioned(
              left: 0,
              width: _axisWidth - 8,
              bottom: _labelHeight + _plotHeight * i / _ticks - 7,
              child: Text(
                formatMoneyCompact((top * i / _ticks).round()),
                textAlign: TextAlign.right,
                style: labelStyle,
              ),
            ),
          ],
          // Bars.
          Positioned(
            left: _axisWidth,
            right: 0,
            top: _topPad,
            bottom: 0,
            child: Row(
              children: [
                for (final d in days)
                  Expanded(
                    child: Tooltip(
                      message: '${formatMonthDay(d.day)}\n'
                          '${formatMoney(d.revenueCents)} · '
                          '${d.orderCount} order${d.orderCount == 1 ? '' : 's'}',
                      waitDuration: Duration.zero,
                      child: ColoredBox(
                        // Transparent fill makes the whole column the
                        // hover target, not just the painted bar.
                        color: Colors.transparent,
                        child: Column(
                          children: [
                            SizedBox(
                              height: _plotHeight,
                              child: Align(
                                alignment: Alignment.bottomCenter,
                                child: FractionallySizedBox(
                                  widthFactor: 0.5,
                                  heightFactor: d.revenueCents / top,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: scheme.primary,
                                      borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(4),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(
                              height: _labelHeight,
                              child: Center(
                                child: Text(
                                  formatWeekdayDay(d.day),
                                  style: labelStyle,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (empty)
            Positioned(
              left: _axisWidth,
              right: 0,
              top: _topPad,
              height: _plotHeight,
              child: Center(
                child: Text(
                  'No completed sales in this period yet',
                  style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
