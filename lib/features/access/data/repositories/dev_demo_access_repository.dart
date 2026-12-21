import 'package:uts_powerzone/core/utils/spanish_date_formatter.dart';
import 'package:uts_powerzone/features/access/domain/entities/access_failure.dart';
import 'package:uts_powerzone/features/access/domain/entities/access_models.dart';
import 'package:uts_powerzone/features/access/domain/repositories/access_repository.dart';
import 'package:uts_powerzone/features/schedules/domain/entities/schedule_models.dart';

/// Escenarios ficticios de Acceso QR disponibles solo en DEV Demo y pruebas.
enum DevAccessScenario {
  ready('ready'),
  noReservation('no_reservation'),
  outOfZone('out_of_zone'),
  capacityFull('capacity_full'),
  expiredQr('expired_qr'),
  activeSession('active_session'),
  historyEmpty('history_empty'),
  historyError('history_error');

  const DevAccessScenario(this.code);
  final String code;

  static DevAccessScenario fromCode(String? code) {
    final String normalized = (code ?? '').trim().toLowerCase();
    return DevAccessScenario.values.firstWhere(
      (DevAccessScenario s) => s.code == normalized,
      orElse: () => DevAccessScenario.ready,
    );
  }
}

/// Repositorio de demostracion exclusivo para DEV (`main_demo.dart`) y pruebas.
///
/// Nunca debe instanciarse ni ser alcanzable en `PROD`. Los pases QR generados
/// utilizan una carga inequivocamente invalida para el sistema real.
class DevDemoAccessRepository implements AccessRepository {
  DevDemoAccessRepository({
    DevAccessScenario initialScenario = DevAccessScenario.ready,
    this.passTtl = const Duration(seconds: 30),
    DateTime Function()? nowProvider,
    this.accessEligibleReservationResolver,
  }) : _scenario = initialScenario,
       _now = nowProvider ?? DateTime.now {
    _seedScenarioState();
  }

  static const String demoPassWarning = 'Demostración · No válido para ingreso';
  static const String demoPayloadPrefix =
      'DEMO-POWERZONE-NO-VALIDO-PARA-INGRESO';

  final Duration passTtl;
  final DateTime Function() _now;
  final ReservationRecord? Function()? accessEligibleReservationResolver;

  DevAccessScenario _scenario;
  int _passCounter = 0;
  final Set<String> _consumedPayloads = <String>{};
  ActiveAttendanceSession? _activeSession;
  late List<AttendanceHistoryRecord> _historyRecords;

  DevAccessScenario get scenario => _scenario;

  void setScenario(DevAccessScenario next) {
    _scenario = next;
    _consumedPayloads.clear();
    _seedScenarioState();
  }

  void _seedScenarioState() {
    final DateTime now = _now();
    _activeSession = _scenario == DevAccessScenario.activeSession
        ? ActiveAttendanceSession(
            sessionId: 'demo-session-active-1',
            checkInAt: now.subtract(const Duration(minutes: 24)),
            scheduleLabel: 'Hoy · 4:00 p. m. — 5:00 p. m.',
            locationLabel: 'Sede principal Bucaramanga · Bloque deportivo',
            isDemoData: true,
          )
        : null;

    final DateTime today = SpanishDateFormatter.dateOnly(now);
    _historyRecords = _scenario == DevAccessScenario.historyEmpty
        ? <AttendanceHistoryRecord>[]
        : <AttendanceHistoryRecord>[
            AttendanceHistoryRecord(
              recordId: 'demo-att-1',
              dateLabel: SpanishDateFormatter.relativeDayLabel(
                today.subtract(const Duration(days: 1)),
                now,
              ),
              slotLabel: '4:00 p. m. — 5:00 p. m.',
              durationLabel: '52 min',
              statusLabel: 'Finalizada (demo)',
              isDemoData: true,
            ),
            AttendanceHistoryRecord(
              recordId: 'demo-att-2',
              dateLabel: SpanishDateFormatter.relativeDayLabel(
                today.subtract(const Duration(days: 3)),
                now,
              ),
              slotLabel: '10:00 a. m. — 11:00 a. m.',
              durationLabel: '48 min',
              statusLabel: 'Finalizada (demo)',
              isDemoData: true,
            ),
            AttendanceHistoryRecord(
              recordId: 'demo-att-3',
              dateLabel: SpanishDateFormatter.relativeDayLabel(
                today.subtract(const Duration(days: 5)),
                now,
              ),
              slotLabel: '2:00 p. m. — 3:00 p. m.',
              durationLabel: '55 min',
              statusLabel: 'Finalizada (demo)',
              isDemoData: true,
            ),
            AttendanceHistoryRecord(
              recordId: 'demo-att-4',
              dateLabel: SpanishDateFormatter.relativeDayLabel(
                today.subtract(const Duration(days: 8)),
                now,
              ),
              slotLabel: '8:00 a. m. — 9:00 a. m.',
              durationLabel: '44 min',
              statusLabel: 'Finalizada (demo)',
              isDemoData: true,
            ),
            AttendanceHistoryRecord(
              recordId: 'demo-att-5',
              dateLabel: SpanishDateFormatter.relativeDayLabel(
                today.subtract(const Duration(days: 10)),
                now,
              ),
              slotLabel: '4:00 p. m. — 5:00 p. m.',
              durationLabel: '50 min',
              statusLabel: 'Finalizada (demo)',
              isDemoData: true,
            ),
            AttendanceHistoryRecord(
              recordId: 'demo-att-6',
              dateLabel: SpanishDateFormatter.relativeDayLabel(
                today.subtract(const Duration(days: 12)),
                now,
              ),
              slotLabel: '9:00 a. m. — 10:00 a. m.',
              durationLabel: '46 min',
              statusLabel: 'Finalizada (demo)',
              isDemoData: true,
            ),
          ];
  }

