import 'package:uts_powerzone/features/training/domain/entities/progress_models.dart';

/// Contrato de consulta y registro privado de progreso fisico (`RF-35`/`RF-36`).
abstract interface class ProgressRepository {
  bool get isConfigured;
  bool get isSimulated;

  Future<ProgressOverviewSnapshot> fetchProgressOverview({
    required String userId,
  });

  Future<PhysicalProgressRecord> createProgressRecord({
    required String userId,
    required NewProgressRecordInput input,
  });
}
