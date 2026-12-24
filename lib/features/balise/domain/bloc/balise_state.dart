part of 'balise_bloc.dart';

class BaliseState extends Equatable {
  final BalisePostInfoModel postInfo;
  final BaliseExpectedData? expected;
  final bool isLoading;
  final bool isSubmitting;
  final String? error;
  final ScanResultModel? lastScanResult;
  final int scanSequence;

  const BaliseState({
    this.postInfo = const BalisePostInfoModel(),
    this.expected,
    this.isLoading = false,
    this.isSubmitting = false,
    this.error,
    this.lastScanResult,
    this.scanSequence = 0,
  });

  int get badgeCount => expected?.atPost.length ?? 0;

  BaliseState copyWith({
    BalisePostInfoModel? postInfo,
    BaliseExpectedData? expected,
    bool? isLoading,
    bool? isSubmitting,
    String? error,
    bool clearError = false,
    ScanResultModel? lastScanResult,
    int? scanSequence,
  }) {
    return BaliseState(
      postInfo: postInfo ?? this.postInfo,
      expected: expected ?? this.expected,
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      error: clearError ? null : (error ?? this.error),
      lastScanResult: lastScanResult ?? this.lastScanResult,
      scanSequence: scanSequence ?? this.scanSequence,
    );
  }

  @override
  List<Object?> get props => [
        postInfo,
        expected,
        isLoading,
        isSubmitting,
        error,
        lastScanResult,
        scanSequence,
      ];
}