  @override
  bool get isConfigured => true;

  @override
  bool get isSimulated => true;

  @override
  Future<AccessOverviewSnapshot> fetchAccessOverview({
    required String userId,
  }) async {
    final DateTime now = _now();
    if (_scenario == DevAccessScenario.noReservation) {
      return const AccessOverviewSnapshot(
        availabilityStatus: GymAvailabilityStatus.open,
        availabilityLabel: 'Disponible · 18/45 cupos',
        statusMessage: 'Necesitas una reserva activa para solicitar tu pase QR de ingreso.',
        currentOccupancy: 18,
        maxCapacity: 45,
        activeReservation: null,
        isDemoData: true,
      );
    }

    if (_scenario == DevAccessScenario.capacityFull) {
      return AccessOverviewSnapshot(
        availabilityStatus: GymAvailabilityStatus.full,
        availabilityLabel: 'Aforo completo',
        statusMessage:
            'El gimnasio alcanzó el aforo máximo permitido en este momento.',
        currentOccupancy: 45,
        maxCapacity: 45,
        activeReservation: AccessReservationSnapshot(
          reservationId: 'demo-res-01',
          scheduleLabel: 'Hoy · 4:00 p. m. — 5:00 p. m.',
          locationLabel: 'Sede principal Bucaramanga · Bloque deportivo',
          statusLabel: 'Reserva demo en espera',
          startsAt: now,
          endsAt: now.add(const Duration(hours: 1)),
        ),
        isDemoData: true,
      );
    }

    final bool useResolvedReservation =
        accessEligibleReservationResolver != null &&
        _scenario == DevAccessScenario.ready;
    final ReservationRecord? resolvedBooking = useResolvedReservation
        ? accessEligibleReservationResolver!()
        : null;

    if (useResolvedReservation &&
        resolvedBooking == null &&
        _activeSession == null) {
      return const AccessOverviewSnapshot(
        availabilityStatus: GymAvailabilityStatus.open,
        availabilityLabel: 'Disponible · 18/45 cupos',
        statusMessage: 'Necesitas una reserva vigente para hoy antes de solicitar tu pase QR de ingreso.',
        currentOccupancy: 18,
        maxCapacity: 45,
        activeReservation: null,
        isDemoData: true,
      );
    }

    final AccessReservationSnapshot effectiveReservation =
        resolvedBooking != null
        ? AccessReservationSnapshot(
            reservationId: resolvedBooking.bookingId,
            scheduleLabel: resolvedBooking.scheduleLabel(now),
            locationLabel: resolvedBooking.locationLabel,
            statusLabel: resolvedBooking.statusLabel,
            startsAt: resolvedBooking.startsAt,
            endsAt: resolvedBooking.endsAt,
          )
        : AccessReservationSnapshot(
            reservationId: 'demo-res-01',
            scheduleLabel:
                '${SpanishDateFormatter.relativeDayLabel(now, now)} · 4:00 p. m. — 5:00 p. m.',
            locationLabel: 'Sede principal Bucaramanga · Bloque deportivo',
            statusLabel: 'Franja de referencia (demo)',
            startsAt: now,
            endsAt: now.add(const Duration(hours: 1)),
          );

    return AccessOverviewSnapshot(
      availabilityStatus: GymAvailabilityStatus.open,
      availabilityLabel: _activeSession != null
          ? 'Asistencia activa (demo)'
          : 'Disponible · 18/45 cupos',
      statusMessage: _activeSession != null
          ? 'Tu ingreso de demostración está activo. Puedes registrar salida cuando finalices.'
          : 'Reserva de referencia lista para demostrar la verificación de ubicación y QR.',
      currentOccupancy: 18,
      maxCapacity: 45,
      activeReservation: effectiveReservation,
      activeSession: _activeSession,
      isDemoData: true,
    );
  }

