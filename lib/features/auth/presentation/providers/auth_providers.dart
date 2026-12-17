import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;
import 'package:uts_powerzone/core/config/app_config.dart';
import 'package:uts_powerzone/core/config/app_config_provider.dart';
import 'package:uts_powerzone/features/auth/data/datasources/supabase_auth_datasource.dart';
import 'package:uts_powerzone/features/auth/data/repositories/dev_simulated_auth_repository.dart';
import 'package:uts_powerzone/features/auth/data/repositories/supabase_auth_repository.dart';
import 'package:uts_powerzone/features/auth/domain/repositories/auth_repository.dart';
import 'package:uts_powerzone/features/onboarding/data/repositories/dev_simulated_onboarding_repository.dart';
import 'package:uts_powerzone/features/onboarding/data/repositories/supabase_onboarding_repository.dart';
import 'package:uts_powerzone/features/onboarding/domain/repositories/onboarding_repository.dart';

/// Cliente de Supabase inyectado cuando la configuracion externa esta activa.
final Provider<sb.SupabaseClient?> supabaseClientProvider =
    Provider<sb.SupabaseClient?>((Ref ref) => null);

class DevSimulationActiveNotifier extends Notifier<bool> {
  @override
  bool build() {
    final AppConfig config = ref.watch(appConfigProvider);
    return config.enableDevAuthSimulation && config.demoMode;
  }

  void setActive(bool value) {
    final AppConfig config = ref.read(appConfigProvider);
    if (!config.enableDevAuthSimulation) {
      state = false;
      return;
    }
    state = value;
  }
}

/// Controla si el modo de simulacion DEV esta activo (siempre false en PROD).
final NotifierProvider<DevSimulationActiveNotifier, bool>
devSimulationActiveProvider =
    NotifierProvider<DevSimulationActiveNotifier, bool>(
      DevSimulationActiveNotifier.new,
    );

class DevAuthScenarioNotifier extends Notifier<DevAuthScenario> {
  @override
  DevAuthScenario build() {
    final AppConfig config = ref.watch(appConfigProvider);
    return switch (config.demoScenarioCode.trim().toLowerCase()) {
      'existing' || 'existing_student' => DevAuthScenario.existingStudent,
      'trainer' => DevAuthScenario.trainer,
      'admin' => DevAuthScenario.admin,
      'survey_pending' => DevAuthScenario.surveyPending,
      _ => DevAuthScenario.newStudent,
    };
  }

  void selectScenario(DevAuthScenario scenario) {
    state = scenario;
  }
}

final NotifierProvider<DevAuthScenarioNotifier, DevAuthScenario>
devAuthScenarioProvider =
    NotifierProvider<DevAuthScenarioNotifier, DevAuthScenario>(
      DevAuthScenarioNotifier.new,
    );

final Provider<DevSimulatedAuthRepository?> devSimulatedAuthRepositoryProvider =
    Provider<DevSimulatedAuthRepository?>((Ref ref) {
      final AppConfig config = ref.watch(appConfigProvider);
      if (!config.enableDevAuthSimulation) return null;

      final DevSimulatedAuthRepository repo = DevSimulatedAuthRepository(
        initialScenario: ref.read(devAuthScenarioProvider),
      );
      ref.onDispose(repo.dispose);
      return repo;
    });

final Provider<AuthRepository> authRepositoryProvider =
    Provider<AuthRepository>((Ref ref) {
      final AppConfig config = ref.watch(appConfigProvider);
      final bool simActive =
          config.enableDevAuthSimulation &&
          ref.watch(devSimulationActiveProvider);

      if (simActive) {
        final DevSimulatedAuthRepository? simRepo = ref.watch(
          devSimulatedAuthRepositoryProvider,
        );
        if (simRepo != null) return simRepo;
      }

      final sb.SupabaseClient? client = ref.watch(supabaseClientProvider);
      return SupabaseAuthRepository(
        SupabaseAuthDatasource(config: config.supabase, client: client),
      );
    });

final Provider<OnboardingRepository> onboardingRepositoryProvider =
    Provider<OnboardingRepository>((Ref ref) {
      final AppConfig config = ref.watch(appConfigProvider);
      final AuthRepository authRepo = ref.watch(authRepositoryProvider);

      if (config.enableDevAuthSimulation &&
          authRepo is DevSimulatedAuthRepository) {
        return DevSimulatedOnboardingRepository(authRepo);
      }

      final sb.SupabaseClient? client = ref.watch(supabaseClientProvider);
      return SupabaseOnboardingRepository(client: client);
    });
