import 'package:easy_localization/easy_localization.dart';
import '../../../../core/utils/app_constants.dart';
import '../../../../core/utils/formatters.dart';
import '../../../goods/data/models/goods_model.dart';
import '../../../goods/data/repositories/goods_repository.dart';
import '../models/rdv_model.dart';

/// Repository partagé des rendez-vous, contrôles de zone, enlèvements et balises.
class OperationsRepository {
  OperationsRepository({required this.goodsRepository}) : _rdvs = _seedRdvs();

  final GoodsRepository goodsRepository;
  final List<RdvModel> _rdvs;
  final int nowMinutes = AppConstants.defaultStartMinutes;

  final ApproachZone approachZone = const ApproachZone(
    id: 'GFC',
    name: 'Parking GFC',
    horaires: '24 h/24',
    capacite: 14,
    avanceMaxMinutes: 120,
    acceptedOps: ['import', 'export', 'vide_retour', 'vide_enl', 'transit'],
  );

  final BalisePostInfo balisePost = const BalisePostInfo(
    name: 'Poste des balises, Sortie Nord',
    horaires: '24 h/24',
    capaciteParCreneau: 3,
    poseEnZone: false,
  );

  static List<RdvModel> _seedRdvs() => [
        const RdvModel(
          id: 'RDV-2401',
          type: 'import',
          regime: 'Mise à la consommation',
          terminalId: 'TAC',
          gateName: 'Porte Nord 1',
          goodsId: 'G1',
          truckPlate: 'DK-4821-AF',
          driverName: 'Moussa Diop',
          slotMinutes: 510,
          status: RdvStatus.entreeZone,
          arrivedAtMinutes: 458,
        ),
        const RdvModel(
          id: 'RDV-2402',
          type: 'transit',
          regime: 'Transit (Mali)',
          terminalId: 'TAC',
          gateName: 'Porte Nord 1',
          goodsId: 'G2',
          truckPlate: 'AB-2207-MD',
          driverName: 'Ibrahima Fall',
          slotMinutes: 495,
          status: RdvStatus.balise,
          baliseSlotMinutes: 535,
        ),
        const RdvModel(
          id: 'RDV-2403',
          type: 'import',
          regime: 'Mise à la consommation',
          terminalId: 'TAC',
          gateName: 'Porte Nord 2',
          goodsId: 'G3',
          truckPlate: 'DK-1934-BD',
          driverName: 'Aliou Sow',
          slotMinutes: 480,
          status: RdvStatus.enZone,
          zoneAtMinutes: 448,
        ),
        const RdvModel(
          id: 'RDV-2404',
          type: 'export',
          regime: 'Exportation',
          terminalId: 'TAC',
          gateName: 'Porte Nord 2',
          exportNum: 'MSCU 884120-5',
          truckPlate: 'DK-6610-AK',
          driverName: 'Mamadou Ba',
          slotMinutes: 495,
          status: RdvStatus.enZone,
          zoneAtMinutes: 452,
        ),
        const RdvModel(
          id: 'RDV-2405',
          type: 'transit',
          regime: 'Transit (Mali)',
          terminalId: 'TAC',
          gateName: 'Porte Nord 1',
          goodsId: 'G5',
          truckPlate: 'AB-3155-MD',
          driverName: 'Ousmane Traoré',
          slotMinutes: 465,
          status: RdvStatus.appele,
          zoneAtMinutes: 430,
          calledAtMinutes: 456,
          baliseSlotMinutes: 505,
        ),
        const RdvModel(
          id: 'RDV-2406',
          type: 'import',
          regime: 'Mise à la consommation',
          terminalId: 'TAC',
          gateName: 'Porte Nord 1',
          goodsId: 'G6',
          truckPlate: 'DK-5078-AH',
          driverName: 'Abdoulaye Kane',
          slotMinutes: 450,
          status: RdvStatus.chargement,
          zoneAtMinutes: 425,
          calledAtMinutes: 440,
          zoneExitAtMinutes: 441,
          loadStartMinutes: 451,
        ),
        const RdvModel(
          id: 'RDV-2408',
          type: 'transit',
          regime: 'Transit (Mali)',
          terminalId: 'TAC',
          gateName: 'Porte Nord 1',
          goodsId: 'G8',
          truckPlate: 'AB-4410-MD',
          driverName: 'Seydou Coulibaly',
          slotMinutes: 510,
          status: RdvStatus.enRoute,
          baliseSlotMinutes: 550,
        ),
        const RdvModel(
          id: 'RDV-2409',
          type: 'import',
          regime: 'Mise à la consommation',
          terminalId: 'TR',
          gateName: 'Porte Roulier',
          goodsId: 'G9',
          truckPlate: 'DK-8812-BA',
          driverName: 'Lamin Jallow',
          slotMinutes: 480,
          status: RdvStatus.enZone,
          zoneAtMinutes: 450,
        ),
        const RdvModel(
          id: 'RDV-2410',
          type: 'import',
          regime: 'Mise à la consommation',
          terminalId: 'TAC',
          gateName: 'Porte Nord 2',
          goodsId: 'GA',
          truckPlate: 'DK-3057-AF',
          driverName: 'Lamine Faye',
          slotMinutes: 640,
          status: RdvStatus.valide,
        ),
        const RdvModel(
          id: 'RDV-2413',
          type: 'import',
          regime: 'Mise à la consommation',
          terminalId: 'TAC',
          gateName: 'Porte Nord 2',
          goodsId: 'GD',
          truckPlate: 'DK-2280-AE',
          driverName: 'Assane Mbaye',
          slotMinutes: 435,
          status: RdvStatus.enleve,
          pickedAtMinutes: 456,
        ),
      ];

