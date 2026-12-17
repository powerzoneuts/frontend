import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone/app/router/app_routes.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_state.dart';
import 'package:uts_powerzone/features/auth/presentation/viewmodels/auth_controller.dart';
import 'package:uts_powerzone/l10n/app_localizations.dart';
import 'package:uts_powerzone/shared/widgets/design_system.dart';

/// Adaptacion de A03: explica el primer acceso institucional mediante Microsoft.
///
/// No crea cuentas locales ni solicita contrasena nueva.
class FirstAccessInfoScreen extends ConsumerWidget {
  const FirstAccessInfoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AuthState authState = ref.watch(authControllerProvider);

    return PzScaffold(
      scrollable: true,
      appBar: PzTopBar(
        title: l10n.a03Title,
        showBackButton: true,
        onBackPressed: () => context.go(AppRoutes.login),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          PzText(l10n.a03Subtitle, variant: PzTextVariant.body),
          const SizedBox(height: AppSpacing.s20),
          PzInfoCard(
            title: l10n.a03EligibilityTitle,
            description: l10n.a03EligibilityBody,
            icon: Icons.badge_outlined,
          ),
          const SizedBox(height: AppSpacing.s12),
          PzInfoCard(
            title: l10n.a03DataUsageTitle,
            description: l10n.a03DataUsageBody,
            icon: Icons.shield_outlined,
          ),
          const SizedBox(height: AppSpacing.s12),
          PzInfoCard(
            title: l10n.a03OnboardingStepsTitle,
            description: l10n.a03OnboardingStepsBody,
            icon: Icons.checklist_rounded,
          ),
          if (authState.status == AuthStatus.configurationPending) ...<Widget>[
            const SizedBox(height: AppSpacing.s16),
            PzBanner(
              kind: PzStatusKind.pending,
              title: l10n.authConfigPendingTitle,
              message: l10n.authConfigPendingBody,
            ),
          ],
          const SizedBox(height: AppSpacing.s24),
          PzExternalAuthButton(
            label: l10n.a02PrimaryCta,
            isLoading: authState.isBusy,
            onPressed: authState.isBusy
                ? null
                : () => ref
                      .read(authControllerProvider.notifier)
                      .signInWithMicrosoft(),
          ),
          const SizedBox(height: AppSpacing.s12),
          PzSecondaryButton(
            label: l10n.a04BackToLoginCta,
            onPressed: () => context.go(AppRoutes.login),
          ),
        ],
      ),
    );
  }
}
