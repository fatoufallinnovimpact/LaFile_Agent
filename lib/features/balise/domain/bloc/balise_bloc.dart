import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_exception.dart';
import '../../../operations/data/models/rdv_model.dart';
import '../../data/models/balise_models.dart';
import '../../data/repositories/balise_repository.dart';

part 'balise_event.dart';
part 'balise_state.dart';

/// BLoC dédié au poste Balises connecté aux endpoints réels `/v1/agents/beacons*`.
class BaliseBloc extends Bloc<BaliseEvent, BaliseState> {
  BaliseBloc({required this.repository}) : super(const BaliseState()) {
    on<BaliseInitializedForAgent>(_onInitialized);
    on<BaliseRefreshed>(_onRefreshed);
    on<BalisePoseSubmitted>(_onPoseSubmitted);
    on<BaliseReset>(_onReset);
  }

  final BaliseRepository repository;

  Future<void> _onInitialized(
    BaliseInitializedForAgent event,
    Emitter<BaliseState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final results = await Future.wait([
        repository.fetchPostInfo(fallbackSite: event.agentSite),
        repository.fetchExpected(),
      ]);
      emit(state.copyWith(
        postInfo: results[0] as BalisePostInfoModel,
        expected: results[1] as BaliseExpectedData,
        isLoading: false,
        clearError: true,
      ));
    } on ApiException catch (e) {
      emit(state.copyWith(isLoading: false, error: e.message));
    } catch (_) {
      emit(state.copyWith(isLoading: false));
    }
  }

  Future<void> _onRefreshed(
    BaliseRefreshed event,
    Emitter<BaliseState> emit,
  ) async {
    try {
      final expected = await repository.fetchExpected();
      emit(state.copyWith(expected: expected, isLoading: false, clearError: true));
    } catch (_) {
      // Conserve l'état précédent si hors réseau
    }
  }

  Future<void> _onPoseSubmitted(
    BalisePoseSubmitted event,
    Emitter<BaliseState> emit,
  ) async {
    final trimmedNum = event.numero.trim();
    if (trimmedNum.isEmpty) {
      emit(state.copyWith(
        isSubmitting: false,
        lastScanResult: ScanResultModel(
          ok: false,
          tone: ScanResultTone.ko,
          title: 'scanner.res_missing_balise_title'.tr(),
          why: 'scanner.res_missing_balise_why'.tr(),
          kind: ScanKind.balise,
        ),
        scanSequence: state.scanSequence + 1,
      ));
      return;
    }

    emit(state.copyWith(isSubmitting: true, clearError: true));
    try {
      final result = await repository.submitBalisePose(
        qr: event.qr,
        plaque: event.plaque,
        numero: trimmedNum,
        languageCode: event.languageCode,
      );
      emit(state.copyWith(
        isSubmitting: false,
        lastScanResult: result,
        scanSequence: state.scanSequence + 1,
      ));
      try {
        final refreshed = await repository.fetchExpected();
        emit(state.copyWith(expected: refreshed));
      } catch (_) {}
    } on ApiException catch (e) {
      emit(state.copyWith(
        isSubmitting: false,
        lastScanResult: ScanResultModel(
          ok: false,
          tone: ScanResultTone.ko,
          title: 'scanner.refused'.tr(),
          why: e.message,
          kind: ScanKind.balise,
        ),
        scanSequence: state.scanSequence + 1,
      ));
    } catch (_) {
      emit(state.copyWith(
        isSubmitting: false,
        lastScanResult: ScanResultModel(
          ok: false,
          tone: ScanResultTone.ko,
          title: 'scanner.refused'.tr(),
          why: 'zone.scan_error'.tr(),
          kind: ScanKind.balise,
        ),
        scanSequence: state.scanSequence + 1,
      ));
    }
  }

  void _onReset(BaliseReset event, Emitter<BaliseState> emit) {
    emit(const BaliseState());
  }
}