  @override
  Future<AccessQrPass> requestAccessQrPass({
    required String userId,
    required AccessLocationFix locationFix,
    String? reservationId,
  }) async {
    switch (_scenario) {
      case DevAccessScenario.noReservation:
        throw const AccessRejectedFailure(
          reason: AccessRejectionReason.noActiveReservation,
          message: 'No encontramos una reserva vigente para esta franja horaria. Revisa tus horarios disponibles.',
        );
      case DevAccessScenario.outOfZone:
        throw const AccessRejectedFailure(
          reason: AccessRejectionReason.outsideGeofence,
          message: 'Tu ubicación actual está fuera de la zona autorizada del gimnasio UTS. Acércate a portería e intenta de nuevo.',
        );
      case DevAccessScenario.capacityFull:
        throw const AccessRejectedFailure(
          reason: AccessRejectionReason.capacityFull,
          message: 'El aforo actual del gimnasio está completo. Espera unos minutos o consulta otra franja.',
        );
      case DevAccessScenario.expiredQr:
      case DevAccessScenario.ready:
      case DevAccessScenario.activeSession:
      case DevAccessScenario.historyEmpty:
      case DevAccessScenario.historyError:
        if (_scenario == DevAccessScenario.ready &&
            accessEligibleReservationResolver != null &&
            accessEligibleReservationResolver!() == null &&
            _activeSession == null) {
          throw const AccessRejectedFailure(
            reason: AccessRejectionReason.noActiveReservation,
            message: 'No encontramos una reserva vigente para hoy. Reserva una franja en Horarios antes de generar tu código.',
          );
        }
        _passCounter += 1;
        final DateTime now = _now();
        final Duration ttl = _scenario == DevAccessScenario.expiredQr
            ? const Duration(seconds: 2)
            : passTtl;
        return AccessQrPass(
          passId: 'demo-pass-$_passCounter',
          payload: '$demoPayloadPrefix-$_passCounter',
          displayReference: 'DEMO-${_passCounter.toString().padLeft(4, '0')}',
          issuedAt: now,
          expiresAt: now.add(ttl),
          isDemoPass: true,
          demoBannerLabel: demoPassWarning,
        );
    }
  }

  @override
  Future<AttendanceHistoryPage> fetchAttendanceHistory({
    required String userId,
    int page = 0,
    int pageSize = 5,
  }) async {
    if (_scenario == DevAccessScenario.historyError) {
      throw const AccessNetworkFailure(
        message:
            'No pudimos consultar el historial de asistencias de demostración.',
      );
    }
    final int start = page * pageSize;
    if (start >= _historyRecords.length) {
      return AttendanceHistoryPage(
        items: const <AttendanceHistoryRecord>[],
        page: page,
        hasMore: false,
        isDemoData: true,
      );
    }
    final int end = (start + pageSize).clamp(0, _historyRecords.length);
    return AttendanceHistoryPage(
      items: _historyRecords.sublist(start, end),
      page: page,
      hasMore: end < _historyRecords.length,
      isDemoData: true,
    );
  }

