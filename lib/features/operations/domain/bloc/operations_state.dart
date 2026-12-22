part of 'operations_bloc.dart';

class OperationsState extends Equatable {
  final List<RdvModel> rdvs;
  final ApproachZone approachZone;
  final BalisePostInfo balisePost;
  final int nowMinutes;
  final ScanResultModel? lastScanResult;

  const OperationsState({
    required this.rdvs,
    required this.approachZone,
    required this.balisePost,
    required this.nowMinutes,
    this.lastScanResult,
  });

  int get zoneOccupancy => rdvs
      .where((r) =>
          r.zoneId == approachZone.id &&
          (r.status == RdvStatus.enZone ||
              (r.status == RdvStatus.appele && r.zoneExitAtMinutes == null)))
      .length;

  int get zoneBadgeCount => rdvs
      .where((r) =>
          r.status == RdvStatus.entreeZone ||
          (r.status == RdvStatus.appele && r.zoneExitAtMinutes == null))
      .length;

  int get pickupBadgeCount =>
      rdvs.where((r) => r.status == RdvStatus.chargement).length;

  bool isBaliseDueInZone(RdvModel r) =>
      r.type == 'transit' &&
      balisePost.poseEnZone &&
      r.balisedAtMinutes == null &&
      r.status == RdvStatus.enZone;

  int get baliseBadgeCount => rdvs
      .where((r) =>
          (r.status == RdvStatus.balise && r.balisedAtMinutes == null) ||
          isBaliseDueInZone(r))
      .length;

  int placeInQueue(RdvModel r) {
    final queue = rdvs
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

  OperationsState copyWith({
    List<RdvModel>? rdvs,
    ApproachZone? approachZone,
    BalisePostInfo? balisePost,
    int? nowMinutes,
    ScanResultModel? lastScanResult,
    bool clearLastResult = false,
  }) {
    return OperationsState(
      rdvs: rdvs ?? this.rdvs,
      approachZone: approachZone ?? this.approachZone,
      balisePost: balisePost ?? this.balisePost,
      nowMinutes: nowMinutes ?? this.nowMinutes,
      lastScanResult:
          clearLastResult ? null : (lastScanResult ?? this.lastScanResult),
    );
  }

  @override
  List<Object?> get props => [
        rdvs,
        approachZone,
        balisePost,
        nowMinutes,
        lastScanResult,
      ];
}
