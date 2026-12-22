import 'package:flutter/foundation.dart';

/// Roles del sistema institucional. El dashboard web solo admite `trainer` y `admin`.
enum DashRole {
  trainer('trainer', 'Entrenador'),
  admin('admin', 'Administrador'),
  student('student', 'Estudiante');

  const DashRole(this.code, this.displayLabel);
  final String code;
  final String displayLabel;

  bool get canAccessDashboard => this == trainer || this == admin;

  static DashRole? fromCode(String? code) {
    final String c = (code ?? '').trim().toLowerCase();
    for (final DashRole role in DashRole.values) {
      if (role.code == c) return role;
    }
    return null;
  }
}

enum DashAuthStatus {
  unauthenticated,
  configurationPending,
  authorized,
  forbidden,
  error,
}

@immutable
class DashUser {
  const DashUser({
    required this.id,
    required this.email,
    required this.fullName,
    required this.role,
    this.isActive = true,
  });

  final String id;
  final String email;
  final String fullName;
  final DashRole role;
  final bool isActive;
}

@immutable
class DashAuthState {
  const DashAuthState({
    required this.status,
    this.user,
    this.message,
    this.isDemo = false,
  });

  final DashAuthStatus status;
  final DashUser? user;
  final String? message;
  final bool isDemo;

  bool get hasDashboardAccess =>
      status == DashAuthStatus.authorized &&
      user != null &&
      user!.isActive &&
      user!.role.canAccessDashboard;

  bool get isAdmin => hasDashboardAccess && user!.role == DashRole.admin;
  bool get isTrainer => hasDashboardAccess && user!.role == DashRole.trainer;
}

/// Matriz de permisos del dashboard web (contrato conservador `F08-A`).
abstract final class DashPermissions {
  static bool canManageSlots(DashRole? role) => role == DashRole.admin;
  static bool canManageUsers(DashRole? role) => role == DashRole.admin;
  static bool canManageSettings(DashRole? role) => role == DashRole.admin;
  static bool canViewPrivateProgress(DashRole? role) =>
      role == DashRole.trainer;
  static bool canAssignRoutines(DashRole? role) => role == DashRole.trainer;
}
