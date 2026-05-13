import '../../../../core/utils/result.dart';
import '../entities/subscription_entity.dart';
import '../repositories/subscription_repository.dart';

class GetSubscriptionUseCase {
  const GetSubscriptionUseCase(this._repository);
  final SubscriptionRepository _repository;

  Future<Result<SubscriptionEntity>> call() => _repository.getEntitlement();
}
