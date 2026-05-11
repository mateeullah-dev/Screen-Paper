import '../../../../core/utils/result.dart';
import '../entities/auth_params.dart';
import '../entities/user_entity.dart';

abstract interface class AuthRepository {
  Future<Result<UserEntity>> loginWithEmail(LoginParams params);
  Future<Result<UserEntity>> loginWithGoogle();
  Future<Result<String>> signUp(SignUpParams params);
  Future<Result<UserEntity>> checkEmailVerified();
  Future<Result<void>> resendVerificationEmail();
  Future<Result<void>> sendPasswordReset(ForgotPasswordParams params);
  Future<Result<void>> continueAsGuest();
  Future<Result<void>> logout();
  Result<UserEntity?> getCurrentUser();
}
