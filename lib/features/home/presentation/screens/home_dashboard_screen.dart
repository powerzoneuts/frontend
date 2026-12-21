import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone/app/router/app_routes.dart';
import 'package:uts_powerzone/core/constants/app_assets.dart';
import 'package:uts_powerzone/core/theme/theme_mode_provider.dart';
import 'package:uts_powerzone/features/access/domain/entities/access_models.dart';
import 'package:uts_powerzone/features/access/presentation/viewmodels/access_controller.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_state.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_user.dart';
import 'package:uts_powerzone/features/auth/domain/entities/user_role.dart';
import 'package:uts_powerzone/features/auth/presentation/viewmodels/auth_controller.dart';
import 'package:uts_powerzone/features/home/domain/entities/student_dashboard_summary.dart';
import 'package:uts_powerzone/features/home/presentation/viewmodels/home_dashboard_controller.dart';
import 'package:uts_powerzone/l10n/app_localizations.dart';
import 'package:uts_powerzone/shared/widgets/design_system.dart';

/// Dashboard principal definitivo del estudiante (`S01`) con jerarquia deportiva
/// y superficies Fresh Apple Liquid Glass basadas en Hatchable.
class HomeDashboardScreen extends ConsumerWidget {
  const HomeDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AuthState authState = ref.watch(authControllerProvider);
    final AuthUser? user = authState.user;
    final AsyncValue<StudentDashboardSummary> summaryAsync = ref.watch(
      homeDashboardSummaryProvider,
    );
    final AccessUiState accessState = ref.watch(accessControllerProvider);
    final PzColorTheme colors = context.pzColors;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final bool reduceTransparency = ref.watch(reduceTransparencyProvider);

    final String firstName =
        (user?.firstName != null && user!.firstName!.trim().isNotEmpty)
        ? user.firstName!.trim()
        : (user?.fullName.split(' ').first ?? 'Estudiante');

