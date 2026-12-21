import 'package:supabase_flutter/supabase_flutter.dart' as sb;
import 'package:uts_powerzone/features/home/domain/entities/student_dashboard_summary.dart';
import 'package:uts_powerzone/features/home/domain/repositories/home_dashboard_repository.dart';

/// Repositorio real para el dashboard principal (`S01`).
///
/// En Fase 03 prepara el contrato de lectura desde Supabase; mientras las
/// tablas operativas de acceso QR, reservas, rutinas y comunicados no esten
/// conectadas y verificadas, reporta un estado honesto sin simular datos.
class SupabaseHomeDashboardRepository implements HomeDashboardRepository {
  const SupabaseHomeDashboardRepository({this.client});

  final sb.SupabaseClient? client;

  @override
  Future<StudentDashboardSummary> fetchDashboardSummary({
    required String userId,
    String? goalLabel,
  }) async {
    final bool hasClient = client != null;
    return StudentDashboardSummary(
      accessSubtitle: hasClient
          ? 'El acceso QR institucional aún no está habilitado en este servidor.'
          : 'El control de ingreso institucional todavía no está disponible en esta versión.',
      gymStatusLabel: 'Gimnasio Institucional UTS',
      nextReservation: null,
      routineOverview: const RoutineOverviewSummary(
        title: 'Rutinas personalizadas',
        subtitle: 'Disponible al conectar el módulo de entrenamiento',
      ),
      progressOverview: const ProgressOverviewSummary(
        highlightValue: 'Sin registros aún',
        subtitle: 'Tu historial físico se mostrará aquí',
      ),
      notices: const <InstitutionalNoticePreview>[],
      unreadNoticesCount: 0,
      isDemoData: false,
      isBackendPending: !hasClient,
    );
  }
}
