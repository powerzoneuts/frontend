import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone/core/theme/app_colors.dart';
import 'package:uts_powerzone/core/theme/app_glass_tokens.dart';
import 'package:uts_powerzone/core/theme/app_motion.dart';
import 'package:uts_powerzone/core/theme/app_spacing.dart';
import 'package:uts_powerzone/shared/widgets/buttons/pz_buttons.dart';
import 'package:uts_powerzone/shared/widgets/pz_brand_mark.dart';
import 'package:uts_powerzone/shared/widgets/pz_glass_surface.dart';
import 'package:uts_powerzone/shared/widgets/pz_text.dart';

/// Barra superior reutilizable coherente con el encabezado de Hatchable.
class PzTopBar extends StatelessWidget implements PreferredSizeWidget {
  const PzTopBar({
    this.title,
    this.showBrand = false,
    this.brandSubtitle,
    this.showBackButton = false,
    this.onBackPressed,
    this.actions = const <Widget>[],
    this.useGlass = false,
    super.key,
  });

  final String? title;
  final bool showBrand;
  final String? brandSubtitle;
  final bool showBackButton;
  final VoidCallback? onBackPressed;
  final List<Widget> actions;
  final bool useGlass;

  @override
  Size get preferredSize => const Size.fromHeight(68);

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;
    final bool canPop = Navigator.of(context).canPop();
    final bool displayBack = showBackButton || canPop;

    final Widget row = SizedBox(
      height: preferredSize.height,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screenHorizontal,
          vertical: AppSpacing.s8,
        ),
        child: Row(
          children: <Widget>[
            if (displayBack) ...<Widget>[
              PzIconButton(
                icon: Icons.arrow_back_rounded,
                tooltip: 'Regresar',
                useGlass: useGlass,
                onPressed:
                    onBackPressed ?? () => Navigator.of(context).maybePop(),
              ),
              const SizedBox(width: AppSpacing.s12),
            ],
            Expanded(
              child: showBrand
                  ? PzBrandMark(subtitle: brandSubtitle)
                  : PzText(
                      title ?? '',
                      variant: PzTextVariant.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
            ),
            if (actions.isNotEmpty) ...<Widget>[
              const SizedBox(width: AppSpacing.s8),
              Row(mainAxisSize: MainAxisSize.min, children: actions),
            ],
          ],
        ),
      ),
    );

    return Material(
      color: useGlass ? Colors.transparent : colors.background,
      child: SafeArea(
        bottom: false,
        child: useGlass
            ? PzGlassSurface(
                variant: PzGlassVariant.elevated,
                borderRadius: 0,
                padding: EdgeInsets.zero,
                child: row,
              )
            : DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.background,
                  border: Border(bottom: BorderSide(color: colors.border)),
                ),
                child: row,
              ),
      ),
    );
  }
}

/// Destino configurable de la barra inferior flotante Liquid Glass.
@immutable
class PzNavDestination {
  const PzNavDestination({
    required this.id,
    required this.label,
    required this.icon,
    this.selectedIcon,
    this.badgeCount = 0,
  });

  final String id;
  final String label;
  final IconData icon;
  final IconData? selectedIcon;
  final int badgeCount;
}

/// Barra inferior flotante Fresh Apple Liquid Glass basada en Hatchable:
/// Inicio, Acceso, Horarios, Avisos y Perfil.
class PzFloatingBottomNav extends StatelessWidget {
  const PzFloatingBottomNav({
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.useGlass = true,
    super.key,
  });

