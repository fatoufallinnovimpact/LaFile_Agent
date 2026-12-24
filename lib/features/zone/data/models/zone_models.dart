import 'package:equatable/equatable.dart';

/// Zone d'approche renvoyée par `/v1/agents/references` et `/v1/agents/zones/{id}`.
class ZoneInfoModel extends Equatable {
  final String id;
  final String nom;
  final String type;
  final int capacite;
  final int avanceMaxMin;
  final String horaires;

  const ZoneInfoModel({
    required this.id,
    required this.nom,
    required this.type,
    required this.capacite,
    required this.avanceMaxMin,
    this.horaires = '',
  });

  factory ZoneInfoModel.fromJson(Map<String, dynamic> json) {
    return ZoneInfoModel(
      id: (json['id'] ?? '').toString(),
      nom: (json['nom'] ?? json['name'] ?? '').toString(),
      type: (json['type'] ?? '').toString(),
      capacite: _asInt(json['capacite']),
      avanceMaxMin: _asInt(json['avanceMaxMin'] ?? json['avanceMaxMinutes']),
      horaires: (json['horaires'] ?? '').toString(),
    );
  }

  @override
  List<Object?> get props => [id, nom, type, capacite, avanceMaxMin, horaires];
}

/// Camion présent dans la zone ou attendu à l'entrée (`presents` / `attendus`).
class ZoneTruckItem extends Equatable {
  final String reference;
  final String plaque;
  final String driverName;
  final String gateName;
  final String status;
  final String? qr;
  final DateTime? slotTime;
  final DateTime? arrivedAt;

  const ZoneTruckItem({
    required this.reference,
    required this.plaque,
    this.driverName = '',
    this.gateName = '',
    this.status = '',
    this.qr,
    this.slotTime,
    this.arrivedAt,
  });

  bool get isCalled {
    final s = status.toLowerCase();
    return s == 'appele' || s == 'appelé' || s == 'called';
  }

  factory ZoneTruckItem.fromJson(Map<String, dynamic> json) {
    return ZoneTruckItem(
      reference: (json['reference'] ?? json['id'] ?? '').toString(),
      plaque: (json['plaque'] ?? json['immatriculation'] ?? json['truckPlate'] ?? '')
          .toString(),
      driverName: (json['chauffeur'] ?? json['driverName'] ?? '').toString(),
      gateName: (json['porte'] ?? json['gateName'] ?? '').toString(),
      status: (json['statut'] ?? json['status'] ?? '').toString(),
      qr: json['qr']?.toString(),
      slotTime: _asDateTime(
        json['creneau'] ?? json['heurePassage'] ?? json['debut'] ?? json['slot'],
      ),
      arrivedAt: _asDateTime(json['arriveLe'] ?? json['entreeLe']),
    );
  }

  @override
  List<Object?> get props => [
        reference,
        plaque,
        driverName,
        gateName,
        status,
        qr,
        slotTime,
        arrivedAt,
      ];
}

/// Passage enregistré dans l'historique `passages` de `GET /v1/agents/zones/{id}`.
class ZonePassageItem extends Equatable {
  final DateTime? le;
  final String sens;
  final String resultat;
  final String? detail;
  final String plaque;
  final String reference;
  final String agent;

  const ZonePassageItem({
    required this.le,
    required this.sens,
    required this.resultat,
    this.detail,
    required this.plaque,
    required this.reference,
    required this.agent,
  });

  bool get isAccepted => resultat.toLowerCase().contains('accepte');
  bool get isRedirected {
    final r = resultat.toLowerCase();
    return r.contains('renvoye') || r.contains('oriente') || r.contains('pleine');
  }

  factory ZonePassageItem.fromJson(Map<String, dynamic> json) {
    final rawDetail = json['detail']?.toString().trim();
    return ZonePassageItem(
      le: _asDateTime(json['le']),
      sens: (json['sens'] ?? '').toString(),
      resultat: (json['resultat'] ?? '').toString(),
      detail: (rawDetail == null || rawDetail.isEmpty) ? null : rawDetail,
      plaque: (json['plaque'] ?? '').toString(),
      reference: (json['reference'] ?? '').toString(),
      agent: (json['agent'] ?? '').toString(),
    );
  }

  @override
  List<Object?> get props => [le, sens, resultat, detail, plaque, reference, agent];
}

/// Données complètes renvoyées par `GET /v1/agents/zones/{id}`.
class ZoneDashboardData extends Equatable {
  final ZoneInfoModel zone;
  final int occupation;
  final List<ZoneTruckItem> presents;
  final List<ZoneTruckItem> attendus;
  final List<ZonePassageItem> passages;

  const ZoneDashboardData({
    required this.zone,
    required this.occupation,
    required this.presents,
    required this.attendus,
    required this.passages,
  });

  List<ZoneTruckItem> get calledExits =>
      presents.where((t) => t.isCalled).toList();

  factory ZoneDashboardData.fromJson(Map<String, dynamic> json) {
    final zoneRaw = json['zone'];
    final zoneMap = zoneRaw is Map<String, dynamic>
        ? zoneRaw
        : (zoneRaw is Map ? Map<String, dynamic>.from(zoneRaw) : <String, dynamic>{});

    List<T> parseList<T>(dynamic raw, T Function(Map<String, dynamic>) parser) {
      if (raw is! List) return const [];
      return raw
          .whereType<Map>()
          .map((e) => parser(Map<String, dynamic>.from(e)))
          .toList();
    }

    return ZoneDashboardData(
      zone: ZoneInfoModel.fromJson(zoneMap),
      occupation: _asInt(json['occupation']),
      presents: parseList(json['presents'], ZoneTruckItem.fromJson),
      attendus: parseList(json['attendus'], ZoneTruckItem.fromJson),
      passages: parseList(json['passages'], ZonePassageItem.fromJson),
    );
  }

  @override
  List<Object?> get props => [zone, occupation, presents, attendus, passages];
}

/// Références renvoyées par `GET /v1/agents/references`.
class AgentReferencesData extends Equatable {
  final List<ZoneInfoModel> zones;

  const AgentReferencesData({required this.zones});

  factory AgentReferencesData.fromJson(Map<String, dynamic> json) {
    final rawZones = json['zones'] ?? json['zonesApproche'] ?? const [];
    final zones = rawZones is List
        ? rawZones
            .whereType<Map>()
            .map((e) => ZoneInfoModel.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : <ZoneInfoModel>[];
    return AgentReferencesData(zones: zones);
  }

  /// Trouve la zone correspondant au site de l'agent (ex. `"Parking GFC"` -> `id: "GFC"`).
  ZoneInfoModel? resolveForSite(String? site) {
    if (zones.isEmpty) return null;
    final norm = (site ?? '').trim().toLowerCase();
    if (norm.isNotEmpty) {
      for (final z in zones) {
        if (z.id.toLowerCase() == norm ||
            z.nom.toLowerCase() == norm ||
            z.nom.toLowerCase().contains(norm) ||
            norm.contains(z.id.toLowerCase())) {
          return z;
        }
      }
    }
    return zones.first;
  }

  @override
  List<Object?> get props => [zones];
}

int _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.round();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

DateTime? _asDateTime(dynamic value) {
  if (value == null) return null;
  if (value is DateTime) return value.toLocal();
  final parsed = DateTime.tryParse(value.toString());
  return parsed?.toLocal();
}
