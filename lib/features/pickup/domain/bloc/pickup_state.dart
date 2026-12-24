part of 'pickup_bloc.dart';

class RecentPickupItem extends Equatable {
  final String label;
  final String detail;
  final int timeMinutes;
  final bool ok;

  const RecentPickupItem({
    required this.label,
    required this.detail,
    required this.timeMinutes,
    required this.ok,
  });

  @override
  List<Object?> get props => [label, detail, timeMinutes, ok];
}

class PickupState extends Equatable {
  final List<RecentPickupItem> recentPickups;
  final bool isSubmitting;
  final ScanResultModel? lastScanResult;
  final int scanSequence;

  const PickupState({
    this.recentPickups = const [],
    this.isSubmitting = false,
    this.lastScanResult,
    this.scanSequence = 0,
  });

  PickupState copyWith({
    List<RecentPickupItem>? recentPickups,
    bool? isSubmitting,
    ScanResultModel? lastScanResult,
    int? scanSequence,
  }) {
    return PickupState(
      recentPickups: recentPickups ?? this.recentPickups,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      lastScanResult: lastScanResult ?? this.lastScanResult,
      scanSequence: scanSequence ?? this.scanSequence,
    );
  }

  @override
  List<Object?> get props => [
        recentPickups,
        isSubmitting,
        lastScanResult,
        scanSequence,
      ];
}
