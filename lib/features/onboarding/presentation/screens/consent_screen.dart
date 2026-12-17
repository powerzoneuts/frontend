import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone/app/router/app_routes.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_state.dart';
import 'package:uts_powerzone/features/auth/presentation/viewmodels/auth_controller.dart';
import 'package:uts_powerzone/features/onboarding/domain/entities/consent_policy.dart';
import 'package:uts_powerzone/features/onboarding/presentation/viewmodels/onboarding_controller.dart';
import 'package:uts_powerzone/l10n/app_localizations.dart';
import 'package:uts_powerzone/shared/widgets/design_system.dart';

/// Pantalla de consentimiento expreso para tratamiento de datos personales.
class ConsentScreen extends ConsumerStatefulWidget {
  const ConsentScreen({super.key});

  @override
  ConsumerState<ConsentScreen> createState() => _ConsentScreenState();
}

class _ConsentScreenState extends ConsumerState<ConsentScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(
          ref.read(onboardingControllerProvider.notifier).loadConsentPolicy(),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AuthState authState = ref.watch(authControllerProvider);
    final OnboardingState state = ref.watch(onboardingControllerProvider);
    final OnboardingController controller = ref.read(
      onboardingControllerProvider.notifier,
    );
    final ConsentPolicy? policy = state.policy;
    final PzColorTheme colors = context.pzColors;

    return PzScaffold(
      scrollable: true,
      appBar: PzTopBar(
        title: l10n.consentScreenTitle,
        actions: <Widget>[
          PzIconButton(
            icon: Icons.logout_rounded,
            tooltip: l10n.authSignOutCta,
            onPressed: () =>
                ref.read(authControllerProvider.notifier).signOut(),
          ),
        ],
      ),
      bottomNavigationBar: PzBottomActionDock(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            PzPrimaryButton(
              label: l10n.consentContinueCta,
              isLoading: state.isSubmitting,
              onPressed: policy == null || state.isSubmitting
                  ? null
                  : () async {
                      final bool ok = await controller.submitConsent();
                      if (ok && context.mounted) {
                        context.go(AppRoutes.onboardingProfile);
                      }
                    },
            ),
            const SizedBox(height: AppSpacing.s4),
            PzTertiaryButton(
              label: l10n.consentRejectCta,
              onPressed: () async {
                final bool confirmed = await showPzConfirmDialog(
                  context: context,
                  title: '¿Rechazar tratamiento de datos?',
                  message: 'Sin tu autorización expresa no es posible habilitar tu acceso al gimnasio desde la aplicación. Puedes cerrar sesión ahora.',
                  confirmLabel: l10n.authSignOutCta,
                  cancelLabel: 'Seguir leyendo',
                  isDestructive: true,
                );
                if (confirmed && context.mounted) {
                  await ref.read(authControllerProvider.notifier).signOut();
                }
              },
            ),
          ],
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const PzLinearProgress(
            value: 1 / 3,
            label: 'Paso 1 de 3 · Autorización de datos',
            trailingText: '33%',
          ),
          const SizedBox(height: AppSpacing.s16),
          if (state.isLoading)
            const PzSkeletonCard()
          else if (policy != null) ...<Widget>[
            if (!policy.isOfficialApproved) ...<Widget>[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s16,
                  vertical: AppSpacing.s12,
                ),
                decoration: BoxDecoration(
                  color: colors.warningContainer,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  border: Border.all(
                    color: colors.warning.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Icon(
                      Icons.info_outline_rounded,
                      size: 18,
                      color: colors.onWarningContainer,
                    ),
                    const SizedBox(width: AppSpacing.s12),
                    Expanded(
                      child: PzText(
                        authState.isSimulated
                            ? '${l10n.consentPendingBannerTitle}: texto demostrativo pendiente de aprobación institucional.'
                            : '${l10n.consentPendingBannerTitle}: la aceptación definitiva en producción requiere la política publicada en backend.',
                        variant: PzTextVariant.metadata,
                        color: colors.onWarningContainer,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s16),
            ],
            PzSurface(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Icon(
                        Icons.policy_outlined,
                        size: 20,
                        color: colors.brandHighlight,
                      ),
                      const SizedBox(width: AppSpacing.s8),
                      Expanded(
                        child: PzText(
                          'Versión ${policy.version}',
                          variant: PzTextVariant.metadata,
                        ),
                      ),
                      PzBadge(
                        label: policy.isOfficialApproved
                            ? 'Vigente'
                            : 'Documento referencial',
                        tone: policy.isOfficialApproved
                            ? PzBadgeTone.success
                            : PzBadgeTone.warning,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s12),
                  PzText(policy.title, variant: PzTextVariant.headline),
                  const SizedBox(height: AppSpacing.s8),
                  PzText(policy.summary, variant: PzTextVariant.body),
                  const SizedBox(height: AppSpacing.s16),
                  const PzText(
                    'Finalidades principales',
                    variant: PzTextVariant.label,
                  ),
                  const SizedBox(height: AppSpacing.s8),
                  ...policy.purposes.map(
                    (String purpose) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.s8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Icon(
                            Icons.check_circle_outline_rounded,
                            size: 18,
                            color: colors.brandHighlight,
                          ),
                          const SizedBox(width: AppSpacing.s8),
                          Expanded(
                            child: PzText(
                              purpose,
                              variant: PzTextVariant.bodySecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s8),
                  const Divider(),
                  const SizedBox(height: AppSpacing.s8),
                  PzCheckboxTile(
                    label: l10n.consentCheckLabel,
                    subtitle:
                        'Casilla obligatoria sin preselección automática.',
                    value: state.consentChecked,
                    onChanged: controller.setConsentChecked,
                  ),
                ],
              ),
            ),
          ],
          if (state.errorMessage != null) ...<Widget>[
            const SizedBox(height: AppSpacing.s16),
            PzBanner(
              kind: state.isPendingBackend
                  ? PzStatusKind.pending
                  : PzStatusKind.error,
              title: state.isPendingBackend
                  ? 'Persistencia institucional pendiente'
                  : 'Revisa antes de continuar',
              message: state.errorMessage,
            ),
          ],
        ],
      ),
    );
  }
}
