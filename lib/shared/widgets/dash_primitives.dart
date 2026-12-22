import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone_dashboard/app/theme/dash_colors.dart';
import 'package:uts_powerzone_dashboard/app/theme/dash_theme.dart';

enum DashBadgeTone { neutral, success, warning, error, info, wine }

class DashBadge extends StatelessWidget {
  const DashBadge({
    required this.label,
    this.tone = DashBadgeTone.neutral,
    this.icon,
    super.key,
  });

  final String label;
  final DashBadgeTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final DashColorTheme c = context.dashColors;
    final (Color bg, Color fg) = switch (tone) {
      DashBadgeTone.success => (c.successContainer, c.onSuccessContainer),
      DashBadgeTone.warning => (c.warningContainer, c.onWarningContainer),
      DashBadgeTone.error => (c.errorContainer, c.onErrorContainer),
      DashBadgeTone.info => (c.infoContainer, c.onInfoContainer),
      DashBadgeTone.wine => (
        c.accentWine.withValues(alpha: 0.16),
        c.accentWine,
      ),
      DashBadgeTone.neutral => (c.surfaceSubtle, c.textSecondary),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(DashSpacing.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 14, color: fg),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'DM Sans',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class DashCard extends StatelessWidget {
  const DashCard({
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.glass = false,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool glass;

  @override
  Widget build(BuildContext context) {
    final DashColorTheme c = context.dashColors;
    final BoxDecoration deco = BoxDecoration(
      color: glass ? c.surface.withValues(alpha: 0.78) : c.surface,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: c.border),
    );

    if (!glass) {
      return Container(padding: padding, decoration: deco, child: child);
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(padding: padding, decoration: deco, child: child),
      ),
    );
  }
}

class DashKpiCard extends StatelessWidget {
  const DashKpiCard({
    required this.label,
    required this.value,
    required this.subtitle,
    required this.icon,
    this.tone = DashBadgeTone.neutral,
    super.key,
  });

  final String label;
  final String value;
  final String subtitle;
  final IconData icon;
  final DashBadgeTone tone;

  @override
  Widget build(BuildContext context) {
    final DashColorTheme c = context.dashColors;
    return DashCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: c.textSecondary),
                ),
              ),
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: c.surfaceSubtle,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: c.brandHighlight),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(value, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: c.textSecondary),
          ),
        ],
      ),
    );
  }
}

class DashStatusPanel extends StatelessWidget {
  const DashStatusPanel({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.tone = DashBadgeTone.neutral,
    super.key,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final DashBadgeTone tone;

  @override
  Widget build(BuildContext context) {
    final DashColorTheme c = context.dashColors;
    final Color iconColor = switch (tone) {
      DashBadgeTone.error => c.error,
      DashBadgeTone.warning => c.warning,
      DashBadgeTone.success => c.success,
      DashBadgeTone.info => c.info,
      _ => c.brandHighlight,
    };

    return DashCard(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 42, color: iconColor),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 6),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: c.textSecondary),
            ),
          ),
          if (actionLabel != null && onAction != null) ...<Widget>[
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: onAction,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(actionLabel!),
            ),
          ],
        ],
      ),
    );
  }
}
