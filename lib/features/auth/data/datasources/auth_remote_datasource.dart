import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/errors/app_exception.dart';

part 'auth_remote_datasource.g.dart';

const _webClientId =
    '357912481619-a5vkhnr5ikbp32d4ntqdfn2bird8ta41.apps.googleusercontent.com';

@riverpod
AuthRemoteDataSource authRemoteDataSource(Ref ref) =>
    AuthRemoteDataSourceImpl(
      FirebaseAuth.instance,
      GoogleSignIn(clientId: kIsWeb ? _webClientId : null),
    );

abstract interface class AuthRemoteDataSource {
  Future<User> loginWithEmail({
    required String email,
    required String password,
  });
  Future<User> loginWithGoogle();
  Future<String> signUp({
    required String name,
    required String email,
    required String password,
  });
  Future<User> checkEmailVerified();
  Future<void> resendVerificationEmail();
  Future<void> sendPasswordReset(String email);
  Future<void> logout();
  User? getCurrentFirebaseUser();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  const AuthRemoteDataSourceImpl(this._auth, this._googleSignIn);
  final FirebaseAuth _auth;
  final GoogleSignIn _googleSignIn;

  @override
  Future<User> loginWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return credential.user!;
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseException(e);
    }
  }

  @override
  Future<User> loginWithGoogle() async {
    try {
      if (kIsWeb) {
        final provider = GoogleAuthProvider();
        final result = await _auth.signInWithPopup(provider);
        return result.user!;
      }

      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) throw const UnauthorizedException('Sign-in cancelled.');

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      final result = await _auth.signInWithCredential(credential);
      return result.user!;
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseException(e);
    }
  }

  @override
  Future<String> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = credential.user!;
      await user.updateDisplayName(name);
      await user.sendEmailVerification();
      return email;
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseException(e);
    }
  }

  @override
  Future<User> checkEmailVerified() async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw const UnauthorizedException();
      await user.reload();
      final refreshed = _auth.currentUser!;
      if (!refreshed.emailVerified) {
        throw const ServerException('Email not verified yet.');
      }
      return refreshed;
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseException(e);
    }
  }

  @override
  Future<void> resendVerificationEmail() async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw const UnauthorizedException();
      await user.sendEmailVerification();
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseException(e);
    }
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') return; // silent — no enumeration
      throw _mapFirebaseException(e);
    }
  }

  @override
  Future<void> logout() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }

  @override
  User? getCurrentFirebaseUser() => _auth.currentUser;

  AppException _mapFirebaseException(FirebaseAuthException e) {
    return switch (e.code) {
      'wrong-password' ||
      'user-not-found' ||
      'invalid-credential' =>
        UnauthorizedException(e.message ?? 'Invalid credentials.'),
      'email-already-in-use' =>
        const ServerException('An account with this email already exists.'),
      'weak-password' => const ServerException('Password is too weak.'),
      'invalid-email' => const ServerException('Invalid email address.'),
      'too-many-requests' =>
        const ServerException('Too many attempts. Please wait.'),
      'network-request-failed' =>
        NetworkException(e.message ?? 'A network error occurred.'),
      'user-disabled' =>
        const UnauthorizedException('This account has been disabled.'),
      _ => ServerException(e.message ?? 'An error occurred.'),
    };
  }
}
