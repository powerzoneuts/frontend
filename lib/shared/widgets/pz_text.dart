import 'package:material_ui/material_ui.dart';

/// Variantes semanticas de tipografia vinculadas al [TextTheme] del tema.
enum PzTextVariant {
  display,
  headline,
  title,
  body,
  bodySecondary,
  label,
  caption,
  metadata,
  eyebrow,
}

/// Componente tipografico conectado al tema activo de UTS POWER ZONE.
class PzText extends StatelessWidget {
  const PzText(
    this.data, {
    this.variant = PzTextVariant.body,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
    super.key,
  });

  final String data;
  final PzTextVariant variant;
  final Color? color;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final TextStyle? baseStyle = switch (variant) {
      PzTextVariant.display => textTheme.displaySmall,
      PzTextVariant.headline => textTheme.headlineMedium,
      PzTextVariant.title => textTheme.titleMedium,
      PzTextVariant.body => textTheme.bodyLarge,
      PzTextVariant.bodySecondary => textTheme.bodyMedium,
      PzTextVariant.label => textTheme.labelLarge,
      PzTextVariant.caption => textTheme.bodySmall,
      PzTextVariant.metadata => textTheme.bodySmall,
      PzTextVariant.eyebrow => textTheme.labelSmall,
    };

    return Text(
      data,
      style: color == null ? baseStyle : baseStyle?.copyWith(color: color),
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}
