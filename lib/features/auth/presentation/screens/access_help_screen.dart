import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone/app/router/app_routes.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_state.dart';
import 'package:uts_powerzone/features/auth/presentation/viewmodels/auth_controller.dart';
import 'package:uts_powerzone/l10n/app_localizations.dart';
import 'package:uts_powerzone/shared/widgets/design_system.dart';

/// Adaptacion de A04: ayuda institucional administrada por Microsoft y Sistemas UTS.
///
/// Reemplaza el flujo tradicional de restablecimiento de contrasena por correo.
class AccessHelpScreen extends ConsumerWidget {
  const AccessHelpScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AuthState authState = ref.watch(authControllerProvider);

    return PzScaffold(
      scrollable: true,
      appBar: PzTopBar(
        title: l10n.a04Title,
        showBackButton: true,
        onBackPressed: () => context.go(AppRoutes.login),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          PzText(l10n.a04Subtitle, variant: PzTextVariant.body),
          const SizedBox(height: AppSpacing.s20),
          PzInfoCard(
            title: l10n.a04PasswordNoticeTitle,
            description: l10n.a04PasswordNoticeBody,
            icon: Icons.lock_person_outlined,
          ),
          const SizedBox(height: AppSpacing.s12),
          PzInfoCard(
            title: l10n.a04InactiveTitle,
            description: l10n.a04InactiveBody,
            icon: Icons.support_agent_outlined,
          ),
          const SizedBox(height: AppSpacing.s12),
          const PzInfoCard(
            title: 'Dominios institucionales admitidos',
            description: 'Estudiantes: @correo.uts.edu.co\nPersonal autorizado: @uts.edu.co\nEl dominio no sustituye la validación de permisos del backend.',
            icon: Icons.domain_verification_outlined,
          ),
          const SizedBox(height: AppSpacing.s24),
          PzPrimaryButton(
            label: l10n.a04VerifyConnectionCta,
            isLoading: authState.isBusy,
            icon: Icons.refresh_rounded,
            onPressed: () {
              ref.read(authControllerProvider.notifier).verifyCurrentSession();
              context.go(AppRoutes.login);
            },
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
