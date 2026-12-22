import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone/core/security/input_sanitizers.dart';
import 'package:uts_powerzone/core/utils/spanish_date_formatter.dart';
import 'package:uts_powerzone/features/training/domain/entities/progress_models.dart';
import 'package:uts_powerzone/features/training/presentation/providers/training_providers.dart';
import 'package:uts_powerzone/features/training/presentation/viewmodels/progress_controller.dart';
import 'package:uts_powerzone/features/training/presentation/widgets/weight_evolution_chart.dart';
import 'package:uts_powerzone/shared/widgets/design_system.dart';

/// Pantalla secundaria privada `Mi progreso` (`RF-35` / `RF-36`).
///
/// Presenta evolucion cronologica neutral y registros propios sin emitir
/// diagnosticos clinicos ni mezclar peso con asistencias al gimnasio.
class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ProgressUiState state = ref.watch(progressControllerProvider);
    final ProgressController controller = ref.read(
      progressControllerProvider.notifier,
    );
    final DateTime referenceNow = ref.watch(trainingClockProvider)();

    return PzScaffold(
      scrollable: true,
      appBar: PzTopBar(
        title: 'Mi progreso',
        showBackButton: true,
        onBackPressed: () => context.pop(),
        actions: <Widget>[
          IconButton(
            tooltip: 'Actualizar progreso',
            onPressed: state.isLoading ? null : controller.refresh,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (state.successMessage != null) ...<Widget>[
            _InlineBanner(
              message: state.successMessage!,
              isError: false,
              onDismiss: controller.clearFeedback,
            ),
            const SizedBox(height: AppSpacing.s12),
          ],
          if (state.submitFailure != null) ...<Widget>[
            _InlineBanner(
              message: state.submitFailure!.message,
              isError: true,
              onDismiss: controller.clearFeedback,
            ),
            const SizedBox(height: AppSpacing.s12),
          ],
          if (state.isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.s24),
              child: PzLoadingIndicator(
                message: 'Consultando tus registros físicos...',
              ),
            )
          else if (state.isBackendPending)
            PzStatusView(
              kind: PzStatusKind.pending,
              title: 'No podemos consultar tu progreso en este momento',
              message: state.failure?.message ?? 'La integración institucional de registros físicos todavía no está disponible.',
              primaryActionLabel: 'Reintentar',
              onPrimaryAction: controller.refresh,
              secondaryActionLabel: 'Volver al inicio',
              onSecondaryAction: () => context.pop(),
            )
          else if (state.failure != null)
            PzStatusView(
              kind: PzStatusKind.error,
              title: 'No pudimos cargar tu progreso',
              message: state.failure!.message,
              primaryActionLabel: 'Reintentar',
              onPrimaryAction: controller.refresh,
            )
          else
            _buildContent(context, ref, state, controller, referenceNow),
          const SizedBox(height: AppSpacing.s24),
        ],
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    WidgetRef ref,
    ProgressUiState state,
    ProgressController controller,
    DateTime referenceNow,
  ) {
    final ProgressOverviewSnapshot overview =
        state.overview ??
        const ProgressOverviewSnapshot(records: <PhysicalProgressRecord>[]);
    final List<PhysicalProgressRecord> filteredAsc = overview
        .filterChronological(state.periodFilter, referenceNow);
    final List<PhysicalProgressRecord> filteredDesc = filteredAsc.reversed
        .toList();
    final PhysicalProgressRecord? latest = filteredDesc.isEmpty
        ? null
        : filteredDesc.first;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (overview.isDemoData) ...<Widget>[
          const Align(
            alignment: Alignment.centerLeft,
            child: PzBadge(
              label: 'Demostración · Registros ficticios',
              tone: PzBadgeTone.info,
              icon: Icons.visibility_outlined,
            ),
          ),
          const SizedBox(height: AppSpacing.s12),
        ],
        Row(
          children: <Widget>[
            Expanded(
              child: PzInfoCard(
                title: latest == null
                    ? 'Sin registro'
                    : '${latest.weightKg.toStringAsFixed(1)} kg',
                description: latest == null
                    ? 'Último peso en el periodo'
                    : SpanishDateFormatter.relativeDayLabel(
                        latest.recordedAt,
                        referenceNow,
                      ),
                icon: Icons.monitor_weight_outlined,
              ),
            ),
            const SizedBox(width: AppSpacing.s12),
            Expanded(
              child: PzInfoCard(
                title: overview.completedSessionsCount == null
                    ? '—'
                    : '${overview.completedSessionsCount} sesiones',
                description: 'Asistencias registradas',
                icon: Icons.event_available_outlined,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s12),
        PzPrimaryButton(
          label: 'Registrar progreso',
          icon: Icons.add_rounded,
          onPressed: () => _openNewRecordSheet(
            context,
            ref,
            state,
            controller,
            referenceNow,
          ),
        ),
        const SizedBox(height: AppSpacing.s16),
        Wrap(
          spacing: AppSpacing.s8,
          runSpacing: AppSpacing.s8,
          children: ProgressPeriodFilter.values.map((
            ProgressPeriodFilter filter,
          ) {
            final bool selected = state.periodFilter == filter;
            return ChoiceChip(
              label: Text(filter.label),
              selected: selected,
              onSelected: (_) => controller.setPeriodFilter(filter),
            );
          }).toList(),
        ),
        const SizedBox(height: AppSpacing.s12),
        WeightEvolutionChart(records: filteredAsc, referenceNow: referenceNow),
        const SizedBox(height: AppSpacing.s8),
        const PzText(
          'Los datos se muestran de forma informativa y neutral, sin clasificación diagnóstica.',
          variant: PzTextVariant.metadata,
        ),
        const SizedBox(height: AppSpacing.s16),
        const PzText('Histórico privado', variant: PzTextVariant.title),
        const SizedBox(height: AppSpacing.s8),
        if (filteredDesc.isEmpty)
          const PzInfoCard(
            title: 'Sin registros en este periodo',
            description:
                'Prueba cambiando el filtro o añade un nuevo registro.',
            icon: Icons.timeline_outlined,
          )
        else
          for (final PhysicalProgressRecord record in filteredDesc) ...<Widget>[
            PzSurface(
              padding: const EdgeInsets.all(AppSpacing.s16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Wrap(
                    spacing: AppSpacing.s8,
                    runSpacing: AppSpacing.s4,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      PzText(
                        '${record.weightKg.toStringAsFixed(1)} kg',
                        variant: PzTextVariant.title,
                      ),
                      PzText(
                        SpanishDateFormatter.relativeDayLabel(
                          record.recordedAt,
                          referenceNow,
                        ),
                        variant: PzTextVariant.metadata,
                      ),
                    ],
                  ),
                  if (record.waistCm != null) ...<Widget>[
                    const SizedBox(height: AppSpacing.s4),
                    PzText(
                      'Cintura: ${record.waistCm!.toStringAsFixed(1)} cm',
                      variant: PzTextVariant.bodySecondary,
                    ),
                  ],
                  if (record.note != null &&
                      record.note!.isNotEmpty) ...<Widget>[
                    const SizedBox(height: AppSpacing.s4),
                    PzText(record.note!, variant: PzTextVariant.metadata),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.s8),
          ],
      ],
    );
  }

  Future<void> _openNewRecordSheet(
    BuildContext context,
    WidgetRef ref,
    ProgressUiState initialState,
    ProgressController controller,
    DateTime referenceNow,
  ) async {
    final TextEditingController weightCtrl = TextEditingController(
      text: initialState.draft.weightText,
    );
    final TextEditingController waistCtrl = TextEditingController(
      text: initialState.draft.waistText,
    );
    final TextEditingController noteCtrl = TextEditingController(
      text: initialState.draft.noteText,
    );
    String? weightError;
    String? waistError;

    await showPzBottomSheet<void>(
      context: context,
      title: 'Registrar progreso',
      builder: (BuildContext sheetContext) => StatefulBuilder(
        builder: (BuildContext ctx, StateSetter setLocalState) {
          final ProgressUiState liveState = ref.watch(
            progressControllerProvider,
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              PzText(
                'Fecha: ${SpanishDateFormatter.relativeDayLabel(referenceNow, referenceNow)}',
                variant: PzTextVariant.metadata,
              ),
              const SizedBox(height: AppSpacing.s12),
              TextField(
                controller: weightCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: 'Peso (kg) *',
                  hintText: 'Ej. 64,2',
                  errorText: weightError,
                ),
                onChanged: (String v) {
                  controller.updateDraft(weightText: v);
                  if (weightError != null) {
                    setLocalState(() => weightError = null);
                  }
                },
              ),
              const SizedBox(height: AppSpacing.s12),
              TextField(
                controller: waistCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: 'Cintura (cm, opcional)',
                  hintText: 'Ej. 75,5',
                  errorText: waistError,
                ),
                onChanged: (String v) {
                  controller.updateDraft(waistText: v);
                  if (waistError != null) {
                    setLocalState(() => waistError = null);
                  }
                },
              ),
              const SizedBox(height: AppSpacing.s12),
              TextField(
                controller: noteCtrl,
                maxLength: 140,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Nota personal (opcional)',
                  hintText: 'Observación breve para tu historial privado',
                ),
                onChanged: (String v) => controller.updateDraft(noteText: v),
              ),
              const SizedBox(height: AppSpacing.s12),
              PzPrimaryButton(
                label: 'Guardar registro',
                icon: Icons.check_rounded,
                isLoading: liveState.isSubmitting,
                onPressed: liveState.isSubmitting
                    ? null
                    : () async {
                        final String? wErr = InputSanitizers.validateWeightKg(
                          weightCtrl.text,
                        );
                        String? waErr;
                        final String waistRaw = waistCtrl.text.trim();
                        double? parsedWaist;
                        if (waistRaw.isNotEmpty) {
                          parsedWaist = InputSanitizers.parseColombianDecimal(
                            waistRaw,
                          );
                          if (parsedWaist == null ||
                              parsedWaist < 30 ||
                              parsedWaist > 200) {
                            waErr = 'Ingresa una medida válida (30 a 200 cm).';
                          }
                        }

                        if (wErr != null || waErr != null) {
                          setLocalState(() {
                            weightError = wErr;
                            waistError = waErr;
                          });
                          return;
                        }

                        final double parsedWeight =
                            InputSanitizers.parseColombianDecimal(
                              weightCtrl.text,
                            )!;
                        final bool ok = await controller.submitRecord(
                          NewProgressRecordInput(
                            recordedAt: referenceNow,
                            weightKg: parsedWeight,
                            waistCm: parsedWaist,
                            note: noteCtrl.text.trim().isEmpty
                                ? null
                                : noteCtrl.text.trim(),
                          ),
                        );
                        if (ok && sheetContext.mounted) {
                          Navigator.of(sheetContext).pop();
                        } else if (!ok && sheetContext.mounted) {
                          Navigator.of(sheetContext).pop();
                        }
                      },
              ),
              const SizedBox(height: AppSpacing.s8),
              PzSecondaryButton(
                label: 'Cancelar',
                onPressed: () => Navigator.of(sheetContext).pop(),
              ),
            ],
          );
        },
      ),
    );

    weightCtrl.dispose();
    waistCtrl.dispose();
    noteCtrl.dispose();
  }
}

class _InlineBanner extends StatelessWidget {
  const _InlineBanner({
    required this.message,
    required this.isError,
    required this.onDismiss,
  });

  final String message;
  final bool isError;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;
    final Color bg = isError ? colors.errorContainer : colors.successContainer;
    final Color fg = isError
        ? colors.onErrorContainer
        : colors.onSuccessContainer;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.s12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Row(
        children: <Widget>[
          Icon(
            isError ? Icons.error_outline_rounded : Icons.check_circle_outline,
            color: fg,
          ),
          const SizedBox(width: AppSpacing.s8),
          Expanded(
            child: PzText(
              message,
              variant: PzTextVariant.bodySecondary,
              color: fg,
            ),
          ),
          IconButton(
            tooltip: 'Cerrar aviso',
            onPressed: onDismiss,
            icon: Icon(Icons.close_rounded, color: fg),
          ),
        ],
      ),
    );
  }
}
