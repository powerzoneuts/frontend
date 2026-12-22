import 'package:flutter/foundation.dart';
import 'package:uts_powerzone_dashboard/core/models/dash_domain_models.dart';
import 'package:uts_powerzone_dashboard/features/auth/domain/dash_auth_models.dart';

/// Instantanea unificada de datos del dashboard para mantener KPIs y tablas
/// consistentes en una misma fuente de verdad.
@immutable
class DashboardSnapshot {
  const DashboardSnapshot({
    required this.connectionStatus,
    required this.lastUpdatedAt,
    required this.settings,
    required this.slots,
    required this.bookings,
    required this.attendances,
    required this.users,
    required this.exercises,
    required this.routines,
    required this.progressEntries,
    required this.notices,
    this.isDemo = false,
  });

  final ConnectionStatus connectionStatus;
  final DateTime lastUpdatedAt;
  final GymSettings settings;
  final List<TimeSlot> slots;
  final List<BookingRecord> bookings;
  final List<AttendanceRecord> attendances;
  final List<ManagedUser> users;
  final List<ExerciseDefinition> exercises;
  final List<RoutineTemplate> routines;
  final List<ProgressEntry> progressEntries;
  final List<PublishedNotice> notices;
  final bool isDemo;

  int get openAttendanceCount =>
      attendances.where((AttendanceRecord a) => a.isOpen).length;

  int get activeBookingsCount => bookings
      .where((BookingRecord b) => b.state != BookingState.cancelled)
      .length;

  double get occupancyPercent => settings.maxCapacity > 0
      ? (openAttendanceCount / settings.maxCapacity * 100).clamp(0, 100)
      : 0;
}

class DashServiceException implements Exception {
  const DashServiceException(this.message, {this.isBackendPending = false});
  final String message;
  final bool isBackendPending;

  @override
  String toString() => message;
}

abstract interface class DashRepository {
  bool get isSimulated;
  Future<DashboardSnapshot> fetchSnapshot({required DashUser actor});
  Future<DashboardSnapshot> createSlot({
    required DashUser actor,
    required DateTime date,
    required int startHour,
    required int endHour,
    required int capacity,
  });
  Future<DashboardSnapshot> toggleSlotActive({
    required DashUser actor,
    required String slotId,
  });
  Future<DashboardSnapshot> cancelBooking({
    required DashUser actor,
    required String bookingId,
    required String reason,
  });
  Future<DashboardSnapshot> registerManualAttendance({
    required DashUser actor,
    required String bookingId,
    required String reason,
  });
  Future<DashboardSnapshot> updateUserRole({
    required DashUser actor,
    required String targetUserId,
    required DashRole newRole,
  });
  Future<DashboardSnapshot> toggleUserActive({
    required DashUser actor,
    required String targetUserId,
  });
  Future<DashboardSnapshot> assignStudentToTrainer({
    required DashUser actor,
    required String studentId,
    required String trainerId,
  });
  Future<DashboardSnapshot> saveExercise({
    required DashUser actor,
    required ExerciseDefinition exercise,
  });
  Future<DashboardSnapshot> saveRoutine({
    required DashUser actor,
    required RoutineTemplate routine,
  });
  Future<DashboardSnapshot> assignRoutineToStudent({
    required DashUser actor,
    required String routineId,
    required String studentId,
  });
  Future<DashboardSnapshot> publishNotice({
    required DashUser actor,
    required String title,
    required String body,
    required String audience,
  });
  Future<DashboardSnapshot> updateSettings({
    required DashUser actor,
    required GymSettings settings,
  });
}

/// Repositorio oficial `PROD` / `DEV normal` mientras F08-B no este conectado.
/// Falla de forma segura y honesta sin fabricar datos ni mutaciones locales.
class PendingBackendDashRepository implements DashRepository {
  const PendingBackendDashRepository();

  static const DashServiceException _pending = DashServiceException(
    'La integración con Supabase y Microsoft Entra ID aún no está disponible.',
    isBackendPending: true,
  );

  @override
  bool get isSimulated => false;

