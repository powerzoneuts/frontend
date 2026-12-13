import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone/core/theme/app_colors.dart';
import 'package:uts_powerzone/core/theme/app_glass_tokens.dart';
import 'package:uts_powerzone/core/theme/app_spacing.dart';
import 'package:uts_powerzone/l10n/app_localizations.dart';

/// Selector accesible de apariencia (Sistema, Claro, Oscuro).
class PzThemeSelector extends StatelessWidget {
  const PzThemeSelector({
    required this.selectedMode,
    required this.onChanged,
    super.key,
  });

  final ThemeMode selectedMode;
  final ValueChanged<ThemeMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final PzColorTheme colors = context.pzColors;
    final bool disableAnimations = MediaQuery.disableAnimationsOf(context);
    final Duration duration = disableAnimations
        ? Duration.zero
        : AppSpacing.animFast;

    final List<({ThemeMode mode, String label, IconData icon})> options =
        <({ThemeMode mode, String label, IconData icon})>[
          (
            mode: ThemeMode.system,
            label: l10n.themeModeSystem,
            icon: Icons.brightness_auto_rounded,
          ),
          (
            mode: ThemeMode.light,
            label: l10n.themeModeLight,
            icon: Icons.light_mode_rounded,
          ),
          (
            mode: ThemeMode.dark,
            label: l10n.themeModeDark,
            icon: Icons.dark_mode_rounded,
          ),
        ];

    return Container(
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: colors.surfaceSubtle,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: colors.border),
      ),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final bool useWrap = constraints.maxWidth < 290;
          if (useWrap) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: options
                  .map(
                    (opt) => _ThemeOptionTile(
                      label: opt.label,
                      icon: opt.icon,
                      selected: selectedMode == opt.mode,
                      duration: duration,
                      onTap: () => onChanged(opt.mode),
                    ),
                  )
                  .toList(growable: false),
            );
          }
          return Row(
            children: options
                .map(
                  (opt) => Expanded(
                    child: _ThemeOptionTile(
                      label: opt.label,
                      icon: opt.icon,
                      selected: selectedMode == opt.mode,
                      duration: duration,
                      onTap: () => onChanged(opt.mode),
                    ),
                  ),
                )
                .toList(growable: false),
          );
        },
      ),
    );
  }
}

class _ThemeOptionTile extends StatelessWidget {
  const _ThemeOptionTile({
    required this.label,
    required this.icon,
    required this.selected,
    required this.duration,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final Duration duration;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSpacing.minTouchTarget,
          ),
          child: AnimatedContainer(
            duration: duration,
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s8,
              vertical: AppSpacing.s8,
            ),
            decoration: BoxDecoration(
              color: selected ? colors.brandPrimary : Colors.transparent,
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Icon(
                  icon,
                  size: 16,
                  color: selected
                      ? colors.onBrandPrimary
                      : colors.textSecondary,
                ),
                const SizedBox(width: AppSpacing.s4),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelMedium?.copyWith(
                      color: selected
                          ? colors.onBrandPrimary
                          : colors.textPrimary,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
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
