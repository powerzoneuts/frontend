import 'package:supabase_flutter/supabase_flutter.dart' as sb;
import 'package:uts_powerzone/features/training/domain/entities/routine_models.dart';
import 'package:uts_powerzone/features/training/domain/entities/training_failure.dart';
import 'package:uts_powerzone/features/training/domain/repositories/routines_repository.dart';

/// Adaptador oficial hacia Supabase para rutinas asignadas (`F06-B`).
///
/// Mientras el backend de rutinas/catalogo no este verificado y desplegado,
/// falla de forma honesta sin inventar ejercicios ni prescripciones locales.
class SupabaseRoutinesRepository implements RoutinesRepository {
  const SupabaseRoutinesRepository({required this.client});

  final sb.SupabaseClient? client;

  @override
  bool get isConfigured => client != null;

  @override
  bool get isSimulated => false;

  @override
  Future<DailyRoutinePlan> fetchDailyRoutine({required String userId}) async {
    throw const TrainingServiceUnavailableFailure(
      message: 'No podemos consultar tu rutina asignada en este momento. La integración con el módulo de entrenadores todavía no está disponible.',
      isBackendPending: true,
    );
  }
}
