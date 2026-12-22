import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone/app/router/app_routes.dart';
import 'package:uts_powerzone/core/utils/spanish_date_formatter.dart';
import 'package:uts_powerzone/features/notifications/domain/entities/notification_models.dart';
import 'package:uts_powerzone/features/notifications/presentation/providers/notifications_providers.dart';
import 'package:uts_powerzone/features/notifications/presentation/viewmodels/notices_controller.dart';
import 'package:uts_powerzone/l10n/app_localizations.dart';
import 'package:uts_powerzone/shared/widgets/design_system.dart';

/// Destino permanente `Avisos` unificado con campana e insignia de Inicio.
class NoticesTabScreen extends ConsumerWidget {
  const NoticesTabScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final NoticesUiState state = ref.watch(noticesControllerProvider);
    final NoticesController controller = ref.read(
      noticesControllerProvider.notifier,
    );
    final DateTime referenceNow = ref.watch(notificationsClockProvider)();
    final List<NoticeItem> visible = state.visibleItems;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        PzTopBar(
          title: l10n.navNotices,
          actions: <Widget>[
            IconButton(
              tooltip: 'Actualizar avisos',
              onPressed: state.isLoading ? null : controller.refresh,
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: controller.refresh,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenHorizontal,
                AppSpacing.s16,
                AppSpacing.screenHorizontal,
                116,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  if (state.isDemoData) ...<Widget>[
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: PzBadge(
                        label: 'Demostración · Avisos ficticios',
                        tone: PzBadgeTone.info,
                        icon: Icons.visibility_outlined,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s12),
                  ],
                  if (state.actionFailure != null) ...<Widget>[
                    _ErrorBanner(
                      message: state.actionFailure!.message,
                      onDismiss: controller.clearActionFailure,
                    ),
                    const SizedBox(height: AppSpacing.s12),
                  ],
                  if (state.isLoading && state.items.isEmpty)
                    const PzSkeletonCard()
                  else if (state.isBackendPending)
                    PzStatusView(
                      kind: PzStatusKind.pending,
                      title: 'No podemos consultar tus avisos en este momento',
                      message: state.failure?.message ?? 'La integración institucional de avisos todavía no está disponible.',
                      primaryActionLabel: 'Reintentar',
                      onPrimaryAction: controller.refresh,
                      secondaryActionLabel: 'Ir a Inicio',
                      onSecondaryAction: () => context.go(AppRoutes.home),
                    )
                  else if (state.failure != null && state.items.isEmpty)
                    PzStatusView(
                      kind: PzStatusKind.error,
                      title: 'No pudimos consultar tus avisos',
                      message: state.failure!.message,
                      primaryActionLabel: l10n.componentRetryAction,
                      onPrimaryAction: controller.refresh,
                    )
                  else ...<Widget>[
                    PzSegmentedControl<NoticeFilter>(
                      options: <PzSegmentOption<NoticeFilter>>[
                        const PzSegmentOption<NoticeFilter>(
                          value: NoticeFilter.all,
                          label: 'Todos',
                        ),
                        PzSegmentOption<NoticeFilter>(
                          value: NoticeFilter.unread,
                          label: state.unreadCount > 0
                              ? 'No leídos (${state.unreadCount})'
                              : 'No leídos',
                        ),
                      ],
                      selectedValue: state.filter,
                      onChanged: controller.setFilter,
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    if (visible.isEmpty)
                      PzStatusView(
                        kind: PzStatusKind.empty,
                        title: state.filter == NoticeFilter.unread
                            ? 'Estás al día'
                            : 'Sin comunicados disponibles',
                        message: state.filter == NoticeFilter.unread
                            ? 'No tienes avisos sin leer en este momento.'
                            : 'Cuando el equipo del gimnasio UTS publique avisos oficiales aparecerán en este espacio.',
                      )
                    else ...<Widget>[
                      for (final NoticeItem notice in visible) ...<Widget>[
                        _NoticeCard(
                          notice: notice,
                          dateLabel: SpanishDateFormatter.relativeDayLabel(
                            notice.publishedAt,
                            referenceNow,
                          ),
                          isMarking: state.markingNoticeId == notice.id,
                          onTap: () => _openNoticeDetail(
                            context,
                            notice,
                            referenceNow,
                            controller,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.s12),
                      ],
                      if (state.hasMore && state.filter == NoticeFilter.all)
                        PzSecondaryButton(
                          label: 'Cargar más avisos',
                          icon: Icons.expand_more_rounded,
                          isLoading: state.isLoadingMore,
                          onPressed: state.isLoadingMore
                              ? null
                              : controller.loadMore,
                        ),
                    ],
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _openNoticeDetail(
    BuildContext context,
    NoticeItem notice,
    DateTime referenceNow,
    NoticesController controller,
  ) async {
    if (!notice.isRead) {
      await controller.markAsRead(notice.id);
    }
    if (!context.mounted) return;

    final String? routePath = notice.targetRoute.routePath;
    final String? actionLabel = notice.targetRoute.actionLabel;

    await showPzBottomSheet<void>(
      context: context,
      title: notice.title,
      builder: (BuildContext sheetContext) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s8,
            children: <Widget>[
              PzBadge(label: notice.category.label, tone: PzBadgeTone.info),
              PzBadge(
                label: SpanishDateFormatter.relativeDayLabel(
                  notice.publishedAt,
                  referenceNow,
                ),
                tone: PzBadgeTone.neutral,
              ),
              if (notice.isDemoData)
                const PzBadge(label: 'Demo', tone: PzBadgeTone.warning),
            ],
          ),
          const SizedBox(height: AppSpacing.s12),
          PzText(notice.body, variant: PzTextVariant.body),
          const SizedBox(height: AppSpacing.s16),
          if (routePath != null && actionLabel != null) ...<Widget>[
            PzPrimaryButton(
              label: actionLabel,
              icon: Icons.arrow_forward_rounded,
              onPressed: () {
                Navigator.of(sheetContext).pop();
                if (routePath == AppRoutes.routines ||
                    routePath == AppRoutes.progress) {
                  context.push(routePath);
                } else {
                  context.go(routePath);
                }
              },
            ),
            const SizedBox(height: AppSpacing.s8),
          ],
          PzSecondaryButton(
            label: 'Cerrar',
            onPressed: () => Navigator.of(sheetContext).pop(),
          ),
        ],
      ),
    );
  }
}

class _NoticeCard extends StatelessWidget {
  const _NoticeCard({
    required this.notice,
    required this.dateLabel,
    required this.isMarking,
    required this.onTap,
  });

  final NoticeItem notice;
  final String dateLabel;
  final bool isMarking;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      onTap: isMarking ? null : onTap,
      child: PzInfoCard(
        title: notice.title,
        description: notice.summary,
        icon: notice.isRead
            ? Icons.notifications_none_rounded
            : Icons.notifications_active_outlined,
        badge: Wrap(
          spacing: AppSpacing.s8,
          runSpacing: AppSpacing.s4,
          children: <Widget>[
            PzBadge(
              label: notice.isRead
                  ? 'Leído · $dateLabel'
                  : 'No leído · $dateLabel',
              tone: notice.isRead ? PzBadgeTone.neutral : PzBadgeTone.wine,
            ),
            PzBadge(label: notice.category.label, tone: PzBadgeTone.info),
          ],
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message, required this.onDismiss});

  final String message;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s12),
      decoration: BoxDecoration(
        color: colors.errorContainer,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Row(
        children: <Widget>[
          Icon(Icons.error_outline_rounded, color: colors.onErrorContainer),
          const SizedBox(width: AppSpacing.s8),
          Expanded(
            child: PzText(
              message,
              variant: PzTextVariant.bodySecondary,
              color: colors.onErrorContainer,
            ),
          ),
          IconButton(
            tooltip: 'Cerrar aviso',
            onPressed: onDismiss,
            icon: Icon(Icons.close_rounded, color: colors.onErrorContainer),
          ),
        ],
      ),
    );
  }
}
