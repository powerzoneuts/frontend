import 'package:uts_powerzone/core/utils/spanish_date_formatter.dart';
import 'package:uts_powerzone/features/training/domain/entities/routine_models.dart';
import 'package:uts_powerzone/features/training/domain/entities/training_failure.dart';
import 'package:uts_powerzone/features/training/domain/repositories/routines_repository.dart';

/// Escenarios ficticios de rutinas exclusivos de `DEV Demo` y pruebas.
enum DevRoutineScenario {
  assigned('assigned'),
  updated('updated'),
  restDay('rest_day'),
  notAssigned('not_assigned'),
  emptyPlan('empty_plan'),
  networkError('network_error');

  const DevRoutineScenario(this.code);
  final String code;

  static DevRoutineScenario fromCode(String? code) {
    final String normalized = (code ?? '').trim().toLowerCase();
    return DevRoutineScenario.values.firstWhere(
      (DevRoutineScenario s) => s.code == normalized,
      orElse: () => DevRoutineScenario.assigned,
    );
  }
}

/// Repositorio en memoria de rutinas exclusivo de `DEV Demo` y pruebas.
class DevDemoRoutinesRepository implements RoutinesRepository {
  DevDemoRoutinesRepository({
    DevRoutineScenario initialScenario = DevRoutineScenario.assigned,
    DateTime Function()? nowProvider,
  }) : _scenario = initialScenario,
       _now = nowProvider ?? DateTime.now;

  final DateTime Function() _now;
  DevRoutineScenario _scenario;

  DevRoutineScenario get scenario => _scenario;

  void setScenario(DevRoutineScenario next) {
    _scenario = next;
  }

  /// Resumen corto para la tarjeta `Rutinas` en Dashboard `S01`.
  String currentCardTitle() => switch (_scenario) {
    DevRoutineScenario.assigned => 'Fuerza e hipertrofia inicial',
    DevRoutineScenario.updated => 'Tren inferior actualizado',
    DevRoutineScenario.restDay => 'Día de descanso',
    DevRoutineScenario.notAssigned => 'Sin rutina asignada',
    DevRoutineScenario.emptyPlan => 'Plan sin ejercicios',
    DevRoutineScenario.networkError => 'Estado no disponible',
  };

  @override
  bool get isConfigured => true;

  @override
  bool get isSimulated => true;

