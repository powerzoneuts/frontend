import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone/app/router/app_routes.dart';
import 'package:uts_powerzone/core/config/app_config.dart';
import 'package:uts_powerzone/core/config/app_config_provider.dart';
import 'package:uts_powerzone/core/constants/app_assets.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_state.dart';
import 'package:uts_powerzone/features/auth/presentation/viewmodels/auth_controller.dart';
import 'package:uts_powerzone/l10n/app_localizations.dart';
import 'package:uts_powerzone/shared/widgets/design_system.dart';

/// Pantalla inicial de autenticacion institucional exclusiva con Microsoft Entra ID
/// en composicion cinematografica a pantalla completa (Full Screen Immersive Liquid Glass).
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  bool _entered = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _entered = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppConfig config = ref.watch(appConfigProvider);
    final AuthState authState = ref.watch(authControllerProvider);
    final bool disableAnimations = MediaQuery.disableAnimationsOf(context);
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    final bool configPending =
        authState.status == AuthStatus.configurationPending;
    final bool waitingExternal =
        authState.status == AuthStatus.openingExternalAuth ||
        authState.status == AuthStatus.awaitingOAuthCallback;
    final bool showDemoBanner =
        config.demoMode && config.enableDevAuthSimulation;

    final Duration motionDuration = AppMotion.durationOf(
      context,
      duration: AppMotion.medium,
    );
    final bool reveal = disableAnimations || _entered;

    final Color topScrim = isDark
        ? AppPalette.night.withValues(alpha: 0.72)
        : AppPalette.night.withValues(alpha: 0.58);
    final Color midScrim = isDark
        ? AppPalette.forest.withValues(alpha: 0.28)
        : AppPalette.forest.withValues(alpha: 0.16);
    final Color lowerScrim = isDark
        ? AppPalette.night.withValues(alpha: 0.88)
        : AppPalette.forest.withValues(alpha: 0.78);
    final Color bottomEdge = isDark
        ? AppPalette.night.withValues(alpha: 0.96)
        : AppPalette.night.withValues(alpha: 0.88);

    final Color glassStart = isDark
        ? AppPalette.night.withValues(alpha: 0.56)
        : AppPalette.white.withValues(alpha: 0.22);
    final Color glassEnd = isDark
        ? AppPalette.forest.withValues(alpha: 0.42)
        : AppPalette.forestSecondary.withValues(alpha: 0.34);
    final Color glassBorder = isDark
        ? AppPalette.darkInk.withValues(alpha: 0.24)
        : AppPalette.cream.withValues(alpha: 0.36);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppPalette.night,
        body: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            Positioned.fill(
              child: Image.asset(
                AppAssets.gymLoginHero,
                fit: BoxFit.cover,
                alignment: const Alignment(0.32, -0.08),
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const <double>[0.0, 0.34, 0.68, 1.0],
                      colors: <Color>[
                        topScrim,
                        midScrim,
                        lowerScrim,
                        bottomEdge,
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SafeArea(
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  final bool compact = constraints.maxHeight < 680;

                  return SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      AppSpacing.screenHorizontal,
                      compact ? AppSpacing.s12 : AppSpacing.s20,
                      AppSpacing.screenHorizontal,
                      AppSpacing.s16,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: (constraints.maxHeight - AppSpacing.s32)
                            .clamp(0, double.infinity),
                      ),
                      child: IntrinsicHeight(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            // Zona superior: demo pill opcional + identidad UTS POWER ZONE
                            if (showDemoBanner) ...<Widget>[
                              _ImmersiveDemoPill(label: l10n.demoModeBanner),
                              const SizedBox(height: AppSpacing.s12),
                            ],
                            PzBrandMark(
                              invertOnHero: true,
                              subtitle: l10n.appInstitutionSubtitle,
                            ),
                            const Spacer(),
                            SizedBox(
                              height: compact ? AppSpacing.s24 : AppSpacing.s40,
                            ),
                            // Zona central: identidad deportiva y titulo de alto impacto
                            AnimatedOpacity(
                              opacity: reveal ? 1 : 0,
                              duration: motionDuration,
                              curve: AppMotion.standardCurve,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.s12,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppPalette.cream.withValues(
                                        alpha: 0.14,
                                      ),
                                      borderRadius: BorderRadius.circular(
                                        AppSpacing.radiusPill,
                                      ),
                                      border: Border.all(
                                        color: AppPalette.cream.withValues(
                                          alpha: 0.36,
                                        ),
                                      ),
                                    ),
                                    child: const PzText(
                                      'GIMNASIO INSTITUCIONAL UTS',
                                      variant: PzTextVariant.eyebrow,
                                      color: AppPalette.cream,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.s12),
                                  PzText(
                                    l10n.welcomeHeadline,
                                    variant: PzTextVariant.display,
                                    color: AppPalette.smokeWhite,
                                  ),
                                  const SizedBox(height: AppSpacing.s8),
                                  PzText(
                                    'Entrenamiento, acceso y horarios en un solo lugar.',
                                    variant: PzTextVariant.body,
                                    color: AppPalette.smokeWhite.withValues(
                                      alpha: 0.88,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(
                              height: compact ? AppSpacing.s16 : AppSpacing.s24,
                            ),
                            // Zona inferior: panel Liquid Glass y fila compacta de ayuda/privacidad
                            AnimatedSlide(
                              offset: reveal
                                  ? Offset.zero
                                  : const Offset(0, 0.04),
                              duration: motionDuration,
                              curve: AppMotion.emphasizedCurve,
                              child: AnimatedOpacity(
                                opacity: reveal ? 1 : 0,
                                duration: motionDuration,
                                curve: AppMotion.standardCurve,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: <Widget>[
                                    PzGlassSurface(
                                      variant: PzGlassVariant.elevated,
                                      enableBlur: !disableAnimations,
                                      borderRadius: AppSpacing.radiusXl,
                                      fillStartOverride: glassStart,
                                      fillEndOverride: glassEnd,
                                      borderColorOverride: glassBorder,
                                      specularColorOverride: AppPalette.cream
                                          .withValues(alpha: 0.65),
                                      solidFillColorOverride: AppPalette.night,
                                      padding: const EdgeInsets.all(
                                        AppSpacing.s20,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: <Widget>[
                                          const PzText(
                                            'Acceso institucional',
                                            variant: PzTextVariant.title,
                                            color: AppPalette.smokeWhite,
                                          ),
                                          const SizedBox(height: 2),
                                          PzText(
                                            'Cuenta Microsoft UTS (@correo.uts.edu.co / @uts.edu.co)',
                                            variant: PzTextVariant.metadata,
                                            color: AppPalette.smokeWhite
                                                .withValues(alpha: 0.82),
                                          ),
                                          if (configPending) ...<Widget>[
                                            const SizedBox(
                                              height: AppSpacing.s12,
                                            ),
                                            _CompactGlassStatusNote(
                                              icon: Icons.schedule_rounded,
                                              title:
                                                  l10n.authConfigPendingTitle,
                                              message:
                                                  l10n.authConfigPendingBody,
                                              accentColor: AppPalette.cream,
                                            ),
                                          ] else if (authState.failure !=
                                              null) ...<Widget>[
                                            const SizedBox(
                                              height: AppSpacing.s12,
                                            ),
                                            _CompactGlassStatusNote(
                                              icon: Icons.error_outline_rounded,
                                              title: l10n.authErrorTitle,
                                              message:
                                                  authState.failure!.message,
                                              accentColor: AppPalette.darkError,
                                            ),
                                          ] else if (waitingExternal) ...<
                                            Widget
                                          >[
                                            const SizedBox(
                                              height: AppSpacing.s12,
                                            ),
                                            const _CompactGlassStatusNote(
                                              icon: Icons.open_in_new_rounded,
                                              title: 'Autenticación externa en curso',
                                              message: 'Completa el ingreso en el navegador y vuelve a PowerZone.',
                                              accentColor:
                                                  AppPalette.digitalBlue,
                                            ),
                                          ],
                                          const SizedBox(
                                            height: AppSpacing.s16,
                                          ),
                                          _MicrosoftPrimaryCta(
                                            label: l10n.a02PrimaryCta,
                                            isLoading: authState.isBusy,
                                            onPressed: authState.isBusy
                                                ? null
                                                : () => ref
                                                      .read(
                                                        authControllerProvider
                                                            .notifier,
                                                      )
                                                      .signInWithMicrosoft(),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.s12),
                                    Wrap(
                                      alignment: WrapAlignment.center,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      spacing: AppSpacing.s4,
                                      runSpacing: AppSpacing.s4,
                                      children: <Widget>[
                                        _CompactFooterLink(
                                          label: 'Ayuda de acceso',
                                          onPressed: () =>
                                              _showAccessHelpSheet(context),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: AppSpacing.s4,
                                          ),
                                          child: Text(
                                            '·',
                                            style: TextStyle(
                                              color: AppPalette.cream
                                                  .withValues(alpha: 0.65),
                                              fontWeight: FontWeight.w700,
                                              fontSize: 16,
                                            ),
                                          ),
                                        ),
                                        _CompactFooterLink(
                                          label: 'Privacidad',
                                          semanticLabel: l10n.a01InfoLink,
                                          onPressed: () =>
                                              _showPrivacyDialog(context, l10n),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showPrivacyDialog(BuildContext context, AppLocalizations l10n) {
    showPzDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) => PzDialog(
        title: l10n.a01InfoModalTitle,
        message: l10n.a01InfoModalBody,
        icon: Icons.verified_user_outlined,
        primaryLabel: 'Entendido',
      ),
    );
  }

  void _showAccessHelpSheet(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    showPzBottomSheet<void>(
      context: context,
      title: 'Ayuda de acceso',
      subtitle:
          'Opciones institucionales disponibles para ingresar con Microsoft.',
      useGlass: true,
      builder: (BuildContext sheetContext) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _HelpSheetActionTile(
            icon: Icons.person_add_alt_1_outlined,
            title: l10n.a02FirstAccessLink,
            subtitle: 'Conoce cómo funciona tu primer ingreso con cuenta UTS.',
            onTap: () {
              Navigator.of(sheetContext).pop();
              if (context.mounted) context.push(AppRoutes.firstAccess);
            },
          ),
          const SizedBox(height: AppSpacing.s12),
          _HelpSheetActionTile(
            icon: Icons.lock_person_outlined,
            title: 'Problemas con mi cuenta institucional',
            subtitle:
                'Gestión de contraseña Microsoft, bloqueos o verificación.',
            onTap: () {
              Navigator.of(sheetContext).pop();
              if (context.mounted) context.push(AppRoutes.authHelp);
            },
          ),
          const SizedBox(height: AppSpacing.s12),
          _HelpSheetActionTile(
            icon: Icons.support_agent_outlined,
            title: 'Soporte institucional',
            subtitle: l10n.a04InactiveBody,
            onTap: () {
              Navigator.of(sheetContext).pop();
              if (context.mounted) context.push(AppRoutes.authHelp);
            },
          ),
        ],
      ),
    );
  }
}

class _ImmersiveDemoPill extends StatelessWidget {
  const _ImmersiveDemoPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s12,
          vertical: 6,
        ),
        decoration: BoxDecoration(
          color: AppPalette.digitalBlue.withValues(alpha: 0.22),
          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
          border: Border.all(
            color: AppPalette.digitalBlue.withValues(alpha: 0.45),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(
              Icons.visibility_outlined,
              size: 15,
              color: AppPalette.smokeWhite,
            ),
            const SizedBox(width: AppSpacing.s8),
            Flexible(
              child: PzText(
                label,
                variant: PzTextVariant.metadata,
                color: AppPalette.smokeWhite,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CompactGlassStatusNote extends StatelessWidget {
  const _CompactGlassStatusNote({
    required this.icon,
    required this.title,
    required this.message,
    required this.accentColor,
  });

  final IconData icon;
  final String title;
  final String message;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s12,
        vertical: AppSpacing.s8 + 2,
      ),
      decoration: BoxDecoration(
        color: AppPalette.night.withValues(alpha: 0.48),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: accentColor.withValues(alpha: 0.48)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(icon, size: 17, color: accentColor),
          ),
          const SizedBox(width: AppSpacing.s8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                PzText(
                  title,
                  variant: PzTextVariant.label,
                  color: AppPalette.smokeWhite,
                ),
                const SizedBox(height: 2),
                PzText(
                  message,
                  variant: PzTextVariant.metadata,
                  color: AppPalette.smokeWhite.withValues(alpha: 0.82),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MicrosoftPrimaryCta extends StatefulWidget {
  const _MicrosoftPrimaryCta({
    required this.label,
    required this.isLoading,
    required this.onPressed,
  });

  final String label;
  final bool isLoading;
  final VoidCallback? onPressed;

  @override
  State<_MicrosoftPrimaryCta> createState() => _MicrosoftPrimaryCtaState();
}

class _MicrosoftPrimaryCtaState extends State<_MicrosoftPrimaryCta> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final bool enabled = widget.onPressed != null && !widget.isLoading;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final Duration duration = AppMotion.durationOf(
      context,
      duration: AppMotion.fast,
    );

    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      child: AnimatedScale(
        scale: _pressed && enabled ? 0.98 : 1.0,
        duration: duration,
        curve: AppMotion.standardCurve,
        child: Material(
          color: enabled
              ? AppPalette.smokeWhite
              : AppPalette.smokeWhite.withValues(alpha: 0.65),
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          elevation: 0,
          child: InkWell(
            onTap: enabled
                ? () {
                    HapticFeedback.lightImpact();
                    widget.onPressed!();
                  }
                : null,
            onHighlightChanged: (bool value) =>
                setState(() => _pressed = value),
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppSpacing.primaryButtonHeight + 2,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s20,
                  vertical: AppSpacing.s12,
                ),
                child: widget.isLoading
                    ? const Center(
                        child: SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.4,
                            color: AppPalette.forest,
                          ),
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          const PzMicrosoftLogo(size: 20),
                          const SizedBox(width: AppSpacing.s12),
                          Flexible(
                            child: Text(
                              widget.label,
                              textAlign: TextAlign.center,
                              style: textTheme.labelLarge?.copyWith(
                                color: AppPalette.ink,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CompactFooterLink extends StatelessWidget {
  const _CompactFooterLink({
    required this.label,
    required this.onPressed,
    this.semanticLabel,
  });

  final String label;
  final String? semanticLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel ?? label,
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: AppPalette.smokeWhite,
          minimumSize: const Size(
            AppSpacing.minTouchTarget,
            AppSpacing.minTouchTarget,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s12,
            vertical: AppSpacing.s8,
          ),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: AppPalette.smokeWhite.withValues(alpha: 0.92),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _HelpSheetActionTile extends StatelessWidget {
  const _HelpSheetActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;

    return Semantics(
      button: true,
      label: '$title. $subtitle',
      child: Material(
        color: colors.surfaceSubtle,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.s16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              border: Border.all(color: colors.border),
            ),
            child: Row(
              children: <Widget>[
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(AppSpacing.s12),
                  ),
                  child: Icon(icon, size: 20, color: colors.brandHighlight),
                ),
                const SizedBox(width: AppSpacing.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      PzText(title, variant: PzTextVariant.label),
                      const SizedBox(height: 2),
                      PzText(subtitle, variant: PzTextVariant.bodySecondary),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.s8),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: colors.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
