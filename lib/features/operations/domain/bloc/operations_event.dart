part of 'operations_bloc.dart';

abstract class OperationsEvent extends Equatable {
  const OperationsEvent();

  @override
  List<Object?> get props => [];
}

class OperationsRefreshed extends OperationsEvent {
  const OperationsRefreshed();
}

class OperationsZoneEntryScanned extends OperationsEvent {
  final RdvModel rdv;

  const OperationsZoneEntryScanned(this.rdv);

  @override
  List<Object?> get props => [rdv];
}

class OperationsPlateEntrySubmitted extends OperationsEvent {
  final String plate;

  const OperationsPlateEntrySubmitted(this.plate);

  @override
  List<Object?> get props => [plate];
}

class OperationsZoneExitScanned extends OperationsEvent {
  final RdvModel rdv;

  const OperationsZoneExitScanned(this.rdv);

  @override
  List<Object?> get props => [rdv];
}

class OperationsPickupScanned extends OperationsEvent {
  final RdvModel rdv;
  final String agentName;
  final bool wrongGoods;

  const OperationsPickupScanned({
    required this.rdv,
    required this.agentName,
    this.wrongGoods = false,
  });

  @override
  List<Object?> get props => [rdv, agentName, wrongGoods];
}

class OperationsBalisePoseScanned extends OperationsEvent {
  final RdvModel rdv;
  final String baliseNumber;

  const OperationsBalisePoseScanned({
    required this.rdv,
    required this.baliseNumber,
  });

  @override
  List<Object?> get props => [rdv, baliseNumber];
}

class OperationsCustomResultEmitted extends OperationsEvent {
  final ScanResultModel result;

  const OperationsCustomResultEmitted(this.result);

  @override
  List<Object?> get props => [result];
}

class OperationsLastResultCleared extends OperationsEvent {
  const OperationsLastResultCleared();
}
