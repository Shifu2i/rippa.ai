import 'package:dartz/dartz.dart';
import '../../../../core/errors/failure.dart';
import '../entities/delivery_analytics.dart';

abstract class AnalyticsRepository {
  Future<Either<Failure, DeliveryAnalytics>> getDeliveryAnalytics(String deliveryId);
  Future<Either<Failure, List<DeliveryAnalytics>>> getSessionAnalytics(String sessionId);
  Stream<DeliveryAnalytics> watchLiveAnalytics(String sessionId);
}