  List<RdvModel> getAll() => List.unmodifiable(_rdvs);

  List<RdvModel> getByGoodsId(String goodsId) =>
      _rdvs.where((r) => r.goodsId == goodsId).toList();

  String goodsLabelFor(RdvModel r) {
    final g = goodsRepository.getById(r.goodsId);
    if (g != null) return g.number;
    return r.exportNum.isNotEmpty
        ? r.exportNum
        : 'scanner.no_linked_goods'.tr();
  }

  int get zoneOccupancy => _rdvs
      .where((r) =>
          r.zoneId == approachZone.id &&
          (r.status == RdvStatus.enZone ||
              (r.status == RdvStatus.appele && r.zoneExitAtMinutes == null)))
      .length;

  int placeInQueue(RdvModel r) {
    final queue = _rdvs
        .where((x) =>
            x.gateName == r.gateName &&
            (x.status == RdvStatus.enZone ||
                x.status == RdvStatus.entreeZone ||
                x.status == RdvStatus.enRoute ||
                x.status == RdvStatus.valide))
        .toList()
      ..sort((a, b) => a.slotMinutes.compareTo(b.slotMinutes));
    final idx = queue.indexWhere((x) => x.id == r.id);
    return idx < 0 ? 1 : idx + 1;
  }

  bool isBaliseDueInZone(RdvModel r) =>
      r.type == 'transit' &&
      balisePost.poseEnZone &&
      r.balisedAtMinutes == null &&
      r.status == RdvStatus.enZone;

  void _replace(RdvModel updated) {
    final idx = _rdvs.indexWhere((r) => r.id == updated.id);
    if (idx >= 0) _rdvs[idx] = updated;
  }

  ScanResultModel performZoneEntry(RdvModel r) {
    if (r.status != RdvStatus.entreeZone &&
        r.status != RdvStatus.enRoute &&
        r.status != RdvStatus.valide) {
      return ScanResultModel(
        ok: false,
        tone: ScanResultTone.ko,
        title: 'scanner.refused'.tr(),
        why: 'scanner.res_entry_refused_status'
            .tr(namedArgs: {'status': r.status.label}),
        kind: ScanKind.entry,
      );
    }
    if (r.slotMinutes - nowMinutes > approachZone.avanceMaxMinutes) {
      _replace(r.copyWith(status: RdvStatus.valide, zoneId: 'SDR'));
      return ScanResultModel(
        ok: false,
        tone: ScanResultTone.mid,
        title: 'scanner.res_sent_sandiara_title'.tr(),
        why: 'scanner.res_sent_sandiara_why'.tr(namedArgs: {
          'slot': Formatters.formatHhMm(r.slotMinutes),
          'maxAdvance': Formatters.formatDuration(approachZone.avanceMaxMinutes),
        }),
        kind: ScanKind.entry,
      );
    }
    if (zoneOccupancy >= approachZone.capacite) {
      _replace(r.copyWith(zoneId: 'SDR'));
      return ScanResultModel(
        ok: false,
        tone: ScanResultTone.mid,
        title: 'scanner.res_zone_full_title'.tr(),
        why: 'scanner.res_zone_full_why'.tr(namedArgs: {
          'occupancy': '$zoneOccupancy',
          'capacity': '${approachZone.capacite}',
        }),
        kind: ScanKind.entry,
      );
    }
    final updated = r.copyWith(
      status: RdvStatus.enZone,
      zoneId: approachZone.id,
      zoneAtMinutes: nowMinutes,
    );
    _replace(updated);
    return ScanResultModel(
      ok: true,
      tone: ScanResultTone.ok,
      title: 'scanner.res_accepted_title'.tr(),
      why: 'scanner.res_accepted_why'.tr(namedArgs: {
        'driver': updated.driverName,
        'plate': updated.truckPlate,
        'place': '${placeInQueue(updated)}',
      }),
      kind: ScanKind.entry,
    );
  }

