import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uts_powerzone/core/utils/spanish_date_formatter.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_state.dart';
import 'package:uts_powerzone/features/auth/presentation/viewmodels/auth_controller.dart';
import 'package:uts_powerzone/features/schedules/domain/entities/schedule_failure.dart';
import 'package:uts_powerzone/features/schedules/domain/entities/schedule_models.dart';
import 'package:uts_powerzone/features/schedules/domain/repositories/schedules_repository.dart';
import 'package:uts_powerzone/features/schedules/presentation/providers/schedules_providers.dart';

/// Segmento interno de la pestaña permanente `Horarios` (sin sexta pestaña).
enum SchedulesTabSegment { availability, myBookings }

/// Estado completo de la pantalla `Horarios` (`F05-A`).
@immutable
class SchedulesUiState {
  const SchedulesUiState({
    required this.selectedDate,
    this.activeSegment = SchedulesTabSegment.availability,
    this.isLoadingDay = false,
    this.dayAvailability,
    this.dayFailure,
    this.isLoadingReservations = false,
    this.isLoadingMorePast = false,
    this.upcomingBookings = const <ReservationRecord>[],
    this.pastBookings = const <ReservationRecord>[],
    this.pastPage = 0,
    this.hasMorePast = false,
    this.reservationsFailure,
    this.isMutating = false,
    this.actionMessage,
    this.actionFailure,
    this.modifyingBooking,
    this.lastCreatedBooking,
  });

  final DateTime selectedDate;
  final SchedulesTabSegment activeSegment;
  final bool isLoadingDay;
  final ScheduleDayAvailability? dayAvailability;
  final ScheduleFailure? dayFailure;
  final bool isLoadingReservations;
  final bool isLoadingMorePast;
  final List<ReservationRecord> upcomingBookings;
  final List<ReservationRecord> pastBookings;
  final int pastPage;
  final bool hasMorePast;
  final ScheduleFailure? reservationsFailure;
  final bool isMutating;
  final String? actionMessage;
  final ScheduleFailure? actionFailure;
  final ReservationRecord? modifyingBooking;
  final ReservationRecord? lastCreatedBooking;

  bool get isBackendPending {
    final ScheduleFailure? df = dayFailure;
    if (df is ScheduleServiceUnavailableFailure && df.isBackendPending) {
      return true;
    }
    final ScheduleFailure? rf = reservationsFailure;
    if (rf is ScheduleServiceUnavailableFailure && rf.isBackendPending) {
      return true;
    }
    return dayAvailability?.isBackendPending ?? false;
  }

  SchedulesUiState copyWith({
    DateTime? selectedDate,
    SchedulesTabSegment? activeSegment,
    bool? isLoadingDay,
    ScheduleDayAvailability? dayAvailability,
    ScheduleFailure? dayFailure,
    bool clearDayFailure = false,
    bool? isLoadingReservations,
    bool? isLoadingMorePast,
    List<ReservationRecord>? upcomingBookings,
    List<ReservationRecord>? pastBookings,
    int? pastPage,
    bool? hasMorePast,
    ScheduleFailure? reservationsFailure,
    bool clearReservationsFailure = false,
    bool? isMutating,
    String? actionMessage,
    bool clearActionMessage = false,
    ScheduleFailure? actionFailure,
    bool clearActionFailure = false,
    ReservationRecord? modifyingBooking,
    bool clearModifyingBooking = false,
    ReservationRecord? lastCreatedBooking,
    bool clearLastCreatedBooking = false,
  }) {
    return SchedulesUiState(
      selectedDate: selectedDate ?? this.selectedDate,
      activeSegment: activeSegment ?? this.activeSegment,
      isLoadingDay: isLoadingDay ?? this.isLoadingDay,
      dayAvailability: dayAvailability ?? this.dayAvailability,
      dayFailure: clearDayFailure ? null : (dayFailure ?? this.dayFailure),
      isLoadingReservations:
          isLoadingReservations ?? this.isLoadingReservations,
      isLoadingMorePast: isLoadingMorePast ?? this.isLoadingMorePast,
      upcomingBookings: upcomingBookings ?? this.upcomingBookings,
      pastBookings: pastBookings ?? this.pastBookings,
      pastPage: pastPage ?? this.pastPage,
      hasMorePast: hasMorePast ?? this.hasMorePast,
      reservationsFailure: clearReservationsFailure
          ? null
          : (reservationsFailure ?? this.reservationsFailure),
      isMutating: isMutating ?? this.isMutating,
      actionMessage: clearActionMessage
          ? null
          : (actionMessage ?? this.actionMessage),
      actionFailure: clearActionFailure
          ? null
          : (actionFailure ?? this.actionFailure),
      modifyingBooking: clearModifyingBooking
          ? null
          : (modifyingBooking ?? this.modifyingBooking),
      lastCreatedBooking: clearLastCreatedBooking
          ? null
          : (lastCreatedBooking ?? this.lastCreatedBooking),
    );
  }
}

