/// Roles funcionales autorizados por el backend (`public.user_roles`).
///
/// Nunca deben inferirse desde el correo o dominio ni asignarse desde Flutter.
enum UserRole {
  student('student', 'Estudiante'),
  trainer('trainer', 'Entrenador'),
  admin('admin', 'Administrador');

  const UserRole(this.backendCode, this.displayLabel);

  final String backendCode;
  final String displayLabel;

  /// Mapea exclusivamente codigos de rol autorizados entregados por el backend.
  static UserRole? fromBackendCode(String? code) {
    if (code == null) return null;
    final String normalized = code.trim().toLowerCase();
    return switch (normalized) {
      'student' || 'estudiante' => UserRole.student,
      'trainer' || 'coach' || 'entrenador' => UserRole.trainer,
      'admin' || 'administrator' || 'administrador' => UserRole.admin,
      _ => null,
    };
  }
}