  @override
  Future<DashboardSnapshot> fetchSnapshot({required DashUser actor}) async =>
      throw _pending;

  @override
  Future<DashboardSnapshot> assignRoutineToStudent({
    required DashUser actor,
    required String routineId,
    required String studentId,
  }) async => throw _pending;

  @override
  Future<DashboardSnapshot> assignStudentToTrainer({
    required DashUser actor,
    required String studentId,
    required String trainerId,
  }) async => throw _pending;

  @override
  Future<DashboardSnapshot> cancelBooking({
    required DashUser actor,
    required String bookingId,
    required String reason,
  }) async => throw _pending;

  @override
  Future<DashboardSnapshot> createSlot({
    required DashUser actor,
    required DateTime date,
    required int startHour,
    required int endHour,
    required int capacity,
  }) async => throw _pending;

  @override
  Future<DashboardSnapshot> publishNotice({
    required DashUser actor,
    required String title,
    required String body,
    required String audience,
  }) async => throw _pending;

  @override
  Future<DashboardSnapshot> registerManualAttendance({
    required DashUser actor,
    required String bookingId,
    required String reason,
  }) async => throw _pending;

  @override
  Future<DashboardSnapshot> saveExercise({
    required DashUser actor,
    required ExerciseDefinition exercise,
  }) async => throw _pending;

  @override
  Future<DashboardSnapshot> saveRoutine({
    required DashUser actor,
    required RoutineTemplate routine,
  }) async => throw _pending;

  @override
  Future<DashboardSnapshot> toggleSlotActive({
    required DashUser actor,
    required String slotId,
  }) async => throw _pending;

  @override
  Future<DashboardSnapshot> toggleUserActive({
    required DashUser actor,
    required String targetUserId,
  }) async => throw _pending;

  @override
  Future<DashboardSnapshot> updateSettings({
    required DashUser actor,
    required GymSettings settings,
  }) async => throw _pending;

  @override
  Future<DashboardSnapshot> updateUserRole({
    required DashUser actor,
    required String targetUserId,
    required DashRole newRole,
  }) async => throw _pending;
}

/// Repositorio en memoria determinista exclusivo de `DEV Demo`.
///
/// Todas las mutaciones actualizan el mismo estado coherente de la sesión web.
/// Nunca se instancia ni se importa en producción.
class DevDemoDashRepository implements DashRepository {
  DevDemoDashRepository({DateTime Function()? nowProvider})
    : _now = nowProvider ?? DateTime.now {
    _seed();
  }

  final DateTime Function() _now;
  int _counter = 100;

  late GymSettings _settings;
  late List<TimeSlot> _slots;
  late List<BookingRecord> _bookings;
  late List<AttendanceRecord> _attendances;
  late List<ManagedUser> _users;
  late List<ExerciseDefinition> _exercises;
  late List<RoutineTemplate> _routines;
  late List<ProgressEntry> _progressEntries;
  late List<PublishedNotice> _notices;

  @override
  bool get isSimulated => true;

