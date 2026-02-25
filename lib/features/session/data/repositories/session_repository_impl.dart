import 'package:dartz/dartz.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../../core/errors/failure.dart';
import '../../domain/entities/session.dart';
import '../../domain/entities/calibration_data.dart';
import '../../domain/repositories/session_repository.dart';
import 'package:uuid/uuid.dart';

class SessionRepositoryImpl implements SessionRepository {
  static const String _boxName = 'sessions';
  final _uuid = const Uuid();

  Future<Box<Map>> get _box async => await Hive.openBox<Map>(_boxName);

  @override
  Future<Either<Failure, Session>> createSession(String playerId) async {
    try {
      final session = Session(
        id: _uuid.v4(),
        playerId: playerId,
        startTime: DateTime.now(),
      );
      final box = await _box;
      await box.put(session.id, session.toJson());
      return Right(session);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> saveCalibration(String sessionId, CalibrationData calibration) async {
    try {
      final box = await _box;
      final sessionJson = box.get(sessionId);
      if (sessionJson == null) return Left(CacheFailure('Session not found'));
      
      final session = Session.fromJson(Map<String, dynamic>.from(sessionJson));
      final updatedSession = session.copyWith(calibration: calibration);
      await box.put(sessionId, updatedSession.toJson());
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Session>> getSession(String sessionId) async {
    try {
      final box = await _box;
      final sessionJson = box.get(sessionId);
      if (sessionJson == null) return Left(CacheFailure('Session not found'));
      return Right(Session.fromJson(Map<String, dynamic>.from(sessionJson)));
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> completeSession(String sessionId) async {
    try {
      final box = await _box;
      final sessionJson = box.get(sessionId);
      if (sessionJson == null) return Left(CacheFailure('Session not found'));
      
      final session = Session.fromJson(Map<String, dynamic>.from(sessionJson));
      final updatedSession = session.copyWith(endTime: DateTime.now());
      await box.put(sessionId, updatedSession.toJson());
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Stream<Session?> watchSession(String sessionId) async* {
    final box = await _box;
    yield* box.watch(key: sessionId).map((event) {
      if (event.value == null) return null;
      return Session.fromJson(Map<String, dynamic>.from(event.value));
    });
  }
}
