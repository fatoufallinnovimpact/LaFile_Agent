part of 'balise_bloc.dart';

abstract class BaliseEvent extends Equatable {
  const BaliseEvent();

  @override
  List<Object?> get props => [];
}

class BaliseInitializedForAgent extends BaliseEvent {
  final String? agentSite;

  const BaliseInitializedForAgent({this.agentSite});

  @override
  List<Object?> get props => [agentSite];
}

class BaliseRefreshed extends BaliseEvent {
  const BaliseRefreshed();
}

class BalisePoseSubmitted extends BaliseEvent {
  final String? qr;
  final String? plaque;
  final String numero;
  final String languageCode;

  const BalisePoseSubmitted({
    this.qr,
    this.plaque,
    required this.numero,
    required this.languageCode,
  });

  @override
  List<Object?> get props => [qr, plaque, numero, languageCode];
}

class BaliseReset extends BaliseEvent {
  const BaliseReset();
}