  void _seed() {
    final DateTime now = _now();
    final DateTime today = DateTime(now.year, now.month, now.day);

    _settings = const GymSettings(
      maxCapacity: 45,
      openingHour: 6,
      closingHour: 21,
      qrTtlSeconds: 30,
      geofenceRadiusMeters: 60,
      siteLabel:
          'Sede principal Bucaramanga · Bloque deportivo (referencia demo)',
      isPlaceholderGeofence: true,
    );

    _users = <ManagedUser>[
      const ManagedUser(
        id: 'admin-1',
        fullName: 'Carlos Méndez',
        email: 'carlos.mendez@uts.edu.co',
        role: DashRole.admin,
        isActive: true,
      ),
      const ManagedUser(
        id: 'trainer-1',
        fullName: 'Laura Ríos',
        email: 'laura.rios@uts.edu.co',
        role: DashRole.trainer,
        isActive: true,
      ),
      const ManagedUser(
        id: 'trainer-2',
        fullName: 'Andrés Salazar',
        email: 'andres.salazar@uts.edu.co',
        role: DashRole.trainer,
        isActive: true,
      ),
      const ManagedUser(
        id: 'stu-1',
        fullName: 'Camila Torres',
        email: 'camila.torres@correo.uts.edu.co',
        role: DashRole.student,
        isActive: true,
        assignedTrainerId: 'trainer-1',
        program: 'Ingeniería de Sistemas',
        surveyGoal: 'Fuerza e hipertrofia inicial',
      ),
      const ManagedUser(
        id: 'stu-2',
        fullName: 'Mateo Herrera',
        email: 'mateo.herrera@correo.uts.edu.co',
        role: DashRole.student,
        isActive: true,
        assignedTrainerId: 'trainer-1',
        program: 'Electrónica',
        surveyGoal: 'Acondicionamiento general',
      ),
      const ManagedUser(
        id: 'stu-3',
        fullName: 'Sofía Vargas',
        email: 'sofia.vargas@correo.uts.edu.co',
        role: DashRole.student,
        isActive: true,
        assignedTrainerId: 'trainer-2',
        program: 'Contaduría Pública',
        surveyGoal: 'Resistencia cardiovascular',
      ),
    ];

    _slots = <TimeSlot>[
      TimeSlot(
        id: 'slot-1',
        date: today,
        startHour: 7,
        endHour: 8,
        capacity: 30,
        bookedCount: 16,
        state: SlotState.active,
      ),
      TimeSlot(
        id: 'slot-2',
        date: today,
        startHour: 9,
        endHour: 10,
        capacity: 30,
        bookedCount: 27,
        state: SlotState.active,
      ),
      TimeSlot(
        id: 'slot-3',
        date: today,
        startHour: 14,
        endHour: 15,
        capacity: 30,
        bookedCount: 18,
        state: SlotState.active,
      ),
      TimeSlot(
        id: 'slot-4',
        date: today,
        startHour: 16,
        endHour: 17,
        capacity: 30,
        bookedCount: 30,
        state: SlotState.full,
      ),
      TimeSlot(
        id: 'slot-5',
        date: today,
        startHour: 18,
        endHour: 19,
        capacity: 30,
        bookedCount: 22,
        state: SlotState.active,
      ),
    ];

    _bookings = <BookingRecord>[
      const BookingRecord(
        id: 'bk-1',
        slotId: 'slot-2',
        slotLabel: '9:00 a. m. — 10:00 a. m.',
        studentId: 'stu-1',
        studentName: 'Camila Torres',
        state: BookingState.attended,
      ),
      const BookingRecord(
        id: 'bk-2',
        slotId: 'slot-3',
        slotLabel: '2:00 p. m. — 3:00 p. m.',
        studentId: 'stu-2',
        studentName: 'Mateo Herrera',
        state: BookingState.confirmed,
      ),
      const BookingRecord(
        id: 'bk-3',
        slotId: 'slot-5',
        slotLabel: '6:00 p. m. — 7:00 p. m.',
        studentId: 'stu-3',
        studentName: 'Sofía Vargas',
        state: BookingState.confirmed,
      ),
    ];

    _attendances = <AttendanceRecord>[
      AttendanceRecord(
        id: 'att-1',
        studentId: 'stu-1',
        studentName: 'Camila Torres',
        slotLabel: '9:00 a. m. — 10:00 a. m.',
        checkInAt: now.subtract(const Duration(minutes: 34)),
      ),
      AttendanceRecord(
        id: 'att-2',
        studentId: 'stu-2',
        studentName: 'Mateo Herrera',
        slotLabel: '7:00 a. m. — 8:00 a. m.',
        checkInAt: today.add(const Duration(hours: 7, minutes: 5)),
        checkOutAt: today.add(const Duration(hours: 7, minutes: 54)),
        durationMinutes: 49,
      ),
      AttendanceRecord(
        id: 'att-3',
        studentId: 'stu-3',
        studentName: 'Sofía Vargas',
        slotLabel: '7:00 a. m. — 8:00 a. m.',
        checkInAt: today.add(const Duration(hours: 7, minutes: 8)),
        checkOutAt: today.add(const Duration(hours: 8, minutes: 0)),
        durationMinutes: 52,
      ),
    ];

    _exercises = <ExerciseDefinition>[
      const ExerciseDefinition(
        id: 'ex-1',
        name: 'Press de pecho en máquina',
        muscleGroup: 'Pectoral',
        equipment: 'Máquina guiada',
        description: 'Empuje controlado manteniendo escápulas apoyadas.',
        isActive: true,
      ),
      const ExerciseDefinition(
        id: 'ex-2',
        name: 'Remo sentado con polea',
        muscleGroup: 'Espalda',
        equipment: 'Polea baja',
        description: 'Tracción hacia el abdomen con espalda neutra.',
        isActive: true,
      ),
      const ExerciseDefinition(
        id: 'ex-3',
        name: 'Sentadilla goblet',
        muscleGroup: 'Tren inferior',
        equipment: 'Mancuerna o pesa rusa',
        description: 'Flexión de rodilla y cadera manteniendo postura erguida.',
        isActive: true,
      ),
      const ExerciseDefinition(
        id: 'ex-4',
        name: 'Plancha abdominal frontal',
        muscleGroup: 'Zona media',
        equipment: 'Colchoneta',
        description: 'Sostener alineación neutra con respiración continua.',
        isActive: true,
      ),
    ];

    _routines = <RoutineTemplate>[
      const RoutineTemplate(
        id: 'rt-1',
        title: 'Fuerza e hipertrofia inicial',
        objective: 'Acondicionamiento general',
        dayLabel: 'Lunes y jueves',
        exercises: <RoutineExerciseEntry>[
          RoutineExerciseEntry(
            exerciseId: 'ex-1',
            exerciseName: 'Press de pecho en máquina',
            setsReps: '3 × 12',
            restLabel: '60 s',
          ),
          RoutineExerciseEntry(
            exerciseId: 'ex-2',
            exerciseName: 'Remo sentado con polea',
            setsReps: '3 × 12',
            restLabel: '60 s',
          ),
          RoutineExerciseEntry(
            exerciseId: 'ex-3',
            exerciseName: 'Sentadilla goblet',
            setsReps: '3 × 10',
            restLabel: '75 s',
          ),
        ],
        assignedStudentIds: <String>['stu-1'],
      ),
      const RoutineTemplate(
        id: 'rt-2',
        title: 'Resistencia y zona media',
        objective: 'Capacidad aeróbica base',
        dayLabel: 'Martes y viernes',
        exercises: <RoutineExerciseEntry>[
          RoutineExerciseEntry(
            exerciseId: 'ex-4',
            exerciseName: 'Plancha abdominal frontal',
            setsReps: '3 × 30 s',
            restLabel: '45 s',
          ),
        ],
        assignedStudentIds: <String>['stu-2'],
      ),
    ];

    _progressEntries = <ProgressEntry>[
      ProgressEntry(
        id: 'pr-1',
        studentId: 'stu-1',
        recordedAt: today.subtract(const Duration(days: 28)),
        weightKg: 65.4,
        waistCm: 77.2,
        note: 'Registro inicial de referencia.',
      ),
      ProgressEntry(
        id: 'pr-2',
        studentId: 'stu-1',
        recordedAt: today.subtract(const Duration(days: 14)),
        weightKg: 64.9,
        waistCm: 76.6,
      ),
      ProgressEntry(
        id: 'pr-3',
        studentId: 'stu-1',
        recordedAt: today.subtract(const Duration(days: 2)),
        weightKg: 64.2,
        waistCm: 75.9,
        note: 'Constancia en sesiones semanales.',
      ),
      ProgressEntry(
        id: 'pr-4',
        studentId: 'stu-2',
        recordedAt: today.subtract(const Duration(days: 3)),
        weightKg: 74.0,
      ),
    ];

    _notices = <PublishedNotice>[
      PublishedNotice(
        id: 'nt-1',
        title: 'Recordatorio de carné institucional y toalla personal',
        body: 'Se recomienda asistir con hidratación y toalla personal para el uso regular de las máquinas.',
        audience: 'Todos los estudiantes',
        recipientCount: 342,
        publishedAt: now.subtract(const Duration(hours: 3)),
        authorName: 'Carlos Méndez',
      ),
      PublishedNotice(
        id: 'nt-2',
        title: 'Franjas de mayor afluencia en la tarde',
        body: 'Entre 4:00 p. m. y 6:00 p. m. se presenta mayor ocupación. Verifica disponibilidad antes de desplazarte.',
        audience: 'Estudiantes con reserva hoy',
        recipientCount: 94,
        publishedAt: now.subtract(const Duration(days: 1)),
        authorName: 'Laura Ríos',
      ),
    ];
  }

