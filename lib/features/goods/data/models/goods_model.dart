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
  final String? zoneId;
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
    this.zoneId,
    this.gps,
    required this.status,
    this.dangereux = false,
    this.photoAtMinutes,
    this.photoPath,
  });

  GoodsModel copyWith({
    String? zoneId,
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
      zoneId: zoneId ?? this.zoneId,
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
        zoneId,
        gps,
        status,
        dangereux,
        photoAtMinutes,
        photoPath,
      ];
}
