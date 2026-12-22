part of 'agent_shell_bloc.dart';

abstract class AgentShellEvent extends Equatable {
  const AgentShellEvent();

  @override
  List<Object?> get props => [];
}

class AgentShellModeChanged extends AgentShellEvent {
  final AgentMode mode;

  const AgentShellModeChanged(this.mode);

  @override
  List<Object?> get props => [mode];
}

class AgentShellOfflineToggled extends AgentShellEvent {
  const AgentShellOfflineToggled();
}

class AgentShellOfflineActionQueued extends AgentShellEvent {
  const AgentShellOfflineActionQueued();
}

class AgentShellResetForUser extends AgentShellEvent {
  final AgentMode initialMode;

  const AgentShellResetForUser(this.initialMode);

  @override
  List<Object?> get props => [initialMode];
}