  DashboardSnapshot _snapshot() => DashboardSnapshot(
    connectionStatus: ConnectionStatus.demoLocal,
    lastUpdatedAt: _now(),
    settings: _settings,
    slots: List<TimeSlot>.unmodifiable(_slots),
    bookings: List<BookingRecord>.unmodifiable(_bookings),
    attendances: List<AttendanceRecord>.unmodifiable(_attendances),
    users: List<ManagedUser>.unmodifiable(_users),
    exercises: List<ExerciseDefinition>.unmodifiable(_exercises),
    routines: List<RoutineTemplate>.unmodifiable(_routines),
    progressEntries: List<ProgressEntry>.unmodifiable(_progressEntries),
    notices: List<PublishedNotice>.unmodifiable(_notices),
    isDemo: true,
  );

  void _requireAdmin(DashUser actor) {
    if (actor.role != DashRole.admin) {
      throw const DashServiceException(
        'Esta acción requiere rol de Administrador.',
      );
    }
  }

  @override
  Future<DashboardSnapshot> fetchSnapshot({required DashUser actor}) async =>
      _snapshot();

  @override
  Future<DashboardSnapshot> createSlot({
    required DashUser actor,
    required DateTime date,
    required int startHour,
    required int endHour,
    required int capacity,
  }) async {
    _requireAdmin(actor);
    if (endHour <= startHour) {
      throw const DashServiceException(
        'La hora de fin debe ser posterior a la hora de inicio.',
      );
    }
    if (capacity <= 0 || capacity > _settings.maxCapacity) {
      throw DashServiceException(
        'El cupo debe estar entre 1 y ${_settings.maxCapacity}.',
      );
    }
    final bool conflict = _slots.any(
      (TimeSlot s) =>
          s.date.year == date.year &&
          s.date.month == date.month &&
          s.date.day == date.day &&
          startHour < s.endHour &&
          endHour > s.startHour,
    );
    if (conflict) {
      throw const DashServiceException(
        'Ya existe una franja que se cruza con ese horario.',
      );
    }
    _counter += 1;
    _slots.add(
      TimeSlot(
        id: 'slot-$_counter',
        date: date,
        startHour: startHour,
        endHour: endHour,
        capacity: capacity,
        bookedCount: 0,
        state: SlotState.active,
      ),
    );
    _slots.sort((TimeSlot a, TimeSlot b) => a.startHour.compareTo(b.startHour));
    return _snapshot();
  }

