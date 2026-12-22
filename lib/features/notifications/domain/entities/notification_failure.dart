import 'package:flutter/foundation.dart';

/// Jerarquia sellada de fallos para Avisos, Notificaciones y Perfil (`F07-A`).
@immutable
sealed class NotificationFailure {
  const NotificationFailure({required this.message});

  final String message;
}

class NotificationServiceUnavailableFailure extends NotificationFailure {
  const NotificationServiceUnavailableFailure({
    required super.message,
    this.isBackendPending = true,
  });

  final bool isBackendPending;
}

class NotificationNetworkFailure extends NotificationFailure {
  const NotificationNetworkFailure({required super.message});
}

class NotificationValidationFailure extends NotificationFailure {
  const NotificationValidationFailure({required super.message});
}
