part of 'auth_bloc.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthUnauthenticated extends AuthState {
  final String? error;
  final bool isLoading;

  const AuthUnauthenticated({this.error, this.isLoading = false});

  @override
  List<Object?> get props => [error, isLoading];
}

class AuthPinRequired extends AuthState {
  final AgentUserModel user;
  final String? error;
  final bool isLoading;

  const AuthPinRequired({
    required this.user,
    this.error,
    this.isLoading = false,
  });

  @override
  List<Object?> get props => [user, error, isLoading];
}

class AuthTempCodeRequired extends AuthState {
  final AgentUserModel user;
  final String? error;
  final bool isLoading;

  const AuthTempCodeRequired({
    required this.user,
    this.error,
    this.isLoading = false,
  });

  @override
  List<Object?> get props => [user, error, isLoading];
}

class AuthCreatePinRequired extends AuthState {
  final AgentUserModel user;
  final String temporaryCode;
  final String? error;
  final bool isLoading;

  const AuthCreatePinRequired({
    required this.user,
    required this.temporaryCode,
    this.error,
    this.isLoading = false,
  });

  @override
  List<Object?> get props => [user, temporaryCode, error, isLoading];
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
  final String? token;

  const AuthAuthenticated({
    required this.user,
    required this.loggedSinceMinutes,
    this.token,
  });

  @override
  List<Object?> get props => [user, loggedSinceMinutes, token];
}
