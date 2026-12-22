import 'package:flutter/foundation.dart';

/// Filtro temporal compartido entre grafica e historico de progreso (`RF-36`).
enum ProgressPeriodFilter {
  last30Days('30 días'),
  last90Days('90 días'),
  all('Todo');

  const ProgressPeriodFilter(this.label);
  final String label;
}

/// Registro privado de progreso fisico basico (`RF-35`).
///
/// No incluye clasificaciones diagnosticas, recomendaciones ni datos clinicos.
@immutable
class PhysicalProgressRecord {
  const PhysicalProgressRecord({
    required this.recordId,
    required this.recordedAt,
    required this.weightKg,
    this.waistCm,
    this.hipCm,
    this.note,
    this.isDemoData = false,
  });

  final String recordId;
  final DateTime recordedAt;
  final double weightKg;
  final double? waistCm;
  final double? hipCm;
  final String? note;
  final bool isDemoData;
}

/// Resumen privado de progreso fisico del estudiante.
///
/// El conteo de asistencias al gimnasio se mantiene estrictamente separado de
/// los registros de peso.
@immutable
class ProgressOverviewSnapshot {
  const ProgressOverviewSnapshot({
    required this.records,
    this.completedSessionsCount,
    this.isDemoData = false,
    this.isBackendPending = false,
  });

  final List<PhysicalProgressRecord> records;
  final int? completedSessionsCount;
  final bool isDemoData;
  final bool isBackendPending;

  /// Registros ordenados cronologicamente ascendente (para la grafica).
  List<PhysicalProgressRecord> filterChronological(
    ProgressPeriodFilter filter,
    DateTime referenceNow,
  ) {
    final List<PhysicalProgressRecord> filtered = records.where((
      PhysicalProgressRecord r,
    ) {
      return switch (filter) {
        ProgressPeriodFilter.last30Days => !r.recordedAt.isBefore(
          referenceNow.subtract(const Duration(days: 30)),
        ),
        ProgressPeriodFilter.last90Days => !r.recordedAt.isBefore(
          referenceNow.subtract(const Duration(days: 90)),
        ),
        ProgressPeriodFilter.all => true,
      };
    }).toList();
    filtered.sort(
      (PhysicalProgressRecord a, PhysicalProgressRecord b) =>
          a.recordedAt.compareTo(b.recordedAt),
    );
    return filtered;
  }
}

/// Entrada validada para crear un nuevo registro de progreso fisico.
@immutable
class NewProgressRecordInput {
  const NewProgressRecordInput({
    required this.recordedAt,
    required this.weightKg,
    this.waistCm,
    this.hipCm,
    this.note,
  });

  final DateTime recordedAt;
  final double weightKg;
  final double? waistCm;
  final double? hipCm;
  final String? note;
}
