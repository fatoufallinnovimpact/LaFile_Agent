import 'dart:math';
import 'package:easy_localization/easy_localization.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../operations/data/models/rdv_model.dart';
import '../models/balise_models.dart';

/// Repository connecté aux endpoints réels du poste balises (`/v1/agents/beacons*`).
class BaliseRepository {
  BaliseRepository({required this.apiClient});

  final ApiClient apiClient;
  final Random _random = Random();

  String _generateIdempotencyKey() {
    final ts = DateTime.now().microsecondsSinceEpoch;
    final rand = _random.nextInt(999999).toString().padLeft(6, '0');
    return 'beacon-$ts-$rand';
  }

  /// `GET /v1/agents/beacons/expected` : camions en transit en attente de balise.
  Future<BaliseExpectedData> fetchExpected() async {
    final data = await apiClient.get(ApiEndpoints.agentBeaconsExpected);
    return BaliseExpectedData.fromJson(data);
  }

  /// `GET /v1/agents/references` : infos du poste balises (lieu, horaires, capacité).
  Future<BalisePostInfoModel> fetchPostInfo({String? fallbackSite}) async {
    final data = await apiClient.get(ApiEndpoints.agentReferences);
    return BalisePostInfoModel.fromReferencesJson(
      data,
      fallbackSite: fallbackSite,
    );
  }

  /// `POST /v1/agents/beacons` : enregistre la pose d'une balise GPS sur un camion.
  Future<ScanResultModel> submitBalisePose({
    String? qr,
    String? plaque,
    required String numero,
    required String languageCode,
  }) async {
    final idempotencyKey = _generateIdempotencyKey();
    final body = <String, dynamic>{
      'scanneLe': DateTime.now().toUtc().toIso8601String(),
      'numero': numero.trim().toUpperCase(),
    };
    if (qr != null && qr.trim().isNotEmpty) {
      body['qr'] = qr.trim();
    }
    if (plaque != null && plaque.trim().isNotEmpty) {
      body['plaque'] = plaque.trim().toUpperCase();
    }

    final data = await apiClient.post(
      ApiEndpoints.agentBeaconsPose,
      data: body,
      headers: {
        'accept-language': languageCode,
        'Idempotency-Key': idempotencyKey,
        'idempotency-key': idempotencyKey,
      },
    );

    final rawResultat =
        (data['resultat'] ?? data['statut'] ?? data['decision'] ?? '')
            .toString()
            .toLowerCase();
    final ok = data['ok'] == true ||
        data['enregistre'] == true ||
        rawResultat.isEmpty ||
        rawResultat.contains('accepte') ||
        rawResultat.contains('pose') ||
        rawResultat == 'ok';

    final rawTitle = (data['titre'] ?? data['title'] ?? '').toString().trim();
    final title = rawTitle.isNotEmpty
        ? rawTitle
        : (ok
            ? 'scanner.res_balise_recorded_title'.tr()
            : 'scanner.refused'.tr());

    final rawWhy = (data['message'] ?? data['detail'] ?? data['motif'] ?? '')
        .toString()
        .trim();
    final fallbackWhy =
        '${numero.trim().toUpperCase()}${plaque != null && plaque.isNotEmpty ? ' · $plaque' : ''}';

    return ScanResultModel(
      ok: ok,
      tone: ok ? ScanResultTone.ok : ScanResultTone.ko,
      title: title,
      why: rawWhy.isNotEmpty ? rawWhy : fallbackWhy,
      kind: ScanKind.balise,
    );
  }
}
