import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/rdv_model.dart';
import '../../data/repositories/operations_repository.dart';

part 'operations_event.dart';
part 'operations_state.dart';

class OperationsBloc extends Bloc<OperationsEvent, OperationsState> {
  OperationsBloc({required OperationsRepository repository})
      : _repository = repository,
        super(OperationsState(
          rdvs: repository.getAll(),
          approachZone: repository.approachZone,
          balisePost: repository.balisePost,
          nowMinutes: repository.nowMinutes,
        )) {
    on<OperationsRefreshed>(_onRefreshed);
    on<OperationsZoneEntryScanned>(_onZoneEntryScanned);
    on<OperationsPlateEntrySubmitted>(_onPlateEntrySubmitted);
    on<OperationsZoneExitScanned>(_onZoneExitScanned);
    on<OperationsPickupScanned>(_onPickupScanned);
    on<OperationsBalisePoseScanned>(_onBalisePoseScanned);
    on<OperationsCustomResultEmitted>(_onCustomResultEmitted);
    on<OperationsLastResultCleared>(_onLastResultCleared);
  }

  final OperationsRepository _repository;

  void _onRefreshed(
    OperationsRefreshed event,
    Emitter<OperationsState> emit,
  ) {
    emit(state.copyWith(rdvs: _repository.getAll()));
  }

  void _onZoneEntryScanned(
    OperationsZoneEntryScanned event,
    Emitter<OperationsState> emit,
  ) {
    final result = _repository.performZoneEntry(event.rdv);
    emit(state.copyWith(
      rdvs: _repository.getAll(),
      lastScanResult: result,
    ));
  }

  void _onPlateEntrySubmitted(
    OperationsPlateEntrySubmitted event,
    Emitter<OperationsState> emit,
  ) {
    final result = _repository.performPlateEntry(event.plate);
    emit(state.copyWith(
      rdvs: _repository.getAll(),
      lastScanResult: result,
    ));
  }

  void _onZoneExitScanned(
    OperationsZoneExitScanned event,
    Emitter<OperationsState> emit,
  ) {
    final result = _repository.performZoneExit(event.rdv);
    emit(state.copyWith(
      rdvs: _repository.getAll(),
      lastScanResult: result,
    ));
  }

  void _onPickupScanned(
    OperationsPickupScanned event,
    Emitter<OperationsState> emit,
  ) {
    final result = _repository.performPickup(
      event.rdv,
      agentName: event.agentName,
      wrongGoods: event.wrongGoods,
    );
    emit(state.copyWith(
      rdvs: _repository.getAll(),
      lastScanResult: result,
    ));
  }

  void _onBalisePoseScanned(
    OperationsBalisePoseScanned event,
    Emitter<OperationsState> emit,
  ) {
    final result = _repository.performBalisePose(event.rdv, event.baliseNumber);
    emit(state.copyWith(
      rdvs: _repository.getAll(),
      lastScanResult: result,
    ));
  }

  void _onCustomResultEmitted(
    OperationsCustomResultEmitted event,
    Emitter<OperationsState> emit,
  ) {
    emit(state.copyWith(lastScanResult: event.result));
  }

  void _onLastResultCleared(
    OperationsLastResultCleared event,
    Emitter<OperationsState> emit,
  ) {
    emit(state.copyWith(clearLastResult: true));
  }
}
