import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;
import 'package:uts_powerzone/core/config/app_config.dart';
import 'package:uts_powerzone/core/config/app_config_provider.dart';
import 'package:uts_powerzone/features/access/data/repositories/dev_demo_access_repository.dart';
import 'package:uts_powerzone/features/access/data/repositories/supabase_access_repository.dart';
import 'package:uts_powerzone/features/access/data/services/geolocator_location_service.dart';
import 'package:uts_powerzone/features/access/data/services/permission_handler_camera_service.dart';
import 'package:uts_powerzone/features/access/domain/repositories/access_repository.dart';
import 'package:uts_powerzone/features/access/domain/services/device_access_services.dart';
import 'package:uts_powerzone/features/auth/presentation/providers/auth_providers.dart';
import 'package:uts_powerzone/features/schedules/presentation/providers/schedules_providers.dart';

/// Reloj inyectable para calcular vigencias y duraciones en acceso QR.
final Provider<DateTime Function()> accessClockProvider =
    Provider<DateTime Function()>((Ref ref) => DateTime.now);

final Provider<LocationAccessService> locationAccessServiceProvider =
    Provider<LocationAccessService>(
      (Ref ref) => const GeolocatorLocationService(),
    );

final Provider<CameraPermissionService> cameraPermissionServiceProvider =
    Provider<CameraPermissionService>(
      (Ref ref) => const PermissionHandlerCameraService(),
    );

class DevAccessScenarioNotifier extends Notifier<DevAccessScenario> {
  @override
  DevAccessScenario build() {
    final AppConfig config = ref.watch(appConfigProvider);
    return DevAccessScenario.fromCode(config.demoAccessScenarioCode);
  }

  void selectScenario(DevAccessScenario scenario) {
    state = scenario;
  }
}

final NotifierProvider<DevAccessScenarioNotifier, DevAccessScenario>
devAccessScenarioProvider =
    NotifierProvider<DevAccessScenarioNotifier, DevAccessScenario>(
      DevAccessScenarioNotifier.new,
    );

final Provider<DevDemoAccessRepository?> devDemoAccessRepositoryProvider =
    Provider<DevDemoAccessRepository?>((Ref ref) {
      final AppConfig config = ref.watch(appConfigProvider);
      if (!config.enableDevAuthSimulation) return null;

      final DevAccessScenario scenario = ref.watch(devAccessScenarioProvider);
      final DateTime Function() clock = ref.watch(accessClockProvider);
      final demoSchedules = ref.watch(devDemoSchedulesRepositoryProvider);
      return DevDemoAccessRepository(
        initialScenario: scenario,
        nowProvider: clock,
        accessEligibleReservationResolver:
            demoSchedules?.currentAccessEligibleReservation,
      );
    });

/// Proveedor del repositorio de Acceso QR estrictamente aislado entre DEV Demo
/// y el adaptador oficial Supabase (`PROD` nunca instancia el simulador).
final Provider<AccessRepository> accessRepositoryProvider =
    Provider<AccessRepository>((Ref ref) {
      final AppConfig config = ref.watch(appConfigProvider);
      final bool simActive =
          config.enableDevAuthSimulation &&
          ref.watch(devSimulationActiveProvider);

      if (simActive) {
        final DevDemoAccessRepository? demoRepo = ref.watch(
          devDemoAccessRepositoryProvider,
        );
        if (demoRepo != null) return demoRepo;
      }

      final sb.SupabaseClient? client = ref.watch(supabaseClientProvider);
      return SupabaseAccessRepository(client: client);
    });
