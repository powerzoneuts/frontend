import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone_dashboard/app/config/dash_config.dart';
import 'package:uts_powerzone_dashboard/core/data/dash_repository.dart';
import 'package:uts_powerzone_dashboard/features/auth/domain/dash_auth_models.dart';

final Provider<DashConfig> dashConfigProvider = Provider<DashConfig>(
  (Ref ref) => DashConfig.prod(),
);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.light;

  void toggle() {
    state = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
  }

  void setMode(ThemeMode mode) => state = mode;
}

final NotifierProvider<ThemeModeNotifier, ThemeMode> themeModeProvider =
    NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);

class ReduceTransparencyNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setValue(bool value) => state = value;
}

final NotifierProvider<ReduceTransparencyNotifier, bool>
reduceTransparencyProvider = NotifierProvider<ReduceTransparencyNotifier, bool>(
  ReduceTransparencyNotifier.new,
);

final Provider<DashRepository> dashRepositoryProvider =
    Provider<DashRepository>((Ref ref) {
      final DashConfig config = ref.watch(dashConfigProvider);
      if (config.enableDevSimulation && config.demoMode) {
        return DevDemoDashRepository();
      }
      return const PendingBackendDashRepository();
    });

class DashAuthController extends Notifier<DashAuthState> {
  @override
  DashAuthState build() {
    final DashConfig config = ref.watch(dashConfigProvider);
    if (!config.enableDevSimulation && !config.isSupabaseConfigured) {
      return const DashAuthState(
        status: DashAuthStatus.configurationPending,
        message: 'El acceso institucional con Microsoft Entra ID aún no está configurado en este entorno.',
      );
    }
    return DashAuthState(
      status: DashAuthStatus.unauthenticated,
      isDemo: config.demoMode,
    );
  }

  /// Inicia sesion en modo demostracion segun el rol del entrypoint (`admin`,
  /// `trainer`, `student` para probar rechazo). Bloqueado en `PROD`.
  void signInWithMicrosoft() {
    final DashConfig config = ref.read(dashConfigProvider);
    if (!config.enableDevSimulation || !config.demoMode) {
      state = const DashAuthState(
        status: DashAuthStatus.configurationPending,
        message: 'Autenticación institucional pendiente de credenciales Supabase y Microsoft Entra ID.',
      );
      return;
    }

    final DashRole? requested = DashRole.fromCode(
      config.demoRoleCode.isEmpty ? 'admin' : config.demoRoleCode,
    );

    if (requested == null) {
      state = const DashAuthState(
        status: DashAuthStatus.forbidden,
        isDemo: true,
        message: 'Rol inválido o no autorizado para operar el dashboard web.',
      );
      return;
    }

    if (!requested.canAccessDashboard) {
      state = const DashAuthState(
        status: DashAuthStatus.forbidden,
        isDemo: true,
        message: 'Las cuentas con rol Estudiante solo tienen acceso a la aplicación móvil UTS POWER ZONE.',
      );
      return;
    }

    final DashUser demoUser = requested == DashRole.admin
        ? const DashUser(
            id: 'admin-1',
            email: 'carlos.mendez@uts.edu.co',
            fullName: 'Carlos Méndez',
            role: DashRole.admin,
          )
        : const DashUser(
            id: 'trainer-1',
            email: 'laura.rios@uts.edu.co',
            fullName: 'Laura Ríos',
            role: DashRole.trainer,
          );

    state = DashAuthState(
      status: DashAuthStatus.authorized,
      user: demoUser,
      isDemo: true,
    );
  }

  void signOut() {
    final DashConfig config = ref.read(dashConfigProvider);
    state = DashAuthState(
      status: config.enableDevSimulation
          ? DashAuthStatus.unauthenticated
          : DashAuthStatus.configurationPending,
      isDemo: config.demoMode,
    );
    ref.invalidate(dashSnapshotControllerProvider);
  }
}

final NotifierProvider<DashAuthController, DashAuthState>
dashAuthControllerProvider =
    NotifierProvider<DashAuthController, DashAuthState>(DashAuthController.new);

@immutable
class DashDataState {
  const DashDataState({
    this.isLoading = false,
    this.isMutating = false,
    this.snapshot,
    this.errorMessage,
    this.isBackendPending = false,
    this.feedbackMessage,
  });

  final bool isLoading;
  final bool isMutating;
  final DashboardSnapshot? snapshot;
  final String? errorMessage;
  final bool isBackendPending;
  final String? feedbackMessage;

  DashDataState copyWith({
    bool? isLoading,
    bool? isMutating,
    DashboardSnapshot? snapshot,
    String? errorMessage,
    bool clearError = false,
    bool? isBackendPending,
    String? feedbackMessage,
    bool clearFeedback = false,
  }) => DashDataState(
    isLoading: isLoading ?? this.isLoading,
    isMutating: isMutating ?? this.isMutating,
    snapshot: snapshot ?? this.snapshot,
    errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    isBackendPending: isBackendPending ?? this.isBackendPending,
    feedbackMessage: clearFeedback
        ? null
        : (feedbackMessage ?? this.feedbackMessage),
  );
}

class DashSnapshotController extends Notifier<DashDataState> {
  String? _loadedForUserId;

