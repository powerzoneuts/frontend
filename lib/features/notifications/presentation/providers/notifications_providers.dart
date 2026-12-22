import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;
import 'package:uts_powerzone/core/config/app_config.dart';
import 'package:uts_powerzone/core/config/app_config_provider.dart';
import 'package:uts_powerzone/features/auth/presentation/providers/auth_providers.dart';
import 'package:uts_powerzone/features/notifications/data/repositories/dev_demo_notifications_repository.dart';
import 'package:uts_powerzone/features/notifications/data/repositories/supabase_notifications_repository.dart';
import 'package:uts_powerzone/features/notifications/data/services/permission_handler_notification_service.dart';
import 'package:uts_powerzone/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:uts_powerzone/features/notifications/domain/services/notification_permission_service.dart';

final Provider<DateTime Function()> notificationsClockProvider =
    Provider<DateTime Function()>((Ref ref) => DateTime.now);

final Provider<NotificationPermissionService>
notificationPermissionServiceProvider = Provider<NotificationPermissionService>(
  (Ref ref) => const PermissionHandlerNotificationService(),
);

class DevNotificationScenarioNotifier
    extends Notifier<DevNotificationScenario> {
  @override
  DevNotificationScenario build() {
    final AppConfig config = ref.watch(appConfigProvider);
    return DevNotificationScenario.fromCode(
      config.demoNotificationScenarioCode,
    );
  }

  void selectScenario(DevNotificationScenario scenario) {
    state = scenario;
  }
}

final NotifierProvider<DevNotificationScenarioNotifier, DevNotificationScenario>
devNotificationScenarioProvider =
    NotifierProvider<DevNotificationScenarioNotifier, DevNotificationScenario>(
      DevNotificationScenarioNotifier.new,
    );

/// Revision reactiva para sincronizar campana, insignia y Novedades de Inicio.
class NoticesRevisionNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state += 1;
}

final NotifierProvider<NoticesRevisionNotifier, int> noticesRevisionProvider =
    NotifierProvider<NoticesRevisionNotifier, int>(NoticesRevisionNotifier.new);

final Provider<DevDemoNotificationsRepository?>
devDemoNotificationsRepositoryProvider =
    Provider<DevDemoNotificationsRepository?>((Ref ref) {
      final AppConfig config = ref.watch(appConfigProvider);
      if (!config.enableDevAuthSimulation) return null;

      final DevNotificationScenario scenario = ref.watch(
        devNotificationScenarioProvider,
      );
      final DateTime Function() clock = ref.watch(notificationsClockProvider);
      return DevDemoNotificationsRepository(
        initialScenario: scenario,
        nowProvider: clock,
      );
    });

/// Repositorio de avisos estrictamente aislado entre DEV Demo y Supabase.
final Provider<NotificationsRepository> notificationsRepositoryProvider =
    Provider<NotificationsRepository>((Ref ref) {
      final AppConfig config = ref.watch(appConfigProvider);
      final bool simActive =
          config.enableDevAuthSimulation &&
          ref.watch(devSimulationActiveProvider);
      if (simActive) {
        final DevDemoNotificationsRepository? demoRepo = ref.watch(
          devDemoNotificationsRepositoryProvider,
        );
        if (demoRepo != null) return demoRepo;
      }
      final sb.SupabaseClient? client = ref.watch(supabaseClientProvider);
      return SupabaseNotificationsRepository(client: client);
    });
