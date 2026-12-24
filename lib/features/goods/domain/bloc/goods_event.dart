part of 'goods_bloc.dart';

abstract class GoodsEvent extends Equatable {
  const GoodsEvent();

  @override
  List<Object?> get props => [];
}

class GoodsLoaded extends GoodsEvent {
  const GoodsLoaded();
}

class GoodsSearchChanged extends GoodsEvent {
  final String query;

  const GoodsSearchChanged(this.query);

  @override
  List<Object?> get props => [query];
}

class GoodsZoneUpdated extends GoodsEvent {
  final String goodsId;
  final String zoneId;

  const GoodsZoneUpdated({required this.goodsId, required this.zoneId});

  @override
  List<Object?> get props => [goodsId, zoneId];
}

class GoodsGpsRecorded extends GoodsEvent {
  final String goodsId;
  final GpsPoint point;

  const GoodsGpsRecorded(this.goodsId, {required this.point});

  @override
  List<Object?> get props => [goodsId, point];
}

class GoodsStatusUpdated extends GoodsEvent {
  final String goodsId;
  final GoodsStatus status;

  const GoodsStatusUpdated({required this.goodsId, required this.status});

  @override
  List<Object?> get props => [goodsId, status];
}

class GoodsPhotoAttached extends GoodsEvent {
  final String goodsId;
  final String photoPath;
  final String? rendezVous;
  final int? recordedAtMinutes;

  const GoodsPhotoAttached(
    this.goodsId, {
    required this.photoPath,
    this.rendezVous,
    this.recordedAtMinutes,
  });

  @override
  List<Object?> get props => [goodsId, photoPath, rendezVous, recordedAtMinutes];
}

class GoodsReset extends GoodsEvent {
  const GoodsReset();
}
