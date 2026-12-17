import 'package:uts_powerzone/features/auth/domain/entities/auth_user.dart';

/// Mapeador defensivo para filas de `public.profiles`.
///
/// Nunca lee roles desde `user_metadata` del token JWT.
abstract final class SupabaseProfileMapper {
  static AuthUser fromMap(Map<String, dynamic> row) {
    final String id = (row['id'] ?? '').toString();
    final String email = (row['email'] ?? '').toString();
    final String firstName = (row['first_name'] ?? '').toString().trim();
    final String lastName = (row['last_name'] ?? '').toString().trim();
    final String rawFullName = (row['full_name'] ?? '').toString().trim();
    final String fullName = rawFullName.isNotEmpty
        ? rawFullName
        : <String>[
            firstName,
            lastName,
          ].where((String part) => part.isNotEmpty).join(' ');

    final Object? rawActive = row['is_active'];
    final String? rawStatus = row['status']?.toString().toLowerCase();
    final bool isActive = rawActive is bool
        ? rawActive
        : rawStatus == null
        ? true
        : rawStatus == 'active' || rawStatus == 'activo';

    return AuthUser(
      id: id,
      email: email,
      fullName: fullName.isEmpty ? email : fullName,
      firstName: firstName.isEmpty ? null : firstName,
      lastName: lastName.isEmpty ? null : lastName,
      documentNumber: row['document_number']?.toString(),
      phone: row['phone']?.toString(),
      avatarUrl: row['avatar_url']?.toString(),
      isActive: isActive,
    );
  }
}
