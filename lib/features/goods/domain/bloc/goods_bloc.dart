import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_exception.dart';
import '../../data/models/goods_model.dart';
import '../../data/repositories/goods_repository.dart';

part 'goods_event.dart';
part 'goods_state.dart';

/// BLoC Marchandises connecté aux endpoints réels `/v1/agents/references`,
/// `/v1/agents/goods`, `PATCH /v1/agents/goods/{id}` et `POST /v1/agents/photos`.
class GoodsBloc extends Bloc<GoodsEvent, GoodsState> {
  GoodsBloc({required this.repository}) : super(const GoodsState()) {
    on<GoodsLoaded>(_onLoaded);
    on<GoodsSearchChanged>(_onSearchChanged);
    on<GoodsZoneUpdated>(_onZoneUpdated);
    on<GoodsGpsRecorded>(_onGpsRecorded);
    on<GoodsStatusUpdated>(_onStatusUpdated);
    on<GoodsPhotoAttached>(_onPhotoAttached);
    on<GoodsReset>(_onReset);
  }

  final GoodsRepository repository;

  Future<void> _onLoaded(GoodsLoaded event, Emitter<GoodsState> emit) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      await repository.fetchReferences();
      final items = await repository.searchGoods(state.searchQuery);
      emit(state.copyWith(
        items: items,
        zones: repository.goodsZones,
        isLoading: false,
        clearError: true,
      ));
    } on ApiException catch (e) {
      emit(state.copyWith(isLoading: false, error: e.message));
    } catch (_) {
      emit(state.copyWith(isLoading: false));
    }
  }

  Future<void> _onSearchChanged(
    GoodsSearchChanged event,
    Emitter<GoodsState> emit,
  ) async {
    emit(state.copyWith(searchQuery: event.query, isLoading: true, clearError: true));
    try {
      final items = await repository.searchGoods(event.query);
      emit(state.copyWith(items: items, isLoading: false, clearError: true));
    } on ApiException catch (e) {
      emit(state.copyWith(isLoading: false, error: e.message));
    } catch (_) {
      emit(state.copyWith(isLoading: false));
    }
  }

  Future<void> _onZoneUpdated(
    GoodsZoneUpdated event,
    Emitter<GoodsState> emit,
  ) async {
    emit(state.copyWith(isUpdating: true, clearError: true));
    try {
      final items = await repository.updateZone(event.goodsId, event.zoneId);
      emit(state.copyWith(items: items, isUpdating: false));
    } on ApiException catch (e) {
      emit(state.copyWith(isUpdating: false, error: e.message));
    } catch (_) {
      emit(state.copyWith(isUpdating: false));
    }
  }

  Future<void> _onGpsRecorded(
    GoodsGpsRecorded event,
    Emitter<GoodsState> emit,
  ) async {
    emit(state.copyWith(isUpdating: true, clearError: true));
    try {
      final items = await repository.recordGps(event.goodsId, point: event.point);
      emit(state.copyWith(items: items, isUpdating: false));
    } on ApiException catch (e) {
      emit(state.copyWith(isUpdating: false, error: e.message));
    } catch (_) {
      emit(state.copyWith(isUpdating: false));
    }
  }

  Future<void> _onStatusUpdated(
    GoodsStatusUpdated event,
    Emitter<GoodsState> emit,
  ) async {
    emit(state.copyWith(isUpdating: true, clearError: true));
    try {
      final items = await repository.updateStatus(event.goodsId, event.status);
      emit(state.copyWith(items: items, isUpdating: false));
    } on ApiException catch (e) {
      emit(state.copyWith(isUpdating: false, error: e.message));
    } catch (_) {
      emit(state.copyWith(isUpdating: false));
    }
  }

  Future<void> _onPhotoAttached(
    GoodsPhotoAttached event,
    Emitter<GoodsState> emit,
  ) async {
    emit(state.copyWith(isUpdating: true, clearError: true));
    try {
      final items = await repository.uploadPhoto(
        goodsId: event.goodsId,
        photoPath: event.photoPath,
        rendezVous: event.rendezVous,
        nowMinutes: event.recordedAtMinutes,
      );
      emit(state.copyWith(items: items, isUpdating: false));
    } on ApiException catch (e) {
      emit(state.copyWith(isUpdating: false, error: e.message));
    } catch (_) {
      emit(state.copyWith(isUpdating: false));
    }
  }

  void _onReset(GoodsReset event, Emitter<GoodsState> emit) {
    repository.clear();
    emit(const GoodsState());
  }
}
