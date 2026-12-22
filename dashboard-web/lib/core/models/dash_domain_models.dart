import 'package:flutter/foundation.dart';
import 'package:uts_powerzone_dashboard/features/auth/domain/dash_auth_models.dart';

enum ConnectionStatus {
  demoLocal,
  pendingBackend,
  connected,
  reconnecting,
  offline,
}

enum SlotState { active, inactive, full }

enum BookingState { confirmed, attended, cancelled, noShow }

@immutable
class AttendanceRecord {
  const AttendanceRecord({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.slotLabel,
    required this.checkInAt,
    this.checkOutAt,
    this.durationMinutes,
    this.manualEntry = false,
    this.manualReason,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String slotLabel;
  final DateTime checkInAt;
  final DateTime? checkOutAt;
  final int? durationMinutes;
  final bool manualEntry;
  final String? manualReason;

  bool get isOpen => checkOutAt == null;
}

@immutable
class TimeSlot {
  const TimeSlot({
    required this.id,
    required this.date,
    required this.startHour,
    required this.endHour,
    required this.capacity,
    required this.bookedCount,
    required this.state,
  });

  final String id;
  final DateTime date;
  final int startHour;
  final int endHour;
  final int capacity;
  final int bookedCount;
  final SlotState state;

  String get timeLabel {
    String fmt(int h) => h == 12
        ? '12:00 p. m.'
        : (h > 12 ? '${h - 12}:00 p. m.' : '$h:00 a. m.');
    return '${fmt(startHour)} — ${fmt(endHour)}';
  }

  TimeSlot copyWith({int? capacity, int? bookedCount, SlotState? state}) =>
      TimeSlot(
        id: id,
        date: date,
        startHour: startHour,
        endHour: endHour,
        capacity: capacity ?? this.capacity,
        bookedCount: bookedCount ?? this.bookedCount,
        state: state ?? this.state,
      );
}

@immutable
class BookingRecord {
  const BookingRecord({
    required this.id,
    required this.slotId,
    required this.slotLabel,
    required this.studentId,
    required this.studentName,
    required this.state,
    this.cancelReason,
  });

  final String id;
  final String slotId;
  final String slotLabel;
  final String studentId;
  final String studentName;
  final BookingState state;
  final String? cancelReason;

  BookingRecord copyWith({BookingState? state, String? cancelReason}) =>
      BookingRecord(
        id: id,
        slotId: slotId,
        slotLabel: slotLabel,
        studentId: studentId,
        studentName: studentName,
        state: state ?? this.state,
        cancelReason: cancelReason ?? this.cancelReason,
      );
}

@immutable
class ManagedUser {
  const ManagedUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    required this.isActive,
    this.assignedTrainerId,
    this.program,
    this.surveyGoal,
  });

  final String id;
  final String fullName;
  final String email;
  final DashRole role;
  final bool isActive;
  final String? assignedTrainerId;
  final String? program;
  final String? surveyGoal;

  ManagedUser copyWith({
    DashRole? role,
    bool? isActive,
    String? assignedTrainerId,
    bool clearTrainer = false,
  }) => ManagedUser(
    id: id,
    fullName: fullName,
    email: email,
    role: role ?? this.role,
    isActive: isActive ?? this.isActive,
    assignedTrainerId: clearTrainer
        ? null
        : (assignedTrainerId ?? this.assignedTrainerId),
    program: program,
    surveyGoal: surveyGoal,
  );
}

@immutable
class ExerciseDefinition {
  const ExerciseDefinition({
    required this.id,
    required this.name,
    required this.muscleGroup,
    required this.equipment,
    required this.description,
    required this.isActive,
  });

  final String id;
  final String name;
  final String muscleGroup;
  final String equipment;
  final String description;
  final bool isActive;

  ExerciseDefinition copyWith({
    String? name,
    String? muscleGroup,
    String? equipment,
    String? description,
    bool? isActive,
  }) => ExerciseDefinition(
    id: id,
    name: name ?? this.name,
    muscleGroup: muscleGroup ?? this.muscleGroup,
    equipment: equipment ?? this.equipment,
    description: description ?? this.description,
    isActive: isActive ?? this.isActive,
  );
}

@immutable
class RoutineExerciseEntry {
  const RoutineExerciseEntry({
    required this.exerciseId,
    required this.exerciseName,
    required this.setsReps,
    required this.restLabel,
  });

  final String exerciseId;
  final String exerciseName;
  final String setsReps;
  final String restLabel;
}

@immutable
class RoutineTemplate {
  const RoutineTemplate({
    required this.id,
    required this.title,
    required this.objective,
    required this.dayLabel,
    required this.exercises,
    this.assignedStudentIds = const <String>[],
  });

  final String id;
  final String title;
  final String objective;
  final String dayLabel;
  final List<RoutineExerciseEntry> exercises;
  final List<String> assignedStudentIds;

  RoutineTemplate copyWith({List<String>? assignedStudentIds}) =>
      RoutineTemplate(
        id: id,
        title: title,
        objective: objective,
        dayLabel: dayLabel,
        exercises: exercises,
        assignedStudentIds: assignedStudentIds ?? this.assignedStudentIds,
      );
}

@immutable
class ProgressEntry {
  const ProgressEntry({
    required this.id,
    required this.studentId,
    required this.recordedAt,
    required this.weightKg,
    this.waistCm,
    this.note,
  });

  final String id;
  final String studentId;
  final DateTime recordedAt;
  final double weightKg;
  final double? waistCm;
  final String? note;
}

@immutable
class PublishedNotice {
  const PublishedNotice({
    required this.id,
    required this.title,
    required this.body,
    required this.audience,
    required this.recipientCount,
    required this.publishedAt,
    required this.authorName,
  });

  final String id;
  final String title;
  final String body;
  final String audience;
  final int recipientCount;
  final DateTime publishedAt;
  final String authorName;
}

@immutable
class GymSettings {
  const GymSettings({
    required this.maxCapacity,
    required this.openingHour,
    required this.closingHour,
    required this.qrTtlSeconds,
    required this.geofenceRadiusMeters,
    required this.siteLabel,
    this.isPlaceholderGeofence = true,
  });

  final int maxCapacity;
  final int openingHour;
  final int closingHour;
  final int qrTtlSeconds;
  final int geofenceRadiusMeters;
  final String siteLabel;
  final bool isPlaceholderGeofence;

  GymSettings copyWith({
    int? maxCapacity,
    int? openingHour,
    int? closingHour,
    int? qrTtlSeconds,
    int? geofenceRadiusMeters,
    String? siteLabel,
  }) => GymSettings(
    maxCapacity: maxCapacity ?? this.maxCapacity,
    openingHour: openingHour ?? this.openingHour,
    closingHour: closingHour ?? this.closingHour,
    qrTtlSeconds: qrTtlSeconds ?? this.qrTtlSeconds,
    geofenceRadiusMeters: geofenceRadiusMeters ?? this.geofenceRadiusMeters,
    siteLabel: siteLabel ?? this.siteLabel,
    isPlaceholderGeofence: isPlaceholderGeofence,
  );
}
