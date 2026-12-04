import 'package:proyekakhir_app/data/models/local_user.dart';

abstract class AppAuthState {}

class AuthInitial extends AppAuthState {}

class AuthLoading extends AppAuthState {}

class AuthAuthenticated extends AppAuthState {
  final LocalUser user;

  AuthAuthenticated({required this.user});
}

class AuthUnauthenticated extends AppAuthState {}

class AuthSuccess extends AppAuthState {
  final LocalUser user;

  AuthSuccess({required this.user});
}

class AuthError extends AppAuthState {
  final String message;

  AuthError({required this.message});
}
