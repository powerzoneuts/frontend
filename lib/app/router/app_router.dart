import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone/app/router/app_routes.dart';
import 'package:uts_powerzone/app/router/unknown_route_screen.dart';
import 'package:uts_powerzone/core/config/app_config.dart';
import 'package:uts_powerzone/core/config/app_config_provider.dart';
import 'package:uts_powerzone/features/access/presentation/screens/access_scanner_screen.dart';
import 'package:uts_powerzone/features/access/presentation/screens/access_tab_screen.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_state.dart';
import 'package:uts_powerzone/features/auth/domain/entities/user_role.dart';
import 'package:uts_powerzone/features/auth/presentation/screens/access_help_screen.dart';
import 'package:uts_powerzone/features/auth/presentation/screens/auth_status_screen.dart';
import 'package:uts_powerzone/features/auth/presentation/screens/first_access_info_screen.dart';
import 'package:uts_powerzone/features/auth/presentation/screens/login_screen.dart';
import 'package:uts_powerzone/features/auth/presentation/viewmodels/auth_controller.dart';
import 'package:uts_powerzone/features/design_preview/presentation/design_preview_screen.dart';
import 'package:uts_powerzone/features/home/presentation/screens/home_dashboard_screen.dart';
import 'package:uts_powerzone/features/home/presentation/screens/home_shell_screen.dart';
import 'package:uts_powerzone/features/home/presentation/screens/profile_tab_screen.dart';
import 'package:uts_powerzone/features/notifications/presentation/screens/notices_tab_screen.dart';
import 'package:uts_powerzone/features/notifications/presentation/screens/notification_preferences_screen.dart';
import 'package:uts_powerzone/features/schedules/presentation/screens/schedules_tab_screen.dart';
import 'package:uts_powerzone/features/training/presentation/screens/progress_screen.dart';
import 'package:uts_powerzone/features/training/presentation/screens/routines_screen.dart';
import 'package:uts_powerzone/features/onboarding/presentation/screens/consent_screen.dart';
import 'package:uts_powerzone/features/onboarding/presentation/screens/initial_profile_screen.dart';
import 'package:uts_powerzone/features/onboarding/presentation/screens/initial_survey_screen.dart';
import 'package:uts_powerzone/features/onboarding/presentation/screens/onboarding_complete_screen.dart';

const Set<String> _knownRoutes = <String>{
  AppRoutes.designPreview,
  AppRoutes.login,
  AppRoutes.firstAccess,
  AppRoutes.authHelp,
  AppRoutes.authStatus,
  AppRoutes.loginCallback,
  AppRoutes.onboardingConsent,
  AppRoutes.onboardingProfile,
  AppRoutes.onboardingSurvey,
  AppRoutes.onboardingComplete,
  AppRoutes.accessPending,
  AppRoutes.sessionExpired,
  AppRoutes.home,
  AppRoutes.access,
  AppRoutes.accessScanner,
  AppRoutes.schedules,
  AppRoutes.notices,
  AppRoutes.profile,
  AppRoutes.notificationPreferences,
  AppRoutes.routines,
  AppRoutes.progress,
};

const Set<String> _protectedRoutes = <String>{
  AppRoutes.authStatus,
  AppRoutes.onboardingConsent,
  AppRoutes.onboardingProfile,
  AppRoutes.onboardingSurvey,
  AppRoutes.onboardingComplete,
  AppRoutes.accessPending,
  AppRoutes.sessionExpired,
  AppRoutes.home,
  AppRoutes.access,
  AppRoutes.accessScanner,
  AppRoutes.schedules,
  AppRoutes.notices,
  AppRoutes.profile,
  AppRoutes.notificationPreferences,
  AppRoutes.routines,
  AppRoutes.progress,
};

const Set<String> _authenticatedShellRoutes = <String>{
  AppRoutes.home,
  AppRoutes.access,
  AppRoutes.accessScanner,
  AppRoutes.schedules,
  AppRoutes.notices,
  AppRoutes.profile,
  AppRoutes.notificationPreferences,
  AppRoutes.routines,
  AppRoutes.progress,
  AppRoutes.onboardingComplete,
  AppRoutes.onboardingProfile,
};

/// Resuelve redirecciones seguras y libres de ciclos segun [AuthState].
String? resolveAppRedirect({
  required AuthState authState,
  required String path,
  required bool enableDesignPreview,
}) {
  if (!enableDesignPreview && path == AppRoutes.designPreview) {
    return null;
  }
  if (!_knownRoutes.contains(path)) {
    return null;
  }

  if (path == AppRoutes.loginCallback) {
    return authState.status == AuthStatus.unauthenticated ||
            authState.status == AuthStatus.configurationPending
        ? AppRoutes.login
        : AppRoutes.authStatus;
  }

  if (path == AppRoutes.designPreview || path == AppRoutes.authHelp) {
    return null;
  }

  switch (authState.status) {
    case AuthStatus.unauthenticated:
    case AuthStatus.configurationPending:
      if (_protectedRoutes.contains(path)) {
        return AppRoutes.login;
      }
      return null;

    case AuthStatus.initializing:
    case AuthStatus.openingExternalAuth:
    case AuthStatus.awaitingOAuthCallback:
    case AuthStatus.signingOut:
      if (_protectedRoutes.contains(path) && path != AppRoutes.authStatus) {
        return AppRoutes.authStatus;
      }
      return null;

    case AuthStatus.verifyingSession:
    case AuthStatus.verifyingProfile:
    case AuthStatus.verifyingRoles:
      if (path != AppRoutes.authStatus) {
        return AppRoutes.authStatus;
      }
      return null;

    case AuthStatus.noRoleAssigned:
    case AuthStatus.profileInactive:
      if (path != AppRoutes.accessPending) {
        return AppRoutes.accessPending;
      }
      return null;

    case AuthStatus.sessionExpired:
      if (path != AppRoutes.sessionExpired) {
        return AppRoutes.sessionExpired;
      }
      return null;

    case AuthStatus.recoverableError:
    case AuthStatus.authorizationError:
      if (_protectedRoutes.contains(path) && path != AppRoutes.authStatus) {
        return AppRoutes.authStatus;
      }
      return null;

    case AuthStatus.consentPending:
      if (path != AppRoutes.onboardingConsent) {
        return AppRoutes.onboardingConsent;
      }
      return null;

    case AuthStatus.onboardingPending:
      if (path == AppRoutes.onboardingSurvey) {
        return authState.activeRole == UserRole.student
            ? null
            : AppRoutes.onboardingProfile;
      }
      if (path == AppRoutes.onboardingProfile) {
        return null;
      }
      return AppRoutes.onboardingProfile;

    case AuthStatus.authorized:
      if (!authState.hasVerifiedAccess) {
        return AppRoutes.login;
      }
      if (path == AppRoutes.accessScanner &&
          authState.activeRole != UserRole.trainer &&
          authState.activeRole != UserRole.admin) {
        return AppRoutes.access;
      }
      if (_authenticatedShellRoutes.contains(path)) {
        return null;
      }
      return AppRoutes.home;
  }
}

