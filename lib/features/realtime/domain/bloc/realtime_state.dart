part of 'realtime_bloc.dart';

enum RealtimeConnectionStatus { disconnected, connecting, connected, error }

class AgentNotificationItem extends Equatable {
  final String title;
  final String body;
  final DateTime receivedAt;

  const AgentNotificationItem({
    required this.title,
    required this.body,
    required this.receivedAt,
  });

  @override
  List<Object?> get props => [title, body, receivedAt];
}

class RealtimeState extends Equatable {
  final RealtimeConnectionStatus status;
  final List<String> salles;
  final AgentNotificationItem? pendingNotification;
  final Map<String, dynamic>? lastRdvPayload;
  final int rdvEventCounter;
  final String? errorCode;
  final bool requiresReauth;

  const RealtimeState({
    this.status = RealtimeConnectionStatus.disconnected,
    this.salles = const [],
    this.pendingNotification,
    this.lastRdvPayload,
    this.rdvEventCounter = 0,
    this.errorCode,
    this.requiresReauth = false,
  });

  RealtimeState copyWith({
    RealtimeConnectionStatus? status,
    List<String>? salles,
    AgentNotificationItem? pendingNotification,
    bool clearPendingNotification = false,
    Map<String, dynamic>? lastRdvPayload,
    int? rdvEventCounter,
    String? errorCode,
    bool clearError = false,
    bool? requiresReauth,
  }) {
    return RealtimeState(
      status: status ?? this.status,
      salles: salles ?? this.salles,
      pendingNotification: clearPendingNotification
          ? null
          : (pendingNotification ?? this.pendingNotification),
      lastRdvPayload: lastRdvPayload ?? this.lastRdvPayload,
      rdvEventCounter: rdvEventCounter ?? this.rdvEventCounter,
      errorCode: clearError ? null : (errorCode ?? this.errorCode),
      requiresReauth: requiresReauth ?? this.requiresReauth,
    );
  }

  @override
  List<Object?> get props => [
        status,
        salles,
        pendingNotification,
        lastRdvPayload,
        rdvEventCounter,
        errorCode,
        requiresReauth,
      ];
}
