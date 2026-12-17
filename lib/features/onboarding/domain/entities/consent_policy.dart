import 'package:flutter/foundation.dart';

/// Informacion de politica de tratamiento de datos para consentimiento expreso.
@immutable
class ConsentPolicy {
  const ConsentPolicy({
    required this.version,
    required this.title,
    required this.summary,
    required this.purposes,
    required this.isOfficialApproved,
  });

  final String version;
  final String title;
  final String summary;
  final List<String> purposes;

  /// En Fase 02 permanece en `false` mientras la politica oficial
  /// institucional no sea aprobada y verificada en el backend.
  final bool isOfficialApproved;
}