class _AuthRouterRefreshNotifier extends ChangeNotifier {
  void refresh() => notifyListeners();
}

/// Enrutador principal de la aplicacion con GoRouter, Shell Liquid Glass
/// permanente y proteccion reactiva por [AuthState].
final Provider<GoRouter> appRouterProvider = Provider<GoRouter>((Ref ref) {
  final AppConfig config = ref.watch(appConfigProvider);
  final _AuthRouterRefreshNotifier refreshNotifier =
      _AuthRouterRefreshNotifier();

  ref.listen<AuthState>(authControllerProvider, (
    AuthState? previous,
    AuthState next,
  ) {
    refreshNotifier.refresh();
  });
  ref.onDispose(refreshNotifier.dispose);

  final GoRouter router = GoRouter(
    initialLocation: config.initialRoute,
    refreshListenable: refreshNotifier,
    redirect: (BuildContext context, GoRouterState state) {
      return resolveAppRedirect(
        authState: ref.read(authControllerProvider),
        path: state.uri.path,
        enableDesignPreview: config.enableDesignPreview,
      );
    },
    routes: <RouteBase>[
      if (config.enableDesignPreview)
        GoRoute(
          path: AppRoutes.designPreview,
          builder: (BuildContext context, GoRouterState state) =>
              const DesignPreviewScreen(),
        ),
      GoRoute(
        path: AppRoutes.login,
        builder: (BuildContext context, GoRouterState state) =>
            const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.firstAccess,
        builder: (BuildContext context, GoRouterState state) =>
            const FirstAccessInfoScreen(),
      ),
      GoRoute(
        path: AppRoutes.authHelp,
        builder: (BuildContext context, GoRouterState state) =>
            const AccessHelpScreen(),
      ),
      GoRoute(
        path: AppRoutes.authStatus,
        builder: (BuildContext context, GoRouterState state) =>
            const AuthStatusScreen(),
      ),
      GoRoute(
        path: AppRoutes.accessPending,
        builder: (BuildContext context, GoRouterState state) =>
            const AuthStatusScreen(),
      ),
      GoRoute(
        path: AppRoutes.sessionExpired,
        builder: (BuildContext context, GoRouterState state) =>
            const AuthStatusScreen(),
      ),
      GoRoute(
        path: AppRoutes.loginCallback,
        builder: (BuildContext context, GoRouterState state) =>
            const AuthStatusScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboardingConsent,
        builder: (BuildContext context, GoRouterState state) =>
            const ConsentScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboardingProfile,
        builder: (BuildContext context, GoRouterState state) =>
            const InitialProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboardingSurvey,
        builder: (BuildContext context, GoRouterState state) =>
            const InitialSurveyScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboardingComplete,
        builder: (BuildContext context, GoRouterState state) =>
            const OnboardingCompleteScreen(),
      ),
      GoRoute(
        path: AppRoutes.accessScanner,
        builder: (BuildContext context, GoRouterState state) =>
            const AccessScannerScreen(),
      ),
      GoRoute(
        path: AppRoutes.routines,
        builder: (BuildContext context, GoRouterState state) =>
            const RoutinesScreen(),
      ),
      GoRoute(
        path: AppRoutes.progress,
        builder: (BuildContext context, GoRouterState state) =>
            const ProgressScreen(),
      ),
      GoRoute(
        path: AppRoutes.notificationPreferences,
        builder: (BuildContext context, GoRouterState state) =>
            const NotificationPreferencesScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder:
            (
              BuildContext context,
              GoRouterState state,
              StatefulNavigationShell navigationShell,
            ) {
              return HomeShellScreen(navigationShell: navigationShell);
            },
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.home,
                builder: (BuildContext context, GoRouterState state) =>
                    const HomeDashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.access,
                builder: (BuildContext context, GoRouterState state) =>
                    const AccessTabScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.schedules,
                builder: (BuildContext context, GoRouterState state) =>
                    const SchedulesTabScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.notices,
                builder: (BuildContext context, GoRouterState state) =>
                    const NoticesTabScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.profile,
                builder: (BuildContext context, GoRouterState state) =>
                    const ProfileTabScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
    errorBuilder: (BuildContext context, GoRouterState state) =>
        UnknownRouteScreen(location: state.uri.toString()),
  );

  ref.onDispose(router.dispose);
  return router;
});
