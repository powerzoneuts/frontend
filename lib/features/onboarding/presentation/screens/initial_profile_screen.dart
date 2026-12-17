import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone/app/router/app_routes.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_state.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_user.dart';
import 'package:uts_powerzone/features/auth/domain/entities/user_role.dart';
import 'package:uts_powerzone/features/auth/presentation/viewmodels/auth_controller.dart';
import 'package:uts_powerzone/features/onboarding/presentation/viewmodels/onboarding_controller.dart';
import 'package:uts_powerzone/l10n/app_localizations.dart';
import 'package:uts_powerzone/shared/widgets/design_system.dart';

/// Pantalla de revision del perfil institucional inicial.
///
/// Presenta los datos sincronizados en un encabezado compacto sin duplicaciones
/// y habilita unicamente la edicion del telefono de contacto.
class InitialProfileScreen extends ConsumerStatefulWidget {
  const InitialProfileScreen({super.key});

  @override
  ConsumerState<InitialProfileScreen> createState() =>
      _InitialProfileScreenState();
}

class _InitialProfileScreenState extends ConsumerState<InitialProfileScreen> {
  late final TextEditingController _phoneController;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _phoneController = TextEditingController();
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AuthState authState = ref.watch(authControllerProvider);
    final OnboardingState onboardingState = ref.watch(
      onboardingControllerProvider,
    );
    final OnboardingController onboardingController = ref.read(
      onboardingControllerProvider.notifier,
    );
    final AuthUser? user = authState.user;

    if (!_initialized && user != null) {
      _phoneController.text = user.phone ?? '';
      _initialized = true;
    }

    if (user == null) {
      return const PzScaffold(
        body: Center(child: PzLoadingIndicator(message: 'Cargando perfil...')),
      );
    }

    final bool requiresSurvey =
        authState.activeRole == UserRole.student && !authState.surveyCompleted;

    return PzScaffold(
      scrollable: true,
      appBar: PzTopBar(
        title: l10n.profileScreenTitle,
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
        child: PzPrimaryButton(
          label: l10n.profileSaveContinueCta,
          isLoading: onboardingState.isSubmitting,
          onPressed: onboardingState.isSubmitting
              ? null
              : () async {
                  final bool ok = await onboardingController.saveInitialPhone(
                    _phoneController.text,
                  );
                  if (!ok || !context.mounted) return;
                  if (requiresSurvey) {
                    context.go(AppRoutes.onboardingSurvey);
                  } else {
                    context.go(AppRoutes.home);
                  }
                },
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          PzLinearProgress(
            value: requiresSurvey ? 2 / 3 : 1.0,
            label: requiresSurvey
                ? 'Paso 2 de 3 · Perfil institucional'
                : 'Paso 2 de 2 · Verificación de perfil',
            trailingText: requiresSurvey ? '67%' : '100%',
          ),
          const SizedBox(height: AppSpacing.s16),
          PzInstitutionalProfileHeader(
            initials: user.initials,
            fullName: user.fullName,
            email: user.email,
            footnote: l10n.profileReadOnlyNote,
            chips: <PzHeroChipItem>[
              if (authState.activeRole != null)
                PzHeroChipItem(
                  icon: Icons.verified_outlined,
                  label: authState.activeRole!.displayLabel,
                ),
              PzHeroChipItem(
                icon: user.isActive
                    ? Icons.check_circle_outline_rounded
                    : Icons.block_rounded,
                label: user.isActive ? 'Activo' : 'Inactivo',
              ),
              if (user.documentNumber != null &&
                  user.documentNumber!.isNotEmpty)
                PzHeroChipItem(
                  icon: Icons.badge_outlined,
                  label: 'Doc. ${user.documentNumber!}',
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.s20),
          PzSurface(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                PzText(
                  l10n.profileSubtitle,
                  variant: PzTextVariant.bodySecondary,
                ),
                const SizedBox(height: AppSpacing.s16),
                PzTextField(
                  label: l10n.profilePhoneLabel,
                  controller: _phoneController,
                  hintText: l10n.profilePhoneHint,
                  helperText: l10n.profilePhoneHelper,
                  prefixIcon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                ),
              ],
            ),
          ),
          if (onboardingState.errorMessage != null) ...<Widget>[
            const SizedBox(height: AppSpacing.s16),
            PzBanner(
              kind: onboardingState.isPendingBackend
                  ? PzStatusKind.pending
                  : PzStatusKind.error,
              title: onboardingState.isPendingBackend
                  ? 'Persistencia institucional pendiente'
                  : 'Revisa el teléfono ingresado',
              message: onboardingState.errorMessage,
            ),
          ],
        ],
      ),
    );
  }
}
