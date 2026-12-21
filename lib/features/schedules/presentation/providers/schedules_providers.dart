import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;
import 'package:uts_powerzone/core/config/app_config.dart';
import 'package:uts_powerzone/core/config/app_config_provider.dart';
import 'package:uts_powerzone/features/auth/presentation/providers/auth_providers.dart';
import 'package:uts_powerzone/features/schedules/data/repositories/dev_demo_schedules_repository.dart';
import 'package:uts_powerzone/features/schedules/data/repositories/supabase_schedules_repository.dart';
import 'package:uts_powerzone/features/schedules/domain/repositories/schedules_repository.dart';

/// Reloj inyectable compartido para mantener consistencia entre Inicio,
/// Horarios y Acceso.
final Provider<DateTime Function()> schedulesClockProvider =
    Provider<DateTime Function()>((Ref ref) => DateTime.now);

class DevScheduleScenarioNotifier extends Notifier<DevScheduleScenario> {
  @override
  DevScheduleScenario build() {
    final AppConfig config = ref.watch(appConfigProvider);
    return DevScheduleScenario.fromCode(config.demoScheduleScenarioCode);
  }

  void selectScenario(DevScheduleScenario scenario) {
    state = scenario;
  }
}

final NotifierProvider<DevScheduleScenarioNotifier, DevScheduleScenario>
devScheduleScenarioProvider =
    NotifierProvider<DevScheduleScenarioNotifier, DevScheduleScenario>(
      DevScheduleScenarioNotifier.new,
    );

/// Contador reactivo de mutaciones en reservas demo para sincronizar Inicio y Acceso.
class DemoSchedulesRevisionNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state += 1;
}

final NotifierProvider<DemoSchedulesRevisionNotifier, int>
demoSchedulesRevisionProvider =
    NotifierProvider<DemoSchedulesRevisionNotifier, int>(
      DemoSchedulesRevisionNotifier.new,
    );

final Provider<DevDemoSchedulesRepository?> devDemoSchedulesRepositoryProvider =
    Provider<DevDemoSchedulesRepository?>((Ref ref) {
      final AppConfig config = ref.watch(appConfigProvider);
      if (!config.enableDevAuthSimulation) return null;

      final DevScheduleScenario scenario = ref.watch(
        devScheduleScenarioProvider,
      );
      final DateTime Function() clock = ref.watch(schedulesClockProvider);
      return DevDemoSchedulesRepository(
        initialScenario: scenario,
        nowProvider: clock,
      );
    });

/// Repositorio de Horarios y Reservas estrictamente aislado entre DEV Demo y
/// el adaptador oficial Supabase (`PROD` nunca instancia el simulador).
final Provider<SchedulesRepository> schedulesRepositoryProvider =
    Provider<SchedulesRepository>((Ref ref) {
      final AppConfig config = ref.watch(appConfigProvider);
      final bool simActive =
          config.enableDevAuthSimulation &&
          ref.watch(devSimulationActiveProvider);

      if (simActive) {
        final DevDemoSchedulesRepository? demoRepo = ref.watch(
          devDemoSchedulesRepositoryProvider,
        );
        if (demoRepo != null) return demoRepo;
      }

      final sb.SupabaseClient? client = ref.watch(supabaseClientProvider);
      return SupabaseSchedulesRepository(client: client);
    });
