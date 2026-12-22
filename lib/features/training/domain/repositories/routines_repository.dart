import 'package:uts_powerzone/features/training/domain/entities/routine_models.dart';

/// Contrato de lectura de la rutina diaria asignada al estudiante (`RF-34`).
abstract interface class RoutinesRepository {
  bool get isConfigured;
  bool get isSimulated;

  Future<DailyRoutinePlan> fetchDailyRoutine({required String userId});
}
