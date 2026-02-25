import 'package:dartz/dartz.dart';
import '../../../../core/errors/failure.dart';
import '../entities/delivery_analytics.dart';
import '../repositories/analytics_repository.dart';
import 'package:dio/dio.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'dart:convert';

class AnalyticsRepositoryImpl implements AnalyticsRepository {
  final Dio _dio;
  
  AnalyticsRepositoryImpl(this._dio);

  @override
  Future<Either<Failure, DeliveryAnalytics>> getDeliveryAnalytics(String deliveryId) async {
    try {
      final response = await _dio.get('/deliveries/$deliveryId/analytics');
      return Right(DeliveryAnalytics.fromJson(response.data));
    } catch (e) {
      return Left(NetworkFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<DeliveryAnalytics>>> getSessionAnalytics(String sessionId) async {
    try {
      final response = await _dio.get('/sessions/$sessionId/analytics');
      return Right((response.data as List).map((e) => DeliveryAnalytics.fromJson(e)).toList());
    } catch (e) {
      return Left(NetworkFailure(e.toString()));
    }
  }

  @override
  Stream<DeliveryAnalytics> watchLiveAnalytics(String sessionId) {
    final channel = WebSocketChannel.connect(
      Uri.parse('wss://api.cricketai.example.com/ws/sessions/$sessionId'),
    );
    
    return channel.stream.map((event) {
      final data = jsonDecode(event);
      return DeliveryAnalytics.fromJson(data);
    });
  }
}
