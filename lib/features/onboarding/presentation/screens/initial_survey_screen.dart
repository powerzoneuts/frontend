import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone/app/router/app_routes.dart';
import 'package:uts_powerzone/core/security/input_sanitizers.dart';
import 'package:uts_powerzone/features/auth/presentation/viewmodels/auth_controller.dart';
import 'package:uts_powerzone/features/onboarding/domain/entities/initial_survey.dart';
import 'package:uts_powerzone/features/onboarding/presentation/viewmodels/onboarding_controller.dart';
import 'package:uts_powerzone/l10n/app_localizations.dart';
import 'package:uts_powerzone/shared/widgets/design_system.dart';

/// Encuesta inicial deportiva del estudiante en cinco pasos guiados.
class InitialSurveyScreen extends ConsumerStatefulWidget {
  const InitialSurveyScreen({super.key});

  @override
  ConsumerState<InitialSurveyScreen> createState() =>
      _InitialSurveyScreenState();
}

class _InitialSurveyScreenState extends ConsumerState<InitialSurveyScreen> {
  late final TextEditingController _weightController;
  late final TextEditingController _heightController;

  @override
  void initState() {
    super.initState();
    final InitialSurveyDraft draft = ref
        .read(onboardingControllerProvider)
        .draft;
    _weightController = TextEditingController(
      text: draft.weightKg?.toString() ?? '',
    );
    _heightController = TextEditingController(
      text: draft.heightCm?.toString() ?? '',
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(
          ref.read(onboardingControllerProvider.notifier).loadSurveyCatalog(),
        );
      }
    });
  }

  @override
  void dispose() {
    _weightController.dispose();
    _heightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OnboardingState state = ref.watch(onboardingControllerProvider);
    final OnboardingController controller = ref.read(
      onboardingControllerProvider.notifier,
    );
    final int step = state.currentQuestionIndex;
    const int total = InitialSurveyDraft.maxQuestions;

    return PzScaffold(
      scrollable: true,
      appBar: PzTopBar(
        title: l10n.surveyScreenTitle,
        showBackButton: step == 0,
        onBackPressed: step == 0
            ? () => context.go(AppRoutes.onboardingProfile)
            : null,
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
        child: Row(
          children: <Widget>[
            if (step > 0) ...<Widget>[
              Expanded(
                child: PzSecondaryButton(
                  label: l10n.surveyPreviousCta,
                  onPressed: state.isSubmitting
                      ? null
                      : controller.previousQuestion,
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
            ],
            Expanded(
              child: PzPrimaryButton(
                label: step == total - 1
                    ? l10n.surveySubmitCta
                    : l10n.surveyNextCta,
                isLoading: state.isSubmitting,
                onPressed: state.isLoading || state.isSubmitting
                    ? null
                    : () async {
                        if (step == 3) {
                          final bool valid = controller.updateBodyMeasures(
                            rawWeight: _weightController.text,
                            rawHeightCm: _heightController.text,
                          );
                          if (!valid) return;
                        }
                        if (step < total - 1) {
                          controller.nextQuestion();
                          return;
                        }
                        final bool ok = await controller.submitSurvey();
                        if (ok && context.mounted) {
                          context.go(AppRoutes.onboardingComplete);
                        }
                      },
              ),
            ),
          ],
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _SegmentedStepBar(
            currentStep: step,
            totalSteps: total,
            label: 'Pregunta ${step + 1} de $total',
            subtitle: l10n.surveySkipUnavailableNote,
          ),
          const SizedBox(height: AppSpacing.s20),
          if (state.isLoading)
            const PzSkeletonCard()
          else
            _buildQuestionBody(state: state, controller: controller),
          if (state.errorMessage != null) ...<Widget>[
            const SizedBox(height: AppSpacing.s16),
            PzBanner(
              kind: state.isPendingBackend
                  ? PzStatusKind.pending
                  : PzStatusKind.error,
              title: state.isPendingBackend
                  ? 'Persistencia institucional pendiente'
                  : 'Revisa tu respuesta',
              message: state.errorMessage,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildQuestionBody({
    required OnboardingState state,
    required OnboardingController controller,
  }) {
    final InitialSurveyDraft draft = state.draft;

    switch (state.currentQuestionIndex) {
      case 0:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const PzText(
              '¿Qué te gustaría lograr con tu entrenamiento?',
              variant: PzTextVariant.headline,
            ),
            const SizedBox(height: AppSpacing.s4),
            const PzText(
              'Selecciona tu enfoque deportivo principal.',
              variant: PzTextVariant.bodySecondary,
            ),
            const SizedBox(height: AppSpacing.s16),
            if (state.trainingGoals.isEmpty)
              const PzSurface(
                child: PzText(
                  'No hay objetivos activos disponibles en este momento.',
                  variant: PzTextVariant.bodySecondary,
                ),
              )
            else
              ...state.trainingGoals.map(
                (TrainingGoalOption goal) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.s12),
                  child: _AthleticChoiceCard(
                    title: goal.label,
                    subtitle: goal.description,
                    icon: _goalIcon(goal.id, goal.label),
                    selected: draft.selectedGoal?.id == goal.id,
                    onTap: () => controller.selectGoal(goal),
                  ),
                ),
              ),
          ],
        );
      case 1:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const PzText(
              '¿Cómo describes tu condición física actual?',
              variant: PzTextVariant.headline,
            ),
            const SizedBox(height: AppSpacing.s4),
            const PzText(
              'Nos ayuda a adaptar la orientación inicial de intensidad.',
              variant: PzTextVariant.bodySecondary,
            ),
            const SizedBox(height: AppSpacing.s16),
            ...FitnessLevel.values.map(
              (FitnessLevel level) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.s12),
                child: _AthleticChoiceCard(
                  title: level.label,
                  subtitle: level.description,
                  icon: _fitnessLevelIcon(level),
                  selected: draft.fitnessLevel == level,
                  onTap: () => controller.selectFitnessLevel(level),
                ),
              ),
            ),
          ],
        );
      case 2:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const PzText(
              '¿Qué tipo de entrenamiento prefieres?',
              variant: PzTextVariant.headline,
            ),
            const SizedBox(height: AppSpacing.s4),
            const PzText(
              'Elige la modalidad que más disfrutas en el gimnasio.',
              variant: PzTextVariant.bodySecondary,
            ),
            const SizedBox(height: AppSpacing.s16),
            ...TrainingTypePreference.values.map(
              (TrainingTypePreference type) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.s12),
                child: _AthleticChoiceCard(
                  title: type.label,
                  subtitle: type.description,
                  icon: _trainingTypeIcon(type),
                  selected: draft.trainingType == type,
                  onTap: () => controller.selectTrainingType(type),
                ),
              ),
            ),
          ],
        );
      case 3:
        final double? parsedWeight = InputSanitizers.parseColombianDecimal(
          _weightController.text,
        );
        final double? parsedHeightCm = InputSanitizers.parseColombianDecimal(
          _heightController.text,
        );
        final bool validWeight =
            parsedWeight != null &&
            InputSanitizers.validateWeightKg(_weightController.text) == null;
        final bool validHeight =
            parsedHeightCm != null &&
            InputSanitizers.validateHeightCm(_heightController.text) == null;
        final double? bmiPreview = validWeight && validHeight
            ? InputSanitizers.calculateBmiPreview(
                weightKg: parsedWeight,
                heightCm: parsedHeightCm,
              )
            : null;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const PzText(
              '¿Cuál es tu peso y estatura actuales?',
              variant: PzTextVariant.headline,
            ),
            const SizedBox(height: AppSpacing.s4),
            const PzText(
              'Ingresa el valor directo o ajústalo con precisión decimal.',
              variant: PzTextVariant.bodySecondary,
            ),
            const SizedBox(height: AppSpacing.s16),
            _MeasureControlCard(
              title: 'Peso actual (kg)',
              unitLabel: 'kg',
              hintText: 'Ej. 70,5',
              rangeLabel: 'Rango permitido: 35 a 250 kg',
              icon: Icons.monitor_weight_outlined,
              controller: _weightController,
              stepDelta: 0.5,
              defaultSeed: 70.0,
              minAllowed: 35.0,
              maxAllowed: 250.0,
              decimals: 1,
              onChanged: () => setState(() {}),
            ),
            const SizedBox(height: AppSpacing.s16),
            _MeasureControlCard(
              title: 'Estatura actual (cm)',
              unitLabel: 'cm',
              hintText: 'Ej. 174',
              rangeLabel: 'Rango permitido: 120 a 230 cm (1,20 a 2,30 m)',
              icon: Icons.height_rounded,
              controller: _heightController,
              stepDelta: 1.0,
              defaultSeed: 170.0,
              minAllowed: 120.0,
              maxAllowed: 230.0,
              decimals: 0,
              onChanged: () => setState(() {}),
            ),
            if (bmiPreview != null) ...<Widget>[
              const SizedBox(height: AppSpacing.s16),
              PzBanner(
                kind: PzStatusKind.info,
                title:
                    'Referencia IMC estimada: ${bmiPreview.toStringAsFixed(1)}',
                message: 'Dato orientativo calculado localmente. No constituye un diagnóstico médico.',
              ),
            ],
          ],
        );
      default:
        final int maxDays = state.maxWeeklySchedules.clamp(1, 7);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const PzText(
              '¿Cuántos días a la semana planeas entrenar?',
              variant: PzTextVariant.headline,
            ),
            const SizedBox(height: AppSpacing.s4),
            PzText(
              'Puedes elegir entre 1 y $maxDays días disponibles según la programación semanal.',
              variant: PzTextVariant.bodySecondary,
            ),
            const SizedBox(height: AppSpacing.s16),
            ...List<Widget>.generate(maxDays, (int idx) {
              final int day = idx + 1;
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.s12),
                child: _AthleticChoiceCard(
                  title: day == 1 ? '1 día' : '$day días',
                  subtitle: _weeklyFrequencyCaption(day),
                  icon: Icons.calendar_today_rounded,
                  leadingNumber: '$day',
                  selected: draft.weeklyDaysAvailable == day,
                  onTap: () => controller.selectWeeklyDays(day),
                ),
              );
            }),
          ],
        );
    }
  }

  IconData _goalIcon(String id, String label) {
    final String normalized = '$id $label'.toLowerCase();
    if (normalized.contains('hyper') || normalized.contains('hiper')) {
      return Icons.fitness_center_rounded;
    }
    if (normalized.contains('fat') || normalized.contains('grasa')) {
      return Icons.local_fire_department_rounded;
    }
    if (normalized.contains('ton')) {
      return Icons.bolt_rounded;
    }
    if (normalized.contains('endur') || normalized.contains('resis')) {
      return Icons.directions_run_rounded;
    }
    if (normalized.contains('str') || normalized.contains('fuer')) {
      return Icons.sports_martial_arts_rounded;
    }
    return Icons.accessibility_new_rounded;
  }

  IconData _fitnessLevelIcon(FitnessLevel level) {
    return switch (level) {
      FitnessLevel.beginner => Icons.directions_walk_rounded,
      FitnessLevel.intermediate => Icons.directions_run_rounded,
      FitnessLevel.active => Icons.flash_on_rounded,
    };
  }

  IconData _trainingTypeIcon(TrainingTypePreference type) {
    return switch (type) {
      TrainingTypePreference.strength => Icons.fitness_center_rounded,
      TrainingTypePreference.functional => Icons.sports_gymnastics_rounded,
      TrainingTypePreference.cardio => Icons.favorite_border_rounded,
      TrainingTypePreference.mixed => Icons.all_inclusive_rounded,
    };
  }

  String _weeklyFrequencyCaption(int day) {
    return switch (day) {
      1 => 'Sesión base semanal para mantener hábito.',
      2 => 'Ritmo equilibrado para alternar descanso y fuerza.',
      _ => 'Plan semanal completo según disponibilidad del gimnasio.',
    };
  }
}

