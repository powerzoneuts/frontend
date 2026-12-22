import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone_dashboard/app/providers/dash_providers.dart';
import 'package:uts_powerzone_dashboard/shared/widgets/dash_primitives.dart';

class DashForbiddenScreen extends ConsumerWidget {
  const DashForbiddenScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String message =
        ref.watch(dashAuthControllerProvider).message ??
        'Tu cuenta no tiene permisos autorizados para ingresar al dashboard web.';

    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: DashStatusPanel(
              icon: Icons.gpp_bad_outlined,
              tone: DashBadgeTone.error,
              title: 'Acceso denegado',
              message: message,
              actionLabel: 'Volver al inicio de sesión',
              onAction: () =>
                  ref.read(dashAuthControllerProvider.notifier).signOut(),
            ),
          ),
        ),
      ),
    );
  }
}