  @override
  Future<QrValidationDecision> validateScannedQr({
    required String trainerUserId,
    required String rawQrPayload,
  }) async {
    final String trimmed = rawQrPayload.trim();
    final DateTime now = _now();

    if (trimmed == 'DEMO-EXPIRED') {
      return QrValidationDecision(
        allowed: false,
        actionType: QrValidationActionType.rejected,
        processedAt: now,
        message: 'El código QR presentado ya venció. Pide al estudiante generar uno nuevo.',
        studentName: 'Camila Torres',
        rejectionReason: AccessRejectionReason.tokenExpired,
        isDemoData: true,
      );
    }
    if (trimmed == 'DEMO-USED' || _consumedPayloads.contains(trimmed)) {
      return QrValidationDecision(
        allowed: false,
        actionType: QrValidationActionType.rejected,
        processedAt: now,
        message: 'Este código QR ya fue utilizado anteriormente.',
        studentName: 'Camila Torres',
        rejectionReason: AccessRejectionReason.tokenAlreadyUsed,
        isDemoData: true,
      );
    }
    if (trimmed == 'DEMO-CAPACITY') {
      return QrValidationDecision(
        allowed: false,
        actionType: QrValidationActionType.rejected,
        processedAt: now,
        message:
            'Ingreso rechazado: el aforo actual del gimnasio está completo.',
        studentName: 'Camila Torres',
        rejectionReason: AccessRejectionReason.capacityFull,
        isDemoData: true,
      );
    }
    if (trimmed == 'DEMO-OUTSIDE') {
      return QrValidationDecision(
        allowed: false,
        actionType: QrValidationActionType.rejected,
        processedAt: now,
        message: 'Ingreso rechazado: ubicación fuera de la zona autorizada.',
        studentName: 'Camila Torres',
        rejectionReason: AccessRejectionReason.outsideGeofence,
        isDemoData: true,
      );
    }
    if (trimmed == 'DEMO-EXIT') {
      return QrValidationDecision(
        allowed: true,
        actionType: QrValidationActionType.exit,
        processedAt: now,
        message: 'Salida registrada correctamente (demostración).',
        studentName: 'Camila Torres',
        studentEmail: 'camila.torres@correo.uts.edu.co',
        scheduleLabel: 'Hoy · 4:00 p. m. — 5:00 p. m.',
        isDemoData: true,
      );
    }

    if (trimmed.startsWith(demoPayloadPrefix) || trimmed == 'DEMO-ENTRY') {
      _consumedPayloads.add(trimmed);
      _activeSession = ActiveAttendanceSession(
        sessionId: 'demo-session-${_consumedPayloads.length}',
        checkInAt: now,
        scheduleLabel: 'Hoy · 4:00 p. m. — 5:00 p. m.',
        locationLabel: 'Sede principal Bucaramanga · Bloque deportivo',
        isDemoData: true,
      );
      return QrValidationDecision(
        allowed: true,
        actionType: QrValidationActionType.entry,
        processedAt: now,
        message: 'Ingreso autorizado y asistencia iniciada (demostración).',
        studentName: 'Camila Torres',
        studentEmail: 'camila.torres@correo.uts.edu.co',
        scheduleLabel: 'Hoy · 4:00 p. m. — 5:00 p. m.',
        isDemoData: true,
      );
    }

    return QrValidationDecision(
      allowed: false,
      actionType: QrValidationActionType.rejected,
      processedAt: now,
      message: 'Código QR no reconocido o sin firma institucional válida.',
      rejectionReason: AccessRejectionReason.tokenInvalid,
      isDemoData: true,
    );
  }

  @override
  Future<ActiveAttendanceSession?> registerConfirmedExit({
    required String userId,
    required String sessionId,
  }) async {
    final ActiveAttendanceSession? current = _activeSession;
    if (current == null || current.sessionId != sessionId) {
      throw const AccessRejectedFailure(
        reason: AccessRejectionReason.noActiveSessionToExit,
        message: 'No hay una asistencia activa para cerrar en este momento.',
      );
    }

    final int minutes = current.elapsedAt(_now()).inMinutes.clamp(1, 240);
    _historyRecords.insert(
      0,
      AttendanceHistoryRecord(
        recordId: 'demo-att-closed-${_historyRecords.length + 1}',
        dateLabel: 'Hoy',
        slotLabel: current.scheduleLabel,
        durationLabel: '$minutes min',
        statusLabel: 'Finalizada (demo)',
        isDemoData: true,
      ),
    );
    _activeSession = null;
    return null;
  }
}
