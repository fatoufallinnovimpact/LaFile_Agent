part of 'auth_bloc.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthMatriculeSubmitted extends AuthEvent {
  final String matricule;

  const AuthMatriculeSubmitted(this.matricule);

  @override
  List<Object?> get props => [matricule];
}

class AuthPinSubmitted extends AuthEvent {
  final AgentUserModel user;
  final String pin;

  const AuthPinSubmitted({required this.user, required this.pin});

  @override
  List<Object?> get props => [user, pin];
}

class AuthTempCodeSubmitted extends AuthEvent {
  final AgentUserModel user;
  final String code;

  const AuthTempCodeSubmitted({required this.user, required this.code});

  @override
  List<Object?> get props => [user, code];
}

class AuthNewPinCreated extends AuthEvent {
  final AgentUserModel user;
  final String newPin;

  const AuthNewPinCreated({required this.user, required this.newPin});

  @override
  List<Object?> get props => [user, newPin];
}

class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

class AuthErrorCleared extends AuthEvent {
  const AuthErrorCleared();
}