/// Controlador MVVM de Horarios y Reservas (`F05-A`).
class SchedulesController extends Notifier<SchedulesUiState> {
  static const int _pageSize = 5;

  String? _loadedForUserId;
  bool _isDisposed = false;

  DateTime _now() => ref.read(schedulesClockProvider)();

  @override
  SchedulesUiState build() {
    _isDisposed = false;
    final AuthState authState = ref.watch(authControllerProvider);
    ref.watch(schedulesRepositoryProvider);

    ref.onDispose(() {
      _isDisposed = true;
    });

    final DateTime today = SpanishDateFormatter.dateOnly(_now());
    final String userId = authState.user?.id ?? authState.session?.userId ?? '';

    if (!authState.hasVerifiedAccess || userId.isEmpty) {
      _loadedForUserId = null;
      return SchedulesUiState(selectedDate: today);
    }

    if (_loadedForUserId != userId) {
      _loadedForUserId = userId;
      Future<void>.microtask(() {
        if (!_isDisposed) {
          loadInitial();
        }
      });
    }

    return SchedulesUiState(selectedDate: today);
  }

  String _currentUserId() {
    final AuthState auth = ref.read(authControllerProvider);
    return auth.user?.id ?? auth.session?.userId ?? '';
  }

  Future<void> loadInitial() async {
    await Future.wait<void>(<Future<void>>[
      refreshAvailability(date: state.selectedDate),
      refreshReservations(),
    ]);
  }

  void selectSegment(SchedulesTabSegment segment) {
    state = state.copyWith(activeSegment: segment, clearActionFailure: true);
  }

  Future<void> selectDate(DateTime date) async {
    final DateTime normalized = SpanishDateFormatter.dateOnly(date);
    state = state.copyWith(
      selectedDate: normalized,
      clearActionFailure: true,
      clearActionMessage: true,
    );
    await refreshAvailability(date: normalized);
  }

  Future<void> refreshAvailability({DateTime? date}) async {
    final String userId = _currentUserId();
    if (userId.isEmpty) return;

    final DateTime target = SpanishDateFormatter.dateOnly(
      date ?? state.selectedDate,
    );
    state = state.copyWith(isLoadingDay: true, clearDayFailure: true);
    final SchedulesRepository repo = ref.read(schedulesRepositoryProvider);

    try {
      final ScheduleDayAvailability result = await repo.fetchDayAvailability(
        userId: userId,
        date: target,
      );
      if (_isDisposed) return;
      state = state.copyWith(
        isLoadingDay: false,
        dayAvailability: result,
        clearDayFailure: true,
      );
    } on ScheduleFailure catch (failure) {
      if (_isDisposed) return;
      state = state.copyWith(isLoadingDay: false, dayFailure: failure);
    } catch (_) {
      if (_isDisposed) return;
      state = state.copyWith(
        isLoadingDay: false,
        dayFailure: const ScheduleNetworkFailure(
          message: 'Ocurrió un error al consultar la disponibilidad.',
        ),
      );
    }
  }

