import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone/core/theme/app_colors.dart';
import 'package:uts_powerzone/core/theme/app_glass_tokens.dart';
import 'package:uts_powerzone/core/theme/app_motion.dart';
import 'package:uts_powerzone/core/theme/app_spacing.dart';
import 'package:uts_powerzone/shared/widgets/pz_text.dart';

/// Campo de texto accesible con etiqueta visible superior, ayuda y error.
class PzTextField extends StatelessWidget {
  const PzTextField({
    required this.label,
    this.controller,
    this.hintText,
    this.helperText,
    this.errorText,
    this.prefixIcon,
    this.suffixIcon,
    this.onSuffixPressed,
    this.suffixTooltip,
    this.keyboardType = TextInputType.text,
    this.inputFormatters,
    this.maxLines = 1,
    this.minLines,
    this.enabled = true,
    this.readOnly = false,
    this.obscureText = false,
    this.onChanged,
    this.onSubmitted,
    this.textInputAction,
    super.key,
  });

  final String label;
  final TextEditingController? controller;
  final String? hintText;
  final String? helperText;
  final String? errorText;
  final IconData? prefixIcon;
  final IconData? suffixIcon;
  final VoidCallback? onSuffixPressed;
  final String? suffixTooltip;
  final TextInputType keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final int maxLines;
  final int? minLines;
  final bool enabled;
  final bool readOnly;
  final bool obscureText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputAction? textInputAction;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        PzText(
          label,
          variant: PzTextVariant.label,
          color: enabled ? colors.textPrimary : colors.disabledText,
        ),
        const SizedBox(height: AppSpacing.s8),
        TextField(
          controller: controller,
          enabled: enabled,
          readOnly: readOnly,
          obscureText: obscureText,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          maxLines: obscureText ? 1 : maxLines,
          minLines: minLines,
          textInputAction: textInputAction,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          style: textTheme.bodyLarge?.copyWith(
            color: enabled ? colors.textPrimary : colors.disabledText,
          ),
          decoration: InputDecoration(
            hintText: hintText,
            helperText: errorText == null ? helperText : null,
            helperMaxLines: 2,
            errorText: errorText,
            errorMaxLines: 2,
            fillColor: enabled ? colors.surface : colors.disabledSurface,
            prefixIcon: prefixIcon != null
                ? Icon(
                    prefixIcon,
                    size: 20,
                    color: enabled ? colors.textSecondary : colors.disabledText,
                  )
                : null,
            suffixIcon: suffixIcon != null
                ? IconButton(
                    onPressed: enabled ? onSuffixPressed : null,
                    tooltip: suffixTooltip,
                    icon: Icon(
                      suffixIcon,
                      size: 20,
                      color: enabled
                          ? colors.textSecondary
                          : colors.disabledText,
                    ),
                  )
                : null,
          ),
        ),
      ],
    );
  }
}

/// Campo numerico preconfigurado con formato solo de digitos opcional.
class PzNumericField extends StatelessWidget {
  const PzNumericField({
    required this.label,
    this.controller,
    this.hintText,
    this.helperText,
    this.errorText,
    this.prefixIcon = Icons.numbers_rounded,
    this.allowDecimals = false,
    this.enabled = true,
    this.onChanged,
    super.key,
  });

  final String label;
  final TextEditingController? controller;
  final String? hintText;
  final String? helperText;
  final String? errorText;
  final IconData? prefixIcon;
  final bool allowDecimals;
  final bool enabled;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return PzTextField(
      label: label,
      controller: controller,
      hintText: hintText,
      helperText: helperText,
      errorText: errorText,
      prefixIcon: prefixIcon,
      enabled: enabled,
      onChanged: onChanged,
      keyboardType: TextInputType.numberWithOptions(decimal: allowDecimals),
      inputFormatters: <TextInputFormatter>[
        FilteringTextInputFormatter.allow(
          allowDecimals ? RegExp(r'[0-9.,]') : RegExp(r'[0-9]'),
        ),
      ],
    );
  }
}

