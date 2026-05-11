import 'user_entity.dart';

sealed class AuthState {
  const AuthState();
}

class AuthAuthenticated extends AuthState {
  const AuthAuthenticated(this.user);
  final UserEntity user;
}

class AuthGuest extends AuthState {
  const AuthGuest();
}

class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}
