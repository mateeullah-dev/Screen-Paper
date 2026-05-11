import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/constants/storage_keys.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/storage/local_storage.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/auth_params.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/auth_user_model.dart';
import '../models/firebase_user_mapper.dart';

part 'auth_repository_impl.g.dart';

@riverpod
AuthRepository authRepository(Ref ref) => AuthRepositoryImpl(
      dataSource: ref.watch(authRemoteDataSourceProvider),
      localStorage: ref.watch(localStorageProvider),
    );

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({
    required this.dataSource,
    required this.localStorage,
  });
  final AuthRemoteDataSource dataSource;
  final LocalStorage localStorage;

  @override
  Future<Result<UserEntity>> loginWithEmail(LoginParams params) async {
    try {
      final user = await dataSource.loginWithEmail(
        email: params.email,
        password: params.password,
      );
      final entity = user.toEntity();
      await _persistSession(user: entity);
      return Success(entity);
    } on UnauthorizedException catch (e) {
      return Err(Failure.unauthorized(message: e.message));
    } on NetworkException catch (e) {
      return Err(Failure.network(message: e.message));
    } on ServerException catch (e) {
      return Err(Failure.server(message: e.message));
    } catch (_) {
      return const Err(Failure.unexpected());
    }
  }

  @override
  Future<Result<UserEntity>> loginWithGoogle() async {
    try {
      final user = await dataSource.loginWithGoogle();
      final entity = user.toEntity();
      await _persistSession(user: entity);
      return Success(entity);
    } on UnauthorizedException catch (e) {
      return Err(Failure.unauthorized(message: e.message));
    } on NetworkException catch (e) {
      return Err(Failure.network(message: e.message));
    } on ServerException catch (e) {
      return Err(Failure.server(message: e.message));
    } catch (_) {
      return const Err(Failure.unexpected());
    }
  }

  @override
  Future<Result<String>> signUp(SignUpParams params) async {
    try {
      final email = await dataSource.signUp(
        name: params.name,
        email: params.email,
        password: params.password,
      );
      return Success(email);
    } on ServerException catch (e) {
      return Err(Failure.server(message: e.message));
    } on NetworkException catch (e) {
      return Err(Failure.network(message: e.message));
    } catch (_) {
      return const Err(Failure.unexpected());
    }
  }

  @override
  Future<Result<UserEntity>> checkEmailVerified() async {
    try {
      final user = await dataSource.checkEmailVerified();
      final entity = user.toEntity();
      await _persistSession(user: entity);
      return Success(entity);
    } on UnauthorizedException catch (e) {
      return Err(Failure.unauthorized(message: e.message));
    } on ServerException catch (e) {
      return Err(Failure.server(message: e.message));
    } on NetworkException catch (e) {
      return Err(Failure.network(message: e.message));
    } catch (_) {
      return const Err(Failure.unexpected());
    }
  }

  @override
  Future<Result<void>> resendVerificationEmail() async {
    try {
      await dataSource.resendVerificationEmail();
      return const Success(null);
    } on ServerException catch (e) {
      return Err(Failure.server(message: e.message));
    } on NetworkException catch (e) {
      return Err(Failure.network(message: e.message));
    } catch (_) {
      return const Err(Failure.unexpected());
    }
  }

  @override
  Future<Result<void>> sendPasswordReset(ForgotPasswordParams params) async {
    try {
      await dataSource.sendPasswordReset(params.email);
      return const Success(null);
    } on ServerException catch (e) {
      return Err(Failure.server(message: e.message));
    } on NetworkException catch (e) {
      return Err(Failure.network(message: e.message));
    } catch (_) {
      return const Err(Failure.unexpected());
    }
  }

  @override
  Future<Result<void>> continueAsGuest() async {
    try {
      await localStorage.setBool(StorageKeys.isGuest, value: true);
      return const Success(null);
    } catch (_) {
      return const Err(Failure.unexpected());
    }
  }

  @override
  Future<Result<void>> logout() async {
    try {
      await dataSource.logout();
      await localStorage.remove(StorageKeys.authToken);
      await localStorage.remove(StorageKeys.authUser);
      await localStorage.remove(StorageKeys.isGuest);
      return const Success(null);
    } catch (_) {
      return const Err(Failure.unexpected());
    }
  }

  @override
  Result<UserEntity?> getCurrentUser() {
    try {
      final firebaseUser = dataSource.getCurrentFirebaseUser();
      if (firebaseUser != null) return Success(firebaseUser.toEntity());

      final userJson = localStorage.getString(StorageKeys.authUser);
      if (userJson != null) {
        final model = AuthUserModel.fromJson(
          jsonDecode(userJson) as Map<String, dynamic>,
        );
        return Success(model.toEntity());
      }
      return const Success(null);
    } catch (_) {
      return const Success(null);
    }
  }

  Future<void> _persistSession({required UserEntity user}) async {
    final firebaseUser = dataSource.getCurrentFirebaseUser();
    final idToken = await firebaseUser?.getIdToken();
    if (idToken != null) {
      await localStorage.setString(StorageKeys.authToken, idToken);
    }
    final model = AuthUserModel(
      id: user.id,
      name: user.name,
      email: user.email,
      emailVerified: user.emailVerified,
      avatarUrl: user.avatarUrl,
    );
    await localStorage.setString(
      StorageKeys.authUser,
      jsonEncode(model.toJson()),
    );
    await localStorage.remove(StorageKeys.isGuest);
  }
}
