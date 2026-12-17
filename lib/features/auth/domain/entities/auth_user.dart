import 'package:flutter/foundation.dart';

/// Perfil institucional del usuario autenticado proveniente de `public.profiles`.
@immutable
class AuthUser {
  const AuthUser({
    required this.id,
    required this.email,
    required this.fullName,
    this.firstName,
    this.lastName,
    this.documentNumber,
    this.phone,
    this.avatarUrl,
    this.isActive = true,
  });

  final String id;
  final String email;
  final String fullName;
  final String? firstName;
  final String? lastName;
  final String? documentNumber;
  final String? phone;
  final String? avatarUrl;
  final bool isActive;

  String get initials {
    final List<String> parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((String p) => p.isNotEmpty)
        .toList(growable: false);
    if (parts.isEmpty) return 'UT';
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1);
    }
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  AuthUser copyWith({String? phone, bool? isActive}) {
    return AuthUser(
      id: id,
      email: email,
      fullName: fullName,
      firstName: firstName,
      lastName: lastName,
      documentNumber: documentNumber,
      phone: phone ?? this.phone,
      avatarUrl: avatarUrl,
      isActive: isActive ?? this.isActive,
    );
  }
}
