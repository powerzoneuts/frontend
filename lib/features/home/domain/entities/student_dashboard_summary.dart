import 'package:flutter/foundation.dart';

/// Resumen de la proxima franja reservada del estudiante para la vista S01.
@immutable
class UpcomingReservationSummary {
  const UpcomingReservationSummary({
    required this.scheduleLabel,
    required this.locationLabel,
    required this.statusLabel,
  });

  final String scheduleLabel;
  final String locationLabel;
  final String statusLabel;
}

/// Resumen no clinico de rutina activa del estudiante.
@immutable
class RoutineOverviewSummary {
  const RoutineOverviewSummary({required this.title, required this.subtitle});

  final String title;
  final String subtitle;
}

/// Resumen no clinico de seguimiento fisico del estudiante.
@immutable
class ProgressOverviewSummary {
  const ProgressOverviewSummary({
    required this.highlightValue,
    required this.subtitle,
  });

  final String highlightValue;
  final String subtitle;
}

/// Vista previa de un comunicado o aviso institucional.
@immutable
class InstitutionalNoticePreview {
  const InstitutionalNoticePreview({
    required this.id,
    required this.title,
    required this.summary,
    required this.publishedLabel,
    required this.isUnread,
  });

  final String id;
  final String title;
  final String summary;
  final String publishedLabel;
  final bool isUnread;
}

/// Estado resumido del dashboard principal del estudiante (`S01`).
@immutable
class StudentDashboardSummary {
  const StudentDashboardSummary({
    required this.accessSubtitle,
    required this.gymStatusLabel,
    this.nextReservation,
    this.routineOverview,
    this.progressOverview,
    this.notices = const <InstitutionalNoticePreview>[],
    this.unreadNoticesCount = 0,
    this.isDemoData = false,
    this.isBackendPending = false,
  });

  final String accessSubtitle;
  final String gymStatusLabel;
  final UpcomingReservationSummary? nextReservation;
  final RoutineOverviewSummary? routineOverview;
  final ProgressOverviewSummary? progressOverview;
  final List<InstitutionalNoticePreview> notices;
  final int unreadNoticesCount;
  final bool isDemoData;
  final bool isBackendPending;
}
