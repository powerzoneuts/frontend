import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:uts_powerzone/features/access/domain/entities/access_models.dart';
import 'package:uts_powerzone/shared/widgets/design_system.dart';

/// Tarjeta de presentacion de codigo QR sobre superficie blanca solida de alto
/// contraste (sin desenfoque ni transparencias sobre la matriz QR).
class AccessQrPassCard extends StatelessWidget {
  const AccessQrPassCard({
    required this.pass,
    required this.isExpired,
    required this.remaining,
    required this.onRenew,
    this.isRenewing = false,
    super.key,
  });

  final AccessQrPass pass;
  final bool isExpired;
  final Duration remaining;
  final VoidCallback onRenew;
  final bool isRenewing;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;
    final Duration totalTtl = pass.expiresAt.difference(pass.issuedAt);
    final double progress = totalTtl.inSeconds > 0
        ? (remaining.inSeconds / totalTtl.inSeconds).clamp(0.0, 1.0)
        : 0.0;

    return PzSurface(
      padding: const EdgeInsets.all(AppSpacing.s20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              PzBadge(
                label: isExpired
                    ? 'Código vencido'
                    : 'Vigencia ${_formatCountdown(remaining)}',
                tone: isExpired ? PzBadgeTone.error : PzBadgeTone.success,
                icon: isExpired
                    ? Icons.timer_off_outlined
                    : Icons.timer_outlined,
              ),
              if (pass.isDemoPass)
                PzBadge(
                  label:
                      pass.demoBannerLabel ??
                      'Demostración · No válido para ingreso',
                  tone: PzBadgeTone.warning,
                  icon: Icons.visibility_outlined,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.s16),
          if (isExpired)
            Container(
              padding: const EdgeInsets.all(AppSpacing.s24),
              decoration: BoxDecoration(
                color: colors.errorContainer,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                border: Border.all(color: colors.error.withValues(alpha: 0.35)),
              ),
              child: Column(
                children: <Widget>[
                  Icon(
                    Icons.qr_code_2_rounded,
                    size: 48,
                    color: colors.onErrorContainer,
                  ),
                  const SizedBox(height: AppSpacing.s12),
                  PzText(
                    'Tu código QR expiró',
                    variant: PzTextVariant.title,
                    color: colors.onErrorContainer,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  PzText(
                    'Por seguridad el código anterior quedó inutilizado. Genera uno nuevo si aún estás en portería.',
                    variant: PzTextVariant.bodySecondary,
                    color: colors.onErrorContainer,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else ...<Widget>[
            Center(
              child: Semantics(
                label: pass.isDemoPass
                    ? 'Código QR de demostración no válido para ingreso real'
                    : 'Código QR personal para ingreso al gimnasio',
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.s20),
                  decoration: BoxDecoration(
                    color: AppPalette.white,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    border: Border.all(color: AppPalette.border, width: 1.5),
                  ),
                  child: QrImageView(
                    data: pass.payload,
                    version: QrVersions.auto,
                    size: 210,
                    backgroundColor: AppPalette.white,
                    errorCorrectionLevel: QrErrorCorrectLevel.M,
                    eyeStyle: const QrEyeStyle(
                      eyeShape: QrEyeShape.square,
                      color: AppPalette.ink,
                    ),
                    dataModuleStyle: const QrDataModuleStyle(
                      dataModuleShape: QrDataModuleShape.square,
                      color: AppPalette.ink,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.s16),
            PzLinearProgress(
              value: progress,
              label: 'Tiempo orientativo de validez',
              trailingText: _formatCountdown(remaining),
            ),
            const SizedBox(height: AppSpacing.s12),
            PzText(
              pass.isDemoPass
                  ? 'Código de prueba para demostración visual. No es válido ni debe presentarse en portería real.'
                  : 'Presenta este código en portería al ingresar. Nunca lo compartas ni uses capturas antiguas.',
              variant: PzTextVariant.bodySecondary,
              textAlign: TextAlign.center,
            ),
            if (pass.displayReference != null) ...<Widget>[
              const SizedBox(height: AppSpacing.s8),
              PzText(
                'Referencia: ${pass.displayReference!}',
                variant: PzTextVariant.metadata,
                textAlign: TextAlign.center,
              ),
            ],
          ],
          const SizedBox(height: AppSpacing.s16),
          if (isExpired)
            PzPrimaryButton(
              label: 'Renovar código QR',
              icon: Icons.refresh_rounded,
              isLoading: isRenewing,
              onPressed: isRenewing ? null : onRenew,
            )
          else
            PzSecondaryButton(
              label: 'Actualizar código',
              icon: Icons.refresh_rounded,
              isLoading: isRenewing,
              onPressed: isRenewing ? null : onRenew,
            ),
        ],
      ),
    );
  }

  String _formatCountdown(Duration d) {
    final int totalSeconds = d.inSeconds.clamp(0, 3599);
    final int minutes = totalSeconds ~/ 60;
    final int seconds = totalSeconds % 60;
    final String mm = minutes.toString().padLeft(2, '0');
    final String ss = seconds.toString().padLeft(2, '0');
    return '$mm:$ss';
  }
}
