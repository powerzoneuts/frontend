import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone/core/theme/app_colors.dart';
import 'package:uts_powerzone/core/theme/app_glass_tokens.dart';
import 'package:uts_powerzone/core/theme/app_spacing.dart';
import 'package:uts_powerzone/core/theme/app_typography.dart';

/// Emblema visual de UTS POWER ZONE alineado con el encabezado de Hatchable.
class PzBrandMark extends StatelessWidget {
  const PzBrandMark({this.subtitle, this.invertOnHero = false, super.key});

  final String? subtitle;
  final bool invertOnHero;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;
    final Color badgeBg = invertOnHero
        ? colors.onBrandPrimary.withValues(alpha: 0.16)
        : colors.brandPrimary;
    final Color badgeBorder = invertOnHero
        ? colors.onBrandPrimary.withValues(alpha: 0.36)
        : colors.brandPrimary;
    final Color badgeText = colors.onBrandPrimary;
    final Color titleColor = invertOnHero
        ? colors.onBrandPrimary
        : colors.textPrimary;
    final Color subtitleColor = invertOnHero
        ? colors.onBrandPrimary.withValues(alpha: 0.8)
        : colors.textSecondary;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 42,
          height: 42,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: badgeBg,
            borderRadius: BorderRadius.circular(AppSpacing.s12),
            border: Border.all(color: badgeBorder),
          ),
          child: Text(
            'UTS',
            style: TextStyle(
              fontFamily: AppTypography.displayFontFamily,
              fontSize: 13,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
              color: badgeText,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.s12),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                'POWER ZONE',
                style: TextStyle(
                  fontFamily: AppTypography.displayFontFamily,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.0,
                  color: titleColor,
                ),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: TextStyle(
                    fontFamily: AppTypography.bodyFontFamily,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.4,
                    color: subtitleColor,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
