import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone/core/utils/spanish_date_formatter.dart';
import 'package:uts_powerzone/features/training/domain/entities/progress_models.dart';
import 'package:uts_powerzone/shared/widgets/design_system.dart';

/// Grafica cronologica accesible de evolucion de peso en kg (`RF-36`).
///
/// - Con 0 registros: no dibuja lineas ficticias.
/// - Con 1 registro: dibuja un punto unico aislado.
/// - Con 2+ registros: usa espaciado cronologico real sin interpolar datos.
/// - Incluye etiqueta semantica y alternativa textual neutral (sin diagnostico).
class WeightEvolutionChart extends StatelessWidget {
  const WeightEvolutionChart({
    required this.records,
    required this.referenceNow,
    super.key,
  });

  final List<PhysicalProgressRecord> records;
  final DateTime referenceNow;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;

    if (records.isEmpty) {
      return const PzSurface(
        padding: EdgeInsets.all(AppSpacing.s20),
        child: PzText(
          'Sin datos en este periodo para graficar. Registra un peso para iniciar tu historial.',
          variant: PzTextVariant.bodySecondary,
          textAlign: TextAlign.center,
        ),
      );
    }

    final String semanticSummary = records.length == 1
        ? 'Registro único: ${records.first.weightKg.toStringAsFixed(1)} kg el ${SpanishDateFormatter.relativeDayLabel(records.first.recordedAt, referenceNow)}.'
        : 'Evolución cronológica de ${records.length} registros entre ${records.first.weightKg.toStringAsFixed(1)} kg y ${records.last.weightKg.toStringAsFixed(1)} kg.';

    final double minWeight = records
        .map((PhysicalProgressRecord r) => r.weightKg)
        .reduce(math.min);
    final double maxWeight = records
        .map((PhysicalProgressRecord r) => r.weightKg)
        .reduce(math.max);

    return PzSurface(
      padding: const EdgeInsets.all(AppSpacing.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Expanded(
                child: PzText('Peso (kg)', variant: PzTextVariant.label),
              ),
              PzText(
                records.length == 1
                    ? '1 registro'
                    : '${records.length} registros',
                variant: PzTextVariant.metadata,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s12),
          Semantics(
            label: semanticSummary,
            child: SizedBox(
              height: 168,
              child: CustomPaint(
                painter: _WeightChartPainter(
                  records: records,
                  lineColor: colors.brandHighlight,
                  gridColor: colors.border,
                  labelColor: colors.textSecondary,
                  dotFillColor: colors.surface,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s8),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: AppSpacing.s8,
            children: <Widget>[
              PzText(
                SpanishDateFormatter.relativeDayLabel(
                  records.first.recordedAt,
                  referenceNow,
                ),
                variant: PzTextVariant.metadata,
              ),
              if (records.length > 1)
                PzText(
                  SpanishDateFormatter.relativeDayLabel(
                    records.last.recordedAt,
                    referenceNow,
                  ),
                  variant: PzTextVariant.metadata,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.s8),
          PzText(
            records.length == 1
                ? 'Registro único: ${records.first.weightKg.toStringAsFixed(1)} kg.'
                : 'Rango del periodo: ${minWeight.toStringAsFixed(1)} — ${maxWeight.toStringAsFixed(1)} kg.',
            variant: PzTextVariant.metadata,
          ),
        ],
      ),
    );
  }
}

class _WeightChartPainter extends CustomPainter {
  _WeightChartPainter({
    required this.records,
    required this.lineColor,
    required this.gridColor,
    required this.labelColor,
    required this.dotFillColor,
  });

  final List<PhysicalProgressRecord> records;
  final Color lineColor;
  final Color gridColor;
  final Color labelColor;
  final Color dotFillColor;

  @override
  void paint(Canvas canvas, Size size) {
    const double leftPad = 42;
    const double rightPad = 12;
    const double topPad = 14;
    const double bottomPad = 14;
    final double chartW = size.width - leftPad - rightPad;
    final double chartH = size.height - topPad - bottomPad;
    if (chartW <= 0 || chartH <= 0) return;

    final double minVal = records
        .map((PhysicalProgressRecord r) => r.weightKg)
        .reduce(math.min);
    final double maxVal = records
        .map((PhysicalProgressRecord r) => r.weightKg)
        .reduce(math.max);
    final double pad = (maxVal - minVal) < 0.5 ? 1.0 : (maxVal - minVal) * 0.2;
    final double yMin = minVal - pad;
    final double yMax = maxVal + pad;
    final double ySpan = (yMax - yMin) <= 0 ? 1.0 : (yMax - yMin);

    final Paint gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;

    // 3 horizontal guide lines with kg labels.
    for (int i = 0; i <= 2; i++) {
      final double t = i / 2.0;
      final double y = topPad + chartH * (1 - t);
      canvas.drawLine(
        Offset(leftPad, y),
        Offset(leftPad + chartW, y),
        gridPaint,
      );
      final double val = yMin + ySpan * t;
      final TextPainter tp = TextPainter(
        text: TextSpan(
          text: val.toStringAsFixed(1),
          style: TextStyle(color: labelColor, fontSize: 11),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: leftPad - 6);
      tp.paint(canvas, Offset(0, y - tp.height / 2));
    }

    final List<Offset> points;
    if (records.length == 1) {
      final double y =
          topPad + chartH * (1 - ((records.first.weightKg - yMin) / ySpan));
      points = <Offset>[Offset(leftPad + chartW / 2, y)];
    } else {
      final int minMs = records.first.recordedAt.millisecondsSinceEpoch;
      final int maxMs = records.last.recordedAt.millisecondsSinceEpoch;
      final int spanMs = math.max(1, maxMs - minMs);
      points = records.map((PhysicalProgressRecord r) {
        final double xT =
            (r.recordedAt.millisecondsSinceEpoch - minMs) / spanMs;
        final double yT = (r.weightKg - yMin) / ySpan;
        return Offset(leftPad + chartW * xT, topPad + chartH * (1 - yT));
      }).toList();
    }

    if (points.length >= 2) {
      final Path path = Path()..moveTo(points.first.dx, points.first.dy);
      for (int i = 1; i < points.length; i++) {
        path.lineTo(points[i].dx, points[i].dy);
      }
      final Paint linePaint = Paint()
        ..color = lineColor
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(path, linePaint);
    }

    final Paint fillPaint = Paint()..color = dotFillColor;
    final Paint strokePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    for (final Offset p in points) {
      canvas.drawCircle(p, 5, fillPaint);
      canvas.drawCircle(p, 5, strokePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _WeightChartPainter oldDelegate) =>
      oldDelegate.records != records ||
      oldDelegate.lineColor != lineColor ||
      oldDelegate.gridColor != gridColor;
}
