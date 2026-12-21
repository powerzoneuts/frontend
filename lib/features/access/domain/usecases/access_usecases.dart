import 'package:uts_powerzone/features/access/domain/entities/access_models.dart';
import 'package:uts_powerzone/features/access/domain/repositories/access_repository.dart';

class FetchAccessOverviewUseCase {
  const FetchAccessOverviewUseCase(this._repository);

  final AccessRepository _repository;

  Future<AccessOverviewSnapshot> call({required String userId}) {
    return _repository.fetchAccessOverview(userId: userId);
  }
}

class RequestAccessQrUseCase {
  const RequestAccessQrUseCase(this._repository);

  final AccessRepository _repository;

  Future<AccessQrPass> call({
    required String userId,
    required AccessLocationFix locationFix,
    String? reservationId,
  }) {
    return _repository.requestAccessQrPass(
      userId: userId,
      locationFix: locationFix,
      reservationId: reservationId,
    );
  }
}

class FetchAttendanceHistoryUseCase {
  const FetchAttendanceHistoryUseCase(this._repository);

  final AccessRepository _repository;

  Future<AttendanceHistoryPage> call({
    required String userId,
    int page = 0,
    int pageSize = 5,
  }) {
    return _repository.fetchAttendanceHistory(
      userId: userId,
      page: page,
      pageSize: pageSize,
    );
  }
}

class ValidateScannedQrUseCase {
  const ValidateScannedQrUseCase(this._repository);

  final AccessRepository _repository;

  Future<QrValidationDecision> call({
    required String trainerUserId,
    required String rawQrPayload,
  }) {
    return _repository.validateScannedQr(
      trainerUserId: trainerUserId,
      rawQrPayload: rawQrPayload,
    );
  }
}

class RegisterConfirmedExitUseCase {
  const RegisterConfirmedExitUseCase(this._repository);

  final AccessRepository _repository;

  Future<ActiveAttendanceSession?> call({
    required String userId,
    required String sessionId,
  }) {
    return _repository.registerConfirmedExit(
      userId: userId,
      sessionId: sessionId,
    );
  }
}