class _SegmentedStepBar extends StatelessWidget {
  const _SegmentedStepBar({
    required this.currentStep,
    required this.totalSteps,
    required this.label,
    required this.subtitle,
  });

  final int currentStep;
  final int totalSteps;
  final String label;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;
    final Duration duration = AppMotion.durationOf(
      context,
      duration: AppMotion.fast,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            PzText(label, variant: PzTextVariant.label),
            PzText(
              '${(((currentStep + 1) / totalSteps) * 100).round()}%',
              variant: PzTextVariant.metadata,
              color: colors.brandHighlight,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s8),
        Row(
          children: List<Widget>.generate(totalSteps, (int idx) {
            final bool completedOrCurrent = idx <= currentStep;
            return Expanded(
              child: AnimatedContainer(
                duration: duration,
                height: 6,
                margin: EdgeInsets.only(
                  right: idx == totalSteps - 1 ? 0 : AppSpacing.s4 + 2,
                ),
                decoration: BoxDecoration(
                  color: completedOrCurrent
                      ? colors.brandHighlight
                      : colors.border,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: AppSpacing.s8),
        PzText(subtitle, variant: PzTextVariant.metadata),
      ],
    );
  }
}

class _AthleticChoiceCard extends StatelessWidget {
  const _AthleticChoiceCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.leadingNumber,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  final String? leadingNumber;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Duration duration = AppMotion.durationOf(
      context,
      duration: AppMotion.fast,
    );

    final Color cardBg = selected
        ? (isDark
              ? colors.brandPrimary.withValues(alpha: 0.30)
              : colors.successContainer.withValues(alpha: 0.72))
        : colors.surface;
    final Color cardBorder = selected ? colors.brandHighlight : colors.border;
    final Color iconBg = selected
        ? colors.brandPrimary
        : (isDark ? colors.surfaceSubtle : colors.surfaceSubtle);
    final Color iconFg = selected
        ? colors.onBrandPrimary
        : colors.brandHighlight;

    return Semantics(
      button: true,
      selected: selected,
      label: '$title. $subtitle',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            onTap();
          },
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          child: AnimatedContainer(
            duration: duration,
            curve: AppMotion.standardCurve,
            constraints: const BoxConstraints(minHeight: 68),
            padding: const EdgeInsets.all(AppSpacing.s16),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              border: Border.all(
                color: cardBorder,
                width: selected ? 1.8 : 1.0,
              ),
              boxShadow: selected
                  ? <BoxShadow>[
                      BoxShadow(
                        color: colors.brandHighlight.withValues(alpha: 0.14),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              children: <Widget>[
                AnimatedContainer(
                  duration: duration,
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(AppSpacing.s12),
                  ),
                  child: leadingNumber != null
                      ? Text(
                          leadingNumber!,
                          style: TextStyle(
                            fontFamily: AppTypography.displayFontFamily,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: iconFg,
                          ),
                        )
                      : Icon(icon, size: 22, color: iconFg),
                ),
                const SizedBox(width: AppSpacing.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      PzText(title, variant: PzTextVariant.title),
                      const SizedBox(height: 2),
                      PzText(subtitle, variant: PzTextVariant.bodySecondary),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.s12),
                AnimatedContainer(
                  duration: duration,
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: selected ? colors.brandPrimary : Colors.transparent,
                    border: Border.all(
                      color: selected ? colors.brandPrimary : colors.border,
                      width: 1.8,
                    ),
                  ),
                  child: selected
                      ? Icon(
                          Icons.check_rounded,
                          size: 15,
                          color: colors.onBrandPrimary,
                        )
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MeasureControlCard extends StatelessWidget {
  const _MeasureControlCard({
    required this.title,
    required this.unitLabel,
    required this.hintText,
    required this.rangeLabel,
    required this.icon,
    required this.controller,
    required this.stepDelta,
    required this.defaultSeed,
    required this.minAllowed,
    required this.maxAllowed,
    required this.decimals,
    required this.onChanged,
  });

  final String title;
  final String unitLabel;
  final String hintText;
  final String rangeLabel;
  final IconData icon;
  final TextEditingController controller;
  final double stepDelta;
  final double defaultSeed;
  final double minAllowed;
  final double maxAllowed;
  final int decimals;
  final VoidCallback onChanged;

  void _stepBy(double delta) {
    HapticFeedback.selectionClick();
    final double current =
        InputSanitizers.parseColombianDecimal(controller.text) ?? defaultSeed;
    final double next = (current + delta).clamp(minAllowed, maxAllowed);
    final String formatted = decimals == 0
        ? next.round().toString()
        : next.toStringAsFixed(decimals).replaceAll('.', ',');
    controller.text = formatted;
    controller.selection = TextSelection.collapsed(offset: formatted.length);
    onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return PzSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: colors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(AppSpacing.s12),
                ),
                child: Icon(icon, size: 20, color: colors.brandHighlight),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(child: PzText(title, variant: PzTextVariant.title)),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: colors.infoContainer,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                ),
                child: PzText(
                  unitLabel.toUpperCase(),
                  variant: PzTextVariant.eyebrow,
                  color: colors.onInfoContainer,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s16),
          Row(
            children: <Widget>[
              PzIconButton(
                icon: Icons.remove_rounded,
                tooltip: 'Disminuir $title',
                onPressed: () => _stepBy(-stepDelta),
              ),
              const SizedBox(width: AppSpacing.s8),
              Expanded(
                child: TextField(
                  controller: controller,
                  textAlign: TextAlign.center,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                  ],
                  onChanged: (_) => onChanged(),
                  style: textTheme.headlineMedium?.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                  decoration: InputDecoration(
                    hintText: hintText,
                    fillColor: colors.surfaceSubtle,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s12,
                      vertical: AppSpacing.s12,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              PzIconButton(
                icon: Icons.add_rounded,
                tooltip: 'Aumentar $title',
                onPressed: () => _stepBy(stepDelta),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s8),
          PzText(rangeLabel, variant: PzTextVariant.metadata),
        ],
      ),
    );
  }
}
