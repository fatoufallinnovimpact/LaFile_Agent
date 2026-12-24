part of 'zone_bloc.dart';

abstract class ZoneEvent extends Equatable {
  const ZoneEvent();

  @override
  List<Object?> get props => [];
}

/// Charge les références (`/v1/agents/references`) puis la zone de l'agent (`/v1/agents/zones/{id}`).
class ZoneInitializedForAgent extends ZoneEvent {
  final String? agentSite;

  const ZoneInitializedForAgent({this.agentSite});

  @override
  List<Object?> get props => [agentSite];
}

/// Rafraîchit la zone active (`/v1/agents/zones/{id}`), par exemple sur événement WebSocket `rdv`.
class ZoneRefreshed extends ZoneEvent {
  final String? zoneId;

  const ZoneRefreshed({this.zoneId});

  @override
  List<Object?> get props => [zoneId];
}

/// Scan à l'entrée de zone (`POST /v1/agents/zones/entry`).
class ZoneEntrySubmitted extends ZoneEvent {
  final String? qr;
  final String? plaque;
  final String languageCode;

  const ZoneEntrySubmitted({
    this.qr,
    this.plaque,
    required this.languageCode,
  });

  @override
  List<Object?> get props => [qr, plaque, languageCode];
}

/// Scan à la sortie de zone (`POST /v1/agents/zones/exit`).
class ZoneExitSubmitted extends ZoneEvent {
  final String? qr;
  final String? plaque;
  final String languageCode;

  const ZoneExitSubmitted({
    this.qr,
    this.plaque,
    required this.languageCode,
  });

  @override
  List<Object?> get props => [qr, plaque, languageCode];
}

/// Réinitialise l'état de la zone lors de la déconnexion.
class ZoneReset extends ZoneEvent {
  const ZoneReset();
}
