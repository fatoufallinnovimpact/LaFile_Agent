part of 'pickup_bloc.dart';

abstract class PickupEvent extends Equatable {
  const PickupEvent();

  @override
  List<Object?> get props => [];
}

class PickupScanSubmitted extends PickupEvent {
  final String? qr;
  final String? plaque;
  final String? marchandise;
  final String languageCode;

  const PickupScanSubmitted({
    this.qr,
    this.plaque,
    this.marchandise,
    required this.languageCode,
  });

  @override
  List<Object?> get props => [qr, plaque, marchandise, languageCode];
}

class PickupReset extends PickupEvent {
  const PickupReset();
}
