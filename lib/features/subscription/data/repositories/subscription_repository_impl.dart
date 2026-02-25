import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failure.dart';
import '../repositories/subscription_repository.dart';

class SubscriptionRepositoryImpl implements SubscriptionRepository {
  static const String _entitlementId = 'premium';

  @override
  Future<Either<Failure, bool>> isPremium() async {
    try {
      final customerInfo = await Purchases.getCustomerInfo();
      return Right(customerInfo.entitlements.active.containsKey(_entitlementId));
    } catch (e) {
      return Left(NetworkFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> purchasePackage(String packageId) async {
    try {
      final offerings = await Purchases.getOfferings();
      final package = offerings.current?.getPackage(packageId);
      if (package != null) {
        await Purchases.purchasePackage(package);
      }
      return const Right(null);
    } catch (e) {
      return Left(NetworkFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> restorePurchases() async {
    try {
      await Purchases.restorePurchases();
      return const Right(null);
    } catch (e) {
      return Left(NetworkFailure(e.toString()));
    }
  }

  @override
  Stream<bool> watchPremiumStatus() {
    return Purchases.addCustomerInfoUpdateListener().map((info) {
      return info.entitlements.active.containsKey(_entitlementId);
    });
  }
}
