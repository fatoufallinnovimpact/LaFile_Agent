import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';

enum GoodsStatus { attente, prete, enlevee, livree }

extension GoodsStatusExt on GoodsStatus {
  String get shortLabel {
    switch (this) {
      case GoodsStatus.prete:
        return 'goods.status_ready_short'.tr();
      case GoodsStatus.attente:
        return 'goods.status_pending'.tr();
      case GoodsStatus.enlevee:
        return 'goods.status_picked'.tr();
      case GoodsStatus.livree:
        return 'goods.status_delivered'.tr();
    }
  }

  String get detailLabel {
    switch (this) {
      case GoodsStatus.prete:
        return 'goods.status_ready_detail'.tr();
      case GoodsStatus.attente:
        return 'goods.status_pending'.tr();
      case GoodsStatus.enlevee:
        return 'goods.status_picked'.tr();
      case GoodsStatus.livree:
        return 'goods.status_delivered'.tr();
    }
  }

  String get apiValue {
    switch (this) {
      case GoodsStatus.attente:
        return 'en_attente';
      case GoodsStatus.prete:
        return 'prete';
      case GoodsStatus.enlevee:
        return 'enlevee';
      case GoodsStatus.livree:
        return 'livree';
    }
  }

  static GoodsStatus fromApiValue(String raw) {
    switch (raw.trim().toLowerCase()) {
      case 'prete':
      case 'prête':
      case 'prete_a_enlever':
      case 'ready':
        return GoodsStatus.prete;
      case 'enlevee':
      case 'enlevée':
      case 'enleve':
      case 'picked':
        return GoodsStatus.enlevee;
      case 'livree':
      case 'livrée':
      case 'delivered':
        return GoodsStatus.livree;
      default:
        return GoodsStatus.attente;
    }
  }
}

class GpsPoint extends Equatable {
  final String lat;
  final String lon;
  final int accuracyMeters;
  final int recordedAtMinutes;

  const GpsPoint({
    required this.lat,
    required this.lon,
    required this.accuracyMeters,
    required this.recordedAtMinutes,
  });

  static GpsPoint? tryFromJson(Map<String, dynamic> json) {
    final gpsObj = json['gps'] is Map ? json['gps'] as Map : json;
    final rawLat = gpsObj['latitude'] ?? gpsObj['lat'];
    final rawLon = gpsObj['longitude'] ?? gpsObj['lon'] ?? gpsObj['lng'];
    if (rawLat == null || rawLon == null) return null;

    final latNum = double.tryParse(rawLat.toString());
    final lonNum = double.tryParse(rawLon.toString());
    if (latNum == null || lonNum == null) return null;

    final acc = int.tryParse(
          (gpsObj['precision'] ?? gpsObj['accuracyMeters'] ?? '5').toString(),
        ) ??
        5;

    final rawTime = gpsObj['enregistreLe'] ?? gpsObj['recordedAt'];
    final dt = rawTime != null ? DateTime.tryParse(rawTime.toString())?.toLocal() : null;
    final now = DateTime.now();
    final mins = dt != null
        ? dt.hour * 60 + dt.minute
        : (now.hour * 60 + now.minute);

    return GpsPoint(
      lat: latNum.toStringAsFixed(5),
      lon: lonNum.toStringAsFixed(5),
      accuracyMeters: acc,
      recordedAtMinutes: mins,
    );
  }

  @override
  List<Object?> get props => [lat, lon, accuracyMeters, recordedAtMinutes];
}

class GoodsZone extends Equatable {
  final String id;
  final String terminalId;
  final String name;

  const GoodsZone({
    required this.id,
    required this.terminalId,
    required this.name,
  });

  factory GoodsZone.fromJson(Map<String, dynamic> json) {
    return GoodsZone(
      id: (json['id'] ?? json['code'] ?? '').toString(),
      terminalId: (json['terminalId'] ?? json['terminal'] ?? '').toString(),
      name: (json['nom'] ?? json['name'] ?? json['libelle'] ?? json['id'] ?? '')
          .toString(),
    );
  }

  @override
  List<Object?> get props => [id, terminalId, name];
}

class TerminalInfo extends Equatable {
  final String id;
  final String name;
  final String operatorName;
  final String defaultPosMode;

  const TerminalInfo({
    required this.id,
    required this.name,
    required this.operatorName,
    required this.defaultPosMode,
  });

  factory TerminalInfo.fromJson(Map<String, dynamic> json) {
    return TerminalInfo(
      id: (json['id'] ?? json['code'] ?? '').toString(),
      name: (json['nom'] ?? json['name'] ?? '').toString(),
      operatorName: (json['operateur'] ?? json['operatorName'] ?? '').toString(),
      defaultPosMode: (json['modePosition'] ?? 'zone').toString(),
    );
  }

