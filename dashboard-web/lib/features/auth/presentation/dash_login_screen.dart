import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone_dashboard/app/providers/dash_providers.dart';
import 'package:uts_powerzone_dashboard/app/theme/dash_colors.dart';
import 'package:uts_powerzone_dashboard/features/auth/domain/dash_auth_models.dart';

class DashLoginScreen extends ConsumerWidget {
  const DashLoginScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DashAuthState auth = ref.watch(dashAuthControllerProvider);
    final bool isPending = auth.status == DashAuthStatus.configurationPending;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Image.asset(
            'assets/images/gym_login_hero.jpg',
            fit: BoxFit.cover,
            alignment: Alignment.center,
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: <Color>[
                  Color(0xE60D221C),
                  Color(0xCC0D221C),
                  Color(0x99102E27),
                ],
              ),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final bool wide = constraints.maxWidth >= 860;
                return Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1020),
                      child: wide
                          ? Row(
                              children: <Widget>[
                                Expanded(child: _buildBrandCopy()),
                                const SizedBox(width: 48),
                                SizedBox(
                                  width: 420,
                                  child: _buildGlassCard(
                                    context,
                                    ref,
                                    auth,
                                    isPending,
                                  ),
                                ),
                              ],
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                _buildBrandCopy(),
                                const SizedBox(height: 28),
                                _buildGlassCard(context, ref, auth, isPending),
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
    );
  }

  Widget _buildBrandCopy() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: DashPalette.forest,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
              ),
              child: const Text(
                'UTS',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'UTS POWER ZONE',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'Unidades Tecnológicas de Santander',
                  style: TextStyle(
                    fontFamily: 'DM Sans',
                    fontSize: 12,
                    color: Color(0xFFDCE4DC),
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 28),
        const Text(
          'Panel operativo para entrenadores y administración',
          style: TextStyle(
            fontFamily: 'Manrope',
            fontSize: 36,
            fontWeight: FontWeight.w800,
            height: 1.15,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Gestiona aforo, franjas, reservas, rutinas y comunicados desde una única consola institucional.',
          style: TextStyle(
            fontFamily: 'DM Sans',
            fontSize: 16,
            height: 1.45,
            color: Color(0xFFDCE4DC),
          ),
        ),
      ],
    );
  }

  Widget _buildGlassCard(
    BuildContext context,
    WidgetRef ref,
    DashAuthState auth,
    bool isPending,
  ) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: const Color(0xFF122822).withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Text(
                'Acceso institucional',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Inicia sesión exclusivamente con tu cuenta Microsoft Entra ID autorizada.',
                style: TextStyle(
                  fontFamily: 'DM Sans',
                  fontSize: 14,
                  color: Color(0xFFDCE4DC),
                ),
              ),
              const SizedBox(height: 18),
              if (auth.isDemo) ...<Widget>[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: DashPalette.digitalBlue.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: DashPalette.digitalBlue.withValues(alpha: 0.4),
                    ),
                  ),
                  child: const Row(
                    children: <Widget>[
                      Icon(
                        Icons.visibility_outlined,
                        color: Colors.white,
                        size: 16,
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Entorno de demostración aislado (sin datos reales).',
                          style: TextStyle(fontSize: 12, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ] else if (isPending) ...<Widget>[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.18),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Icon(
                        Icons.schedule_rounded,
                        color: Color(0xFFF1E7D2),
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          auth.message ??
                              'Integración institucional pendiente.',
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFFF1E7D2),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
              SizedBox(
                height: 52,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: DashPalette.ink,
                    disabledBackgroundColor: Colors.white.withValues(
                      alpha: 0.16,
                    ),
                    disabledForegroundColor: Colors.white.withValues(
                      alpha: 0.78,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: isPending
                      ? null
                      : () => ref
                            .read(dashAuthControllerProvider.notifier)
                            .signInWithMicrosoft(),
                  icon: const Icon(Icons.window_rounded, size: 20),
                  label: const Text(
                    'Continuar con Microsoft',
                    style: TextStyle(
                      fontFamily: 'DM Sans',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Acceso exclusivo para personal con rol Entrenador o Administrador verificado.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Color(0xFFB5C6BA)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
