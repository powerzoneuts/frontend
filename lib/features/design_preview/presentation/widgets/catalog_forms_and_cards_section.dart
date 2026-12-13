import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone/features/design_preview/presentation/design_preview_view_model.dart';
import 'package:uts_powerzone/shared/widgets/design_system.dart';

/// Seccion de formularios, controles, tarjetas y elementos de datos.
class CatalogFormsAndCardsSection extends ConsumerWidget {
  const CatalogFormsAndCardsSection({
    required this.showForms,
    required this.showCards,
    super.key,
  });

  final bool showForms;
  final bool showCards;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DesignPreviewState state = ref.watch(designPreviewViewModelProvider);
    final DesignPreviewViewModel vm = ref.read(
      designPreviewViewModelProvider.notifier,
    );
    final bool enabled = !state.controlsDisabled;
    final String? errorMessage = state.showFieldValidationError
        ? 'Mensaje de validación visible debajo del campo.'
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (showForms) ...<Widget>[
          PzSectionContainer(
            title: 'Formularios y controles',
            subtitle: 'Campos genéricos con etiqueta visible, ayuda, enfoque, error y estado inactivo.',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                PzSwitchTile(
                  label: 'Simular error de validación',
                  value: state.showFieldValidationError,
                  onChanged: vm.setFieldValidationError,
                ),
                PzSwitchTile(
                  label: 'Deshabilitar controles',
                  value: state.controlsDisabled,
                  onChanged: vm.setControlsDisabled,
                ),
                const SizedBox(height: AppSpacing.s12),
                PzTextField(
                  label: 'Campo de texto',
                  hintText: 'Ej. Nombre o asunto de ejemplo',
                  helperText: 'Texto auxiliar descriptivo debajo del campo.',
                  errorText: errorMessage,
                  prefixIcon: Icons.person_outline_rounded,
                  enabled: enabled,
                ),
                const SizedBox(height: AppSpacing.s16),
                PzNumericField(
                  label: 'Campo numérico',
                  hintText: 'Ej. 45',
                  helperText: 'Acepta valores numéricos de ejemplo.',
                  errorText: errorMessage,
                  enabled: enabled,
                ),
                const SizedBox(height: AppSpacing.s16),
                PzSearchField(
                  label: 'Campo de búsqueda',
                  hintText: 'Buscar elemento de demostración…',
                  enabled: enabled,
                ),
                const SizedBox(height: AppSpacing.s16),
                PzTextField(
                  label: 'Campo multilínea',
                  hintText: 'Escribe una observación de demostración…',
                  maxLines: 3,
                  minLines: 3,
                  errorText: errorMessage,
                  enabled: enabled,
                ),
                const SizedBox(height: AppSpacing.s16),
                PzDropdownField<String>(
                  label: 'Selector desplegable',
                  value: state.selectedDropdown,
                  errorText: errorMessage,
                  enabled: enabled,
                  items: const <DropdownMenuItem<String>>[
                    DropdownMenuItem<String>(
                      value: 'general',
                      child: Text('Opción general de ejemplo'),
                    ),
                    DropdownMenuItem<String>(
                      value: 'horario',
                      child: Text('Franja demostrativa'),
                    ),
                    DropdownMenuItem<String>(
                      value: 'aviso',
                      child: Text('Categoría informativa'),
                    ),
                  ],
                  onChanged: (String? value) {
                    if (value != null) vm.setDropdown(value);
                  },
                ),
                const SizedBox(height: AppSpacing.s16),
                const PzText(
                  'Selector segmentado',
                  variant: PzTextVariant.label,
                ),
                const SizedBox(height: AppSpacing.s8),
                PzSegmentedControl<String>(
                  enabled: enabled,
                  selectedValue: state.selectedSegment,
                  options: const <PzSegmentOption<String>>[
                    PzSegmentOption<String>(value: 'mañana', label: 'Mañana'),
                    PzSegmentOption<String>(value: 'tarde', label: 'Tarde'),
                    PzSegmentOption<String>(value: 'noche', label: 'Noche'),
                  ],
                  onChanged: vm.setSegment,
                ),
                const SizedBox(height: AppSpacing.s16),
                PzDatePickerField(
                  label: 'Selector de fecha visual',
                  selectedDate: state.selectedDate,
                  errorText: errorMessage,
                  enabled: enabled,
                  onDateSelected: vm.setDate,
                ),
                const SizedBox(height: AppSpacing.s16),
                PzSliderField(
                  label: 'Control deslizante',
                  value: state.sliderValue,
                  divisions: 10,
                  valueSuffix: '%',
                  enabled: enabled,
                  onChanged: vm.setSlider,
                ),
                const SizedBox(height: AppSpacing.s8),
                PzCheckboxTile(
                  label: 'Casilla de verificación',
                  subtitle: 'Estado seleccionable con objetivo de 48 dp.',
                  value: state.checkboxValue,
                  enabled: enabled,
                  onChanged: vm.setCheckbox,
                ),
                PzRadioTile<String>(
                  label: 'Selección única A',
                  value: 'opcion_a',
                  groupValue: state.radioValue,
                  enabled: enabled,
                  onChanged: vm.setRadio,
                ),
                PzRadioTile<String>(
                  label: 'Selección única B',
                  value: 'opcion_b',
                  groupValue: state.radioValue,
                  enabled: enabled,
                  onChanged: vm.setRadio,
                ),
                PzSwitchTile(
                  label: 'Interruptor configurable',
                  subtitle: 'Respeta accesibilidad y contraste claro/oscuro.',
                  value: state.switchValue,
                  enabled: enabled,
                  onChanged: vm.setSwitch,
                ),
              ],
            ),
          ),
          if (showCards) const SizedBox(height: AppSpacing.sectionGap),
        ],
        if (showCards)
          PzSectionContainer(
            title: 'Tarjetas y elementos visuales',
            subtitle: 'Superficies configurables, métricas, chips, badges y avatares con datos ficticios.',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const PzInfoCard(
                  icon: Icons.info_outline_rounded,
                  title: 'Tarjeta informativa sólida',
                  description: 'Superficie limpia de alto contraste para lectura principal.',
                  badge: PzBadge(label: 'Ejemplo', tone: PzBadgeTone.info),
                ),
                const SizedBox(height: AppSpacing.s12),
                PzActionCard(
                  icon: Icons.fitness_center_rounded,
                  title: 'Tarjeta de acción interactiva',
                  subtitle: 'Elemento demostrativo con respuesta táctil.',
                  onTap: () {
                    showPzSnackBar(
                      context,
                      message: 'Tarjeta de acción seleccionada.',
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.s12),
                const Row(
                  children: <Widget>[
                    Expanded(
                      child: PzMetricCard(
                        label: 'Métrica ejemplo',
                        value: '12',
                        caption: 'Dato ficticio local',
                        icon: Icons.bar_chart_rounded,
                      ),
                    ),
                    SizedBox(width: AppSpacing.s12),
                    Expanded(
                      child: PzMetricCard(
                        label: 'Indicador vidrio',
                        value: '84%',
                        caption: 'Referencia visual',
                        useGlass: true,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s12),
                const PzStatusCard(
                  kind: PzStatusKind.success,
                  statusLabel: 'Confirmada',
                  title: 'Tarjeta de estado',
                  description: 'Combina insignia semántica, icono y descripción legible.',
                ),
                const SizedBox(height: AppSpacing.s12),
                const PzSurface(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSpacing.s8,
                    vertical: AppSpacing.s8,
                  ),
                  child: PzListTile(
                    leading: PzAvatar(initials: 'CT'),
                    title: 'Camila Torres · Ejemplo',
                    subtitle: 'Elemento de lista con avatar de iniciales',
                    trailing: PzBadge(
                      label: 'Activo',
                      tone: PzBadgeTone.success,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.s16),
                const PzText('Chips y badges', variant: PzTextVariant.label),
                const SizedBox(height: AppSpacing.s8),
                Wrap(
                  spacing: AppSpacing.s8,
                  runSpacing: AppSpacing.s8,
                  children: <String>['Fuerza', 'Movilidad', 'Cardio']
                      .map(
                        (String chip) => PzFilterChip(
                          label: chip,
                          selected: state.selectedChips.contains(chip),
                          onSelected: () => vm.toggleChip(chip),
                        ),
                      )
                      .toList(growable: false),
                ),
                const SizedBox(height: AppSpacing.s12),
                const Wrap(
                  spacing: AppSpacing.s8,
                  runSpacing: AppSpacing.s8,
                  children: <Widget>[
                    PzBadge(label: 'Neutro', tone: PzBadgeTone.neutral),
                    PzBadge(label: 'Marca', tone: PzBadgeTone.primary),
                    PzBadge(label: 'Institucional', tone: PzBadgeTone.wine),
                    PzBadge(label: 'Éxito', tone: PzBadgeTone.success),
                    PzBadge(label: 'Advertencia', tone: PzBadgeTone.warning),
                    PzBadge(label: 'Error', tone: PzBadgeTone.error),
                    PzBadge(label: 'Info', tone: PzBadgeTone.info),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }
}
