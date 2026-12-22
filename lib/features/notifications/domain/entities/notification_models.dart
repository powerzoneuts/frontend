import 'package:flutter/foundation.dart';
import 'package:uts_powerzone/app/router/app_routes.dart';

/// Categorias permitidas de avisos y notificaciones (`RF-28`, `RF-30`, `RF-31`).
enum NoticeCategory {
  reservation('Reserva'),
  reminder('Recordatorio'),
  scheduleChange('Cambio de horario'),
  capacity('Aforo'),
  institutional('Comunicado');

  const NoticeCategory(this.label);
  final String label;
}

/// Lista blanca estricta de destinos internos navegables desde un aviso.
///
/// Nunca navega a URLs arbitrarias ni ejecuta acciones mutadoras (reservar,
/// cancelar o generar QR) desde el payload de la notificacion.
enum NoticeTargetRoute {
  none(null, null),
  schedules(AppRoutes.schedules, 'Ver horarios y reservas'),
  access(AppRoutes.access, 'Ir a Acceso'),
  routines(AppRoutes.routines, 'Ver mi rutina'),
  progress(AppRoutes.progress, 'Ver mi progreso');

  const NoticeTargetRoute(this.routePath, this.actionLabel);
  final String? routePath;
  final String? actionLabel;

  static NoticeTargetRoute fromPayloadKey(String? key) {
    return switch ((key ?? '').trim().toLowerCase()) {
      'schedules' => NoticeTargetRoute.schedules,
      'access' => NoticeTargetRoute.access,
      'routines' => NoticeTargetRoute.routines,
      'progress' => NoticeTargetRoute.progress,
      _ => NoticeTargetRoute.none,
    };
  }
}

/// Aviso o comunicado en la bandeja unificada del estudiante.
@immutable
class NoticeItem {
  const NoticeItem({
    required this.id,
    required this.category,
    required this.title,
    required this.summary,
    required this.body,
    required this.publishedAt,
    required this.isRead,
    this.targetRoute = NoticeTargetRoute.none,
    this.isDemoData = false,
  });

  final String id;
  final NoticeCategory category;
  final String title;
  final String summary;
  final String body;
  final DateTime publishedAt;
  final bool isRead;
  final NoticeTargetRoute targetRoute;
  final bool isDemoData;

  NoticeItem copyWith({bool? isRead}) {
    return NoticeItem(
      id: id,
      category: category,
      title: title,
      summary: summary,
      body: body,
      publishedAt: publishedAt,
      isRead: isRead ?? this.isRead,
      targetRoute: targetRoute,
      isDemoData: isDemoData,
    );
  }
}

/// Pagina de avisos con conteo total autoritativo de no leidos.
@immutable
class NoticesPage {
  const NoticesPage({
    required this.items,
    required this.unreadCount,
    required this.page,
    required this.hasMore,
    this.isDemoData = false,
    this.isBackendPending = false,
  });

  final List<NoticeItem> items;
  final int unreadCount;
  final int page;
  final bool hasMore;
  final bool isDemoData;
  final bool isBackendPending;
}

/// Preferencia de notificacion por categoria (`RF-31`).
@immutable
class NotificationCategoryPreference {
  const NotificationCategoryPreference({
    required this.category,
    required this.label,
    required this.description,
    required this.enabled,
    this.isEditable = true,
    this.lockReason,
  });

  final NoticeCategory category;
  final String label;
  final String description;
  final bool enabled;
  final bool isEditable;
  final String? lockReason;

  NotificationCategoryPreference copyWith({bool? enabled}) {
    return NotificationCategoryPreference(
      category: category,
      label: label,
      description: description,
      enabled: enabled ?? this.enabled,
      isEditable: isEditable,
      lockReason: lockReason,
    );
  }
}

/// Estado del permiso de notificaciones del sistema operativo.
enum SystemNotificationPermissionStatus {
  notRequested,
  granted,
  denied,
  permanentlyDenied,
  unavailable,
}

/// Estado de la integracion/suscripcion push real (`F07-B`).
enum PushSubscriptionStatus { pendingIntegration, active, inactive }
