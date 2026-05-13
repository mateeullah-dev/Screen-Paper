import '../../../../core/utils/result.dart';
import '../entities/subscription_product.dart';
import '../repositories/subscription_repository.dart';

class PurchaseSubscriptionUseCase {
  const PurchaseSubscriptionUseCase(this._repository);
  final SubscriptionRepository _repository;

  Future<Result<void>> call(SubscriptionProduct product) =>
      _repository.purchase(product);
}
