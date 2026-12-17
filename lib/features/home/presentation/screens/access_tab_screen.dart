import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone/app/router/app_routes.dart';
import 'package:uts_powerzone/l10n/app_localizations.dart';
import 'package:uts_powerzone/shared/widgets/design_system.dart';

/// Destino permanente `Acceso` preparado para evolucionar con el modulo QR
/// dinamico y validacion de ubicacion en sede (S02-S04).
class AccessTabScreen extends ConsumerWidget {
  const AccessTabScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        PzTopBar(title: l10n.navAccess),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenHorizontal,
              AppSpacing.s16,
              AppSpacing.screenHorizontal,
              112,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const PzStatusCard(
                  kind: PzStatusKind.pending,
                  statusLabel: 'En preparación',
                  title: 'Control de ingreso por QR dinámico',
                  description: 'El código QR institucional y la comprobación de ubicación en el campus se habilitarán en el módulo de Acceso. Nunca se genera un QR simulado como válido.',
                ),
                const SizedBox(height: AppSpacing.s16),
                const PzInfoCard(
                  title: 'Lectura de alto contraste',
                  description: 'Al activarse este módulo, tu código QR se presentará sobre superficie sólida de alto contraste para facilitar la validación en portería del gimnasio.',
                  icon: Icons.qr_code_scanner_rounded,
                ),
                const SizedBox(height: AppSpacing.s20),
                PzSecondaryButton(
                  label: 'Volver a Inicio',
                  icon: Icons.home_outlined,
                  onPressed: () => context.go(AppRoutes.home),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
