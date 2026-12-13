import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uts_powerzone/core/config/app_config.dart';

/// Proveedor de la configuracion activa del ambiente.
///
/// Debe sobrescribirse en el [ProviderScope] raiz desde [bootstrap].
final Provider<AppConfig> appConfigProvider = Provider<AppConfig>(
  (Ref ref) => throw UnimplementedError(
    'appConfigProvider debe inicializarse en bootstrap.',
  ),
);
