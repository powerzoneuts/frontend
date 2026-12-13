import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uts_powerzone/app/router/app_routes.dart';
import 'package:uts_powerzone/core/theme/app_colors.dart';
import 'package:uts_powerzone/core/theme/app_glass_tokens.dart';
import 'package:uts_powerzone/core/theme/app_spacing.dart';
import 'package:uts_powerzone/core/theme/theme_mode_provider.dart';
import 'package:uts_powerzone/features/welcome/presentation/welcome_view_model.dart';
import 'package:uts_powerzone/l10n/app_localizations.dart';
import 'package:uts_powerzone/shared/widgets/pz_brand_mark.dart';
import 'package:uts_powerzone/shared/widgets/pz_glass_surface.dart';
import 'package:uts_powerzone/shared/widgets/pz_primary_button.dart';
import 'package:uts_powerzone/shared/widgets/pz_scaffold.dart';
import 'package:uts_powerzone/shared/widgets/pz_surface.dart';
import 'package:uts_powerzone/shared/widgets/pz_text.dart';
import 'package:uts_powerzone/shared/widgets/pz_theme_selector.dart';

/// Pantalla de bienvenida tecnica provisional correspondiente a la Fase 00.
///
/// Sirve como punto de entrada para validar identidad, tipografia, temas y
/// navegacion. No representa la pantalla A01 definitiva del producto.
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final PzColorTheme colors = context.pzColors;
    final WelcomeViewState viewState = ref.watch(welcomeViewModelProvider);
    final ThemeMode themeMode = ref.watch(themeModeProvider);

    return PzScaffold(
      scrollable: true,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(child: PzBrandMark(subtitle: l10n.appSubtitleAcademic)),
              const SizedBox(width: AppSpacing.s12),
              _EnvironmentBadge(label: viewState.environmentCode),
            ],
          ),
          const SizedBox(height: AppSpacing.s24),
          _HeroShowcaseCard(
            phaseTag: l10n.welcomePhaseTag,
            headline: l10n.welcomeHeadline,
            subtitle: l10n.welcomeSubtitle,
            architectureSummary: l10n.welcomeArchitectureSummary,
          ),
          const SizedBox(height: AppSpacing.s20),
          PzSurface(
            backgroundColor: colors.surfaceWarm,
            borderColor: colors.border,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(
                  Icons.info_outline_rounded,
                  size: 20,
                  color: colors.onSurfaceWarm,
                ),
                const SizedBox(width: AppSpacing.s12),
                Expanded(
                  child: PzText(
                    l10n.welcomeProvisionalNotice,
                    variant: PzTextVariant.bodySecondary,
                    color: colors.onSurfaceWarm,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s20),
          PzSurface(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                PzText(l10n.themeSectionTitle, variant: PzTextVariant.title),
                const SizedBox(height: AppSpacing.s4),
                PzText(
                  l10n.themeSectionSubtitle,
                  variant: PzTextVariant.bodySecondary,
                ),
                const SizedBox(height: AppSpacing.s16),
                PzThemeSelector(
                  selectedMode: themeMode,
                  onChanged: (ThemeMode mode) {
                    ref.read(themeModeProvider.notifier).setThemeMode(mode);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s24),
          if (viewState.enableDesignPreview)
            PzPrimaryButton(
              label: l10n.welcomePrimaryCta,
              icon: Icons.palette_outlined,
              onPressed: () => context.push(AppRoutes.designPreview),
            )
          else
            PzSurface(
              backgroundColor: colors.surfaceSubtle,
              child: PzText(
                l10n.welcomeProdCatalogNotice,
                variant: PzTextVariant.bodySecondary,
                textAlign: TextAlign.center,
              ),
            ),
          const SizedBox(height: AppSpacing.s12),
          Center(
            child: PzText(
              '${l10n.appSubtitleAcademic} · ${viewState.proposalCode}',
              variant: PzTextVariant.metadata,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: AppSpacing.s8),
        ],
      ),
    );
  }
}

class _EnvironmentBadge extends StatelessWidget {
  const _EnvironmentBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s12,
        vertical: AppSpacing.s8,
      ),
      decoration: BoxDecoration(
        color: colors.surfaceSubtle,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        border: Border.all(color: colors.border),
      ),
      child: Text(
        label,
        style: textTheme.labelSmall?.copyWith(color: colors.accentWine),
      ),
    );
  }
}

class _HeroShowcaseCard extends StatelessWidget {
  const _HeroShowcaseCard({
    required this.phaseTag,
    required this.headline,
    required this.subtitle,
    required this.architectureSummary,
  });

  final String phaseTag;
  final String headline;
  final String subtitle;
  final String architectureSummary;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;
    final bool disableAnimations = MediaQuery.disableAnimationsOf(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              colors.heroStart,
              colors.heroMiddle,
              colors.heroEnd,
            ],
          ),
        ),
        child: Stack(
          children: <Widget>[
            Positioned(
              right: -46,
              top: -36,
              child: Container(
                width: 170,
                height: 170,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: <Color>[
                      colors.info.withValues(alpha: 0.28),
                      colors.info.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.s24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s12,
                      vertical: AppSpacing.s4,
                    ),
                    decoration: BoxDecoration(
                      color: AppPalette.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusPill,
                      ),
                      border: Border.all(
                        color: AppPalette.white.withValues(alpha: 0.28),
                      ),
                    ),
                    child: PzText(
                      phaseTag,
                      variant: PzTextVariant.eyebrow,
                      color: AppPalette.cream,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s20),
                  PzText(
                    headline,
                    variant: PzTextVariant.display,
                    color: AppPalette.smokeWhite,
                  ),
                  const SizedBox(height: AppSpacing.s12),
                  PzText(
                    subtitle,
                    variant: PzTextVariant.body,
                    color: AppPalette.smokeWhite.withValues(alpha: 0.88),
                  ),
                  const SizedBox(height: AppSpacing.s20),
                  PzGlassSurface(
                    enableBlur: !disableAnimations,
                    borderRadius: AppSpacing.radiusMd,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s16,
                      vertical: AppSpacing.s12,
                    ),
                    child: Row(
                      children: <Widget>[
                        Icon(
                          Icons.layers_outlined,
                          size: 18,
                          color: colors.textPrimary,
                        ),
                        const SizedBox(width: AppSpacing.s8),
                        Expanded(
                          child: PzText(
                            architectureSummary,
                            variant: PzTextVariant.metadata,
                            color: colors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