  @override
  DashDataState build() {
    final DashAuthState auth = ref.watch(dashAuthControllerProvider);
    ref.watch(dashRepositoryProvider);

    if (!auth.hasDashboardAccess || auth.user == null) {
      _loadedForUserId = null;
      return const DashDataState();
    }
    if (_loadedForUserId != auth.user!.id) {
      _loadedForUserId = auth.user!.id;
      Future<void>.microtask(refresh);
    }
    return const DashDataState(isLoading: true);
  }

  Future<void> refresh() async {
    final DashUser? actor = ref.read(dashAuthControllerProvider).user;
    if (actor == null) return;
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final DashboardSnapshot snap = await ref
          .read(dashRepositoryProvider)
          .fetchSnapshot(actor: actor);
      state = state.copyWith(
        isLoading: false,
        snapshot: snap,
        isBackendPending: false,
        clearError: true,
      );
    } on DashServiceException catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.message,
        isBackendPending: e.isBackendPending,
      );
    }
  }

  Future<bool> _mutate(
    Future<DashboardSnapshot> Function(DashRepository repo, DashUser actor) op,
    String successMessage,
  ) async {
    if (state.isMutating) return false;
    final DashUser? actor = ref.read(dashAuthControllerProvider).user;
    if (actor == null) return false;
    state = state.copyWith(
      isMutating: true,
      clearError: true,
      clearFeedback: true,
    );
    try {
      final DashboardSnapshot updated = await op(
        ref.read(dashRepositoryProvider),
        actor,
      );
      state = state.copyWith(
        isMutating: false,
        snapshot: updated,
        feedbackMessage: successMessage,
        clearError: true,
      );
      return true;
    } on DashServiceException catch (e) {
      state = state.copyWith(
        isMutating: false,
        errorMessage: e.message,
        isBackendPending: e.isBackendPending,
      );
      return false;
    }
  }

  Future<bool> createSlot({
    required DateTime date,
    required int startHour,
    required int endHour,
    required int capacity,
  }) => _mutate(
    (DashRepository r, DashUser a) => r.createSlot(
      actor: a,
      date: date,
      startHour: startHour,
      endHour: endHour,
      capacity: capacity,
    ),
    'Franja creada correctamente.',
  );

  Future<bool> toggleSlotActive(String slotId) => _mutate(
    (DashRepository r, DashUser a) =>
        r.toggleSlotActive(actor: a, slotId: slotId),
    'Estado de franja actualizado.',
  );

  Future<bool> cancelBooking(String bookingId, String reason) => _mutate(
    (DashRepository r, DashUser a) =>
        r.cancelBooking(actor: a, bookingId: bookingId, reason: reason),
    'Reserva cancelada y cupo actualizado.',
  );

  Future<bool> registerManualAttendance(String bookingId, String reason) =>
      _mutate(
        (DashRepository r, DashUser a) => r.registerManualAttendance(
          actor: a,
          bookingId: bookingId,
          reason: reason,
        ),
        'Asistencia manual registrada.',
      );

  Future<bool> updateUserRole(String targetUserId, DashRole newRole) => _mutate(
    (DashRepository r, DashUser a) => r.updateUserRole(
      actor: a,
      targetUserId: targetUserId,
      newRole: newRole,
    ),
    'Rol actualizado.',
  );

  Future<bool> toggleUserActive(String targetUserId) => _mutate(
    (DashRepository r, DashUser a) =>
        r.toggleUserActive(actor: a, targetUserId: targetUserId),
    'Estado de cuenta actualizado.',
  );

  Future<bool> assignStudentToTrainer(String studentId, String trainerId) =>
      _mutate(
        (DashRepository r, DashUser a) => r.assignStudentToTrainer(
          actor: a,
          studentId: studentId,
          trainerId: trainerId,
        ),
        'Asignación de entrenador actualizada.',
      );

  Future<bool> saveExercise(dynamic exercise) => _mutate(
    (DashRepository r, DashUser a) =>
        r.saveExercise(actor: a, exercise: exercise),
    'Ejercicio guardado en el catálogo.',
  );

  Future<bool> saveRoutine(dynamic routine) => _mutate(
    (DashRepository r, DashUser a) => r.saveRoutine(actor: a, routine: routine),
    'Rutina guardada correctamente.',
  );

  Future<bool> assignRoutineToStudent(String routineId, String studentId) =>
      _mutate(
        (DashRepository r, DashUser a) => r.assignRoutineToStudent(
          actor: a,
          routineId: routineId,
          studentId: studentId,
        ),
        'Rutina asignada al estudiante.',
      );

  Future<bool> publishNotice({
    required String title,
    required String body,
    required String audience,
  }) => _mutate(
    (DashRepository r, DashUser a) =>
        r.publishNotice(actor: a, title: title, body: body, audience: audience),
    'Comunicado registrado (demostración, sin push real).',
  );

  Future<bool> updateSettings(dynamic settings) => _mutate(
    (DashRepository r, DashUser a) =>
        r.updateSettings(actor: a, settings: settings),
    'Configuración actualizada.',
  );

  void clearMessages() {
    state = state.copyWith(clearError: true, clearFeedback: true);
  }
}

final NotifierProvider<DashSnapshotController, DashDataState>
dashSnapshotControllerProvider =
    NotifierProvider<DashSnapshotController, DashDataState>(
      DashSnapshotController.new,
    );
