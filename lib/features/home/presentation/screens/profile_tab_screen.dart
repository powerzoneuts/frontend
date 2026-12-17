import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone/core/theme/theme_mode_provider.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_state.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_user.dart';
import 'package:uts_powerzone/features/auth/presentation/viewmodels/auth_controller.dart';
import 'package:uts_powerzone/features/onboarding/presentation/viewmodels/onboarding_controller.dart';
import 'package:uts_powerzone/l10n/app_localizations.dart';
import 'package:uts_powerzone/shared/widgets/design_system.dart';

/// Destino permanente `Perfil` con datos institucionales verificados,
/// configuracion completa de apariencia y cierre de sesion seguro.
class ProfileTabScreen extends ConsumerWidget {
  const ProfileTabScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AuthState authState = ref.watch(authControllerProvider);
    final AuthUser? user = authState.user;
    final ThemeMode themeMode = ref.watch(themeModeProvider);
    final bool reduceTransparency = ref.watch(reduceTransparencyProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        PzTopBar(title: l10n.navProfile),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenHorizontal,
              AppSpacing.s16,
              AppSpacing.screenHorizontal,
              124,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (user != null)
                  PzInstitutionalProfileHeader(
                    initials: user.initials,
                    fullName: user.fullName,
                    email: user.email,
                    chips: <PzHeroChipItem>[
                      if (authState.activeRole != null)
                        PzHeroChipItem(
                          icon: Icons.verified_outlined,
                          label: authState.activeRole!.displayLabel,
                        ),
                      if (user.phone != null && user.phone!.isNotEmpty)
                        PzHeroChipItem(
                          icon: Icons.phone_outlined,
                          label: 'Tel. ${user.phone!}',
                        ),
                    ],
                  ),
                const SizedBox(height: AppSpacing.s16),
                PzSurface(
                  padding: const EdgeInsets.all(AppSpacing.s16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      PzText(
                        l10n.themeSectionTitle,
                        variant: PzTextVariant.title,
                      ),
                      const SizedBox(height: AppSpacing.s4),
                      PzText(
                        l10n.themeSectionSubtitle,
                        variant: PzTextVariant.bodySecondary,
                      ),
                      const SizedBox(height: AppSpacing.s16),
                      PzThemeSelector(
                        selectedMode: themeMode,
                        onChanged: (ThemeMode mode) {
                          ref
                              .read(themeModeProvider.notifier)
                              .setThemeMode(mode);
                        },
                      ),
                      const SizedBox(height: AppSpacing.s16),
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
                const SizedBox(height: AppSpacing.s12),
                PzActionCard(
                  title: l10n.a01InfoLink,
                  subtitle: 'Consulta las condiciones de acceso y tratamiento de datos.',
                  icon: Icons.privacy_tip_outlined,
                  onTap: () {
                    showPzDialog<void>(
                      context: context,
                      builder: (BuildContext dialogContext) => PzDialog(
                        title: l10n.a01InfoModalTitle,
                        message: l10n.a01InfoModalBody,
                        icon: Icons.verified_user_outlined,
                        primaryLabel: 'Entendido',
                      ),
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.s16),
                PzDestructiveButton(
                  label: l10n.authSignOutCta,
                  icon: Icons.logout_rounded,
                  outlined: true,
                  onPressed: () async {
                    final bool confirmed = await showPzConfirmDialog(
                      context: context,
                      title: '¿Cerrar sesión?',
                      message: 'Se cerrará tu sesión actual de PowerZone en este dispositivo.',
                      confirmLabel: l10n.authSignOutCta,
                      isDestructive: true,
                    );
                    if (confirmed && context.mounted) {
                      ref
                          .read(onboardingControllerProvider.notifier)
                          .resetSessionDraft();
                      await ref.read(authControllerProvider.notifier).signOut();
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
