import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone/core/theme/app_glass_tokens.dart';
import 'package:uts_powerzone/core/theme/app_spacing.dart';

/// Boton de accion secundaria con area tactil minima accesible y estado de carga.
class PzSecondaryButton extends StatelessWidget {
  const PzSecondaryButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.expand = true,
    this.enableHaptics = true,
    this.semanticLabel,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool expand;
  final bool enableHaptics;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final bool enabled = onPressed != null && !isLoading;
    final colors = context.pzColors;

    final Widget button = ConstrainedBox(
      constraints: const BoxConstraints(
        minWidth: AppSpacing.minTouchTarget,
        minHeight: AppSpacing.primaryButtonHeight,
      ),
      child: OutlinedButton(
        onPressed: enabled
            ? () {
                if (enableHaptics) {
                  HapticFeedback.selectionClick();
                }
                onPressed?.call();
              }
            : null,
        child: isLoading
            ? SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: colors.brandHighlight,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
                children: <Widget>[
                  if (icon != null) ...<Widget>[
                    Icon(icon, size: 20),
                    const SizedBox(width: AppSpacing.s8),
                  ],
                  Flexible(child: Text(label, textAlign: TextAlign.center)),
                ],
              ),
      ),
    );

    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticLabel ?? label,
      child: expand ? SizedBox(width: double.infinity, child: button) : button,
    );
  }
}