  Future<void> refreshReservations() async {
    final String userId = _currentUserId();
    if (userId.isEmpty) return;

    state = state.copyWith(
      isLoadingReservations: true,
      clearReservationsFailure: true,
    );
    final SchedulesRepository repo = ref.read(schedulesRepositoryProvider);

    try {
      final ReservationsPage page = await repo.fetchReservations(
        userId: userId,
        page: 0,
        pageSize: _pageSize,
      );
      if (_isDisposed) return;
      state = state.copyWith(
        isLoadingReservations: false,
        upcomingBookings: page.upcoming,
        pastBookings: page.past,
        pastPage: page.page,
        hasMorePast: page.hasMorePast,
        clearReservationsFailure: true,
      );
    } on ScheduleFailure catch (failure) {
      if (_isDisposed) return;
      state = state.copyWith(
        isLoadingReservations: false,
        reservationsFailure: failure,
      );
    } catch (_) {
      if (_isDisposed) return;
      state = state.copyWith(
        isLoadingReservations: false,
        reservationsFailure: const ScheduleNetworkFailure(
          message: 'Ocurrió un error al consultar tus reservas.',
        ),
      );
    }
  }

  Future<void> loadMorePastReservations() async {
    if (state.isLoadingMorePast || !state.hasMorePast) return;
    final String userId = _currentUserId();
    if (userId.isEmpty) return;

    state = state.copyWith(isLoadingMorePast: true);
    final SchedulesRepository repo = ref.read(schedulesRepositoryProvider);
    try {
      final ReservationsPage page = await repo.fetchReservations(
        userId: userId,
        page: state.pastPage + 1,
        pageSize: _pageSize,
      );
      if (_isDisposed) return;
      state = state.copyWith(
        isLoadingMorePast: false,
        pastBookings: <ReservationRecord>[...state.pastBookings, ...page.past],
        pastPage: page.page,
        hasMorePast: page.hasMorePast,
      );
    } on ScheduleFailure catch (failure) {
      if (_isDisposed) return;
      state = state.copyWith(isLoadingMorePast: false, actionFailure: failure);
    }
  }

  Future<BookingActionResult?> confirmReservation(String slotId) async {
    if (state.isMutating) return null;
    final String userId = _currentUserId();
    if (userId.isEmpty) return null;

    state = state.copyWith(
      isMutating: true,
      clearActionFailure: true,
      clearActionMessage: true,
      clearLastCreatedBooking: true,
    );
    final SchedulesRepository repo = ref.read(schedulesRepositoryProvider);

    try {
      final BookingActionResult result = await repo.createReservation(
        userId: userId,
        slotId: slotId,
      );
      if (_isDisposed) return null;
      state = state.copyWith(
        isMutating: false,
        actionMessage: result.message,
        lastCreatedBooking: result.booking,
        clearActionFailure: true,
      );
      ref.read(demoSchedulesRevisionProvider.notifier).bump();
      await loadInitial();
      return result;
    } on ScheduleFailure catch (failure) {
      if (_isDisposed) return null;
      state = state.copyWith(isMutating: false, actionFailure: failure);
      await refreshAvailability();
      return null;
    } catch (_) {
      if (_isDisposed) return null;
      state = state.copyWith(
        isMutating: false,
        actionFailure: const ScheduleNetworkFailure(
          message: 'No pudimos confirmar tu reserva. Intenta nuevamente.',
        ),
      );
      return null;
    }
  }

