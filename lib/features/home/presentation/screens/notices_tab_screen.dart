import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone/features/home/domain/entities/student_dashboard_summary.dart';
import 'package:uts_powerzone/features/home/presentation/viewmodels/home_dashboard_controller.dart';
import 'package:uts_powerzone/l10n/app_localizations.dart';
import 'package:uts_powerzone/shared/widgets/design_system.dart';

enum _NoticeFilter { all, unread }

/// Destino permanente `Avisos` para comunicados y notificaciones del gimnasio.
class NoticesTabScreen extends ConsumerStatefulWidget {
  const NoticesTabScreen({super.key});

  @override
  ConsumerState<NoticesTabScreen> createState() => _NoticesTabScreenState();
}

class _NoticesTabScreenState extends ConsumerState<NoticesTabScreen> {
  _NoticeFilter _filter = _NoticeFilter.all;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<StudentDashboardSummary> summaryAsync = ref.watch(
      homeDashboardSummaryProvider,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        PzTopBar(title: l10n.navNotices),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenHorizontal,
              AppSpacing.s16,
              AppSpacing.screenHorizontal,
              112,
            ),
            child: summaryAsync.when(
              loading: () => const PzSkeletonCard(),
              error: (Object err, StackTrace st) => PzStatusView(
                kind: PzStatusKind.error,
                title: 'No pudimos consultar tus avisos',
                message: 'Intenta recargar esta sección.',
                primaryActionLabel: l10n.componentRetryAction,
                onPrimaryAction: () =>
                    ref.invalidate(homeDashboardSummaryProvider),
              ),
              data: (StudentDashboardSummary summary) {
                final List<InstitutionalNoticePreview> items =
                    _filter == _NoticeFilter.unread
                    ? summary.notices
                          .where((InstitutionalNoticePreview n) => n.isUnread)
                          .toList(growable: false)
                    : summary.notices;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    PzSegmentedControl<_NoticeFilter>(
                      options: const <PzSegmentOption<_NoticeFilter>>[
                        PzSegmentOption<_NoticeFilter>(
                          value: _NoticeFilter.all,
                          label: 'Todos',
                        ),
                        PzSegmentOption<_NoticeFilter>(
                          value: _NoticeFilter.unread,
                          label: 'No leídos',
                        ),
                      ],
                      selectedValue: _filter,
                      onChanged: (_NoticeFilter next) {
                        setState(() => _filter = next);
                      },
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    if (items.isEmpty)
                      const PzStatusView(
                        kind: PzStatusKind.empty,
                        title: 'Sin comunicados disponibles',
                        message: 'Cuando el equipo del gimnasio UTS publique avisos oficiales aparecerán en este espacio.',
                      )
                    else
                      ...items.map(
                        (InstitutionalNoticePreview notice) => Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppSpacing.s12,
                          ),
                          child: PzInfoCard(
                            title: notice.title,
                            description: notice.summary,
                            icon: Icons.notifications_active_outlined,
                            badge: PzBadge(
                              label: notice.isUnread
                                  ? 'No leído · ${notice.publishedLabel}'
                                  : notice.publishedLabel,
                              tone: notice.isUnread
                                  ? PzBadgeTone.wine
                                  : PzBadgeTone.neutral,
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
