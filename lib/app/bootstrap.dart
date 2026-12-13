import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uts_powerzone/app/app.dart';
import 'package:uts_powerzone/core/config/app_config.dart';
import 'package:uts_powerzone/core/config/app_config_provider.dart';
import 'package:uts_powerzone/core/storage/appearance_preferences_repository.dart';

/// Arranque comun de la aplicacion para los distintos flavors (dev / prod).
Future<void> bootstrap(AppConfig config) async {
  WidgetsFlutterBinding.ensureInitialized();
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final AppearancePreferencesRepository appearanceRepo =
      SharedPreferencesAppearanceRepository(prefs);

  runApp(
    ProviderScope(
      overrides: [
        appConfigProvider.overrideWithValue(config),
        appearancePreferencesRepositoryProvider.overrideWithValue(
          appearanceRepo,
        ),
      ],
      child: const PowerZoneApp(),
    ),
  );
}
