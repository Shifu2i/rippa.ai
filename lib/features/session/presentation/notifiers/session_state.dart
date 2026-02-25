import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/session.dart';
import '../../../../core/errors/failure.dart';

part 'session_state.freezed.dart';

@freezed
class SessionState with _$SessionState {
  const factory SessionState.initial() = _Initial;
  const factory SessionState.loading() = _Loading;
  const factory SessionState.recording({
    required Session session,
    @Default(0) int deliveryCount,
    @Default(false) bool isLocked,
  }) = _Recording;
  const factory SessionState.processing() = _Processing;
  const factory SessionState.complete() = _Complete;
  const factory SessionState.failure(Failure failure) = _Failure;
}