  Future<bool> confirmCancellation(String bookingId) async {
    if (state.isMutating) return false;
    final String userId = _currentUserId();
    if (userId.isEmpty) return false;

    state = state.copyWith(
      isMutating: true,
      clearActionFailure: true,
      clearActionMessage: true,
    );
    final SchedulesRepository repo = ref.read(schedulesRepositoryProvider);

    try {
      await repo.cancelReservation(userId: userId, bookingId: bookingId);
      if (_isDisposed) return false;
      state = state.copyWith(
        isMutating: false,
        actionMessage:
            'Reserva cancelada correctamente. El cupo fue actualizado.',
        clearActionFailure: true,
        clearLastCreatedBooking: true,
      );
      ref.read(demoSchedulesRevisionProvider.notifier).bump();
      await loadInitial();
      return true;
    } on ScheduleFailure catch (failure) {
      if (_isDisposed) return false;
      state = state.copyWith(isMutating: false, actionFailure: failure);
      await refreshReservations();
      return false;
    } catch (_) {
      if (_isDisposed) return false;
      state = state.copyWith(
        isMutating: false,
        actionFailure: const ScheduleNetworkFailure(
          message: 'No pudimos cancelar la reserva. Tu cupo sigue activo.',
        ),
      );
      return false;
    }
  }

  void startModifyingBooking(ReservationRecord booking) {
    final bool supportsAtomic =
        state.dayAvailability?.rules.supportsAtomicModification ?? false;
    if (!supportsAtomic) {
      state = state.copyWith(
        actionFailure: const ScheduleRejectedFailure(
          reason: ScheduleRejectionReason.modificationNotSupported,
          message: 'La modificación directa no está habilitada por el servicio actual. Tu reserva original permanece intacta.',
        ),
      );
      return;
    }
    state = state.copyWith(
      modifyingBooking: booking,
      activeSegment: SchedulesTabSegment.availability,
      clearActionFailure: true,
      actionMessage:
          'Selecciona la nueva franja horaria para cambiar tu reserva.',
    );
  }

  void cancelModifyingBooking() {
    state = state.copyWith(
      clearModifyingBooking: true,
      clearActionMessage: true,
    );
  }

  Future<BookingActionResult?> confirmModification(String newSlotId) async {
    final ReservationRecord? original = state.modifyingBooking;
    if (original == null || state.isMutating) return null;
    final String userId = _currentUserId();
    if (userId.isEmpty) return null;

    state = state.copyWith(
      isMutating: true,
      clearActionFailure: true,
      clearActionMessage: true,
    );
    final SchedulesRepository repo = ref.read(schedulesRepositoryProvider);

    try {
      final BookingActionResult result = await repo.modifyReservation(
        userId: userId,
        bookingId: original.bookingId,
        newSlotId: newSlotId,
      );
      if (_isDisposed) return null;
      state = state.copyWith(
        isMutating: false,
        clearModifyingBooking: true,
        actionMessage: result.message,
        lastCreatedBooking: result.booking,
        activeSegment: SchedulesTabSegment.myBookings,
        clearActionFailure: true,
      );
      ref.read(demoSchedulesRevisionProvider.notifier).bump();
      await loadInitial();
      return result;
    } on ScheduleFailure catch (failure) {
      if (_isDisposed) return null;
      state = state.copyWith(isMutating: false, actionFailure: failure);
      await loadInitial();
      return null;
    } catch (_) {
      if (_isDisposed) return null;
      state = state.copyWith(
        isMutating: false,
        actionFailure: const ScheduleNetworkFailure(
          message: 'No pudimos cambiar la reserva. Tu franja original se mantiene sin cambios.',
        ),
      );
      return null;
    }
  }

  void clearActionFeedback() {
    state = state.copyWith(clearActionFailure: true, clearActionMessage: true);
  }

  Future<void> onAppResumed() async {
    await loadInitial();
  }
}

final NotifierProvider<SchedulesController, SchedulesUiState>
schedulesControllerProvider =
    NotifierProvider<SchedulesController, SchedulesUiState>(
      SchedulesController.new,
    );
