/// Utilidades de normalizacion y validacion de entradas de perfil y encuesta.
abstract final class InputSanitizers {
  static const double minWeightKg = 35.0;
  static const double maxWeightKg = 250.0;
  static const double minHeightCm = 120.0;
  static const double maxHeightCm = 230.0;

  /// Normaliza decimales en espanol de Colombia (acepta coma o punto)
  /// y valida maximo dos cifras decimales.
  static double? parseColombianDecimal(String raw) {
    final String cleaned = raw.trim().replaceAll(' ', '');
    if (cleaned.isEmpty) return null;

    // Rechaza multiples separadores o caracteres no numericos.
    final String normalized = cleaned.replaceAll(',', '.');
    final RegExp pattern = RegExp(r'^\d+(\.\d{1,2})?$');
    if (!pattern.hasMatch(normalized)) return null;

    return double.tryParse(normalized);
  }

  /// Valida el peso en kilogramos dentro del rango permitido (35 a 250 kg).
  static String? validateWeightKg(String raw) {
    final String trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return 'Ingresa tu peso actual en kilogramos.';
    }
    final double? value = parseColombianDecimal(trimmed);
    if (value == null) {
      return 'Ingresa un valor numérico válido (hasta 2 decimales).';
    }
    if (value < minWeightKg || value > maxWeightKg) {
      return 'El peso debe estar entre 35 y 250 kg.';
    }
    return null;
  }

  /// Valida la estatura ingresada en centimetros (120 a 230 cm, equiv. 1,20-2,30 m).
  static String? validateHeightCm(String raw) {
    final String trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return 'Ingresa tu estatura actual en centímetros.';
    }
    final double? value = parseColombianDecimal(trimmed);
    if (value == null) {
      return 'Ingresa un valor numérico válido en centímetros.';
    }
    if (value < minHeightCm || value > maxHeightCm) {
      return 'La estatura debe estar entre 120 y 230 cm (1,20 a 2,30 m).';
    }
    return null;
  }

  /// Convierte centimetros a metros redondeado a 2 decimales para contrato API.
  static double heightCmToMeters(double heightCm) {
    return double.parse((heightCm / 100.0).toStringAsFixed(2));
  }

  /// Calcula el IMC de referencia previa; el backend debe recalcular y validar.
  static double calculateBmiPreview({
    required double weightKg,
    required double heightCm,
  }) {
    final double heightM = heightCm / 100.0;
    if (heightM <= 0) return 0;
    return double.parse((weightKg / (heightM * heightM)).toStringAsFixed(2));
  }

  /// Valida un telefono colombiano opcional o requerido (7 a 15 digitos).
  static String? validatePhone(String raw) {
    final String digits = raw.replaceAll(RegExp(r'[\s\-\(\)]'), '');
    if (digits.isEmpty) {
      return 'Ingresa un número de teléfono de contacto.';
    }
    if (!RegExp(r'^\+?\d{7,15}$').hasMatch(digits)) {
      return 'Ingresa un número de teléfono válido (entre 7 y 15 dígitos).';
    }
    return null;
  }
}
