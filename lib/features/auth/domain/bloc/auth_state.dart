part of 'auth_bloc.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthUnauthenticated extends AuthState {
  final String? error;

  const AuthUnauthenticated({this.error});

  @override
  List<Object?> get props => [error];
}

class AuthPinRequired extends AuthState {
  final AgentUserModel user;
  final String? error;

  const AuthPinRequired({required this.user, this.error});

  @override
  List<Object?> get props => [user, error];
}

class AuthTempCodeRequired extends AuthState {
  final AgentUserModel user;
  final String? error;

  const AuthTempCodeRequired({required this.user, this.error});

  @override
  List<Object?> get props => [user, error];
}

class AuthCreatePinRequired extends AuthState {
  final AgentUserModel user;

  const AuthCreatePinRequired({required this.user});

  @override
  List<Object?> get props => [user];
}

class AuthAccountLocked extends AuthState {
  final AgentUserModel user;

  const AuthAccountLocked({required this.user});

  @override
  List<Object?> get props => [user];
}

class AuthAuthenticated extends AuthState {
  final AgentUserModel user;
  final int loggedSinceMinutes;

  const AuthAuthenticated({
    required this.user,
    required this.loggedSinceMinutes,
  });

  @override
  List<Object?> get props => [user, loggedSinceMinutes];
}
