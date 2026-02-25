import 'package:dartz/dartz.dart';
import '../../../../core/errors/failure.dart';
import '../entities/session.dart';
import '../entities/calibration_data.dart';

abstract class SessionRepository {
  Future<Either<Failure, Session>> createSession(String playerId);
  Future<Either<Failure, void>> saveCalibration(String sessionId, CalibrationData calibration);
  Future<Either<Failure, Session>> getSession(String sessionId);
  Future<Either<Failure, void>> completeSession(String sessionId);
  Stream<Session?> watchSession(String sessionId);
}
