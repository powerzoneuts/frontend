import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;
import 'package:uts_powerzone/app/app.dart';
import 'package:uts_powerzone/core/config/app_config.dart';
import 'package:uts_powerzone/core/config/app_config_provider.dart';
import 'package:uts_powerzone/core/security/secure_storage_service.dart';
import 'package:uts_powerzone/core/security/supabase_secure_storage.dart';
import 'package:uts_powerzone/core/storage/appearance_preferences_repository.dart';
import 'package:uts_powerzone/features/auth/presentation/providers/auth_providers.dart';

/// Arranque comun de la aplicacion para los flavors dev y prod.
///
/// Inicializa almacenamiento seguro para sesiones Supabase (nunca en
/// SharedPreferences) y carga preferencias visuales locales no sensibles.
Future<void> bootstrap(AppConfig config) async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final AppearancePreferencesRepository appearanceRepo =
      SharedPreferencesAppearanceRepository(prefs);
  final SecureStorageService secureStorage = FlutterSecureStorageService();

  sb.SupabaseClient? supabaseClient;
  if (config.supabase.isConfigured) {
    final sb.Supabase initialized = await sb.Supabase.initialize(
      url: config.supabase.url,
      publishableKey: config.supabase.publishableKey,
      authOptions: sb.FlutterAuthClientOptions(
        authFlowType: sb.AuthFlowType.pkce,
        localStorage: SecureSupabaseLocalStorage(
          storage: secureStorage,
          environment: config.environment,
        ),
        pkceAsyncStorage: SecureGotrueAsyncStorage(
          storage: secureStorage,
          environment: config.environment,
        ),
      ),
    );
    supabaseClient = initialized.client;
  }

  runApp(
    ProviderScope(
      overrides: [
        appConfigProvider.overrideWithValue(config),
        appearancePreferencesRepositoryProvider.overrideWithValue(
          appearanceRepo,
        ),
        secureStorageServiceProvider.overrideWithValue(secureStorage),
        supabaseClientProvider.overrideWithValue(supabaseClient),
      ],
      child: const PowerZoneApp(),
    ),
  );
}