/// Campo de busqueda con icono de lupa y accion de limpieza.
class PzSearchField extends StatefulWidget {
  const PzSearchField({
    required this.label,
    this.controller,
    this.hintText,
    this.helperText,
    this.enabled = true,
    this.onChanged,
    this.onSubmitted,
    super.key,
  });

  final String label;
  final TextEditingController? controller;
  final String? hintText;
  final String? helperText;
  final bool enabled;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  State<PzSearchField> createState() => _PzSearchFieldState();
}

class _PzSearchFieldState extends State<PzSearchField> {
  late final TextEditingController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? TextEditingController();
    _controller.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool hasText = _controller.text.isNotEmpty;

    return PzTextField(
      label: widget.label,
      controller: _controller,
      hintText: widget.hintText,
      helperText: widget.helperText,
      enabled: widget.enabled,
      prefixIcon: Icons.search_rounded,
      suffixIcon: hasText ? Icons.close_rounded : null,
      suffixTooltip: hasText ? 'Limpiar búsqueda' : null,
      onSuffixPressed: hasText
          ? () {
              _controller.clear();
              widget.onChanged?.call('');
            }
          : null,
      textInputAction: TextInputAction.search,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
    );
  }
}

/// Selector desplegable accesible con etiqueta visible, ayuda y error.
class PzDropdownField<T> extends StatelessWidget {
  const PzDropdownField({
    required this.label,
    required this.items,
    required this.onChanged,
    this.value,
    this.hintText,
    this.helperText,
    this.errorText,
    this.enabled = true,
    super.key,
  });

  final String label;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final T? value;
  final String? hintText;
  final String? helperText;
  final String? errorText;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        PzText(
          label,
          variant: PzTextVariant.label,
          color: enabled ? colors.textPrimary : colors.disabledText,
        ),
        const SizedBox(height: AppSpacing.s8),
        DropdownButtonFormField<T>(
          initialValue: value,
          items: items,
          onChanged: enabled ? onChanged : null,
          isExpanded: true,
          hint: hintText != null ? Text(hintText!) : null,
          decoration: InputDecoration(
            helperText: errorText == null ? helperText : null,
            errorText: errorText,
            fillColor: enabled ? colors.surface : colors.disabledSurface,
          ),
        ),
      ],
    );
  }
}

/// Opcion de un selector segmentado generico.
@immutable
class PzSegmentOption<T> {
  const PzSegmentOption({required this.value, required this.label, this.icon});

  final T value;
  final String label;
  final IconData? icon;
}

/// Selector segmentado generico reutilizable con adaptacion a anchos estrechos.
class PzSegmentedControl<T> extends StatelessWidget {
  const PzSegmentedControl({
    required this.options,
    required this.selectedValue,
    required this.onChanged,
    this.enabled = true,
    super.key,
  });

  final List<PzSegmentOption<T>> options;
  final T selectedValue;
  final ValueChanged<T> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;
    final Duration duration = AppMotion.durationOf(
      context,
      duration: AppMotion.fast,
    );

    return Container(
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: colors.surfaceSubtle,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: colors.border),
      ),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final bool stackVertically =
              constraints.maxWidth < 280 || options.length > 3;
          if (stackVertically) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: options
                  .map(
                    (PzSegmentOption<T> option) => _SegmentItem(
                      label: option.label,
                      icon: option.icon,
                      selected: selectedValue == option.value,
                      enabled: enabled,
                      duration: duration,
                      onTap: () => onChanged(option.value),
                    ),
                  )
                  .toList(growable: false),
            );
          }

          return Row(
            children: options
                .map(
                  (PzSegmentOption<T> option) => Expanded(
                    child: _SegmentItem(
                      label: option.label,
                      icon: option.icon,
                      selected: selectedValue == option.value,
                      enabled: enabled,
                      duration: duration,
                      onTap: () => onChanged(option.value),
                    ),
                  ),
                )
                .toList(growable: false),
          );
        },
      ),
    );
  }
}

