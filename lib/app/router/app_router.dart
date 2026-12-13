import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uts_powerzone/app/router/app_routes.dart';
import 'package:uts_powerzone/app/router/unknown_route_screen.dart';
import 'package:uts_powerzone/core/config/app_config.dart';
import 'package:uts_powerzone/core/config/app_config_provider.dart';
import 'package:uts_powerzone/features/design_preview/presentation/design_preview_screen.dart';
import 'package:uts_powerzone/features/welcome/presentation/welcome_screen.dart';

/// Enrutador principal de la aplicacion con GoRouter.
final Provider<GoRouter> appRouterProvider = Provider<GoRouter>((Ref ref) {
  final AppConfig config = ref.watch(appConfigProvider);

  return GoRouter(
    initialLocation: AppRoutes.welcome,
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.welcome,
        name: 'welcome',
        builder: (BuildContext context, GoRouterState state) {
          return const WelcomeScreen();
        },
      ),
      if (config.enableDesignPreview)
        GoRoute(
          path: AppRoutes.designPreview,
          name: 'design-preview',
          builder: (BuildContext context, GoRouterState state) {
            return const DesignPreviewScreen();
          },
        ),
    ],
    errorBuilder: (BuildContext context, GoRouterState state) {
      return UnknownRouteScreen(location: state.uri.toString());
    },
  );
});
