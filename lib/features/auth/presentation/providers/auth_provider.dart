import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/entities/auth_params.dart';
import '../../domain/entities/auth_state.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/usecases/check_email_verified_usecase.dart';
import '../../domain/usecases/continue_as_guest_usecase.dart';
import '../../domain/usecases/get_current_user_usecase.dart';
import '../../domain/usecases/login_with_email_usecase.dart';
import '../../domain/usecases/login_with_google_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/resend_verification_email_usecase.dart';
import '../../domain/usecases/send_password_reset_usecase.dart';
import '../../domain/usecases/sign_up_usecase.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/constants/storage_keys.dart';
import '../../../../core/storage/local_storage.dart';

part 'auth_provider.g.dart';

@Riverpod(keepAlive: true)
class AuthNotifier extends _$AuthNotifier {
  @override
  Future<AuthState> build() async {
    final repo = ref.watch(authRepositoryProvider);
    final localStorage = ref.watch(localStorageProvider);

    final currentUserResult = GetCurrentUserUseCase(repo).call();
    if (currentUserResult is Success<UserEntity?>) {
      final user = (currentUserResult as Success).data as UserEntity?;
      if (user != null) return AuthAuthenticated(user);
    }

    final isGuest = localStorage.getBool(StorageKeys.isGuest) ?? false;
    if (isGuest) return const AuthGuest();

    return const AuthUnauthenticated();
  }

  Future<void> loginWithEmail(LoginParams params) async {
    state = const AsyncLoading();
    final repo = ref.read(authRepositoryProvider);
    final result = await LoginWithEmailUseCase(repo).call(params);
    state = switch (result) {
      Success(:final data) => AsyncData(AuthAuthenticated(data)),
      Err(:final failure) => AsyncError(failure, StackTrace.current),
    };
  }

  Future<void> loginWithGoogle() async {
    state = const AsyncLoading();
    final repo = ref.read(authRepositoryProvider);
    final result = await LoginWithGoogleUseCase(repo).call();
    state = switch (result) {
      Success(:final data) => AsyncData(AuthAuthenticated(data)),
      Err(:final failure) => AsyncError(failure, StackTrace.current),
    };
  }

  Future<void> signUp(SignUpParams params) async {
    state = const AsyncLoading();
    final repo = ref.read(authRepositoryProvider);
    final result = await SignUpUseCase(repo).call(params);
    state = switch (result) {
      Success() => const AsyncData(AuthUnauthenticated()),
      Err(:final failure) => AsyncError(failure, StackTrace.current),
    };
  }

  Future<void> checkEmailVerified() async {
    state = const AsyncLoading();
    final repo = ref.read(authRepositoryProvider);
    final result = await CheckEmailVerifiedUseCase(repo).call();
    state = switch (result) {
      Success(:final data) => AsyncData(AuthAuthenticated(data)),
      Err(:final failure) => AsyncError(failure, StackTrace.current),
    };
  }

  Future<void> resendVerificationEmail() async {
    final repo = ref.read(authRepositoryProvider);
    await ResendVerificationEmailUseCase(repo).call();
  }

  Future<void> sendPasswordReset(ForgotPasswordParams params) async {
    state = const AsyncLoading();
    final repo = ref.read(authRepositoryProvider);
    final result = await SendPasswordResetUseCase(repo).call(params);
    state = switch (result) {
      Success() => const AsyncData(AuthUnauthenticated()),
      Err(:final failure) => AsyncError(failure, StackTrace.current),
    };
  }

  Future<void> continueAsGuest() async {
    final repo = ref.read(authRepositoryProvider);
    await ContinueAsGuestUseCase(repo).call();
    state = const AsyncData(AuthGuest());
  }

  Future<void> logout() async {
    final repo = ref.read(authRepositoryProvider);
    await LogoutUseCase(repo).call();
    state = const AsyncData(AuthUnauthenticated());
  }
}
