import '../../../../core/utils/result.dart';
import '../entities/subscription_entity.dart';
import '../entities/subscription_product.dart';

abstract interface class SubscriptionRepository {
  Future<Result<SubscriptionEntity>> getEntitlement();
  Future<Result<List<SubscriptionProduct>>> getProducts();
  Future<Result<void>> purchase(SubscriptionProduct product);
  Future<Result<void>> restore();
  Future<Result<void>> cancel();
  Future<Result<void>> verifyPurchase(dynamic purchaseDetails);
  Stream<SubscriptionEntity> watchEntitlement();
}
