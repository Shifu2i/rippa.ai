import 'package:dartz/dartz.dart';
import '../../../../core/errors/failure.dart';

abstract class SubscriptionRepository {
  Future<Either<Failure, bool>> isPremium();
  Future<Either<Failure, void>> purchasePackage(String packageId);
  Future<Either<Failure, void>> restorePurchases();
  Stream<bool> watchPremiumStatus();
}
