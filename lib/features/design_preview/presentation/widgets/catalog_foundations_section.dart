import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone/core/theme/theme_mode_provider.dart';
import 'package:uts_powerzone/features/design_preview/presentation/design_preview_view_model.dart';
import 'package:uts_powerzone/l10n/app_localizations.dart';
import 'package:uts_powerzone/shared/widgets/design_system.dart';

/// Seccion de fundamentos: apariencia persistente, paleta, tipografia y escala.
class CatalogFoundationsSection extends ConsumerWidget {
  const CatalogFoundationsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeMode themeMode = ref.watch(themeModeProvider);
    final bool reduceTransparency = ref.watch(reduceTransparencyProvider);

    final List<PaletteSwatchItem> swatches =
        DesignPreviewViewModel.buildPaletteItems(
          forestLabel: l10n.tokenForest,
          forestSecondaryLabel: l10n.tokenForestSecondary,
          wineLabel: l10n.tokenWine,
          creamLabel: l10n.tokenCream,
          nightLabel: l10n.tokenNight,
          digitalBlueLabel: l10n.tokenDigitalBlue,
          smokeWhiteLabel: l10n.tokenSmokeWhite,
          successLabel: l10n.tokenSuccess,
          errorLabel: l10n.tokenError,
          inkLabel: l10n.tokenInk,
          mutedLabel: l10n.tokenMuted,
          borderLabel: l10n.tokenBorder,
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        PzSectionContainer(
          title: l10n.themeSectionTitle,
          subtitle: l10n.themeSectionSubtitle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              PzThemeSelector(
                selectedMode: themeMode,
                onChanged: (ThemeMode mode) {
                  ref.read(themeModeProvider.notifier).setThemeMode(mode);
                },
              ),
              const SizedBox(height: AppSpacing.s12),
              PzSwitchTile(
                label: l10n.previewReduceTransparencyLabel,
                subtitle: l10n.previewReduceTransparencySubtitle,
                value: reduceTransparency,
                onChanged: (bool value) {
                  ref
                      .read(reduceTransparencyProvider.notifier)
                      .setReducedTransparency(value);
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        PzSectionContainer(
          title: l10n.paletteSectionTitle,
          subtitle: l10n.paletteSectionSubtitle,
          child: _PaletteGrid(swatches: swatches),
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        PzSectionContainer(
          title: l10n.typographySectionTitle,
          subtitle: l10n.typographySectionSubtitle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              PzText(l10n.typeSampleDisplay, variant: PzTextVariant.display),
              const SizedBox(height: AppSpacing.s12),
              PzText(l10n.typeSampleHeadline, variant: PzTextVariant.headline),
              const SizedBox(height: AppSpacing.s8),
              const PzText(
                'Subtítulo de tarjeta o barra superior (17 sp)',
                variant: PzTextVariant.title,
              ),
              const SizedBox(height: AppSpacing.s8),
              PzText(l10n.typeSampleBody, variant: PzTextVariant.body),
              const SizedBox(height: AppSpacing.s8),
              PzText(
                l10n.typeSampleBodySecondary,
                variant: PzTextVariant.bodySecondary,
              ),
              const SizedBox(height: AppSpacing.s8),
              PzText(l10n.typeSampleMetadata, variant: PzTextVariant.metadata),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        const PzSectionContainer(
          title: 'Espaciado y geometría',
          subtitle: 'Unidad base 4 dp, botón primario 52 dp, objetivo táctil mínimo 48 × 48 dp y radios 16–24 dp.',
          child: Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s8,
            children: <Widget>[
              _SpacingPill(label: '4 dp', width: 20),
              _SpacingPill(label: '8 dp', width: 28),
              _SpacingPill(label: '12 dp', width: 36),
              _SpacingPill(label: '16 dp', width: 44),
              _SpacingPill(label: '20 dp', width: 52),
              _SpacingPill(label: '24 dp', width: 60),
              _SpacingPill(label: '32 dp', width: 72),
              _SpacingPill(label: '40 dp', width: 84),
              _SpacingPill(label: '48 dp', width: 96),
            ],
          ),
        ),
      ],
    );
  }
}

class _PaletteGrid extends StatelessWidget {
  const _PaletteGrid({required this.swatches});

  final List<PaletteSwatchItem> swatches;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final int columns = constraints.maxWidth >= 520 ? 3 : 2;
        final double itemWidth =
            (constraints.maxWidth - (AppSpacing.s12 * (columns - 1))) / columns;

        return Wrap(
          spacing: AppSpacing.s12,
          runSpacing: AppSpacing.s12,
          children: swatches
              .map((PaletteSwatchItem swatch) {
                final Color textColor = swatch.useLightText
                    ? AppPalette.white
                    : AppPalette.ink;

                return SizedBox(
                  width: itemWidth,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: swatch.color,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      border: Border.all(color: colors.border),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.s12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          PzText(
                            swatch.name,
                            variant: PzTextVariant.label,
                            color: textColor,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: AppSpacing.s4),
                          PzText(
                            swatch.hex,
                            variant: PzTextVariant.metadata,
                            color: textColor.withValues(alpha: 0.9),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              })
              .toList(growable: false),
        );
      },
    );
  }
}

class _SpacingPill extends StatelessWidget {
  const _SpacingPill({required this.label, required this.width});

  final String label;
  final double width;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s12,
        vertical: AppSpacing.s8,
      ),
      decoration: BoxDecoration(
        color: colors.surfaceSubtle,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: width,
            height: 8,
            decoration: BoxDecoration(
              color: colors.brandHighlight,
              borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            ),
          ),
          const SizedBox(width: AppSpacing.s8),
          PzText(label, variant: PzTextVariant.metadata),
        ],
      ),
    );
  }
}
