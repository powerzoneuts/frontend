import 'package:flutter/foundation.dart';
import 'package:uts_powerzone/core/security/input_sanitizers.dart';

/// Pregunta 2: Condicion fisica actual del estudiante.
enum FitnessLevel {
  beginner(
    'Sedentario / Principiante',
    'Inicio reciente o poca actividad semanal',
  ),
  intermediate(
    'Moderado / Intermedio',
    'Actividad física ocasional o moderada',
  ),
  active('Activo / Regular', 'Entrenamiento frecuente en las últimas semanas');

  const FitnessLevel(this.label, this.description);
  final String label;
  final String description;
}

/// Pregunta 3: Tipo de entrenamiento preferido.
enum TrainingTypePreference {
  strength('Musculación y fuerza', 'Trabajo orientado a cargas y máquinas'),
  functional('Entrenamiento funcional', 'Movilidad, estabilidad y circuitos'),
  cardio('Cardio y resistencia', 'Capacidad aeróbica y acondicionamiento'),
  mixed('Mixto / General', 'Combinación equilibrada de fuerza y cardio');

  const TrainingTypePreference(this.label, this.description);
  final String label;
  final String description;
}

/// Opcion de objetivo principal (Pregunta 1), prevista para `training_goals`.
@immutable
class TrainingGoalOption {
  const TrainingGoalOption({
    required this.id,
    required this.label,
    required this.description,
    this.isActive = true,
  });

  final String id;
  final String label;
  final String description;
  final bool isActive;
}

/// Borrador de la encuesta inicial de maximo cinco preguntas.
///
/// Se conserva unicamente en memoria durante la sesion activa;
/// nunca se persiste sin proteccion en SharedPreferences.
@immutable
class InitialSurveyDraft {
  const InitialSurveyDraft({
    this.selectedGoal,
    this.fitnessLevel,
    this.trainingType,
    this.weightKg,
    this.heightCm,
    this.weeklyDaysAvailable,
  });

  static const int maxQuestions = 5;
  static const int defaultMaxWeeklyDays = 3;

  final TrainingGoalOption? selectedGoal;
  final FitnessLevel? fitnessLevel;
  final TrainingTypePreference? trainingType;
  final double? weightKg;
  final double? heightCm;
  final int? weeklyDaysAvailable;

  double? get heightMeters =>
      heightCm == null ? null : InputSanitizers.heightCmToMeters(heightCm!);

  double? get bmiPreview {
    if (weightKg == null || heightCm == null) return null;
    return InputSanitizers.calculateBmiPreview(
      weightKg: weightKg!,
      heightCm: heightCm!,
    );
  }

  bool isStepComplete(int stepIndex) {
    return switch (stepIndex) {
      0 => selectedGoal != null,
      1 => fitnessLevel != null,
      2 => trainingType != null,
      3 =>
        weightKg != null &&
            heightCm != null &&
            weightKg! >= InputSanitizers.minWeightKg &&
            weightKg! <= InputSanitizers.maxWeightKg &&
            heightCm! >= InputSanitizers.minHeightCm &&
            heightCm! <= InputSanitizers.maxHeightCm,
      4 =>
        weeklyDaysAvailable != null &&
            weeklyDaysAvailable! >= 1 &&
            weeklyDaysAvailable! <= defaultMaxWeeklyDays,
      _ => false,
    };
  }

  bool get isAllComplete =>
      isStepComplete(0) &&
      isStepComplete(1) &&
      isStepComplete(2) &&
      isStepComplete(3) &&
      isStepComplete(4);

  InitialSurveyDraft copyWith({
    TrainingGoalOption? selectedGoal,
    FitnessLevel? fitnessLevel,
    TrainingTypePreference? trainingType,
    double? weightKg,
    double? heightCm,
    int? weeklyDaysAvailable,
  }) {
    return InitialSurveyDraft(
      selectedGoal: selectedGoal ?? this.selectedGoal,
      fitnessLevel: fitnessLevel ?? this.fitnessLevel,
      trainingType: trainingType ?? this.trainingType,
      weightKg: weightKg ?? this.weightKg,
      heightCm: heightCm ?? this.heightCm,
      weeklyDaysAvailable: weeklyDaysAvailable ?? this.weeklyDaysAvailable,
    );
  }
}
