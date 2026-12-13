import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:user_feedback_app/core/error/app_exception.dart';
import 'package:user_feedback_app/data/models/app_user.dart';
import 'package:user_feedback_app/data/repositories/auth_repository.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._repository) : super(const AuthState.unknown()) {
    on<AuthStarted>(_onStarted);
    on<AuthSignInRequested>(_onSignIn);
    on<AuthSignOutRequested>(_onSignOut);
  }

  final AuthRepository _repository;

  Future<void> _onStarted(AuthStarted event, Emitter<AuthState> emit) {
    return emit.forEach<AppUser?>(
      _repository.userStream,
      onData: (user) =>
          user == null ? const AuthState.unauthenticated() : AuthState.authenticated(user),
      onError: (_, __) => const AuthState.unauthenticated(),
    );
  }

  Future<void> _onSignIn(AuthSignInRequested event, Emitter<AuthState> emit) async {
    emit(const AuthState.signingIn());
    try {
      await _repository.signInWithGoogle();
      // The userStream (see _onStarted) emits the authenticated state.
    } on SignInCancelledException {
      emit(const AuthState.unauthenticated());
    } on AppException catch (e) {
      emit(AuthState.unauthenticated(errorMessage: e.message));
    }
  }

  Future<void> _onSignOut(AuthSignOutRequested event, Emitter<AuthState> emit) async {
    await _repository.signOut();
  }
}
