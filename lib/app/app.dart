import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uts_powerzone/app/router/app_router.dart';
import 'package:uts_powerzone/core/config/app_config.dart';
import 'package:uts_powerzone/core/config/app_config_provider.dart';
import 'package:uts_powerzone/core/constants/app_constants.dart';
import 'package:uts_powerzone/core/theme/app_theme.dart';
import 'package:uts_powerzone/core/theme/theme_mode_provider.dart';
import 'package:uts_powerzone/l10n/app_localizations.dart';

/// Widget raiz de UTS POWER ZONE.
class PowerZoneApp extends ConsumerWidget {
  const PowerZoneApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppConfig config = ref.watch(appConfigProvider);
    final ThemeMode themeMode = ref.watch(themeModeProvider);
    final GoRouter router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: config.appTitle,
      debugShowCheckedModeBanner: config.environment.isDev,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      locale: AppConstants.defaultLocale,
      supportedLocales: AppConstants.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: router,
    );
  }
}
