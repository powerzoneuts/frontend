import 'package:flutter/foundation.dart';

/// Jerarquia sellada de fallos para Rutinas y Progreso fisico (`F06-A`).
@immutable
sealed class TrainingFailure {
  const TrainingFailure({required this.message});

  final String message;
}

class TrainingServiceUnavailableFailure extends TrainingFailure {
  const TrainingServiceUnavailableFailure({
    required super.message,
    this.isBackendPending = true,
  });

  final bool isBackendPending;
}

class TrainingNetworkFailure extends TrainingFailure {
  const TrainingNetworkFailure({required super.message});
}

class TrainingValidationFailure extends TrainingFailure {
  const TrainingValidationFailure({required super.message});
}

class TrainingRejectedFailure extends TrainingFailure {
  const TrainingRejectedFailure({required super.message});
}