  @override
  List<Object?> get props => [id, name, operatorName, defaultPosMode];
}

class GoodsModel extends Equatable {
  final String id;
  final String kind;
  final String number;
  final String size;
  final String ctype;
  final String plomb;
  final String bl;
  final String navire;
  final String cie;
  final double poids;
  final String terminalId;
  final String terminalName;
  final String? zoneId;
  final String? zoneName;
  final GpsPoint? gps;
  final GoodsStatus status;
  final bool dangereux;
  final int? photoAtMinutes;
  final String? photoPath;

  const GoodsModel({
    required this.id,
    required this.kind,
    required this.number,
    required this.size,
    required this.ctype,
    required this.plomb,
    required this.bl,
    required this.navire,
    required this.cie,
    required this.poids,
    required this.terminalId,
    this.terminalName = '',
    this.zoneId,
    this.zoneName,
    this.gps,
    required this.status,
    this.dangereux = false,
    this.photoAtMinutes,
    this.photoPath,
  });

  factory GoodsModel.fromJson(Map<String, dynamic> json) {
    final terminalObj = json['terminal'];
    final terminalId = terminalObj is Map
        ? (terminalObj['id'] ?? '').toString()
        : (json['terminalId'] ?? json['terminal'] ?? '').toString();
    final terminalName = terminalObj is Map
        ? (terminalObj['nom'] ?? terminalObj['name'] ?? '').toString()
        : (json['terminalNom'] ?? json['terminalName'] ?? '').toString();

    final aireObj = json['aire'] ?? json['zone'];
    final zoneId = aireObj is Map
        ? aireObj['id']?.toString()
        : (json['aireId'] ?? json['zoneId'] ?? json['aire'])?.toString();
    final zoneName = aireObj is Map
        ? (aireObj['nom'] ?? aireObj['name'])?.toString()
        : (json['aireNom'] ?? json['zoneNom'])?.toString();

    final poidsRaw = json['poids'] ?? json['weight'];
    final poids = poidsRaw is num
        ? poidsRaw.toDouble()
        : double.tryParse(poidsRaw?.toString() ?? '') ?? 0.0;

    return GoodsModel(
      id: (json['id'] ?? '').toString(),
      kind: (json['nature'] ?? json['categorie'] ?? json['type'] ?? 'Conteneur')
          .toString(),
      number: (json['numero'] ??
              json['conteneur'] ??
              json['code'] ??
              json['libelle'] ??
              json['id'] ??
              '')
          .toString(),
      size: (json['taille'] ?? json['size'] ?? '').toString(),
      ctype: (json['typeConteneur'] ?? json['sousType'] ?? json['ctype'] ?? '')
          .toString(),
      plomb: (json['plomb'] ?? json['scelle'] ?? '').toString(),
      bl: (json['bl'] ?? json['connaissement'] ?? '').toString(),
      navire: (json['navire'] ?? '').toString(),
      cie: (json['compagnie'] ?? json['armateur'] ?? json['cie'] ?? '')
          .toString(),
      poids: poids,
      terminalId: terminalId,
      terminalName: terminalName,
      zoneId: (zoneId == null || zoneId.isEmpty) ? null : zoneId,
      zoneName: (zoneName == null || zoneName.isEmpty) ? null : zoneName,
      gps: GpsPoint.tryFromJson(json),
      status: GoodsStatusExt.fromApiValue(
        (json['statut'] ?? json['status'] ?? 'en_attente').toString(),
      ),
      dangereux: json['dangereux'] == true || json['matiereDangereuse'] == true,
    );
  }

  GoodsModel copyWith({
    String? zoneId,
    String? zoneName,
    GpsPoint? gps,
    GoodsStatus? status,
    int? photoAtMinutes,
    String? photoPath,
  }) {
    return GoodsModel(
      id: id,
      kind: kind,
      number: number,
      size: size,
      ctype: ctype,
      plomb: plomb,
      bl: bl,
      navire: navire,
      cie: cie,
      poids: poids,
      terminalId: terminalId,
      terminalName: terminalName,
      zoneId: zoneId ?? this.zoneId,
      zoneName: zoneName ?? this.zoneName,
      gps: gps ?? this.gps,
      status: status ?? this.status,
      dangereux: dangereux,
      photoAtMinutes: photoAtMinutes ?? this.photoAtMinutes,
      photoPath: photoPath ?? this.photoPath,
    );
  }

  @override
  List<Object?> get props => [
        id,
        kind,
        number,
        size,
        ctype,
        plomb,
        bl,
        navire,
        cie,
        poids,
        terminalId,
        terminalName,
        zoneId,
        zoneName,
        gps,
        status,
        dangereux,
        photoAtMinutes,
        photoPath,
      ];
}
