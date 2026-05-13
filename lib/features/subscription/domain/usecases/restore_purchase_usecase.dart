import '../../../../core/utils/result.dart';
import '../repositories/subscription_repository.dart';

class RestorePurchaseUseCase {
  const RestorePurchaseUseCase(this._repository);
  final SubscriptionRepository _repository;

  Future<Result<void>> call() => _repository.restore();
}
