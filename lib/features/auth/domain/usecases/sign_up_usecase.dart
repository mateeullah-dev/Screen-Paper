import '../../../../core/utils/result.dart';
import '../entities/auth_params.dart';
import '../repositories/auth_repository.dart';

class SignUpUseCase {
  const SignUpUseCase(this._repository);
  final AuthRepository _repository;

  Future<Result<String>> call(SignUpParams params) =>
      _repository.signUp(params);
}
