import '../../../../core/utils/result.dart';
import '../repositories/subscription_repository.dart';

class CancelSubscriptionUseCase {
  const CancelSubscriptionUseCase(this._repository);
  final SubscriptionRepository _repository;

  Future<Result<void>> call() => _repository.cancel();
}
