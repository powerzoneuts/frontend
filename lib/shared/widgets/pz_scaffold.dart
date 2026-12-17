import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone/core/config/app_config.dart';
import 'package:uts_powerzone/core/config/app_config_provider.dart';
import 'package:uts_powerzone/core/theme/app_colors.dart';
import 'package:uts_powerzone/core/theme/app_glass_tokens.dart';
import 'package:uts_powerzone/core/theme/app_spacing.dart';
import 'package:uts_powerzone/l10n/app_localizations.dart';

/// Estructura base de pantalla con soporte de ambiente DEV, margenes y SafeArea.
class PzScaffold extends ConsumerWidget {
  const PzScaffold({
    required this.body,
    this.appBar,
    this.bottomNavigationBar,
    this.floatingActionButton,
    this.padding,
    this.scrollable = false,
    this.extendBody = false,
    super.key,
  });

  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;
  final EdgeInsetsGeometry? padding;
  final bool scrollable;
  final bool extendBody;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppConfig config = ref.watch(appConfigProvider);
    final PzColorTheme colors = context.pzColors;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final EdgeInsetsGeometry resolvedPadding =
        padding ??
        const EdgeInsets.symmetric(
          horizontal: AppSpacing.screenHorizontal,
          vertical: AppSpacing.s16,
        );

    Widget content = Padding(padding: resolvedPadding, child: body);
    if (scrollable) {
      content = SingleChildScrollView(child: content);
    }

    return Scaffold(
      backgroundColor: colors.background,
      extendBody: extendBody,
      appBar: appBar,
      bottomNavigationBar: bottomNavigationBar,
      floatingActionButton: floatingActionButton,
      body: SafeArea(
        bottom: bottomNavigationBar == null,
        child: Column(
          children: <Widget>[
            if (config.demoMode && config.enableDevAuthSimulation)
              _DevEnvironmentStrip(label: l10n.demoModeBanner)
            else if (config.showDevBanner)
              _DevEnvironmentStrip(label: l10n.envDevBanner),
            Expanded(child: content),
          ],
        ),
      ),
    );
  }
}

/// Pie fijo accesible dentro de SafeArea para acciones principales sin recortes
/// detras de la barra gestual de Android.
class PzBottomActionDock extends StatelessWidget {
  const PzBottomActionDock({required this.child, this.padding, super.key});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.background,
        border: Border(top: BorderSide(color: colors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding:
              padding ??
              const EdgeInsets.fromLTRB(
                AppSpacing.screenHorizontal,
                AppSpacing.s12,
                AppSpacing.screenHorizontal,
                AppSpacing.s16,
              ),
          child: child,
        ),
      ),
    );
  }
}

class _DevEnvironmentStrip extends StatelessWidget {
  const _DevEnvironmentStrip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;
    final TextTheme textTheme = Theme.of(context).textTheme;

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
              Icons.developer_mode_rounded,
              size: 16,
              color: colors.onInfoContainer,
            ),
            const SizedBox(width: AppSpacing.s8),
            Expanded(
              child: Text(
                label,
                style: textTheme.bodySmall?.copyWith(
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