    return summaryAsync.when(
      loading: () => const SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontal,
          AppSpacing.s16,
          AppSpacing.screenHorizontal,
          120,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            PzSkeletonCard(),
            SizedBox(height: AppSpacing.s16),
            PzSkeletonCard(),
          ],
        ),
      ),
      error: (Object err, StackTrace st) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontal,
          AppSpacing.s16,
          AppSpacing.screenHorizontal,
          120,
        ),
        child: PzStatusView(
          kind: PzStatusKind.error,
          title: 'No pudimos cargar tu inicio',
          message: 'Intenta actualizar nuevamente tu información.',
          primaryActionLabel: l10n.componentRetryAction,
          onPrimaryAction: () => ref.invalidate(homeDashboardSummaryProvider),
        ),
      ),
      data: (StudentDashboardSummary summary) {
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenHorizontal,
            AppSpacing.s16,
            AppSpacing.screenHorizontal,
            124,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  Expanded(
                    child: PzBrandMark(subtitle: summary.gymStatusLabel),
                  ),
                  const SizedBox(width: AppSpacing.s8),
                  PzIconButton(
                    icon: isDark
                        ? Icons.light_mode_rounded
                        : Icons.dark_mode_rounded,
                    tooltip: isDark
                        ? l10n.homeThemeToggleLight
                        : l10n.homeThemeToggleDark,
                    onPressed: () {
                      ref
                          .read(themeModeProvider.notifier)
                          .setThemeMode(
                            isDark ? ThemeMode.light : ThemeMode.dark,
                          );
                    },
                  ),
                  const SizedBox(width: AppSpacing.s8),
                  _NotificationBellButton(
                    unreadCount: summary.unreadNoticesCount,
                    onPressed: () => context.go(AppRoutes.notices),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s20),
              Wrap(
                spacing: AppSpacing.s12,
                runSpacing: AppSpacing.s8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  PzText(
                    '${l10n.homeGreetingPrefix}, $firstName',
                    variant: PzTextVariant.display,
                  ),
                  if (authState.activeRole != null)
                    PzBadge(
                      label: authState.activeRole!.displayLabel,
                      tone: PzBadgeTone.primary,
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.s16),
              _buildQuickAccessHero(
                context: context,
                l10n: l10n,
                role: authState.activeRole,
                accessState: accessState,
                summary: summary,
                reduceTransparency: reduceTransparency,
              ),
              const SizedBox(height: AppSpacing.s20),
              _NextReservationCard(
                sectionTitle: l10n.homeNextReservationTitle,
                reservation: summary.nextReservation,
                onExploreSchedules: () => context.go(AppRoutes.schedules),
              ),
              const SizedBox(height: AppSpacing.s16),
              _RoutinesAndProgressRow(
                routinesTitle: l10n.homeRoutinesTitle,
                routinesSubtitle:
                    summary.routineOverview?.title ?? 'Rutinas disponibles',
                progressTitle: l10n.homeProgressTitle,
                progressSubtitle:
                    summary.progressOverview?.highlightValue ??
                    'Seguimiento físico',
                onOpenRoutines: () => context.push(AppRoutes.routines),
                onOpenProgress: () => context.push(AppRoutes.progress),
              ),
              const SizedBox(height: AppSpacing.s24),
              Wrap(
                spacing: AppSpacing.s8,
                runSpacing: AppSpacing.s4,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  PzText(
                    l10n.homeNoticesSectionTitle,
                    variant: PzTextVariant.title,
                  ),
                  PzTertiaryButton(
                    label: l10n.homeNoticesViewAll,
                    onPressed: () => context.go(AppRoutes.notices),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s8),
              if (summary.notices.isEmpty)
                const PzInfoCard(
                  title: 'Sin comunicados por ahora',
                  description: 'Cuando el gimnasio publique novedades institucionales aparecerán en esta sección.',
                  icon: Icons.campaign_outlined,
                )
              else
                PzSurface(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s16,
                    vertical: AppSpacing.s12,
                  ),
                  child: Column(
                    children: List<Widget>.generate(
                      summary.notices.take(2).length,
                      (int index) {
                        final List<InstitutionalNoticePreview> visible = summary
                            .notices
                            .take(2)
                            .toList();
                        final InstitutionalNoticePreview item = visible[index];
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            if (index > 0) ...<Widget>[
                              const Divider(height: AppSpacing.s24),
                            ],
                            InkWell(
                              onTap: () => context.go(AppRoutes.notices),
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusSm,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: AppSpacing.s4,
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Container(
                                      margin: const EdgeInsets.only(top: 6),
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: item.isUnread
                                            ? colors.accentWine
                                            : colors.border,
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.s12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Row(
                                            children: <Widget>[
                                              Expanded(
                                                child: PzText(
                                                  item.title,
                                                  variant: PzTextVariant.label,
                                                ),
                                              ),
                                              const SizedBox(
                                                width: AppSpacing.s8,
                                              ),
                                              PzText(
                                                item.publishedLabel,
                                                variant: PzTextVariant.metadata,
                                                color: item.isUnread
                                                    ? colors.accentWine
                                                    : colors.textSecondary,
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: AppSpacing.s4),
                                          PzText(
                                            item.summary,
                                            variant:
                                                PzTextVariant.bodySecondary,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildQuickAccessHero({
    required BuildContext context,
    required AppLocalizations l10n,
    required UserRole? role,
    required AccessUiState accessState,
    required StudentDashboardSummary summary,
    required bool reduceTransparency,
  }) {
    if (role == UserRole.trainer || role == UserRole.admin) {
      return _QuickAccessHeroCard(
        eyebrow: 'CONTROL DE PORTERÍA',
        title: 'Escáner de acceso',
        subtitle:
            'Valida los pases QR de ingreso y salida directamente en portería.',
        ctaLabel: 'Abrir escáner',
        reduceTransparency: reduceTransparency,
        onTap: () => context.push(AppRoutes.accessScanner),
      );
    }

    final AccessOverviewSnapshot? overview = accessState.overview;
    String resolvedSubtitle = summary.accessSubtitle;
    String resolvedCta = l10n.homeQuickAccessCta;

    if (overview != null) {
      if (overview.isBackendPending) {
        resolvedSubtitle = overview.statusMessage;
        resolvedCta = 'Ver estado de acceso';
      } else if (overview.activeSession != null) {
        final int mins = accessState.sessionElapsed.inMinutes;
        resolvedSubtitle = mins > 0
            ? 'Asistencia activa en sala · $mins min transcurridos.'
            : 'Asistencia activa confirmada en el gimnasio.';
        resolvedCta = 'Ver asistencia';
      } else if (accessState.hasValidVisiblePass) {
        resolvedSubtitle =
            'Tu código QR personal está listo para presentar en portería.';
        resolvedCta = 'Ver mi código QR';
      } else {
        resolvedSubtitle = overview.statusMessage;
      }
    }

    return _QuickAccessHeroCard(
      eyebrow: 'INGRESO AL GIMNASIO',
      title: l10n.homeQuickAccessTitle,
      subtitle: resolvedSubtitle,
      ctaLabel: resolvedCta,
      reduceTransparency: reduceTransparency,
      onTap: () => context.go(AppRoutes.access),
    );
  }
}

class _NotificationBellButton extends StatelessWidget {
  const _NotificationBellButton({
    required this.unreadCount,
    required this.onPressed,
  });

  final int unreadCount;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        PzIconButton(
          icon: Icons.notifications_outlined,
          tooltip: unreadCount > 0
              ? 'Avisos institucionales, $unreadCount sin leer'
              : 'Avisos institucionales',
          onPressed: onPressed,
        ),
        if (unreadCount > 0)
          Positioned(
            right: -2,
            top: -2,
            child: PzNotificationBadge(count: unreadCount),
          ),
      ],
    );
  }
}

class _QuickAccessHeroCard extends StatelessWidget {
  const _QuickAccessHeroCard({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.ctaLabel,
    required this.reduceTransparency,
    required this.onTap,
  });

  final String eyebrow;
  final String title;
  final String subtitle;
  final String ctaLabel;
  final bool reduceTransparency;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool disableAnimations = MediaQuery.disableAnimationsOf(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: Image.asset(
              AppAssets.gymAccessHero,
              fit: BoxFit.cover,
              alignment: Alignment.centerRight,
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  stops: const <double>[0.0, 0.55, 1.0],
                  colors: <Color>[
                    AppPalette.night.withValues(alpha: 0.90),
                    AppPalette.forest.withValues(alpha: 0.78),
                    AppPalette.forestSecondary.withValues(alpha: 0.52),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.s20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                PzGlassSurface(
                  variant: PzGlassVariant.light,
                  enableBlur: !disableAnimations && !reduceTransparency,
                  reduceTransparency: reduceTransparency,
                  fillStartOverride: AppPalette.forest.withValues(alpha: 0.68),
                  fillEndOverride: AppPalette.night.withValues(alpha: 0.54),
                  borderColorOverride: AppPalette.cream.withValues(alpha: 0.42),
                  specularColorOverride: AppPalette.cream.withValues(
                    alpha: 0.65,
                  ),
                  solidFillColorOverride: AppPalette.forest,
                  borderRadius: AppSpacing.radiusPill,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s12,
                    vertical: 6,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const Icon(
                        Icons.qr_code_2_rounded,
                        size: 16,
                        color: AppPalette.cream,
                      ),
                      const SizedBox(width: AppSpacing.s8),
                      Flexible(
                        child: PzText(
                          eyebrow,
                          variant: PzTextVariant.eyebrow,
                          color: AppPalette.cream,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.s16),
                PzText(
                  title,
                  variant: PzTextVariant.headline,
                  color: AppPalette.smokeWhite,
                ),
                const SizedBox(height: AppSpacing.s4),
                PzText(
                  subtitle,
                  variant: PzTextVariant.bodySecondary,
                  color: AppPalette.smokeWhite.withValues(alpha: 0.86),
                ),
                const SizedBox(height: AppSpacing.s20),
                Semantics(
                  button: true,
                  label: ctaLabel,
                  child: Material(
                    color: AppPalette.smokeWhite,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    child: InkWell(
                      onTap: onTap,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minHeight: AppSpacing.primaryButtonHeight,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.s20,
                            vertical: AppSpacing.s12,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              const Icon(
                                Icons.qr_code_scanner_rounded,
                                size: 20,
                                color: AppPalette.forest,
                              ),
                              const SizedBox(width: AppSpacing.s8),
                              Flexible(
                                child: Text(
                                  ctaLabel,
                                  style: Theme.of(context).textTheme.labelLarge
                                      ?.copyWith(
                                        color: AppPalette.forest,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.s8),
                              const Icon(
                                Icons.arrow_forward_rounded,
                                size: 18,
                                color: AppPalette.forest,
                              ),
                            ],
                          ),
                        ),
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

class _NextReservationCard extends StatelessWidget {
  const _NextReservationCard({
    required this.sectionTitle,
    required this.reservation,
    required this.onExploreSchedules,
  });

  final String sectionTitle;
  final UpcomingReservationSummary? reservation;
  final VoidCallback onExploreSchedules;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;
    final UpcomingReservationSummary? next = reservation;
    if (next == null) {
      return PzActionCard(
        title: sectionTitle,
        subtitle: 'No tienes reservas activas por ahora. Explora las franjas disponibles en Horarios.',
        icon: Icons.event_available_outlined,
        onTap: onExploreSchedules,
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: colors.surfaceSubtle,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: colors.border),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Container(width: 5, color: colors.brandHighlight),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.s16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Wrap(
                        spacing: AppSpacing.s8,
                        runSpacing: AppSpacing.s4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          Icon(
                            Icons.event_available_rounded,
                            size: 18,
                            color: colors.brandHighlight,
                          ),
                          PzText(sectionTitle, variant: PzTextVariant.label),
                          PzBadge(
                            label: next.statusLabel,
                            tone: PzBadgeTone.info,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.s8),
                      PzText(next.scheduleLabel, variant: PzTextVariant.title),
                      const SizedBox(height: AppSpacing.s4),
                      PzText(
                        next.locationLabel,
                        variant: PzTextVariant.bodySecondary,
                      ),
                      const SizedBox(height: AppSpacing.s12),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: PzTertiaryButton(
                          label: 'Ver horarios',
                          icon: Icons.calendar_today_outlined,
                          onPressed: onExploreSchedules,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoutinesAndProgressRow extends StatelessWidget {
  const _RoutinesAndProgressRow({
    required this.routinesTitle,
    required this.routinesSubtitle,
    required this.progressTitle,
    required this.progressSubtitle,
    required this.onOpenRoutines,
    required this.onOpenProgress,
  });

  final String routinesTitle;
  final String routinesSubtitle;
  final String progressTitle;
  final String progressSubtitle;
  final VoidCallback onOpenRoutines;
  final VoidCallback onOpenProgress;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final double textScale = MediaQuery.textScalerOf(context).scale(1.0);

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool stackVertically =
            constraints.maxWidth < 320 || textScale > 1.35;
        final Widget routinesCard = _QuickModuleCard(
          title: routinesTitle,
          subtitle: routinesSubtitle,
          icon: Icons.fitness_center_rounded,
          backgroundColor: isDark
              ? colors.surface
              : colors.surfaceWarm.withValues(alpha: 0.72),
          iconBackgroundColor: isDark
              ? colors.brandPrimary.withValues(alpha: 0.35)
              : colors.brandPrimary.withValues(alpha: 0.12),
          iconColor: colors.brandHighlight,
          onTap: onOpenRoutines,
        );
        final Widget progressCard = _QuickModuleCard(
          title: progressTitle,
          subtitle: progressSubtitle,
          icon: Icons.trending_up_rounded,
          backgroundColor: isDark
              ? colors.infoContainer.withValues(alpha: 0.55)
              : colors.infoContainer.withValues(alpha: 0.65),
          iconBackgroundColor: isDark
              ? colors.info.withValues(alpha: 0.22)
              : colors.info.withValues(alpha: 0.14),
          iconColor: colors.info,
          onTap: onOpenProgress,
        );

        if (stackVertically) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              routinesCard,
              const SizedBox(height: AppSpacing.s12),
              progressCard,
            ],
          );
        }

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Expanded(child: routinesCard),
              const SizedBox(width: AppSpacing.s12),
              Expanded(child: progressCard),
            ],
          ),
        );
      },
    );
  }
}

class _QuickModuleCard extends StatelessWidget {
  const _QuickModuleCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.backgroundColor,
    required this.iconBackgroundColor,
    required this.iconColor,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color backgroundColor;
  final Color iconBackgroundColor;
  final Color iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;
    return Semantics(
      button: true,
      label: '$title. $subtitle',
      child: Material(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.s16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              border: Border.all(color: colors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: iconBackgroundColor,
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusSm,
                        ),
                      ),
                      child: Icon(icon, size: 20, color: iconColor),
                    ),
                    const Spacer(),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 20,
                      color: colors.textSecondary,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s12),
                PzText(title, variant: PzTextVariant.title),
                const SizedBox(height: AppSpacing.s4),
                PzText(subtitle, variant: PzTextVariant.bodySecondary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
