import '../../../../core/utils/result.dart';
import '../entities/subscription_product.dart';
import '../repositories/subscription_repository.dart';

class GetSubscriptionProductsUseCase {
  const GetSubscriptionProductsUseCase(this._repository);
  final SubscriptionRepository _repository;

  Future<Result<List<SubscriptionProduct>>> call() => _repository.getProducts();
}
