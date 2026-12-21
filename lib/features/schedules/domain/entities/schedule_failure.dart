import 'package:flutter/foundation.dart';

/// Motivos tipados de rechazo del backend/fixture en horarios y reservas.
enum ScheduleRejectionReason {
  backendPending,
  slotFull,
  conflictExists,
  weeklyLimitReached,
  outsideBookingWindow,
  facilityClosed,
  sessionExpired,
  reservationNotFound,
  modificationNotSupported,
  uncertainResponse,
  unknown,
}

/// Jerarquia sellada de fallos para el modulo de horarios y reservas (`F05-A`).
@immutable
sealed class ScheduleFailure {
  const ScheduleFailure({required this.message});

  final String message;
}

class ScheduleServiceUnavailableFailure extends ScheduleFailure {
  const ScheduleServiceUnavailableFailure({
    required super.message,
    this.isBackendPending = true,
  });

  final bool isBackendPending;
}

class ScheduleNetworkFailure extends ScheduleFailure {
  const ScheduleNetworkFailure({required super.message});
}

class ScheduleRejectedFailure extends ScheduleFailure {
  const ScheduleRejectedFailure({required this.reason, required super.message});

  final ScheduleRejectionReason reason;
}
