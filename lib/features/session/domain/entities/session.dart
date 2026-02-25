import 'package:freezed_annotation/freezed_annotation.dart';
import 'calibration_data.dart';

part 'session.freezed.dart';
part 'session.g.dart';

@freezed
class Session with _$Session {
  const factory Session({
    required String id,
    required String playerId,
    required DateTime startTime,
    DateTime? endTime,
    CalibrationData? calibration,
    @Default([]) List<String> deliveryIds,
    @Default(false) bool isSyncing,
  }) = _Session;

  factory Session.fromJson(Map<String, dynamic> json) => _$SessionFromJson(json);
}
