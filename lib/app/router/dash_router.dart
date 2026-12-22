import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone_dashboard/app/providers/dash_providers.dart';
import 'package:uts_powerzone_dashboard/app/router/dash_routes.dart';
import 'package:uts_powerzone_dashboard/app/shell/dash_shell.dart';
import 'package:uts_powerzone_dashboard/features/auth/domain/dash_auth_models.dart';
import 'package:uts_powerzone_dashboard/features/auth/presentation/dash_forbidden_screen.dart';
import 'package:uts_powerzone_dashboard/features/auth/presentation/dash_login_screen.dart';
import 'package:uts_powerzone_dashboard/features/management/presentation/dash_pages_management.dart';
import 'package:uts_powerzone_dashboard/features/overview/presentation/dash_pages_operations.dart';

/// Resuelve redirecciones seguras y fail-closed para el dashboard web.
String? resolveDashRedirect({
  required DashAuthState authState,
  required String path,
}) {
  if (authState.status == DashAuthStatus.forbidden) {
    return path == DashRoutes.forbidden ? null : DashRoutes.forbidden;
  }
  if (!authState.hasDashboardAccess) {
    return path == DashRoutes.login ? null : DashRoutes.login;
  }
  if (path == DashRoutes.login || path == DashRoutes.forbidden || path == '/') {
    return DashRoutes.home;
  }
  if (path == DashRoutes.users && !authState.isAdmin) {
    return DashRoutes.forbidden;
  }
  return null;
}

class _DashRefreshNotifier extends ChangeNotifier {
  void refresh() => notifyListeners();
}

final Provider<GoRouter> dashRouterProvider = Provider<GoRouter>((Ref ref) {
  final _DashRefreshNotifier notifier = _DashRefreshNotifier();
  ref.listen<DashAuthState>(
    dashAuthControllerProvider,
    (DashAuthState? _, DashAuthState _) => notifier.refresh(),
  );
  ref.onDispose(notifier.dispose);

  final GoRouter router = GoRouter(
    initialLocation: DashRoutes.login,
    refreshListenable: notifier,
    redirect: (BuildContext context, GoRouterState state) =>
        resolveDashRedirect(
          authState: ref.read(dashAuthControllerProvider),
          path: state.uri.path,
        ),
    routes: <RouteBase>[
      GoRoute(
        path: DashRoutes.login,
        builder: (BuildContext _, GoRouterState _) => const DashLoginScreen(),
      ),
      GoRoute(
        path: DashRoutes.forbidden,
        builder: (BuildContext _, GoRouterState _) =>
            const DashForbiddenScreen(),
      ),
      GoRoute(
        path: DashRoutes.home,
        builder: (BuildContext _, GoRouterState _) => const DashShell(
          location: DashRoutes.home,
          title: 'Inicio operativo',
          child: OverviewPage(),
        ),
      ),
      GoRoute(
        path: DashRoutes.attendance,
        builder: (BuildContext _, GoRouterState _) => const DashShell(
          location: DashRoutes.attendance,
          title: 'Aforo y asistencias',
          child: AttendancePage(),
        ),
      ),
      GoRoute(
        path: DashRoutes.schedules,
        builder: (BuildContext _, GoRouterState _) => const DashShell(
          location: DashRoutes.schedules,
          title: 'Horarios y franjas',
          child: SchedulesPage(),
        ),
      ),
      GoRoute(
        path: DashRoutes.bookings,
        builder: (BuildContext _, GoRouterState _) => const DashShell(
          location: DashRoutes.bookings,
          title: 'Reservas',
          child: BookingsPage(),
        ),
      ),
      GoRoute(
        path: DashRoutes.users,
        builder: (BuildContext _, GoRouterState _) => const DashShell(
          location: DashRoutes.users,
          title: 'Usuarios y roles',
          child: UsersPage(),
        ),
      ),
      GoRoute(
        path: DashRoutes.students,
        builder: (BuildContext _, GoRouterState _) => const DashShell(
          location: DashRoutes.students,
          title: 'Estudiantes',
          child: StudentsPage(),
        ),
      ),
      GoRoute(
        path: DashRoutes.exercises,
        builder: (BuildContext _, GoRouterState _) => const DashShell(
          location: DashRoutes.exercises,
          title: 'Catálogo de ejercicios',
          child: ExercisesPage(),
        ),
      ),
      GoRoute(
        path: DashRoutes.routines,
        builder: (BuildContext _, GoRouterState _) => const DashShell(
          location: DashRoutes.routines,
          title: 'Rutinas',
          child: RoutinesPage(),
        ),
      ),
      GoRoute(
        path: DashRoutes.progress,
        builder: (BuildContext _, GoRouterState _) => const DashShell(
          location: DashRoutes.progress,
          title: 'Progreso físico',
          child: ProgressPage(),
        ),
      ),
      GoRoute(
        path: DashRoutes.notices,
        builder: (BuildContext _, GoRouterState _) => const DashShell(
          location: DashRoutes.notices,
          title: 'Comunicados',
          child: NoticesPage(),
        ),
      ),
      GoRoute(
        path: DashRoutes.reports,
        builder: (BuildContext _, GoRouterState _) => const DashShell(
          location: DashRoutes.reports,
          title: 'Reportes',
          child: ReportsPage(),
        ),
      ),
      GoRoute(
        path: DashRoutes.settings,
        builder: (BuildContext _, GoRouterState _) => const DashShell(
          location: DashRoutes.settings,
          title: 'Configuración',
          child: SettingsPage(),
        ),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
