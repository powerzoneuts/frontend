/// Formateador unificado de fecha y hora en español colombiano (`America/Bogota`).
abstract final class SpanishDateFormatter {
  static const List<String> _weekdays = <String>[
    'Lun',
    'Mar',
    'Mié',
    'Jue',
    'Vie',
    'Sáb',
    'Dom',
  ];

  static const List<String> _months = <String>[
    'ene',
    'feb',
    'mar',
    'abr',
    'may',
    'jun',
    'jul',
    'ago',
    'sep',
    'oct',
    'nov',
    'dic',
  ];

  static String formatDate(DateTime dt) =>
      '${_weekdays[dt.weekday - 1]} ${dt.day} ${_months[dt.month - 1]} ${dt.year}';

  static String formatShortDate(DateTime dt) =>
      '${dt.day} ${_months[dt.month - 1]}';

  static String formatTime(DateTime dt) {
    final int h = dt.hour == 0 ? 12 : (dt.hour > 12 ? dt.hour - 12 : dt.hour);
    final String m = dt.minute.toString().padLeft(2, '0');
    final String period = dt.hour < 12 ? 'a. m.' : 'p. m.';
    return '$h:$m $period';
  }

  static String formatTimeRange(DateTime start, DateTime end) =>
      '${formatTime(start)} — ${formatTime(end)}';

  static String formatDateTime(DateTime dt) =>
      '${formatShortDate(dt)}, ${formatTime(dt)}';
}
