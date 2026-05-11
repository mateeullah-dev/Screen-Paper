import '../../../../core/utils/result.dart';
import '../entities/auth_params.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class LoginWithEmailUseCase {
  const LoginWithEmailUseCase(this._repository);
  final AuthRepository _repository;

  Future<Result<UserEntity>> call(LoginParams params) =>
      _repository.loginWithEmail(params);
}
