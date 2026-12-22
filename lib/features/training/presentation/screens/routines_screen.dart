import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone/features/training/domain/entities/routine_models.dart';
import 'package:uts_powerzone/features/training/presentation/viewmodels/routines_controller.dart';
import 'package:uts_powerzone/shared/widgets/design_system.dart';

/// Pantalla secundaria `Mi rutina` (`RF-34`).
///
/// Solo muestra el plan y ejercicios provenientes del repositorio autorizado
/// (o fixture `DEV Demo`). No genera rutinas ni realiza prescripciones locales.
class RoutinesScreen extends ConsumerWidget {
  const RoutinesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final RoutinesUiState state = ref.watch(routinesControllerProvider);
    final RoutinesController controller = ref.read(
      routinesControllerProvider.notifier,
    );

    return PzScaffold(
      scrollable: true,
      appBar: PzTopBar(
        title: 'Mi rutina',
        showBackButton: true,
        onBackPressed: () => context.pop(),
        actions: <Widget>[
          IconButton(
            tooltip: 'Actualizar rutina',
            onPressed: state.isLoading ? null : controller.refresh,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (state.isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.s24),
              child: PzLoadingIndicator(
                message: 'Consultando tu plan asignado...',
              ),
            )
          else if (state.isBackendPending)
            PzStatusView(
              kind: PzStatusKind.pending,
              title: 'No podemos consultar tu rutina en este momento',
              message: state.failure?.message ?? 'La integración con el módulo de entrenadores todavía no está disponible.',
              primaryActionLabel: 'Reintentar',
              onPrimaryAction: controller.refresh,
              secondaryActionLabel: 'Volver al inicio',
              onSecondaryAction: () => context.pop(),
            )
          else if (state.failure != null)
            PzStatusView(
              kind: PzStatusKind.error,
              title: 'No pudimos cargar tu rutina',
              message: state.failure!.message,
              primaryActionLabel: 'Reintentar',
              onPrimaryAction: controller.refresh,
            )
          else if (state.plan == null)
            PzStatusView(
              kind: PzStatusKind.empty,
              title: 'Sin rutina disponible',
              message: 'Cuando un entrenador te asigne un plan diario aparecerá en esta vista.',
              primaryActionLabel: 'Actualizar',
              onPrimaryAction: controller.refresh,
            )
          else
            _buildPlanContent(context, state.plan!, controller),
          const SizedBox(height: AppSpacing.s24),
        ],
      ),
    );
  }

  Widget _buildPlanContent(
    BuildContext context,
    DailyRoutinePlan plan,
    RoutinesController controller,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Wrap(
          spacing: AppSpacing.s8,
          runSpacing: AppSpacing.s8,
          children: <Widget>[
            PzBadge(
              label: plan.dayLabel,
              tone: PzBadgeTone.neutral,
              icon: Icons.calendar_today_outlined,
            ),
            if (plan.wasRecentlyUpdated)
              const PzBadge(
                label: 'Plan actualizado',
                tone: PzBadgeTone.success,
                icon: Icons.update_rounded,
              ),
            if (plan.isDemoData)
              const PzBadge(
                label: 'Demostración · Plan ficticio',
                tone: PzBadgeTone.info,
                icon: Icons.visibility_outlined,
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.s12),
        if (plan.status == RoutineDayStatus.restDay)
          PzStatusView(
            kind: PzStatusKind.info,
            title: plan.title ?? 'Día de descanso',
            message:
                plan.statusMessage ??
                'Hoy no tienes ejercicios programados según tu plan.',
            primaryActionLabel: 'Actualizar',
            onPrimaryAction: controller.refresh,
          )
        else if (plan.status == RoutineDayStatus.notAssigned)
          PzStatusView(
            kind: PzStatusKind.empty,
            title: 'Rutina no asignada',
            message:
                plan.statusMessage ??
                'Aún no tienes una rutina asignada por un entrenador.',
            primaryActionLabel: 'Actualizar',
            onPrimaryAction: controller.refresh,
          )
        else if (plan.status == RoutineDayStatus.emptyPlan ||
            plan.exercises.isEmpty)
          PzStatusView(
            kind: PzStatusKind.empty,
            title: plan.title ?? 'Plan sin ejercicios',
            message:
                plan.statusMessage ??
                'Tu plan todavía no tiene ejercicios cargados para hoy.',
            primaryActionLabel: 'Actualizar',
            onPrimaryAction: controller.refresh,
          )
        else ...<Widget>[
          PzSurface(
            padding: const EdgeInsets.all(AppSpacing.s16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                PzText(
                  plan.title ?? 'Rutina del día',
                  variant: PzTextVariant.headline,
                ),
                if (plan.objectiveLabel != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.s4),
                  PzText(
                    plan.objectiveLabel!,
                    variant: PzTextVariant.bodySecondary,
                  ),
                ],
                const SizedBox(height: AppSpacing.s12),
                Wrap(
                  spacing: AppSpacing.s8,
                  runSpacing: AppSpacing.s8,
                  children: <Widget>[
                    if (plan.trainerName != null)
                      PzBadge(
                        label: plan.trainerName!,
                        tone: PzBadgeTone.neutral,
                        icon: Icons.person_outline_rounded,
                      ),
                    if (plan.estimatedDurationLabel != null)
                      PzBadge(
                        label: plan.estimatedDurationLabel!,
                        tone: PzBadgeTone.neutral,
                        icon: Icons.schedule_outlined,
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s16),
          PzText(
            'Ejercicios (${plan.exercises.length})',
            variant: PzTextVariant.title,
          ),
          const SizedBox(height: AppSpacing.s8),
          for (final ExerciseItem item in plan.exercises) ...<Widget>[
            _ExerciseCard(
              exercise: item,
              isDemoData: plan.isDemoData,
              onInspect: () =>
                  _openExerciseSheet(context, item, plan.isDemoData),
            ),
            const SizedBox(height: AppSpacing.s12),
          ],
          const PzText(
            'Consultar esta rutina no registra una asistencia ni marca ejercicios como completados.',
            variant: PzTextVariant.metadata,
          ),
        ],
      ],
    );
  }

  Future<void> _openExerciseSheet(
    BuildContext context,
    ExerciseItem exercise,
    bool isDemoData,
  ) async {
    await showPzBottomSheet<void>(
      context: context,
      title: exercise.name,
      builder: (BuildContext sheetContext) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s8,
            children: <Widget>[
              PzBadge(label: exercise.muscleGroup, tone: PzBadgeTone.info),
              PzBadge(label: exercise.setsRepsLabel, tone: PzBadgeTone.success),
              if (exercise.restLabel != null)
                PzBadge(label: exercise.restLabel!, tone: PzBadgeTone.neutral),
              if (isDemoData)
                const PzBadge(label: 'Demo', tone: PzBadgeTone.warning),
            ],
          ),
          if (exercise.equipmentLabel != null) ...<Widget>[
            const SizedBox(height: AppSpacing.s12),
            PzInfoCard(
              title: 'Equipamiento',
              description: exercise.equipmentLabel!,
              icon: Icons.fitness_center_rounded,
            ),
          ],
          if (exercise.description != null) ...<Widget>[
            const SizedBox(height: AppSpacing.s12),
            const PzText('Indicación del plan', variant: PzTextVariant.label),
            const SizedBox(height: AppSpacing.s4),
            PzText(exercise.description!, variant: PzTextVariant.bodySecondary),
          ],
          if (exercise.trainerNotes != null) ...<Widget>[
            const SizedBox(height: AppSpacing.s12),
            const PzText('Notas', variant: PzTextVariant.label),
            const SizedBox(height: AppSpacing.s4),
            PzText(
              exercise.trainerNotes!,
              variant: PzTextVariant.bodySecondary,
            ),
          ],
          const SizedBox(height: AppSpacing.s16),
          PzPrimaryButton(
            label: 'Cerrar',
            onPressed: () => Navigator.of(sheetContext).pop(),
          ),
        ],
      ),
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({
    required this.exercise,
    required this.isDemoData,
    required this.onInspect,
  });

  final ExerciseItem exercise;
  final bool isDemoData;
  final VoidCallback onInspect;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;
    return PzSurface(
      padding: const EdgeInsets.all(AppSpacing.s16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: colors.surfaceWarm,
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            ),
            child: Icon(
              Icons.fitness_center_rounded,
              color: colors.onSurfaceWarm,
              size: 22,
            ),
          ),
          const SizedBox(width: AppSpacing.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                PzText(exercise.name, variant: PzTextVariant.title),
                const SizedBox(height: AppSpacing.s4),
                PzText(
                  '${exercise.muscleGroup} · ${exercise.setsRepsLabel}',
                  variant: PzTextVariant.bodySecondary,
                ),
                if (exercise.restLabel != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.s4),
                  PzText(exercise.restLabel!, variant: PzTextVariant.metadata),
                ],
                const SizedBox(height: AppSpacing.s8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: PzTertiaryButton(
                    label: 'Ver ejercicio',
                    icon: Icons.open_in_new_rounded,
                    onPressed: onInspect,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
