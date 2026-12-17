import 'package:uts_powerzone/features/home/domain/entities/student_dashboard_summary.dart';
import 'package:uts_powerzone/features/home/domain/repositories/home_dashboard_repository.dart';

/// Repositorio de demostracion exclusivo del ambiente DEV (`main_demo.dart`).
///
/// Entrega datos coherentes de una estudiante ficticia para recorrer la UI
/// completa sin simular operaciones de servidor ni mezclar con PROD.
class DevDemoHomeDashboardRepository implements HomeDashboardRepository {
  const DevDemoHomeDashboardRepository();

  @override
  Future<StudentDashboardSummary> fetchDashboardSummary({
    required String userId,
    String? goalLabel,
  }) async {
    final String routineFocus = (goalLabel != null && goalLabel.isNotEmpty)
        ? 'Plan base: $goalLabel'
        : 'Fuerza e hipertrofia inicial';

    return StudentDashboardSummary(
      accessSubtitle: 'Ingreso QR dinámico y validación de ubicación estarán activos en tu próximo módulo de acceso.',
      gymStatusLabel: 'Gimnasio UTS · Horario habitual',
      nextReservation: const UpcomingReservationSummary(
        scheduleLabel: 'Hoy · 4:00 p. m. — 5:00 p. m.',
        locationLabel: 'Sede principal Bucaramanga · Bloque deportivo',
        statusLabel: 'Franja de referencia (demo)',
      ),
      routineOverview: RoutineOverviewSummary(
        title: routineFocus,
        subtitle: '3 días semanales · Orientación general',
      ),
      progressOverview: const ProgressOverviewSummary(
        highlightValue: '3 sesiones',
        subtitle: 'Seguimiento referencial en demostración',
      ),
      notices: const <InstitutionalNoticePreview>[
        InstitutionalNoticePreview(
          id: 'demo-notice-1',
          title: 'Recordatorio de carné institucional y toalla personal',
          summary: 'Para el ingreso regular al gimnasio UTS se recomienda asistir con hidratación y toalla individual.',
          publishedLabel: 'Hoy',
          isUnread: true,
        ),
        InstitutionalNoticePreview(
          id: 'demo-notice-2',
          title: 'Franjas de mayor afluencia en jornada de la tarde',
          summary: 'Entre las 4:00 p. m. y 6:00 p. m. se registra mayor ocupación; planifica tu asistencia con anticipación.',
          publishedLabel: 'Ayer',
          isUnread: true,
        ),
      ],
      unreadNoticesCount: 2,
      isDemoData: true,
      isBackendPending: false,
    );
  }
}
