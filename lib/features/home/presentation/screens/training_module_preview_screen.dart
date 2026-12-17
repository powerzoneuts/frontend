import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone/shared/widgets/design_system.dart';

/// Vista secundaria honesta para los modulos de Rutinas y Progreso fisico
/// accesibles desde el dashboard S01 mientras se conectan en la fase dedicada.
class TrainingModulePreviewScreen extends ConsumerWidget {
  const TrainingModulePreviewScreen({required this.isProgress, super.key});

  final bool isProgress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String title = isProgress ? 'Mi progreso' : 'Rutinas';

    return PzScaffold(
      scrollable: true,
      appBar: PzTopBar(
        title: title,
        showBackButton: true,
        onBackPressed: () => context.pop(),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          PzStatusView(
            kind: PzStatusKind.pending,
            title: isProgress
                ? 'Seguimiento de progreso en preparación'
                : 'Rutinas de entrenamiento en preparación',
            message: isProgress
                ? 'Próximamente podrás visualizar la evolución de tus registros físicos no clínicos.'
                : 'Próximamente encontrarás aquí los planes y ejercicios recomendados por los entrenadores UTS.',
            primaryActionLabel: 'Volver al inicio',
            onPrimaryAction: () => context.pop(),
          ),
        ],
      ),
    );
  }
}
