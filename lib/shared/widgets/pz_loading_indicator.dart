import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone/core/theme/app_colors.dart';
import 'package:uts_powerzone/core/theme/app_glass_tokens.dart';
import 'package:uts_powerzone/core/theme/app_spacing.dart';
import 'package:uts_powerzone/l10n/app_localizations.dart';

/// Indicador de carga accesible con mensaje descriptivo visible.
class PzLoadingIndicator extends StatelessWidget {
  const PzLoadingIndicator({this.message, this.compact = false, super.key});

  final String? message;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool disableAnimations = MediaQuery.disableAnimationsOf(context);
    final String resolvedMessage =
        message ?? AppLocalizations.of(context).componentLoadingLabel;

    return Semantics(
      liveRegion: true,
      label: resolvedMessage,
      child: Row(
        mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          SizedBox(
            width: 20,
            height: 20,
            child: disableAnimations
                ? Icon(
                    Icons.hourglass_top_rounded,
                    size: 18,
                    color: colors.brandHighlight,
                  )
                : CircularProgressIndicator(
                    strokeWidth: 2.4,
                    color: colors.brandHighlight,
                  ),
          ),
          const SizedBox(width: AppSpacing.s12),
          Flexible(
            child: Text(
              resolvedMessage,
              style: textTheme.bodyMedium?.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
