class LoginParams {
  const LoginParams({required this.email, required this.password});
  final String email;
  final String password;
}

class SignUpParams {
  const SignUpParams({
    required this.name,
    required this.email,
    required this.password,
  });
  final String name;
  final String email;
  final String password;
}

class ForgotPasswordParams {
  const ForgotPasswordParams({required this.email});
  final String email;
}
