import 'package:flutter/foundation.dart';

/// Estado operativo del plan diario de entrenamiento del estudiante.
enum RoutineDayStatus { assigned, restDay, notAssigned, emptyPlan }

/// Ejercicio individual incluido en un plan asignado por un entrenador.
@immutable
class ExerciseItem {
  const ExerciseItem({
    required this.exerciseId,
    required this.name,
    required this.muscleGroup,
    required this.setsRepsLabel,
    this.restLabel,
    this.equipmentLabel,
    this.description,
    this.trainerNotes,
  });

  final String exerciseId;
  final String name;
  final String muscleGroup;
  final String setsRepsLabel;
  final String? restLabel;
  final String? equipmentLabel;
  final String? description;
  final String? trainerNotes;
}

/// Plan de rutina diaria asignado y consultable por el estudiante (`RF-34`).
@immutable
class DailyRoutinePlan {
  const DailyRoutinePlan({
    required this.planId,
    required this.status,
    required this.dayLabel,
    this.title,
    this.objectiveLabel,
    this.trainerName,
    this.estimatedDurationLabel,
    this.exercises = const <ExerciseItem>[],
    this.statusMessage,
    this.updatedAt,
    this.wasRecentlyUpdated = false,
    this.isDemoData = false,
    this.isBackendPending = false,
  });

  final String planId;
  final RoutineDayStatus status;
  final String dayLabel;
  final String? title;
  final String? objectiveLabel;
  final String? trainerName;
  final String? estimatedDurationLabel;
  final List<ExerciseItem> exercises;
  final String? statusMessage;
  final DateTime? updatedAt;
  final bool wasRecentlyUpdated;
  final bool isDemoData;
  final bool isBackendPending;
}