class _SegmentItem extends StatelessWidget {
  const _SegmentItem({
    required this.label,
    required this.selected,
    required this.enabled,
    required this.duration,
    required this.onTap,
    this.icon,
  });

  final String label;
  final IconData? icon;
  final bool selected;
  final bool enabled;
  final Duration duration;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      label: label,
      child: InkWell(
        onTap: enabled
            ? () {
                HapticFeedback.selectionClick();
                onTap();
              }
            : null,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSpacing.minTouchTarget,
          ),
          child: AnimatedContainer(
            duration: duration,
            curve: AppMotion.standardCurve,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s12,
              vertical: AppSpacing.s8,
            ),
            decoration: BoxDecoration(
              color: selected ? colors.brandPrimary : Colors.transparent,
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                if (icon != null) ...<Widget>[
                  Icon(
                    icon,
                    size: 16,
                    color: selected
                        ? colors.onBrandPrimary
                        : colors.textSecondary,
                  ),
                  const SizedBox(width: AppSpacing.s4),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelMedium?.copyWith(
                      color: !enabled
                          ? colors.disabledText
                          : selected
                          ? colors.onBrandPrimary
                          : colors.textPrimary,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Casilla de verificacion accesible con fila completa de al menos 48 dp.
class PzCheckboxTile extends StatelessWidget {
  const PzCheckboxTile({
    required this.label,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.enabled = true,
    super.key,
  });

  final String label;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;

    return Semantics(
      checked: value,
      enabled: enabled,
      label: label,
      child: InkWell(
        onTap: enabled && onChanged != null ? () => onChanged!(!value) : null,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSpacing.minTouchTarget,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s8,
              vertical: AppSpacing.s8,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Checkbox(
                  value: value,
                  activeColor: colors.brandPrimary,
                  checkColor: colors.onBrandPrimary,
                  onChanged: enabled && onChanged != null
                      ? (bool? next) => onChanged!(next ?? false)
                      : null,
                ),
                const SizedBox(width: AppSpacing.s8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      PzText(
                        label,
                        variant: PzTextVariant.body,
                        color: enabled
                            ? colors.textPrimary
                            : colors.disabledText,
                      ),
                      if (subtitle != null)
                        PzText(subtitle!, variant: PzTextVariant.bodySecondary),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Opcion de seleccion unica (radio) accesible con area tactil minima.
class PzRadioTile<T> extends StatelessWidget {
  const PzRadioTile({
    required this.label,
    required this.value,
    required this.groupValue,
    required this.onChanged,
    this.subtitle,
    this.enabled = true,
    super.key,
  });

  final String label;
  final String? subtitle;
  final T value;
  final T groupValue;
  final ValueChanged<T>? onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;
    final bool selected = value == groupValue;

    return Semantics(
      inMutuallyExclusiveGroup: true,
      selected: selected,
      enabled: enabled,
      label: label,
      child: InkWell(
        onTap: enabled && onChanged != null ? () => onChanged!(value) : null,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSpacing.minTouchTarget,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s8,
              vertical: AppSpacing.s8,
            ),
            child: Row(
              children: <Widget>[
                Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  color: !enabled
                      ? colors.disabledText
                      : selected
                      ? colors.brandHighlight
                      : colors.textSecondary,
                ),
                const SizedBox(width: AppSpacing.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      PzText(
                        label,
                        variant: PzTextVariant.body,
                        color: enabled
                            ? colors.textPrimary
                            : colors.disabledText,
                      ),
                      if (subtitle != null)
                        PzText(subtitle!, variant: PzTextVariant.bodySecondary),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Interruptor accesible con etiqueta, descripcion opcional y estado activo.
class PzSwitchTile extends StatelessWidget {
  const PzSwitchTile({
    required this.label,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.enabled = true,
    super.key,
  });

  final String label;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;

    return Semantics(
      toggled: value,
      enabled: enabled,
      label: label,
      child: InkWell(
        onTap: enabled && onChanged != null ? () => onChanged!(!value) : null,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSpacing.minTouchTarget,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s8,
              vertical: AppSpacing.s8,
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      PzText(
                        label,
                        variant: PzTextVariant.body,
                        color: enabled
                            ? colors.textPrimary
                            : colors.disabledText,
                      ),
                      if (subtitle != null)
                        PzText(subtitle!, variant: PzTextVariant.bodySecondary),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.s12),
                Switch.adaptive(
                  value: value,
                  activeThumbColor: colors.onBrandPrimary,
                  activeTrackColor: colors.brandPrimary,
                  onChanged: enabled ? onChanged : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Selector visual de fecha con etiqueta superior y dialogo nativo en espanol.
class PzDatePickerField extends StatelessWidget {
  const PzDatePickerField({
    required this.label,
    required this.selectedDate,
    required this.onDateSelected,
    this.placeholder = 'Selecciona una fecha',
    this.helperText,
    this.errorText,
    this.enabled = true,
    this.firstDate,
    this.lastDate,
    super.key,
  });

  final String label;
  final DateTime? selectedDate;
  final ValueChanged<DateTime> onDateSelected;
  final String placeholder;
  final String? helperText;
  final String? errorText;
  final bool enabled;
  final DateTime? firstDate;
  final DateTime? lastDate;

  String _formatDate(DateTime date) {
    final String day = date.day.toString().padLeft(2, '0');
    final String month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;
    final DateTime now = DateTime.now();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        PzText(
          label,
          variant: PzTextVariant.label,
          color: enabled ? colors.textPrimary : colors.disabledText,
        ),
        const SizedBox(height: AppSpacing.s8),
        Semantics(
          button: true,
          enabled: enabled,
          label: selectedDate == null
              ? '$label: $placeholder'
              : '$label: ${_formatDate(selectedDate!)}',
          child: InkWell(
            onTap: enabled
                ? () async {
                    final DateTime? picked = await showDatePicker(
                      context: context,
                      initialDate: selectedDate ?? now,
                      firstDate: firstDate ?? DateTime(now.year - 5),
                      lastDate: lastDate ?? DateTime(now.year + 5),
                    );
                    if (picked != null) {
                      onDateSelected(picked);
                    }
                  }
                : null,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            child: InputDecorator(
              decoration: InputDecoration(
                helperText: errorText == null ? helperText : null,
                errorText: errorText,
                fillColor: enabled ? colors.surface : colors.disabledSurface,
                prefixIcon: Icon(
                  Icons.calendar_today_rounded,
                  size: 20,
                  color: enabled ? colors.textSecondary : colors.disabledText,
                ),
                suffixIcon: Icon(
                  Icons.expand_more_rounded,
                  size: 20,
                  color: enabled ? colors.textSecondary : colors.disabledText,
                ),
              ),
              child: PzText(
                selectedDate != null ? _formatDate(selectedDate!) : placeholder,
                variant: PzTextVariant.body,
                color: selectedDate != null
                    ? colors.textPrimary
                    : colors.textSecondary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Control deslizante con etiqueta visible y lectura numerica en vivo.
class PzSliderField extends StatelessWidget {
  const PzSliderField({
    required this.label,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 100,
    this.divisions,
    this.valueSuffix = '',
    this.enabled = true,
    super.key,
  });

  final String label;
  final double value;
  final ValueChanged<double>? onChanged;
  final double min;
  final double max;
  final int? divisions;
  final String valueSuffix;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;
    final String formattedValue = '${value.round()}$valueSuffix';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(child: PzText(label, variant: PzTextVariant.label)),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s12,
                vertical: AppSpacing.s4,
              ),
              decoration: BoxDecoration(
                color: colors.surfaceSubtle,
                borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                border: Border.all(color: colors.border),
              ),
              child: PzText(formattedValue, variant: PzTextVariant.metadata),
            ),
          ],
        ),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          divisions: divisions,
          activeColor: colors.brandHighlight,
          inactiveColor: colors.surfaceSubtle,
          label: formattedValue,
          onChanged: enabled ? onChanged : null,
        ),
      ],
    );
  }
}
