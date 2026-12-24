import 'package:equatable/equatable.dart';

/// Camion en transit attendant une balise (`GET /v1/agents/beacons/expected`).
class BaliseTruckItem extends Equatable {
  final String reference;
  final String plaque;
  final String regime;
  final String status;
  final String? qr;
  final DateTime? slotTime;
  final DateTime? baliseSlotTime;

  const BaliseTruckItem({
    required this.reference,
    required this.plaque,
    this.regime = '',
    this.status = '',
    this.qr,
    this.slotTime,
    this.baliseSlotTime,
  });

  bool get isReadyNow {
    final s = status.toLowerCase();
    return s.isEmpty ||
        s == 'balise' ||
        s == 'en_zone' ||
        s == 'au_poste' ||
        s == 'a_poser';
  }

  factory BaliseTruckItem.fromJson(Map<String, dynamic> json) {
    return BaliseTruckItem(
      reference: (json['reference'] ?? json['id'] ?? '').toString(),
      plaque:
          (json['plaque'] ?? json['immatriculation'] ?? json['truckPlate'] ?? '')
              .toString(),
      regime: (json['regime'] ?? json['type'] ?? '').toString(),
      status: (json['statut'] ?? json['status'] ?? '').toString(),
      qr: json['qr']?.toString(),
      slotTime: _asDateTime(
        json['creneau'] ?? json['heurePassage'] ?? json['debut'],
      ),
      baliseSlotTime: _asDateTime(json['creneauBalise'] ?? json['baliseSlot']),
    );
  }

  @override
  List<Object?> get props => [
        reference,
        plaque,
        regime,
        status,
        qr,
        slotTime,
        baliseSlotTime,
      ];
}

/// Informations du poste balises (issues de `/v1/agents/references` + `/v1/agents/beacons/expected`).
class BalisePostInfoModel extends Equatable {
  final String name;
  final String locationName;
  final String horaires;
  final int capaciteParCreneau;

  const BalisePostInfoModel({
    this.name = '',
    this.locationName = '',
    this.horaires = '',
    this.capaciteParCreneau = 0,
  });

  factory BalisePostInfoModel.fromReferencesJson(
    Map<String, dynamic> json, {
    String? fallbackSite,
  }) {
    final rawPost = json['posteBalises'] ?? json['posteBalise'] ?? json['balise'];
    final postMap = rawPost is Map ? Map<String, dynamic>.from(rawPost) : const {};
    final rawZones = json['zones'];
    String defaultZoneName = fallbackSite ?? '';
    if (defaultZoneName.isEmpty && rawZones is List && rawZones.isNotEmpty) {
      final first = rawZones.first;
      if (first is Map) {
        defaultZoneName = (first['nom'] ?? first['name'] ?? '').toString();
      }
    }

    return BalisePostInfoModel(
      name: (postMap['nom'] ?? postMap['name'] ?? fallbackSite ?? '').toString(),
      locationName:
          (postMap['lieu'] ?? postMap['zone'] ?? defaultZoneName).toString(),
      horaires: (postMap['horaires'] ?? '').toString(),
      capaciteParCreneau: _asInt(
        postMap['capaciteParCreneau'] ?? postMap['capacite'],
      ),
    );
  }

  @override
  List<Object?> get props => [name, locationName, horaires, capaciteParCreneau];
}

/// Réponse de `GET /v1/agents/beacons/expected`.
class BaliseExpectedData extends Equatable {
  final String moment;
  final List<BaliseTruckItem> camions;

  const BaliseExpectedData({
    required this.moment,
    required this.camions,
  });

  bool get poseEnZone => moment.toLowerCase() == 'en_zone';

  List<BaliseTruckItem> get atPost =>
      camions.where((c) => c.isReadyNow).toList();

  List<BaliseTruckItem> get upcoming =>
      camions.where((c) => !c.isReadyNow).toList();

  factory BaliseExpectedData.fromJson(Map<String, dynamic> json) {
    final rawList = json['camions'] ?? const [];
    final items = rawList is List
        ? rawList
            .whereType<Map>()
            .map((e) => BaliseTruckItem.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : <BaliseTruckItem>[];
    return BaliseExpectedData(
      moment: (json['moment'] ?? 'en_zone').toString(),
      camions: items,
    );
  }

  @override
  List<Object?> get props => [moment, camions];
}

int _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.round();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

DateTime? _asDateTime(dynamic value) {
  if (value == null) return null;
  if (value is DateTime) return value.toLocal();
  return DateTime.tryParse(value.toString())?.toLocal();
}
