import 'package:uts_powerzone/core/utils/spanish_date_formatter.dart';
import 'package:uts_powerzone/features/home/domain/entities/student_dashboard_summary.dart';
import 'package:uts_powerzone/features/home/domain/repositories/home_dashboard_repository.dart';
import 'package:uts_powerzone/features/notifications/domain/entities/notification_models.dart';
import 'package:uts_powerzone/features/schedules/domain/entities/schedule_models.dart';

/// Repositorio de demostracion exclusivo del ambiente DEV (`main_demo.dart`).
///
/// Entrega datos coherentes de una estudiante ficticia para recorrer la UI
/// completa sin simular operaciones de servidor ni mezclar con PROD.
class DevDemoHomeDashboardRepository implements HomeDashboardRepository {
  const DevDemoHomeDashboardRepository({
    this.nextReservationResolver,
    this.routineTitleResolver,
    this.unreadNoticesCountResolver,
    this.noticePreviewsResolver,
    this.nowProvider,
  });

  final ReservationRecord? Function()? nextReservationResolver;
  final String Function()? routineTitleResolver;
  final int Function()? unreadNoticesCountResolver;
  final List<NoticeItem> Function({int limit})? noticePreviewsResolver;
  final DateTime Function()? nowProvider;

  @override
  Future<StudentDashboardSummary> fetchDashboardSummary({
    required String userId,
    String? goalLabel,
  }) async {
    final DateTime now = (nowProvider ?? DateTime.now)();
    final String routineFocus = routineTitleResolver != null
        ? routineTitleResolver!()
        : (goalLabel != null && goalLabel.isNotEmpty)
        ? 'Plan base: $goalLabel'
        : 'Fuerza e hipertrofia inicial';

    final UpcomingReservationSummary? nextReservation;
    if (nextReservationResolver != null) {
      final ReservationRecord? resolved = nextReservationResolver!();
      nextReservation = resolved == null
          ? null
          : UpcomingReservationSummary(
              scheduleLabel: resolved.scheduleLabel(now),
              locationLabel: resolved.locationLabel,
              statusLabel: resolved.statusLabel,
            );
    } else {
      nextReservation = UpcomingReservationSummary(
        scheduleLabel:
            '${SpanishDateFormatter.relativeDayLabel(now, now)} · 4:00 p. m. — 5:00 p. m.',
        locationLabel: 'Sede principal Bucaramanga · Bloque deportivo',
        statusLabel: 'Franja de referencia (demo)',
      );
    }

    return StudentDashboardSummary(
      accessSubtitle: 'Comprueba tu ubicación en sede y genera tu pase QR personal para ingresar.',
      gymStatusLabel: 'Gimnasio UTS · Horario habitual',
      nextReservation: nextReservation,
      routineOverview: RoutineOverviewSummary(
        title: routineFocus,
        subtitle: '3 días semanales · Orientación general',
      ),
      progressOverview: const ProgressOverviewSummary(
        highlightValue: '3 sesiones',
        subtitle: 'Seguimiento referencial en demostración',
      ),
      notices: noticePreviewsResolver != null
          ? noticePreviewsResolver!(limit: 2)
                .map(
                  (NoticeItem item) => InstitutionalNoticePreview(
                    id: item.id,
                    title: item.title,
                    summary: item.summary,
                    publishedLabel: SpanishDateFormatter.relativeDayLabel(
                      item.publishedAt,
                      now,
                    ),
                    isUnread: !item.isRead,
                  ),
                )
                .toList(growable: false)
          : const <InstitutionalNoticePreview>[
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
      unreadNoticesCount: unreadNoticesCountResolver != null
          ? unreadNoticesCountResolver!()
          : 2,
      isDemoData: true,
      isBackendPending: false,
    );
  }
}
