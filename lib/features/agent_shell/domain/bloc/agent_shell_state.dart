part of 'agent_shell_bloc.dart';

class AgentShellState extends Equatable {
  final AgentMode activeMode;
  final bool offline;
  final int offlineQueueCount;

  const AgentShellState({
    this.activeMode = AgentMode.goods,
    this.offline = false,
    this.offlineQueueCount = 0,
  });

  AgentShellState copyWith({
    AgentMode? activeMode,
    bool? offline,
    int? offlineQueueCount,
  }) {
    return AgentShellState(
      activeMode: activeMode ?? this.activeMode,
      offline: offline ?? this.offline,
      offlineQueueCount: offlineQueueCount ?? this.offlineQueueCount,
    );
  }

  @override
  List<Object?> get props => [activeMode, offline, offlineQueueCount];
}
