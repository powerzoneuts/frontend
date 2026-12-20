import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone/core/config/app_config.dart';
import 'package:uts_powerzone/core/config/app_config_provider.dart';
import 'package:uts_powerzone/features/home/domain/entities/student_dashboard_summary.dart';
import 'package:uts_powerzone/features/home/presentation/viewmodels/home_dashboard_controller.dart';
import 'package:uts_powerzone/l10n/app_localizations.dart';
import 'package:uts_powerzone/shared/widgets/design_system.dart';

/// Shell permanente con la barra inferior flotante Liquid Glass (5 destinos):
/// Inicio, Acceso, Horarios, Avisos y Perfil.
class HomeShellScreen extends ConsumerWidget {
  const HomeShellScreen({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppConfig config = ref.watch(appConfigProvider);
    final PzColorTheme colors = context.pzColors;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<StudentDashboardSummary> summaryAsync = ref.watch(
      homeDashboardSummaryProvider,
    );
    final int noticesBadge = summaryAsync.asData?.value.unreadNoticesCount ?? 0;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: isDark
            ? Brightness.light
            : Brightness.dark,
        systemNavigationBarContrastEnforced: false,
      ),
      child: Scaffold(
        backgroundColor: colors.background,
        extendBody: true,
        bottomNavigationBar: PzFloatingBottomNav(
          destinations: PzFloatingBottomNav.studentDestinations(
            noticesBadge: noticesBadge,
          ),
          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: (int index) {
            navigationShell.goBranch(
              index,
              initialLocation: index == navigationShell.currentIndex,
            );
          },
        ),
        body: SafeArea(
          bottom: false,
          child: Column(
            children: <Widget>[
              if (config.demoMode && config.enableDevAuthSimulation)
                _DemoIndicatorStrip(label: l10n.demoModeBanner),
              Expanded(child: navigationShell),
            ],
          ),
        ),
      ),
    );
  }
}

class _DemoIndicatorStrip extends StatelessWidget {
  const _DemoIndicatorStrip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;
    return Semantics(
      label: label,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screenHorizontal,
          vertical: AppSpacing.s8,
        ),
        decoration: BoxDecoration(
          color: colors.infoContainer,
          border: Border(bottom: BorderSide(color: colors.border)),
        ),
        child: Row(
          children: <Widget>[
            Icon(
              Icons.visibility_outlined,
              size: 16,
              color: colors.onInfoContainer,
            ),
            const SizedBox(width: AppSpacing.s8),
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colors.onInfoContainer,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
