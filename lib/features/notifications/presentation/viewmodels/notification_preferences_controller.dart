import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_state.dart';
import 'package:uts_powerzone/features/auth/presentation/viewmodels/auth_controller.dart';
import 'package:uts_powerzone/features/notifications/domain/entities/notification_failure.dart';
import 'package:uts_powerzone/features/notifications/domain/entities/notification_models.dart';
import 'package:uts_powerzone/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:uts_powerzone/features/notifications/domain/services/notification_permission_service.dart';
import 'package:uts_powerzone/features/notifications/presentation/providers/notifications_providers.dart';

/// Estado separado de preferencias de cuenta, permiso de SO y suscripcion push.
@immutable
class NotificationPreferencesUiState {
  const NotificationPreferencesUiState({
    this.isLoading = false,
    this.updatingCategory,
    this.preferences = const <NotificationCategoryPreference>[],
    this.permissionStatus = SystemNotificationPermissionStatus.notRequested,
    this.pushStatus = PushSubscriptionStatus.pendingIntegration,
    this.failure,
    this.actionFailure,
    this.actionMessage,
  });

  final bool isLoading;
  final NoticeCategory? updatingCategory;
  final List<NotificationCategoryPreference> preferences;
  final SystemNotificationPermissionStatus permissionStatus;
  final PushSubscriptionStatus pushStatus;
  final NotificationFailure? failure;
  final NotificationFailure? actionFailure;
  final String? actionMessage;

  bool get isBackendPending {
    final NotificationFailure? f = failure;
    return f is NotificationServiceUnavailableFailure && f.isBackendPending;
  }

  NotificationPreferencesUiState copyWith({
    bool? isLoading,
    NoticeCategory? updatingCategory,
    bool clearUpdatingCategory = false,
    List<NotificationCategoryPreference>? preferences,
    SystemNotificationPermissionStatus? permissionStatus,
    PushSubscriptionStatus? pushStatus,
    NotificationFailure? failure,
    bool clearFailure = false,
    NotificationFailure? actionFailure,
    bool clearActionFailure = false,
    String? actionMessage,
    bool clearActionMessage = false,
  }) {
    return NotificationPreferencesUiState(
      isLoading: isLoading ?? this.isLoading,
      updatingCategory: clearUpdatingCategory
          ? null
          : (updatingCategory ?? this.updatingCategory),
      preferences: preferences ?? this.preferences,
      permissionStatus: permissionStatus ?? this.permissionStatus,
      pushStatus: pushStatus ?? this.pushStatus,
      failure: clearFailure ? null : (failure ?? this.failure),
      actionFailure: clearActionFailure
          ? null
          : (actionFailure ?? this.actionFailure),
      actionMessage: clearActionMessage
          ? null
          : (actionMessage ?? this.actionMessage),
    );
  }
}

class NotificationPreferencesController
    extends Notifier<NotificationPreferencesUiState> {
  String? _loadedForUserId;
  bool _isDisposed = false;

  @override
  NotificationPreferencesUiState build() {
    _isDisposed = false;
    final AuthState authState = ref.watch(authControllerProvider);
    ref.watch(notificationsRepositoryProvider);

    ref.onDispose(() {
      _isDisposed = true;
    });

    final String userId = authState.user?.id ?? authState.session?.userId ?? '';
    if (!authState.hasVerifiedAccess || userId.isEmpty) {
      _loadedForUserId = null;
      return const NotificationPreferencesUiState();
    }

    if (_loadedForUserId != userId) {
      _loadedForUserId = userId;
      Future<void>.microtask(() {
        if (!_isDisposed) {
          load();
        }
      });
    }

    return const NotificationPreferencesUiState();
  }

  String _currentUserId() {
    final AuthState auth = ref.read(authControllerProvider);
    return auth.user?.id ?? auth.session?.userId ?? '';
  }

  Future<void> load() async {
    final String userId = _currentUserId();
    if (userId.isEmpty) return;

    state = state.copyWith(isLoading: true, clearFailure: true);
    final NotificationPermissionService permService = ref.read(
      notificationPermissionServiceProvider,
    );
    final SystemNotificationPermissionStatus permStatus = await permService
        .checkStatus();

    final NotificationsRepository repo = ref.read(
      notificationsRepositoryProvider,
    );
    try {
      final List<NotificationCategoryPreference> prefs = await repo
          .fetchPreferences(userId: userId);
      if (_isDisposed) return;
      state = state.copyWith(
        isLoading: false,
        preferences: prefs,
        permissionStatus: permStatus,
        pushStatus: PushSubscriptionStatus.pendingIntegration,
        clearFailure: true,
      );
    } on NotificationFailure catch (failure) {
      if (_isDisposed) return;
      state = state.copyWith(
        isLoading: false,
        permissionStatus: permStatus,
        pushStatus: PushSubscriptionStatus.pendingIntegration,
        failure: failure,
      );
    }
  }

  Future<bool> toggleCategory(NoticeCategory category, bool enabled) async {
    if (state.updatingCategory != null) return false;
    final String userId = _currentUserId();
    if (userId.isEmpty) return false;

    state = state.copyWith(
      updatingCategory: category,
      clearActionFailure: true,
      clearActionMessage: true,
    );
    final NotificationsRepository repo = ref.read(
      notificationsRepositoryProvider,
    );
    try {
      final NotificationCategoryPreference updated = await repo
          .updatePreference(
            userId: userId,
            category: category,
            enabled: enabled,
          );
      if (_isDisposed) return false;
      final List<NotificationCategoryPreference> nextList = state.preferences
          .map(
            (NotificationCategoryPreference p) =>
                p.category == category ? updated : p,
          )
          .toList(growable: false);
      state = state.copyWith(
        preferences: nextList,
        clearUpdatingCategory: true,
        actionMessage: 'Preferencia actualizada.',
      );
      return true;
    } on NotificationFailure catch (failure) {
      if (_isDisposed) return false;
      state = state.copyWith(
        clearUpdatingCategory: true,
        actionFailure: failure,
      );
      return false;
    }
  }

  Future<void> requestDevicePermission() async {
    final NotificationPermissionService permService = ref.read(
      notificationPermissionServiceProvider,
    );
    final SystemNotificationPermissionStatus next = await permService
        .requestPermission();
    if (_isDisposed) return;
    state = state.copyWith(permissionStatus: next);
  }

  Future<void> openSettings() async {
    final NotificationPermissionService permService = ref.read(
      notificationPermissionServiceProvider,
    );
    await permService.openSystemSettings();
  }

  Future<void> refreshPermissionOnly() async {
    final NotificationPermissionService permService = ref.read(
      notificationPermissionServiceProvider,
    );
    final SystemNotificationPermissionStatus next = await permService
        .checkStatus();
    if (_isDisposed) return;
    state = state.copyWith(permissionStatus: next);
  }

  void clearFeedback() {
    state = state.copyWith(clearActionFailure: true, clearActionMessage: true);
  }
}

final NotifierProvider<
  NotificationPreferencesController,
  NotificationPreferencesUiState
>
notificationPreferencesControllerProvider =
    NotifierProvider<
      NotificationPreferencesController,
      NotificationPreferencesUiState
    >(NotificationPreferencesController.new);
