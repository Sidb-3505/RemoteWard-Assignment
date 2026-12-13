part of 'auth_bloc.dart';

enum AuthStatus { unknown, unauthenticated, signingIn, authenticated }

class AuthState extends Equatable {
  const AuthState._({required this.status, this.user, this.errorMessage});

  const AuthState.unknown() : this._(status: AuthStatus.unknown);
  const AuthState.signingIn() : this._(status: AuthStatus.signingIn);
  const AuthState.unauthenticated({String? errorMessage})
      : this._(status: AuthStatus.unauthenticated, errorMessage: errorMessage);
  const AuthState.authenticated(AppUser user)
      : this._(status: AuthStatus.authenticated, user: user);

  final AuthStatus status;
  final AppUser? user;
  final String? errorMessage;

  @override
  List<Object?> get props => [status, user, errorMessage];
}
