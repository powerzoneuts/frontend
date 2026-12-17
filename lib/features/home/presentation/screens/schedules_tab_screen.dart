import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone/app/router/app_routes.dart';
import 'package:uts_powerzone/features/home/domain/entities/student_dashboard_summary.dart';
import 'package:uts_powerzone/features/home/presentation/viewmodels/home_dashboard_controller.dart';
import 'package:uts_powerzone/l10n/app_localizations.dart';
import 'package:uts_powerzone/shared/widgets/design_system.dart';

/// Destino permanente `Horarios` preparado para consulta de franjas y reservas.
class SchedulesTabScreen extends ConsumerWidget {
  const SchedulesTabScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<StudentDashboardSummary> summaryAsync = ref.watch(
      homeDashboardSummaryProvider,
    );
    final UpcomingReservationSummary? next =
        summaryAsync.asData?.value.nextReservation;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        PzTopBar(title: l10n.navSchedules),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenHorizontal,
              AppSpacing.s16,
              AppSpacing.screenHorizontal,
              112,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (next != null) ...<Widget>[
                  PzInfoCard(
                    title: next.scheduleLabel,
                    description: next.locationLabel,
                    icon: Icons.calendar_today_rounded,
                    badge: PzBadge(
                      label: next.statusLabel,
                      tone: PzBadgeTone.info,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s16),
                ],
                const PzStatusView(
                  kind: PzStatusKind.pending,
                  title: 'Horarios y reservas en integración',
                  message: 'Próximamente podrás consultar cupos por franja horaria y gestionar tus reservas directamente desde esta pestaña.',
                ),
                const SizedBox(height: AppSpacing.s16),
                PzSecondaryButton(
                  label: 'Volver a Inicio',
                  icon: Icons.home_outlined,
                  onPressed: () => context.go(AppRoutes.home),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