  ScanResultModel performPlateEntry(String plateRaw) {
    final plate = plateRaw.trim().toUpperCase();
    for (final r in _rdvs) {
      if (r.truckPlate.toUpperCase() == plate &&
          (r.status == RdvStatus.entreeZone ||
              r.status == RdvStatus.enRoute ||
              r.status == RdvStatus.valide)) {
        return performZoneEntry(r);
      }
    }
    return ScanResultModel(
      ok: false,
      tone: ScanResultTone.ko,
      title: 'scanner.res_no_rdv_title'.tr(),
      why: 'scanner.res_no_rdv_why'.tr(namedArgs: {
        'plate': plate.isEmpty ? 'scanner.res_empty_plate'.tr() : plate,
      }),
      kind: ScanKind.entry,
    );
  }

  ScanResultModel performZoneExit(RdvModel r) {
    _replace(r.copyWith(zoneExitAtMinutes: nowMinutes));
    return ScanResultModel(
      ok: true,
      tone: ScanResultTone.ok,
      title: 'scanner.res_exit_recorded_title'.tr(),
      why: 'scanner.res_exit_recorded_why'.tr(namedArgs: {
        'plate': r.truckPlate,
        'gate': r.gateName,
      }),
      kind: ScanKind.exit,
    );
  }

  ScanResultModel performPickup(
    RdvModel r, {
    required String agentName,
    bool wrongGoods = false,
  }) {
    if (r.status != RdvStatus.chargement) {
      return ScanResultModel(
        ok: false,
        tone: ScanResultTone.ko,
        title: 'scanner.res_op_blocked_title'.tr(),
        why: 'scanner.res_op_blocked_why'
            .tr(namedArgs: {'status': r.status.label}),
        kind: ScanKind.pickup,
      );
    }
    if (wrongGoods) {
      return ScanResultModel(
        ok: false,
        tone: ScanResultTone.ko,
        title: 'scanner.res_mismatch_title'.tr(),
        why: 'scanner.res_mismatch_why'.tr(),
        kind: ScanKind.pickup,
      );
    }
    final isDelivered = r.type == 'export' || r.type == 'vide_retour';
    if (r.goodsId != null) {
      goodsRepository.updateStatus(r.goodsId!, GoodsStatus.enlevee);
    }
    final nextStatus =
        (r.type == 'transit' && r.balisedAtMinutes == null)
            ? RdvStatus.balise
            : RdvStatus.enleve;
    _replace(r.copyWith(status: nextStatus, pickedAtMinutes: nowMinutes));
    return ScanResultModel(
      ok: true,
      tone: ScanResultTone.ok,
      title: isDelivered
          ? 'scanner.res_goods_delivered_title'.tr()
          : 'scanner.res_goods_picked_title'.tr(),
      why: 'scanner.res_goods_done_why'.tr(namedArgs: {
        'goods': goodsLabelFor(r),
        'time': Formatters.formatHhMm(nowMinutes),
        'agent': agentName,
      }),
      kind: ScanKind.pickup,
    );
  }

  ScanResultModel performBalisePose(RdvModel r, String baliseNum) {
    final trimmed = baliseNum.trim();
    if (trimmed.isEmpty) {
      return ScanResultModel(
        ok: false,
        tone: ScanResultTone.ko,
        title: 'scanner.res_missing_balise_title'.tr(),
        why: 'scanner.res_missing_balise_why'.tr(),
        kind: ScanKind.balise,
      );
    }
    final inZone = isBaliseDueInZone(r);
    _replace(
      r.copyWith(baliseNumber: trimmed, balisedAtMinutes: nowMinutes),
    );
    return ScanResultModel(
      ok: true,
      tone: ScanResultTone.ok,
      title: 'scanner.res_balise_recorded_title'.tr(),
      why: (inZone
              ? 'scanner.res_balise_in_zone_why'
              : 'scanner.res_balise_exit_why')
          .tr(namedArgs: {
        'balise': trimmed,
        'plate': r.truckPlate,
      }),
      kind: ScanKind.balise,
    );
  }
}
