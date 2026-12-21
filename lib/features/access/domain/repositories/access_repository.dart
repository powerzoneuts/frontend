import 'package:uts_powerzone/features/access/domain/entities/access_models.dart';

/// Contrato de acceso QR, geolocalizacion, asistencias y validacion en porteria.
///
/// Toda decision de geocerca, aforo, firma de pase QR, vigencia y registro de
/// entrada/salida pertenece al origen autorizado en servidor.
abstract interface class AccessRepository {
  bool get isConfigured;
  bool get isSimulated;

  Future<AccessOverviewSnapshot> fetchAccessOverview({required String userId});

  Future<AccessQrPass> requestAccessQrPass({
    required String userId,
    required AccessLocationFix locationFix,
    String? reservationId,
  });

  Future<AttendanceHistoryPage> fetchAttendanceHistory({
    required String userId,
    int page = 0,
    int pageSize = 5,
  });

  Future<QrValidationDecision> validateScannedQr({
    required String trainerUserId,
    required String rawQrPayload,
  });

  Future<ActiveAttendanceSession?> registerConfirmedExit({
    required String userId,
    required String sessionId,
  });
}
