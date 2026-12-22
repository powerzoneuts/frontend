import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;
import 'package:uts_powerzone/core/config/app_config.dart';
import 'package:uts_powerzone/core/config/app_config_provider.dart';
import 'package:uts_powerzone/features/auth/presentation/providers/auth_providers.dart';
import 'package:uts_powerzone/features/training/data/repositories/dev_demo_progress_repository.dart';
import 'package:uts_powerzone/features/training/data/repositories/dev_demo_routines_repository.dart';
import 'package:uts_powerzone/features/training/data/repositories/supabase_progress_repository.dart';
import 'package:uts_powerzone/features/training/data/repositories/supabase_routines_repository.dart';
import 'package:uts_powerzone/features/training/domain/repositories/progress_repository.dart';
import 'package:uts_powerzone/features/training/domain/repositories/routines_repository.dart';

/// Reloj inyectable compartido para Rutinas y Progreso fisico.
final Provider<DateTime Function()> trainingClockProvider =
    Provider<DateTime Function()>((Ref ref) => DateTime.now);

class DevRoutineScenarioNotifier extends Notifier<DevRoutineScenario> {
  @override
  DevRoutineScenario build() {
    final AppConfig config = ref.watch(appConfigProvider);
    return DevRoutineScenario.fromCode(config.demoRoutineScenarioCode);
  }

  void selectScenario(DevRoutineScenario scenario) {
    state = scenario;
  }
}

final NotifierProvider<DevRoutineScenarioNotifier, DevRoutineScenario>
devRoutineScenarioProvider =
    NotifierProvider<DevRoutineScenarioNotifier, DevRoutineScenario>(
      DevRoutineScenarioNotifier.new,
    );

class DevProgressScenarioNotifier extends Notifier<DevProgressScenario> {
  @override
  DevProgressScenario build() {
    final AppConfig config = ref.watch(appConfigProvider);
    return DevProgressScenario.fromCode(config.demoProgressScenarioCode);
  }

  void selectScenario(DevProgressScenario scenario) {
    state = scenario;
  }
}

final NotifierProvider<DevProgressScenarioNotifier, DevProgressScenario>
devProgressScenarioProvider =
    NotifierProvider<DevProgressScenarioNotifier, DevProgressScenario>(
      DevProgressScenarioNotifier.new,
    );

final Provider<DevDemoRoutinesRepository?> devDemoRoutinesRepositoryProvider =
    Provider<DevDemoRoutinesRepository?>((Ref ref) {
      final AppConfig config = ref.watch(appConfigProvider);
      if (!config.enableDevAuthSimulation) return null;

      final DevRoutineScenario scenario = ref.watch(devRoutineScenarioProvider);
      final DateTime Function() clock = ref.watch(trainingClockProvider);
      return DevDemoRoutinesRepository(
        initialScenario: scenario,
        nowProvider: clock,
      );
    });

final Provider<DevDemoProgressRepository?> devDemoProgressRepositoryProvider =
    Provider<DevDemoProgressRepository?>((Ref ref) {
      final AppConfig config = ref.watch(appConfigProvider);
      if (!config.enableDevAuthSimulation) return null;

      final DevProgressScenario scenario = ref.watch(
        devProgressScenarioProvider,
      );
      final DateTime Function() clock = ref.watch(trainingClockProvider);
      return DevDemoProgressRepository(
        initialScenario: scenario,
        nowProvider: clock,
      );
    });

/// Repositorio de rutinas estrictamente aislado entre DEV Demo y Supabase.
final Provider<RoutinesRepository> routinesRepositoryProvider =
    Provider<RoutinesRepository>((Ref ref) {
      final AppConfig config = ref.watch(appConfigProvider);
      final bool simActive =
          config.enableDevAuthSimulation &&
          ref.watch(devSimulationActiveProvider);
      if (simActive) {
        final DevDemoRoutinesRepository? demoRepo = ref.watch(
          devDemoRoutinesRepositoryProvider,
        );
        if (demoRepo != null) return demoRepo;
      }
      final sb.SupabaseClient? client = ref.watch(supabaseClientProvider);
      return SupabaseRoutinesRepository(client: client);
    });

/// Repositorio de progreso fisico estrictamente aislado entre DEV Demo y Supabase.
final Provider<ProgressRepository> progressRepositoryProvider =
    Provider<ProgressRepository>((Ref ref) {
      final AppConfig config = ref.watch(appConfigProvider);
      final bool simActive =
          config.enableDevAuthSimulation &&
          ref.watch(devSimulationActiveProvider);
      if (simActive) {
        final DevDemoProgressRepository? demoRepo = ref.watch(
          devDemoProgressRepositoryProvider,
        );
        if (demoRepo != null) return demoRepo;
      }
      final sb.SupabaseClient? client = ref.watch(supabaseClientProvider);
      return SupabaseProgressRepository(client: client);
    });