  @override
  Future<DailyRoutinePlan> fetchDailyRoutine({required String userId}) async {
    final DateTime now = _now();
    final String dayLabel = SpanishDateFormatter.relativeDayLabel(now, now);

    switch (_scenario) {
      case DevRoutineScenario.networkError:
        throw const TrainingNetworkFailure(
          message: 'No pudimos actualizar tu rutina de demostración. Verifica tu conexión e intenta de nuevo.',
        );
      case DevRoutineScenario.restDay:
        return DailyRoutinePlan(
          planId: 'demo-plan-rest',
          status: RoutineDayStatus.restDay,
          dayLabel: dayLabel,
          title: 'Recuperación activa',
          trainerName: 'Entrenador de referencia (demo)',
          statusMessage: 'Hoy tienes día de descanso según este plan de ejemplo. Hidrátate y retoma en tu próxima sesión programada.',
          isDemoData: true,
        );
      case DevRoutineScenario.notAssigned:
        return DailyRoutinePlan(
          planId: 'demo-plan-none',
          status: RoutineDayStatus.notAssigned,
          dayLabel: dayLabel,
          statusMessage: 'Aún no tienes una rutina asignada por un entrenador. Cuando te asignen un plan aparecerá aquí.',
          isDemoData: true,
        );
      case DevRoutineScenario.emptyPlan:
        return DailyRoutinePlan(
          planId: 'demo-plan-empty',
          status: RoutineDayStatus.emptyPlan,
          dayLabel: dayLabel,
          title: 'Plan base en preparación',
          trainerName: 'Entrenador de referencia (demo)',
          statusMessage:
              'Este plan aún no tiene ejercicios cargados para el día de hoy.',
          isDemoData: true,
        );
      case DevRoutineScenario.updated:
        return DailyRoutinePlan(
          planId: 'demo-plan-v2',
          status: RoutineDayStatus.assigned,
          dayLabel: dayLabel,
          title: 'Tren inferior · Fase base (demo)',
          objectiveLabel: 'Acondicionamiento y fuerza general',
          trainerName: 'Entrenador de referencia (demo)',
          estimatedDurationLabel: '50 min orientativos',
          updatedAt: now,
          wasRecentlyUpdated: true,
          isDemoData: true,
          exercises: const <ExerciseItem>[
            ExerciseItem(
              exerciseId: 'demo-ex-u1',
              name: 'Sentadilla guiada en máquina',
              muscleGroup: 'Cuádriceps y glúteos',
              setsRepsLabel: '4 × 10 repeticiones',
              restLabel: 'Descanso 90 s',
              equipmentLabel: 'Máquina Smith o prensa',
              description: 'Mantén la espalda neutra y desciende de forma controlada hasta un ángulo cómodo.',
              trainerNotes: 'Ejemplo ficticio de demostración.',
            ),
            ExerciseItem(
              exerciseId: 'demo-ex-u2',
              name: 'Peso muerto rumano con mancuernas',
              muscleGroup: 'Isquiotibiales',
              setsRepsLabel: '3 × 12 repeticiones',
              restLabel: 'Descanso 75 s',
              equipmentLabel: 'Mancuernas',
              description: 'Bisagra de cadera controlada manteniendo el pecho abierto durante todo el recorrido.',
              trainerNotes: 'Ejemplo ficticio de demostración.',
            ),
          ],
        );
      case DevRoutineScenario.assigned:
        return DailyRoutinePlan(
          planId: 'demo-plan-v1',
          status: RoutineDayStatus.assigned,
          dayLabel: dayLabel,
          title: 'Fuerza e hipertrofia inicial (demo)',
          objectiveLabel: 'Acondicionamiento general',
          trainerName: 'Entrenador de referencia (demo)',
          estimatedDurationLabel: '45 min orientativos',
          updatedAt: now.subtract(const Duration(days: 2)),
          isDemoData: true,
          exercises: const <ExerciseItem>[
            ExerciseItem(
              exerciseId: 'demo-ex-1',
              name: 'Press de pecho en máquina',
              muscleGroup: 'Pectoral',
              setsRepsLabel: '3 × 12 repeticiones',
              restLabel: 'Descanso 60 s',
              equipmentLabel: 'Máquina de press sentado',
              description: 'Empuja de forma controlada manteniendo los hombros apoyados en el respaldo.',
              trainerNotes: 'Contenido de ejemplo para demostración.',
            ),
            ExerciseItem(
              exerciseId: 'demo-ex-2',
              name: 'Remo sentado con polea',
              muscleGroup: 'Espalda',
              setsRepsLabel: '3 × 12 repeticiones',
              restLabel: 'Descanso 60 s',
              equipmentLabel: 'Polea baja con agarre neutro',
              description: 'Acerca el agarre al torso sin balancear la zona lumbar y regresa despacio.',
              trainerNotes: 'Contenido de ejemplo para demostración.',
            ),
            ExerciseItem(
              exerciseId: 'demo-ex-3',
              name: 'Sentadilla goblet',
              muscleGroup: 'Tren inferior',
              setsRepsLabel: '3 × 10 repeticiones',
              restLabel: 'Descanso 75 s',
              equipmentLabel: 'Mancuerna o pesa rusa',
              description: 'Sujeta el peso pegado al pecho y mantén la mirada al frente durante la flexión.',
              trainerNotes: 'Contenido de ejemplo para demostración.',
            ),
            ExerciseItem(
              exerciseId: 'demo-ex-4',
              name: 'Plancha abdominal frontal',
              muscleGroup: 'Zona media',
              setsRepsLabel: '3 × 30 segundos',
              restLabel: 'Descanso 45 s',
              equipmentLabel: 'Colchoneta',
              description: 'Alinea hombros, cadera y tobillos respirando de manera continua.',
              trainerNotes: 'Contenido de ejemplo para demostración.',
            ),
          ],
        );
    }
  }
}
