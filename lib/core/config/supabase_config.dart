import 'package:flutter/foundation.dart';
import 'package:uts_powerzone/core/config/app_environment.dart';

/// Configuracion segura de Supabase suministrada por ambiente (`--dart-define`).
///
/// Nunca incluye `service_role`, secretos de Microsoft Entra ID ni credenciales
/// de base de datos. Si faltan parametros, [isConfigured] es `false` y el
/// sistema expone el estado de integracion pendiente.
@immutable
class SupabaseConfig {
  const SupabaseConfig({
    required this.url,
    required this.publishableKey,
    required this.authRedirectUri,
  });

  factory SupabaseConfig.fromEnvironment(AppEnvironment environment) {
    const String envUrl = String.fromEnvironment('SUPABASE_URL');
    const String envKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
    const String envRedirect = String.fromEnvironment('AUTH_REDIRECT_URI');

    final String defaultRedirect = switch (environment) {
      AppEnvironment.dev => 'co.edu.uts.powerzone.app.dev://login-callback',
      AppEnvironment.prod => 'co.edu.uts.powerzone.app://login-callback',
    };

    return SupabaseConfig(
      url: envUrl.trim(),
      publishableKey: envKey.trim(),
      authRedirectUri: envRedirect.trim().isEmpty
          ? defaultRedirect
          : envRedirect.trim(),
    );
  }

  final String url;
  final String publishableKey;
  final String authRedirectUri;

  bool get isConfigured {
    if (url.isEmpty || publishableKey.isEmpty) return false;
    final Uri? parsed = Uri.tryParse(url);
    return parsed != null && parsed.scheme == 'https' && parsed.host.isNotEmpty;
  }

  @override
  String toString() =>
      'SupabaseConfig(configured: $isConfigured, redirect: $authRedirectUri)';
}
