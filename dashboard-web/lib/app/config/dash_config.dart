import 'package:flutter/foundation.dart';

enum DashEnvironment { dev, prod }

const bool _envDemoMode = bool.fromEnvironment('PZ_DEMO_MODE');
const String _envDemoRole = String.fromEnvironment('PZ_DEMO_ROLE');

/// Configuración centralizada del dashboard web (`DEV` / `DEV Demo` / `PROD`).
///
/// En `PROD` toda simulación y selector de rol de prueba permanece bloqueado
/// independientemente de flags externos, query strings o almacenamiento local.
@immutable
class DashConfig {
  const DashConfig({
    required this.environment,
    required this.demoMode,
    required this.demoRoleCode,
    required this.enableDevSimulation,
    required this.supabaseUrl,
    required this.supabaseAnonKey,
  });

  factory DashConfig.dev({bool? demoMode, String? demoRoleCode}) {
    final bool resolvedDemo = demoMode ?? _envDemoMode;
    const String publishable = String.fromEnvironment(
      'SUPABASE_PUBLISHABLE_KEY',
    );
    const String legacyAnon = String.fromEnvironment('SUPABASE_ANON_KEY');
    return DashConfig(
      environment: DashEnvironment.dev,
      demoMode: resolvedDemo,
      demoRoleCode: (demoRoleCode ?? _envDemoRole).trim().toLowerCase(),
      enableDevSimulation: true,
      supabaseUrl: const String.fromEnvironment('SUPABASE_URL'),
      supabaseAnonKey: publishable.isNotEmpty ? publishable : legacyAnon,
    );
  }

  factory DashConfig.devDemo({String demoRoleCode = 'admin'}) =>
      DashConfig.dev(demoMode: true, demoRoleCode: demoRoleCode);

  factory DashConfig.prod() {
    const String publishable = String.fromEnvironment(
      'SUPABASE_PUBLISHABLE_KEY',
    );
    const String legacyAnon = String.fromEnvironment('SUPABASE_ANON_KEY');
    return const DashConfig(
      environment: DashEnvironment.prod,
      demoMode: false,
      demoRoleCode: '',
      enableDevSimulation: false,
      supabaseUrl: String.fromEnvironment('SUPABASE_URL'),
      supabaseAnonKey: publishable != '' ? publishable : legacyAnon,
    );
  }

  final DashEnvironment environment;
  final bool demoMode;
  final String demoRoleCode;
  final bool enableDevSimulation;
  final String supabaseUrl;
  final String supabaseAnonKey;

  bool get isSupabaseConfigured =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
}
