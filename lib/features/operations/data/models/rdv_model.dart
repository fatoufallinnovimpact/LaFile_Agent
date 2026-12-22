import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';

class ApproachZone extends Equatable {
  final String id;
  final String name;
  final String horaires;
  final int capacite;
  final int avanceMaxMinutes;
  final List<String> acceptedOps;

  const ApproachZone({
    required this.id,
    required this.name,
    required this.horaires,
    required this.capacite,
    required this.avanceMaxMinutes,
    required this.acceptedOps,
  });

  @override
  List<Object?> get props =>
      [id, name, horaires, capacite, avanceMaxMinutes, acceptedOps];
}

class BalisePostInfo extends Equatable {
  final String name;
  final String horaires;
  final int capaciteParCreneau;
  final bool poseEnZone;

  const BalisePostInfo({
    required this.name,
    required this.horaires,
    required this.capaciteParCreneau,
    this.poseEnZone = false,
  });

  @override
  List<Object?> get props => [name, horaires, capaciteParCreneau, poseEnZone];
}

enum RdvStatus {
  demande,
  aAffecter,
  valide,
  enRoute,
  entreeZone,
  enZone,
  appele,
  entre,
  chargement,
  enleve,
  balise,
  sorti,
  annule,
  absent,
  refuse,
}

extension RdvStatusExt on RdvStatus {
  String get label {
    switch (this) {
      case RdvStatus.demande:
        return 'Demandé';
      case RdvStatus.aAffecter:
        return 'À affecter';
      case RdvStatus.valide:
        return 'Validé';
      case RdvStatus.enRoute:
        return 'En route';
      case RdvStatus.entreeZone:
        return "À l'entrée de zone";
      case RdvStatus.enZone:
        return "En zone d'approche";
      case RdvStatus.appele:
        return 'Appelé';
      case RdvStatus.entre:
        return 'Entré (circuit vert)';
      case RdvStatus.chargement:
        return 'Au chargement';
      case RdvStatus.enleve:
        return 'Enlevé';
      case RdvStatus.balise:
        return 'Au poste des balises';
      case RdvStatus.sorti:
        return 'Sorti';
      case RdvStatus.annule:
        return 'Annulé';
      case RdvStatus.absent:
        return 'Absent';
      case RdvStatus.refuse:
        return 'Refusé';
    }
  }

  bool get isActive => const {
        RdvStatus.valide,
        RdvStatus.enRoute,
        RdvStatus.entreeZone,
        RdvStatus.enZone,
        RdvStatus.appele,
        RdvStatus.entre,
        RdvStatus.chargement,
        RdvStatus.enleve,
        RdvStatus.balise,
      }.contains(this);
}

class RdvModel extends Equatable {
  final String id;
  final String type;
  final String regime;
  final String terminalId;
  final String gateName;
  final String? goodsId;
  final String exportNum;
  final String truckPlate;
  final String driverName;
  final int slotMinutes;
  final RdvStatus status;
  final String zoneId;
  final int? arrivedAtMinutes;
  final int? zoneAtMinutes;
  final int? calledAtMinutes;
  final int? zoneExitAtMinutes;
  final int? loadStartMinutes;
  final int? pickedAtMinutes;
  final int? baliseSlotMinutes;
  final int? balisedAtMinutes;
  final String baliseNumber;

  const RdvModel({
    required this.id,
    required this.type,
    required this.regime,
    required this.terminalId,
    required this.gateName,
    this.goodsId,
    this.exportNum = '',
    required this.truckPlate,
    required this.driverName,
    required this.slotMinutes,
    required this.status,
    this.zoneId = 'GFC',
    this.arrivedAtMinutes,
    this.zoneAtMinutes,
    this.calledAtMinutes,
    this.zoneExitAtMinutes,
    this.loadStartMinutes,
    this.pickedAtMinutes,
    this.baliseSlotMinutes,
    this.balisedAtMinutes,
    this.baliseNumber = '',
  });

  RdvModel copyWith({
    RdvStatus? status,
    String? zoneId,
    int? zoneAtMinutes,
    int? zoneExitAtMinutes,
    int? pickedAtMinutes,
    int? balisedAtMinutes,
    String? baliseNumber,
  }) {
    return RdvModel(
      id: id,
      type: type,
      regime: regime,
      terminalId: terminalId,
      gateName: gateName,
      goodsId: goodsId,
      exportNum: exportNum,
      truckPlate: truckPlate,
      driverName: driverName,
      slotMinutes: slotMinutes,
      status: status ?? this.status,
      zoneId: zoneId ?? this.zoneId,
      arrivedAtMinutes: arrivedAtMinutes,
      zoneAtMinutes: zoneAtMinutes ?? this.zoneAtMinutes,
      calledAtMinutes: calledAtMinutes,
      zoneExitAtMinutes: zoneExitAtMinutes ?? this.zoneExitAtMinutes,
      loadStartMinutes: loadStartMinutes,
      pickedAtMinutes: pickedAtMinutes ?? this.pickedAtMinutes,
      baliseSlotMinutes: baliseSlotMinutes,
      balisedAtMinutes: balisedAtMinutes ?? this.balisedAtMinutes,
      baliseNumber: baliseNumber ?? this.baliseNumber,
    );
  }

  @override
  List<Object?> get props => [
        id,
        type,
        regime,
        terminalId,
        gateName,
        goodsId,
        exportNum,
        truckPlate,
        driverName,
        slotMinutes,
        status,
        zoneId,
        arrivedAtMinutes,
        zoneAtMinutes,
        calledAtMinutes,
        zoneExitAtMinutes,
        loadStartMinutes,
        pickedAtMinutes,
        baliseSlotMinutes,
        balisedAtMinutes,
        baliseNumber,
      ];
}

enum ScanKind { entry, exit, pickup, balise }

extension ScanKindExt on ScanKind {
  String get title {
    switch (this) {
      case ScanKind.entry:
        return 'scanner.kind_entry'.tr();
      case ScanKind.exit:
        return 'scanner.kind_exit'.tr();
      case ScanKind.pickup:
        return 'scanner.kind_pickup'.tr();
      case ScanKind.balise:
        return 'scanner.kind_balise'.tr();
    }
  }
}

enum ScanResultTone { ok, mid, ko }

class ScanResultModel extends Equatable {
  final bool ok;
  final ScanResultTone tone;
  final String title;
  final String why;
  final ScanKind kind;

  const ScanResultModel({
    required this.ok,
    required this.tone,
    required this.title,
    required this.why,
    required this.kind,
  });

  @override
  List<Object?> get props => [ok, tone, title, why, kind];
}
