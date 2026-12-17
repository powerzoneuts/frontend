import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone/app/router/app_routes.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_failure.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_state.dart';
import 'package:uts_powerzone/features/auth/presentation/viewmodels/auth_controller.dart';
import 'package:uts_powerzone/l10n/app_localizations.dart';
import 'package:uts_powerzone/shared/widgets/design_system.dart';

/// Pantalla dedicada a estados de verificacion, autorizacion bloqueada o sesion expirada.
class AuthStatusScreen extends ConsumerWidget {
  const AuthStatusScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AuthState authState = ref.watch(authControllerProvider);
    final AuthController controller = ref.read(authControllerProvider.notifier);

    return PzScaffold(
      scrollable: true,
      appBar: PzTopBar(
        showBrand: true,
        actions: <Widget>[
          if (authState.session != null)
            PzIconButton(
              icon: Icons.logout_rounded,
              tooltip: l10n.authSignOutCta,
              onPressed: () => controller.signOut(),
            ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _buildStateView(
            context: context,
            l10n: l10n,
            authState: authState,
            controller: controller,
          ),
        ],
      ),
    );
  }

  Widget _buildStateView({
    required BuildContext context,
    required AppLocalizations l10n,
    required AuthState authState,
    required AuthController controller,
  }) {
    if (authState.isBusy) {
      return PzSurface(
        child: Column(
          children: <Widget>[
            PzLoadingIndicator(message: l10n.authVerifyingTitle),
            const SizedBox(height: AppSpacing.s12),
            PzText(
              l10n.authVerifyingBody,
              variant: PzTextVariant.bodySecondary,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    switch (authState.status) {
      case AuthStatus.noRoleAssigned:
        return PzStatusView(
          kind: PzStatusKind.pending,
          title: l10n.authNoRoleTitle,
          message: l10n.authNoRoleBody,
          primaryActionLabel: l10n.a04VerifyConnectionCta,
          onPrimaryAction: () => controller.verifyCurrentSession(),
          secondaryActionLabel: l10n.authSignOutCta,
          onSecondaryAction: () => controller.signOut(),
        );
      case AuthStatus.profileInactive:
        return PzStatusView(
          kind: PzStatusKind.unauthorized,
          title: l10n.authProfileInactiveTitle,
          message: l10n.authProfileInactiveBody,
          primaryActionLabel: l10n.authSignOutCta,
          onPrimaryAction: () => controller.signOut(),
          secondaryActionLabel: l10n.a02HelpLink,
          onSecondaryAction: () => context.push(AppRoutes.authHelp),
        );
      case AuthStatus.sessionExpired:
        return PzStatusView(
          kind: PzStatusKind.warning,
          title: l10n.authSessionExpiredTitle,
          message: l10n.authSessionExpiredBody,
          primaryActionLabel: l10n.a02PrimaryCta,
          onPrimaryAction: () => controller.signInWithMicrosoft(),
          secondaryActionLabel: l10n.authSignOutCta,
          onSecondaryAction: () => controller.signOut(),
        );
      case AuthStatus.authorizationError:
      case AuthStatus.recoverableError:
        final bool isOffline = authState.failure is NetworkAuthFailure;
        return PzStatusView(
          kind: isOffline ? PzStatusKind.offline : PzStatusKind.error,
          title: l10n.authErrorTitle,
          message:
              authState.failure?.message ??
              'Ocurrió un problema inesperado durante la verificación.',
          primaryActionLabel: l10n.a04VerifyConnectionCta,
          onPrimaryAction: () => controller.verifyCurrentSession(),
          secondaryActionLabel: authState.session != null
              ? l10n.authSignOutCta
              : l10n.a04BackToLoginCta,
          onSecondaryAction: () {
            if (authState.session != null) {
              controller.signOut();
            } else {
              context.go(AppRoutes.login);
            }
          },
        );
      default:
        return PzStatusView(
          kind: PzStatusKind.info,
          title: l10n.authVerifyingTitle,
          message: 'Regresando al punto de acceso correspondiente.',
          primaryActionLabel: l10n.a04BackToLoginCta,
          onPrimaryAction: () => context.go(AppRoutes.login),
        );
    }
  }
}
