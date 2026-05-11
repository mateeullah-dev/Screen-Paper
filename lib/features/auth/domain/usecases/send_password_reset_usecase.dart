import '../../../../core/utils/result.dart';
import '../entities/auth_params.dart';
import '../repositories/auth_repository.dart';

class SendPasswordResetUseCase {
  const SendPasswordResetUseCase(this._repository);
  final AuthRepository _repository;

  Future<Result<void>> call(ForgotPasswordParams params) =>
      _repository.sendPasswordReset(params);
}
