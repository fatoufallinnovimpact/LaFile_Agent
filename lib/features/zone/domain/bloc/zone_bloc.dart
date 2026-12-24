import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_exception.dart';
import '../../../operations/data/models/rdv_model.dart';
import '../../data/models/zone_models.dart';
import '../../data/repositories/zone_repository.dart';

part 'zone_event.dart';
part 'zone_state.dart';

/// BLoC dédié au poste Zone d'approche connecté aux endpoints réels `/v1/agents/*`.
class ZoneBloc extends Bloc<ZoneEvent, ZoneState> {
  ZoneBloc({required this.repository}) : super(const ZoneState()) {
    on<ZoneInitializedForAgent>(_onInitializedForAgent);
    on<ZoneRefreshed>(_onRefreshed);
    on<ZoneEntrySubmitted>(_onEntrySubmitted);
    on<ZoneExitSubmitted>(_onExitSubmitted);
    on<ZoneReset>(_onReset);
  }

  final ZoneRepository repository;

  Future<void> _onInitializedForAgent(
    ZoneInitializedForAgent event,
    Emitter<ZoneState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final refs = await repository.fetchReferences();
      final resolved = refs.resolveForSite(event.agentSite);
      if (resolved == null) {
        emit(state.copyWith(
          availableZones: refs.zones,
          isLoading: false,
        ));
        return;
      }

      final dashboard = await repository.fetchZoneDashboard(resolved.id);
      emit(state.copyWith(
        availableZones: refs.zones,
        activeZoneId: resolved.id,
        dashboard: dashboard,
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
    ZoneRefreshed event,
    Emitter<ZoneState> emit,
  ) async {
    final zoneId = event.zoneId ?? state.activeZoneId;
    if (zoneId == null || zoneId.isEmpty) return;
    try {
      final dashboard = await repository.fetchZoneDashboard(zoneId);
      emit(state.copyWith(
        activeZoneId: zoneId,
        dashboard: dashboard,
        isLoading: false,
        clearError: true,
      ));
    } on ApiException catch (e) {
      emit(state.copyWith(isLoading: false, error: e.message));
    } catch (_) {
      // Garde les dernières données affichées en cas d'erreur réseau temporaire
    }
  }

  Future<void> _onEntrySubmitted(
    ZoneEntrySubmitted event,
    Emitter<ZoneState> emit,
  ) async {
    await _handleScan(
      kind: ScanKind.entry,
      qr: event.qr,
      plaque: event.plaque,
      languageCode: event.languageCode,
      emit: emit,
    );
  }

  Future<void> _onExitSubmitted(
    ZoneExitSubmitted event,
    Emitter<ZoneState> emit,
  ) async {
    await _handleScan(
      kind: ScanKind.exit,
      qr: event.qr,
      plaque: event.plaque,
      languageCode: event.languageCode,
      emit: emit,
    );
  }

  Future<void> _handleScan({
    required ScanKind kind,
    String? qr,
    String? plaque,
    required String languageCode,
    required Emitter<ZoneState> emit,
  }) async {
    final zoneId = state.activeZoneId ?? state.dashboard?.zone.id;
    if (zoneId == null || zoneId.isEmpty) {
      emit(state.copyWith(
        isScanning: false,
        lastScanResult: ScanResultModel(
          ok: false,
          tone: ScanResultTone.ko,
          title: 'scanner.refused'.tr(),
          why: 'zone.no_active_zone'.tr(),
          kind: kind,
        ),
        scanSequence: state.scanSequence + 1,
      ));
      return;
    }

    emit(state.copyWith(isScanning: true, clearError: true));
    try {
      final result = kind == ScanKind.entry
          ? await repository.scanEntry(
              zoneId: zoneId,
              qr: qr,
              plaque: plaque,
              languageCode: languageCode,
            )
          : await repository.scanExit(
              zoneId: zoneId,
              qr: qr,
              plaque: plaque,
              languageCode: languageCode,
            );

      emit(state.copyWith(
        isScanning: false,
        lastScanResult: result,
        scanSequence: state.scanSequence + 1,
      ));

      // Rafraîchit automatiquement l'occupation et l'historique des passages
      try {
        final refreshed = await repository.fetchZoneDashboard(zoneId);
        emit(state.copyWith(dashboard: refreshed));
      } catch (_) {}
    } on ApiException catch (e) {
      emit(state.copyWith(
        isScanning: false,
        lastScanResult: ScanResultModel(
          ok: false,
          tone: ScanResultTone.ko,
          title: 'scanner.refused'.tr(),
          why: e.message,
          kind: kind,
        ),
        scanSequence: state.scanSequence + 1,
      ));
    } catch (_) {
      emit(state.copyWith(
        isScanning: false,
        lastScanResult: ScanResultModel(
          ok: false,
          tone: ScanResultTone.ko,
          title: 'scanner.refused'.tr(),
          why: 'zone.scan_error'.tr(),
          kind: kind,
        ),
        scanSequence: state.scanSequence + 1,
      ));
    }
  }

  void _onReset(ZoneReset event, Emitter<ZoneState> emit) {
    emit(const ZoneState());
  }
}
