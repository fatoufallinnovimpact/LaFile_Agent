import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import 'api_endpoints.dart';

/// Événement de base reçu depuis le WebSocket Socket.IO `/realtime`.
sealed class RealtimeMessage {
  const RealtimeMessage();
}

/// Confirmé par le serveur via l'événement `connecte` (`type`, `salles`).
class RealtimeConnectedMessage extends RealtimeMessage {
  final String type;
  final List<String> salles;

  const RealtimeConnectedMessage({
    required this.type,
    required this.salles,
  });
}

/// Événement temps réel `rdv` reçu pour l'agent.
class RealtimeRdvMessage extends RealtimeMessage {
  final Map<String, dynamic> payload;

  const RealtimeRdvMessage(this.payload);
}

/// Événement temps réel `notification` destiné à l'agent.
class RealtimeNotificationMessage extends RealtimeMessage {
  final String title;
  final String body;
  final Map<String, dynamic> payload;

  const RealtimeNotificationMessage({
    required this.title,
    required this.body,
    required this.payload,
  });
}

/// Événement `erreur` envoyé par le serveur avant fermeture (ex. jeton invalide).
class RealtimeErrorMessage extends RealtimeMessage {
  final String code;
  final String message;
  final bool requiresReauth;

  const RealtimeErrorMessage({
    required this.code,
    required this.message,
    required this.requiresReauth,
  });
}

/// Déconnexion du socket.
class RealtimeDisconnectedMessage extends RealtimeMessage {
  const RealtimeDisconnectedMessage();
}

/// Service Socket.IO connecté au namespace `/realtime` avec `auth: { jeton }`.
class RealtimeService {
  io.Socket? _socket;
  final StreamController<RealtimeMessage> _controller =
      StreamController<RealtimeMessage>.broadcast();

  Stream<RealtimeMessage> get messages => _controller.stream;

  bool get isConnected => _socket?.connected == true;

  void connect(String jeton) {
    disconnect();

    final socket = io.io(
      ApiEndpoints.realtimeUrl,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .setAuth({'jeton': jeton})
          .disableAutoConnect()
          .enableReconnection()
          .setReconnectionAttempts(10)
          .setReconnectionDelay(2000)
          .build(),
    );

    socket.on('connecte', (data) {
      final map = _asMap(data);
      final type = (map['type'] ?? 'agent').toString();
      final rawSalles = map['salles'];
      final salles = rawSalles is List
          ? rawSalles.map((e) => e.toString()).toList()
          : <String>[];
      debugPrint('[Realtime] connecte: type=$type, salles=$salles');
      _emit(RealtimeConnectedMessage(type: type, salles: salles));
    });

    socket.on('rdv', (data) {
      final map = _asMap(data);
      debugPrint('[Realtime] rdv reçu: $map');
      _emit(RealtimeRdvMessage(map));
    });

    socket.on('notification', (data) {
      final map = _asMap(data);
      final title = (map['titre'] ?? map['title'] ?? 'La File Agent')
          .toString()
          .trim();
      final body =
          (map['message'] ?? map['corps'] ?? map['body'] ?? map['texte'] ?? '')
              .toString()
              .trim();
      debugPrint('[Realtime] notification reçue: $title - $body');
      _emit(
        RealtimeNotificationMessage(
          title: title.isEmpty ? 'La File Agent' : title,
          body: body,
          payload: map,
        ),
      );
    });

    socket.on('erreur', (data) {
      final map = _asMap(data);
      final code = (map['code'] ?? 'ERREUR').toString();
      final message = (map['message'] ?? '').toString();
      final requiresReauth = _isAuthErrorCode(code, message);
      debugPrint(
        '[Realtime] erreur serveur: code=$code, requiresReauth=$requiresReauth',
      );
      _emit(
        RealtimeErrorMessage(
          code: code,
          message: message,
          requiresReauth: requiresReauth,
        ),
      );
      if (requiresReauth) {
        disconnect();
      }
    });

    socket.onConnectError((data) {
      final text = data?.toString() ?? '';
      debugPrint('[Realtime] connect_error: $text');
      if (_isAuthErrorCode(text, text)) {
        _emit(
          RealtimeErrorMessage(
            code: '401',
            message: text,
            requiresReauth: true,
          ),
        );
        disconnect();
      }
    });

    socket.onDisconnect((_) {
      debugPrint('[Realtime] déconnecté');
      _emit(const RealtimeDisconnectedMessage());
    });

    _socket = socket;
    socket.connect();
  }

  void disconnect() {
    final existing = _socket;
    _socket = null;
    if (existing != null) {
      existing
        ..clearListeners()
        ..disconnect()
        ..dispose();
    }
  }

  void dispose() {
    disconnect();
    if (!_controller.isClosed) {
      _controller.close();
    }
  }

  void _emit(RealtimeMessage msg) {
    if (!_controller.isClosed) {
      _controller.add(msg);
    }
  }

  Map<String, dynamic> _asMap(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    if (data is String && data.isNotEmpty) return {'message': data};
    return <String, dynamic>{};
  }

  bool _isAuthErrorCode(String code, String message) {
    final combined = '$code $message'.toLowerCase();
    return combined.contains('401') ||
        combined.contains('jeton') ||
        combined.contains('token') ||
        combined.contains('auth') ||
        combined.contains('expire') ||
        combined.contains('invalide') ||
        combined.contains('session');
  }
}
