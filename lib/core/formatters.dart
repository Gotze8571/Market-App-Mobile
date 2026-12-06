/// Small display helpers, kept dependency-free (no intl package).

/// 123456 -> "$1,234.56"
String formatMoney(int cents) {
  final negative = cents < 0;
  final abs = cents.abs();
  final whole = (abs ~/ 100).toString();
  final fraction = (abs % 100).toString().padLeft(2, '0');

  final grouped = StringBuffer();
  for (var i = 0; i < whole.length; i++) {
    if (i > 0 && (whole.length - i) % 3 == 0) grouped.write(',');
    grouped.write(whole[i]);
  }
  return '${negative ? '-' : ''}\$$grouped.$fraction';
}

/// Compact form for chart axes: 150000 -> "$1.5k".
String formatMoneyCompact(int cents) {
  final dollars = cents / 100;
  if (dollars.abs() >= 1000000) {
    return '\$${_trim(dollars / 1000000)}M';
  }
  if (dollars.abs() >= 1000) return '\$${_trim(dollars / 1000)}k';
  return '\$${_trim(dollars)}';
}

String _trim(double v) {
  final s = v.toStringAsFixed(1);
  return s.endsWith('.0') ? s.substring(0, s.length - 2) : s;
}

/// Parses "12", "12.5", "$1,234.50" into cents; null if invalid.
int? parseMoneyToCents(String input) {
  final cleaned = input.replaceAll(RegExp(r'[\s,$]'), '');
  if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(cleaned)) return null;
  final parts = cleaned.split('.');
  final whole = int.parse(parts[0]);
  final fraction = parts.length > 1 ? int.parse(parts[1].padRight(2, '0')) : 0;
  return whole * 100 + fraction;
}

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];
const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

/// "Dec 1, 14:05"
String formatDateTime(DateTime d) {
  final hh = d.hour.toString().padLeft(2, '0');
  final mm = d.minute.toString().padLeft(2, '0');
  return '${_months[d.month - 1]} ${d.day}, $hh:$mm';
}

/// "Mon 1"
String formatWeekdayDay(DateTime d) => '${_weekdays[d.weekday - 1]} ${d.day}';

/// "Dec 1"
String formatMonthDay(DateTime d) => '${_months[d.month - 1]} ${d.day}';
