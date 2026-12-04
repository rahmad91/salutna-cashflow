abstract class AuthEvent {}

class SignInRequested extends AuthEvent {
  final String email;
  final String password;

  SignInRequested({required this.email, required this.password});
}

class SignUpRequested extends AuthEvent {
  final String email;
  final String password;
  final String name;

  SignUpRequested({
    required this.email,
    required this.password,
    required this.name,
  });
}

class UpdateProfileRequested extends AuthEvent {
  final String? name;
  final String? avatarPath;

  UpdateProfileRequested({this.name, this.avatarPath});
}

class CheckAuthStatus extends AuthEvent {}

class LogoutRequested extends AuthEvent {}
