/// Utilidades compartidas de formato de fecha y hora en español de Colombia
/// (`es_CO`) para mantener coherencia temporal entre Inicio, Horarios y Acceso.
abstract final class SpanishDateFormatter {
  static const List<String> _shortWeekdays = <String>[
    'Lun',
    'Mar',
    'Mié',
    'Jue',
    'Vie',
    'Sáb',
    'Dom',
  ];

  static const List<String> _shortMonths = <String>[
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

  static DateTime dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  static bool isSameCalendarDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// Etiqueta corta de día para selectores horizontales (`Hoy`, `Mañana`, `Lun`).
  static String shortDayChipLabel(DateTime date, DateTime referenceNow) {
    final DateTime d = dateOnly(date);
    final DateTime today = dateOnly(referenceNow);
    final int diff = d.difference(today).inDays;
    if (diff == 0) return 'Hoy';
    if (diff == 1) return 'Mañana';
    return _shortWeekdays[d.weekday - 1];
  }

  /// Etiqueta relativa consistente (`Hoy · 21 dic`, `Ayer · 20 dic`, `Mié · 17 dic`).
  static String relativeDayLabel(DateTime date, DateTime referenceNow) {
    final DateTime d = dateOnly(date);
    final DateTime today = dateOnly(referenceNow);
    final int diff = d.difference(today).inDays;
    final String dayAndMonth = '${d.day} ${_shortMonths[d.month - 1]}';
    if (diff == 0) return 'Hoy · $dayAndMonth';
    if (diff == -1) return 'Ayer · $dayAndMonth';
    if (diff == 1) return 'Mañana · $dayAndMonth';
    return '${_shortWeekdays[d.weekday - 1]} · $dayAndMonth';
  }

  /// Formatea una hora en formato 12 h colombiano (`4:00 p. m.`).
  static String formatTime(DateTime value) {
    final int hour24 = value.hour;
    final int hour12 = hour24 == 0 ? 12 : (hour24 > 12 ? hour24 - 12 : hour24);
    final String minute = value.minute.toString().padLeft(2, '0');
    final String period = hour24 < 12 ? 'a. m.' : 'p. m.';
    return '$hour12:$minute $period';
  }

  /// Formatea una franja (`4:00 p. m. — 5:00 p. m.`).
  static String formatTimeRange(DateTime start, DateTime end) =>
      '${formatTime(start)} — ${formatTime(end)}';

  /// Formatea fecha relativa + franja (`Hoy · 21 dic · 4:00 p. m. — 5:00 p. m.`).
  static String formatScheduleLabel(
    DateTime start,
    DateTime end,
    DateTime referenceNow,
  ) =>
      '${relativeDayLabel(start, referenceNow)} · ${formatTimeRange(start, end)}';
}
