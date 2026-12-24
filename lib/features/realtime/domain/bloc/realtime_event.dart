part of 'realtime_bloc.dart';

abstract class RealtimeEvent extends Equatable {
  const RealtimeEvent();

  @override
  List<Object?> get props => [];
}

class RealtimeConnectRequested extends RealtimeEvent {
  final String token;

  const RealtimeConnectRequested(this.token);

  @override
  List<Object?> get props => [token];
}

class RealtimeDisconnectRequested extends RealtimeEvent {
  const RealtimeDisconnectRequested();
}

class RealtimeNotificationConsumed extends RealtimeEvent {
  const RealtimeNotificationConsumed();
}

class RealtimeReauthHandled extends RealtimeEvent {
  const RealtimeReauthHandled();
}

class _RealtimeMessageReceived extends RealtimeEvent {
  final RealtimeMessage message;

  const _RealtimeMessageReceived(this.message);

  @override
  List<Object?> get props => [message];
}