  /// Destinos oficiales previstos para la navegacion principal del estudiante.
  static List<PzNavDestination> studentDestinations({int noticesBadge = 0}) {
    return <PzNavDestination>[
      const PzNavDestination(
        id: 'home',
        label: 'Inicio',
        icon: Icons.home_outlined,
        selectedIcon: Icons.home_rounded,
      ),
      const PzNavDestination(
        id: 'access',
        label: 'Acceso',
        icon: Icons.qr_code_2_rounded,
        selectedIcon: Icons.qr_code_2_rounded,
      ),
      const PzNavDestination(
        id: 'schedules',
        label: 'Horarios',
        icon: Icons.calendar_today_outlined,
        selectedIcon: Icons.calendar_today_rounded,
      ),
      PzNavDestination(
        id: 'notices',
        label: 'Avisos',
        icon: Icons.notifications_outlined,
        selectedIcon: Icons.notifications_rounded,
        badgeCount: noticesBadge,
      ),
      const PzNavDestination(
        id: 'profile',
        label: 'Perfil',
        icon: Icons.person_outline_rounded,
        selectedIcon: Icons.person_rounded,
      ),
    ];
  }

  final List<PzNavDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final bool useGlass;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;
    final Duration duration = AppMotion.durationOf(
      context,
      duration: AppMotion.fast,
    );

    final Widget barContent = Row(
      children: List<Widget>.generate(destinations.length, (int index) {
        final PzNavDestination item = destinations[index];
        final bool selected = index == selectedIndex;

        return Expanded(
          child: _NavDestinationItem(
            destination: item,
            selected: selected,
            duration: duration,
            onTap: () {
              HapticFeedback.selectionClick();
              onDestinationSelected(index);
            },
          ),
        );
      }),
    );

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.s16,
          AppSpacing.s4,
          AppSpacing.s16,
          AppSpacing.s12,
        ),
        child: useGlass
            ? PzGlassSurface(
                variant: PzGlassVariant.elevated,
                borderRadius: AppSpacing.radiusXl,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s8,
                  vertical: AppSpacing.s8,
                ),
                child: barContent,
              )
            : DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                  border: Border.all(color: colors.border),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s8,
                    vertical: AppSpacing.s8,
                  ),
                  child: barContent,
                ),
              ),
      ),
    );
  }
}

class _NavDestinationItem extends StatelessWidget {
  const _NavDestinationItem({
    required this.destination,
    required this.selected,
    required this.duration,
    required this.onTap,
  });

  final PzNavDestination destination;
  final bool selected;
  final Duration duration;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color pillBg = isDark
        ? colors.brandHighlight.withValues(alpha: 0.18)
        : colors.successContainer.withValues(alpha: 0.85);
    final Color activeColor = isDark
        ? colors.brandHighlight
        : colors.brandPrimary;

    final String semanticText = destination.badgeCount > 0
        ? '${destination.label}, ${destination.badgeCount} avisos'
        : destination.label;

    return Semantics(
      button: true,
      selected: selected,
      label: semanticText,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSpacing.minTouchTarget,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                AnimatedContainer(
                  duration: duration,
                  curve: AppMotion.standardCurve,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s12,
                    vertical: AppSpacing.s4,
                  ),
                  decoration: BoxDecoration(
                    color: selected ? pillBg : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                    border: selected
                        ? Border.all(color: activeColor.withValues(alpha: 0.25))
                        : null,
                  ),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: <Widget>[
                      Icon(
                        selected
                            ? (destination.selectedIcon ?? destination.icon)
                            : destination.icon,
                        size: 21,
                        color: selected ? activeColor : colors.textSecondary,
                      ),
                      if (destination.badgeCount > 0)
                        Positioned(
                          right: -7,
                          top: -4,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: colors.accentWine,
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusPill,
                              ),
                            ),
                            child: Text(
                              destination.badgeCount > 9
                                  ? '9+'
                                  : '${destination.badgeCount}',
                              style: textTheme.labelSmall?.copyWith(
                                fontSize: 9,
                                color: colors.onAccentWine,
                                letterSpacing: 0,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    destination.label,
                    maxLines: 1,
                    softWrap: false,
                    style: textTheme.labelMedium?.copyWith(
                      fontSize: 11,
                      color: selected ? activeColor : colors.textSecondary,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
