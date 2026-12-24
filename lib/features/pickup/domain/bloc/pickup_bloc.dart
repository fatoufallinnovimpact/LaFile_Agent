import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_exception.dart';
import '../../../operations/data/models/rdv_model.dart';
import '../../data/repositories/pickup_repository.dart';

part 'pickup_event.dart';
part 'pickup_state.dart';

/// BLoC Enlèvement connecté à `POST /v1/agents/pickup`.
class PickupBloc extends Bloc<PickupEvent, PickupState> {
  PickupBloc({required this.repository}) : super(const PickupState()) {
    on<PickupScanSubmitted>(_onScanSubmitted);
    on<PickupReset>(_onReset);
  }

  final PickupRepository repository;

  Future<void> _onScanSubmitted(
    PickupScanSubmitted event,
    Emitter<PickupState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true));
    try {
      final result = await repository.submitPickup(
        qr: event.qr,
        plaque: event.plaque,
        marchandise: event.marchandise,
        languageCode: event.languageCode,
      );

      final now = DateTime.now();
      final item = RecentPickupItem(
        label: event.marchandise?.isNotEmpty == true
            ? event.marchandise!
            : (event.plaque?.isNotEmpty == true ? event.plaque! : result.title),
        detail: result.why,
        timeMinutes: now.hour * 60 + now.minute,
        ok: result.ok,
      );

      final updatedRecent = [item, ...state.recentPickups].take(10).toList();
      emit(state.copyWith(
        recentPickups: updatedRecent,
        isSubmitting: false,
        lastScanResult: result,
        scanSequence: state.scanSequence + 1,
      ));
    } on ApiException catch (e) {
      emit(state.copyWith(
        isSubmitting: false,
        lastScanResult: ScanResultModel(
          ok: false,
          tone: ScanResultTone.ko,
          title: 'scanner.refused'.tr(),
          why: e.message,
          kind: ScanKind.pickup,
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
          kind: ScanKind.pickup,
        ),
        scanSequence: state.scanSequence + 1,
      ));
    }
  }

  void _onReset(PickupReset event, Emitter<PickupState> emit) {
    emit(const PickupState());
  }
}
