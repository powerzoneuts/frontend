import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone/app/router/app_routes.dart';
import 'package:uts_powerzone/core/security/input_sanitizers.dart';
import 'package:uts_powerzone/core/theme/theme_mode_provider.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_state.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_user.dart';
import 'package:uts_powerzone/features/auth/presentation/viewmodels/auth_controller.dart';
import 'package:uts_powerzone/features/onboarding/presentation/viewmodels/onboarding_controller.dart';
import 'package:uts_powerzone/l10n/app_localizations.dart';
import 'package:uts_powerzone/shared/widgets/design_system.dart';

/// Destino permanente `Perfil` con datos institucionales verificados,
/// edicion de telefono (segun ambiente), preferencias de avisos, apariencia y
/// cierre de sesion seguro.
class ProfileTabScreen extends ConsumerStatefulWidget {
  const ProfileTabScreen({super.key});

  @override
  ConsumerState<ProfileTabScreen> createState() => _ProfileTabScreenState();
}

class _ProfileTabScreenState extends ConsumerState<ProfileTabScreen> {
  String? _demoPhoneOverride;
  String? _phoneFeedback;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AuthState authState = ref.watch(authControllerProvider);
    final AuthUser? user = authState.user;
    final ThemeMode themeMode = ref.watch(themeModeProvider);
    final bool reduceTransparency = ref.watch(reduceTransparencyProvider);
    final String effectivePhone = _demoPhoneOverride ?? (user?.phone ?? '');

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
                      if (effectivePhone.isNotEmpty)
                        PzHeroChipItem(
                          icon: Icons.phone_outlined,
                          label: 'Tel. $effectivePhone',
                        ),
                    ],
                  ),
                const SizedBox(height: AppSpacing.s16),
                if (_phoneFeedback != null) ...<Widget>[
                  PzInfoCard(
                    title: _phoneFeedback!,
                    description: authState.isSimulated
                        ? 'Actualización ficticia en memoria de esta sesión.'
                        : 'Tu información institucional no fue alterada.',
                    icon: Icons.info_outline_rounded,
                  ),
                  const SizedBox(height: AppSpacing.s12),
                ],
                if (user != null) ...<Widget>[
                  PzActionCard(
                    title: 'Teléfono de contacto',
                    subtitle: effectivePhone.isEmpty
                        ? 'Sin teléfono registrado · Pulsa para añadir'
                        : '$effectivePhone · Único campo editable del perfil',
                    icon: Icons.phone_outlined,
                    onTap: () => _openEditPhoneSheet(
                      context,
                      currentPhone: effectivePhone,
                      isSimulated: authState.isSimulated,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s12),
                ],
                PzActionCard(
                  title: 'Preferencias de avisos',
                  subtitle: 'Configura categorías de notificación y permiso del dispositivo.',
                  icon: Icons.notifications_outlined,
                  onTap: () => context.push(AppRoutes.notificationPreferences),
                ),
                const SizedBox(height: AppSpacing.s12),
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
                const SizedBox(height: AppSpacing.s12),
                PzActionCard(
                  title: 'Ayuda para ingresar',
                  subtitle:
                      'Soporte con tu cuenta institucional Microsoft 365.',
                  icon: Icons.help_outline_rounded,
                  onTap: () => context.push(AppRoutes.authHelp),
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
                      setState(() {
                        _demoPhoneOverride = null;
                        _phoneFeedback = null;
                      });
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

  Future<void> _openEditPhoneSheet(
    BuildContext context, {
    required String currentPhone,
    required bool isSimulated,
  }) async {
    final TextEditingController phoneCtrl = TextEditingController(
      text: currentPhone,
    );
    String? phoneError;

    await showPzBottomSheet<void>(
      context: context,
      title: 'Editar teléfono',
      builder: (BuildContext sheetContext) => StatefulBuilder(
        builder: (BuildContext ctx, StateSetter setLocalState) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const PzText(
              'El nombre, correo institucional y rol son de solo lectura y provienen de tu cuenta UTS.',
              variant: PzTextVariant.bodySecondary,
            ),
            const SizedBox(height: AppSpacing.s12),
            TextField(
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: 'Teléfono de contacto',
                hintText: 'Ej. 3001234567',
                errorText: phoneError,
              ),
              onChanged: (_) {
                if (phoneError != null) {
                  setLocalState(() => phoneError = null);
                }
              },
            ),
            const SizedBox(height: AppSpacing.s16),
            PzPrimaryButton(
              label: 'Guardar teléfono',
              icon: Icons.check_rounded,
              onPressed: () {
                final String? err = InputSanitizers.validatePhone(
                  phoneCtrl.text,
                );
                if (err != null) {
                  setLocalState(() => phoneError = err);
                  return;
                }
                final String cleaned = phoneCtrl.text.trim();
                Navigator.of(sheetContext).pop();
                if (!mounted) return;
                if (isSimulated) {
                  setState(() {
                    _demoPhoneOverride = cleaned;
                    _phoneFeedback = 'Teléfono actualizado (demo): $cleaned';
                  });
                } else {
                  setState(() {
                    _phoneFeedback = 'No es posible guardar cambios del perfil hasta completar la integración institucional.';
                  });
                }
              },
            ),
            const SizedBox(height: AppSpacing.s8),
            PzSecondaryButton(
              label: 'Cancelar',
              onPressed: () => Navigator.of(sheetContext).pop(),
            ),
          ],
        ),
      ),
    );

    phoneCtrl.dispose();
  }
}
