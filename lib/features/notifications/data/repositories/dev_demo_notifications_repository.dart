import 'package:uts_powerzone/features/notifications/domain/entities/notification_failure.dart';
import 'package:uts_powerzone/features/notifications/domain/entities/notification_models.dart';
import 'package:uts_powerzone/features/notifications/domain/repositories/notifications_repository.dart';

/// Escenarios ficticios de avisos y preferencias exclusivos de `DEV Demo`.
enum DevNotificationScenario {
  standard('standard'),
  empty('empty'),
  networkError('network_error'),
  readError('read_error'),
  prefSaveError('pref_save_error');

  const DevNotificationScenario(this.code);
  final String code;

  static DevNotificationScenario fromCode(String? code) {
    final String normalized = (code ?? '').trim().toLowerCase();
    return DevNotificationScenario.values.firstWhere(
      (DevNotificationScenario s) => s.code == normalized,
      orElse: () => DevNotificationScenario.standard,
    );
  }
}

/// Repositorio en memoria de avisos y preferencias exclusivo de `DEV Demo`.
///
/// Fuente unica para campana de `Inicio`, insignia de `Avisos`, filtro
/// `No leidos` y novedades en modo demostracion. Nunca se instancia en `PROD`.
class DevDemoNotificationsRepository implements NotificationsRepository {
  DevDemoNotificationsRepository({
    DevNotificationScenario initialScenario = DevNotificationScenario.standard,
    DateTime Function()? nowProvider,
  }) : _scenario = initialScenario,
       _now = nowProvider ?? DateTime.now {
    _seed();
  }

  final DateTime Function() _now;
  DevNotificationScenario _scenario;
  late List<NoticeItem> _items;
  late List<NotificationCategoryPreference> _preferences;

  DevNotificationScenario get scenario => _scenario;

  void setScenario(DevNotificationScenario next) {
    _scenario = next;
    _seed();
  }

  void _seed() {
    final DateTime now = _now();
    if (_scenario == DevNotificationScenario.empty) {
      _items = <NoticeItem>[];
    } else {
      _items = <NoticeItem>[
        NoticeItem(
          id: 'demo-notice-1',
          category: NoticeCategory.institutional,
          title: 'Recordatorio de carné institucional y toalla personal',
          summary: 'Para el ingreso regular al gimnasio UTS se recomienda asistir con hidratación y toalla individual.',
          body: 'Al presentar tu acceso en portería lleva tu carné institucional vigente, hidratación y toalla personal para el uso adecuado de las máquinas (comunicado de demostración).',
          publishedAt: now.subtract(const Duration(hours: 2)),
          isRead: false,
          targetRoute: NoticeTargetRoute.access,
          isDemoData: true,
        ),
        NoticeItem(
          id: 'demo-notice-2',
          category: NoticeCategory.capacity,
          title: 'Franjas de mayor afluencia en jornada de la tarde',
          summary: 'Entre las 4:00 p. m. y 6:00 p. m. se registra mayor ocupación; planifica tu asistencia con anticipación.',
          body: 'Te sugerimos revisar la disponibilidad en Horarios antes de desplazarte para encontrar cupos con menor ocupación (aviso de demostración).',
          publishedAt: now.subtract(const Duration(days: 1)),
          isRead: false,
          targetRoute: NoticeTargetRoute.schedules,
          isDemoData: true,
        ),
        NoticeItem(
          id: 'demo-notice-3',
          category: NoticeCategory.reminder,
          title: 'Consulta tu rutina antes de iniciar',
          summary:
              'Recuerda revisar el plan de referencia asignado para tu sesión.',
          body: 'En la sección Mi rutina puedes consultar los ejercicios y tiempos de descanso de ejemplo sin generar registros de asistencia.',
          publishedAt: now.subtract(const Duration(days: 2)),
          isRead: true,
          targetRoute: NoticeTargetRoute.routines,
          isDemoData: true,
        ),
        NoticeItem(
          id: 'demo-notice-4',
          category: NoticeCategory.scheduleChange,
          title: 'Mantenimiento programado de referencia',
          summary:
              'Ejemplo de aviso informativo sobre ajuste de horario en sala.',
          body: 'Este comunicado ficticio ilustra cómo se vería una notificación de cambio de horario en una futura integración real.',
          publishedAt: now.subtract(const Duration(days: 4)),
          isRead: true,
          targetRoute: NoticeTargetRoute.schedules,
          isDemoData: true,
        ),
        NoticeItem(
          id: 'demo-notice-5',
          category: NoticeCategory.reservation,
          title: 'Confirmación de franja de ejemplo',
          summary: 'Tu reserva de referencia quedó visible en Mis reservas y en Inicio.',
          body: 'Las notificaciones operativas de reserva nunca ejecutan cambios automáticos ni generan códigos QR por sí solas.',
          publishedAt: now.subtract(const Duration(days: 6)),
          isRead: true,
          targetRoute: NoticeTargetRoute.schedules,
          isDemoData: true,
        ),
        NoticeItem(
          id: 'demo-notice-6',
          category: NoticeCategory.institutional,
          title: 'Actualización de normas de uso (demo)',
          summary: 'Consulta los lineamientos de convivencia del gimnasio institucional.',
          body: 'Aviso de referencia para demostrar paginación en la bandeja unificada de Avisos.',
          publishedAt: now.subtract(const Duration(days: 9)),
          isRead: true,
          targetRoute: NoticeTargetRoute.none,
          isDemoData: true,
        ),
      ];
    }

    _preferences = const <NotificationCategoryPreference>[
      NotificationCategoryPreference(
        category: NoticeCategory.reservation,
        label: 'Reservas y cambios',
        description: 'Confirmaciones, cancelaciones y ajustes de tus franjas.',
        enabled: true,
        isEditable: true,
      ),
      NotificationCategoryPreference(
        category: NoticeCategory.reminder,
        label: 'Recordatorios',
        description: 'Recordatorios previos a tus entrenamientos programados.',
        enabled: true,
        isEditable: true,
      ),
      NotificationCategoryPreference(
        category: NoticeCategory.capacity,
        label: 'Aforo y disponibilidad',
        description: 'Avisos sobre franjas con mayor ocupación en sala.',
        enabled: false,
        isEditable: true,
      ),
      NotificationCategoryPreference(
        category: NoticeCategory.institutional,
        label: 'Comunicados institucionales',
        description: 'Mensajes oficiales del gimnasio UTS PowerZone.',
        enabled: true,
        isEditable: false,
        lockReason: 'Categoría informativa gestionada por la institución.',
      ),
    ];
  }

