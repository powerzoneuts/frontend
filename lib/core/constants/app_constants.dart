import 'dart:ui';

/// Constantes globales no sensibles de la aplicacion UTS POWER ZONE.
abstract final class AppConstants {
  static const String appVisibleName = 'UTS POWER ZONE';
  static const String packageName = 'uts_powerzone';
  static const String proposalCode = '65-2026-255';
  static const String hatchableProjectId = 'proj_i9Rh6GBBA83J';
  static const int hatchableReferenceVersion = 15;

  static const Locale defaultLocale = Locale('es', 'CO');
  static const List<Locale> supportedLocales = <Locale>[
    Locale('es', 'CO'),
    Locale('es'),
  ];

  /// Zona horaria funcional prevista para el proyecto en Colombia.
  /// En Fase 00 se conserva unicamente como metadato informativo.
  static const String functionalTimeZone = 'America/Bogota';
}
