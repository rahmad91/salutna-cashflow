import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:proyekakhir_app/data/repositories/local_auth_repository.dart';
import 'package:proyekakhir_app/presentation/blocs/auth/auth_event.dart';
import 'package:proyekakhir_app/presentation/blocs/auth/auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AppAuthState> {
  final LocalAuthRepository _authRepository = LocalAuthRepository();

  AuthBloc() : super(AuthInitial()) {
    on<SignInRequested>((event, emit) async {
      emit(AuthLoading());
      try {
        final user = await _authRepository.signIn(
          email: event.email,
          password: event.password,
        );
        emit(AuthSuccess(user: user));
      } catch (e) {
        emit(AuthError(message: e.toString().replaceFirst('Exception: ', '')));
      }
    });

    on<SignUpRequested>((event, emit) async {
      emit(AuthLoading());
      try {
        final user = await _authRepository.signUp(
          name: event.name,
          email: event.email,
          password: event.password,
        );
        emit(AuthSuccess(user: user));
      } catch (e) {
        emit(AuthError(message: e.toString().replaceFirst('Exception: ', '')));
      }
    });

    on<UpdateProfileRequested>((event, emit) async {
      final current = await _authRepository.getCurrentUser();
      if (current == null) return;
      final updated = await _authRepository.updateProfile(
        userId: current.id,
        name: event.name,
        avatarPath: event.avatarPath,
      );
      if (updated != null) {
        emit(AuthAuthenticated(user: updated));
      }
    });

    on<LogoutRequested>((event, emit) async {
      emit(AuthLoading());
      try {
        await _authRepository.signOut();
        emit(AuthUnauthenticated());
      } catch (e) {
        emit(AuthError(message: e.toString()));
      }
    });

    on<CheckAuthStatus>((event, emit) async {
      final user = await _authRepository.getCurrentUser();
      if (user != null) {
        emit(AuthAuthenticated(user: user));
      } else {
        emit(AuthUnauthenticated());
      }
    });
  }
}