  /// Lectura sincrónica interna para mantener `Inicio` y `Avisos` sincronizados.
  int currentUnreadCount() => _items.where((NoticeItem n) => !n.isRead).length;

  /// Lectura sincrónica de los últimos avisos para la vista previa de `Inicio`.
  List<NoticeItem> currentPreviews({int limit = 2}) =>
      _items.take(limit).toList(growable: false);

  /// Inserta un aviso evitando duplicados por ID y manteniendo orden cronológico.
  void addNoticeIfAbsent(NoticeItem notice) {
    if (_items.any((NoticeItem n) => n.id == notice.id)) return;
    _items.add(notice);
    _items.sort(
      (NoticeItem a, NoticeItem b) => b.publishedAt.compareTo(a.publishedAt),
    );
  }

  @override
  bool get isConfigured => true;

  @override
  bool get isSimulated => true;

  @override
  Future<NoticesPage> fetchNotices({
    required String userId,
    int page = 0,
    int pageSize = 5,
  }) async {
    if (_scenario == DevNotificationScenario.networkError) {
      throw const NotificationNetworkFailure(
        message: 'No pudimos actualizar tus avisos en este momento.',
      );
    }
    final int start = page * pageSize;
    final int end = (start + pageSize).clamp(0, _items.length);
    final List<NoticeItem> slice = start >= _items.length
        ? const <NoticeItem>[]
        : _items.sublist(start, end);

    return NoticesPage(
      items: slice,
      unreadCount: currentUnreadCount(),
      page: page,
      hasMore: end < _items.length,
      isDemoData: true,
    );
  }

  @override
  Future<int> markAsRead({
    required String userId,
    required String noticeId,
  }) async {
    if (_scenario == DevNotificationScenario.readError) {
      throw const NotificationNetworkFailure(
        message:
            'No pudimos confirmar la lectura del aviso. El contador no cambió.',
      );
    }
    final int index = _items.indexWhere((NoticeItem n) => n.id == noticeId);
    if (index != -1 && !_items[index].isRead) {
      _items[index] = _items[index].copyWith(isRead: true);
    }
    return currentUnreadCount();
  }

  @override
  Future<List<NotificationCategoryPreference>> fetchPreferences({
    required String userId,
  }) async {
    if (_scenario == DevNotificationScenario.networkError) {
      throw const NotificationNetworkFailure(
        message: 'No pudimos consultar tus preferencias de notificación.',
      );
    }
    return List<NotificationCategoryPreference>.unmodifiable(_preferences);
  }

  @override
  Future<NotificationCategoryPreference> updatePreference({
    required String userId,
    required NoticeCategory category,
    required bool enabled,
  }) async {
    if (_scenario == DevNotificationScenario.prefSaveError) {
      throw const NotificationNetworkFailure(
        message: 'No pudimos guardar el cambio en tus preferencias. Intenta de nuevo.',
      );
    }
    final int idx = _preferences.indexWhere(
      (NotificationCategoryPreference p) => p.category == category,
    );
    if (idx == -1) {
      throw const NotificationValidationFailure(
        message: 'Categoría de notificación no reconocida.',
      );
    }
    final NotificationCategoryPreference current = _preferences[idx];
    if (!current.isEditable) {
      throw NotificationValidationFailure(
        message:
            current.lockReason ??
            'Esta categoría no puede desactivarse desde la app.',
      );
    }
    final NotificationCategoryPreference updated = current.copyWith(
      enabled: enabled,
    );
    _preferences[idx] = updated;
    return updated;
  }
}
