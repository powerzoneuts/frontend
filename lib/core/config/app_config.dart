import 'package:flutter/foundation.dart';
import 'package:uts_powerzone/app/router/app_routes.dart';
import 'package:uts_powerzone/core/config/app_environment.dart';
import 'package:uts_powerzone/core/config/supabase_config.dart';
import 'package:uts_powerzone/core/constants/app_constants.dart';

const bool _envDemoMode = bool.fromEnvironment('PZ_DEMO_MODE');
const bool _envDesignCatalog = bool.fromEnvironment('PZ_DESIGN_CATALOG');
const String _envDemoScenario = String.fromEnvironment('PZ_DEMO_SCENARIO');
const String _envDemoAccessScenario = String.fromEnvironment(
  'PZ_DEMO_ACCESS_SCENARIO',
);
const String _envDemoScheduleScenario = String.fromEnvironment(
  'PZ_DEMO_SCHEDULE_SCENARIO',
);
const String _envDemoRoutineScenario = String.fromEnvironment(
  'PZ_DEMO_ROUTINE_SCENARIO',
);
const String _envDemoProgressScenario = String.fromEnvironment(
  'PZ_DEMO_PROGRESS_SCENARIO',
);
const String _envDemoNotificationScenario = String.fromEnvironment(
  'PZ_DEMO_NOTIFICATION_SCENARIO',
);

/// Configuracion centralizada por ambiente (`dev` / `prod`).
///
/// Separa estrictamente la aplicacion orientada al usuario final de las
/// herramientas internas de desarrollo (modo demostracion y catalogo visual).
/// En `PROD` toda simulacion y herramienta interna queda bloqueada sin importar
/// parametros externos (`dart-define`).
@immutable
class AppConfig {
  const AppConfig({
    required this.environment,
    required this.appTitle,
    required this.provisionalApplicationId,
    required this.showDevBanner,
    required this.enableDesignPreview,
    required this.enableDevAuthSimulation,
    required this.demoMode,
    required this.demoScenarioCode,
    this.demoAccessScenarioCode = '',
    this.demoScheduleScenarioCode = '',
    this.demoRoutineScenarioCode = '',
    this.demoProgressScenarioCode = '',
    this.demoNotificationScenarioCode = '',
    required this.initialRoute,
    required this.localeCode,
    required this.functionalTimeZone,
    required this.supabase,
  });

  factory AppConfig.dev({
    SupabaseConfig? supabase,
    bool? demoMode,
    bool? openDesignCatalog,
    String? demoScenarioCode,
    String? demoAccessScenarioCode,
    String? demoScheduleScenarioCode,
    String? demoRoutineScenarioCode,
    String? demoProgressScenarioCode,
    String? demoNotificationScenarioCode,
  }) {
    final bool resolvedDemo = demoMode ?? _envDemoMode;
    final bool resolvedCatalog = openDesignCatalog ?? _envDesignCatalog;

    return AppConfig(
      environment: AppEnvironment.dev,
      appTitle: resolvedDemo
          ? '${AppConstants.appVisibleName} (Demo)'
          : AppConstants.appVisibleName,
      provisionalApplicationId: 'co.edu.uts.powerzone.app.dev',
      showDevBanner: false,
      enableDesignPreview: true,
      enableDevAuthSimulation: true,
      demoMode: resolvedDemo,
      demoScenarioCode: demoScenarioCode ?? _envDemoScenario,
      demoAccessScenarioCode: demoAccessScenarioCode ?? _envDemoAccessScenario,
      demoScheduleScenarioCode:
          demoScheduleScenarioCode ?? _envDemoScheduleScenario,
      demoRoutineScenarioCode:
          demoRoutineScenarioCode ?? _envDemoRoutineScenario,
      demoProgressScenarioCode:
          demoProgressScenarioCode ?? _envDemoProgressScenario,
      demoNotificationScenarioCode:
          demoNotificationScenarioCode ?? _envDemoNotificationScenario,
      initialRoute: resolvedCatalog ? AppRoutes.designPreview : AppRoutes.login,
      localeCode: 'es_CO',
      functionalTimeZone: AppConstants.functionalTimeZone,
      supabase: supabase ?? SupabaseConfig.fromEnvironment(AppEnvironment.dev),
    );
  }

  /// Punto de entrada DEV con sesion demostrativa de estudiante ficticio.
  factory AppConfig.devDemo({
    SupabaseConfig? supabase,
    String demoScenarioCode = 'new_student',
    String demoAccessScenarioCode = 'ready',
    String demoScheduleScenarioCode = 'standard',
    String demoRoutineScenarioCode = 'assigned',
    String demoProgressScenarioCode = 'multiple',
    String demoNotificationScenarioCode = 'standard',
  }) => AppConfig.dev(
    supabase: supabase,
    demoMode: true,
    openDesignCatalog: false,
    demoScenarioCode: demoScenarioCode,
    demoAccessScenarioCode: demoAccessScenarioCode,
    demoScheduleScenarioCode: demoScheduleScenarioCode,
    demoRoutineScenarioCode: demoRoutineScenarioCode,
    demoProgressScenarioCode: demoProgressScenarioCode,
    demoNotificationScenarioCode: demoNotificationScenarioCode,
  );

  /// Punto de entrada DEV aislado para el catalogo interno del Design System.
  factory AppConfig.devDesignCatalog({SupabaseConfig? supabase}) =>
      AppConfig.dev(
        supabase: supabase,
        demoMode: false,
        openDesignCatalog: true,
      );

  /// Configuracion de produccion: rechaza cualquier intento de habilitar
  /// simulaciones o herramientas internas de diseno, incluso por `dart-define`.
  factory AppConfig.prod({SupabaseConfig? supabase}) => AppConfig(
    environment: AppEnvironment.prod,
    appTitle: AppConstants.appVisibleName,
    provisionalApplicationId: 'co.edu.uts.powerzone.app',
    showDevBanner: false,
    enableDesignPreview: false,
    enableDevAuthSimulation: false,
    demoMode: false,
    demoScenarioCode: '',
    demoAccessScenarioCode: '',
    demoScheduleScenarioCode: '',
    demoRoutineScenarioCode: '',
    demoProgressScenarioCode: '',
    demoNotificationScenarioCode: '',
    initialRoute: AppRoutes.login,
    localeCode: 'es_CO',
    functionalTimeZone: AppConstants.functionalTimeZone,
    supabase: supabase ?? SupabaseConfig.fromEnvironment(AppEnvironment.prod),
  );

  final AppEnvironment environment;
  final String appTitle;
  final String provisionalApplicationId;
  final bool showDevBanner;
  final bool enableDesignPreview;
  final bool enableDevAuthSimulation;
  final bool demoMode;
  final String demoScenarioCode;
  final String demoAccessScenarioCode;
  final String demoScheduleScenarioCode;
  final String demoRoutineScenarioCode;
  final String demoProgressScenarioCode;
  final String demoNotificationScenarioCode;
  final String initialRoute;
  final String localeCode;
  final String functionalTimeZone;
  final SupabaseConfig supabase;
}
