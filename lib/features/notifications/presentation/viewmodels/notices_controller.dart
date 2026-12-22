import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_state.dart';
import 'package:uts_powerzone/features/auth/presentation/viewmodels/auth_controller.dart';
import 'package:uts_powerzone/features/notifications/domain/entities/notification_failure.dart';
import 'package:uts_powerzone/features/notifications/domain/entities/notification_models.dart';
import 'package:uts_powerzone/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:uts_powerzone/features/notifications/presentation/providers/notifications_providers.dart';

enum NoticeFilter { all, unread }

/// Estado unificado de la bandeja de `Avisos` (`RF-30`).
@immutable
class NoticesUiState {
  const NoticesUiState({
    this.isLoading = false,
    this.isLoadingMore = false,
    this.items = const <NoticeItem>[],
    this.unreadCount = 0,
    this.page = 0,
    this.hasMore = false,
    this.filter = NoticeFilter.all,
    this.failure,
    this.actionFailure,
    this.markingNoticeId,
    this.isDemoData = false,
  });

  final bool isLoading;
  final bool isLoadingMore;
  final List<NoticeItem> items;
  final int unreadCount;
  final int page;
  final bool hasMore;
  final NoticeFilter filter;
  final NotificationFailure? failure;
  final NotificationFailure? actionFailure;
  final String? markingNoticeId;
  final bool isDemoData;

  bool get isBackendPending {
    final NotificationFailure? f = failure;
    return f is NotificationServiceUnavailableFailure && f.isBackendPending;
  }

  List<NoticeItem> get visibleItems => filter == NoticeFilter.unread
      ? items.where((NoticeItem n) => !n.isRead).toList(growable: false)
      : items;

  NoticesUiState copyWith({
    bool? isLoading,
    bool? isLoadingMore,
    List<NoticeItem>? items,
    int? unreadCount,
    int? page,
    bool? hasMore,
    NoticeFilter? filter,
    NotificationFailure? failure,
    bool clearFailure = false,
    NotificationFailure? actionFailure,
    bool clearActionFailure = false,
    String? markingNoticeId,
    bool clearMarkingNoticeId = false,
    bool? isDemoData,
  }) {
    return NoticesUiState(
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      items: items ?? this.items,
      unreadCount: unreadCount ?? this.unreadCount,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      filter: filter ?? this.filter,
      failure: clearFailure ? null : (failure ?? this.failure),
      actionFailure: clearActionFailure
          ? null
          : (actionFailure ?? this.actionFailure),
      markingNoticeId: clearMarkingNoticeId
          ? null
          : (markingNoticeId ?? this.markingNoticeId),
      isDemoData: isDemoData ?? this.isDemoData,
    );
  }
}

/// Controlador MVVM unificado de avisos, contador y lectura confirmada.
class NoticesController extends Notifier<NoticesUiState> {
  static const int _pageSize = 5;

  String? _loadedForUserId;
  bool _isDisposed = false;

  @override
  NoticesUiState build() {
    _isDisposed = false;
    final AuthState authState = ref.watch(authControllerProvider);
    ref.watch(notificationsRepositoryProvider);

    ref.onDispose(() {
      _isDisposed = true;
    });

    final String userId = authState.user?.id ?? authState.session?.userId ?? '';
    if (!authState.hasVerifiedAccess || userId.isEmpty) {
      _loadedForUserId = null;
      return const NoticesUiState();
    }

    if (_loadedForUserId != userId) {
      _loadedForUserId = userId;
      Future<void>.microtask(() {
        if (!_isDisposed) {
          refresh();
        }
      });
    }

    return const NoticesUiState();
  }

  String _currentUserId() {
    final AuthState auth = ref.read(authControllerProvider);
    return auth.user?.id ?? auth.session?.userId ?? '';
  }

  void setFilter(NoticeFilter filter) {
    state = state.copyWith(filter: filter, clearActionFailure: true);
  }

  void clearActionFailure() {
    state = state.copyWith(clearActionFailure: true);
  }