  @override
  Future<DashboardSnapshot> toggleSlotActive({
    required DashUser actor,
    required String slotId,
  }) async {
    _requireAdmin(actor);
    final int idx = _slots.indexWhere((TimeSlot s) => s.id == slotId);
    if (idx == -1) throw const DashServiceException('Franja no encontrada.');
    final TimeSlot current = _slots[idx];
    final SlotState next = current.state == SlotState.inactive
        ? (current.bookedCount >= current.capacity
              ? SlotState.full
              : SlotState.active)
        : SlotState.inactive;
    _slots[idx] = current.copyWith(state: next);
    return _snapshot();
  }

  @override
  Future<DashboardSnapshot> cancelBooking({
    required DashUser actor,
    required String bookingId,
    required String reason,
  }) async {
    if (reason.trim().isEmpty) {
      throw const DashServiceException('Indica el motivo de cancelación.');
    }
    final int idx = _bookings.indexWhere(
      (BookingRecord b) => b.id == bookingId,
    );
    if (idx == -1) throw const DashServiceException('Reserva no encontrada.');
    final BookingRecord current = _bookings[idx];
    if (current.state == BookingState.cancelled) {
      throw const DashServiceException('La reserva ya está cancelada.');
    }
    _bookings[idx] = current.copyWith(
      state: BookingState.cancelled,
      cancelReason: reason.trim(),
    );
    final int slotIdx = _slots.indexWhere(
      (TimeSlot s) => s.id == current.slotId,
    );
    if (slotIdx != -1 && _slots[slotIdx].bookedCount > 0) {
      final TimeSlot s = _slots[slotIdx];
      _slots[slotIdx] = s.copyWith(
        bookedCount: s.bookedCount - 1,
        state: s.state == SlotState.full ? SlotState.active : s.state,
      );
    }
    return _snapshot();
  }

