/// Escapa celdas CSV neutralizando inyección de fórmulas (`=`, `+`, `-`, `@`).
abstract final class CsvSanitizer {
  static String escapeCell(Object? raw) {
    String text = (raw ?? '').toString().replaceAll('"', '""');
    if (text.isNotEmpty && '=+-@\t\r'.contains(text[0])) {
      text = "'$text";
    }
    return '"$text"';
  }

  static String buildCsv({
    required List<String> headers,
    required List<List<Object?>> rows,
  }) {
    final StringBuffer buffer = StringBuffer();
    buffer.writeln(headers.map(escapeCell).join(','));
    for (final List<Object?> row in rows) {
      buffer.writeln(row.map(escapeCell).join(','));
    }
    return buffer.toString();
  }
}