  List<NoticeItem> _mergeDeduplicated(
    List<NoticeItem> current,
    List<NoticeItem> incoming,
  ) {
    final Map<String, NoticeItem> byId = <String, NoticeItem>{
      for (final NoticeItem item in current) item.id: item,
    };
    for (final NoticeItem item in incoming) {
      byId[item.id] = item;
    }
    final List<NoticeItem> merged = byId.values.toList()
      ..sort(
        (NoticeItem a, NoticeItem b) => b.publishedAt.compareTo(a.publishedAt),
      );
    return merged;
  }

  Future<void> refresh() async {
    final String userId = _currentUserId();
    if (userId.isEmpty) return;

    state = state.copyWith(isLoading: true, clearFailure: true);
    final NotificationsRepository repo = ref.read(
      notificationsRepositoryProvider,
    );
    try {
      final NoticesPage result = await repo.fetchNotices(
        userId: userId,
        page: 0,
        pageSize: _pageSize,
      );
      if (_isDisposed) return;
      state = state.copyWith(
        isLoading: false,
        items: _mergeDeduplicated(const <NoticeItem>[], result.items),
        unreadCount: result.unreadCount,
        page: result.page,
        hasMore: result.hasMore,
        isDemoData: result.isDemoData,
        clearFailure: true,
      );
    } on NotificationFailure catch (failure) {
      if (_isDisposed) return;
      state = state.copyWith(isLoading: false, failure: failure);
    } catch (_) {
      if (_isDisposed) return;
      state = state.copyWith(
        isLoading: false,
        failure: const NotificationNetworkFailure(
          message: 'No pudimos consultar tus avisos en este momento.',
        ),
      );
    }
  }

  Future<void> loadMore() async {
    if (state.isLoadingMore || !state.hasMore) return;
    final String userId = _currentUserId();
    if (userId.isEmpty) return;

    state = state.copyWith(isLoadingMore: true, clearActionFailure: true);
    final NotificationsRepository repo = ref.read(
      notificationsRepositoryProvider,
    );
    try {
      final NoticesPage result = await repo.fetchNotices(
        userId: userId,
        page: state.page + 1,
        pageSize: _pageSize,
      );
      if (_isDisposed) return;
      state = state.copyWith(
        isLoadingMore: false,
        items: _mergeDeduplicated(state.items, result.items),
        unreadCount: result.unreadCount,
        page: result.page,
        hasMore: result.hasMore,
      );
    } on NotificationFailure catch (failure) {
      if (_isDisposed) return;
      state = state.copyWith(isLoadingMore: false, actionFailure: failure);
    }
  }

  /// Marca como leido solo tras confirmacion del repositorio.
  Future<bool> markAsRead(String noticeId) async {
    if (state.markingNoticeId == noticeId) return false;
    final NoticeItem? target = state.items
        .where((NoticeItem n) => n.id == noticeId)
        .firstOrNull;
    if (target == null || target.isRead) return true;

    final String userId = _currentUserId();
    if (userId.isEmpty) return false;

    state = state.copyWith(markingNoticeId: noticeId, clearActionFailure: true);
    final NotificationsRepository repo = ref.read(
      notificationsRepositoryProvider,
    );
    try {
      final int updatedUnread = await repo.markAsRead(
        userId: userId,
        noticeId: noticeId,
      );
      if (_isDisposed) return false;
      final List<NoticeItem> updatedItems = state.items
          .map(
            (NoticeItem n) => n.id == noticeId ? n.copyWith(isRead: true) : n,
          )
          .toList(growable: false);
      state = state.copyWith(
        items: updatedItems,
        unreadCount: updatedUnread,
        clearMarkingNoticeId: true,
        clearActionFailure: true,
      );
      ref.read(noticesRevisionProvider.notifier).bump();
      return true;
    } on NotificationFailure catch (failure) {
      if (_isDisposed) return false;
      state = state.copyWith(
        clearMarkingNoticeId: true,
        actionFailure: failure,
      );
      return false;
    } catch (_) {
      if (_isDisposed) return false;
      state = state.copyWith(
        clearMarkingNoticeId: true,
        actionFailure: const NotificationNetworkFailure(
          message:
              'No pudimos confirmar la lectura del aviso. Intenta de nuevo.',
        ),
      );
      return false;
    }
  }
}

final NotifierProvider<NoticesController, NoticesUiState>
noticesControllerProvider = NotifierProvider<NoticesController, NoticesUiState>(
  NoticesController.new,
);