  @override
  Future<DashboardSnapshot> registerManualAttendance({
    required DashUser actor,
    required String bookingId,
    required String reason,
  }) async {
    if (reason.trim().isEmpty) {
      throw const DashServiceException(
        'Indica el motivo del registro manual de asistencia.',
      );
    }
    final int idx = _bookings.indexWhere(
      (BookingRecord b) => b.id == bookingId,
    );
    if (idx == -1) throw const DashServiceException('Reserva no encontrada.');
    final BookingRecord bk = _bookings[idx];
    if (bk.state != BookingState.confirmed) {
      throw const DashServiceException(
        'Solo se puede registrar asistencia manual sobre una reserva confirmada.',
      );
    }
    _bookings[idx] = bk.copyWith(state: BookingState.attended);
    _counter += 1;
    _attendances.insert(
      0,
      AttendanceRecord(
        id: 'att-$_counter',
        studentId: bk.studentId,
        studentName: bk.studentName,
        slotLabel: bk.slotLabel,
        checkInAt: _now(),
        manualEntry: true,
        manualReason: reason.trim(),
      ),
    );
    return _snapshot();
  }

  @override
  Future<DashboardSnapshot> updateUserRole({
    required DashUser actor,
    required String targetUserId,
    required DashRole newRole,
  }) async {
    _requireAdmin(actor);
    if (actor.id == targetUserId && newRole != DashRole.admin) {
      throw const DashServiceException(
        'No puedes quitarte el rol de Administrador a ti mismo.',
      );
    }
    final int idx = _users.indexWhere((ManagedUser u) => u.id == targetUserId);
    if (idx == -1) throw const DashServiceException('Usuario no encontrado.');
    final ManagedUser target = _users[idx];
    final int activeAdmins = _users
        .where((ManagedUser u) => u.role == DashRole.admin && u.isActive)
        .length;
    if (target.role == DashRole.admin &&
        newRole != DashRole.admin &&
        activeAdmins <= 1) {
      throw const DashServiceException(
        'El sistema debe conservar al menos un Administrador activo.',
      );
    }
    _users[idx] = target.copyWith(role: newRole);
    return _snapshot();
  }

  @override
  Future<DashboardSnapshot> toggleUserActive({
    required DashUser actor,
    required String targetUserId,
  }) async {
    _requireAdmin(actor);
    if (actor.id == targetUserId) {
      throw const DashServiceException(
        'No puedes suspender tu propia cuenta activa.',
      );
    }
    final int idx = _users.indexWhere((ManagedUser u) => u.id == targetUserId);
    if (idx == -1) throw const DashServiceException('Usuario no encontrado.');
    final ManagedUser target = _users[idx];
    _users[idx] = target.copyWith(isActive: !target.isActive);
    return _snapshot();
  }

  @override
  Future<DashboardSnapshot> assignStudentToTrainer({
    required DashUser actor,
    required String studentId,
    required String trainerId,
  }) async {
    _requireAdmin(actor);
    final int idx = _users.indexWhere((ManagedUser u) => u.id == studentId);
    if (idx == -1) {
      throw const DashServiceException('Estudiante no encontrado.');
    }
    _users[idx] = _users[idx].copyWith(assignedTrainerId: trainerId);
    return _snapshot();
  }

