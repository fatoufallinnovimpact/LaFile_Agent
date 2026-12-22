import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/goods_model.dart';
import '../../data/repositories/goods_repository.dart';

part 'goods_event.dart';
part 'goods_state.dart';

class GoodsBloc extends Bloc<GoodsEvent, GoodsState> {
  GoodsBloc({required GoodsRepository repository})
      : _repository = repository,
        super(GoodsState(items: repository.getAll())) {
    on<GoodsLoaded>(_onLoaded);
    on<GoodsSearchChanged>(_onSearchChanged);
    on<GoodsZoneUpdated>(_onZoneUpdated);
    on<GoodsGpsRecorded>(_onGpsRecorded);
    on<GoodsStatusUpdated>(_onStatusUpdated);
    on<GoodsPhotoAttached>(_onPhotoAttached);
  }

  final GoodsRepository _repository;

  void _onLoaded(GoodsLoaded event, Emitter<GoodsState> emit) {
    emit(state.copyWith(items: _repository.getAll()));
  }

  void _onSearchChanged(GoodsSearchChanged event, Emitter<GoodsState> emit) {
    emit(state.copyWith(searchQuery: event.query));
  }

  void _onZoneUpdated(GoodsZoneUpdated event, Emitter<GoodsState> emit) {
    _repository.updateZone(event.goodsId, event.zoneId);
    emit(state.copyWith(items: _repository.getAll()));
  }

  void _onGpsRecorded(GoodsGpsRecorded event, Emitter<GoodsState> emit) {
    _repository.recordGps(event.goodsId, point: event.point);
    emit(state.copyWith(items: _repository.getAll()));
  }

  void _onStatusUpdated(GoodsStatusUpdated event, Emitter<GoodsState> emit) {
    _repository.updateStatus(event.goodsId, event.status);
    emit(state.copyWith(items: _repository.getAll()));
  }

  void _onPhotoAttached(GoodsPhotoAttached event, Emitter<GoodsState> emit) {
    _repository.attachPhoto(
      event.goodsId,
      photoPath: event.photoPath,
      nowMinutes: event.recordedAtMinutes,
    );
    emit(state.copyWith(items: _repository.getAll()));
  }
}
