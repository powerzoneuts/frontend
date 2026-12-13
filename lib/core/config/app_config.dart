import 'package:flutter/foundation.dart';
import 'package:uts_powerzone/core/config/app_environment.dart';
import 'package:uts_powerzone/core/constants/app_constants.dart';

/// Configuracion centralizada por ambiente (dev / prod).
///
/// En Fase 00 no almacena credenciales, secretos ni endpoints productivos.
@immutable
class AppConfig {
  const AppConfig({
    required this.environment,
    required this.appTitle,
    required this.provisionalApplicationId,
    required this.showDevBanner,
    required this.enableDesignPreview,
    required this.localeCode,
    required this.functionalTimeZone,
  });

  factory AppConfig.dev() => const AppConfig(
    environment: AppEnvironment.dev,
    appTitle: '${AppConstants.appVisibleName} (DEV)',
    provisionalApplicationId: 'co.edu.uts.powerzone.app.dev',
    showDevBanner: true,
    enableDesignPreview: true,
    localeCode: 'es_CO',
    functionalTimeZone: AppConstants.functionalTimeZone,
  );

  /// Configuracion base de produccion para Fase 01.
  ///
  /// El catalogo interno de diseno queda deshabilitado por defecto en PROD.
  /// El identificador provisional no implica aprobacion institucional
  /// definitiva ni autorizacion de publicacion en tiendas.
  factory AppConfig.prod() => const AppConfig(
    environment: AppEnvironment.prod,
    appTitle: AppConstants.appVisibleName,
    provisionalApplicationId: 'co.edu.uts.powerzone.app',
    showDevBanner: false,
    enableDesignPreview: false,
    localeCode: 'es_CO',
    functionalTimeZone: AppConstants.functionalTimeZone,
  );

  final AppEnvironment environment;
  final String appTitle;
  final String provisionalApplicationId;
  final bool showDevBanner;
  final bool enableDesignPreview;
  final String localeCode;
  final String functionalTimeZone;
}
