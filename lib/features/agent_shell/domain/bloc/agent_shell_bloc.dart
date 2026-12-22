import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../auth/data/models/agent_user_model.dart';

part 'agent_shell_event.dart';
part 'agent_shell_state.dart';

class AgentShellBloc extends Bloc<AgentShellEvent, AgentShellState> {
  AgentShellBloc() : super(const AgentShellState()) {
    on<AgentShellModeChanged>(_onModeChanged);
    on<AgentShellOfflineToggled>(_onOfflineToggled);
    on<AgentShellOfflineActionQueued>(_onOfflineActionQueued);
    on<AgentShellResetForUser>(_onResetForUser);
  }

  void _onModeChanged(
    AgentShellModeChanged event,
    Emitter<AgentShellState> emit,
  ) {
    emit(state.copyWith(activeMode: event.mode));
  }

  void _onOfflineToggled(
    AgentShellOfflineToggled event,
    Emitter<AgentShellState> emit,
  ) {
    final nextOffline = !state.offline;
    emit(state.copyWith(
      offline: nextOffline,
      offlineQueueCount: nextOffline ? state.offlineQueueCount : 0,
    ));
  }

  void _onOfflineActionQueued(
    AgentShellOfflineActionQueued event,
    Emitter<AgentShellState> emit,
  ) {
    if (!state.offline) return;
    emit(state.copyWith(offlineQueueCount: state.offlineQueueCount + 1));
  }

  void _onResetForUser(
    AgentShellResetForUser event,
    Emitter<AgentShellState> emit,
  ) {
    emit(state.copyWith(activeMode: event.initialMode));
  }
}
