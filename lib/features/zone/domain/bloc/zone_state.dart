part of 'zone_bloc.dart';

class ZoneState extends Equatable {
  final List<ZoneInfoModel> availableZones;
  final String? activeZoneId;
  final ZoneDashboardData? dashboard;
  final bool isLoading;
  final bool isScanning;
  final String? error;
  final ScanResultModel? lastScanResult;
  final int scanSequence;

  const ZoneState({
    this.availableZones = const [],
    this.activeZoneId,
    this.dashboard,
    this.isLoading = false,
    this.isScanning = false,
    this.error,
    this.lastScanResult,
    this.scanSequence = 0,
  });

  int get badgeCount =>
      (dashboard?.attendus.length ?? 0) + (dashboard?.calledExits.length ?? 0);

  ZoneState copyWith({
    List<ZoneInfoModel>? availableZones,
    String? activeZoneId,
    ZoneDashboardData? dashboard,
    bool? isLoading,
    bool? isScanning,
    String? error,
    bool clearError = false,
    ScanResultModel? lastScanResult,
    int? scanSequence,
  }) {
    return ZoneState(
      availableZones: availableZones ?? this.availableZones,
      activeZoneId: activeZoneId ?? this.activeZoneId,
      dashboard: dashboard ?? this.dashboard,
      isLoading: isLoading ?? this.isLoading,
      isScanning: isScanning ?? this.isScanning,
      error: clearError ? null : (error ?? this.error),
      lastScanResult: lastScanResult ?? this.lastScanResult,
      scanSequence: scanSequence ?? this.scanSequence,
    );
  }

  @override
  List<Object?> get props => [
        availableZones,
        activeZoneId,
        dashboard,
        isLoading,
        isScanning,
        error,
        lastScanResult,
        scanSequence,
      ];
}