  @override
  Future<DashboardSnapshot> saveExercise({
    required DashUser actor,
    required ExerciseDefinition exercise,
  }) async {
    if (exercise.name.trim().isEmpty || exercise.muscleGroup.trim().isEmpty) {
      throw const DashServiceException(
        'Nombre y grupo muscular son obligatorios.',
      );
    }
    final int idx = _exercises.indexWhere(
      (ExerciseDefinition e) => e.id == exercise.id,
    );
    if (idx == -1) {
      _counter += 1;
      _exercises.add(exercise.copyWith());
    } else {
      _exercises[idx] = exercise;
    }
    return _snapshot();
  }

  @override
  Future<DashboardSnapshot> saveRoutine({
    required DashUser actor,
    required RoutineTemplate routine,
  }) async {
    if (routine.title.trim().isEmpty || routine.exercises.isEmpty) {
      throw const DashServiceException(
        'La rutina requiere un título y al menos un ejercicio.',
      );
    }
    final int idx = _routines.indexWhere(
      (RoutineTemplate r) => r.id == routine.id,
    );
    if (idx == -1) {
      _routines.add(routine);
    } else {
      _routines[idx] = routine;
    }
    return _snapshot();
  }

  @override
  Future<DashboardSnapshot> assignRoutineToStudent({
    required DashUser actor,
    required String routineId,
    required String studentId,
  }) async {
    if (!DashPermissions.canAssignRoutines(actor.role)) {
      throw const DashServiceException(
        'Solo un Entrenador autorizado puede asignar rutinas.',
      );
    }
    final ManagedUser? student = _users
        .where((ManagedUser u) => u.id == studentId)
        .firstOrNull;
    if (student == null || student.assignedTrainerId != actor.id) {
      throw const DashServiceException(
        'No tienes autorización sobre este estudiante.',
      );
    }
    final int idx = _routines.indexWhere(
      (RoutineTemplate r) => r.id == routineId,
    );
    if (idx == -1) throw const DashServiceException('Rutina no encontrada.');
    final RoutineTemplate current = _routines[idx];
    final Set<String> updated = <String>{
      ...current.assignedStudentIds,
      studentId,
    };
    _routines[idx] = current.copyWith(assignedStudentIds: updated.toList());
    return _snapshot();
  }

  @override
  Future<DashboardSnapshot> publishNotice({
    required DashUser actor,
    required String title,
    required String body,
    required String audience,
  }) async {
    if (title.trim().isEmpty || body.trim().isEmpty) {
      throw const DashServiceException(
        'Título y contenido del comunicado son obligatorios.',
      );
    }
    _counter += 1;
    final int recipients = audience == 'Todos los estudiantes'
        ? 342
        : (audience == 'Estudiantes asignados' ? 28 : 94);
    _notices.insert(
      0,
      PublishedNotice(
        id: 'nt-$_counter',
        title: title.trim(),
        body: body.trim(),
        audience: audience,
        recipientCount: recipients,
        publishedAt: _now(),
        authorName: actor.fullName,
      ),
    );
    return _snapshot();
  }

  @override
  Future<DashboardSnapshot> updateSettings({
    required DashUser actor,
    required GymSettings settings,
  }) async {
    _requireAdmin(actor);
    if (settings.maxCapacity < 5 || settings.maxCapacity > 300) {
      throw const DashServiceException(
        'El aforo máximo debe estar entre 5 y 300 personas.',
      );
    }
    if (settings.qrTtlSeconds < 15 || settings.qrTtlSeconds > 180) {
      throw const DashServiceException(
        'La vigencia del QR debe estar entre 15 y 180 segundos.',
      );
    }
    if (settings.geofenceRadiusMeters < 20 ||
        settings.geofenceRadiusMeters > 500) {
      throw const DashServiceException(
        'El radio de geocerca debe estar entre 20 y 500 metros.',
      );
    }
    _settings = settings;
    return _snapshot();
  }
}
