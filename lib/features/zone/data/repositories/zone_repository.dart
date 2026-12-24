import 'dart:math';
import 'package:easy_localization/easy_localization.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../operations/data/models/rdv_model.dart';
import '../models/zone_models.dart';

/// Repository connecté aux endpoints réels de l'agent de zone (`/v1/agents/*`).
class ZoneRepository {
  ZoneRepository({required this.apiClient});

  final ApiClient apiClient;
  final Random _random = Random();

  String _generateIdempotencyKey() {
    final ts = DateTime.now().microsecondsSinceEpoch;
    final rand = _random.nextInt(999999).toString().padLeft(6, '0');
    return 'scan-$ts-$rand';
  }

  /// `GET /v1/agents/references` : liste des zones, aires et poste balises.
  Future<AgentReferencesData> fetchReferences() async {
    final data = await apiClient.get(ApiEndpoints.agentReferences);
    return AgentReferencesData.fromJson(data);
  }

  /// `GET /v1/agents/zones/{id}` : occupation, présents, attendus, derniers passages.
  Future<ZoneDashboardData> fetchZoneDashboard(String zoneId) async {
    final data = await apiClient.get(ApiEndpoints.agentZoneById(zoneId));
    return ZoneDashboardData.fromJson(data);
  }

  /// `GET /v1/agents/appointments` : aperçu du rendez-vous par QR code ou plaque.
  Future<Map<String, dynamic>> lookupAppointment({
    String? qr,
    String? plaque,
  }) async {
    final params = <String, dynamic>{};
    if (qr != null && qr.trim().isNotEmpty) params['qr'] = qr.trim();
    if (plaque != null && plaque.trim().isNotEmpty) {
      params['plaque'] = plaque.trim().toUpperCase();
    }
    return apiClient.get(
      ApiEndpoints.agentAppointments,
      queryParameters: params,
    );
  }

  /// `POST /v1/agents/zones/entry` : scan réel à l'entrée de zone.
  Future<ScanResultModel> scanEntry({
    required String zoneId,
    String? qr,
    String? plaque,
    required String languageCode,
  }) async {
    return _submitZoneScan(
      endpoint: ApiEndpoints.agentZoneEntry,
      kind: ScanKind.entry,
      zoneId: zoneId,
      qr: qr,
      plaque: plaque,
      languageCode: languageCode,
    );
  }

  /// `POST /v1/agents/zones/exit` : scan réel à la sortie de zone.
  Future<ScanResultModel> scanExit({
    required String zoneId,
    String? qr,
    String? plaque,
    required String languageCode,
  }) async {
    return _submitZoneScan(
      endpoint: ApiEndpoints.agentZoneExit,
      kind: ScanKind.exit,
      zoneId: zoneId,
      qr: qr,
      plaque: plaque,
      languageCode: languageCode,
    );
  }

  Future<ScanResultModel> _submitZoneScan({
    required String endpoint,
    required ScanKind kind,
    required String zoneId,
    String? qr,
    String? plaque,
    required String languageCode,
  }) async {
    final idempotencyKey = _generateIdempotencyKey();
    final body = <String, dynamic>{
      'scanneLe': DateTime.now().toUtc().toIso8601String(),
      'zoneId': zoneId,
    };
    if (qr != null && qr.trim().isNotEmpty) {
      body['qr'] = qr.trim();
    }
    if (plaque != null && plaque.trim().isNotEmpty) {
      body['plaque'] = plaque.trim().toUpperCase();
    }

    final data = await apiClient.post(
      endpoint,
      data: body,
      headers: {
        'accept-language': languageCode,
        'Idempotency-Key': idempotencyKey,
        'idempotency-key': idempotencyKey,
      },
    );

    return _mapScanResult(data, kind);
  }

  ScanResultModel _mapScanResult(Map<String, dynamic> data, ScanKind kind) {
    final rawResultat =
        (data['resultat'] ?? data['decision'] ?? data['statut'] ?? '')
            .toString()
            .toLowerCase();
    final okFlag = data['ok'] == true ||
        data['accepte'] == true ||
        rawResultat.contains('accepte') ||
        rawResultat == 'ok';
    final isMid = rawResultat.contains('renvoye') ||
        rawResultat.contains('oriente') ||
        rawResultat.contains('trop_tot') ||
        rawResultat.contains('pleine');

    final tone = okFlag
        ? ScanResultTone.ok
        : (isMid ? ScanResultTone.mid : ScanResultTone.ko);

    final rawTitle = (data['titre'] ?? data['title'] ?? '').toString().trim();
    final title = rawTitle.isNotEmpty
        ? rawTitle
        : okFlag
            ? (kind == ScanKind.exit
                ? 'scanner.res_exit_recorded_title'.tr()
                : 'scanner.res_accepted_title'.tr())
            : (isMid
                ? 'scanner.res_sent_sandiara_title'.tr()
                : 'scanner.refused'.tr());

    final rawWhy = (data['message'] ??
            data['detail'] ??
            data['motif'] ??
            data['raison'] ??
            '')
        .toString()
        .trim();

    final plaque = (data['plaque'] ?? '').toString().trim();
    final ref = (data['reference'] ?? '').toString().trim();
    final fallbackWhy = [
      if (plaque.isNotEmpty) plaque,
      if (ref.isNotEmpty) ref,
      if (rawResultat.isNotEmpty) rawResultat,
    ].join(' · ');

    return ScanResultModel(
      ok: okFlag,
      tone: tone,
      title: title,
      why: rawWhy.isNotEmpty ? rawWhy : fallbackWhy,
      kind: kind,
    );
  }
}
