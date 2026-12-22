import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone_dashboard/app/providers/dash_providers.dart';
import 'package:uts_powerzone_dashboard/app/router/dash_routes.dart';
import 'package:uts_powerzone_dashboard/app/theme/dash_colors.dart';
import 'package:uts_powerzone_dashboard/app/theme/dash_theme.dart';
import 'package:uts_powerzone_dashboard/core/models/dash_domain_models.dart';
import 'package:uts_powerzone_dashboard/features/auth/domain/dash_auth_models.dart';
import 'package:uts_powerzone_dashboard/shared/widgets/dash_primitives.dart';

class _NavItem {
  const _NavItem(this.route, this.label, this.icon, {this.adminOnly = false});
  final String route;
  final String label;
  final IconData icon;
  final bool adminOnly;
}

const List<_NavItem> _navItems = <_NavItem>[
  _NavItem(DashRoutes.home, 'Inicio', Icons.dashboard_outlined),
  _NavItem(DashRoutes.attendance, 'Aforo y asistencias', Icons.groups_outlined),
  _NavItem(DashRoutes.schedules, 'Horarios y franjas', Icons.schedule_rounded),
  _NavItem(DashRoutes.bookings, 'Reservas', Icons.event_available_outlined),
  _NavItem(
    DashRoutes.users,
    'Usuarios y roles',
    Icons.manage_accounts_outlined,
    adminOnly: true,
  ),
  _NavItem(DashRoutes.students, 'Estudiantes', Icons.school_outlined),
  _NavItem(DashRoutes.exercises, 'Ejercicios', Icons.fitness_center_rounded),
  _NavItem(DashRoutes.routines, 'Rutinas', Icons.assignment_outlined),
  _NavItem(DashRoutes.progress, 'Progreso', Icons.show_chart_rounded),
  _NavItem(DashRoutes.notices, 'Comunicados', Icons.campaign_outlined),
  _NavItem(DashRoutes.reports, 'Reportes', Icons.bar_chart_rounded),
  _NavItem(DashRoutes.settings, 'Configuración', Icons.settings_outlined),
];

class DashShell extends ConsumerWidget {
  const DashShell({
    required this.location,
    required this.title,
    required this.child,
    super.key,
  });

  final String location;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DashAuthState auth = ref.watch(dashAuthControllerProvider);
    final DashDataState data = ref.watch(dashSnapshotControllerProvider);
    final ThemeMode themeMode = ref.watch(themeModeProvider);
    final DashColorTheme c = context.dashColors;
    final bool isWide =
        MediaQuery.sizeOf(context).width >= DashSpacing.compactBreakpoint;

    final List<_NavItem> visibleItems = _navItems
        .where((_NavItem item) => !item.adminOnly || auth.isAdmin)
        .toList();

    final Widget sidebar = _SidebarContent(
      location: location,
      items: visibleItems,
      auth: auth,
      onNavigate: (String route) {
        if (!isWide) Navigator.of(context).pop();
        context.go(route);
      },
      onSignOut: () => ref.read(dashAuthControllerProvider.notifier).signOut(),
    );

    final (
      String connLabel,
      DashBadgeTone connTone,
    ) = switch (data.snapshot?.connectionStatus) {
      ConnectionStatus.demoLocal => ('Demostración local', DashBadgeTone.info),
      ConnectionStatus.connected => ('Conectado', DashBadgeTone.success),
      ConnectionStatus.reconnecting => (
        'Reconectando...',
        DashBadgeTone.warning,
      ),
      ConnectionStatus.offline => ('Sin conexión', DashBadgeTone.error),
      _ => ('Pendiente backend', DashBadgeTone.warning),
    };

