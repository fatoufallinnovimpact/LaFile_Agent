import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/realtime_service.dart';

part 'realtime_event.dart';
part 'realtime_state.dart';

/// BLoC temps réel gérant la connexion Socket.IO `/realtime`,
/// les événements `rdv`, les notifications agent et les erreurs d'authentification.
class RealtimeBloc extends Bloc<RealtimeEvent, RealtimeState> {
  RealtimeBloc({required this.realtimeService}) : super(const RealtimeState()) {
    on<RealtimeConnectRequested>(_onConnectRequested);
    on<RealtimeDisconnectRequested>(_onDisconnectRequested);
    on<RealtimeNotificationConsumed>(_onNotificationConsumed);
    on<RealtimeReauthHandled>(_onReauthHandled);
    on<_RealtimeMessageReceived>(_onMessageReceived);

    _subscription = realtimeService.messages.listen(
      (msg) => add(_RealtimeMessageReceived(msg)),
    );
  }

  final RealtimeService realtimeService;
  StreamSubscription<RealtimeMessage>? _subscription;

  void _onConnectRequested(
    RealtimeConnectRequested event,
    Emitter<RealtimeState> emit,
  ) {
    if (event.token.isEmpty) return;
    emit(
      state.copyWith(
        status: RealtimeConnectionStatus.connecting,
        clearError: true,
        requiresReauth: false,
      ),
    );
    realtimeService.connect(event.token);
  }

  void _onDisconnectRequested(
    RealtimeDisconnectRequested event,
    Emitter<RealtimeState> emit,
  ) {
    realtimeService.disconnect();
    emit(const RealtimeState());
  }

  void _onNotificationConsumed(
    RealtimeNotificationConsumed event,
    Emitter<RealtimeState> emit,
  ) {
    emit(state.copyWith(clearPendingNotification: true));
  }

  void _onReauthHandled(
    RealtimeReauthHandled event,
    Emitter<RealtimeState> emit,
  ) {
    emit(state.copyWith(requiresReauth: false, clearError: true));
  }

  void _onMessageReceived(
    _RealtimeMessageReceived event,
    Emitter<RealtimeState> emit,
  ) {
    final msg = event.message;
    switch (msg) {
      case RealtimeConnectedMessage():
        emit(
          state.copyWith(
            status: RealtimeConnectionStatus.connected,
            salles: msg.salles,
            clearError: true,
            requiresReauth: false,
          ),
        );
        break;

      case RealtimeRdvMessage():
        emit(
          state.copyWith(
            lastRdvPayload: msg.payload,
            rdvEventCounter: state.rdvEventCounter + 1,
          ),
        );
        break;

      case RealtimeNotificationMessage():
        emit(
          state.copyWith(
            pendingNotification: AgentNotificationItem(
              title: msg.title,
              body: msg.body,
              receivedAt: DateTime.now(),
            ),
          ),
        );
        break;

      case RealtimeErrorMessage():
        emit(
          state.copyWith(
            status: RealtimeConnectionStatus.error,
            errorCode: msg.code,
            requiresReauth: msg.requiresReauth,
          ),
        );
        break;

      case RealtimeDisconnectedMessage():
        if (state.status != RealtimeConnectionStatus.error) {
          emit(state.copyWith(status: RealtimeConnectionStatus.disconnected));
        }
        break;
    }
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    realtimeService.dispose();
    return super.close();
  }
}
