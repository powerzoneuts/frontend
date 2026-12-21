import 'package:flutter/foundation.dart';
import 'package:uts_powerzone/features/access/domain/entities/access_failure.dart';

/// Estado operativo de disponibilidad y aforo reportado por el origen autorizado.
enum GymAvailabilityStatus {
  open,
  nearCapacity,
  full,
  closed,
  pendingIntegration,
}

/// Reserva vigente relevante para el acceso inmediato al gimnasio.
@immutable
class AccessReservationSnapshot {
  const AccessReservationSnapshot({
    required this.reservationId,
    required this.scheduleLabel,
    required this.locationLabel,
    required this.statusLabel,
    this.startsAt,
    this.endsAt,
  });

  final String reservationId;
  final String scheduleLabel;
  final String locationLabel;
  final String statusLabel;
  final DateTime? startsAt;
  final DateTime? endsAt;
}

/// Lectura puntual de ubicacion capturada bajo demanda como senal para el servidor.
///
/// El cliente nunca decide si una coordenada esta dentro o fuera de la geocerca.
@immutable
class AccessLocationFix {
  const AccessLocationFix({
    required this.latitude,
    required this.longitude,
    required this.accuracyMeters,
    required this.capturedAt,
    this.isMocked = false,
  });

  final double latitude;
  final double longitude;
  final double accuracyMeters;
  final DateTime capturedAt;
  final bool isMocked;
}

/// Estado del permiso y senal de ubicacion en el flujo del estudiante.
enum LocationReadinessStatus {
  notRequested,
  checking,
  ready,
  serviceDisabled,
  denied,
  deniedForever,
  unavailableOrInsufficient,
}

/// Pase QR emitido por el servidor (o representacion claramente no valida en demo).
@immutable
class AccessQrPass {
  const AccessQrPass({
    required this.passId,
    required this.payload,
    required this.issuedAt,
    required this.expiresAt,
    this.displayReference,
    this.isDemoPass = false,
    this.isRevoked = false,
    this.demoBannerLabel,
  });

  final String passId;
  final String payload;
  final DateTime issuedAt;
  final DateTime expiresAt;
  final String? displayReference;
  final bool isDemoPass;
  final bool isRevoked;
  final String? demoBannerLabel;

  /// Determina si la vigencia orientativa del pase ya vencio frente a [now].
  bool isExpiredAt(DateTime now) => !now.isBefore(expiresAt) || isRevoked;

  Duration remainingAt(DateTime now) {
    final Duration diff = expiresAt.difference(now);
    return diff.isNegative ? Duration.zero : diff;
  }
}

/// Sesion de asistencia confirmada por respuesta autorizada del servidor.
@immutable
class ActiveAttendanceSession {
  const ActiveAttendanceSession({
    required this.sessionId,
    required this.checkInAt,
    required this.scheduleLabel,
    required this.locationLabel,
    this.isDemoData = false,
  });

  final String sessionId;
  final DateTime checkInAt;
  final String scheduleLabel;
  final String locationLabel;
  final bool isDemoData;

  Duration elapsedAt(DateTime now) {
    final Duration diff = now.difference(checkInAt);
    return diff.isNegative ? Duration.zero : diff;
  }
}

/// Registro individual del historial de asistencias confirmadas.
@immutable
class AttendanceHistoryRecord {
  const AttendanceHistoryRecord({
    required this.recordId,
    required this.dateLabel,
    required this.slotLabel,
    required this.durationLabel,
    required this.statusLabel,
    this.isDemoData = false,
  });

  final String recordId;
  final String dateLabel;
  final String slotLabel;
  final String durationLabel;
  final String statusLabel;
  final bool isDemoData;
}

/// Pagina del historial de asistencias con contrato de paginacion.
@immutable
class AttendanceHistoryPage {
  const AttendanceHistoryPage({
    required this.items,
    required this.page,
    required this.hasMore,
    this.isDemoData = false,
  });

  final List<AttendanceHistoryRecord> items;
  final int page;
  final bool hasMore;
  final bool isDemoData;
}

/// Resumen operativo de acceso consultado al repositorio autorizado o demo.
@immutable
class AccessOverviewSnapshot {
  const AccessOverviewSnapshot({
    required this.availabilityStatus,
    required this.availabilityLabel,
    required this.statusMessage,
    this.currentOccupancy,
    this.maxCapacity,
    this.activeReservation,
    this.activeSession,
    this.isDemoData = false,
    this.isBackendPending = false,
  });

  final GymAvailabilityStatus availabilityStatus;
  final String availabilityLabel;
  final String statusMessage;
  final int? currentOccupancy;
  final int? maxCapacity;
  final AccessReservationSnapshot? activeReservation;
  final ActiveAttendanceSession? activeSession;
  final bool isDemoData;
  final bool isBackendPending;
}

/// Accion resuelta por el servidor al validar un pase QR en porteria.
enum QrValidationActionType { entry, exit, rejected }

/// Decision oficial del servidor tras escanear un codigo QR en porteria.
@immutable
class QrValidationDecision {
  const QrValidationDecision({
    required this.allowed,
    required this.actionType,
    required this.processedAt,
    required this.message,
    this.studentName,
    this.studentEmail,
    this.scheduleLabel,
    this.rejectionReason,
    this.isDemoData = false,
  });

  final bool allowed;
  final QrValidationActionType actionType;
  final DateTime processedAt;
  final String message;
  final String? studentName;
  final String? studentEmail;
  final String? scheduleLabel;
  final AccessRejectionReason? rejectionReason;
  final bool isDemoData;
}

/// Estado del permiso y disponibilidad de camara para el escaner autorizado.
enum CameraReadinessStatus {
  notRequested,
  checking,
  ready,
  denied,
  deniedForever,
  unavailable,
}