    return Scaffold(
      drawer: isWide ? null : Drawer(child: sidebar),
      body: Row(
        children: <Widget>[
          if (isWide)
            SizedBox(
              width: DashSpacing.sidebarWidth,
              child: Material(
                color: c.sidebarBg,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border(right: BorderSide(color: c.border)),
                  ),
                  child: sidebar,
                ),
              ),
            ),
          Expanded(
            child: Column(
              children: <Widget>[
                Container(
                  height: 64,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    color: c.surface,
                    border: Border(bottom: BorderSide(color: c.border)),
                  ),
                  child: Row(
                    children: <Widget>[
                      if (!isWide) ...<Widget>[
                        Builder(
                          builder: (BuildContext btnCtx) => IconButton(
                            tooltip: 'Abrir menú',
                            onPressed: () => Scaffold.of(btnCtx).openDrawer(),
                            icon: const Icon(Icons.menu_rounded),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Expanded(
                        child: Text(
                          title,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      if (isWide) ...<Widget>[
                        DashBadge(label: connLabel, tone: connTone),
                        const SizedBox(width: 12),
                      ],
                      IconButton(
                        tooltip: 'Actualizar datos',
                        onPressed: data.isLoading
                            ? null
                            : () => ref
                                  .read(dashSnapshotControllerProvider.notifier)
                                  .refresh(),
                        icon: const Icon(Icons.refresh_rounded),
                      ),
                      IconButton(
                        tooltip: themeMode == ThemeMode.dark
                            ? 'Cambiar a modo claro'
                            : 'Cambiar a modo oscuro',
                        onPressed: () =>
                            ref.read(themeModeProvider.notifier).toggle(),
                        icon: Icon(
                          themeMode == ThemeMode.dark
                              ? Icons.light_mode_outlined
                              : Icons.dark_mode_outlined,
                        ),
                      ),
                    ],
                  ),
                ),
                if (data.feedbackMessage != null)
                  _FeedbackStrip(
                    message: data.feedbackMessage!,
                    isError: false,
                    onDismiss: () => ref
                        .read(dashSnapshotControllerProvider.notifier)
                        .clearMessages(),
                  ),
                if (data.errorMessage != null && data.snapshot != null)
                  _FeedbackStrip(
                    message: data.errorMessage!,
                    isError: true,
                    onDismiss: () => ref
                        .read(dashSnapshotControllerProvider.notifier)
                        .clearMessages(),
                  ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1240),
                        child: child,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SidebarContent extends StatelessWidget {
  const _SidebarContent({
    required this.location,
    required this.items,
    required this.auth,
    required this.onNavigate,
    required this.onSignOut,
  });

  final String location;
  final List<_NavItem> items;
  final DashAuthState auth;
  final ValueChanged<String> onNavigate;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final DashColorTheme c = context.dashColors;
    return SafeArea(
      child: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
            child: Row(
              children: <Widget>[
                Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: DashPalette.forest,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    'UTS',
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'POWER ZONE',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ClipRect(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                children: items.map((_NavItem item) {
                  final bool selected = location == item.route;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: ListTile(
                      dense: true,
                      selected: selected,
                      selectedTileColor: c.brandPrimary.withValues(alpha: 0.14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      leading: Icon(
                        item.icon,
                        size: 20,
                        color: selected ? c.brandPrimary : c.textSecondary,
                      ),
                      title: Text(
                        item.label,
                        style: TextStyle(
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: selected ? c.textPrimary : c.textSecondary,
                        ),
                      ),
                      onTap: () => onNavigate(item.route),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          Divider(height: 1, color: c.border),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (auth.user != null) ...<Widget>[
                  Text(
                    auth.user!.fullName,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    auth.user!.role.displayLabel,
                    style: TextStyle(fontSize: 12, color: c.textSecondary),
                  ),
                  const SizedBox(height: 10),
                ],
                OutlinedButton.icon(
                  onPressed: onSignOut,
                  icon: const Icon(Icons.logout_rounded, size: 18),
                  label: const Text('Cerrar sesión'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FeedbackStrip extends StatelessWidget {
  const _FeedbackStrip({
    required this.message,
    required this.isError,
    required this.onDismiss,
  });

  final String message;
  final bool isError;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final DashColorTheme c = context.dashColors;
    final Color bg = isError ? c.errorContainer : c.successContainer;
    final Color fg = isError ? c.onErrorContainer : c.onSuccessContainer;
    return Container(
      width: double.infinity,
      color: bg,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: <Widget>[
          Icon(
            isError ? Icons.error_outline_rounded : Icons.check_circle_outline,
            color: fg,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(message, style: TextStyle(color: fg, fontSize: 13)),
          ),
          IconButton(
            tooltip: 'Cerrar aviso',
            onPressed: onDismiss,
            icon: Icon(Icons.close_rounded, color: fg, size: 18),
          ),
        ],
      ),
    );
  }
}
